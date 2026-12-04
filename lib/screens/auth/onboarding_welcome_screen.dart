import 'package:flutter/material.dart';
import '../../core/state/dormio_app_state.dart';
import '../../core/theme/dormio_theme.dart';
import '../../widgets/dormio_brand_widgets.dart';
import 'create_account_screen.dart';
import 'sign_in_screen.dart';

class OnboardingWelcomeScreen extends StatefulWidget {
  const OnboardingWelcomeScreen({super.key});

  @override
  State<OnboardingWelcomeScreen> createState() => _OnboardingWelcomeScreenState();
}

class _OnboardingWelcomeScreenState extends State<OnboardingWelcomeScreen> {
  String _selectedLang = 'EN';

  @override
  Widget build(BuildContext context) {
    final state = DormioStateScope.of(context);

    return Scaffold(
      backgroundColor: DormioColors.primaryBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: DormioColors.secondaryBackground,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: DormioColors.beige.withValues(alpha: 0.7)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.location_on_outlined, size: 15, color: DormioColors.darkOlive),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              state.campusEdition,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: DormioColors.text,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  PopupMenuButton<String>(
                    initialValue: _selectedLang,
                    onSelected: (val) => setState(() => _selectedLang = val),
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'EN', child: Text('EN — English')),
                      PopupMenuItem(value: 'FIL', child: Text('FIL — Filipino')),
                    ],
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                      decoration: BoxDecoration(
                        color: DormioColors.secondaryBackground,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: DormioColors.beige.withValues(alpha: 0.7)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.language, size: 15, color: DormioColors.darkOlive),
                          const SizedBox(width: 5),
                          Text(
                            _selectedLang,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: DormioColors.text,
                            ),
                          ),
                          const Icon(Icons.keyboard_arrow_down, size: 16, color: DormioColors.text),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: DormioColors.secondaryBackground.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: DormioColors.beige.withValues(alpha: 0.6)),
                ),
                child: Column(
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.bottomCenter,
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                          child: Container(
                            height: 195,
                            width: double.infinity,
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Color(0xFFE5D7C3), Color(0xFFCBB89D)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: CustomPaint(painter: _SanctuaryRoomPainter()),
                                ),
                                Positioned(
                                  top: 12,
                                  right: 12,
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: const BoxDecoration(
                                      color: DormioColors.white,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.wb_twilight,
                                      size: 18,
                                      color: DormioColors.darkOlive,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  bottom: 28,
                                  left: 14,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: DormioColors.white,
                                      borderRadius: BorderRadius.circular(20),
                                      boxShadow: [
                                        BoxShadow(
                                          color: DormioColors.text.withValues(alpha: 0.08),
                                          blurRadius: 8,
                                        ),
                                      ],
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        CircleAvatar(
                                          radius: 4,
                                          backgroundColor: DormioColors.primaryAccent,
                                        ),
                                        SizedBox(width: 6),
                                        Text(
                                          '98% Mindful Match',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: DormioColors.text,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Positioned(
                          bottom: -32,
                          child: DormioLogoMark(size: 64),
                        ),
                      ],
                    ),
                    const SizedBox(height: 40),
                    Text(
                      'DormIO',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 28),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Find. Share. Live Better.',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: DormioColors.darkOlive,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Text(
                        'Curated co-living sanctuaries crafted for students and thoughtful companions.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 13),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              const _FeatureCard(
                icon: Icons.eco_outlined,
                title: 'Curated Student Sanctuaries',
                subtitle: 'Boutique spaces harmonized for rest and deep study.',
                badgeText: 'Zero\nNoise',
                badgeColor: DormioColors.softSagePill,
              ),
              const SizedBox(height: 10),
              const _FeatureCard(
                icon: Icons.cleaning_services_outlined,
                title: 'Automated Chore Splits',
                subtitle: 'Gentle reminders that keep the living quarters peaceful.',
                badgeText: 'Fair Rotation',
                badgeColor: DormioColors.softPeachPill,
              ),
              const SizedBox(height: 10),
              const _FeatureCard(
                icon: Icons.account_balance_wallet_outlined,
                title: 'Frictionless Shared Bills',
                subtitle: 'Split groceries, fiber internet, and utilities without friction.',
                badgeText: 'One Tap',
                badgeColor: DormioColors.softSagePill,
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const CreateAccountScreen()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: DormioColors.darkOlive,
                    foregroundColor: DormioColors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
                    elevation: 0,
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Get Started',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                      SizedBox(width: 8),
                      Icon(Icons.arrow_forward, size: 18),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const SignInScreen()),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    backgroundColor: DormioColors.white,
                    foregroundColor: DormioColors.text,
                    side: const BorderSide(color: DormioColors.text, width: 1.5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
                  ),
                  child: const Text(
                    'I already have an account',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _MiniAvatarChip(label: '葵', bg: DormioColors.beige),
                  _MiniAvatarChip(label: '蓮', bg: DormioColors.softSagePill),
                  _MiniAvatarChip(label: '晴', bg: DormioColors.softPeachPill),
                  _MiniAvatarChip(label: '+1k', bg: DormioColors.secondaryBackground),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Quiet student homes around España, Manila',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String badgeText;
  final Color badgeColor;

  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.badgeText,
    required this.badgeColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: DormioColors.secondaryBackground.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: DormioColors.beige.withValues(alpha: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: DormioColors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: DormioColors.primaryAccent, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 15),
                ),
                const SizedBox(height: 3),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: badgeColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              badgeText,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: DormioColors.text,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniAvatarChip extends StatelessWidget {
  final String label;
  final Color bg;

  const _MiniAvatarChip({required this.label, required this.bg});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: Border.all(color: DormioColors.primaryBackground, width: 1.5),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: DormioColors.text),
      ),
    );
  }
}

class _SanctuaryRoomPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final screenPaint = Paint()
      ..color = DormioColors.white.withValues(alpha: 0.32)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    for (double x = size.width * 0.45; x < size.width * 0.92; x += size.width * 0.12) {
      canvas.drawRect(Rect.fromLTWH(x, 16, size.width * 0.11, size.height * 0.68), screenPaint);
    }

    final sofaPaint = Paint()..color = DormioColors.primaryBackground.withValues(alpha: 0.85);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.12, size.height * 0.54, size.width * 0.44, size.height * 0.25),
        const Radius.circular(14),
      ),
      sofaPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}