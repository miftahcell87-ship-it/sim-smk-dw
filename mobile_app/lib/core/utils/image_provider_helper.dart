import 'dart:convert';
import 'package:flutter/material.dart';

/// Resolves a URL, local path, asset, or base64 data URI into a Flutter ImageProvider.
ImageProvider? resolveImageProvider(String? urlOrBase64) {
  if (urlOrBase64 == null) return null;
  final trimmed = urlOrBase64.trim();
  if (trimmed.isEmpty || trimmed == 'null' || trimmed == 'undefined' || trimmed == '-') return null;
  if (trimmed.startsWith('data:image')) {
    try {
      final base64Content = trimmed.contains(',') ? trimmed.split(',').last : trimmed;
      return MemoryImage(base64Decode(base64Content));
    } catch (_) {
      return null;
    }
  }
  if (trimmed.startsWith('http://') || trimmed.startsWith('https://') || trimmed.startsWith('/') || trimmed.startsWith('assets/')) {
    if (trimmed.startsWith('assets/')) {
      return AssetImage(trimmed);
    }
    return NetworkImage(trimmed);
  }
  return null;
}

