import 'package:flutter/material.dart';

import '../../features/auth/presentation/auth_gate.dart';
import '../../features/feedback/presentation/bug_description_screen.dart';
import '../../features/feedback/presentation/media_collection_screen.dart';
import '../../features/feedback/presentation/thank_you_screen.dart';
import 'app_page_route.dart';
import 'app_routes.dart';

class AppRouter {
  AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final Widget page = switch (settings.name) {
      AppRoutes.description => const BugDescriptionScreen(),
      AppRoutes.media => const MediaCollectionScreen(),
      AppRoutes.thanks => const ThankYouScreen(),
      _ => const AuthGate(),
    };
    return AppPageRoute<void>(page: page, settings: settings);
  }
}
