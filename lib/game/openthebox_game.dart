import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:digi/helpers/routers.dart'; // Để dùng Routes.home

// 1. Model Data
class BoxContent {
  final int id;
  final String title;
  final IconData icon;
  final Color color; // Màu nền nhẹ (bg-pink-100)
  final Color darkColor; // Màu đậm cho text/icon
  final String description;
  final String examples;
  final String technology;
  final String benefits;
  final String risks;
  final String quiz;
  final String question;

  BoxContent({
    required this.id,
    required this.title,
    required this.icon,
    required this.color,
    required this.darkColor,
    required this.description,
    required this.examples,
    required this.technology,
    required this.benefits,
    required this.risks,
    required this.quiz,
    required this.question,
  });
}

class OpenTheBoxGame extends StatefulWidget {
  const OpenTheBoxGame({super.key});

  @override
  State<OpenTheBoxGame> createState() => _OpenTheBoxGameState();
}

class _OpenTheBoxGameState extends State<OpenTheBoxGame> {
  // State
  List<int> openedBoxes = [];
  bool showReward = false;

  // Data
  final List<BoxContent> boxContents = [
    BoxContent(
      id: 1,
      title: "Trợ lý ảo",
      icon: LucideIcons.messageSquare,
      color: Colors.pink[50]!,
      darkColor: Colors.pink,
      description: "AI hiểu và phản hồi giọng nói của bạn một cách thông minh",
      examples: "Siri, Alexa, Google Assistant, ChatGPT",
      technology: "Xử lý ngôn ngữ tự nhiên (NLP)",
      benefits: "Giúp thực hiện tác vụ nhanh chóng chỉ bằng giọng nói",
      risks: "Có thể nghe nhầm hoặc hiểu sai ý bạn muốn nói",
      quiz: "Khi bạn nói 'Hey Siri', đó là AI đang hiểu và phản hồi bằng ngôn ngữ tự nhiên.",
      question: "Bạn đã từng dùng trợ lý ảo nào chưa?",
    ),
    BoxContent(
      id: 2,
      title: "Gợi ý nội dung",
      icon: LucideIcons.shoppingCart,
      color: Colors.purple[50]!,
      darkColor: Colors.purple,
      description: "AI phân tích thói quen của bạn để gợi ý phim, video, sản phẩm",
      examples: "Shopee, Netflix, TikTok, Spotify",
      technology: "Machine Learning và phân tích hành vi người dùng",
      benefits: "Tiết kiệm thời gian tìm kiếm nội dung yêu thích",
      risks: "Dễ bị cuốn vào 'vòng lặp sở thích' và bỏ lỡ nội dung đa dạng",
      quiz: "Bạn có nhận thấy TikTok hay Shopee gợi đúng thứ bạn thích không?",
      question: "Bạn có thấy mình xem TikTok lâu hơn dự định không?",
    ),
    BoxContent(
      id: 3,
      title: "Dịch máy",
      icon: LucideIcons.globe,
      color: Colors.blue[50]!,
      darkColor: Colors.blue,
      description: "AI giúp dịch ngôn ngữ nhanh chóng giữa các quốc gia",
      examples: "Google Translate, DeepL",
      technology: "Deep Learning hiểu ngữ cảnh và văn hóa",
      benefits: "Kết nối toàn cầu, học ngoại ngữ dễ dàng",
      risks: "Đôi khi dịch sai ý nghĩa văn hóa hoặc cảm xúc",
      quiz: "Bạn có từng thấy Google Translate dịch sai câu nào chưa?",
      question: "Bạn có tin tưởng 100% vào bản dịch của AI không?",
    ),
    BoxContent(
      id: 4,
      title: "Y học",
      icon: LucideIcons.heart,
      color: Colors.red[50]!,
      darkColor: Colors.red,
      description: "AI giúp bác sĩ đọc X-ray và phát hiện bệnh sớm",
      examples: "AI chẩn đoán ung thư phổi, tim mạch, da liễu",
      technology: "Computer Vision và mạng nơ-ron sâu",
      benefits: "Chẩn đoán nhanh và chính xác hơn, cứu sống nhiều người",
      risks: "Nếu dữ liệu sai → chẩn đoán sai → hậu quả nghiêm trọng",
      quiz: "Bạn nghĩ AI có thể thay thế bác sĩ không?",
      question: "Bạn có tin tưởng để AI quyết định phương pháp điều trị cho mình?",
    ),
    BoxContent(
      id: 5,
      title: "Xe tự hành",
      icon: LucideIcons.car,
      color: Colors.green[50]!,
      darkColor: Colors.green,
      description: "AI giúp xe 'nhìn, hiểu, phản ứng' mà không cần tài xế",
      examples: "Tesla Autopilot, Waymo, xe tự lái",
      technology: "Cảm biến, camera, LiDAR và mạng nơ-ron",
      benefits: "Giảm tai nạn do lỗi con người, giải phóng thời gian lái xe",
      risks: "Nếu AI gây tai nạn, ai chịu trách nhiệm?",
      quiz: "Nếu xe tự lái đâm người, lỗi thuộc về ai?",
      question: "Bạn có dám ngồi trên xe tự lái không?",
    ),
    BoxContent(
      id: 6,
      title: "Giáo dục",
      icon: LucideIcons.graduationCap,
      color: Colors.amber[50]!,
      darkColor: Colors.amber[800]!,
      description: "AI giúp cá nhân hóa việc học: chấm bài, gợi ý bài, luyện nói",
      examples: "ChatGPT, Duolingo, Khanmigo",
      technology: "Adaptive Learning và xử lý ngôn ngữ tự nhiên",
      benefits: "Học theo tốc độ riêng, nhận phản hồi tức thì",
      risks: "Học sinh ỷ lại vào AI, không tự học và suy nghĩ",
      quiz: "Bạn đã từng dùng AI để học bài nào chưa?",
      question: "Bạn dùng AI để hiểu bài hay để copy đáp án?",
    ),
  ];

  void _handleBoxClick(BoxContent box) {
    // 1. Mark as opened
    if (!openedBoxes.contains(box.id)) {
      setState(() {
        openedBoxes.add(box.id);
      });
      // Check if all opened
      if (openedBoxes.length == boxContents.length) {
        Future.delayed(const Duration(milliseconds: 800), () {
          setState(() => showReward = true);
        });
      }
    }

    // 2. Show Detail Modal
    _showDetailModal(box);
  }

  void _showDetailModal(BoxContent box) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Cho phép full chiều cao
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Modal
              CircleAvatar(
                radius: 32,
                backgroundColor: box.color,
                child: Icon(box.icon, color: box.darkColor, size: 32),
              ),
              const SizedBox(height: 16),
              Text(box.title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(box.description, textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: Colors.grey[700])),
              const SizedBox(height: 24),

              // Content Blocks
              _buildInfoBlock("📱 Ví dụ thực tế:", box.examples, Colors.blue[50]!, Colors.blue[900]!),
              _buildInfoBlock("⚡ Công nghệ:", box.technology, Colors.purple[50]!, Colors.purple[900]!),
              _buildInfoBlock("✅ Lợi ích:", box.benefits, Colors.green[50]!, Colors.green[900]!),
              _buildInfoBlock("⚠️ Rủi ro:", box.risks, Colors.red[50]!, Colors.red[900]!),
              _buildInfoBlock("🎯 Mini Quiz:", box.quiz, Colors.amber[50]!, Colors.amber[900]!),
              _buildInfoBlock("💭 Câu hỏi gợi mở:", box.question, Colors.pink[50]!, Colors.pink[900]!, isItalic: true),

              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                ),
                child: const Text("Đóng"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [Colors.yellow, Colors.orange]),
                shape: BoxShape.circle,
              ),
              child: const Icon(LucideIcons.sparkles, color: Colors.white, size: 40),
            ),
            const SizedBox(height: 16),
            const Text(
              "Chúc mừng bạn!",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.orange),
            ),
            const SizedBox(height: 8),
            const Text(
              "Bạn đã khám phá hết 6 ứng dụng của AI!",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: const [
                  Text("🌟 Tổng kết kiến thức", style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Text("AI đang hiện diện khắp nơi. Hãy sử dụng AI đúng cách, có đạo đức và vì con người.", textAlign: TextAlign.center),
                  SizedBox(height: 12),
                  Text(
                    '"AI thông minh nhờ con người,\nnhưng con người cần khôn ngoan khi dùng AI."',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontStyle: FontStyle.italic, color: Colors.purple, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    // Reset game
                    setState(() {
                      openedBoxes = [];
                      showReward = false;
                    });
                    Navigator.pop(context);
                  },
                  child: const Text("Chơi lại"),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context); // Đóng Dialog
                    Navigator.pushNamedAndRemoveUntil(context, Routes.home, (route) => false);
                  },
                  child: const Text("Về trang chủ"),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F9FF), // bg-blue-50
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // --- Header ---
              const SizedBox(height: 16),
              Text(
                "Open the Box",
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.blue[600]),
              ),
              const SizedBox(height: 8),
              Text(
                "Khám phá 6 ứng dụng thú vị của AI trong cuộc sống!",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
                ),
                child: Text(
                  "Đã mở: ${openedBoxes.length}/6 hộp",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 32),

              // --- Grid Boxes ---
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, // 2 cột (hoặc 3 nếu muốn giống web trên iPad)
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.9,
                ),
                itemCount: boxContents.length,
                itemBuilder: (context, index) {
                  final box = boxContents[index];
                  final isOpened = openedBoxes.contains(box.id);

                  return GestureDetector(
                    onTap: () => _handleBoxClick(box),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeOutBack,
                      decoration: BoxDecoration(
                        color: box.color,
                        borderRadius: BorderRadius.circular(16),
                        border: isOpened ? Border.all(color: box.darkColor, width: 2) : Border.all(color: Colors.transparent),
                        boxShadow: isOpened ? [BoxShadow(color: box.darkColor.withOpacity(0.3), blurRadius: 8)] : [],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 60, height: 60,
                            decoration: BoxDecoration(
                              color: isOpened ? Colors.white : Colors.white54,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isOpened ? box.icon : LucideIcons.gift,
                              color: isOpened ? box.darkColor : Colors.grey,
                              size: 30,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            box.title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isOpened ? "Nhấn để xem" : "Nhấn để mở",
                            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 32),

              // --- Reward Box (Chỉ hiện khi đủ 6 hộp) ---
              if (showReward)
                GestureDetector(
                  onTap: _showCompletionDialog,
                  child: TweenAnimationBuilder(
                    tween: Tween<double>(begin: 0.8, end: 1.0),
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.elasticOut,
                    builder: (context, double value, child) {
                      return Transform.scale(scale: value, child: child);
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [Color(0xFFFEF3C7), Color(0xFFFEE2E2)]), // yellow to orange/pink
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.amber, width: 4),
                        boxShadow: [BoxShadow(color: Colors.amber.withOpacity(0.4), blurRadius: 10)],
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(colors: [Colors.yellow, Colors.orange]),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(LucideIcons.gift, color: Colors.white, size: 40),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            "🎁 Hộp thưởng đặc biệt",
                            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.deepOrange),
                          ),
                          const Text("Chúc mừng! Nhấn để nhận phần thưởng", style: TextStyle(color: Colors.black54)),
                        ],
                      ),
                    ),
                  ),
                ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  // Widget con để render các khối text trong Modal
  Widget _buildInfoBlock(String title, String content, Color bgColor, Color textColor, {bool isItalic = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
          const SizedBox(height: 4),
          Text(
            content,
            style: TextStyle(
              fontSize: 14,
              fontStyle: isItalic ? FontStyle.italic : FontStyle.normal,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}