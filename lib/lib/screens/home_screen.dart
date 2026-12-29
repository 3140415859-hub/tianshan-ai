
import 'package:flutter/material.dart';

import '../services/storage_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.storage,
  });

  final StorageService storage;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _personality = 'friend';
  String _language = 'zh';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final personality = await widget.storage.getPersonality();
    final language = await widget.storage.getLanguage();

    if (!mounted) return;

    setState(() {
      _personality = personality;
      _language = language;
    });
  }

  Future<void> _changePersonality(String value) async {
    await widget.storage.savePersonality(value);

    if (!mounted) return;

    setState(() {
      _personality = value;
    });
  }

  Future<void> _changeLanguage(String value) async {
    await widget.storage.saveLanguage(value);

    if (!mounted) return;

    setState(() {
      _language = value;
    });
  }

  String get _personalityName {
    switch (_personality) {
      case 'patientTeacher':
        return '耐心导师';
      case 'knowledgeGuide':
        return '知识向导';
      default:
        return '知心朋友';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          '天山 AI',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            onPressed: () {
              _showSettings(context);
            },
            icon: const Icon(Icons.settings_outlined),
            tooltip: '设置',
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 20),
            Center(
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: const Color(0xFFDCF1E9),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Icon(
                  Icons.landscape_outlined,
                  size: 58,
                  color: Color(0xFF168C78),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Center(
              child: Text(
                '你好，欢迎来到天山 AI',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              '你的智能伙伴，始终与你同行。',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 35),
            _sectionTitle('AI 性格'),
            const SizedBox(height: 12),
            _personalityCard(
              title: '知心朋友',
              description: '自然交流，倾听你的想法。',
              value: 'friend',
              icon: Icons.favorite_outline,
            ),
            _personalityCard(
              title: '耐心导师',
              description: '循序渐进，帮助你理解知识。',
              value: 'patientTeacher',
              icon: Icons.school_outlined,
            ),
            _personalityCard(
              title: '知识向导',
              description: '清晰分析，探索更多知识。',
              value: 'knowledgeGuide',
              icon: Icons.auto_stories_outlined,
            ),
            const SizedBox(height: 28),
            _sectionTitle('交流语言'),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _language,
              decoration: const InputDecoration(
                labelText: '选择语言',
                prefixIcon: Icon(Icons.language),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'zh',
                  child: Text('简体中文'),
                ),
                DropdownMenuItem(
                  value: 'ug',
                  child: Text('维吾尔语'),
                ),
                DropdownMenuItem(
                  value: 'en',
                  child: Text('English'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  _changeLanguage(value);
                }
              },
            ),
            const SizedBox(height: 28),
            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.chat_bubble_outline,
                  color: Color(0xFF168C78),
                ),
                title: const Text('当前 AI 性格'),
                subtitle: Text(_personalityName),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  _showPersonalityInfo(context);
                },
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _personalityCard({
    required String title,
    required String description,
    required String value,
    required IconData icon,
  }) {
    final selected = _personality == value;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(
          icon,
          color: const Color(0xFF168C78),
        ),
        title: Text(title),
        subtitle: Text(description),
        trailing: selected
            ? const Icon(
                Icons.check_circle,
                color: Color(0xFF168C78),
              )
            : const Icon(Icons.circle_outlined),
        onTap: () {
          _changePersonality(value);
        },
      ),
    );
  }

  void _showSettings(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('设置'),
          content: const Text(
            'API 密钥设置和其他功能将在后续版本中完善。',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('关闭'),
            ),
          ],
        );
      },
    );
  }

  void _showPersonalityInfo(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('AI 性格'),
          content: Text('当前选择：$_personalityName'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('知道了'),
            ),
          ],
        );
      },
    );
  }
}
