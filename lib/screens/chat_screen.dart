
import 'package:flutter/material.dart';

import '../models/chat_message.dart';
import '../models/ai_personality.dart';
import '../services/ai_service.dart';
import '../services/storage_service.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.storage,
  });

  final StorageService storage;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final AiService _aiService = AiService();

  List<ChatMessage> _messages = [];
  bool _loading = true;
  bool _sending = false;

  AiPersonality _personality = AiPersonality.friend;

  @override
  void initState() {
    super.initState();
    _loadChat();
  }

  Future<void> _loadChat() async {
    final messages = await widget.storage.loadMessages();
    final personalityValue = await widget.storage.getPersonality();

    if (!mounted) return;

    setState(() {
      _messages = messages;
      _personality = AiPersonality.values.firstWhere(
        (item) => item.name == personalityValue,
        orElse: () => AiPersonality.friend,
      );
      _loading = false;
    });
  }

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();

    if (text.isEmpty || _sending) return;

    final apiKey = await widget.storage.getApiKey();

    if (apiKey == null || apiKey.trim().isEmpty) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('请先在设置中配置智谱 AI API Key。'),
        ),
      );
      return;
    }

    final userMessage = ChatMessage(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      content: text,
      role: MessageRole.user,
      createdAt: DateTime.now(),
    );

    setState(() {
      _messages = [..._messages, userMessage];
      _sending = true;
      _controller.clear();
    });

    await widget.storage.saveMessages(_messages);
    _scrollToBottom();

    try {
      final answer = await _aiService.sendMessage(
        apiKey: apiKey,
        history: _messages,
        personality: _personality,
      );

      if (!mounted) return;

      final assistantMessage = ChatMessage(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        content: answer,
        role: MessageRole.assistant,
        createdAt: DateTime.now(),
      );

      setState(() {
        _messages = [..._messages, assistantMessage];
      });

      await widget.storage.saveMessages(_messages);
      _scrollToBottom();
    } on AiServiceException catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('发送失败，请检查网络后重试。'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _sending = false;
        });
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;

      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _aiService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('天山 AI'),
        actions: [
          PopupMenuButton<AiPersonality>(
            tooltip: '切换 AI 性格',
            initialValue: _personality,
            onSelected: (value) async {
              setState(() {
                _personality = value;
              });

              await widget.storage.savePersonality(value.name);
            },
            itemBuilder: (context) {
              return AiPersonality.values.map((personality) {
                return PopupMenuItem(
                  value: personality,
                  child: Text(personality.title),
                );
              }).toList();
            },
            icon: const Icon(Icons.psychology_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: _loading
                  ? const Center(
                      child: CircularProgressIndicator(),
                    )
                  : _messages.isEmpty
                      ? const Center(
                          child: Text(
                            '你好！我是天山 AI。\n今天想聊些什么？',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 18),
                          ),
                        )
                      : ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.all(16),
                          itemCount: _messages.length,
                          itemBuilder: (context, index) {
                            final message = _messages[index];
                            final isUser = message.isUser;

                            return Align(
                              alignment: isUser
                                  ? Alignment.centerRight
                                  : Alignment.centerLeft,
                              child: Container(
                                constraints: BoxConstraints(
                                  maxWidth:
                                      MediaQuery.of(context).size.width * 0.8,
                                ),
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: isUser
                                      ? const Color(0xFF168C78)
                                      : const Color(0xFFEAF1EE),
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Text(
                                  message.content,
                                  style: TextStyle(
                                    color: isUser
                                        ? Colors.white
                                        : const Color(0xFF183C48),
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
            ),
            if (_sending)
              const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Text(
                  '天山 AI 正在思考...',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(color: Color(0xFFE5EAE7)),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      minLines: 1,
                      maxLines: 5,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendMessage(),
                      decoration: InputDecoration(
                        hintText: '给天山 AI 发消息...',
                        filled: true,
                        fillColor: const Color(0xFFF3F6F4),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _sending ? null : _sendMessage,
                    icon: const Icon(Icons.send_rounded),
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFF168C78),
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
