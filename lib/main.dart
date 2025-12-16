import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Import file quản lý routes
import 'helpers/routers.dart';

// Import màn hình chi tiết để xử lý tham số (nếu cần)
import 'screens/course_detail_page.dart';

void main() async {
  // 1. Đảm bảo Flutter binding đã khởi tạo để dùng async trước khi runApp
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Kiểm tra xem user đã nhập tên chưa
  final prefs = await SharedPreferences.getInstance();

  // 👉 [MẸO TEST] Bỏ comment dòng dưới để XÓA DỮ LIỆU, giúp app quay về trang Welcome
  // await prefs.clear();

  final String? userName = prefs.getString("userName");

  // 3. Quyết định màn hình bắt đầu
  // Nếu có tên rồi -> Home, chưa có -> Welcome
  final String startRoute = (userName != null && userName.isNotEmpty)
      ? Routes.home
      : Routes.welcome;

  runApp(MyApp(initialRoute: startRoute));
}

class MyApp extends StatelessWidget {
  final String initialRoute;

  const MyApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // Tắt chữ Debug ở góc phải
      title: 'Lovable Learning App',

      // Cấu hình Theme chung
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: Colors.black),
        ),
      ),

      // Sử dụng route động đã check ở trên (Welcome hoặc Home)
      initialRoute: initialRoute,

      // Danh sách các route tĩnh (Welcome, Onboarding, Home, Games...)
      routes: appRoutes,

      // Xử lý các route cần truyền tham số (Ví dụ: Course Detail cần ID)
      onGenerateRoute: (settings) {
        if (settings.name == Routes.courseDetail) {
          // Lấy tham số arguments truyền vào (ví dụ: Navigator.pushNamed(..., arguments: 'ux-123'))
          final args = settings.arguments as String?;

          return MaterialPageRoute(
            builder: (context) {
              // Truyền ID vào trang chi tiết, nếu không có thì mặc định là '1'
              return CourseDetailPage(courseId: args ?? "1");
            },
          );
        }
        return null; // Các route khác để routes mặc định xử lý
      },
    );
  }
}