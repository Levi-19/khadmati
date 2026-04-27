import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../data/supabase/supabase_client_provider.dart';

/// Checks whether [value] looks like a Supabase Storage object path
/// (e.g. `userId/avatar_123.jpg`).
///
/// Returns `false` for local file paths, asset paths, and full URLs.
bool isStorageObjectPath(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return false;
  if (trimmed.startsWith('assets/')) return false;
  if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
    return false;
  }
  if (trimmed.startsWith('/') || trimmed.startsWith(r'\\')) return false;
  if (trimmed.contains(':\\') || trimmed.contains(':/')) return false;
  return trimmed.contains('/');
}

/// Checks whether [value] looks like a local file system path.
bool isLocalFilePath(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return false;
  if (trimmed.startsWith('assets/')) return false;
  if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
    return false;
  }
  if (isStorageObjectPath(trimmed)) return false;
  return trimmed.contains(':\\') ||
      trimmed.startsWith('/') ||
      trimmed.startsWith(r'\\');
}

/// Resolves [imagePath] to a public URL.
///
/// - If [imagePath] is already a URL, returns it as-is.
/// - If [imagePath] is a Supabase Storage object path, builds its public URL
///   using [bucket].
/// - Otherwise returns `null`.
String? resolveImageUrl(String imagePath, {required String bucket}) {
  final trimmed = imagePath.trim();
  if (trimmed.isEmpty) return null;
  if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
    return trimmed;
  }
  if (isStorageObjectPath(trimmed)) {
    return SupabaseClientProvider.client.storage
        .from(bucket)
        .getPublicUrl(trimmed);
  }
  return null;
}

/// Extracts the file extension from a path. Falls back to `.jpg`.
String fileExtensionFromPath(String path) {
  final clean = path.split('?').first;
  final dotIndex = clean.lastIndexOf('.');
  if (dotIndex < 0 || dotIndex == clean.length - 1) return '.jpg';
  final ext = clean.substring(dotIndex).toLowerCase();
  if (ext.length > 6) return '.jpg';
  return ext;
}

/// Builds an image widget that handles all path types:
/// asset paths, Supabase Storage paths, full URLs, and local files.
///
/// [bucket] is the Supabase Storage bucket (e.g. `'avatars'`,
/// `'worker-portfolio'`, `'chat-attachments'`).
Widget buildImageByPath(
  String imagePath, {
  required String bucket,
  double? width,
  double? height,
  BoxFit fit = BoxFit.cover,
  Color accentColor = const Color(0xFF0D5C63),
  Widget? placeholder,
  Widget? errorWidget,
}) {
  final path = imagePath.trim();
  final fallback = errorWidget ?? const Icon(Icons.broken_image_outlined);

  if (path.isEmpty) {
    return placeholder ?? Icon(Icons.person, size: 50, color: accentColor);
  }

  if (path.startsWith('assets/')) {
    return Image.asset(
      path,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, __, ___) => fallback,
    );
  }

  final imageUrl = resolveImageUrl(path, bucket: bucket);
  if (imageUrl != null) {
    return CachedNetworkImage(
      imageUrl: imageUrl,
      width: width,
      height: height,
      fit: fit,
      fadeInDuration: const Duration(milliseconds: 120),
      placeholder:
          (_, __) => Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: accentColor,
            ),
          ),
      errorWidget: (_, __, ___) => fallback,
    );
  }

  return Image.file(
    File(path),
    width: width,
    height: height,
    fit: fit,
    errorBuilder: (_, __, ___) => fallback,
  );
}
