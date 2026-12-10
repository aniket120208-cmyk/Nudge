import 'package:flutter/material.dart';

const Duration _pageTransitionDuration = Duration(milliseconds: 420);

class AppPageRoute<T> extends PageRouteBuilder<T> {
  AppPageRoute({required Widget page, super.settings})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionDuration: _pageTransitionDuration,
          reverseTransitionDuration: _pageTransitionDuration,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final incoming = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            );
            final covered = CurvedAnimation(
              parent: secondaryAnimation,
              curve: Curves.easeInOutCubic,
            );
            return FadeTransition(
              opacity: incoming,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(
                    color: Theme.of(context).scaffoldBackgroundColor,
                  ),
                  SlideTransition(
                    position: Tween<Offset>(
                      begin: Offset.zero,
                      end: const Offset(-0.08, 0),
                    ).animate(covered),
                    child: FadeTransition(
                      opacity: Tween<double>(
                        begin: 1,
                        end: 0.6,
                      ).animate(covered),
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0.08, 0),
                          end: Offset.zero,
                        ).animate(incoming),
                        child: child,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
}
