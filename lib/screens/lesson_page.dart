import 'dart:ui'; // Để dùng ImageFilter.blur
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

class LessonPage extends StatefulWidget {
  const LessonPage({super.key});

  @override
  State<LessonPage> createState() => _LessonPageState();
}

class _LessonPageState extends State<LessonPage> {
  // State logic
  bool showQuiz = false;
  int currentStoryIndex = 0;
  final PageController _pageController = PageController();

  // Data Stories (Giữ nguyên nội dung)
  final List<Map<String, dynamic>> stories = [
    {
      "id": 1,
      "title": "AI KHÔNG BIẾT GÌ CẢ",
      "subtitle": "Ngày đầu AI ra đời: nó chẳng biết gì. Con người đưa vào dữ liệu – ảnh mèo, meme, tin tức, drama. AI học từ chúng ta, cả cái hay lẫn cái dở.",
      "illustration": "🤖",
      "conclusion": "Muốn AI thông minh, con người phải dạy nó đúng.",
    },
    {
      "id": 2,
      "title": "AI KHÔNG NGHĨ – NÓ CHỈ ĐOÁN",
      "subtitle": "AI nhìn quả chuối và nói 'đây là cái điện thoại' vì nó thấy vài tấm ảnh giống vậy. AI không có não. Nó chỉ chọn điều có vẻ hợp lý.",
      "illustration": "🍌",
      "conclusion": "Đừng nhầm giữa thông minh và trúng xác suất.",
    },
    {
      "id": 3,
      "title": "AI ĐÔI KHI NÓI SAI",
      "subtitle": "AI nói: 'Cá voi là loài chim biết bơi!' Sai rành rành… mà nói cực kỳ chắc. Dùng AI mà không kiểm chứng = tự biến mình thành bot.",
      "illustration": "🐋",
      "conclusion": "AI không biết sự thật – con người phải tỉnh táo.",
    },
    {
      "id": 4,
      "title": "DÙNG AI ĐỂ SÁNG TẠO HƠN",
      "subtitle": "AI vẽ một bức tranh tuyệt đẹp. Đẹp thật, nhưng AI không biết vì sao vẽ vậy. Con người thêm nét nguệch ngoạc, cảm xúc riêng.",
      "illustration": "🎨",
      "conclusion": "AI giỏi tạo, nhưng con người giỏi cảm.",
    },
  ];

  // Logic chuyển story
  void _onTapNext() {
    if (currentStoryIndex < stories.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      // Hết story -> Hiện Quiz
      setState(() {
        showQuiz = true;
      });
    }
  }

  void _onTapPrevious() {
    if (currentStoryIndex > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  // Logic Quiz
  void handleUnderstand() {
    // Chuyển sang trang Memory Game (Tạo placeholder ở bước sau)
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const MemoryGamePlaceholder()),
    );
  }

  void handleNotUnderstand() {
    setState(() {
      showQuiz = false;
      currentStoryIndex = 0; // Reset về đầu
    });
    // Jump về trang đầu tiên
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_pageController.hasClients) {
        _pageController.jumpToPage(0);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Story thường có nền tối hoặc full màn hình
      body: Stack(
        children: [
          // 1. STORY VIEWER SECTION
          GestureDetector(
            onTapUp: (details) {
              // Chia màn hình làm 2: Bấm trái -> Back, Bấm phải -> Next
              final screenWidth = MediaQuery.of(context).size.width;
              if (details.globalPosition.dx < screenWidth / 3) {
                _onTapPrevious();
              } else {
                _onTapNext();
              }
            },
            child: PageView.builder(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(), // Chặn vuốt tay để bắt buộc bấm (giống Story) hoặc để true nếu muốn vuốt
              onPageChanged: (index) {
                setState(() => currentStoryIndex = index);
              },
              itemCount: stories.length,
              itemBuilder: (context, index) {
                final story = stories[index];
                return Container(
                  color: const Color(0xFF1A1F2C), // Màu nền tối (bg-background dark mode)
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        story['illustration'],
                        style: const TextStyle(fontSize: 100),
                      ),
                      const SizedBox(height: 40),
                      Text(
                        story['title'],
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        story['subtitle'],
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 40),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: Text(
                          story['conclusion'],
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFF8B5CF6), // Primary color
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      )
                    ],
                  ),
                );
              },
            ),
          ),

          // 2. STORY PROGRESS BARS (Thanh chạy trên đầu)
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 10,
            right: 10,
            child: Row(
              children: List.generate(stories.length, (index) {
                return Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    height: 4,
                    decoration: BoxDecoration(
                      color: index <= currentStoryIndex
                          ? Colors.white // Đã xem
                          : Colors.white.withOpacity(0.3), // Chưa xem
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                );
              }),
            ),
          ),

          // 3. CLOSE BUTTON
          Positioned(
            top: MediaQuery.of(context).padding.top + 24,
            right: 16,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: const Icon(LucideIcons.x, color: Colors.white, size: 28),
            ),
          ),

          // 4. QUIZ OVERLAY (Hiển thị khi showQuiz = true)
          if (showQuiz)
            Positioned.fill(
              child: ClipRRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10), // Hiệu ứng blur
                  child: Container(
                    color: Colors.black.withOpacity(0.5), // bg-black/50
                    child: Center(
                      child: Container(
                        margin: const EdgeInsets.all(24),
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            )
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text("🤔", style: TextStyle(fontSize: 60)),
                            const SizedBox(height: 16),
                            const Text(
                              "Hiểu chưa?",
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 24),
                            // Button: Hiểu rồi
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton(
                                onPressed: handleUnderstand,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF6366F1), // Primary
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  "Hiểu rồi",
                                  style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            // Button: Chưa hiểu
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: OutlinedButton(
                                onPressed: handleNotUnderstand,
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: Colors.grey),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  "Chưa hiểu",
                                  style: TextStyle(fontSize: 16, color: Colors.black87),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// --- Placeholder Page cho Memory Game ---
class MemoryGamePlaceholder extends StatelessWidget {
  const MemoryGamePlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Memory Game")),
      body: const Center(child: Text("Memory Game Screen goes here")),
    );
  }
}