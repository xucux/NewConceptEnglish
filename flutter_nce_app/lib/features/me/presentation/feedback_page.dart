import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/storage_providers.dart';
import '../application/version_check.dart';

/// 意见反馈：离线表单，提交后保存到本机（不联网上传），可一键复制反馈文本。
class FeedbackPage extends ConsumerStatefulWidget {
  const FeedbackPage({super.key});

  @override
  ConsumerState<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends ConsumerState<FeedbackPage> {
  static const List<String> _types = <String>[
    '功能建议',
    '内容纠错',
    '播放/音频问题',
    '跟读评分反馈',
    '其他',
  ];
  final TextEditingController _content = TextEditingController();
  final TextEditingController _contact = TextEditingController();
  String _type = _types.first;
  bool _submitting = false;
  List<Map<String, dynamic>> _history = const <Map<String, dynamic>>[];

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() {
      if (!mounted) return;
      setState(() {
        _history = FeedbackStore(ref.read(sharedPreferencesProvider)).loadAll();
      });
    });
  }

  @override
  void dispose() {
    _content.dispose();
    _contact.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final String content = _content.text.trim();
    if (content.length < 5) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('请至少填写 5 个字的反馈内容')));
      return;
    }
    setState(() => _submitting = true);
    final String contact = _contact.text.trim();
    final FeedbackStore store = FeedbackStore(
      ref.read(sharedPreferencesProvider),
    );
    await store.append(type: _type, content: content, contact: contact);
    if (!mounted) return;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    setState(() {
      _submitting = false;
      _history = store.loadAll();
      _content.clear();
      _contact.clear();
    });
    final String text =
        '【$_type】$content${contact.isEmpty ? '' : '\n联系方式：$contact'}';
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('反馈已记录'),
        content: Text(
          '已保存到本机（共 ${_history.length} 条）。\n当前版本为离线记录，可复制以下内容发送给开发者：\n\n$text',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('关闭'),
          ),
          FilledButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: text));
              if (ctx.mounted) {
                Navigator.of(ctx).pop();
                messenger.showSnackBar(
                  const SnackBar(content: Text('已复制反馈内容')),
                );
              }
            },
            icon: const Icon(Icons.copy, size: 18),
            label: const Text('复制内容'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('意见反馈')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: <Widget>[
          Text(
            '反馈内容仅保存在本机，不会自动上传；可复制后通过邮件/群聊发送给开发者。',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          Text('反馈类型', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final String t in _types)
                ChoiceChip(
                  label: Text(t),
                  selected: _type == t,
                  onSelected: (_) => setState(() => _type = t),
                ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _content,
            minLines: 5,
            maxLines: 10,
            maxLength: 1000,
            decoration: const InputDecoration(
              labelText: '反馈内容（必填）',
              hintText: '请描述遇到的问题、复现步骤或建议…',
              border: OutlineInputBorder(),
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _contact,
            decoration: const InputDecoration(
              labelText: '联系方式（选填）',
              hintText: '邮箱 / 微信 / QQ，方便回复',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _submitting ? null : _submit,
            icon: const Icon(Icons.send_outlined),
            label: Text(_submitting ? '正在保存…' : '提交反馈'),
          ),
          const SizedBox(height: 24),
          if (_history.isNotEmpty) ...<Widget>[
            Text('本机反馈记录', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            for (final Map<String, dynamic> item in _history.take(10))
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  dense: true,
                  title: Text('【${item['type']}】${item['content']}'),
                  subtitle: Text(
                    '${item['createdAt']}${(item['contact'] ?? '').toString().isEmpty ? '' : ' · 联系方式：${item['contact']}'}',
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
