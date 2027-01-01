import 'package:flutter/material.dart';

import '../../../core/constants.dart';

/// 用户协议与资源/隐私说明（离线文本页）。
class AgreementPage extends StatelessWidget {
  const AgreementPage({super.key});

  static const List<({String title, String body})> _sections =
      <({String title, String body})>[
        (
          title: '一、应用说明',
          body:
              '本应用为英语学习辅助工具，提供课文播放、单词学习、练习与跟读评分等功能。'
              '应用本身不内置任何课程音频与课文，需由用户通过本地资源包（zip）或局域网资源服务自行导入。',
        ),
        (
          title: '二、资源来源与版权',
          body:
              '课文、音频与译文等学习资源的版权归原作者及出版方所有。'
              '请仅将本应用用于个人学习，不要公开传播资源包；分享仅限小范围内部测试。'
              '如相关权利人认为存在不当使用，请联系开发者删除。',
        ),
        (
          title: '三、数据与隐私',
          body:
              '应用默认以本地账户模式运行：学习进度、练习记录、跟读评分与意见反馈均仅保存在本机数据库中，不会自动上传。'
              '麦克风仅在用户主动点击「开始跟读」时使用，用于录制朗读并进行本地评分；'
              '录音文件保存在应用临时目录，删除应用或清理缓存后即被移除。'
              '应用需要的权限：网络（下载资源包与模型、可选的账号与同步）、麦克风（跟读录音，可选）。',
        ),
        (
          title: '四、可选的云端托管与同步',
          body:
              '你可以在「我的 → 设置 → 账号与同步」自行填写并开启服务端托管：开启后需在该服务器注册或登录账号，'
              '随后学习进度、学习会话、单词复习、练习作答、错题本、练习会话、跟读评分与单词本这 8 类学习数据会同步到你填写的服务器。'
              '外观/播放等设备偏好、资源包、模型文件、跟读录音与下载记录不会上传；关闭托管、退出登录或注销云端账号后不再上传，'
              '本机学习数据仍保留。云同步遵循你与所填服务器运营者之间的约定，请仅使用你信任的自建或授权服务器。',
        ),
        (
          title: '五、端侧模型',
          body:
              '实时对齐、跟读评分与单词朗读（语音合成）模型按需下载，不随安装包分发；下载后保存在应用私有目录，'
              '可在「我的 → 设置 → 模型中心」中停用、删除或重新校验。模型由 sherpa-onnx 开源推理引擎运行，'
              '模型文件来自公开的开源发布（如 Zipformer 英文 ASR 模型、Kokoro 中英双语 TTS 模型，'
              '后者采用 Apache-2.0 许可）。',
        ),
        (
          title: '六、评分说明',
          body:
              '跟读评分为基于语音识别文本、朗读时长与录音流利度的参考分（文本准确度 0–60、'
              '完整度 0–20、流利度 0–20），不等同于专业发音评测，不作为任何考试或认证依据。',
        ),
        (
          title: '七、开源组件与字体',
          body:
              '本应用使用 Flutter、drift、just_audio、audio_session、flutter_tts、record、'
              'sherpa-onnx、dio、go_router、riverpod、freezed、archive 等开源组件；'
              '随包内置开源字体：霞鹜文楷 LXGW WenKai Lite、思源黑体 Noto Sans SC、'
              '思源宋体 Noto Serif SC、得意黑 Smiley Sans（SIL OFL 1.1）与阿里巴巴普惠体 3.0'
              '（免费商用授权，未修改原字体文件）。其许可信息可通过系统「开源许可」页面查看。',
        ),
        (
          title: '八、免责声明',
          body:
              '本应用按现状提供，不对学习效果作出保证；因用户自行导入的资源质量、'
              '设备兼容性等原因造成的使用问题，请通过意见反馈告知我们。',
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('用户协议与隐私说明')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: <Widget>[
          Text(
            '生效日期：2026-12-29 · 版本 $kAppVersion',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          for (final section in _sections) ...<Widget>[
            Text(
              section.title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              section.body,
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.6),
            ),
            const SizedBox(height: 16),
          ],
          OutlinedButton.icon(
            onPressed: () => showLicensePage(
              context: context,
              applicationName: kAppName,
              applicationVersion: kAppVersion,
            ),
            icon: const Icon(Icons.description_outlined),
            label: const Text('查看开源许可'),
          ),
        ],
      ),
    );
  }
}
