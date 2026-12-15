import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

class AuthPageShell extends StatelessWidget {
  const AuthPageShell({
    required this.isSignup,
    required this.child,
    this.topAction,
    this.backgroundAsset,
    super.key,
  });

  final bool isSignup;
  final Widget child;
  final Widget? topAction;
  final String? backgroundAsset;

  @override
  Widget build(BuildContext context) {
    final background =
        backgroundAsset ??
        (isSignup
            ? 'assets/images/signup_background.jpg'
            : 'assets/images/auth_scenic_bg.png');

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              background,
              fit: BoxFit.cover,
              alignment: Alignment.center,
              errorBuilder: (context, error, stackTrace) =>
                  const ColoredBox(color: AppColors.ink),
            ),
          ),
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x4409162A),
                    Color(0x9909162A),
                    Color(0xCC091624),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - 28,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (topAction != null) ...[
                          Row(
                            children: [
                              SizedBox.square(
                                dimension: 46,
                                child: Image.asset(
                                  'assets/images/saanbit_icon.png',
                                ),
                              ),
                              const Spacer(),
                              topAction!,
                            ],
                          ),
                          const SizedBox(height: 18),
                        ],
                        _BrandHeader(),
                        const SizedBox(height: 22),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 520),
                          child: child,
                        ),
                        const SizedBox(height: 22),
                        _AuthFooter(centered: topAction != null),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class AuthGlassCard extends StatelessWidget {
  const AuthGlassCard({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(27),
        border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomRight,
          colors: [Color(0xD91B3654), Color(0xE5101C2A)],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.24),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _BrandHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 54,
              height: 54,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xE8111A28),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: AppColors.gold.withValues(alpha: 0.7),
                ),
              ),
              child: Image.asset('assets/images/saanbit_icon.png'),
            ),
            const SizedBox(width: 12),
            const Text(
              'Saanbit',
              style: TextStyle(
                color: Colors.white,
                fontSize: 31,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.8,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Text(
          'Stay Connected  •  Share Moments  •  Build Together',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFFE3E7EF),
            fontSize: 13,
            letterSpacing: 0.4,
          ),
        ),
      ],
    );
  }
}

class _AuthFooter extends StatelessWidget {
  const _AuthFooter({required this.centered});

  final bool centered;

  @override
  Widget build(BuildContext context) {
    if (centered) {
      return Text(
        'End-to-End Encrypted\n© 2026 Saanbit',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.72),
          fontSize: 13,
          height: 1.5,
        ),
      );
    }
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const Text(
            'Better Chats\nBrighter Days',
            style: TextStyle(
              color: Colors.white,
              fontSize: 21,
              height: 1.05,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            'End-to-End Encrypted\n© 2026 Saanbit',
            textAlign: TextAlign.right,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.72),
              fontSize: 11,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
