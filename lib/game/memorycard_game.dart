import 'dart:async';
import 'dart:math'; // Để dùng Random
import 'dart:ui';   // Để dùng BackdropFilter
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:digi/screens/home_page.dart'; // Import để quay về Home

// 1. Model cho thẻ bài
class MemoryCard {
  final int id;      // ID riêng biệt của thẻ (để loop key)
  final String text; // Nội dung
  final int pairId;  // ID cặp (để so sánh giống nhau)

  MemoryCard({required this.id, required this.text, required this.pairId});
}

class MemoryGamePage extends StatefulWidget {
  const MemoryGamePage({super.key});

  @override
  State<MemoryGamePage> createState() => _MemoryGamePageState();
}

class _MemoryGamePageState extends State<MemoryGamePage> {
  // --- State Variables ---
  List<MemoryCard> cards = [];
  List<int> flippedIndices = []; // Lưu index thẻ đang lật (tối đa 2)
  Set<int> matchedIndices = {};  // Lưu index thẻ đã ghép đúng
  bool isChecking = false;       // Khóa màn hình khi đang so sánh

  // Data gốc
  final List<Map<String, dynamic>> cardPairsData = [
    {"pairId": 1, "cards": ["AI không biết gì cả", "AI học từ con người"]},
    {"pairId": 2, "cards": ["AI chỉ đoán", "Không thực sự hiểu"]},
    {"pairId": 3, "cards": ["AI nói sai", "Phải kiểm tra lại"]},
    {"pairId": 4, "cards": ["AI giúp sáng tạo", "Con người thêm cảm xúc"]},
  ];

  @override
  void initState() {
    super.initState();
    _initializeGame();
  }

  // Hàm khởi tạo/reset game
  void _initializeGame() {
    List<MemoryCard> tempCards = [];
    int idCounter = 0;

    for (var pair in cardPairsData) {
      int pId = pair['pairId'];
      List<String> contents = pair['cards'];
      for (String text in contents) {
        tempCards.add(MemoryCard(id: idCounter++, text: text, pairId: pId));
      }
    }

    // Trộn thẻ ngẫu nhiên
    tempCards.shuffle(Random());

    setState(() {
      cards = tempCards;
      flippedIndices = [];
      matchedIndices = {};
      isChecking = false;
    });
  }

  // Logic khi bấm vào thẻ
  void _onCardTap(int index) {
    // 1. Chặn nếu đang check, hoặc thẻ đã lật, hoặc thẻ đã hoàn thành
    if (isChecking || flippedIndices.contains(index) || matchedIndices.contains(index)) {
      return;
    }

    // 2. Lật thẻ
    setState(() {
      flippedIndices.add(index);
    });

    // 3. Nếu đã lật đủ 2 thẻ -> Kiểm tra
    if (flippedIndices.length == 2) {
      setState(() => isChecking = true); // Khóa click

      int firstIndex = flippedIndices[0];
      int secondIndex = flippedIndices[1];

      // So sánh pairId
      if (cards[firstIndex].pairId == cards[secondIndex].pairId) {
        // --- MATCH ---
        Timer(const Duration(milliseconds: 500), () {
          setState(() {
            matchedIndices.add(firstIndex);
            matchedIndices.add(secondIndex);
            flippedIndices = []; // Reset lật
            isChecking = false;  // Mở khóa
          });
        });
      } else {
        // --- NO MATCH ---
        Timer(const Duration(milliseconds: 1000), () {
          setState(() {
            flippedIndices = []; // Úp lại hết
            isChecking = false;  // Mở khóa
          });
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Kiểm tra hoàn thành game
    bool isComplete = cards.isNotEmpty && matchedIndices.length == cards.length;

    return Scaffold(
      // Gradient Background: from-purple-100 via-pink-50 to-blue-100
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFF3E8FF), Color(0xFFFDF2F8), Color(0xFFDBEAFE)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  // Header
                  const Text(
                    "Trò chơi ghi nhớ",
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Ghép đúng các cặp kiến thức đã học",
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 32),

                  // Game Grid
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: GridView.builder(
                        itemCount: cards.length,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2, // 2 cột
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 1.0, // Hình vuông
                        ),
                        itemBuilder: (context, index) {
                          final card = cards[index];
                          final isFlipped = flippedIndices.contains(index);
                          final isMatched = matchedIndices.contains(index);
                          final showFace = isFlipped || isMatched;

                          return GestureDetector(
                            onTap: () => _onCardTap(index),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),
                              transitionBuilder: (Widget child, Animation<double> animation) {
                                // Hiệu ứng lật đơn giản (Fade + Scale)
                                return ScaleTransition(scale: animation, child: child);
                              },
                              child: showFace
                                  ? _buildFrontFace(card, isMatched) // Mặt trước (Text)
                                  : _buildBackFace(),               // Mặt sau (Icon)
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // --- Victory Overlay ---
          if (isComplete)
            Positioned.fill(
              child: ClipRRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5), // Blur nền
                  child: Container(
                    color: Colors.black.withOpacity(0.5),
                    child: Center(
                      child: Container(
                        margin: const EdgeInsets.all(32),
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 20, offset: const Offset(0, 10))
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text("🎉", style: TextStyle(fontSize: 60)),
                            const SizedBox(height: 16),
                            const Text(
                              "Tuyệt vời!",
                              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "Bạn đã hiểu về AI rồi!",
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                            const SizedBox(height: 24),

                            // Buttons
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: ElevatedButton(
                                onPressed: () {
                                  // Quay về Home và xóa hết stack cũ
                                  Navigator.pushAndRemoveUntil(
                                    context,
                                    MaterialPageRoute(builder: (context) => const HomePage()),
                                        (route) => false,
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF6366F1),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                child: const Text("Quay lại trang chủ", style: TextStyle(color: Colors.white)),
                              ),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: OutlinedButton(
                                onPressed: () {
                                  // Logic "Tiếp tục học" -> Có thể back về CourseDetail
                                  // Ở đây mình giả lập là reset game để chơi lại
                                  _initializeGame();
                                },
                                style: OutlinedButton.styleFrom(
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                child: const Text("Chơi lại", style: TextStyle(color: Colors.black87)),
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

  // Widget mặt trước (Hiển thị text)
  Widget _buildFrontFace(MemoryCard card, bool isMatched) {
    return Container(
      key: ValueKey("front_${card.id}"),
      width: double.infinity,
      height: double.infinity,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        // Nếu match thì dùng gradient nổi bật, không thì nền trắng
        gradient: isMatched
            ? const LinearGradient(colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)]) // Primary gradient
            : null,
        color: isMatched ? null : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4, offset: const Offset(0, 2))
        ],
        border: isMatched ? null : Border.all(color: Colors.grey[200]!),
      ),
      child: Center(
        child: Text(
          card.text,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: isMatched ? Colors.white : Colors.black87,
          ),
        ),
      ),
    );
  }

  // Widget mặt sau (Hiển thị icon úp)
  Widget _buildBackFace() {
    return Container(
      key: const ValueKey("back"),
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))
        ],
      ),
      child: const Center(
        child: Text("🎴", style: TextStyle(fontSize: 40)),
      ),
    );
  }
}