import 'package:flutter/material.dart';
import 'package:digi/helpers/routers.dart'; // Đảm bảo đường dẫn đúng

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  List<String> selected = [];

  // Data mẫu
  final interests = [
    {
      "id": "ai-literacy",
      "label": "AI\nLITERACY",
      "image": "assets/images/ailit.png",
      "number": "1"
    },
    {
      "id": "design-thinking",
      "label": "DESIGN\nTHINKING",
      "image": "assets/images/design.png",
      "number": "2"
    }
  ];

  void toggle(String id) {
    setState(() {
      selected.contains(id) ? selected.remove(id) : selected.add(id);
    });
  }

  void continueNext() {
    Navigator.pushReplacementNamed(context, Routes.home);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // --- HEADER (CLOSE BUTTON) ---
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  GestureDetector(
                    onTap: continueNext,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.grey[50], // Màu nền siêu nhạt
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close, size: 24, color: Colors.grey),
                    ),
                  ),
                ],
              ),
            ),

            // --- SCROLLABLE CONTENT ---
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 10),
                    // Title
                    const Text(
                      "WHAT'S\nYOUR INTEREST?",
                      style: TextStyle(
                        fontSize: 34, // Size chữ chuẩn
                        height: 1.1,
                        fontWeight: FontWeight.w900, // Siêu đậm
                        color: Color(0xFF2563EB), // Blue 600
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "Get specific about the things you interested",
                      style: TextStyle(fontSize: 16, color: Colors.grey[500]),
                    ),
                    const SizedBox(height: 32),

                    // --- LAYOUT CHÍNH ---

                    // 1. CARD TO (AI LITERACY) - Chiếm full chiều ngang
                    if (interests.isNotEmpty)
                      _buildBigCard(interests[0]),

                    const SizedBox(height: 16),

                    // 2. HÀNG DƯỚI (DESIGN THINKING + ADD BUTTON)
                    Row(
                      children: [
                        // Card Design Thinking
                        Expanded(
                          child: AspectRatio(
                            aspectRatio: 1, // Hình vuông
                            child: _buildSmallCard(interests[1]),
                          ),
                        ),

                        const SizedBox(width: 16), // Khoảng cách giữa 2 ô

                        // Nút Add More
                        Expanded(
                          child: AspectRatio(
                            aspectRatio: 1, // Hình vuông
                            child: _buildAddMoreButton(),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),

            // --- BOTTOM BUTTONS ---
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: continueNext,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0, // Flat design giống mẫu
                      ),
                      child: const Text(
                        "CONTINUE",
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: continueNext,
                    child: Text(
                      "SKIP",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[400],
                        letterSpacing: 1.0,
                      ),
                    ),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  // --- WIDGET 1: CARD TO (AI Literacy) ---
  Widget _buildBigCard(Map<String, String> item) {
    String id = item['id']!;
    bool isSelected = selected.contains(id);

    return GestureDetector(
      onTap: () => toggle(id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 220, // Tăng chiều cao lên để giống mẫu
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC), // Slate-50 (Màu nền xám rất nhạt)
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? const Color(0xFF2563EB) : Colors.transparent,
            width: 3,
          ),
        ),
        child: Stack(
          children: [
            // Số thứ tự (Top Left)
            Positioned(
              top: 20,
              left: 20,
              child: Container(
                width: 32, height: 32,
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                child: Center(
                  child: Text(
                    item['number']!,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black87),
                  ),
                ),
              ),
            ),

            // Chữ tiêu đề (Top Right)
            Positioned(
              top: 24,
              right: 24,
              child: Text(
                item['label']!,
                textAlign: TextAlign.right,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF2563EB),
                  height: 1.1,
                ),
              ),
            ),

            // Hình ảnh (To và nằm lệch phải dưới)
            Positioned(
              bottom: 0,
              right: 0,
              left: 0,
              child: Center(
                child: Image.asset(
                  item['image']!,
                  height: 140, // Ảnh to lên
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(Icons.smart_toy, size: 80, color: Colors.blue),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- WIDGET 2: CARD NHỎ (Design Thinking) ---
  Widget _buildSmallCard(Map<String, String> item) {
    String id = item['id']!;
    bool isSelected = selected.contains(id);

    return GestureDetector(
      onTap: () => toggle(id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC), // Slate-50
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? const Color(0xFF2563EB) : Colors.transparent,
            width: 3,
          ),
        ),
        child: Stack(
          children: [
            // Số thứ tự (Top Left) - Nhỏ hơn xíu
            Positioned(
              top: 16,
              left: 16,
              child: Container(
                width: 24, height: 24,
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6)),
                child: Center(
                  child: Text(
                    item['number']!,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.black87),
                  ),
                ),
              ),
            ),

            // Chữ tiêu đề (Top Right)
            Positioned(
              top: 16,
              right: 16,
              child: Text(
                item['label']!,
                textAlign: TextAlign.right,
                style: const TextStyle(
                  fontSize: 13, // Chữ nhỏ hơn cho vừa ô
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF2563EB),
                  height: 1.1,
                ),
              ),
            ),

            // Hình ảnh (Bottom Left) - Giống mẫu hình 2
            Positioned(
              bottom: 10,
              left: 10,
              child: Image.asset(
                item['image']!,
                width: 80, // Kích thước vừa vặn góc trái
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Icon(Icons.settings, size: 50, color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- WIDGET 3: NÚT ADD ---
  Widget _buildAddMoreButton() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC), // Slate-50
        borderRadius: BorderRadius.circular(24),
      ),
      child: Center(
        child: Icon(Icons.add, size: 48, color: Colors.grey[400]),
      ),
    );
  }
}