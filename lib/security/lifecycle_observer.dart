import 'package:fin_tracker/session/app_session_cubit.dart';
import 'package:flutter/material.dart';

class LifecycleObserver with WidgetsBindingObserver {
  final AppSessionCubit session;

  LifecycleObserver({required this.session});

  void start() {
    WidgetsBinding.instance.addObserver(this);
  }

  void stop() {
    WidgetsBinding.instance.removeObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      session.recordBackgroundTime();
      session.lock();
    }
    if (state == AppLifecycleState.resumed) {
      session.checkLockTimeout();
    }
  }
}
