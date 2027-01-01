import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'widgets/lesson_sheets.dart';

/// 默认播放设置页（/settings/playback）：与课文页设置面板共用同一偏好存储。
class PlaybackSettingsPage extends ConsumerWidget {
  const PlaybackSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('播放设置')),
      body: const SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: PlaybackSettingsPanel(),
          ),
        ),
      ),
    );
  }
}
