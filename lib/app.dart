import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/di/service_locator.dart';
import 'core/router/app_route_observer.dart';
import 'core/router/app_router.dart';
import 'core/router/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_builder.dart';
import 'core/theme/theme_controller.dart';
import 'data/services/auth_service.dart';
import 'data/services/biometric_service.dart';
import 'data/services/database_service.dart';
import 'data/services/device_service.dart';
import 'data/services/export_service.dart';
import 'data/services/media_service.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/export/bloc/export_bloc.dart';
import 'features/feedback/bloc/feedback_form_bloc.dart';

class NudgeApp extends StatefulWidget {
  const NudgeApp({super.key, required this.themeController});

  final ThemeController themeController;

  @override
  State<NudgeApp> createState() => _NudgeAppState();
}

class _NudgeAppState extends State<NudgeApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.themeController.syncBrightness();
  }

  @override
  void didChangePlatformBrightness() {
    widget.themeController.syncBrightness();
    setState(() {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ThemeScope(
      controller: widget.themeController,
      child: AnimatedBuilder(
        animation: widget.themeController,
        builder: (context, _) => MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>(
              create: (_) =>
                  AuthBloc(sl<AuthService>())..add(const AuthStarted()),
            ),
            BlocProvider<FeedbackFormBloc>(
              create: (_) => FeedbackFormBloc(
                database: sl<DatabaseService>(),
                mediaService: sl<MediaService>(),
                deviceService: sl<DeviceService>(),
                authService: sl<AuthService>(),
              ),
            ),
            BlocProvider<ExportBloc>(
              create: (_) => ExportBloc(
                biometricService: sl<BiometricService>(),
                exportService: sl<ExportService>(),
              ),
            ),
          ],
          child: MaterialApp(
            title: 'Nudge',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: widget.themeController.mode,
            themeAnimationDuration: Duration.zero,
            builder: applyTheme,
            initialRoute: AppRoutes.root,
            onGenerateRoute: AppRouter.onGenerateRoute,
            navigatorObservers: [appRouteObserver],
          ),
        ),
      ),
    );
  }
}
