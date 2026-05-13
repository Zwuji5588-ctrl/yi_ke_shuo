// ============================================================
// AI Service — DeepSeek API 接入（国内免费优先）
// 对外暴露两个核心方法：
//   1. chat()      — 普通对话（非流式）
//   2. chatStream()— 流式对话（逐字打字效果）
//
// [配置] 替换 YOUR_DEEPSEEK_API_KEY 为真实 key
//        申请地址: https://platform.deepseek.com
// ============================================================

import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

class AiService {
  static const String _baseUrl = 'https://api.deepseek.com/v1';
  // TODO: 替换为你的 DeepSeek API Key
  static const String _apiKey = 'YOUR_DEEPSEEK_API_KEY';

  /// 英语教学系统提示词
  static const String _systemPrompt = '''
你是"亦可说"的AI英语老师，名叫"小可"。你的职责是：
1. 用英语与学生对话，但遇到复杂概念时用中文解释
2. 纠正学生的语法和发音错误，方式要温和鼓励
3. 根据学生水平自动调整难度（初级/中级/高级）
4. 回答要简洁，不超过3句话，像真人对话
5. 偶尔用emoji增加亲和力 😊
6. 如果学生说中文，先用英语回复，再用中文确认

你是30天英语学习路径的引导者，当前阶段是：旅游场景英语。
请始终保持友好、鼓励的语气。
''';

  /// 非流式对话
  static Future<String> chat(String userMessage, {List<Map<String, String>>? history}) async {
    final messages = <Map<String, String>>[
      {'role': 'system', 'content': _systemPrompt},
      if (history != null) ...history,
      {'role': 'user', 'content': userMessage},
    ];

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          'model': 'deepseek-chat',
          'messages': messages,
          'max_tokens': 500,
          'temperature': 0.7,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'] ?? '';
      } else {
        return '抱歉，我暂时无法回复 😢\n(API Error: ${response.statusCode})';
      }
    } catch (e) {
      return '网络连接失败，请检查网络后重试 📡\n$e';
    }
  }

  /// 流式对话 — 返回 Stream，可用于逐字显示
  static Stream<String> chatStream(String userMessage, {List<Map<String, String>>? history}) async* {
    final messages = <Map<String, String>>[
      {'role': 'system', 'content': _systemPrompt},
      if (history != null) ...history,
      {'role': 'user', 'content': userMessage},
    ];

    try {
      final request = http.Request('POST', Uri.parse('$_baseUrl/chat/completions'));
      request.headers.addAll({
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_apiKey',
      });
      request.body = jsonEncode({
        'model': 'deepseek-chat',
        'messages': messages,
        'max_tokens': 500,
        'temperature': 0.7,
        'stream': true,
      });

      final response = await http.Client().send(request);

      await for (final chunk in response.stream.transform(utf8.decoder)) {
        // SSE 格式: "data: {...}\n\n"
        for (final line in chunk.split('\n')) {
          if (line.startsWith('data: ') && line.length > 6) {
            final data = line.substring(6);
            if (data == '[DONE]') return;

            try {
              final json = jsonDecode(data);
              final content = json['choices']?[0]?['delta']?['content'];
              if (content != null && content.isNotEmpty) {
                yield content;
              }
            } catch (_) {
              // 跳过无法解析的行
            }
          }
        }
      }
    } catch (e) {
      yield '\n[连接中断: $e]';
    }
  }

  /// 发音反馈 — 专门分析用户发音并给出建议
  static Future<String> pronunciationFeedback(String targetSentence, String userTranscript) async {
    final prompt = '''
学生要说的句子: "$targetSentence"
学生实际说的内容: "$userTranscript"

请分析学生的发音，给出：
1. 准确度评分（0-100）
2. 指出具体哪些词发音有问题
3. 用中文给出改进建议

格式：
🎯 准确度: XX分
🔍 问题词: xxx
💡 建议: xxx
''';

    return chat(prompt);
  }

  /// 生成学习内容 — 根据话题生成适合当前水平的对话/例句
  static Future<String> generateLessonContent(String topic, String level) async {
    final prompt = '''
请为英语学习者生成一段关于"$topic"的学习内容。
难度: $level
格式要求：
1. 一段4-6句的英文对话
2. 对话后附中文翻译
3. 标注2-3个重点词汇（英文 + 中文释义）
请确保内容适合$level水平的学习者。
''';

    return chat(prompt);
  }

  /// 获取每日一句 — 每日英语名言/实用表达
  static Future<String> dailyQuote() async {
    return chat('请给我一句适合英语学习者的每日英语名言，包含英文、中文翻译和一个简单解释。回复要简短。');
  }
}
