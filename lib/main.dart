// ============================================================
// 亦可说 (YI KE SHUO) - 全功能整合版本 · 工程优化版
// 包含：引导页 + 基础框架(BottomNav) + 首页 + 学习 + 练习 + 阅读 + 我的
//
// [优化记录 v2.0]
// ✅ 新增 StorageService — 进度/任务状态持久化
// ✅ main() 改为 async — 等待 StorageService 初始化完成
// ✅ 沉浸式状态栏配置 — 透明状态栏 + 深色图标
// ✅ HomePageFinal 加入 AutomaticKeepAliveClientMixin — Tab 切换不重建
// ✅ HomePageFinal 加入防抖 _isProcessing — 防止任务快速重复点击
// ✅ HomePageFinal initState 从 StorageService 恢复数据
// ✅ completeTask 异步写入 StorageService
// ✅ 保留原版自定义 AppBottomNavigation（圆角浮动样式）
// ✅ 保留原版所有 UI、动画、页面内容完全不变
// ============================================================

import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/ai_service.dart';
import 'services/speech_service.dart';
import 'services/pronunciation_service.dart';

// ============================================================
// [新增] StorageService — 持久化数据中心
// ============================================================

class StorageService {
  static late SharedPreferences _prefs;

  /// 必须在 main() 中 await 调用
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // 首页进度
  static Future<void> saveProgress(double p) =>
      _prefs.setDouble('home_progress', p);
  static double getProgress() =>
      _prefs.getDouble('home_progress') ?? 0.42;

  // 今日小任务
  static Future<void> setTask(String key, bool val) =>
      _prefs.setBool(key, val);
  static bool getTask(String key) =>
      _prefs.getBool(key) ?? false;
}

// ============================================================
// SOURCE: 引导.txt
// ============================================================


class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();

  int currentPage = 0;

  final List<Map<String, dynamic>> pages = [
    {
      "title": "你好，我是亦可说",
      "subtitle": "你的英语学习伙伴",
      "desc":
          "不是背单词工具\n不是打卡机器\n而是陪你慢慢开口说英语的伙伴",
      "emoji": "🦜",
      "bg1": const Color(0xFF58CC02),
      "bg2": const Color(0xFF7BE320),
    },
    {
      "title": "科学的方法",
      "subtitle": "不是盲目学习",
      "desc":
          "基于语言学研究\n可理解输入 + 间隔重复 + 输出驱动\n让英语真正进入大脑",
      "emoji": "🧠",
      "bg1": const Color(0xFF5B7FD8),
      "bg2": const Color(0xFF7FA1F2),
    },
    {
      "title": "每天20分钟",
      "subtitle": "跟着路径自然成长",
      "desc":
          "30天完成真实场景对话\n90天能和外国人基础交流\n每天都能看到真实进步",
      "emoji": "🚀",
      "bg1": const Color(0xFFF5C842),
      "bg2": const Color(0xFFFFD968),
    },
    {
      "title": "先体验一下",
      "subtitle": "不用注册",
      "desc":
          "现在就开口说一句英语\nAI立刻给你发音反馈\n先感受到真实效果",
      "emoji": "🎤",
      "bg1": const Color(0xFFFF6B35),
      "bg2": const Color(0xFFFF8B61),
    },
    {
      "title": "保存你的进度",
      "subtitle": "学习不会丢失",
      "desc":
          "支持手机号 / 微信 / Apple ID\n你的词库、课程、发音成长\n全部自动同步",
      "emoji": "📱",
      "bg1": const Color(0xFF27AE60),
      "bg2": const Color(0xFF48D37F),
    },
    {
      "title": "找到你的起点",
      "subtitle": "3分钟水平测试",
      "desc":
          "不是考试\n只是帮你找到最适合的学习阶段\n任何结果都没关系",
      "emoji": "✨",
      "bg1": const Color(0xFF8B5CF6),
      "bg2": const Color(0xFFA78BFA),
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: pages.length,
                onPageChanged: (index) {
                  setState(() {
                    currentPage = index;
                  });
                },
                itemBuilder: (context, index) {
                  return _buildPage(pages[index], index);
                },
              ),
            ),
            _buildBottomArea(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 10),
      child: Row(
        children: [
          const Text(
            "亦可说",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1F2937),
            ),
          ),
          const Spacer(),
          Text(
            "${currentPage + 1}/${pages.length}",
            style: TextStyle(
              fontSize: 15,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPage(Map<String, dynamic> page, int index) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const SizedBox(height: 10),

          /// 插画区域
          Expanded(
            flex: 6,
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                width: 320,
                height: 320,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      page["bg1"],
                      page["bg2"],
                    ],
                  ),
                  borderRadius: BorderRadius.circular(48),
                  boxShadow: [
                    BoxShadow(
                      color: page["bg1"].withOpacity(0.25),
                      blurRadius: 40,
                      offset: const Offset(0, 18),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    Positioned(
                      top: -20,
                      right: -20,
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.12),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: -30,
                      left: -20,
                      child: Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.08),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    Center(
                      child: Text(
                        page["emoji"],
                        style: const TextStyle(fontSize: 120),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          /// 文案区域
          Expanded(
            flex: 4,
            child: Column(
              children: [
                Text(
                  page["title"],
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 34,
                    height: 1.2,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  page["subtitle"],
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF58CC02),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  page["desc"],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 17,
                    height: 1.7,
                    color: Colors.grey.shade700,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                if (index == 3) ...[
                  const SizedBox(height: 32),
                  _buildTryButton(),
                ],

                if (index == 5) ...[
                  const SizedBox(height: 32),
                  _buildLevelPreview(),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTryButton() {
    return Container(
      width: double.infinity,
      height: 64,
      decoration: BoxDecoration(
        color: const Color(0xFF58CC02),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF58CC02).withOpacity(0.28),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: const Center(
        child: Text(
          "🎤 试着说一句 \"Hello\"",
          style: TextStyle(
            fontSize: 20,
            color: Colors.white,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }

  Widget _buildLevelPreview() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Row(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: const Color(0xFFEEF8E7),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Center(
              child: Text(
                "A1",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF58CC02),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "零基础友好路径",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "从听不懂到敢开口\n一步一步成长",
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomArea() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 30),
      child: Column(
        children: [
          const SizedBox(height: 8),

          /// dots
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              pages.length,
              (index) => AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: currentPage == index ? 26 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: currentPage == index
                      ? const Color(0xFF58CC02)
                      : Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
          ),

          const SizedBox(height: 28),

          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    if (currentPage > 0) {
                      _pageController.previousPage(
                        duration: const Duration(milliseconds: 350),
                        curve: Curves.easeOut,
                      );
                    }
                  },
                  child: Container(
                    height: 60,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Center(
                      child: Text(
                        "上一步",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 2,
                child: GestureDetector(
                  onTap: () {
                    if (currentPage < pages.length - 1) {
                      _pageController.nextPage(
                        duration: const Duration(milliseconds: 350),
                        curve: Curves.easeOut,
                      );
                    } else {
                      _showFinishDialog();
                    }
                  },
                  child: Container(
                    height: 60,
                    decoration: BoxDecoration(
                      color: const Color(0xFF58CC02),
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF58CC02).withOpacity(0.3),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        currentPage == pages.length - 1
                            ? "开始英语旅程"
                            : "继续",
                        style: const TextStyle(
                          fontSize: 20,
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          Text(
            "让英语，自然说出来",
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade500,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  void _showFinishDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(34),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "🦜",
                style: TextStyle(fontSize: 64),
              ),
              const SizedBox(height: 16),
              const Text(
                "欢迎来到亦可说",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "从今天开始\n每天都会看到自己的进步",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17,
                  height: 1.7,
                  color: Colors.grey.shade700,
                ),
              ),
              const SizedBox(height: 28),
              Container(
                width: double.infinity,
                height: 62,
                decoration: BoxDecoration(
                  color: const Color(0xFF58CC02),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Center(
                  child: Text(
                    "进入 App",
                    style: TextStyle(
                      fontSize: 20,
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }
}

// ============================================================
// SOURCE: 基础框架层.txt
// ============================================================

// ============================================================
// [优化] main() — async + StorageService 初始化 + 沉浸式状态栏
// ============================================================

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 初始化持久化存储（必须在 runApp 之前 await）
  await StorageService.init();

  // 沉浸式状态栏：透明背景 + 深色图标
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
  ));

  runApp(const YiKeShuoApp());
}

// ============================================================
// APP
// ============================================================

class YiKeShuoApp extends StatelessWidget {
  const YiKeShuoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "YI KE SHUO",

      theme: AppTheme.theme,

      home: const RootPage(),
    );
  }
}

// ============================================================
// ROOT PAGE
// ============================================================

class RootPage extends StatefulWidget {
  const RootPage({super.key});

  @override
  State<RootPage> createState() => _RootPageState();
}

class _RootPageState extends State<RootPage> {
  int currentIndex = 0;

  final pages = const [
    HomePageFinal(),
    LearningPageFinal(),
    PracticePage(),
    ReadingPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      body: IndexedStack(
        index: currentIndex,
        children: pages,
      ),

      bottomNavigationBar: AppBottomNavigation(
        currentIndex: currentIndex,
        onChanged: (index) {
          setState(() {
            currentIndex = index;
          });
        },
      ),
    );
  }
}

// ============================================================
// BOTTOM NAVIGATION — 保留原版自定义圆角浮动样式
// ============================================================

class AppBottomNavigation extends StatelessWidget {
  final int currentIndex;

  final Function(int) onChanged;

  const AppBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      ["🏠", "首页"],
      ["📚", "学习"],
      ["🎤", "练习"],
      ["📖", "阅读"],
      ["🦜", "我的"],
    ];

    return Container(
      height: 92,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),

      decoration: BoxDecoration(
        color: Colors.white,

        boxShadow: [
          BoxShadow(
            blurRadius: 30,
            color: Colors.black.withOpacity(.06),
            offset: const Offset(0, -4),
          ),
        ],

        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(28),
        ),
      ),

      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(items.length, (index) {
          final selected = currentIndex == index;

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onChanged(index),

            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),

              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 10,
              ),

              decoration: BoxDecoration(
                color: selected
                    ? AppColors.primary.withOpacity(.12)
                    : Colors.transparent,

                borderRadius: BorderRadius.circular(18),
              ),

              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    items[index][0],
                    style: TextStyle(
                      fontSize: selected ? 26 : 23,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    items[index][1],
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,

                      color: selected
                          ? AppColors.primary
                          : AppColors.greyText,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

// ============================================================
// APP THEME
// ============================================================

class AppTheme {
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,

      scaffoldBackgroundColor: AppColors.background,

      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,

      fontFamily: 'SF Pro Display',

      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
      ),

      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 34,
          fontWeight: FontWeight.w800,
          color: AppColors.text,
        ),

        headlineMedium: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w800,
          color: AppColors.text,
        ),

        titleLarge: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: AppColors.text,
        ),

        bodyLarge: TextStyle(
          fontSize: 18,
          color: AppColors.text,
        ),

        bodyMedium: TextStyle(
          fontSize: 16,
          color: AppColors.text,
        ),
      ),
    );
  }
}

// ============================================================
// COLORS
// ============================================================

class AppColors {
  static const Color primary = Color(0xFF58CC02);

  static const Color secondaryGreen = Color(0xFF27AE60);

  static const Color yellow = Color(0xFFF5C842);

  static const Color coral = Color(0xFFFF6B35);

  static const Color skyBlue = Color(0xFF5B7FD8);

  static const Color background = Color(0xFFF7F8FA);

  static const Color card = Colors.white;

  static const Color text = Color(0xFF1F2937);

  static const Color greyText = Color(0xFF6B7280);

  static const Color border = Color(0xFFE5E7EB);
}

// ============================================================
// APP RADIUS
// ============================================================

class AppRadius {
  static const Radius large = Radius.circular(32);

  static const Radius medium = Radius.circular(24);

  static const Radius small = Radius.circular(18);
}

// ============================================================
// APP SHADOW
// ============================================================

class AppShadow {
  static List<BoxShadow> card = [
    BoxShadow(
      blurRadius: 24,
      offset: const Offset(0, 10),
      color: Colors.black.withOpacity(.05),
    ),
  ];
}

// ============================================================
// COMMON CARD
// ============================================================

class AppCard extends StatelessWidget {
  final Widget child;

  final EdgeInsets? padding;

  const AppCard({
    super.key,
    required this.child,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? const EdgeInsets.all(22),

      decoration: BoxDecoration(
        color: AppColors.card,

        borderRadius: BorderRadius.circular(30),

        boxShadow: AppShadow.card,
      ),

      child: child,
    );
  }
}

// ============================================================
// COMMON BUTTON
// ============================================================

class PrimaryButton extends StatelessWidget {
  final String text;

  final VoidCallback onTap;

  final double height;

  const PrimaryButton({
    super.key,
    required this.text,
    required this.onTap,
    this.height = 58,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,

      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          elevation: 0,

          backgroundColor: AppColors.primary,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
        ),

        onPressed: onTap,

        child: Text(
          text,

          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

// ============================================================
// COMMON TITLE
// ============================================================

class SectionTitle extends StatelessWidget {
  final String title;

  final String? action;

  final VoidCallback? onTap;

  const SectionTitle({
    super.key,
    required this.title,
    this.action,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,

          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: AppColors.text,
          ),
        ),

        const Spacer(),

        if (action != null)
          GestureDetector(
            onTap: onTap,

            child: Text(
              action!,

              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
      ],
    );
  }
}

// ============================================================
// COMMON APPBAR
// ============================================================

class AppTopBar extends StatelessWidget {
  final String title;

  final Widget? right;

  const AppTopBar({
    super.key,
    required this.title,
    this.right,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),

      child: Row(
        children: [
          Text(
            title,

            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w900,
              color: AppColors.text,
            ),
          ),

          const Spacer(),

          if (right != null) right!,
        ],
      ),
    );
  }
}

// ============================================================
// COMMON ICON BUTTON
// ============================================================

class AppIconButton extends StatelessWidget {
  final IconData icon;

  final VoidCallback onTap;

  const AppIconButton({
    super.key,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,

      child: Container(
        width: 48,
        height: 48,

        decoration: BoxDecoration(
          color: Colors.white,

          borderRadius: BorderRadius.circular(16),

          boxShadow: AppShadow.card,
        ),

        child: Icon(
          icon,
          color: AppColors.text,
        ),
      ),
    );
  }
}

// ============================================================
// COMMON TAG
// ============================================================

class AppTag extends StatelessWidget {
  final String text;

  final Color? background;

  final Color? color;

  const AppTag({
    super.key,
    required this.text,
    this.background,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 8,
      ),

      decoration: BoxDecoration(
        color: background ?? AppColors.primary.withOpacity(.12),

        borderRadius: BorderRadius.circular(999),
      ),

      child: Text(
        text,

        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: color ?? AppColors.primary,
        ),
      ),
    );
  }
}

// ============================================================
// PLACEHOLDER PAGE
// 第二部分会替换为真实页面
// ============================================================

class PlaceholderPage extends StatelessWidget {
  final String title;

  const PlaceholderPage({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Text(
          title,

          style: const TextStyle(
            fontSize: 38,
            fontWeight: FontWeight.w900,
            color: AppColors.text,
          ),
        ),
      ),
    );
  }
}

// ============================================================
// SOURCE: 首页.txt
// [优化] AutomaticKeepAliveClientMixin + 防抖 + 持久化读写
// ============================================================


class HomePageFinal extends StatefulWidget {
  const HomePageFinal({super.key});

  @override
  State<HomePageFinal> createState() => _HomePageFinalState();
}

// [优化] 加入 AutomaticKeepAliveClientMixin — Tab 切换时保持页面状态，不重建
class _HomePageFinalState extends State<HomePageFinal>
    with TickerProviderStateMixin, AutomaticKeepAliveClientMixin {

  // [优化] AutomaticKeepAliveClientMixin 必须实现此 getter
  @override
  bool get wantKeepAlive => true;

  late AnimationController _floatController;
  late AnimationController _cardController;
  late AnimationController _taskController;

  late Animation<double> _floatAnimation;
  late Animation<double> _cardAnimation;
  late Animation<double> _taskAnimation;

  bool showDictionary = false;
  bool task1Done = false;
  bool task2Done = false;

  double progress = 0.42;

  // [优化] 防抖标志位 — 防止任务快速重复点击
  bool _isTaskProcessing = false;

  final TextEditingController searchController = TextEditingController();

  final List<Map<String, dynamic>> quickActions = [
    {
      "title": "单词",
      "icon": Icons.menu_book_rounded,
      "color": const Color(0xFF5B7FD8),
    },
    {
      "title": "听力",
      "icon": Icons.headphones_rounded,
      "color": const Color(0xFFF5C842),
    },
    {
      "title": "口语",
      "icon": Icons.mic_rounded,
      "color": const Color(0xFF58CC02),
    },
    {
      "title": "语法",
      "icon": Icons.edit_note_rounded,
      "color": const Color(0xFFFF6B35),
    },
  ];

  final List<Map<String, dynamic>> fakeDictionary = [
    {
      "word": "station",
      "phonetic": "/ˈsteɪʃən/",
      "meaning": "车站",
      "example": "Where is the station?",
    },
    {
      "word": "airport",
      "phonetic": "/ˈer.pɔːrt/",
      "meaning": "机场",
      "example": "The airport is very busy.",
    },
  ];

  @override
  void initState() {
    super.initState();

    // [优化] 从 StorageService 恢复持久化数据
    progress = StorageService.getProgress();
    task1Done = StorageService.getTask('home_task1');
    task2Done = StorageService.getTask('home_task2');

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _cardController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _taskController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _floatAnimation = Tween<double>(
      begin: -4,
      end: 6,
    ).animate(
      CurvedAnimation(
        parent: _floatController,
        curve: Curves.easeInOut,
      ),
    );

    _cardAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(
      CurvedAnimation(
        parent: _cardController,
        curve: Curves.easeOutBack,
      ),
    );

    _taskAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(
      CurvedAnimation(
        parent: _taskController,
        curve: Curves.easeOut,
      ),
    );

    _cardController.forward();

    Timer(
      const Duration(milliseconds: 300),
      () {
        _taskController.forward();
      },
    );
  }

  @override
  void dispose() {
    _floatController.dispose();
    _cardController.dispose();
    _taskController.dispose();
    searchController.dispose();
    super.dispose();
  }

  // [优化] 带防抖 + 持久化的任务点击
  void completeTask(int index) async {
    if (_isTaskProcessing) return; // 防抖：处理中则忽略重复点击
    _isTaskProcessing = true;

    HapticFeedback.mediumImpact();

    setState(() {
      if (index == 0) {
        task1Done = !task1Done;
      } else {
        task2Done = !task2Done;
      }
    });

    // 异步写入持久化存储
    await StorageService.setTask('home_task1', task1Done);
    await StorageService.setTask('home_task2', task2Done);

    _isTaskProcessing = false;
  }

  void openDictionary() {
    HapticFeedback.lightImpact();

    setState(() {
      showDictionary = true;
    });
  }

  void closeDictionary() {
    setState(() {
      showDictionary = false;
    });
  }

  void startCourse() {
    HapticFeedback.mediumImpact();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        return Container(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 36),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(34),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 52,
                height: 6,
                decoration: BoxDecoration(
                  color: Colors.black12,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                "🎉 今日课程完成！",
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                "还有5分钟吗？",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 28),
              actionButton(
                icon: Icons.mic_rounded,
                text: "用刚学的说一句",
                color: const Color(0xFF58CC02),
              ),
              const SizedBox(height: 14),
              actionButton(
                icon: Icons.menu_book_rounded,
                text: "读篇配套文章",
                color: const Color(0xFF5B7FD8),
              ),
              const SizedBox(height: 14),
              actionButton(
                icon: Icons.home_rounded,
                text: "回首页",
                color: Colors.black12,
                dark: true,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget actionButton({
    required IconData icon,
    required String text,
    required Color color,
    bool dark = false,
  }) {
    return Container(
      height: 62,
      decoration: BoxDecoration(
        color: dark ? const Color(0xFFF4F5F7) : color,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: dark ? Colors.black87 : Colors.white,
          ),
          const SizedBox(width: 12),
          Text(
            text,
            style: TextStyle(
              color: dark ? Colors.black87 : Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 17,
            ),
          ),
        ],
      ),
    );
  }

  Widget quickAction(Map<String, dynamic> item) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
        },
        child: Container(
          height: 96,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: item["color"].withOpacity(0.12),
            borderRadius: BorderRadius.circular(26),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: item["color"],
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(
                  item["icon"],
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                item["title"],
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1F2937),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget taskTile({
    required String title,
    required bool done,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        padding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),
        decoration: BoxDecoration(
          color: done
              ? const Color(0xFFE9F8DE)
              : Colors.white,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 280),
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: done
                    ? const Color(0xFF58CC02)
                    : const Color(0xFFF1F3F6),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                done
                    ? Icons.check_rounded
                    : Icons.circle_outlined,
                size: 18,
                color: done
                    ? Colors.white
                    : Colors.black38,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  decoration:
                      done ? TextDecoration.lineThrough : null,
                  color: done
                      ? Colors.black45
                      : const Color(0xFF1F2937),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget dataCard(
    String title,
    String value,
    IconData icon,
  ) {
    return Expanded(
      child: Container(
        height: 92,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: const Color(0xFF58CC02),
              size: 24,
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1F2937),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.black45,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildDictionary() {
    if (!showDictionary) return const SizedBox.shrink();

    return GestureDetector(
      onTap: closeDictionary,
      child: Container(
        color: Colors.black.withOpacity(0.4),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: GestureDetector(
            onTap: () {},
            child: Container(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 40),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(34),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        "词典",
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1F2937),
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: closeDictionary,
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F3F6),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.close_rounded,
                            size: 22,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    height: 52,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F3F6),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: TextField(
                      controller: searchController,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.fromLTRB(
                          18,
                          14,
                          18,
                          14,
                        ),
                        hintText: "搜索单词...",
                        hintStyle: TextStyle(
                          color: Colors.black38,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  ...fakeDictionary.map((item) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7F8FA),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                item["word"],
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF1F2937),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                item["phonetic"],
                                style: const TextStyle(
                                  fontSize: 15,
                                  color: Colors.black45,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            item["meaning"],
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF58CC02),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item["example"],
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.black54,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // [优化] AutomaticKeepAliveClientMixin 要求必须调用 super.build(context)
    super.build(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                22,
                18,
                22,
                120,
              ),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: const [
                          Text(
                            "早上好 👋",
                            style: TextStyle(
                              fontSize: 15,
                              color: Colors.black45,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            "张同学",
                            style: TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF1F2937),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      AnimatedBuilder(
                        animation: _floatAnimation,
                        builder: (_, child) {
                          return Transform.translate(
                            offset: Offset(
                              0,
                              _floatAnimation.value,
                            ),
                            child: child,
                          );
                        },
                        child: Container(
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius:
                                BorderRadius.circular(22),
                          ),
                          child: const Center(
                            child: Text(
                              "🦜",
                              style: TextStyle(fontSize: 30),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      GestureDetector(
                        onTap: openDictionary,
                        child: Container(
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius:
                                BorderRadius.circular(22),
                          ),
                          child: const Icon(
                            Icons.search_rounded,
                            size: 28,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  ScaleTransition(
                    scale: _cardAnimation,
                    child: Container(
                      padding: const EdgeInsets.all(26),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF6BE221),
                            Color(0xFF58CC02),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius:
                            BorderRadius.circular(34),
                      ),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding:
                                const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white
                                  .withOpacity(0.18),
                              borderRadius:
                                  BorderRadius.circular(
                                20,
                              ),
                            ),
                            child: const Text(
                              "阶段一 · 开口",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight:
                                    FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            "问路与方向",
                            style: TextStyle(
                              fontSize: 30,
                              height: 1.2,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            "今天学完后，你能用英语询问地点",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 26),
                          ClipRRect(
                            borderRadius:
                                BorderRadius.circular(20),
                            child: LinearProgressIndicator(
                              minHeight: 12,
                              value: progress,
                              backgroundColor:
                                  Colors.white24,
                              valueColor:
                                  const AlwaysStoppedAnimation(
                                Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            "今日进度 ${(progress * 100).toInt()}%",
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight:
                                  FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 24),
                          GestureDetector(
                            onTap: startCourse,
                            child: Container(
                              height: 64,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius:
                                    BorderRadius.circular(
                                  24,
                                ),
                              ),
                              child: const Center(
                                child: Text(
                                  "开始学习",
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight:
                                        FontWeight.w800,
                                    color:
                                        Color(0xFF58CC02),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Row(
                    children: quickActions
                        .map(quickAction)
                        .toList(),
                  ),
                  const SizedBox(height: 34),
                  const Text(
                    "今日小任务",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  const SizedBox(height: 18),
                  FadeTransition(
                    opacity: _taskAnimation,
                    child: Column(
                      children: [
                        taskTile(
                          title: "复习 12 个待复习单词",
                          done: task1Done,
                          onTap: () => completeTask(0),
                        ),
                        const SizedBox(height: 14),
                        taskTile(
                          title: "完成今日泛听（2分钟）",
                          done: task2Done,
                          onTap: () => completeTask(1),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 34),
                  const Text(
                    "学习数据",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      dataCard(
                        "连续天数",
                        "16",
                        Icons.local_fire_department,
                      ),
                      dataCard(
                        "累计词汇",
                        "824",
                        Icons.menu_book_rounded,
                      ),
                      dataCard(
                        "完成课程",
                        "28",
                        Icons.emoji_events_rounded,
                      ),
                    ],
                  ),
                  const SizedBox(height: 34),
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                          BorderRadius.circular(30),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 88,
                          height: 88,
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFFEAF8E0,
                            ),
                            borderRadius:
                                BorderRadius.circular(
                              26,
                            ),
                          ),
                          child: const Center(
                            child: Text(
                              "🦜",
                              style: TextStyle(
                                fontSize: 46,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 18),
                        const Expanded(
                          child: Text(
                            "今天也很棒！\n继续保持，你已经越来越敢开口说英语了。",
                            style: TextStyle(
                              height: 1.6,
                              fontSize: 16,
                              fontWeight:
                                  FontWeight.w600,
                              color: Color(0xFF1F2937),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          buildDictionary(),
        ],
      ),
    );
  }
}

// ============================================================
// SOURCE: 学习.txt
// ============================================================


class LearningPageFinal extends StatefulWidget {
  const LearningPageFinal({super.key});

  @override
  State<LearningPageFinal> createState() => _LearningPageFinalState();
}

class _LearningPageFinalState extends State<LearningPageFinal>
    with TickerProviderStateMixin {
  late AnimationController _floatController;
  late AnimationController _fadeController;
  late AnimationController _stepController;
  late AnimationController _micController;

  late Animation<double> _floatAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _stepAnimation;
  late Animation<double> _micAnimation;

  int currentStep = 0;
  bool showLesson = false;
  bool slowMode = false;

  // [新增] 语音服务 + AI 集成
  final SpeechService _speech = SpeechService();
  String _recordedText = '';
  bool _isRecording = false;
  bool _isEvaluating = false;
  Map<String, dynamic>? _lastEvaluation;
  bool _speechInitialized = false;

  // [新增] AI 生成内容
  String _aiTip = '';
  bool _aiTipLoading = false;

  double pronunciationScore = 78;

  final List<Map<String, dynamic>> steps = [
    {
      "title": "盲听",
      "duration": "1分钟",
      "desc":
          "不看文字，只听原声对话。\n培养语感与英语思维。",
      "icon": Icons.headphones_rounded,
      "color": Color(0xFFF5C842),
    },
    {
      "title": "对照理解",
      "duration": "2分钟",
      "desc":
          "边听边看文本。\n长按不会的词即可查词。",
      "icon": Icons.chrome_reader_mode_rounded,
      "color": Color(0xFF5B7FD8),
    },
    {
      "title": "分层跟读",
      "duration": "6分钟",
      "desc":
          "关键词 → 短语 → 整句。\nAI实时发音评分。",
      "icon": Icons.mic_rounded,
      "color": Color(0xFF58CC02),
    },
    {
      "title": "递进运用",
      "duration": "4分钟",
      "desc":
          "填空 → 换词 → 自由表达。",
      "icon": Icons.chat_bubble_rounded,
      "color": Color(0xFFFF6B35),
    },
    {
      "title": "完成",
      "duration": "2分钟",
      "desc":
          "查看今日进步与发音提升。",
      "icon": Icons.emoji_events_rounded,
      "color": Color(0xFF27AE60),
    },
  ];

  final List<Map<String, dynamic>> phonics = [
    {
      "symbol": "/æ/",
      "word": "apple",
      "tip": "嘴巴张大",
    },
    {
      "symbol": "/θ/",
      "word": "think",
      "tip": "舌尖轻触牙齿",
    },
    {
      "symbol": "/r/",
      "word": "right",
      "tip": "舌头后卷",
    },
  ];

  @override
  void initState() {
    super.initState();

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _stepController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _micController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);

    _floatAnimation = Tween<double>(
      begin: -4,
      end: 6,
    ).animate(
      CurvedAnimation(
        parent: _floatController,
        curve: Curves.easeInOut,
      ),
    );

    _fadeAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(
      CurvedAnimation(
        parent: _fadeController,
        curve: Curves.easeOut,
      ),
    );

    _stepAnimation = Tween<double>(
      begin: 0.95,
      end: 1,
    ).animate(
      CurvedAnimation(
        parent: _stepController,
        curve: Curves.easeOutBack,
      ),
    );

    _micAnimation = Tween<double>(
      begin: 0.85,
      end: 1,
    ).animate(
      CurvedAnimation(
        parent: _micController,
        curve: Curves.easeInOut,
      ),
    );

    _fadeController.forward();
    _stepController.forward();
  }

  @override
  void dispose() {
    _floatController.dispose();
    _fadeController.dispose();
    _stepController.dispose();
    _micController.dispose();
    super.dispose();
  }

  void startLesson() {
    HapticFeedback.mediumImpact();

    setState(() {
      showLesson = true;
    });

    // [新增] 获取 AI 学习提示
    _fetchAiTip();
  }

  /// [新增] 从 AI 获取每日学习提示
  Future<void> _fetchAiTip() async {
    if (_aiTipLoading) return;
    setState(() => _aiTipLoading = true);

    try {
      final tip = await AiService.dailyQuote();
      if (mounted) {
        setState(() {
          _aiTip = tip;
          _aiTipLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _aiTip = '💡 每天坚持20分钟，30天后你会感谢自己！';
          _aiTipLoading = false;
        });
      }
    }
  }

  void nextStep() {
    if (currentStep < 4) {
      HapticFeedback.selectionClick();

      setState(() {
        currentStep++;
      });

      _stepController.reset();
      _stepController.forward();
    }
  }

  void prevStep() {
    if (currentStep > 0) {
      HapticFeedback.selectionClick();

      setState(() {
        currentStep--;
      });

      _stepController.reset();
      _stepController.forward();
    }
  }

  void toggleSpeed() {
    HapticFeedback.selectionClick();
    setState(() {
      slowMode = !slowMode;
    });
  }

  void playPronunciation() {
    HapticFeedback.mediumImpact();
    // [新增] 实际录音 + 发音评估
    _startRecordingAndEvaluate();
  }

  /// [新增] 录音并评估发音
  Future<void> _startRecordingAndEvaluate() async {
    if (_isRecording) {
      await _speech.stopListening();
      setState(() {
        _isRecording = false;
      });
      return;
    }

    // 初始化语音服务
    if (!_speechInitialized) {
      setState(() => _isEvaluating = true);
      _speechInitialized = await _speech.initialize();
      if (!_speechInitialized) {
        setState(() => _isEvaluating = false);
        // 降级：使用模拟录音
        _recordedText = await SpeechService.simulateRecording();
        _evaluatePronunciation();
        return;
      }
    }

    setState(() {
      _isRecording = true;
      _recordedText = '';
      _isEvaluating = true;
    });

    // 设置语音识别回调
    _speech.onResult = (text) {
      setState(() => _recordedText = text);
    };
    _speech.onError = (error) {
      setState(() => _isRecording = false);
    };
    _speech.onListeningChange = (listening) {
      if (!listening && _recordedText.isNotEmpty) {
        _evaluatePronunciation();
      }
      setState(() => _isRecording = listening);
    };

    await _speech.startListening();
  }

  /// [新增] 评估发音
  void _evaluatePronunciation() async {
    if (_recordedText.isEmpty) {
      setState(() => _isEvaluating = false);
      return;
    }

    final result = PronunciationService.evaluateLocal(
      "Excuse me, where is the station?",
      _recordedText,
    );

    setState(() {
      _lastEvaluation = result;
      pronunciationScore = (result['score'] as int).toDouble();
      _isRecording = false;
      _isEvaluating = false;
    });

    // 如果有 AI Key，可异步获取更详细反馈
    // final aiResult = await PronunciationService.evaluateWithAI(
    //   "Excuse me, where is the station?",
    //   _recordedText,
    // );
  }

  Widget buildTopCard() {
    return Container(
      height: 220,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF5B7FD8),
            Color(0xFF7FA1F2),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(34),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -30,
            top: -30,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(26),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedBuilder(
                  animation: _floatAnimation,
                  builder: (_, child) {
                    return Transform.translate(
                      offset: Offset(0, _floatAnimation.value * 0.5),
                      child: child,
                    );
                  },
                  child: const Text(
                    "今日课程",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  "问路与方向",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                const Spacer(),
                Row(
                  children: [
                    const Icon(
                      Icons.timer_rounded,
                      color: Colors.white70,
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      "约15分钟",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 15,
                      ),
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.mic_rounded,
                      color: Colors.white70,
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      "发音训练",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildPracticeCard({
    required String title,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
        },
        child: Container(
          height: 110,
          margin: const EdgeInsets.symmetric(
            horizontal: 4,
          ),
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(
            mainAxisAlignment:
                MainAxisAlignment.center,
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius:
                      BorderRadius.circular(18),
                ),
                child: Icon(
                  icon,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: Color(0xFF1F2937),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildLessonStep() {
    final step = steps[currentStep];

    return ScaleTransition(
      scale: _stepAnimation,
      child: Container(
        padding: const EdgeInsets.all(26),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(34),
        ),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 62,
                  height: 62,
                  decoration: BoxDecoration(
                    color: step["color"]
                        .withOpacity(0.14),
                    borderRadius:
                        BorderRadius.circular(20),
                  ),
                  child: Icon(
                    step["icon"],
                    color: step["color"],
                    size: 32,
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        step["title"],
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight:
                              FontWeight.w900,
                          color:
                              Color(0xFF1F2937),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        step["duration"],
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black45,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            Text(
              step["desc"],
              style: const TextStyle(
                fontSize: 17,
                height: 1.8,
                color: Color(0xFF1F2937),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 32),
            if (currentStep == 0) buildListeningSection(),
            if (currentStep == 1) buildReadingSection(),
            if (currentStep == 2)
              buildPronunciationSection(),
            if (currentStep == 3) buildPracticeSpeak(),
            if (currentStep == 4) buildFinishSection(),
            const SizedBox(height: 34),
            Row(
              children: [
                if (currentStep != 0)
                  Expanded(
                    child: GestureDetector(
                      onTap: prevStep,
                      child: Container(
                        height: 58,
                        decoration: BoxDecoration(
                          color:
                              const Color(0xFFF3F4F6),
                          borderRadius:
                              BorderRadius.circular(
                            22,
                          ),
                        ),
                        child: const Center(
                          child: Text(
                            "上一项",
                            style: TextStyle(
                              fontWeight:
                                  FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                if (currentStep != 0)
                  const SizedBox(width: 14),
                Expanded(
                  child: GestureDetector(
                    onTap: nextStep,
                    child: Container(
                      height: 58,
                      decoration: BoxDecoration(
                        color:
                            const Color(0xFF58CC02),
                        borderRadius:
                            BorderRadius.circular(
                          22,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          currentStep == 4
                              ? "完成课程"
                              : "下一步",
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight:
                                FontWeight.w900,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget buildListeningSection() {
    return Column(
      children: [
        Container(
          height: 220,
          decoration: BoxDecoration(
            color: const Color(0xFFF7F8FA),
            borderRadius: BorderRadius.circular(28),
          ),
          child: Center(
            child: AnimatedBuilder(
              animation: _micAnimation,
              builder: (_, child) {
                return Transform.scale(
                  scale: _micAnimation.value,
                  child: child,
                );
              },
              child: Container(
                width: 92,
                height: 92,
                decoration: BoxDecoration(
                  color: const Color(0xFFF5C842),
                  borderRadius:
                      BorderRadius.circular(32),
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 52,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 22),
        GestureDetector(
          onTap: toggleSpeed,
          child: Container(
            height: 54,
            decoration: BoxDecoration(
              color: slowMode
                  ? const Color(0xFF58CC02)
                  : const Color(0xFFF1F3F6),
              borderRadius:
                  BorderRadius.circular(18),
            ),
            child: Center(
              child: Text(
                slowMode ? "慢速播放中" : "切换慢速播放",
                style: TextStyle(
                  color: slowMode
                      ? Colors.white
                      : Colors.black87,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget buildReadingSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F8FA),
        borderRadius: BorderRadius.circular(28),
      ),
      child: const Text(
        "Excuse me, where is the station?\n\nGo straight and turn left.",
        style: TextStyle(
          fontSize: 24,
          height: 1.8,
          fontWeight: FontWeight.w700,
          color: Color(0xFF1F2937),
        ),
      ),
    );
  }

  Widget buildPronunciationSection() {
    return Column(
      children: [
        GestureDetector(
          onTap: _isEvaluating ? null : playPronunciation,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: _recordedText.isNotEmpty ? 280 : 220,
            decoration: BoxDecoration(
              color: _isRecording
                  ? const Color(0xFFFFE0E0)
                  : const Color(0xFFEAF8E0),
              borderRadius: BorderRadius.circular(32),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment:
                    MainAxisAlignment.center,
                children: [
                  // 录音动画
                  AnimatedBuilder(
                    animation: _micAnimation,
                    builder: (_, child) {
                      return Transform.scale(
                        scale: _isRecording ? 1.0 + _micAnimation.value * 0.15 : 1.0,
                        child: child,
                      );
                    },
                    child: Container(
                      width: 92,
                      height: 92,
                      decoration: BoxDecoration(
                        color: _isRecording
                            ? Colors.red
                            : const Color(0xFF58CC02),
                        borderRadius:
                            BorderRadius.circular(30),
                      ),
                      child: Icon(
                        _isRecording
                            ? Icons.mic_rounded
                            : (_isEvaluating ? Icons.hourglass_top_rounded : Icons.mic_rounded),
                        size: 48,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 识别文本
                  if (_recordedText.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        '"$_recordedText"',
                        style: const TextStyle(
                          fontSize: 16,
                          fontStyle: FontStyle.italic,
                          color: Color(0xFF1F2937),
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],

                  // 评分
                  Text(
                    _isRecording
                        ? '聆听中...'
                        : (_isEvaluating && _recordedText.isEmpty
                            ? '准备录音...'
                            : '${pronunciationScore.toInt()} 分'),
                    style: TextStyle(
                      fontSize: 38,
                      fontWeight: FontWeight.w900,
                      color: _isRecording
                          ? Colors.red
                          : const Color(0xFF58CC02),
                    ),
                  ),

                  // 反馈文字
                  if (_lastEvaluation != null) ...[
                    const SizedBox(height: 6),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        _lastEvaluation!['feedback'] ?? '',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black54,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (_isRecording || _recordedText.isNotEmpty)
          Center(
            child: Text(
              _isRecording ? '🎙️ 正在录音，请说英语...' : '✅ 录音完成，点击可重新录音',
              style: const TextStyle(fontSize: 13, color: Colors.black45),
            ),
          ),
        const SizedBox(height: 10),
        SizedBox(
          height: 130,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: phonics.length,
            itemBuilder: (_, index) {
              final item = phonics[index];

              return Container(
                width: 140,
                margin:
                    const EdgeInsets.only(right: 14),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      BorderRadius.circular(26),
                  border: Border.all(
                    color: const Color(0xFFE5E7EB),
                  ),
                ),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      item["symbol"],
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight:
                            FontWeight.w900,
                        color: Color(0xFF58CC02),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      item["word"],
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight:
                            FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      item["tip"],
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget buildPracticeSpeak() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F8FA),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          const Text(
            "填空练习",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius:
                  BorderRadius.circular(24),
            ),
            child: const Text(
              "Excuse me, where is the ____ ?",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                height: 1.6,
              ),
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              chip("station"),
              chip("library"),
              chip("airport"),
            ],
          ),
        ],
      ),
    );
  }

  Widget chip(String text) {
    return Expanded(
      child: Container(
        height: 52,
        margin: const EdgeInsets.symmetric(
          horizontal: 4,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: const Color(0xFFE5E7EB),
          ),
        ),
        child: Center(
          child: Text(
            text,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  Widget buildFinishSection() {
    final evaluation = _lastEvaluation;
    final score = evaluation != null ? (evaluation['score'] as int) : pronunciationScore.toInt();
    final feedback = evaluation != null
        ? (evaluation['feedback'] as String)
        : '你的发音比昨天提高了 8 分';
    final progressValue = score / 100.0;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF8E0),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Column(
        children: [
          Text(
            score >= 80 ? "🎉" : (score >= 60 ? "💪" : "📚"),
            style: const TextStyle(fontSize: 52),
          ),
          const SizedBox(height: 18),
          Text(
            feedback,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 22,
              height: 1.5,
              fontWeight: FontWeight.w900,
              color: Color(0xFF1F2937),
            ),
          ),
          if (evaluation != null) ...[
            const SizedBox(height: 10),
            Text(
              '你的发音: "$_recordedText"',
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black45,
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
          ],
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              minHeight: 14,
              value: progressValue,
              backgroundColor: Colors.white54,
              valueColor:
                  AlwaysStoppedAnimation(
                score >= 80
                    ? const Color(0xFF58CC02)
                    : (score >= 60 ? const Color(0xFFF5C842) : const Color(0xFFFF6B35)),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$score / 100',
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black45,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            22,
            18,
            22,
            120,
          ),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text(
                    "学习",
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                          BorderRadius.circular(
                        22,
                      ),
                    ),
                    child: const Center(
                      child: Text(
                        "🦜",
                        style: TextStyle(
                          fontSize: 30,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              buildTopCard(),
              const SizedBox(height: 34),
              const Text(
                "练一练",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  buildPracticeCard(
                    title: "音标专项",
                    icon:
                        Icons.record_voice_over_rounded,
                    color: const Color(0xFF58CC02),
                  ),
                  buildPracticeCard(
                    title: "消消乐",
                    icon: Icons.extension_rounded,
                    color: const Color(0xFFF5C842),
                  ),
                  buildPracticeCard(
                    title: "错题本",
                    icon: Icons.error_outline,
                    color: const Color(0xFFFF6B35),
                  ),
                ],
              ),
              const SizedBox(height: 34),
              GestureDetector(
                onTap: startLesson,
                child: Container(
                  height: 62,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.circular(24),
                  ),
                  child: const Center(
                    child: Text(
                      "开始学习",
                      style: TextStyle(
                        color: Color(0xFF58CC02),
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
              ),
              // [新增] AI 每日提示
              if (showLesson && _aiTip.isNotEmpty) ...[
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8E1),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFFFFE082)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("🤖", style: TextStyle(fontSize: 24)),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          _aiTip,
                          style: const TextStyle(
                            fontSize: 14,
                            height: 1.6,
                            color: Color(0xFF6B5E2F),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (_aiTipLoading) ...[
                const SizedBox(height: 20),
                const Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 3),
                  ),
                ),
              ],
              if (showLesson) ...[
                const SizedBox(height: 28),
                buildLessonStep(),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// SOURCE: 练习.txt
// ============================================================


class PracticePage extends StatefulWidget {
  const PracticePage({super.key});

  @override
  State<PracticePage> createState() => _PracticePageState();
}

class _PracticePageState extends State<PracticePage>
    with TickerProviderStateMixin {
  int phoneticIndex = 0;
  int currentGameIndex = 0;

  // [新增] 语音服务
  final SpeechService _speech = SpeechService();
  bool _speechReady = false;
  bool _isRecordingPhonetic = false;
  String _phoneticRecorded = '';
  Map<String, dynamic>? _phoneticResult;

  final List<Map<String, dynamic>> phonetics = [
    {
      "symbol": "/æ/",
      "word": "apple",
      "mouth": "嘴巴张大，舌头放低",
      "score": 82
    },
    {
      "symbol": "/iː/",
      "word": "green",
      "mouth": "嘴角向两边拉长",
      "score": 91
    },
    {
      "symbol": "/ʌ/",
      "word": "cup",
      "mouth": "嘴巴微张，声音短促",
      "score": 75
    },
    {
      "symbol": "/θ/",
      "word": "think",
      "mouth": "舌尖轻咬上下齿",
      "score": 63
    },
  ];

  final List<Map<String, dynamic>> matchWords = [
    {"cn": "苹果", "en": "apple", "matched": false},
    {"cn": "学校", "en": "school", "matched": false},
    {"cn": "医院", "en": "hospital", "matched": false},
    {"cn": "机场", "en": "airport", "matched": false},
  ];

  int? selectedCn;
  int? selectedEn;

  final ScrollController wrongScroll = ScrollController();

  final List<Map<String, dynamic>> wrongWords = [
    {
      "word": "station",
      "wrong": "/ˈsteɪʃn/",
      "tip": "/ʃ/ 发音不清晰",
      "score": 68
    },
    {
      "word": "think",
      "wrong": "/sɪŋk/",
      "tip": "th 咬舌不明显",
      "score": 59
    },
    {
      "word": "vegetable",
      "wrong": "/ˈvedʒtəbl/",
      "tip": "重音位置错误",
      "score": 71
    },
    {
      "word": "comfortable",
      "wrong": "/ˈkʌmfətəbl/",
      "tip": "中间音节遗漏",
      "score": 65
    },
  ];

  late AnimationController pulseController;
  late Animation<double> pulseAnimation;

  @override
  void initState() {
    super.initState();

    pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    pulseAnimation = Tween<double>(
      begin: 1,
      end: 1.08,
    ).animate(
      CurvedAnimation(
        parent: pulseController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    pulseController.dispose();
    wrongScroll.dispose();
    super.dispose();
  }

  void playSound(String symbol) async {
    // [新增] 用 TTS 播放示范发音
    final item = phonetics[phoneticIndex];
    final word = item["word"] as String;

    if (!_speechReady) {
      _speechReady = await _speech.initialize();
    }

    if (_speechReady) {
      await _speech.speak(word);
    } else {
      // 降级提示
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF58CC02),
          content: Text(
            '播放发音: $word',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      );
    }
  }

  /// [新增] 音标录音 + 评估
  Future<void> _recordPhonetic() async {
    if (_isRecordingPhonetic) {
      await _speech.stopListening();
      setState(() {
        _isRecordingPhonetic = false;
      });
      if (_phoneticRecorded.isNotEmpty) {
        _evaluatePhonetic();
      }
      return;
    }

    if (!_speechReady) {
      _speechReady = await _speech.initialize();
    }

    if (!_speechReady) {
      // 降级：模拟录音
      final item = phonetics[phoneticIndex];
      setState(() {
        _phoneticRecorded = item["word"] as String;
        _isRecordingPhonetic = false;
      });
      _evaluatePhonetic();
      return;
    }

    setState(() {
      _isRecordingPhonetic = true;
      _phoneticRecorded = '';
    });

    _speech.onResult = (text) {
      setState(() => _phoneticRecorded = text);
    };
    _speech.onListeningChange = (listening) {
      if (!listening && _phoneticRecorded.isNotEmpty) {
        _evaluatePhonetic();
      }
      setState(() => _isRecordingPhonetic = listening);
    };

    await _speech.startListening();
  }

  /// [新增] 评估音标发音
  void _evaluatePhonetic() {
    final item = phonetics[phoneticIndex];
    final targetWord = item["word"] as String;

    final result = PronunciationService.evaluateLocal(
      targetWord,
      _phoneticRecorded,
    );

    // 更新分数到 phonetics 列表
    final newScore = result['score'] as int;
    setState(() {
      _phoneticResult = result;
      phonetics[phoneticIndex]["score"] = newScore;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: newScore >= 80
            ? const Color(0xFF58CC02)
            : const Color(0xFFFF6B35),
        content: Text(
          newScore >= 80
              ? '发音很棒！${newScore}分 🎉'
              : '继续加油！${newScore}分 💪',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  void selectCn(int index) {
    setState(() {
      selectedCn = index;
    });

    checkMatch();
  }

  void selectEn(int index) {
    setState(() {
      selectedEn = index;
    });

    checkMatch();
  }

  void checkMatch() {
    if (selectedCn != null && selectedEn != null) {
      final cnWord = matchWords[selectedCn!]["cn"];
      final enWord = matchWords[selectedEn!]["en"];

      bool success = false;

      if ((cnWord == "苹果" && enWord == "apple") ||
          (cnWord == "学校" && enWord == "school") ||
          (cnWord == "医院" && enWord == "hospital") ||
          (cnWord == "机场" && enWord == "airport")) {
        success = true;
      }

      if (success) {
        setState(() {
          matchWords[selectedCn!]["matched"] = true;
          matchWords[selectedEn!]["matched"] = true;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Color(0xFF58CC02),
            content: Text('匹配成功 🎉'),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.red,
            content: Text('匹配错误，再试试'),
          ),
        );
      }

      Future.delayed(const Duration(milliseconds: 300), () {
        setState(() {
          selectedCn = null;
          selectedEn = null;
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      body: SafeArea(
        child: Column(
          children: [
            buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 140),
                child: Column(
                  children: [
                    buildTopBanner(),
                    buildPhoneticSection(),
                    buildGameSection(),
                    buildWrongBookSection(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildHeader() {
    return Container(
      height: 74,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          const Text(
            "练习",
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1F2937),
            ),
          ),
          const Spacer(),
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.search_rounded,
              color: Color(0xFF58CC02),
              size: 24,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildTopBanner() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Container(
        height: 186,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0xFF58CC02),
              Color(0xFF6BE20A),
            ],
          ),
          borderRadius: BorderRadius.circular(34),
        ),
        child: Stack(
          children: [
            Positioned(
              left: 24,
              top: 28,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    "今天练一练",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    "每天10分钟\n把英语变成习惯",
                    style: TextStyle(
                      height: 1.5,
                      color: Colors.white,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              right: 18,
              bottom: 6,
              child: ScaleTransition(
                scale: pulseAnimation,
                child: Image.network(
                  "https://picsum.photos/220",
                  width: 150,
                  height: 150,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildPhoneticSection() {
    final item = phonetics[phoneticIndex];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 26, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Column(
          children: [
            Row(
              children: const [
                Text(
                  "音标专项",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Spacer(),
                Text(
                  "48音素",
                  style: TextStyle(
                    color: Color(0xFF58CC02),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 26),
            Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                color: const Color(0xFFF4FFF0),
                borderRadius: BorderRadius.circular(36),
              ),
              child: Center(
                child: Text(
                  item["symbol"],
                  style: const TextStyle(
                    fontSize: 52,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF58CC02),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              item["word"],
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              item["mouth"],
              style: const TextStyle(
                color: Color(0xFF6B7280),
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 26),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => playSound(item["symbol"]),
                    child: Container(
                      height: 58,
                      decoration: BoxDecoration(
                        color: const Color(0xFF58CC02),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(
                            Icons.volume_up_rounded,
                            color: Colors.white,
                          ),
                          SizedBox(width: 10),
                          Text(
                            "播放示范",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: _recordPhonetic,
                    child: Container(
                      height: 58,
                      decoration: BoxDecoration(
                        color: _isRecordingPhonetic
                            ? Colors.red
                            : const Color(0xFF5B7FD8),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _isRecordingPhonetic
                                ? Icons.mic_rounded
                                : Icons.mic_none_rounded,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            _isRecordingPhonetic ? "录音中..." : "录音练习",
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // [新增] 录音结果展示
            if (_phoneticRecorded.isNotEmpty && _phoneticResult != null) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF4FFF0),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Text(
                      '你说的是: "$_phoneticRecorded"',
                      style: const TextStyle(
                        fontSize: 15,
                        fontStyle: FontStyle.italic,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _phoneticResult!['feedback'] ?? '',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF6B7280),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],

            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: LinearProgressIndicator(
                value: item["score"] / 100,
                minHeight: 14,
                backgroundColor: const Color(0xFFEAECEF),
                color: const Color(0xFF58CC02),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "当前掌握度 ${item["score"]}%",
              style: const TextStyle(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 22),
            Row(
              children: List.generate(
                phonetics.length,
                (index) {
                  return Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          phoneticIndex = index;
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 260),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        height: 52,
                        decoration: BoxDecoration(
                          color: phoneticIndex == index
                              ? const Color(0xFF58CC02)
                              : const Color(0xFFF4F5F7),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Center(
                          child: Text(
                            phonetics[index]["symbol"],
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: phoneticIndex == index
                                  ? Colors.white
                                  : const Color(0xFF1F2937),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildGameSection() {
    final cnList = matchWords;
    final enList = [...matchWords]..shuffle(Random());

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Column(
          children: [
            Row(
              children: const [
                Text(
                  "单词消消乐",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Spacer(),
                Icon(
                  Icons.sports_esports_rounded,
                  color: Color(0xFF58CC02),
                ),
              ],
            ),
            const SizedBox(height: 28),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    children: List.generate(
                      cnList.length,
                      (index) {
                        final matched = cnList[index]["matched"];

                        return GestureDetector(
                          onTap: matched
                              ? null
                              : () => selectCn(index),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 240),
                            margin: const EdgeInsets.only(bottom: 16),
                            height: 62,
                            decoration: BoxDecoration(
                              color: matched
                                  ? const Color(0xFF58CC02)
                                  : selectedCn == index
                                      ? const Color(0xFFE9FFD7)
                                      : const Color(0xFFF6F7F9),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Center(
                              child: Text(
                                cnList[index]["cn"],
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: matched
                                      ? Colors.white
                                      : const Color(0xFF1F2937),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    children: List.generate(
                      enList.length,
                      (index) {
                        final matched = enList[index]["matched"];

                        return GestureDetector(
                          onTap: matched
                              ? null
                              : () => selectEn(index),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 240),
                            margin: const EdgeInsets.only(bottom: 16),
                            height: 62,
                            decoration: BoxDecoration(
                              color: matched
                                  ? const Color(0xFF58CC02)
                                  : selectedEn == index
                                      ? const Color(0xFFE9FFD7)
                                      : const Color(0xFFF6F7F9),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Center(
                              child: Text(
                                enList[index]["en"],
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: matched
                                      ? Colors.white
                                      : const Color(0xFF1F2937),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget buildWrongBookSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
      child: Container(
        height: 420,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Column(
          children: [
            Row(
              children: const [
                Text(
                  "错题本",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Spacer(),
                Text(
                  "可滑动",
                  style: TextStyle(
                    color: Color(0xFF58CC02),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: ListView.builder(
                controller: wrongScroll,
                physics: const BouncingScrollPhysics(),
                itemCount: wrongWords.length,
                itemBuilder: (_, index) {
                  final item = wrongWords[index];

                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8F9FB),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF0EC),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: const Icon(
                            Icons.close_rounded,
                            color: Color(0xFFFF6B35),
                            size: 30,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                item["word"],
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 18,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                item["wrong"],
                                style: const TextStyle(
                                  color: Color(0xFF6B7280),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                item["tip"],
                                style: const TextStyle(
                                  color: Color(0xFFFF6B35),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          "${item["score"]}分",
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// SOURCE: 阅读.txt
// ============================================================


class ReadingPage extends StatefulWidget {
  const ReadingPage({super.key});

  @override
  State<ReadingPage> createState() => _ReadingPageState();
}

class _ReadingPageState extends State<ReadingPage>
    with TickerProviderStateMixin {
  int currentLevel = 0;
  double fontSize = 18;
  bool isUsAccent = true;
  double progress = 0.42;

  OverlayEntry? wordOverlay;

  final List<String> levels = [
    '全部',
    'A1',
    'A2',
    'B1',
    'B2',
    'C1+',
  ];

  final List<Map<String, dynamic>> articles = [
    {
      "title": "How to Order Coffee",
      "level": "A1",
      "emoji": "☕",
      "words": 126,
      "time": "3分钟",
      "score": 4.8,
    },
    {
      "title": "My Daily Morning",
      "level": "A1",
      "emoji": "🌤",
      "words": 158,
      "time": "4分钟",
      "score": 4.7,
    },
    {
      "title": "Tokyo Convenience Store",
      "level": "A2",
      "emoji": "🏪",
      "words": 260,
      "time": "6分钟",
      "score": 4.9,
    },
    {
      "title": "Working From Home",
      "level": "B1",
      "emoji": "💻",
      "words": 380,
      "time": "9分钟",
      "score": 4.6,
    },
  ];

  final String articleContent =
      "Ordering coffee in English is easier than you think. "
      "When you walk into a coffee shop, the barista will usually ask: "
      "\"What can I get for you?\" or \"What would you like?\" "
      "You can simply say: \"I'd like a latte, please.\" or \"Can I have a black coffee?\" "
      "If you want to customize your drink, you can add: \"with oat milk\" or \"no sugar, please.\" "
      "Don't forget to say thank you when you receive your drink!";

  @override
  void dispose() {
    wordOverlay?.remove();
    super.dispose();
  }

  void _showWordPopup(
    BuildContext context,
    Offset position,
    String word,
  ) {
    wordOverlay?.remove();

    wordOverlay = OverlayEntry(
      builder: (_) {
        return Stack(
          children: [
            GestureDetector(
              onTap: () {
                wordOverlay?.remove();
              },
              child: Container(
                color: Colors.black.withOpacity(.12),
              ),
            ),
            Positioned(
              left: position.dx - 100,
              top: position.dy - 160,
              child: Material(
                color: Colors.transparent,
                child: Container(
                  width: 200,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(.12),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        word,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: Color(0xff1F2937),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "点击查看完整释义",
                        style: TextStyle(
                          color: Color(0xff58CC02),
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xff58CC02),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        alignment: Alignment.center,
                        child: const Text(
                          '加入词库',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );

    Overlay.of(context).insert(wordOverlay!);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF7F8FA),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 140),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              _buildFeaturedBanner(),
              _buildCategoryList(),
              _buildLevelTabs(),
              _buildArticleGrid(),
              _buildRecommendSection(),
              _buildReadingStats(),
              const SizedBox(height: 20),
              _buildReader(),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Row(
        children: [
          const Text(
            '阅读',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: Color(0xff1F2937),
            ),
          ),
          const Spacer(),
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.search_rounded,
              color: Color(0xff58CC02),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturedBanner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      height: 180,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xff5B7FD8),
            Color(0xff7FA1F2),
          ],
        ),
        borderRadius: BorderRadius.circular(34),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            top: -20,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(.2),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    '今日精选',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'How to Order Coffee',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  '126词 · A1 · 预计3分钟',
                  style: TextStyle(
                    fontSize: 17,
                    color: Colors.white,
                    height: 1.5,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Text(
                    '开始阅读',
                    style: TextStyle(
                      color: Color(0xff58CC02),
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryList() {
    final categories = [
      {"emoji": "🔥", "name": "热门"},
      {"emoji": "☕", "name": "日常"},
      {"emoji": "🌍", "name": "旅行"},
      {"emoji": "💻", "name": "职场"},
      {"emoji": "🧠", "name": "科技"},
      {"emoji": "🎬", "name": "娱乐"},
    ];

    return Container(
      margin: const EdgeInsets.only(top: 26),
      height: 92,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (_, index) {
          final item = categories[index];

          return Container(
            width: 74,
            margin: const EdgeInsets.only(right: 14),
            child: Column(
              children: [
                Container(
                  width: 62,
                  height: 62,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Center(
                    child: Text(
                      item['emoji']!,
                      style: const TextStyle(fontSize: 28),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  item['name']!,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildLevelTabs() {
    return Container(
      margin: const EdgeInsets.only(top: 20),
      height: 44,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        itemCount: levels.length,
        itemBuilder: (_, index) {
          final selected = currentLevel == index;

          return GestureDetector(
            onTap: () {
              setState(() {
                currentLevel = index;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(horizontal: 22),
              decoration: BoxDecoration(
                color: selected
                    ? const Color(0xff58CC02)
                    : Colors.white,
                borderRadius: BorderRadius.circular(999),
              ),
              alignment: Alignment.center,
              child: Text(
                levels[index],
                style: TextStyle(
                  color: selected ? Colors.white : const Color(0xff6B7280),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildArticleGrid() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: GridView.builder(
        itemCount: articles.length,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          mainAxisExtent: 250,
        ),
        itemBuilder: (_, index) {
          final article = articles[index];

          return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xffEEF8E8),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(28),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        article['emoji'],
                        style: const TextStyle(fontSize: 68),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xff58CC02),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          article['level'],
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        article['title'],
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.35,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${article['words']}词 · ${article['time']}',
                        style: const TextStyle(
                          color: Color(0xff6B7280),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildRecommendSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          Row(
            children: const [
              Text(
                '为你推荐',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 150,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: List.generate(
                4,
                (index) => Container(
                  width: 250,
                  margin: const EdgeInsets.only(right: 16),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xff58CC02),
                        Color(0xff80E73A),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        '🦜',
                        style: TextStyle(fontSize: 40),
                      ),
                      Spacer(),
                      Text(
                        '今天课程配套阅读',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        '读完只需要3分钟',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReadingStats() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 28, 20, 0),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _stat('18', '今日分钟'),
          _stat('42', '阅读天数'),
          _stat('128', '读完文章'),
        ],
      ),
    );
  }

  Widget _stat(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w800,
            color: Color(0xff58CC02),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xff6B7280),
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _buildReader() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(34),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'How to Order Coffee',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              GestureDetector(
                onTap: () {
                  setState(() {
                    fontSize = max(14, fontSize - 2);
                  });
                },
                child: _toolButton('A-'),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: () {
                  setState(() {
                    fontSize = min(28, fontSize + 2);
                  });
                },
                child: _toolButton('A+'),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () {
                  setState(() {
                    isUsAccent = !isUsAccent;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xffEEF8E8),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    isUsAccent ? 'US' : 'UK',
                    style: const TextStyle(
                      color: Color(0xff58CC02),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xffFFF8E7),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Text(
              '长按单词可查词并加入词库',
              style: TextStyle(
                color: Color(0xffC58B00),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 26),
          Wrap(
            runSpacing: 12,
            children: articleContent
                .split(' ')
                .map(
                  (word) => GestureDetector(
                    onLongPressStart: (details) {
                      _showWordPopup(
                        context,
                        details.globalPosition,
                        word.replaceAll(RegExp(r'[^\w]'), ''),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Text(
                        '$word ',
                        style: TextStyle(
                          fontSize: fontSize,
                          height: 1.9,
                          color: const Color(0xff1F2937),
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 30),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 18),
            decoration: BoxDecoration(
              color: const Color(0xff58CC02),
              borderRadius: BorderRadius.circular(22),
            ),
            alignment: Alignment.center,
            child: const Text(
              '读完了',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _toolButton(String text) {
    return Container(
      width: 54,
      height: 54,
      decoration: BoxDecoration(
        color: const Color(0xffEEF8E8),
        borderRadius: BorderRadius.circular(18),
      ),
      alignment: Alignment.center,
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xff58CC02),
          fontWeight: FontWeight.w800,
          fontSize: 16,
        ),
      ),
    );
  }
}

// ============================================================
// SOURCE: 我的.txt
// ============================================================


class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage>
    with TickerProviderStateMixin {
  late AnimationController streakController;
  late AnimationController statsController;
  late AnimationController badgeController;

  late Animation<double> streakAnimation;
  late Animation<double> statsAnimation;
  late Animation<double> badgeAnimation;

  int streakDays = 16;

  final List<Map<String, dynamic>> badges = [
    {
      "emoji": "🌱",
      "title": "第一步",
      "desc": "完成第一节课",
      "unlocked": true,
    },
    {
      "emoji": "⭐",
      "title": "进步之星",
      "desc": "发音提升20分",
      "unlocked": true,
    },
    {
      "emoji": "🔥",
      "title": "学习达人",
      "desc": "连续学习30天",
      "unlocked": true,
    },
    {
      "emoji": "🎤",
      "title": "口语能手",
      "desc": "完成100次跟读",
      "unlocked": false,
    },
    {
      "emoji": "👑",
      "title": "阅读达人",
      "desc": "完成50篇阅读",
      "unlocked": false,
    },
  ];

  final List<Map<String, dynamic>> weekly = [
    {"day": "一", "done": true},
    {"day": "二", "done": true},
    {"day": "三", "done": true},
    {"day": "四", "done": true},
    {"day": "五", "done": true},
    {"day": "六", "done": false},
    {"day": "日", "done": false},
  ];

  @override
  void initState() {
    super.initState();

    streakController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    statsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    badgeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    streakAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(
      CurvedAnimation(
        parent: streakController,
        curve: Curves.elasticOut,
      ),
    );

    statsAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(
      CurvedAnimation(
        parent: statsController,
        curve: Curves.easeOutExpo,
      ),
    );

    badgeAnimation = Tween<double>(
      begin: .7,
      end: 1,
    ).animate(
      CurvedAnimation(
        parent: badgeController,
        curve: Curves.easeOutBack,
      ),
    );

    streakController.forward();

    Future.delayed(
      const Duration(milliseconds: 250),
      () {
        statsController.forward();
      },
    );

    Future.delayed(
      const Duration(milliseconds: 600),
      () {
        badgeController.forward();
      },
    );
  }

  @override
  void dispose() {
    streakController.dispose();
    statsController.dispose();
    badgeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF7F8FA),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 140),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              _buildVipCard(),
              _buildWeeklyCard(),
              _buildStatsGrid(),
              _buildProgressCard(),
              _buildBadges(),
              _buildShareButton(),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 280,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xff7ED7FF),
            Color(0xff5B7FD8),
          ],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(42),
          bottomRight: Radius.circular(42),
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -30,
            top: -20,
            child: Text(
              '🦜',
              style: TextStyle(
                fontSize: 180,
                color: Colors.white.withOpacity(.15),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Spacer(),
                Row(
                  children: [
                    Hero(
                      tag: "avatar",
                      child: Container(
                        width: 88,
                        height: 88,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(.08),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Text(
                            '🦜',
                            style: TextStyle(fontSize: 52),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '无极',
                            style: TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ScaleTransition(
                            scale: streakAnimation,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(.18),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text(
                                    '🔥',
                                    style: TextStyle(fontSize: 18),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '连续学习 $streakDays 天',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(.18),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.settings_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVipCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 22, 20, 0),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xffF5C842),
            Color(0xffFFD968),
          ],
        ),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          const Text(
            '👑',
            style: TextStyle(fontSize: 42),
          ),
          const SizedBox(width: 18),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '解锁全部功能',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xff7A4F00),
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'AI发音评分 · 错题本 · 无限阅读',
                  style: TextStyle(
                    color: Color(0xff9B6200),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              color: const Color(0xff7A4F00),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Text(
              '升级',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 22, 20, 0),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '本周打卡',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: weekly.map((item) {
              final done = item["done"] as bool;
              return Column(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: done
                          ? const Color(0xff58CC02)
                          : const Color(0xffF3F4F6),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Center(
                      child: done
                          ? const Icon(
                              Icons.check_rounded,
                              color: Colors.white,
                              size: 22,
                            )
                          : Text(
                              item["day"],
                              style: const TextStyle(
                                color: Color(0xff9CA3AF),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item["day"],
                    style: TextStyle(
                      fontSize: 12,
                      color: done
                          ? const Color(0xff58CC02)
                          : const Color(0xff9CA3AF),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid() {
    final stats = [
      {"label": "累计词汇", "value": "824", "icon": "📖"},
      {"label": "发音评分", "value": "86", "icon": "🎤"},
      {"label": "完成课程", "value": "28", "icon": "🎓"},
      {"label": "阅读文章", "value": "42", "icon": "📰"},
    ];

    return FadeTransition(
      opacity: statsAnimation,
      child: Container(
        margin: const EdgeInsets.fromLTRB(20, 22, 20, 0),
        child: GridView.builder(
          itemCount: stats.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            mainAxisExtent: 130,
          ),
          itemBuilder: (_, index) {
            final item = stats[index];
            return Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item["icon"]!,
                    style: const TextStyle(fontSize: 30),
                  ),
                  const Spacer(),
                  Text(
                    item["value"]!,
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      color: Color(0xff58CC02),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item["label"]!,
                    style: const TextStyle(
                      color: Color(0xff6B7280),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildProgressCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(34),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '发音进步对比',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _voiceCard(
                title: "第1天",
                score: 52,
                color: const Color(0xffFF6B35),
              ),
              const SizedBox(width: 16),
              _voiceCard(
                title: "第30天",
                score: 86,
                color: const Color(0xff58CC02),
              ),
            ],
          ),
          const SizedBox(height: 24),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: .86),
              duration: const Duration(milliseconds: 1800),
              builder: (_, value, __) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: 14,
                  backgroundColor: const Color(0xffE5E7EB),
                  valueColor: const AlwaysStoppedAnimation(
                    Color(0xff58CC02),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            '你的发音准确度提升了34分 🎉',
            style: TextStyle(
              color: Color(0xff58CC02),
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _voiceCard({
    required String title,
    required int score,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        height: 160,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: color.withOpacity(.08),
          borderRadius: BorderRadius.circular(28),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
            const Spacer(),
            Text(
              '$score',
              style: TextStyle(
                color: color,
                fontSize: 42,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              height: 12,
              decoration: BoxDecoration(
                color: color.withOpacity(.18),
                borderRadius: BorderRadius.circular(999),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: score / 100,
                child: Container(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadges() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: ScaleTransition(
        scale: badgeAnimation,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(34),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '成就徽章',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 22),
              GridView.builder(
                itemCount: badges.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 18,
                  mainAxisSpacing: 18,
                  mainAxisExtent: 150,
                ),
                itemBuilder: (_, index) {
                  final badge = badges[index];
                  final unlocked = badge["unlocked"];

                  return AnimatedContainer(
                    duration: Duration(
                      milliseconds: 300 + (index * 120),
                    ),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: unlocked
                          ? const Color(0xffEEF8E8)
                          : const Color(0xffF3F4F6),
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 62,
                          height: 62,
                          decoration: BoxDecoration(
                            color: unlocked
                                ? Colors.white
                                : Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: Center(
                            child: Text(
                              badge["emoji"],
                              style: TextStyle(
                                fontSize: 34,
                                color: unlocked
                                    ? null
                                    : Colors.grey,
                              ),
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          badge["title"],
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: unlocked
                                ? const Color(0xff1F2937)
                                : const Color(0xff9CA3AF),
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          badge["desc"],
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xff6B7280),
                            fontSize: 11,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShareButton() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 28, 20, 0),
      height: 68,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xff58CC02),
            Color(0xff7BE42B),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xff58CC02).withOpacity(.25),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: const Center(
        child: Text(
          '分享今日学习',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}