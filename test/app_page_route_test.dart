import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nudge/core/router/app_page_route.dart';

void main() {
  test('back navigation runs at the same speed as forward navigation', () {
    final route = AppPageRoute<void>(page: const SizedBox.shrink());

    expect(route.transitionDuration, const Duration(milliseconds: 420));
    expect(route.reverseTransitionDuration, route.transitionDuration);
  });
}
