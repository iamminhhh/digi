import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'lesson_page.dart'; // <--- Import trang Lesson vừa tạo

class CourseDetailPage extends StatefulWidget {
  final String courseId;

  const CourseDetailPage({super.key, this.courseId = "1"});

  @override
  State<CourseDetailPage> createState() => _CourseDetailPageState();
}

class _CourseDetailPageState extends State<CourseDetailPage> {
  // State cho Tabs
  String activeTab = "lesson"; // 'lesson', 'curriculum', 'mentor'

  // State cho "Read more"
  bool isDescriptionExpanded = false;

  // Data giả lập Lessons
  final List<Map<String, dynamic>> lessons = [
    {"number": 1, "title": "Giới Thiệu", "duration": "5 min"},
    {"number": 2, "title": "Bắt Đầu", "duration": "30 min"},
    {"number": 3, "title": "Ứng Dụng AI Thực Tế", "duration": "25 min"},
    {"number": 4, "title": "Đạo Đức AI", "duration": "30 min"},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      // Dùng Stack để làm Header Background nằm dưới
      body: Stack(
        children: [
          // 1. Hero Banner Background (Lớp dưới cùng)
          Container(
            height: 280, // Chiều cao header
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)], // Primary Gradient
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: const Center(
              // Placeholder animation giống web
              child: Text("​", style: TextStyle(fontSize: 60)),
            ),
          ),

          // 2. Nút Back (Lớp giữa)
          Positioned(
            top: MediaQuery.of(context).padding.top + 10, // Né tai thỏ
            left: 16,
            child: InkWell(
              onTap: () => Navigator.pop(context),
              borderRadius: BorderRadius.circular(50),
              child: Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2), // bg-white/10
                  shape: BoxShape.circle,
                ),
                child: const Icon(LucideIcons.chevronLeft, color: Colors.white),
              ),
            ),
          ),

          // 3. Nội dung chính (Lớp trên cùng - Scroll được)
          SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 220), // Khoảng trống để lộ Header

                // Phần Card thông tin (Đè lên header nhờ logic Column này)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      // --- Main Info Card ---
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5)),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Title & Rating
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Expanded(
                                  child: Text(
                                    "AI LITERACY",
                                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                                  ),
                                ),
                                Row(
                                  children: const [
                                    Icon(Icons.star, color: Colors.amber, size: 20),
                                    SizedBox(width: 4),
                                    Text("4.6", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            // Info Row (Instructor, Students, Duration)
                            Column(
                              children: [
                                _buildInfoRow(LucideIcons.user, "Marry", isBold: true),
                                const SizedBox(height: 8),
                                _buildInfoRow(LucideIcons.users, "150 students"),
                                const SizedBox(height: 8),
                                _buildInfoRow(LucideIcons.clock, "1h 30 min"),
                              ],
                            ),
                            const SizedBox(height: 24),

                            // Description Section
                            const Text("Description", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            Text.rich(
                                TextSpan(
                                    children: [
                                      TextSpan(
                                        text: isDescriptionExpanded
                                            ? "AI Literacy is a course designed to help learners understand and harness the power of artificial intelligence in the digital age. Through foundational knowledge and real-world examples, it equips you with a clear grasp of how AI works, how it can be applied in everyday life and work, and how to think critically about its social and ethical impacts."
                                            : "AI Literacy is a course designed to help learners understand and harness the power of artificial intelligence in the digital age... ",
                                        style: TextStyle(color: Colors.grey[600], height: 1.5, fontSize: 14),
                                      ),
                                      WidgetSpan(
                                        child: GestureDetector(
                                          onTap: () => setState(() => isDescriptionExpanded = !isDescriptionExpanded),
                                          child: Text(
                                            isDescriptionExpanded ? " Show less" : "Read more",
                                            style: const TextStyle(color: Color(0xFF6366F1), fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                      )
                                    ]
                                )
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // --- Custom Tabs ---
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            _buildTabTrigger("Lesson", "lesson"),
                            _buildTabTrigger("Curriculum", "curriculum"),
                            _buildTabTrigger("Mentor", "mentor"),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // --- Tab Content ---
                      _buildTabContent(),

                      const SizedBox(height: 100), // Padding bottom for scrolling
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),

      // Bottom Nav
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF6366F1),
        unselectedItemColor: Colors.grey,
        currentIndex: 1, // Đang ở tab Courses
        showSelectedLabels: false,
        showUnselectedLabels: false,
        items: const [
          BottomNavigationBarItem(icon: Icon(LucideIcons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(LucideIcons.bookOpen), label: "Courses"),
          BottomNavigationBarItem(icon: Icon(LucideIcons.messageCircle), label: "Chat"),
          BottomNavigationBarItem(icon: Icon(LucideIcons.user), label: "Profile"),
        ],
      ),
    );
  }

  // Widget con: Row thông tin nhỏ (Icon + Text)
  Widget _buildInfoRow(IconData icon, String text, {bool isBold = false}) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Text(
          text,
          style: TextStyle(
            color: Colors.black87,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  // Widget con: Tab Button
  Widget _buildTabTrigger(String label, String value) {
    bool isActive = activeTab == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => activeTab = value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isActive ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            boxShadow: isActive ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4)] : [],
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: isActive ? Colors.black : Colors.grey[500],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Logic hiển thị nội dung theo Tab
  Widget _buildTabContent() {
    if (activeTab == "curriculum") {
      return _buildPlaceholderCard("Curriculum content coming soon");
    } else if (activeTab == "mentor") {
      return _buildPlaceholderCard("Mentor information coming soon");
    }
    // Default: Lesson Tab
    return Column(
      children: lessons.map((lesson) => _buildLessonItem(lesson)).toList(),
    );
  }

  Widget _buildPlaceholderCard(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Center(child: Text(text, style: TextStyle(color: Colors.grey[500]))),
    );
  }

  // Widget con: Lesson Item (Đã thêm chức năng chuyển trang)
  Widget _buildLessonItem(Map<String, dynamic> lesson) {
    return GestureDetector(
      onTap: () {
        // Chuyển sang Lesson Page
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const LessonPage()),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[100]!),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4)],
        ),
        child: Row(
          children: [
            // Số thứ tự trong vòng tròn
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFFEEF2FF), // Primary nhạt
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  "${lesson['number']}",
                  style: const TextStyle(color: Color(0xFF6366F1), fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(width: 16),
            // Thông tin bài học
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lesson['title'],
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(LucideIcons.clock, size: 12, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(lesson['duration'], style: const TextStyle(color: Colors.grey, fontSize: 12)),
                    ],
                  )
                ],
              ),
            ),
            // Nút Play
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF6366F1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.play_arrow, color: Colors.white, size: 16),
            )
          ],
        ),
      ),
    );
  }
}