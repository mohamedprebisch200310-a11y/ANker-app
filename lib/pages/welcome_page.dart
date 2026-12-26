import 'package:flutter/material.dart';
import '../models/anker_assets.dart';
import '../widgets/app_components.dart';
import '../theme/app_theme.dart';
import 'login_page.dart';

/// أول شاشة: صورة كاملة + زر ابدأ الآن.
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            AnkerAssets.speakerSoundcore,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x99000000), Color(0x1A000000), Color(0xB3000000), Colors.black],
                stops: [0, 0.3, 0.62, 0.92],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: AnkerWordmark(color: Colors.white, size: 26)),
                  const Spacer(),
                  const Text(
                    'اشحن أسرع.\nعِش أكثر.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      height: 1.35,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'شواحن وباور بانك وصوتيات وكيبلات أنكر في مكان واحد.',
                    style: TextStyle(color: Color(0xFFD9D9D6), fontSize: 15, height: 1.6),
                  ),
                  const SizedBox(height: 26),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppTheme.ink,
                      shape: const StadiumBorder(),
                    ),
                    onPressed: () => Navigator.pushReplacement(
                      context,
                      MaterialPageRoute<void>(builder: (_) => const LoginPage()),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('ابدأ الآن'),
                        SizedBox(width: 10),
                        Icon(Icons.arrow_forward, size: 19),
                      ],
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
