import 'package:fin_tracker/session/app_session_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AppSessionCubit extends Cubit<AppSessionState> {
  AppSessionCubit()
    : super(const AppSessionState(isUnlocked: false, isFirstRun: true)) {
    _checkStatus();
  }

  final _storage = const FlutterSecureStorage();
  DateTime? _backgroundTimestamp;

  Future<void> _checkStatus() async {
    final pin = await _storage.read(key: 'user_pin');
    emit(state.copyWith(isFirstRun: pin == null, isUnlocked: false));
  }

  void unlock() {
    emit(state.copyWith(isUnlocked: true));
  }

  void lock() {
    emit(state.copyWith(isUnlocked: false));
  }

  void setFirstRun(bool value) {
    emit(state.copyWith(isFirstRun: value));
  }

  void markRegistrationComplete() {
    emit(state.copyWith(isFirstRun: false, isUnlocked: true));
  }

  void recordBackgroundTime() {
    _backgroundTimestamp = DateTime.now();
  }

  void checkLockTimeout() {
    if (_backgroundTimestamp == null) return;

    final difference = DateTime.now().difference(_backgroundTimestamp!);
    if (difference.inSeconds > 60) {
      lock();
    }
    _backgroundTimestamp = null;
  }
}
