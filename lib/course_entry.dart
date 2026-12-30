import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'course_art.dart';

const glinaFont = 'Glina Script';

const entryBackground = Color(0xff161f24);
const entryAccent = Color(0xffeed3a5);
const splashBackground = Color(0xffe6c38b);

class CourseEntry extends StatefulWidget {
  const CourseEntry({super.key, required this.onStart});

  final VoidCallback onStart;

  @override
  State<CourseEntry> createState() => _CourseEntryState();
}

class _CourseEntryState extends State<CourseEntry>
    with SingleTickerProviderStateMixin {
  static const _eyes = CourseArt('eyes.svg');
  static const _mascot = CourseArt('mascot.svg');
  static const _fadeOut = Interval(
    2000 / 2400,
    2200 / 2400,
    curve: Curves.easeIn,
  );
  static const _fadeIn = Interval(2200 / 2400, 1, curve: Curves.easeOut);

  late final AnimationController _transition = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
    animationBehavior: AnimationBehavior.preserve,
  )..forward();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _eyes.loadBytes(context).ignore();
    _mascot.loadBytes(context).ignore();
  }

  @override
  void dispose() {
    _transition.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _transition,
    builder: (context, _) {
      final progress = _transition.value;
      final reducedMotion = MediaQuery.disableAnimationsOf(context);
      final splash = progress < (reducedMotion ? _fadeOut.begin : _fadeOut.end);
      final opacity = reducedMotion
          ? 1.0
          : splash
          ? 1 - _fadeOut.transform(progress)
          : _fadeIn.transform(progress);
      final background = reducedMotion
          ? (splash ? splashBackground : entryBackground)
          : Color.lerp(
              splashBackground,
              entryBackground,
              const Interval(
                2000 / 2400,
                1,
                curve: Curves.easeInOut,
              ).transform(progress),
            );

      return Scaffold(
        backgroundColor: background,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 402),
              child: IgnorePointer(
                ignoring: splash || (!reducedMotion && progress < 1),
                child: Opacity(opacity: opacity, child: _buildScreen(splash)),
              ),
            ),
          ),
        ),
      );
    },
  );

  Widget _buildScreen(bool splash) => Stack(
    fit: StackFit.expand,
    children: [
      Align(
        alignment: Alignment(0, splash ? -.05 : -.03),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture(
              splash ? _eyes : _mascot,
              key: ValueKey(splash),
              width: splash ? 280 : 226,
              height: splash ? 173 : 226,
            ),
            if (!splash)
              const Text(
                'ПЕЛЬНЯШКА',
                style: TextStyle(color: entryAccent, fontFamily: glinaFont),
              ),
          ],
        ),
      ),
      if (splash)
        const Align(
          alignment: Alignment(0, .74),
          child: Text(
            'ПЕЛЬНЯШКА',
            style: TextStyle(
              color: Colors.white,
              fontSize: 38,
              fontFamily: glinaFont,
            ),
          ),
        )
      else
        Align(
          alignment: const Alignment(0, .73),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                onPressed: widget.onStart,
                style: FilledButton.styleFrom(
                  backgroundColor: entryAccent,
                  foregroundColor: entryBackground,
                  textStyle: const TextStyle(
                    fontSize: 21,
                    fontFamily: glinaFont,
                  ),
                ),
                child: const Text('Начать'),
              ),
            ),
          ),
        ),
    ],
  );
}
