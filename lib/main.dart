import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'core/di/service_locator.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_builder.dart';
import 'core/theme/theme_controller.dart';
import 'core/widgets/app_splash.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final themeController = await ThemeController.load();
  runApp(_Bootstrap(themeController: themeController));
}

class _Bootstrap extends StatefulWidget {
  const _Bootstrap({required this.themeController});

  final ThemeController themeController;

  @override
  State<_Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends State<_Bootstrap> {
  String _step = 'Starting';
  String? _error;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _run(String step, Future<void> Function() action) async {
    if (mounted) setState(() => _step = step);
    await action().timeout(const Duration(seconds: 20));
  }

  Future<void> _init() async {
    try {
      await _run('Firebase', () async {
        await Firebase.initializeApp();
      });
      await _run('Database and storage', setupServiceLocator);
      await _run('System UI', () async {
        await SystemChrome.setPreferredOrientations([
          DeviceOrientation.portraitUp,
        ]);
      });
      if (mounted) setState(() => _ready = true);
    } catch (error) {
      if (mounted) setState(() => _error = 'Failed at "$_step":\n\n$error');
    }
  }

  void _retry() {
    setState(() => _error = null);
    _init();
  }

  @override
  Widget build(BuildContext context) {
    if (_ready) return NudgeApp(themeController: widget.themeController);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: widget.themeController.mode,
      themeAnimationDuration: Duration.zero,
      builder: applyTheme,
      home: _error == null
          ? const AppSplash()
          : Scaffold(
              backgroundColor: AppColors.background,
              body: SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: AppColors.error.withAlpha(24),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Icon(
                            Icons.error_outline,
                            color: AppColors.error,
                            size: 28,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          "Nudge couldn't start",
                          style: AppTheme.heading(size: 20),
                        ),
                        const SizedBox(height: 10),
                        SelectableText(
                          _error!,
                          textAlign: TextAlign.center,
                          style: AppTheme.body(size: 13),
                        ),
                        const SizedBox(height: 24),
                        FilledButton(
                          onPressed: _retry,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 28,
                              vertical: 14,
                            ),
                          ),
                          child: Text(
                            'Try again',
                            style: AppTheme.body(
                              size: 15,
                              weight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
