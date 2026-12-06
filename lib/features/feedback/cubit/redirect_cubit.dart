import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

class RedirectCubit extends Cubit<int> {
  RedirectCubit({this.seconds = 3}) : super(seconds);

  final int seconds;
  Timer? _timer;

  void start() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final next = state - 1;
      if (next <= 0) {
        timer.cancel();
        emit(0);
      } else {
        emit(next);
      }
    });
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
