import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../theme/app_theme.dart';
import '../widgets/app_components.dart';
import 'products_page.dart';

/// شاشة التحميل: تظهر بعد تسجيل الدخول، ثم تفتح التطبيق.
class LoadingPage extends StatefulWidget {
  final UserModel user;

  const LoadingPage({super.key, required this.user});

  @override
  State<LoadingPage> createState() => _LoadingPageState();
}

class _LoadingPageState extends State<LoadingPage> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    // مدة التحميل: غيّر الرقم 2500 لتطويلها أو تقصيرها (1000 = ثانية)
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );
    _controller.forward().whenComplete(_openApp);
  }

  void _openApp() {
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(builder: (_) => ProductsPage(currentUser: widget.user)),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.ink,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final value = Curves.easeInOut.transform(_controller.value);
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const AnkerWordmark(color: Colors.white, size: 28),
                    const SizedBox(height: 44),
                    _buildBattery(value),
                    const SizedBox(height: 18),
                    Text(
                      '${(value * 100).round()}%',
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 28),
                    Text(
                      'أهلاً، ${widget.user.name}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'جارٍ تجهيز المتجر...',
                      style: TextStyle(color: Color(0xFFBDBDBA), fontSize: 14),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  // بطارية تمتلئ من 0 إلى 1
  Widget _buildBattery(double value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      textDirection: TextDirection.ltr,
      children: [
        Container(
          width: 170,
          height: 78,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white, width: 3),
            borderRadius: BorderRadius.circular(20),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: value,
                heightFactor: 1,
                child: const ColoredBox(color: Colors.white),
              ),
            ),
          ),
        ),
        const SizedBox(width: 4),
        Container(
          width: 7,
          height: 28,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ],
    );
  }
}
