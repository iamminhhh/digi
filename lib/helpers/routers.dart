import 'package:flutter/material.dart';

// Import Screens
import '../screens/welcome_page.dart';     // <--- Mới
import '../screens/onboarding_page.dart';  // <--- Mới
import '../screens/home_page.dart';
import '../screens/lesson_page.dart';
import '../screens/course_detail_page.dart';

// Import Games
import '../game/memorycard_game.dart';
import '../game/openthebox_game.dart';
import '../game/matchup_game.dart';

class Routes {
  // Định nghĩa tên đường dẫn
  static const String welcome = '/';           // Màn hình đầu tiên
  static const String onboarding = '/onboarding';
  static const String home = '/home';          // Đổi từ '/' thành '/home' để khớp với code Onboarding của bạn

  static const String courseDetail = '/course-detail';
  static const String lesson = '/lesson';

  // Games
  static const String gameMemory = '/games/memory';
  static const String gameOpenBox = '/games/open-box';
  static const String gameMatchUp = '/games/match-up';
}

final Map<String, WidgetBuilder> appRoutes = {
  Routes.welcome: (context) => const WelcomePage(),
  Routes.onboarding: (context) => const OnboardingPage(),
  Routes.home: (context) => const HomePage(),

  Routes.lesson: (context) => const LessonPage(),

  // Games
  Routes.gameMemory: (context) => const MemoryGamePage(),
  Routes.gameOpenBox: (context) => const OpenTheBoxGame(),
  Routes.gameMatchUp: (context) => const MatchUpGame(),
};