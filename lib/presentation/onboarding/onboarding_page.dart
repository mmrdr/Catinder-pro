import 'dart:math';
import 'package:flutter/material.dart';

class OnboardingPage extends StatefulWidget {
  final VoidCallback onCompleted;

  const OnboardingPage({super.key, required this.onCompleted});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  double _pageOffset = 0;

  static const _totalPages = 4;

  final _pages = const [
    _OnboardingData(
      title: 'Welcome to CatTinder!',
      subtitle: 'Find your purr-fect companion.\nSwipe through adorable cats!',
      icon: Icons.pets,
      color: Color(0xFFFF5864),
    ),
    _OnboardingData(
      title: 'Swipe & Match',
      subtitle:
          'Swipe right to like a cat,\nswipe left to skip.\nIt\'s that simple!',
      icon: Icons.swipe,
      color: Color(0xFFFF8A65),
    ),
    _OnboardingData(
      title: 'Explore Breeds',
      subtitle:
          'Browse a catalog of cat breeds.\nSearch and learn about each one!',
      icon: Icons.search,
      color: Color(0xFF7C4DFF),
    ),
    _OnboardingData(
      title: 'Ready to Start?',
      subtitle: 'Create an account and\nstart meeting cats today!',
      icon: Icons.favorite,
      color: Color(0xFF4CAF50),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController.addListener(() {
      setState(() {
        _pageOffset = _pageController.page ?? 0;
      });
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _totalPages - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      widget.onCompleted();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: TextButton(
                  onPressed: widget.onCompleted,
                  child: Text(
                    'Skip',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _totalPages,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                itemBuilder: (context, index) {
                  final page = _pages[index];
                  final diff = _pageOffset - index;
                  return _AnimatedOnboardingStep(
                    data: page,
                    parallaxOffset: diff,
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: _PageIndicator(
                currentPage: _currentPage,
                totalPages: _totalPages,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(32, 0, 32, 48),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _nextPage,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _pages[_currentPage].color,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 4,
                  ),
                  child: Text(
                    _currentPage < _totalPages - 1 ? 'Next' : 'Get Started',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingData {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;

  const _OnboardingData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
  });
}

class _AnimatedOnboardingStep extends StatelessWidget {
  final _OnboardingData data;
  final double parallaxOffset;

  const _AnimatedOnboardingStep({
    required this.data,
    required this.parallaxOffset,
  });

  @override
  Widget build(BuildContext context) {
    final clampedOffset = parallaxOffset.clamp(-1.0, 1.0);
    final rotation = clampedOffset * 0.3;
    final scale = 1.0 - clampedOffset.abs() * 0.3;
    final verticalShift = clampedOffset.abs() * 30;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..rotateZ(rotation)
              ..scale(scale.clamp(0.5, 1.0))
              ..translate(0.0, verticalShift),
            child: _AnimatedCatAvatar(
              icon: data.icon,
              color: data.color,
              breathePhase: clampedOffset,
            ),
          ),
          const SizedBox(height: 48),
          Transform.translate(
            offset: Offset(clampedOffset * -60, 0),
            child: Opacity(
              opacity: (1.0 - clampedOffset.abs() * 1.5).clamp(0.0, 1.0),
              child: Column(
                children: [
                  Text(
                    data.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    data.subtitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 17,
                      color: Colors.grey[600],
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimatedCatAvatar extends StatefulWidget {
  final IconData icon;
  final Color color;
  final double breathePhase;

  const _AnimatedCatAvatar({
    required this.icon,
    required this.color,
    required this.breathePhase,
  });

  @override
  State<_AnimatedCatAvatar> createState() => _AnimatedCatAvatarState();
}

class _AnimatedCatAvatarState extends State<_AnimatedCatAvatar>
    with SingleTickerProviderStateMixin {
  late AnimationController _bounceController;

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _bounceController,
      builder: (context, child) {
        final bounceValue = sin(_bounceController.value * pi) * 8;
        return Transform.translate(
          offset: Offset(0, -bounceValue),
          child: child,
        );
      },
      child: Container(
        width: 160,
        height: 160,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: widget.color.withAlpha(30),
          border: Border.all(color: widget.color.withAlpha(80), width: 3),
          boxShadow: [
            BoxShadow(
              color: widget.color.withAlpha(40),
              blurRadius: 30,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(Icons.pets, size: 50, color: widget.color.withAlpha(60)),
            Icon(widget.icon, size: 70, color: widget.color),
          ],
        ),
      ),
    );
  }
}

class _PageIndicator extends StatelessWidget {
  final int currentPage;
  final int totalPages;

  const _PageIndicator({
    required this.currentPage,
    required this.totalPages,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(totalPages, (index) {
        final isActive = index == currentPage;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          height: 10,
          width: isActive ? 28 : 10,
          decoration: BoxDecoration(
            color: isActive ? const Color(0xFFFF5864) : Colors.grey[300],
            borderRadius: BorderRadius.circular(5),
          ),
        );
      }),
    );
  }
}
