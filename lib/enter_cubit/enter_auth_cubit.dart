import 'package:fin_tracker/enter_state/enter_auth_state.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

class EnterAuthCubit extends Cubit<EnterAuthState> {
  EnterAuthCubit() : super(const EnterAuthState()) {
    checkInitialStatus();
  }

  final _storage = const FlutterSecureStorage();
  final _auth = LocalAuthentication();

  Future<void> checkInitialStatus() async {
    final savedPin = await _storage.read(key: 'user_pin');
    emit(state.copyWith(isFirstRun: savedPin == null));
  }

  Future<void> addDigit(String digit) async {
    if (state.code.length >= 4) return;

    final newCode = state.code + digit;
    emit(state.copyWith(code: newCode, isError: false, message: ''));

    if (newCode.length == 4) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      await _verifyCode(newCode);
    }
  }

  void deleteDigit() {
    if (state.code.isEmpty) return;
    emit(state.copyWith(code: state.code.substring(0, state.code.length - 1)));
  }

  Future<void> _verifyCode(String inputCode) async {
    final savedPin = await _storage.read(key: 'user_pin');
    if (inputCode == savedPin) {
      emit(state.copyWith(isSuccess: true, isError: false, message: ''));
    } else {
      emit(
        state.copyWith(
          isError: true,
          isSuccess: false,
          code: '',
          message: 'Неверный PIN-код',
        ),
      );
    }
  }

  void resetState() {
    emit(
      EnterAuthState(
        isFirstRun: state.isFirstRun,
      ),
    );
  }

  Future<void> authenticateBiometrically() async {
    try {
      final isDeviceSupported = await _auth.isDeviceSupported();
      final canCheckBiometrics = await _auth.canCheckBiometrics;

      if (!canCheckBiometrics || !isDeviceSupported) {
        emit(
          state.copyWith(
            isError: true,
            message: 'Биометрия недоступна на этом устройстве',
          ),
        );
        return;
      }

      final didAuthenticate = await _auth.authenticate(
        localizedReason: 'Подтвердите вход в приложение',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );

      if (didAuthenticate) {
        emit(state.copyWith(isSuccess: true, isError: false, message: ''));
      }
    } on PlatformException catch (e) {
      emit(
        state.copyWith(
          isError: true,
          isSuccess: false,
          message: 'Ошибка биометрии: ${e.code}',
        ),
      );
    }
  }
}
