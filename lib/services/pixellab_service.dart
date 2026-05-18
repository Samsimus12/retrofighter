import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

/// Client for the PixelLab API (https://api.pixellab.ai/v2).
/// Used to generate and download sprite assets for the game.
class PixelLabService {
  static const _baseUrl = 'https://api.pixellab.ai/v2';
  final String apiKey;
  final http.Client _client;

  PixelLabService({required this.apiKey, http.Client? client})
      : _client = client ?? http.Client();

  Map<String, String> get _headers => {
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
      };

  /// Generate a pixel art image from a text prompt using the Pixflux model.
  Future<Uint8List> generateImage({
    required String prompt,
    int width = 64,
    int height = 64,
    String? negativePrompt,
  }) async {
    final body = {
      'prompt': prompt,
      'image_size': {'width': width, 'height': height},
      if (negativePrompt != null) 'negative_prompt': negativePrompt,
    };
    final response = await _client.post(
      Uri.parse('$_baseUrl/create-image-pixflux'),
      headers: _headers,
      body: jsonEncode(body),
    );
    _checkStatus(response);
    final data = jsonDecode(response.body);
    return _decodeBase64Image(data);
  }

  /// Animate a reference image into multiple frames.
  Future<List<Uint8List>> animateWithText({
    required Uint8List referenceImage,
    required String action,
    int frameCount = 4,
  }) async {
    final b64 = base64Encode(referenceImage);
    final body = {
      'image': {'type': 'base64', 'value': b64},
      'action': action,
      'n_frames': frameCount,
    };
    final response = await _client.post(
      Uri.parse('$_baseUrl/animate-with-text-v3'),
      headers: _headers,
      body: jsonEncode(body),
    );
    _checkStatus(response);
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final frames = data['frames'] as List? ?? [];
    return frames
        .map((f) => _decodeBase64Image(f as Map<String, dynamic>))
        .toList();
  }

  /// Poll a background job until completion and return frames.
  Future<Map<String, dynamic>> pollJob(String jobId) async {
    while (true) {
      await Future.delayed(const Duration(seconds: 2));
      final response = await _client.get(
        Uri.parse('$_baseUrl/background-jobs/$jobId'),
        headers: _headers,
      );
      _checkStatus(response);
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (data['status'] == 'completed') return data['last_response'] as Map<String, dynamic>;
      if (data['status'] == 'failed') throw Exception('PixelLab job failed: $jobId');
    }
  }

  /// Check your remaining credit balance.
  Future<double> getBalance() async {
    final response = await _client.get(
      Uri.parse('$_baseUrl/balance'),
      headers: _headers,
    );
    _checkStatus(response);
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return (data['balance'] as num).toDouble();
  }

  void _checkStatus(http.Response r) {
    if (r.statusCode == 401) throw Exception('Invalid PixelLab API key');
    if (r.statusCode == 402) throw Exception('Insufficient PixelLab credits');
    if (r.statusCode == 429) throw Exception('PixelLab rate limit hit — slow down');
    if (r.statusCode >= 400) {
      throw Exception('PixelLab error ${r.statusCode}: ${r.body}');
    }
  }

  Uint8List _decodeBase64Image(Map<String, dynamic> data) {
    final val = (data['value'] ?? data['image']?['value'] ?? '') as String;
    return base64Decode(val);
  }

  void dispose() => _client.close();
}

/// Saves a list of PNG frames to a directory, named frame_00.png, frame_01.png …
Future<void> saveFrames(List<Uint8List> frames, String directory) async {
  final dir = Directory(directory);
  if (!dir.existsSync()) dir.createSync(recursive: true);
  for (int i = 0; i < frames.length; i++) {
    final file = File('$directory/frame_${i.toString().padLeft(2, '0')}.png');
    await file.writeAsBytes(frames[i]);
  }
}
