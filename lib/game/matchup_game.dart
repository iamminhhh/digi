import 'dart:math'; // Để random
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:digi/helpers/routers.dart'; // Để navigate về Home

// --- Models ---
class Situation {
  final int id;
  final String text;
  final String correctAnswerId; // ID của EthicsIssue đúng (ví dụ "A", "B")
  final int displayNumber;

  Situation({required this.id, required this.text, required this.correctAnswerId, required this.displayNumber});
}

class EthicsIssue {
  final String id; // A, B, C, D
  final String text;
  final Color color;
  final Color borderColor; // Màu viền đậm hơn

  EthicsIssue({required this.id, required this.text, required this.color, required this.borderColor});
}

class MatchUpGame extends StatefulWidget {
  const MatchUpGame({super.key});

  @override
  State<MatchUpGame> createState() => _MatchUpGameState();
}

class _MatchUpGameState extends State<MatchUpGame> with SingleTickerProviderStateMixin {
  // --- Game State ---
  List<Situation> situations = [];
  List<EthicsIssue> ethicsIssues = [];
  Map<int, String> matches = {}; // Map<SituationId, EthicsIssueId>
  Map<int, bool> feedback = {};  // Map<SituationId, isCorrect>
  bool showCompletion = false;

  // Animation controller cho hiệu ứng rung (Shake)
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;
  int? shakingId; // ID của situation đang rung

  // Data gốc
  final List<Map<String, dynamic>> originalSituations = [
    {"text": "Ứng dụng AI chấm bài không công bằng giữa học sinh nam và nữ.", "originalAnswer": 0},
    {"text": "Chatbot tiết lộ thông tin bạn gõ cho người khác.", "originalAnswer": 1},
    {"text": "Xe tự lái đâm phải người đi đường.", "originalAnswer": 2},
    {"text": "Học sinh không hiểu vì sao AI báo 'bài làm của bạn đạo văn'.", "originalAnswer": 3}
  ];

  final List<Map<String, dynamic>> originalEthicsIssues = [
    {"text": "Công bằng (Bias)", "color": Colors.blue},
    {"text": "Quyền riêng tư (Privacy)", "color": Colors.green},
    {"text": "Trách nhiệm (Accountability)", "color": Colors.orange},
    {"text": "Minh bạch (Transparency)", "color": Colors.red}
  ];

  @override
  void initState() {
    super.initState();
    _initGame();

    // Setup Shake Animation
    _shakeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _shakeAnimation = Tween<double>(begin: 0, end: 10)
        .chain(CurveTween(curve: Curves.elasticIn))
        .animate(_shakeController)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _shakeController.reset();
          setState(() => shakingId = null);
        }
      });
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  void _initGame() {
    final random = Random();

    // 1. Shuffle Situations
    List<Map<String, dynamic>> shuffledSitData = List.from(originalSituations)..shuffle(random);

    // 2. Shuffle Ethics Issues
    List<Map<String, dynamic>> shuffledEthicsData = List.from(originalEthicsIssues)..shuffle(random);

    List<String> letters = ['A', 'B', 'C', 'D'];

    // 3. Map Ethics Issues
    List<EthicsIssue> tempEthics = [];
    for (int i = 0; i < shuffledEthicsData.length; i++) {
      var item = shuffledEthicsData[i];
      // Ép kiểu Color an toàn (MaterialColor -> Color)
      Color baseColor = (item['color'] as MaterialColor)[400]!;
      Color borderColor = (item['color'] as MaterialColor)[700]!;

      tempEthics.add(EthicsIssue(
        id: letters[i],
        text: "${letters[i]}. ${item['text']}",
        color: baseColor,
        borderColor: borderColor,
      ));
    }

    // 4. Map Situations và tìm đáp án đúng dựa trên index gốc
    List<Situation> tempSituations = [];
    for (int i = 0; i < shuffledSitData.length; i++) {
      var sit = shuffledSitData[i];
      int originalAnsIndex = sit['originalAnswer'];

      // Tìm xem cái Ethics Issue gốc (theo index) giờ đang nằm ở đâu trong list đã shuffle
      var targetOriginalIssue = originalEthicsIssues[originalAnsIndex];
      int newIndex = shuffledEthicsData.indexOf(targetOriginalIssue);
      String correctLetter = letters[newIndex];

      tempSituations.add(Situation(
        id: i, // ID dùng index hiện tại
        text: sit['text'],
        correctAnswerId: correctLetter,
        displayNumber: i + 1,
      ));
    }

    setState(() {
      situations = tempSituations;
      ethicsIssues = tempEthics;
      matches = {};
      feedback = {};
      showCompletion = false;
    });
  }

  void _handleDrop(int situationId, String droppedIssueId) {
    // Check Correct
    final situation = situations.firstWhere((s) => s.id == situationId);
    bool isCorrect = situation.correctAnswerId == droppedIssueId;

    setState(() {
      matches[situationId] = droppedIssueId;
      feedback[situationId] = isCorrect;
    });

    if (!isCorrect) {
      // Trigger Shake
      setState(() => shakingId = situationId);
      _shakeController.forward();
    }

    // Check Win Condition
    if (matches.length == situations.length) {
      bool allCorrect = situations.every((s) => matches[s.id] == s.correctAnswerId);
      if (allCorrect) {
        Future.delayed(const Duration(milliseconds: 500), () {
          _showCompletionDialog();
        });
      }
    }
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: Colors.purple[50],
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(LucideIcons.sparkles, color: Colors.amber),
                  SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      "Chúc mừng hoàn thành!",
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(LucideIcons.sparkles, color: Colors.amber),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                "Hãy ghi nhớ 4 nguyên tắc đạo đức AI:",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              // Info Cards
              _buildReviewCard("🟦 Công bằng (Bias)", "AI có thể học theo định kiến → cần kiểm soát dữ liệu", Colors.blue[100]!, Colors.blue[700]!),
              _buildReviewCard("🟩 Riêng tư (Privacy)", "Bảo vệ thông tin cá nhân, không tự ý chia sẻ", Colors.green[100]!, Colors.green[700]!),
              _buildReviewCard("🟨 Trách nhiệm", "Con người chịu trách nhiệm khi AI gây lỗi", Colors.orange[100]!, Colors.orange[700]!),
              _buildReviewCard("🟥 Minh bạch", "Người dùng có quyền biết cách AI ra quyết định", Colors.red[100]!, Colors.red[700]!),

              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.purple[100], borderRadius: BorderRadius.circular(8)),
                child: const Text(
                  "Ghi nhớ: Một AI 'đạo đức' không chỉ thông minh — mà còn phản ánh giá trị con người.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontStyle: FontStyle.italic, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _initGame(); // Reset
                      },
                      child: const Text("Chơi lại"),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.pop(context); // Back về course hoặc home
                      },
                      child: const Text("Tiếp tục học"),
                    ),
                  )
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF4FF), // bg-pink-50 gradient-ish
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(LucideIcons.chevronLeft, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Match-Up: AI Ethics", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              "Kéo vấn đề đạo đức thả vào tình huống tương ứng",
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),

            // Layout Flutter: Column (Situations) -> Column (Draggables)
            // Vì màn hình điện thoại hẹp, để dọc sẽ dễ nhìn hơn ngang (Grid 2 cột)

            // --- CỘT A: Situations (Drop Targets) ---
            const Text("TÌNH HUỐNG", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: situations.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final sit = situations[index];
                final matchedIssueId = matches[sit.id];
                final isCorrect = feedback[sit.id];
                final matchedIssue = matchedIssueId != null
                    ? ethicsIssues.firstWhere((e) => e.id == matchedIssueId)
                    : null;

                // Shake Animation Logic
                double offsetX = 0;
                if (shakingId == sit.id) {
                  offsetX = sin(_shakeController.value * pi * 4) * 5; // Rung lắc
                }

                return Transform.translate(
                  offset: Offset(offsetX, 0),
                  child: DragTarget<String>(
                    onWillAccept: (data) => matchedIssueId == null, // Chỉ nhận nếu chưa có match
                    onAccept: (data) => _handleDrop(sit.id, data),
                    builder: (context, candidateData, rejectedData) {
                      bool isHovering = candidateData.isNotEmpty;

                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isHovering ? Colors.blue[50] : (matchedIssue != null
                              ? (isCorrect! ? Colors.green[50] : Colors.red[50])
                              : Colors.white),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: matchedIssue != null
                                  ? (isCorrect! ? Colors.green : Colors.red)
                                  : (isHovering ? Colors.blue : Colors.grey[300]!),
                              width: 2,
                              style: matchedIssue == null ? BorderStyle.solid : BorderStyle.solid
                          ),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4)],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("${sit.displayNumber}. ", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo)),
                                Expanded(child: Text(sit.text, style: const TextStyle(fontSize: 14))),
                              ],
                            ),

                            // Hiển thị kết quả match
                            if (matchedIssue != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: matchedIssue.color,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        matchedIssue.text,
                                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Icon(
                                      isCorrect! ? LucideIcons.checkCircle : LucideIcons.xCircle,
                                      color: isCorrect ? Colors.green : Colors.red,
                                      size: 20,
                                    )
                                  ],
                                ),
                              ),

                            if (matchedIssue == null && !isHovering)
                              Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: Center(
                                  child: Text(
                                    "Thả vào đây",
                                    style: TextStyle(fontSize: 12, color: Colors.grey[400], fontStyle: FontStyle.italic),
                                  ),
                                ),
                              )
                          ],
                        ),
                      );
                    },
                  ),
                );
              },
            ),

            const SizedBox(height: 32),

            // --- CỘT B: Draggables (Ethics Issues) ---
            const Text("VẤN ĐỀ ĐẠO ĐỨC (Kéo thả)", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: ethicsIssues.map((issue) {
                bool isUsed = matches.containsValue(issue.id);

                return Draggable<String>(
                  data: issue.id,
                  // Widget khi đang kéo (nhỏ hơn chút)
                  feedback: Material(
                    color: Colors.transparent,
                    child: _buildEthicsCard(issue, isDragging: true),
                  ),
                  // Widget gốc khi đang kéo (làm mờ đi)
                  childWhenDragging: Opacity(
                    opacity: 0.3,
                    child: _buildEthicsCard(issue),
                  ),
                  // Widget gốc bình thường
                  child: isUsed
                      ? Opacity(opacity: 0.3, child: _buildEthicsCard(issue)) // Đã dùng thì mờ đi
                      : _buildEthicsCard(issue),
                );
              }).toList(),
            ),

            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  // Widget thẻ Ethics
  Widget _buildEthicsCard(EthicsIssue issue, {bool isDragging = false}) {
    return Container(
      width: isDragging ? 160 : 150, // Kích thước cố định để Wrap đẹp
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: issue.color,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          if (isDragging) BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  issue.text,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Icon(Icons.drag_indicator, color: Colors.white54, size: 16)
        ],
      ),
    );
  }

  // Widget Card Review trong Dialog
  Widget _buildReviewCard(String title, String desc, Color bgColor, Color borderColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: borderColor)),
          Text(desc, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}