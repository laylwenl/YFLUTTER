import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'login_provider.g.dart';

class LoginState {
  final bool isObscure;
  final bool isLoading;

  LoginState({this.isObscure = true, this.isLoading = false});

  LoginState copyWith({bool? isObscure, bool? isLoading}) {
    return LoginState(
      isObscure: isObscure ?? this.isObscure,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

@riverpod
class LoginNotifier extends _$LoginNotifier {
  @override
  LoginState build() => LoginState();

  void toggleObscure() {
    state = state.copyWith(isObscure: !state.isObscure);
  }

  void setLoading(bool loading) {
    state = state.copyWith(isLoading: loading);
  }
}
