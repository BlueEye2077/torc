import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

class TorcScanImage extends StatelessWidget {
  final String imagePath;
  final BoxFit fit;
  final int? cacheWidth;
  final bool gaplessPlayback;
  final bool excludeFromSemantics;
  final ImageErrorWidgetBuilder? errorBuilder;

  const TorcScanImage({
    super.key,
    required this.imagePath,
    this.fit = BoxFit.cover,
    this.cacheWidth,
    this.gaplessPlayback = true,
    this.excludeFromSemantics = false,
    this.errorBuilder,
  });

  static const int _maxCachedEntries = 40;
  static final Map<String, Uint8List> _decodedDataUrlCache =
      <String, Uint8List>{};

  static Uint8List? _decodeDataUrl(String dataUrl) {
    final Uint8List? cached = _decodedDataUrlCache.remove(dataUrl);
    if (cached != null) {
      // Re-insert at the end to maintain simple LRU order.
      _decodedDataUrlCache[dataUrl] = cached;
      return cached;
    }

    final int commaIndex = dataUrl.indexOf(',');
    if (commaIndex == -1 || commaIndex + 1 >= dataUrl.length) return null;

    try {
      final Uint8List bytes = base64Decode(dataUrl.substring(commaIndex + 1));
      if (_decodedDataUrlCache.length >= _maxCachedEntries) {
        _decodedDataUrlCache.remove(_decodedDataUrlCache.keys.first);
      }
      _decodedDataUrlCache[dataUrl] = bytes;
      return bytes;
    } catch (_) {
      return null;
    }
  }

  Widget _buildFallback(BuildContext context) {
    if (errorBuilder != null) {
      return errorBuilder!(context, const FormatException('Invalid image'), null);
    }
    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    if (imagePath.isEmpty) {
      return _buildFallback(context);
    }

    if (imagePath.startsWith('data:image/')) {
      final Uint8List? bytes = _decodeDataUrl(imagePath);
      if (bytes == null) return _buildFallback(context);
      return Image.memory(
        bytes,
        fit: fit,
        cacheWidth: cacheWidth,
        gaplessPlayback: gaplessPlayback,
        excludeFromSemantics: excludeFromSemantics,
        errorBuilder: errorBuilder,
      );
    }

    if (imagePath.startsWith('assets/')) {
      return Image.asset(
        imagePath,
        fit: fit,
        cacheWidth: cacheWidth,
        gaplessPlayback: gaplessPlayback,
        excludeFromSemantics: excludeFromSemantics,
        errorBuilder: errorBuilder,
      );
    }

    return Image.network(
      imagePath,
      fit: fit,
      cacheWidth: cacheWidth,
      gaplessPlayback: gaplessPlayback,
      excludeFromSemantics: excludeFromSemantics,
      errorBuilder: errorBuilder,
    );
  }
}
