import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage>
    with SingleTickerProviderStateMixin {
  bool showNameInput = false;
  String name = "";

  late AnimationController _controller;
  late Animation<double> fadeAnim;
  late Animation<double> scaleAnim;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
        duration: const Duration(milliseconds: 700), vsync: this);

    fadeAnim = Tween<double>(begin: 1, end: 0).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    scaleAnim = Tween<double>(begin: 1, end: 0.95).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  Future<void> _handleContinue() async {
    if (name.trim().isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("userName", name);

    if (mounted) {
      Navigator.pushNamed(context, "/onboarding");
    }
  }

  void _handleShowInput() {
    _controller.forward();
    setState(() => showNameInput = true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background gradient blue
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xff42a5f5), Color(0xff2196f3)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          // Characters with fade/scale animation
          if (!showNameInput)
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (_, child) => Opacity(
                  opacity: fadeAnim.value,
                  child: Transform.scale(
                    scale: scaleAnim.value,
                    child: child,
                  ),
                ),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 180),
                    child: Image.asset(
                      "assets/images/character.png",
                      width: 260,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),

          // Logo Digi (only when name input is hidden)
          if (!showNameInput)
            Positioned(
              top: MediaQuery.of(context).size.height * 0.48,
              left: 0,
              right: 0,
              child: Center(
                child: Image.asset(
                  "assets/images/logo-digi.png",
                  width: 120,
                ),
              ),
            ),

          // Bottom container with animation
          AnimatedPositioned(
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeInOut,
            left: showNameInput ? 0 : -20,
            right: showNameInput ? 0 : -20,
            bottom: 0,
            height: showNameInput ? MediaQuery.of(context).size.height : MediaQuery.of(context).size.height * 0.52,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: showNameInput
                    ? BorderRadius.zero
                    : const BorderRadius.only(
                  topLeft: Radius.elliptical(200, 120),
                  topRight: Radius.elliptical(200, 120),
                ),
                boxShadow: showNameInput
                    ? []
                    : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    offset: const Offset(0, -10),
                    blurRadius: 30,
                  )
                ],
              ),

              // Content inside bottom section
              child: showNameInput ? _buildNameInput() : _buildStartButton(),
            ),
          ),
        ],
      ),
    );
  }

  /// When NOT showing input → show title + arrow button
  Widget _buildStartButton() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            "Ứng dụng học tập số\nAdventure Begins\nHere",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 20,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 40),
          GestureDetector(
            onTap: _handleShowInput,
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: Colors.blue,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.arrow_right_alt,
                  color: Colors.white, size: 32),
            ),
          ),
        ],
      ),
    );
  }

  /// When showing input → show form
  Widget _buildNameInput() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            Image.asset(
              "assets/welcome-characters-new.png",
              width: 180,
            ),
            const SizedBox(height: 20),
            const Text(
              "What's your name?",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),

            // Name input
            TextField(
              decoration: InputDecoration(
                hintText: "Enter your name",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
              onChanged: (value) => setState(() => name = value),
              onSubmitted: (_) => _handleContinue(),
            ),

            const SizedBox(height: 20),

            // Continue button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: name.trim().isEmpty ? null : _handleContinue,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  textStyle: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                child: const Text("CONTINUE"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
