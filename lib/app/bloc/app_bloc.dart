import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../models/user.dart';
import '../../repositories/auth_repository.dart';

part 'app_event.dart';
part 'app_state.dart';

/// 全局应用状态：驱动路由在「登录页」与「主界面」之间切换。
class AppBloc extends Bloc<AppEvent, AppState> {
  AppBloc({required AuthRepository authRepository})
      : _authRepository = authRepository,
        super(const AppState.unknown()) {
    on<AppUserChanged>(_onUserChanged);
    on<AppLogoutRequested>(_onLogoutRequested);

    _userSub = _authRepository.user.listen(
      (user) => add(AppUserChanged(user)),
    );
    // 启动时恢复会话（结果通过 user 流回流为 AppUserChanged）
    _authRepository.bootstrap();
  }

  final AuthRepository _authRepository;
  late final StreamSubscription<User?> _userSub;

  void _onUserChanged(AppUserChanged event, Emitter<AppState> emit) {
    emit(
      event.user != null
          ? AppState.authenticated(event.user!)
          : const AppState.unauthenticated(),
    );
  }

  Future<void> _onLogoutRequested(
    AppLogoutRequested event,
    Emitter<AppState> emit,
  ) async {
    await _authRepository.logout();
  }

  @override
  Future<void> close() {
    _userSub.cancel();
    return super.close();
  }
}
