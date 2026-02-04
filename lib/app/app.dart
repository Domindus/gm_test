import 'package:flutter/material.dart';
import 'package:goal_master/app/di/di.dart';
import 'package:goal_master/core/data/services/notification_service.dart';
import 'package:goal_master/features/calendar/presentation/calendar_notifier.dart';
// import 'package:ai_features/ai_llm/presentation/ai_llm_page.dart' deferred as ai;
import 'package:goal_master/features/calendar/presentation/calendar_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../features/add_plan/presentation/add_plan_page.dart';
import 'package:ai_features/ai_llm/domain/datasources/llm_datasource.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Goal Master',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    final prefs = await SharedPreferences.getInstance();
    final llmDatasource = getIt<LlmDatasource>();

    try {
      if (!llmDatasource.isInitialized()) {
        await llmDatasource.init();
      }
    } catch (e) {
      debugPrint('LLM init failed: $e');
      await prefs.remove('dont_show_model_download');
    } finally {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeRouter()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                'Initializing neural network for plan generation\n'
                    '(may take longer on first launch)',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HomeRouter extends StatefulWidget {
  const HomeRouter({super.key});

  @override
  State<HomeRouter> createState() => _HomeRouterState();
}

class _HomeRouterState extends State<HomeRouter> {
  bool _showBanner = false;

  @override
  void initState() {
    super.initState();
    _checkAndShowBanner();
  }

  Future<void> _checkAndShowBanner() async {
    final prefs = await SharedPreferences.getInstance();
    final llmDatasource = getIt<LlmDatasource>();

    if (llmDatasource.isInitialized()) {
      final dontShowAgain =
          prefs.getBool('dont_show_model_download') ?? false;

      if (!dontShowAgain) {
        setState(() => _showBanner = true);
      }
    }
  }

  void _hideBanner({bool dontShowAgain = false}) async {
    if (dontShowAgain) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('dont_show_model_download', true);
    }

    ScaffoldMessenger.of(context).hideCurrentMaterialBanner();
    setState(() => _showBanner = false);
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_showBanner) {
        ScaffoldMessenger.of(context).showMaterialBanner(
          MaterialBanner(
            content: const Text('AI model is ready to use'),
            actions: [
              TextButton(
                onPressed: () => _hideBanner(dontShowAgain: true),
                child: const Text("Don't show again"),
              ),
              TextButton(
                onPressed: _hideBanner,
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Goal Master')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 220,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AddPlanPage()),
                  );
                },
                child: const Text('Add Plan'),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: 220,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const CalendarPage()),
                  );
                },
                child: const Text('Calendar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}