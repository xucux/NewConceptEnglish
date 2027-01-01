import 'dart:io';

import 'package:flutter/material.dart';

/// 书册封面：优先读取随资源包导入的本地封面（离线），其次联网加载封面 URL，
/// 失败/无图时显示渐变占位（主题色 + 书名首字）。
class BookCover extends StatelessWidget {
  const BookCover({
    super.key,
    this.url,
    this.coverPath,
    required this.label,
    this.width = 76,
    this.height = 100,
    this.radius = 12,
  });

  /// 远端封面地址（旧资源包或 manifest 用）。
  final String? url;

  /// 随资源包导入的本地封面绝对路径（dataVersion ≥ 6）。
  final String? coverPath;

  final String label;
  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Widget fallback = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[scheme.primaryContainer, scheme.secondaryContainer],
        ),
      ),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            Icons.auto_stories_outlined,
            size: width * 0.34,
            color: scheme.onPrimaryContainer,
          ),
          const SizedBox(height: 4),
          Text(
            _shortLabel(label),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: scheme.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );

    final String? localPath = coverPath;
    if (localPath != null && localPath.isNotEmpty) {
      final File file = File(localPath);
      if (file.existsSync()) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: Image.file(
            file,
            width: width,
            height: height,
            fit: BoxFit.cover,
            cacheWidth: (width * 3).round(),
            filterQuality: FilterQuality.medium,
            errorBuilder:
                (BuildContext context, Object error, StackTrace? stackTrace) =>
                    fallback,
          ),
        );
      }
    }

    final String? imageUrl = url;
    if (imageUrl == null || !imageUrl.startsWith('http')) {
      return fallback;
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.network(
        imageUrl,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder:
            (BuildContext context, Object error, StackTrace? stackTrace) =>
                fallback,
        loadingBuilder:
            (BuildContext context, Widget child, ImageChunkEvent? progress) =>
                progress == null ? child : fallback,
      ),
    );
  }

  String _shortLabel(String name) =>
      name.length <= 3 ? name : name.substring(0, 3);
}
