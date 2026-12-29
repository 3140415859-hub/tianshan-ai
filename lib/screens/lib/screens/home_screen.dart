
import 'package:flutter/material.dart';

import '../services/storage_service.dart';
import 'chat_screen.dart';
import 'settings_screen.dart';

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
    setState(() => _personality = value);
  }

  Future<void> _changeLanguage(String value) async {
    await widget.storage.saveLanguage(value);
    if (!mounted) return;
    setState(() => _language = value);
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

  void _openChat() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatScreen(storage: widget.storage),
      ),
    );
  }

  void _openSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SettingsScreen(storage: widget.storage),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '天山 AI',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: _openSettings,
            icon: const Icon(Icons.settings_outlined),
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
            const Text(
              '你好，欢迎来到天山 AI',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              '你的智能伙伴，始终与你同行。',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            FilledButton.icon(
              onPressed: _openChat,
              icon: const Icon(Icons.chat_bubble_outline),
              label: const Text('开始聊天'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                backgroundColor: const Color(0xFF168C78),
              ),
            ),
            const SizedBox(height: 28),
            const Text(
              'AI 性格',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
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
            const SizedBox(height: 22),
            const Text(
              '交流语言',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _language,
              decoration: const InputDecoration(
                labelText: '选择语言',
                prefixIcon: Icon(Icons.language),
              ),
              items: const [
                DropdownMenuItem(value: 'zh', child: Text('简体中文')),
                DropdownMenuItem(value: 'ug', child: Text('维吾尔语')),
                DropdownMenuItem(value: 'en', child: Text('English')),
              ],
              onChanged: (value) {
                if (value != null) _changeLanguage(value);
              },
            ),
            const SizedBox(height: 20),
            Card(
              child: ListTile(
                leading: const Icon(Icons.psychology_outlined),
                title: const Text('当前 AI 性格'),
                subtitle: Text(_personalityName),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.key_outlined),
                title: const Text('API Key 设置'),
                subtitle: const Text('配置 AI 服务连接'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: _openSettings,
              ),
            ),
          ],
        ),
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
        leading: Icon(icon, color: const Color(0xFF168C78)),
        title: Text(title),
        subtitle: Text(description),
        trailing: selected
            ? const Icon(
                Icons.check_circle,
                color: Color(0xFF168C78),
              )
            : const Icon(Icons.circle_outlined),
        onTap: () => _changePersonality(value),
      ),
    );
  }
}
