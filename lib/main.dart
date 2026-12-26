import 'package:flutter/material.dart';
import 'pages/welcome_page.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AnkerApp());
}

class AnkerApp extends StatelessWidget {
  const AnkerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'متجر أنكر',
      theme: AppTheme.theme,
      // التطبيق كله من اليمين إلى اليسار
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: const WelcomePage(),
    );
  }
}
