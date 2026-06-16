import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive/hive.dart';
import 'main_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController controller = PageController();
  int currentPage = 0;

  final slides = const [
    SlideData(
      icon: Icons.mood_outlined,
      color1: Color(0xFF8ED9A8),
      color2: Color(0xFF62C993),
      title: "Tune into your\nmood",
      body:
          "Quick daily check-ins help you notice\npatterns before stress builds.",
    ),
    SlideData(
      icon: Icons.timer_outlined,
      color1: Color(0xFFA4EAF8),
      color2: Color(0xFF7ED8EA),
      title: "Deep focus, less\nchaos",
      body:
          "Pomodoro sessions with ambient\nsounds keep your study time\nintentional.",
    ),
    SlideData(
      icon: Icons.favorite_border_rounded,
      color1: Color(0xFFFBE5C8),
      color2: Color(0xFFF7CAA2),
      title: "Prevent burnout\nearly",
      body: "Gentle nudges when your energy dips\n- rest is part of the plan.",
    ),
    SlideData(
      icon: Icons.auto_awesome_rounded,
      color1: Color(0xFF8ED9A8),
      color2: Color(0xFF62C993),
      title: "Emotional analytics",
      body: "See how mood, sleep and study habits\nshape your week.",
    ),
  ];

  void goNext() {
    if (currentPage == slides.length - 1) {
      Hive.box('aiBox').put('onboardingComplete', true);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainScreen()),
      );
    } else {
      controller.nextPage(
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void skip() {
    Hive.box('aiBox').put('onboardingComplete', true);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MainScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8EF),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 26),
          child: Column(
            children: [
              Row(
                children: [
                  Text(
                    "PulseCampus",
                    style: GoogleFonts.plusJakartaSans(
                      color: const Color(0xFF58B978),
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: skip,
                    child: Text(
                      "Skip",
                      style: GoogleFonts.plusJakartaSans(
                        color: const Color(0xFF858B84),
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),

              Expanded(
                child: PageView.builder(
                  controller: controller,
                  itemCount: slides.length,
                  onPageChanged: (index) {
                    setState(() => currentPage = index);
                  },
                  itemBuilder: (context, index) {
                    final slide = slides[index];

                    return Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: SizedBox(
                          width: 320,
                          child: Column(
                            children: [
                              const SizedBox(height: 55),

                              Container(
                                width: 230,
                                height: 230,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [slide.color1, slide.color2],
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: slide.color2
                                        ..withValues(alpha: 0.28),
                                      blurRadius: 38,
                                      spreadRadius: 5,
                                      offset: const Offset(0, 18),
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Container(
                                    width: 95,
                                    height: 95,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white.withValues(
                                        alpha: 0.45,
                                      ),
                                    ),
                                    child: Icon(
                                      slide.icon,
                                      size: 48,
                                      color: const Color(0xFF58B978),
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 55),

                              Text(
                                slide.title,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 31,
                                  height: 1.18,
                                  fontWeight: FontWeight.w900,
                                  color: const Color(0xFF08251B),
                                ),
                              ),

                              const SizedBox(height: 18),

                              Text(
                                slide.body,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.plusJakartaSans(
                                  color: const Color(0xFF6D7770),
                                  fontSize: 17,
                                  height: 1.45,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),

                              const SizedBox(height: 20),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(slides.length, (index) {
                  final active = currentPage == index;

                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: active ? 30 : 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: active
                          ? const Color(0xFF58B978)
                          : const Color(0xFFD7D8CF),
                      borderRadius: BorderRadius.circular(30),
                    ),
                  );
                }),
              ),

              const SizedBox(height: 30),

              GestureDetector(
                onTap: goNext,
                child: Container(
                  width: double.infinity,
                  height: 58,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF87D8A7), Color(0xFF5FCB94)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF62C993).withValues(alpha: 0.30),
                        blurRadius: 22,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      currentPage == slides.length - 1
                          ? "Get started   ->"
                          : "Continue   ->",
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 17,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SlideData {
  final IconData icon;
  final Color color1;
  final Color color2;
  final String title;
  final String body;

  const SlideData({
    required this.icon,
    required this.color1,
    required this.color2,
    required this.title,
    required this.body,
  });
}
