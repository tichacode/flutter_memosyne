// https://devthantzin.medium.com/step-by-step-guide-to-flutter-intro-onboarding-screens-pure-flutter-no-packages-28f2d9cb7e07

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:go_router/go_router.dart';

import 'package:memosyne/features/onboarding/widgets/dot_indicators.dart';
import 'package:memosyne/features/onboarding/onboarding_content.dart';
import 'package:memosyne/l10n/app_localizations.dart';

class OnboardingContents {
  final String title;
  final String desc;
  final String image;

  OnboardingContents({
    required this.title,
    required this.desc,
    required this.image,
  });
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late PageController _controller;
  int _currentPage = 0;

  @override
  void initState() {
    _controller = PageController();
    super.initState();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool("onboarding_completed", true);

    context.push('/calendar');
  }

  List<OnboardingContents> _OnboardingData() {
    final l10n = AppLocalizations.of(context)!;
    return [
      OnboardingContents(
        title: l10n.onboardingWelcomeTitle,
        image: "assets/onboarding_screen/intro - welcome.JPG",
        desc: l10n.onboardingWelcomeDesc,
      ),
      OnboardingContents(
        title: l10n.onboardingTaskTitle,
        image: "assets/onboarding_screen/intro - task.png",
        desc: l10n.onboardingTaskDesc,
      ),
      OnboardingContents(
        title: l10n.onboardingNoteTitle,
        image: "assets/onboarding_screen/intro - note.png",
        desc: l10n.onboardingNoteDesc,
      ),
      OnboardingContents(
        title: l10n.onboardingEndTitle,
        image: "assets/onboarding_screen/intro - end.JPG",
        desc: l10n.onboardingEndDesc,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final List<OnboardingContents> contents = _OnboardingData();
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            /// PageView with swipe
            PageView.builder(
              controller: _controller,
              onPageChanged: (value) => setState(() => _currentPage = value),
              itemCount: contents.length,
              itemBuilder: (context, index) {
                final item = contents[index];

                return AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    double pageOffset = 0;
                    if (_controller.hasClients) {
                      pageOffset =
                          _controller.page ??
                          _controller.initialPage.toDouble();
                    }
                    double delta = index - pageOffset;
                    double scale = 1 - (delta.abs() * 0.2);
                    double translate = delta * 50;

                    return Transform.translate(
                      offset: Offset(translate, 0),
                      child: Transform.scale(
                        scale: scale.clamp(0.8, 1.0),
                        child: OnboardingContent(
                          image: item.image,
                          title: item.title,
                          desc: item.desc,
                        ),
                      ),
                    );
                  },
                );
              },
            ),

            /// Skip Button (Top-right)
            Positioned(
              top: 20,
              right: 20,
              child: TextButton(
                onPressed: () => _controller.jumpToPage(contents.length - 1),
                child: Text(
                  l10n.skip,
                  style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            /// Bottom Controls + Dot indicators
            Positioned(
              bottom: 30,
              left: 20,
              right: 20,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  /// Dot indicators with animated size
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      contents.length,
                      (index) =>
                          DotIndicator(index: index, currentPage: _currentPage),
                    ),
                  ),
                  const SizedBox(height: 15),

                  /// Back / Next / Start Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _currentPage == 0
                          ? const SizedBox(width: 70)
                          : ElevatedButton(
                              onPressed: () => _controller.previousPage(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeInOut,
                              ),
                              child: Icon(Icons.navigate_before, size: 20,),
                            ),
                      _currentPage == contents.length - 1
                          ? ElevatedButton(
                              onPressed: _completeOnboarding,
                              child: Text(l10n.start),
                            )
                          : ElevatedButton(
                              onPressed: () => _controller.nextPage(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeInOut,
                              ),
                              child: Icon(Icons.navigate_next, size: 20,),
                            ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}