
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/ai_personality.dart';
import '../models/chat_message.dart';

class AiService {
  static const String _baseUrl =
      'https://open.bigmodel.cn/api/paas/v4/chat/completions';

  static const String _model = 'glm-4-flash';

  final http.Client _client;

  AiService({http.Client? client})
      : _client = client ?? http.Client();

  /// 发送消息并获取 AI 回复
  Future<String> sendMessage({
    required String apiKey,
    required List<ChatMessage> history,
    required AiPersonality personality,
  }) async {
    final key = apiKey.trim();

    if (key.isEmpty) {
      throw const AiServiceException(
        '请先在设置页面填写智谱 AI API Key。',
      );
    }

    if (history.isEmpty) {
      throw const AiServiceException(
        '聊天内容不能为空。',
      );
    }

    final messages = <Map<String, dynamic>>[
      {
        'role': 'system',
        'content': personality.systemPrompt,
      },
      ...history
          .where(
            (message) =>
                message.role != MessageRole.system &&
                message.status == MessageStatus.sent,
          )
          .map(
            (message) => {
              'role': message.role == MessageRole.user
                  ? 'user'
                  : 'assistant',
              'content': message.content,
            },
          ),
    ];

    try {
      final response = await _client
          .post(
            Uri.parse(_baseUrl),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $key',
            },
            body: jsonEncode({
              'model': _model,
              'messages': messages,
              'temperature': 0.7,
              'stream': false,
            }),
          )
          .timeout(const Duration(seconds: 60));

      final responseText = utf8.decode(
        response.bodyBytes,
        allowMalformed: true,
      );

      if (response.statusCode < 200 ||
          response.statusCode >= 300) {
        String errorMessage = 'AI 服务暂时无法响应。';

        try {
          final errorData = jsonDecode(responseText);

          if (errorData is Map<String, dynamic>) {
            final error = errorData['error'];

            if (error is Map<String, dynamic>) {
              errorMessage =
                  error['message']?.toString() ??
                  errorMessage;
            }
          }
        } catch (_) {
          // 无法解析服务器错误时使用默认提示。
        }

        throw AiServiceException(
          '请求失败（${response.statusCode}）：$errorMessage',
        );
      }

      final data = jsonDecode(responseText);

      if (data is! Map<String, dynamic>) {
        throw const AiServiceException(
          '服务器返回的数据格式不正确。',
        );
      }

      final choices = data['choices'];

      if (choices is! List || choices.isEmpty) {
        throw const AiServiceException(
          'AI 没有返回有效回答。',
        );
      }

      final firstChoice = choices.first;

      if (firstChoice is! Map<String, dynamic>) {
        throw const AiServiceException(
          'AI 回复格式异常。',
        );
      }

      final message = firstChoice['message'];

      if (message is! Map<String, dynamic>) {
        throw const AiServiceException(
          '无法读取 AI 回复内容。',
        );
      }

      final content = message['content'];

      if (content is! String || content.trim().isEmpty) {
        throw const AiServiceException(
          'AI 返回了空内容。',
        );
      }

      return content.trim();
    } on AiServiceException {
      rethrow;
    } on http.ClientException {
      throw const AiServiceException(
        '网络连接失败，请检查网络后重试。',
      );
    } on FormatException {
      throw const AiServiceException(
        '服务器返回的数据无法解析。',
      );
    } catch (error) {
      if (error is Exception) {
        throw AiServiceException(
          'AI 请求发生异常，请稍后重试。',
        );
      }

      rethrow;
    }
  }

  /// 释放网络客户端
  void dispose() {
    _client.close();
  }
}

/// AI 服务统一异常
class AiServiceException implements Exception {
  final String message;

  const AiServiceException(this.message);

  @override
  String toString() => message;
}
