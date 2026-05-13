// ============================================================
// Pronunciation Service — 发音评估与音标分析
//
// 提供本地发音评估算法 + 云端评分接口接入点
// [扩展] 可接入讯飞/ Azure Pronunciation Assessment 替换本地算法
// ============================================================

import 'dart:math';
import 'ai_service.dart';

class PronunciationService {
  /// 音标到发音特征的映射
  static const Map<String, Map<String, String>> _phonemeTips = {
    '/æ/': {
      'mouth': '嘴巴张大，舌头放低',
      'example': 'apple, cat, bad',
      'tip': '想象医生检查喉咙时说"啊"',
    },
    '/iː/': {
      'mouth': '嘴角向两边拉长，像微笑',
      'example': 'green, see, beach',
      'tip': '舌头前部抬高，保持长音',
    },
    '/ʌ/': {
      'mouth': '嘴巴微张，声音短促',
      'example': 'cup, love, sun',
      'tip': '放松嘴巴，像轻轻"啊"一下',
    },
    '/θ/': {
      'mouth': '舌尖轻轻接触上齿',
      'example': 'think, three, mouth',
      'tip': '舌尖放在上下齿之间，吹气',
    },
    '/ð/': {
      'mouth': '舌尖轻触上齿，声带振动',
      'example': 'this, that, mother',
      'tip': '和/θ/位置相同，但要发出声音',
    },
    '/ʃ/': {
      'mouth': '嘴唇前突，舌面抬高',
      'example': 'she, fish, nation',
      'tip': '像让人安静时"嘘"的口型',
    },
    '/ŋ/': {
      'mouth': '舌后部抬起，堵住口腔',
      'example': 'sing, long, English',
      'tip': '气流从鼻腔出来，不要发"g"音',
    },
    '/r/': {
      'mouth': '嘴唇微圆，舌头不碰任何部位',
      'example': 'red, right, car',
      'tip': '舌头向后卷起，不碰到上颚',
    },
  };

  /// 本地发音评分算法（基于文本相似度 + 特征比对）
  ///
  /// [target]  目标英文句子
  /// [spoken]  用户实际说的内容（语音识别结果）
  ///
  /// 返回:
  ///   score: 0-100 的评分
  ///   feedback: 中文反馈建议
  ///   problemWords: 有问题的词列表
  static Map<String, dynamic> evaluateLocal(String target, String spoken) {
    if (spoken.isEmpty) {
      return {
        'score': 0,
        'feedback': '没有检测到语音，请再试一次 🎤',
        'problemWords': <String>[],
        'level': 'N/A',
      };
    }

    final targetWords = target.toLowerCase().split(RegExp(r'\s+'));
    final spokenWords = spoken.toLowerCase().split(RegExp(r'\s+'));

    int matched = 0;
    final problemWords = <String>[];

    for (final tw in targetWords) {
      // 清理标点符号
      final clean = tw.replaceAll(RegExp(r'[^a-z]'), '');
      if (clean.isEmpty) continue;

      bool found = false;
      for (final sw in spokenWords) {
        final cleanSw = sw.replaceAll(RegExp(r'[^a-z]'), '');
        if (_wordSimilarity(clean, cleanSw) >= 0.7) {
          found = true;
          matched++;
          break;
        }
      }
      if (!found) {
        problemWords.add(tw);
      }
    }

    // 基础分 = 匹配率
    double baseScore = targetWords.isEmpty
        ? 0
        : (matched / targetWords.length) * 100;

    // 完整性加分
    final completeness = (spokenWords.length / targetWords.length).clamp(0.0, 1.3);
    if (completeness >= 0.9 && completeness <= 1.1) {
      baseScore += 5; // 长度接近加分
    }

    final score = baseScore.clamp(0, 100).round();

    // 生成反馈
    String feedback;
    String level;
    if (score >= 90) {
      feedback = '太棒了！发音非常标准 🌟';
      level = '优秀';
    } else if (score >= 75) {
      feedback = '不错！继续练习会更好 💪';
      level = '良好';
    } else if (score >= 60) {
      feedback = '加油！注意听原声再试一次 🎧';
      level = '及格';
    } else {
      feedback = '没关系，先慢速听一遍，再跟读 🔊';
      level = '需努力';
    }

    if (problemWords.isNotEmpty) {
      feedback += '\n需要练习的词: ${problemWords.take(4).join(', ')}';
    }

    return {
      'score': score,
      'feedback': feedback,
      'problemWords': problemWords,
      'level': level,
      'matched': matched,
      'total': targetWords.length,
    };
  }

  /// AI 云端发音评分（需要 AI API Key）
  /// 返回更详细的发音分析
  static Future<Map<String, dynamic>> evaluateWithAI(
    String target,
    String spoken,
  ) async {
    try {
      final feedback = await AiService.pronunciationFeedback(target, spoken);

      // 从 AI 回复中提取分数
      final scoreMatch = RegExp(r'(\d+)分').firstMatch(feedback);
      final score = scoreMatch != null
          ? int.tryParse(scoreMatch.group(1)!) ?? 70
          : 70;

      return {
        'score': score,
        'feedback': feedback,
        'problemWords': <String>[],
        'level': score >= 80 ? '优秀' : (score >= 60 ? '良好' : '需努力'),
        'aiEnhanced': true,
      };
    } catch (e) {
      // AI 不可用时回退到本地评估
      return evaluateLocal(target, spoken);
    }
  }

  /// 单词相似度计算（简化版 Levenshtein + 发音特征）
  static double _wordSimilarity(String a, String b) {
    if (a == b) return 1.0;
    if (a.isEmpty || b.isEmpty) return 0.0;

    // 编辑距离
    final distance = _levenshtein(a, b);
    final maxLen = max(a.length, b.length).toDouble();
    final editSim = 1.0 - (distance / maxLen);

    // 首尾字母匹配加分
    double bonus = 0.0;
    if (a.isNotEmpty && b.isNotEmpty) {
      if (a[0] == b[0]) bonus += 0.1;
      if (a[a.length - 1] == b[b.length - 1]) bonus += 0.1;
    }

    return (editSim + bonus).clamp(0.0, 1.0);
  }

  static int _levenshtein(String a, String b) {
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;

    final prev = List.generate(b.length + 1, (i) => i);
    final curr = List.filled(b.length + 1, 0);

    for (var i = 0; i < a.length; i++) {
      curr[0] = i + 1;
      for (var j = 0; j < b.length; j++) {
        final cost = a[i] == b[j] ? 0 : 1;
        curr[j + 1] = [
          curr[j] + 1,
          prev[j + 1] + 1,
          prev[j] + cost,
        ].reduce(min);
      }
      prev.setRange(0, b.length + 1, curr);
    }

    return prev[b.length];
  }

  /// 获取音标的发音指导
  static Map<String, String>? getPhonemeGuide(String phoneme) {
    return _phonemeTips[phoneme];
  }

  /// 获取所有支持的音标列表
  static List<String> get supportedPhonemes => _phonemeTips.keys.toList();
}
