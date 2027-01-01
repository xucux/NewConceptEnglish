import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/books/presentation/book_detail_page.dart';
import '../features/books/presentation/books_page.dart';
import '../features/backup/presentation/backup_page.dart';
import '../features/downloads/presentation/downloads_page.dart';
import '../features/lesson/domain/lesson_tab.dart';
import '../features/lesson/presentation/lesson_page.dart';
import '../features/lesson/presentation/playback_settings_page.dart';
import '../features/me/presentation/agreement_page.dart';
import '../features/me/presentation/appearance_settings_page.dart';
import '../features/me/presentation/feedback_page.dart';
import '../features/me/presentation/me_page.dart';
import '../features/me/presentation/settings_page.dart';
import '../features/models/presentation/models_page.dart';
import '../features/sync/presentation/sync_page.dart';
import '../features/shadowing/presentation/shadowing_page.dart';
import '../features/words/presentation/wordbook_page.dart';
import '../features/practice/presentation/practice_page.dart';
import '../features/practice/presentation/practice_result_page.dart';
import '../features/practice/presentation/practice_review_page.dart';
import '../features/practice/presentation/practice_session_page.dart';
import '../features/practice/presentation/practice_stats_page.dart';
import '../features/practice/presentation/practice_wrong_page.dart';
import 'app_shell.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'root',
);

/// 每次创建一棵独立的路由树（便于测试隔离）。
GoRouter createAppRouter({String initialLocation = '/books'}) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: initialLocation,
    routes: <RouteBase>[
      // 底部 3 Tab：课程 / 练习 / 我的（v0.2 确认，可继续扩展分支）
      StatefulShellRoute.indexedStack(
        builder:
            (
              BuildContext context,
              GoRouterState state,
              StatefulNavigationShell navigationShell,
            ) => AppShell(navigationShell: navigationShell),
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/books',
                builder: (BuildContext context, GoRouterState state) =>
                    const BooksPage(),
                routes: <RouteBase>[
                  GoRoute(
                    path: ':bookId',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (BuildContext context, GoRouterState state) =>
                        BookDetailPage(
                          bookId:
                              int.tryParse(
                                state.pathParameters['bookId'] ?? '',
                              ) ??
                              0,
                        ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/practice',
                builder: (BuildContext context, GoRouterState state) =>
                    const PracticePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/me',
                builder: (BuildContext context, GoRouterState state) =>
                    const MePage(),
              ),
            ],
          ),
        ],
      ),
      // 离线资源管理：全屏
      GoRoute(
        path: '/downloads',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (BuildContext context, GoRouterState state) => DownloadsPage(
          initialTab: switch (state.uri.queryParameters['tab']) {
            'downloads' => 1,
            'local' => 2,
            _ => 0,
          },
        ),
      ),
      // 课文页：全屏（盖住底部 Tab）；支持 ?tab=sentences|words|practice 与 ?autoplay=1
      GoRoute(
        path: '/lesson/:bookId/:lessonId',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (BuildContext context, GoRouterState state) => LessonPage(
          bookId: int.tryParse(state.pathParameters['bookId'] ?? '') ?? 0,
          lessonId: int.tryParse(state.pathParameters['lessonId'] ?? '') ?? 0,
          autoPlay: state.uri.queryParameters['autoplay'] == '1',
          initialTab: lessonTabFromQuery(state.uri.queryParameters['tab']),
        ),
      ),
      // 默认播放设置（与课文页设置面板共用偏好存储）
      GoRoute(
        path: '/settings/playback',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (BuildContext context, GoRouterState state) =>
            const PlaybackSettingsPage(),
      ),
      // 设置一级菜单 + 外观与字体二级页
      GoRoute(
        path: '/settings',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (BuildContext context, GoRouterState state) =>
            const SettingsPage(),
      ),
      GoRoute(
        path: '/settings/appearance',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (BuildContext context, GoRouterState state) =>
            const AppearanceSettingsPage(),
      ),
      // 单词本
      GoRoute(
        path: '/words',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (BuildContext context, GoRouterState state) =>
            const WordbookPage(),
      ),
      // 本地数据备份与恢复
      GoRoute(
        path: '/backup',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (BuildContext context, GoRouterState state) =>
            const BackupPage(),
      ),
      // 账号与云端同步（可选：开启服务端托管后同步学习数据）
      GoRoute(
        path: '/sync',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (BuildContext context, GoRouterState state) =>
            const SyncPage(),
      ),
      // M4 练习中心子页面（全屏）：复习队列 / 错题本 / 答题页 / 结果页 / 学习统计
      GoRoute(
        path: '/practice/review',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (BuildContext context, GoRouterState state) =>
            const PracticeReviewPage(),
      ),
      GoRoute(
        path: '/practice/wrong',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (BuildContext context, GoRouterState state) =>
            const PracticeWrongPage(),
      ),
      GoRoute(
        path: '/practice/session/:sessionId',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (BuildContext context, GoRouterState state) =>
            PracticeSessionPage(
              sessionId:
                  int.tryParse(state.pathParameters['sessionId'] ?? '') ?? 0,
            ),
      ),
      GoRoute(
        path: '/practice/result/:sessionId',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (BuildContext context, GoRouterState state) =>
            PracticeResultPage(
              sessionId:
                  int.tryParse(state.pathParameters['sessionId'] ?? '') ?? 0,
            ),
      ),
      GoRoute(
        path: '/stats',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (BuildContext context, GoRouterState state) =>
            const PracticeStatsPage(),
      ),
      // M5：端侧 ASR 模型中心
      GoRoute(
        path: '/models',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (BuildContext context, GoRouterState state) =>
            const ModelsPage(),
      ),
      // M5：意见反馈 / 用户协议
      GoRoute(
        path: '/feedback',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (BuildContext context, GoRouterState state) =>
            const FeedbackPage(),
      ),
      GoRoute(
        path: '/agreement',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (BuildContext context, GoRouterState state) =>
            const AgreementPage(),
      ),
      // M5：跟读练习（原音 → 录音 → 评分 → 逐词高亮 / 回放对比）
      GoRoute(
        path: '/shadowing/:bookId/:lessonId/:seq',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (BuildContext context, GoRouterState state) => ShadowingPage(
          bookId: int.tryParse(state.pathParameters['bookId'] ?? '') ?? 0,
          lessonId: int.tryParse(state.pathParameters['lessonId'] ?? '') ?? 0,
          seq: int.tryParse(state.pathParameters['seq'] ?? '') ?? 0,
        ),
      ),
    ],
  );
}

final Provider<GoRouter> appRouterProvider = Provider<GoRouter>((Ref ref) {
  final GoRouter router = createAppRouter();
  ref.onDispose(router.dispose);
  return router;
});
