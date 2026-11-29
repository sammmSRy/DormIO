import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/state/dormio_app_state.dart';
import '../../core/theme/dormio_theme.dart';
import '../../widgets/dormio_brand_widgets.dart';
import 'onboarding_welcome_screen.dart';

class SplashLoadingScreen extends StatefulWidget {
  const SplashLoadingScreen({super.key});

  @override
  State<SplashLoadingScreen> createState() => _SplashLoadingScreenState();
}

class _SplashLoadingScreenState extends State<SplashLoadingScreen> {
  bool _showLoadingPhase = false;
  double _progress = 0.15;
  Timer? _phaseTimer;
  Timer? _progressTimer;

  @override
  void initState() {
    super.initState();

    _phaseTimer = Timer(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      setState(() => _showLoadingPhase = true);

      _progressTimer = Timer.periodic(const Duration(milliseconds: 180), (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }
        setState(() {
          _progress = (_progress + 0.12).clamp(0.0, 1.0);
        });
        if (_progress >= 1.0) {
          timer.cancel();
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const OnboardingWelcomeScreen()),
          );
        }
      });
    });
  }

  @override
  void dispose() {
    _phaseTimer?.cancel();
    _progressTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final areaLabel = DormioStateScope.of(context).areaLabel;

    return Scaffold(
      backgroundColor: DormioColors.primaryBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          child: Column(
            children: [
              const Spacer(flex: 2),
              const DormioLogoMark(size: 104),
              const SizedBox(height: 28),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _showLoadingPhase ? _buildLoadingBody(context) : _buildOpeningBody(context),
              ),
              const Spacer(flex: 3),
              Text(
                _showLoadingPhase ? 'Find a place. Feel at home.' : 'A little closer to home.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: DormioColors.darkOlive,
                      fontWeight: FontWeight.w600,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                _showLoadingPhase ? areaLabel : 'Made for student life in Manila.',
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOpeningBody(BuildContext context) {
    return Column(
      key: const ValueKey('opening'),
      children: [
        Text(
          'Find. Share. Live Better.',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 25),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 10),
        Text(
          'Your space. Your people. Your new chapter.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: DormioColors.mutedText,
              ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildLoadingBody(BuildContext context) {
    return Column(
      key: const ValueKey('loading'),
      children: [
        Text(
          'Getting your space ready',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 24),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 10),
        Text(
          'A calmer kind of student living\nis just a moment away.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: DormioColors.mutedText,
              ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 28),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: _progress,
            minHeight: 6,
            backgroundColor: DormioColors.secondaryBackground,
            valueColor: const AlwaysStoppedAnimation<Color>(DormioColors.primaryAccent),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Loading your DormIO experience...',
          style: Theme.of(context).textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}