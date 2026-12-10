import 'dart:async';

import 'package:flutter/material.dart';

import '../router/app_route_observer.dart';

class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 600),
    this.offset = const Offset(0, 24),
    this.beginScale = 1,
    this.curve = Curves.easeOutCubic,
    this.replayOnReveal = false,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final Offset offset;
  final double beginScale;
  final Curve curve;
  final bool replayOnReveal;

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin, RouteAware {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: widget.duration);
  late final Animation<double> _curve =
      CurvedAnimation(parent: _controller, curve: widget.curve);
  Timer? _timer;
  PageRoute<dynamic>? _route;

  @override
  void initState() {
    super.initState();
    _play();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!widget.replayOnReveal) return;
    final route = ModalRoute.of(context);
    final pageRoute = route is PageRoute<dynamic> ? route : null;
    if (pageRoute == _route) return;
    if (_route != null) appRouteObserver.unsubscribe(this);
    _route = pageRoute;
    if (pageRoute != null) appRouteObserver.subscribe(this, pageRoute);
  }

  @override
  void didPopNext() {
    _play();
  }

  void _play() {
    _timer?.cancel();
    _controller.reset();
    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      _timer = Timer(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    if (_route != null) appRouteObserver.unsubscribe(this);
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curve,
      child: widget.child,
      builder: (context, child) {
        final value = _curve.value;
        final scale = widget.beginScale + (1 - widget.beginScale) * value;
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(
              widget.offset.dx * (1 - value),
              widget.offset.dy * (1 - value),
            ),
            child: Transform.scale(scale: scale, child: child),
          ),
        );
      },
    );
  }
}
