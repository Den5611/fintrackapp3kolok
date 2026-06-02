import 'package:fin_tracker/ccomponents/my_gradient.dart';
import 'package:fin_tracker/enter_cubit/enter_auth_cubit.dart';
import 'package:fin_tracker/enter_state/enter_auth_state.dart';
import 'package:fin_tracker/session/app_session_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CodEnterPage extends StatelessWidget {
  const CodEnterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: BlocConsumer<EnterAuthCubit, EnterAuthState>(
          listener: (context, state) {
            if (state.isSuccess) {
              context.read<AppSessionCubit>().unlock();
              context.read<EnterAuthCubit>().resetState();
            }
            if (state.isError && state.message.isNotEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message)),
              );
            }
          },
          builder: (context, state) {
            return Container(
              decoration: const BoxDecoration(gradient: myGradient),
              child: SafeArea(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.lock_outline,
                      size: 52,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Введите PIN-код',
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
                    const SizedBox(height: 30),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        4,
                        (index) => _buildDot(index < state.code.length),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      constraints: const BoxConstraints(maxWidth: 400),
                      padding: const EdgeInsets.symmetric(horizontal: 40),
                      child: Column(
                        children: [
                          GridView.count(
                            shrinkWrap: true,
                            crossAxisCount: 3,
                            mainAxisSpacing: 10,
                            crossAxisSpacing: 10,
                            physics: const NeverScrollableScrollPhysics(),
                            children: List.generate(
                              9,
                              (index) => _keyButton(
                                context,
                                (index + 1).toString(),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                const SizedBox(width: 60, height: 60),
                                _keyButton(context, '0'),
                                SizedBox(
                                  width: 60,
                                  height: 60,
                                  child: IconButton(
                                    onPressed: () {
                                      context.read<EnterAuthCubit>().deleteDigit();
                                    },
                                    icon: const Icon(
                                      Icons.backspace_outlined,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    InkWell(
                      onTap: () {
                        context.read<EnterAuthCubit>().authenticateBiometrically();
                      },
                      borderRadius: BorderRadius.circular(30),
                      child: const Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.fingerprint,
                            color: Colors.white,
                            size: 56,
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Использовать отпечаток',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildDot(bool filled) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10),
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: filled ? Colors.white : Colors.white24,
        border: Border.all(color: Colors.white),
      ),
    );
  }

  Widget _keyButton(BuildContext context, String digit) {
    return TextButton(
      onPressed: () => context.read<EnterAuthCubit>().addDigit(digit),
      child: Text(
        digit,
        style: const TextStyle(color: Colors.white, fontSize: 24),
      ),
    );
  }
}
