import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_appearance.dart';
import '../core/theme/app_theme.dart';
import 'router.dart';

/// 应用根组件。
class NceApp extends ConsumerWidget {
  const NceApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GoRouter router = ref.watch(appRouterProvider);
    final AppAppearance appearance = ref.watch(appearanceProvider);
    return MaterialApp.router(
      title: '新概念英语学习',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(
        style: appearance.style,
        brightness: Brightness.light,
        font: appearance.font,
      ),
      darkTheme: AppTheme.build(
        style: appearance.style,
        brightness: Brightness.dark,
        font: appearance.font,
      ),
      themeMode: appearance.themeMode,
      routerConfig: router,
    );
  }
}
