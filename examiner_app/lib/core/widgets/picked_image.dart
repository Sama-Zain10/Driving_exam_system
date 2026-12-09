
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class PickedImage extends StatelessWidget {
  final String path;
  final BoxFit fit;

  const PickedImage({
    super.key,
    required this.path,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    if (path.isEmpty) {
      return _buildPlaceholder();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: kIsWeb
          ? Image.network(
              path,
              fit: fit,
              width: double.infinity,
              height: double.infinity,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;

                return _buildLoading();
              },
              errorBuilder: (context, error, stackTrace) {
                return _buildPlaceholder();
              },
            )
          : Image.file(
              File(path),
              fit: fit,
              width: double.infinity,
              height: double.infinity,
              errorBuilder: (context, error, stackTrace) {
                return _buildPlaceholder();
              },
            ),
    );
  }

  Widget _buildLoading() {
    return Container(
      color: const Color(0xFFF5F7FB),
      alignment: Alignment.center,
      child: const SizedBox(
        width: 26,
        height: 26,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          color: Color(0xFF18A999),
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: const Color(0xFFF5F7FB),
      alignment: Alignment.center,
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.image_not_supported_outlined,
            size: 38,
            color: Color(0xFF9AA8B8),
          ),
          SizedBox(height: 6),
          Text(
            'Image unavailable',
            style: TextStyle(
              color: Color(0xFF718096),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
