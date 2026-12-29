
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/ai_personality.dart';
import '../models/chat_message.dart';

class StorageService {
  static const String _apiKeyKey = 'zhipu_api_key';
  static const String _personalityKey = 'ai_personality';
  static const String _languageKey = 'app_language';
  static const String _messagesKey = 'chat_messages';

  late final SharedPreferences _prefs;

  /// 初始化本地存储
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// 保存智谱 AI API Key
  Future<bool> saveApiKey(String apiKey) async {
    return await _prefs.setString(
      _apiKeyKey,
      apiKey.trim(),
    );
  }

  /// 读取 API Key
  String getApiKey() {
    return _prefs.getString(_apiKeyKey) ?? '';
  }

  /// 删除 API Key
  Future<bool> removeApiKey() async {
    return await _prefs.remove(_apiKeyKey);
  }

  /// 保存 AI 性格
  Future<bool> savePersonality(
    AiPersonality personality,
  ) async {
    return await _prefs.setString(
      _personalityKey,
      personality.name,
    );
  }

  /// 读取 AI 性格
  AiPersonality getPersonality() {
    final saved = _prefs.getString(_personalityKey);

    return AiPersonality.values.firstWhere(
      (personality) => personality.name == saved,
      orElse: () => AiPersonality.friend,
    );
  }

  /// 保存界面语言
  Future<bool> saveLanguage(String languageCode) async {
    return await _prefs.setString(
      _languageKey,
      languageCode,
    );
  }

  /// 读取界面语言，默认中文
  String getLanguage() {
    return _prefs.getString(_languageKey) ?? 'zh';
  }

  /// 保存聊天记录
  Future<bool> saveMessages(
    List<ChatMessage> messages,
  ) async {
    try {
      final encoded = jsonEncode(
        messages.map((message) => message.toJson()).toList(),
      );

      return await _prefs.setString(
        _messagesKey,
        encoded,
      );
    } catch (_) {
      return false;
    }
  }

  /// 读取聊天记录
  Future<List<ChatMessage>> loadMessages() async {
    try {
      final saved = _prefs.getString(_messagesKey);

      if (saved == null || saved.isEmpty) {
        return [];
      }

      final decoded = jsonDecode(saved);

      if (decoded is! List) {
        return [];
      }

      return decoded.map<ChatMessage>((item) {
        return ChatMessage.fromJson(
          Map<String, dynamic>.from(item as Map),
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  /// 清空聊天记录
  Future<bool> clearMessages() async {
    return await _prefs.remove(_messagesKey);
  }
}
