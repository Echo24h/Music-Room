// lib/core/presentation/widgets/hydrated_image.dart
import 'dart:io';
import 'package:flutter/material.dart';
import '../contracts/_contracts.dart';

class HydratedImage extends StatelessWidget {
  final String? relativePath;
  final IAssetStorageRepository storage;
  final WidgetBuilder? placeholderBuilder;
  final double? width;
  final double? height;
  final BoxFit fit;

  const HydratedImage({
    super.key,
    required this.relativePath,
    required this.storage,
    this.placeholderBuilder,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    if (relativePath == null) {
      return _buildPlaceholder(context);
    }

    final absolutePath = storage.getAbsolutePath(relativePath!);
    final file = File(absolutePath);

    return Image.file(
      file,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) => _buildPlaceholder(context),
    );
  }

  Widget _buildPlaceholder(BuildContext context) {
    if (placeholderBuilder != null) {
      return placeholderBuilder!(context);
    }
    return SizedBox(
      width: width,
      height: height,
      child: const Center(child: CircularProgressIndicator.adaptive()),
    );
  }
}