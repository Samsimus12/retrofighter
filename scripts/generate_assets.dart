// ignore_for_file: avoid_print
// Run: dart run scripts/generate_assets.dart <PIXELLAB_API_KEY>

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

const _base = 'https://api.pixellab.ai/v2';
late String _key;

// ─── Character prompts ────────────────────────────────────────────────────────

const _ninjaDesc =
    'pixel art ninja warrior, side view facing right, wearing blue gi and white mask, '
    'red headband, retro 16-bit style, black pixel outline, white background';

const _cyberDesc =
    'pixel art cybernetic samurai robot, side view facing left, dark red and black armor, '
    'glowing blue visor, retro 16-bit style, black pixel outline, white background';

const _bgDesc =
    'pixel art neon Tokyo night fighting stage, side scrolling 2D game background, '
    'city skyline silhouette, glowing neon signs in purple and cyan, '
    'dark reflective ground with neon grid lines, retro 16-bit style, no characters, '
    'wide aspect ratio scene';

// ─── HTTP helpers ─────────────────────────────────────────────────────────────

Map<String, String> get _h => {
  'Authorization': 'Bearer $_key',
  'Content-Type': 'application/json',
};

void _check(http.Response r, String ctx) {
  if (r.statusCode == 401) throw Exception('[$ctx] Invalid API key');
  if (r.statusCode == 402) throw Exception('[$ctx] Insufficient credits');
  if (r.statusCode == 429) throw Exception('[$ctx] Rate limited');
  if (r.statusCode >= 400) {
    throw Exception('[$ctx] HTTP ${r.statusCode}: ${r.body.substring(0, r.body.length.clamp(0, 300))}');
  }
}

/// Extract raw bytes from a Base64Image object (handles data-URL prefix or plain base64).
Uint8List _decodeB64Image(Map<String, dynamic> imgObj) {
  final raw = (imgObj['base64'] ?? '') as String;
  final data = raw.contains(',') ? raw.split(',').last : raw;
  return base64Decode(data);
}

// ─── Pixflux: generate static image ──────────────────────────────────────────

Future<Uint8List> generateImage({
  required String description,
  required int width,
  required int height,
}) async {
  final body = jsonEncode({
    'description': description,
    'image_size': {'width': width, 'height': height},
  });
  final r = await http
      .post(Uri.parse('$_base/create-image-pixflux'), headers: _h, body: body)
      .timeout(const Duration(seconds: 90));
  _check(r, 'generate-image');
  final resp = jsonDecode(r.body) as Map<String, dynamic>;
  return _decodeB64Image(resp['image'] as Map<String, dynamic>);
}

// ─── Animate v2: reference-image → animation frames ──────────────────────────

Future<List<Uint8List>> animateV2({
  required Uint8List refImage,
  required int refW,
  required int refH,
  required String action,
  required String direction, // east | west | south | north …
}) async {
  // Convert to data-URL for the API (it accepts both, but data-URL is safest)
  final b64 = 'data:image/png;base64,${base64Encode(refImage)}';
  final body = jsonEncode({
    'reference_image': {'base64': b64},
    'reference_image_size': {'width': refW, 'height': refH},
    'action': action,
    'image_size': {'width': refW, 'height': refH},
    'view': 'side',
    'direction': direction,
    'no_background': true,
  });
  final r = await http
      .post(Uri.parse('$_base/animate-with-text-v2'), headers: _h, body: body)
      .timeout(const Duration(seconds: 60));
  _check(r, 'animate-v2');
  final resp = jsonDecode(r.body) as Map<String, dynamic>;
  final jobId = resp['background_job_id'] as String;
  return _pollFrames(jobId);
}

Future<List<Uint8List>> _pollFrames(String jobId) async {
  print('      ↳ polling job $jobId …');
  for (int attempt = 0; attempt < 60; attempt++) {
    await Future.delayed(const Duration(seconds: 4));
    final r = await http
        .get(Uri.parse('$_base/background-jobs/$jobId'), headers: _h)
        .timeout(const Duration(seconds: 30));
    _check(r, 'poll-job');
    final d = jsonDecode(r.body) as Map<String, dynamic>;
    final status = d['status'] as String? ?? '';
    if (status == 'completed') {
      final last = d['last_response'] as Map<String, dynamic>? ?? {};
      final imgs = (last['images'] ?? last['frames']) as List?;
      if (imgs == null || imgs.isEmpty) throw Exception('Job $jobId: no images in response');
      return imgs.map((f) => _decodeB64Image(f as Map<String, dynamic>)).toList();
    }
    if (status == 'failed') throw Exception('Job $jobId failed');
    if (attempt % 5 == 4) print('      still ${status} (${attempt + 1}/60)…');
  }
  throw Exception('Job $jobId timed out after 4 minutes');
}

// ─── File I/O ─────────────────────────────────────────────────────────────────

Future<void> saveBytes(Uint8List bytes, String path) async {
  final f = File(path);
  await f.parent.create(recursive: true);
  await f.writeAsBytes(bytes);
}

Future<void> saveFrames(List<Uint8List> frames, String dir) async {
  await Directory(dir).create(recursive: true);
  for (int i = 0; i < frames.length; i++) {
    await File('$dir/frame_${i.toString().padLeft(2, '0')}.png').writeAsBytes(frames[i]);
  }
}

// ─── Fighter generation ───────────────────────────────────────────────────────

// direction: 'east' = facing right (player/ninja), 'west' = facing left (AI/cyber)
const _ninjaAnims = <String, String>{
  'idle': 'standing still, breathing gently, slight body movement',
  'walk': 'walking forward briskly, arms swinging',
  'jump': 'jumping upward, legs tucked, arms raised',
  'punch': 'throwing a straight punch forward with right fist, quick strike',
  'kick': 'performing a fast roundhouse kick with right leg extended forward',
  'special': 'summoning blue energy into fists then releasing a forward energy shockwave',
  'block': 'crossing arms in front of body in defensive block stance',
  'hit': 'being struck, head and body snapping backward from impact',
  'knockdown': 'falling and landing flat on the ground',
  'victory': 'raising both arms above head in celebration',
  'defeat': 'dropping to knees, head bowed in defeat',
};

const _cyberAnims = <String, String>{
  'idle': 'standing at rest, mechanical joints making subtle movements, visor glowing',
  'walk': 'marching forward with heavy mechanical footsteps',
  'jump': 'propelling upward with mechanical legs',
  'punch': 'delivering a powerful mechanical fist strike forward',
  'kick': 'executing a sweeping mechanical kick forward',
  'special': 'charging red laser energy then firing a beam straight forward',
  'block': 'raising metallic arms to shield position, energy barrier forming',
  'hit': 'sparks erupting on impact, body jolting backward',
  'knockdown': 'crashing to the ground with heavy metallic impact',
  'victory': 'holding weapon raised high, standing in dominant pose',
  'defeat': 'systems shutting down, collapsing to the ground with sparks',
};

Future<void> generateFighter({
  required String name,
  required String baseDesc,
  required Map<String, String> anims,
  required String direction,
  required int w,
  required int h,
}) async {
  print('\n═══ $name ═══');
  print('  → generating base sprite…');

  Uint8List base;
  try {
    base = await generateImage(description: baseDesc, width: w, height: h);
    await saveBytes(base, 'assets/images/sprites/$name/base.png');
    print('  ✓ base.png (${base.length} bytes)');
  } catch (e) {
    print('  ✗ base sprite failed: $e');
    return;
  }

  for (final entry in anims.entries) {
    final state = entry.key;
    final action = entry.value;
    print('  → $state…');
    try {
      final frames = await animateV2(
        refImage: base,
        refW: w,
        refH: h,
        action: action,
        direction: direction,
      );
      await saveFrames(frames, 'assets/images/sprites/$name/$state');
      print('  ✓ $state: ${frames.length} frames');
    } catch (e) {
      print('  ✗ $state failed: $e (placeholder will be used)');
    }
    await Future.delayed(const Duration(milliseconds: 500));
  }
}

// ─── Main ─────────────────────────────────────────────────────────────────────

Future<void> main(List<String> args) async {
  if (args.isEmpty) {
    print('Usage: dart run scripts/generate_assets.dart <PIXELLAB_API_KEY>');
    exit(1);
  }
  _key = args[0];

  // Check balance
  final balR = await http.get(Uri.parse('$_base/balance'), headers: _h);
  _check(balR, 'balance');
  final balData = jsonDecode(balR.body) as Map<String, dynamic>;
  final sub = balData['subscription'] as Map<String, dynamic>? ?? {};
  final gens = (sub['generations'] as num?)?.toDouble() ?? 0;
  print('PixelLab balance: ${gens.toStringAsFixed(0)} generations remaining\n');

  // ── Background ──────────────────────────────────────────────────────────────
  print('→ arena background…');
  try {
    final bg = await generateImage(description: _bgDesc, width: 400, height: 225);
    await saveBytes(bg, 'assets/images/backgrounds/arena.png');
    print('✓ backgrounds/arena.png\n');
  } catch (e) {
    print('✗ background failed: $e\n');
  }

  // ── Ninja (player — faces right = east) ─────────────────────────────────────
  await generateFighter(
    name: 'ninja',
    baseDesc: _ninjaDesc,
    anims: _ninjaAnims,
    direction: 'east',
    w: 64,
    h: 80,
  );

  // ── Cyber Samurai (AI — faces left = west) ───────────────────────────────────
  await generateFighter(
    name: 'cyber_samurai',
    baseDesc: _cyberDesc,
    anims: _cyberAnims,
    direction: 'west',
    w: 64,
    h: 80,
  );

  print('\n✓ All assets generated! Rebuild the app to use real sprites.');
}
