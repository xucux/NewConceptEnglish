import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// 统一头像展示：
/// - 登录且有云端头像：请求 `<server>/api/v1/me/avatar?v=<version>`（带 Bearer 令牌）；
/// - 否则使用本地头像 data URL；
/// - 缺失或加载失败时回退内置 SVG 头像。
class AvatarImage extends StatelessWidget {
  const AvatarImage({
    super.key,
    this.cloudUrl,
    this.token = '',
    this.localDataUrl,
    this.size = 64,
    this.semanticLabel = '用户头像',
  });

  final String? cloudUrl;
  final String token;
  final String? localDataUrl;
  final double size;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Widget fallback = SvgPicture.asset(
      'assets/avatar/local_avatar.svg',
      width: size,
      height: size,
      semanticsLabel: semanticLabel,
      fit: BoxFit.cover,
    );

    Widget? image;
    if (cloudUrl != null && cloudUrl!.isNotEmpty && token.isNotEmpty) {
      image = Image.network(
        cloudUrl!,
        headers: <String, String>{'Authorization': 'Bearer $token'},
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      );
    } else if (localDataUrl != null &&
        localDataUrl!.startsWith('data:image/')) {
      try {
        final Uint8List bytes = base64Decode(
          localDataUrl!.substring(localDataUrl!.indexOf(',') + 1),
        );
        image = Image.memory(
          bytes,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => fallback,
        );
      } catch (_) {
        image = null;
      }
    }

    return Container(
      width: size + 4,
      height: size + 4,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: scheme.primary.withValues(alpha: 0.35),
          width: 2,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: ClipOval(child: image ?? fallback),
    );
  }
}
