import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_appearance.dart';
import '../core/theme/app_theme.dart';
import '../features/sync/application/sync_controller.dart';
import 'router.dart';

/// 应用根组件。回到前台时触发一次静默自动同步（仅在开启云端托管并登录后生效，默认节流 60s）。
class NceApp extends ConsumerStatefulWidget {
  const NceApp({super.key});

  @override
  ConsumerState<NceApp> createState() => _NceAppState();
}

class _NceAppState extends ConsumerState<NceApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(
        ref
            .read(syncControllerProvider.notifier)
            .autoSync()
            .catchError((Object _) {}),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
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
