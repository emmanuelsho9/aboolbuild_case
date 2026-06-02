import 'dart:io';

import 'package:adool_build/core/theme/app_colors.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.initials,
    this.photoUrl,
    this.localImagePath,
    this.radius = 52,
    this.showCameraButton = true,
    this.isUploading = false,
    this.onCameraTap,
  });

  final String initials;
  final String? photoUrl;
  final String? localImagePath;
  final double radius;
  final bool showCameraButton;
  final bool isUploading;
  final VoidCallback? onCameraTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        CircleAvatar(
          radius: radius,
          backgroundColor: AppColors.primary.withValues(alpha: 0.12),
          backgroundImage: _imageProvider,
          child: _imageProvider == null
              ? Text(
                  initials,
                  style: TextStyle(
                    fontSize: radius * 0.62,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                )
              : null,
        ),
        if (isUploading)
          Positioned.fill(
            child: CircleAvatar(
              radius: radius,
              backgroundColor: Colors.black26,
              child: const CircularProgressIndicator(color: Colors.white),
            ),
          ),
        if (showCameraButton && onCameraTap != null)
          GestureDetector(
            onTap: isUploading ? null : onCameraTap,
            child: Container(
              width: 34,
              height: 34,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.camera_alt,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
      ],
    );
  }

  ImageProvider? get _imageProvider {
    if (localImagePath != null &&
        localImagePath!.isNotEmpty &&
        !kIsWeb &&
        File(localImagePath!).existsSync()) {
      return FileImage(File(localImagePath!));
    }

    if (photoUrl != null && photoUrl!.isNotEmpty) {
      return NetworkImage(photoUrl!);
    }

    return null;
  }
}
