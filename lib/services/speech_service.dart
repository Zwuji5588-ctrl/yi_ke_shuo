// ============================================================
// Speech Service — 语音识别(STT) + 语音合成(TTS)
//
// STT: speech_to_text 插件（iOS/Android 原生语音识别）
// TTS: flutter_tts 插件（系统内置语音合成）
//
// [iOS 配置]
//   Info.plist 需添加:
//   - NSSpeechRecognitionUsageDescription
//   - NSMicrophoneUsageDescription
// ============================================================

import 'dart:async';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';

class SpeechService {
  static final SpeechService _instance = SpeechService._();
  factory SpeechService() => _instance;
  SpeechService._();

  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _tts = FlutterTts();

  bool _isInitialized = false;
  bool _isListening = false;
  bool _isSpeaking = false;

  // 回调
  Function(String)? onResult;
  Function(String)? onError;
  Function(bool)? onListeningChange;

  bool get isListening => _isListening;
  bool get isSpeaking => _isSpeaking;

  /// 初始化语音识别
  Future<bool> initialize() async {
    if (_isInitialized) return true;

    try {
      _isInitialized = await _speech.initialize(
        onStatus: (status) {
          if (status == 'done' || status == 'notListening') {
            _isListening = false;
            onListeningChange?.call(false);
          }
        },
        onError: (error) {
          _isListening = false;
          onError?.call(error.errorMsg);
          onListeningChange?.call(false);
        },
      );

      // 配置 TTS
      await _tts.setLanguage('en-US');
      await _tts.setSpeechRate(0.45); // 稍慢语速
      await _tts.setPitch(1.0);
      await _tts.setVolume(1.0);

      _tts.setCompletionHandler(() {
        _isSpeaking = false;
      });

      _tts.setErrorHandler((msg) {
        _isSpeaking = false;
        onError?.call('TTS Error: $msg');
      });

      return _isInitialized;
    } catch (e) {
      onError?.call('语音初始化失败: $e');
      return false;
    }
  }

  /// 开始监听语音
  Future<void> startListening() async {
    if (!_isInitialized) {
      final ok = await initialize();
      if (!ok) return;
    }

    if (_isListening) return;

    try {
      await _speech.listen(
        onResult: (result) {
          if (result.finalResult) {
            _isListening = false;
            onListeningChange?.call(false);
            onResult?.call(result.recognizedWords);
          } else {
            // 实时识别结果
            onResult?.call(result.recognizedWords);
          }
        },
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 3),
        partialResults: true,
        localeId: 'en_US',
        cancelOnError: true,
      );

      _isListening = true;
      onListeningChange?.call(true);
    } catch (e) {
      _isListening = false;
      onError?.call('启动录音失败: $e');
    }
  }

  /// 停止监听
  Future<void> stopListening() async {
    if (!_isListening) return;
    await _speech.stop();
    _isListening = false;
    onListeningChange?.call(false);
  }

  /// TTS — 朗读英文文本
  Future<void> speak(String text) async {
    if (_isSpeaking) {
      await stopSpeaking();
    }

    try {
      // 检测语言：如果包含中文就用中文语音
      final hasChinese = RegExp(r'[一-鿿]').hasMatch(text);
      if (hasChinese) {
        await _tts.setLanguage('zh-CN');
      } else {
        await _tts.setLanguage('en-US');
      }

      _isSpeaking = true;
      await _tts.speak(text);
    } catch (e) {
      _isSpeaking = false;
      onError?.call('TTS播放失败: $e');
    }
  }

  /// 停止 TTS
  Future<void> stopSpeaking() async {
    await _tts.stop();
    _isSpeaking = false;
  }

  /// 获取可用语音列表（用于切换口音）
  Future<List<Map<String, String>>> getAvailableVoices() async {
    try {
      final voices = await _tts.getVoices;
      return voices.map((v) => {
        'name': v['name']?.toString() ?? '',
        'locale': v['locale']?.toString() ?? '',
      }).toList();
    } catch (_) {
      return [];
    }
  }

  /// 设置语速 (0.0 - 1.0)
  Future<void> setRate(double rate) async {
    await _tts.setSpeechRate(rate);
  }

  /// 切换美式/英式发音
  Future<void> setAccent(String locale) async {
    await _tts.setLanguage(locale);
    // en-US = 美式, en-GB = 英式, en-AU = 澳式
  }

  /// 释放资源
  void dispose() {
    _speech.cancel();
    _tts.stop();
    _isListening = false;
    _isSpeaking = false;
  }

  /// 模拟录音（没有麦克风时用于测试 UI）
  /// 返回一个模拟的识别结果
  static Future<String> simulateRecording() async {
    await Future.delayed(const Duration(seconds: 2));
    final samples = [
      'Excuse me, where is the station?',
      'I would like to order a coffee please',
      'Could you help me find the airport?',
      'How much does this cost?',
    ];
    samples.shuffle();
    return samples.first;
  }
}
