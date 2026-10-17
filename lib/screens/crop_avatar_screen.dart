import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../helpers/app_notification.dart';
import '../helpers/responsive_helper.dart';

class CropAvatarScreen extends StatefulWidget {
  const CropAvatarScreen({required this.imageFile, super.key});

  final XFile imageFile;

  @override
  State<CropAvatarScreen> createState() => _CropAvatarScreenState();
}

class _CropAvatarScreenState extends State<CropAvatarScreen> {
  static const _royalBlue = Color(0xFF3B82F6);
  static const _outputSize = 512;
  ui.Image? _image;
  String? _loadError;
  bool _isSaving = false;
  double _zoom = 1;
  double _gestureStartZoom = 1;
  double _viewportSide = 0;
  Offset _pan = Offset.zero;
  int _rotationTurns = 0;

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  Future<void> _loadImage() async {
    try {
      final codec = await ui.instantiateImageCodec(
        await widget.imageFile.readAsBytes(),
      );
      late final ui.Image image;
      try {
        image = (await codec.getNextFrame()).image;
      } finally {
        codec.dispose();
      }
      if (!mounted) {
        image.dispose();
        return;
      }
      setState(() => _image = image);
    } catch (_) {
      if (mounted) {
        setState(
            () => _loadError = 'Foto tidak dapat dibuka. Pilih foto lain.');
      }
    }
  }

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  Size _orientedSize(ui.Image image) {
    return _rotationTurns.isEven
        ? Size(image.width.toDouble(), image.height.toDouble())
        : Size(image.height.toDouble(), image.width.toDouble());
  }

  double _baseScale(ui.Image image, double viewportSide) {
    final dimensions = _orientedSize(image);
    return viewportSide / math.min(dimensions.width, dimensions.height);
  }

  Offset _clampPan(
    ui.Image image,
    double viewportSide,
    double zoom,
    Offset pan,
  ) {
    final dimensions = _orientedSize(image);
    final scale = _baseScale(image, viewportSide) * zoom;
    final maxX = math.max(0, (dimensions.width * scale - viewportSide) / 2);
    final maxY = math.max(0, (dimensions.height * scale - viewportSide) / 2);
    return Offset(
      pan.dx.clamp(-maxX, maxX).toDouble(),
      pan.dy.clamp(-maxY, maxY).toDouble(),
    );
  }

  void _setZoom(double zoom) {
    final image = _image;
    if (image == null) return;
    final nextZoom = zoom.clamp(1.0, 3.0).toDouble();
    setState(() {
      _zoom = nextZoom;
      _pan = _clampPan(image, _viewportSide, nextZoom, _pan);
    });
  }

  void _rotate() {
    final image = _image;
    if (image == null) return;
    setState(() {
      _rotationTurns = (_rotationTurns + 1) % 4;
      _pan = _clampPan(image, _viewportSide, _zoom, _pan);
    });
  }

  Future<Uint8List> _cropImage(ui.Image image) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final outputScale = _outputSize / _viewportSide;

    canvas.scale(outputScale);
    canvas.translate(
      _viewportSide / 2 + _pan.dx,
      _viewportSide / 2 + _pan.dy,
    );
    canvas.scale(_baseScale(image, _viewportSide) * _zoom);
    canvas.rotate(_rotationTurns * math.pi / 2);
    canvas.drawImage(
      image,
      Offset(-image.width / 2, -image.height / 2),
      Paint()..filterQuality = FilterQuality.high,
    );

    final picture = recorder.endRecording();
    final croppedImage = await picture.toImage(_outputSize, _outputSize);
    picture.dispose();
    final byteData = await croppedImage.toByteData(
      format: ui.ImageByteFormat.png,
    );
    croppedImage.dispose();
    if (byteData == null) {
      throw StateError('Gagal memproses foto profil.');
    }
    return byteData.buffer.asUint8List();
  }

  Future<void> _saveAvatar() async {
    final image = _image;
    if (_isSaving || image == null) return;
    setState(() => _isSaving = true);

    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) {
        throw StateError('Sesi berakhir. Silakan masuk lagi.');
      }

      final bytes = await _cropImage(image);
      final path =
          '${user.id}/avatar_${DateTime.now().millisecondsSinceEpoch}.png';
      final storage = Supabase.instance.client.storage.from('avatars');
      await storage.uploadBinary(
        path,
        bytes,
        fileOptions: const FileOptions(
          upsert: true,
          contentType: 'image/png',
        ),
      );
      final publicUrl = storage.getPublicUrl(path);
      await Supabase.instance.client.auth.updateUser(
        UserAttributes(
          data: <String, dynamic>{
            ...?user.userMetadata,
            'avatar_url': publicUrl,
          },
        ),
      );

      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) {
        AppNotification.showError(
          context,
          'Foto profil gagal disimpan. Silakan coba lagi.',
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111827),
      appBar: AppBar(
        backgroundColor: _royalBlue,
        foregroundColor: Colors.white,
        title: Text(
          'Potong Foto Profil',
          style: TextStyle(
            fontSize: ResponsiveHelper.sp(context, 18),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: _buildCropViewport(context),
          ),
          _buildControls(context),
        ],
      ),
    );
  }

  Widget _buildCropViewport(BuildContext context) {
    final image = _image;
    if (_loadError != null) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(ResponsiveHelper.wp(context, 8)),
          child: Text(
            _loadError!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white),
          ),
        ),
      );
    }
    if (image == null) {
      return const Center(
        child: CircularProgressIndicator(color: _royalBlue),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final side = math.min(constraints.maxWidth, constraints.maxHeight);
        _viewportSide = side;
        return Center(
          child: SizedBox.square(
            dimension: side,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onScaleStart: (_) => _gestureStartZoom = _zoom,
              onScaleUpdate: (details) {
                setState(() {
                  _zoom = (_gestureStartZoom * details.scale)
                      .clamp(1.0, 3.0)
                      .toDouble();
                  _pan = _clampPan(
                    image,
                    side,
                    _zoom,
                    _pan + details.focalPointDelta,
                  );
                });
              },
              child: CustomPaint(
                painter: _CropImagePainter(
                  image: image,
                  zoom: _zoom,
                  pan: _pan,
                  rotationTurns: _rotationTurns,
                ),
                foregroundPainter: const _CropCornersPainter(),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildControls(BuildContext context) {
    final isReady = _image != null && _loadError == null;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        ResponsiveHelper.wp(context, 5),
        ResponsiveHelper.hp(context, 2.2),
        ResponsiveHelper.wp(context, 5),
        ResponsiveHelper.hp(context, 1.4),
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(Icons.search, color: Color(0xFF526174)),
                SizedBox(width: ResponsiveHelper.wp(context, 2)),
                Text(
                  'Skala',
                  style: TextStyle(
                    color: const Color(0xFF202A3B),
                    fontSize: ResponsiveHelper.sp(context, 14),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Text(
                  '${_zoom.toStringAsFixed(1)}×',
                  style: TextStyle(
                    color: const Color(0xFF526174),
                    fontSize: ResponsiveHelper.sp(context, 13),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                IconButton(
                  tooltip: 'Perkecil',
                  onPressed: isReady ? () => _setZoom(_zoom - 0.1) : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Expanded(
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: _royalBlue,
                      thumbColor: _royalBlue,
                      overlayColor: _royalBlue.withValues(alpha: 0.12),
                    ),
                    child: Slider(
                      value: _zoom,
                      min: 1,
                      max: 3,
                      activeColor: _royalBlue,
                      onChanged: isReady ? _setZoom : null,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Perbesar',
                  onPressed: isReady ? () => _setZoom(_zoom + 0.1) : null,
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
            SizedBox(height: ResponsiveHelper.hp(context, 0.6)),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: isReady && !_isSaving ? _rotate : null,
                    icon: const Icon(Icons.rotate_right),
                    label: const Text('Putar'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF202A3B),
                      shape: const StadiumBorder(),
                      padding: EdgeInsets.symmetric(
                        vertical: ResponsiveHelper.hp(context, 1.4),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: ResponsiveHelper.wp(context, 3)),
                Expanded(
                  flex: 2,
                  child: FilledButton.icon(
                    onPressed: isReady && !_isSaving ? _saveAvatar : null,
                    icon: _isSaving
                        ? SizedBox.square(
                            dimension: ResponsiveHelper.sp(context, 18),
                            child: Container(
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              padding: const EdgeInsets.all(2),
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                color: _royalBlue,
                              ),
                            ),
                          )
                        : const Icon(Icons.crop),
                    label: Text(_isSaving ? 'Menyimpan...' : 'Potong & Simpan'),
                    style: FilledButton.styleFrom(
                      backgroundColor: _royalBlue,
                      foregroundColor: Colors.white,
                      shape: const StadiumBorder(),
                      padding: EdgeInsets.symmetric(
                        vertical: ResponsiveHelper.hp(context, 1.4),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CropImagePainter extends CustomPainter {
  const _CropImagePainter({
    required this.image,
    required this.zoom,
    required this.pan,
    required this.rotationTurns,
  });

  final ui.Image image;
  final double zoom;
  final Offset pan;
  final int rotationTurns;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..translate(size.width / 2 + pan.dx, size.height / 2 + pan.dy)
      ..scale(size.width / math.min(image.width, image.height) * zoom)
      ..rotate(rotationTurns * math.pi / 2)
      ..drawImage(
        image,
        Offset(-image.width / 2, -image.height / 2),
        Paint()..filterQuality = FilterQuality.high,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(covariant _CropImagePainter oldDelegate) {
    return oldDelegate.image != image ||
        oldDelegate.zoom != zoom ||
        oldDelegate.pan != pan ||
        oldDelegate.rotationTurns != rotationTurns;
  }
}

class _CropCornersPainter extends CustomPainter {
  const _CropCornersPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final cornerLength = size.width * 0.09;
    final inset = paint.strokeWidth / 2;
    canvas.drawRect(
      Rect.fromLTWH(
        inset,
        inset,
        size.width - paint.strokeWidth,
        size.height - paint.strokeWidth,
      ),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.55)
        ..strokeWidth = 1
        ..style = PaintingStyle.stroke,
    );
    final edges = <(Offset, Offset)>[
      (Offset(inset, cornerLength), Offset(inset, inset)),
      (Offset(inset, inset), Offset(cornerLength, inset)),
      (
        Offset(size.width - cornerLength, inset),
        Offset(size.width - inset, inset)
      ),
      (
        Offset(size.width - inset, inset),
        Offset(size.width - inset, cornerLength)
      ),
      (
        Offset(inset, size.height - cornerLength),
        Offset(inset, size.height - inset)
      ),
      (
        Offset(inset, size.height - inset),
        Offset(cornerLength, size.height - inset)
      ),
      (
        Offset(size.width - cornerLength, size.height - inset),
        Offset(size.width - inset, size.height - inset),
      ),
      (
        Offset(size.width - inset, size.height - inset),
        Offset(size.width - inset, size.height - cornerLength),
      ),
    ];
    for (final (start, end) in edges) {
      canvas.drawLine(start, end, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _CropCornersPainter oldDelegate) => false;
}
