import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nudge/core/router/app_route_observer.dart';
import 'package:nudge/core/widgets/fade_slide_in.dart';

void main() {
  testWidgets('content replays its entrance when a page is popped', (
    tester,
  ) async {
    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigatorKey,
        navigatorObservers: [appRouteObserver],
        home: const Scaffold(
          body: FadeSlideIn(replayOnReveal: true, child: Text('content')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(_opacity(tester), 1);

    navigatorKey.currentState!.push(
      MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: Text('next')),
      ),
    );
    await tester.pumpAndSettle();

    navigatorKey.currentState!.pop();
    await tester.pump();
    expect(_opacity(tester), lessThan(1));

    await tester.pumpAndSettle();
    expect(_opacity(tester), 1);
  });

  testWidgets('content stays visible when replay is disabled', (tester) async {
    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigatorKey,
        navigatorObservers: [appRouteObserver],
        home: const Scaffold(
          body: FadeSlideIn(child: Text('content')),
        ),
      ),
    );
    await tester.pumpAndSettle();

    navigatorKey.currentState!.push(
      MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: Text('next')),
      ),
    );
    await tester.pumpAndSettle();

    navigatorKey.currentState!.pop();
    await tester.pump();
    expect(_opacity(tester), 1);
  });
}

double _opacity(WidgetTester tester) {
  final opacity = tester.widget<Opacity>(
    find.descendant(
      of: find.byType(FadeSlideIn),
      matching: find.byType(Opacity),
    ),
  );
  return opacity.opacity;
}
