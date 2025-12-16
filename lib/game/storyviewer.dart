import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

// Model cho Story
class Story {
  final int id;
  final String title;
  final String subtitle;
  final String illustration;
  final String conclusion;

  Story({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.illustration,
    required this.conclusion,
  });
}

class StoryViewer extends StatefulWidget {
  final List<Story> stories;
  final VoidCallback onComplete; // Hàm gọi khi chạy hết story
  final VoidCallback onClose;    // Hàm gọi khi bấm nút X

  const StoryViewer({
    super.key,
    required this.stories,
    required this.onComplete,
    required this.onClose,
  });

  @override
  State<StoryViewer> createState() => _StoryViewerState();
}

class _StoryViewerState extends State<StoryViewer> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  int currentIndex = 0;

  @override
  void initState() {
    super.initState();
    // Tạo bộ đếm thời gian 5 giây cho mỗi story
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );

    // Lắng nghe trạng thái: Khi chạy xong 5s -> chuyển story tiếp theo
    _animController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _nextStory();
      }
    });

    // Bắt đầu chạy
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _nextStory() {
    if (currentIndex < widget.stories.length - 1) {
      setState(() {
        currentIndex++;
      });
      _animController.reset(); // Reset thanh thời gian
      _animController.forward(); // Chạy lại
    } else {
      // Hết story cuối cùng
      widget.onComplete();
    }
  }

  void _previousStory() {
    if (currentIndex > 0) {
      setState(() {
        currentIndex--;
      });
      _animController.reset();
      _animController.forward();
    } else {
      // Nếu đang ở story đầu tiên mà back -> Reset lại từ đầu
      _animController.reset();
      _animController.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    final story = widget.stories[currentIndex];

    return Scaffold(
      backgroundColor: Colors.black, // Story thường nền tối
      body: SafeArea(
        child: Stack(
          children: [
            // 1. Progress Bars (Thanh tiến trình trên cùng)
            Positioned(
              top: 10,
              left: 10,
              right: 10,
              child: Row(
                children: widget.stories.asMap().entries.map((entry) {
                  int index = entry.key;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: _buildProgressBar(index),
                    ),
                  );
                }).toList(),
              ),
            ),

            // 2. Nội dung chính (Title, Image, Text)
            // Dùng Center để nội dung nằm giữa
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      story.illustration,
                      style: const TextStyle(fontSize: 100), // text-8xl
                    ),
                    const SizedBox(height: 32),
                    Text(
                      story.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      story.subtitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.white70, // text-muted-foreground
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Box Conclusion (Kết luận)
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6366F1).withOpacity(0.1), // bg-primary/10
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFF6366F1), // border-primary
                          width: 2,
                        ),
                      ),
                      child: Text(
                        story.conclusion,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF8B5CF6), // text-primary (purple accent)
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 3. Touch Areas (Vùng cảm ứng để Next/Prev)
            // Đặt Layer này lên trên cùng nhưng trong suốt
            Row(
              children: [
                // Bên trái: Back
                Expanded(
                  child: GestureDetector(
                    onTap: _previousStory,
                    behavior: HitTestBehavior.translucent, // Bắt sự kiện kể cả khi trong suốt
                    child: Container(color: Colors.transparent),
                  ),
                ),
                // Bên phải: Next
                Expanded(
                  child: GestureDetector(
                    onTap: _nextStory,
                    behavior: HitTestBehavior.translucent,
                    child: Container(color: Colors.transparent),
                  ),
                ),
              ],
            ),

            // 4. Close Button (Nút X)
            Positioned(
              top: 20,
              right: 16,
              child: GestureDetector(
                onTap: widget.onClose,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.2), // bg-black/20
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(LucideIcons.x, color: Colors.white, size: 24),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget con để vẽ thanh Progress
  Widget _buildProgressBar(int index) {
    // Nếu index < current -> Đã xem -> Full 100%
    // Nếu index > current -> Chưa xem -> 0%
    // Nếu index == current -> Đang chạy -> AnimationController value

    if (index < currentIndex) {
      return const LinearProgressIndicator(
        value: 1.0,
        backgroundColor: Colors.white24,
        color: Colors.white,
        minHeight: 4,
      );
    } else if (index > currentIndex) {
      return const LinearProgressIndicator(
        value: 0.0,
        backgroundColor: Colors.white24,
        color: Colors.white,
        minHeight: 4,
      );
    } else {
      // Dùng AnimatedBuilder để chỉ render lại thanh progress này mỗi frame
      return AnimatedBuilder(
        animation: _animController,
        builder: (context, child) {
          return LinearProgressIndicator(
            value: _animController.value,
            backgroundColor: Colors.white24,
            color: Colors.white,
            minHeight: 4,
          );
        },
      );
    }
  }
}