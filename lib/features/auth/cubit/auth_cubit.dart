import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../app/di/app_dependencies.dart';
import '../../../repositories/auth_repository.dart';

part 'auth_state.dart';

/// 登录 / 注册表单逻辑。成功后 AuthRepository 会推送登录态，路由自动跳转。
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._authRepository, {this.deps}) : super(const AuthState());

  final AuthRepository _authRepository;
  final AppDependencies? deps;

  Future<void> login(String username, String password) async {
    if (!_validate(username, password)) return;
    emit(state.copyWith(status: AuthStatus.loading, errorMessage: null));
    try {
      await _authRepository.login(username.trim(), password);
      _afterAuthSuccess();
      emit(state.copyWith(status: AuthStatus.success));
    } on AuthException catch (e) {
      emit(state.copyWith(status: AuthStatus.failure, errorMessage: e.message));
    } catch (e) {
      emit(state.copyWith(
        status: AuthStatus.failure,
        errorMessage: '网络异常，请检查后端服务是否启动',
      ));
    }
  }

  Future<void> register(String username, String password) async {
    if (!_validate(username, password)) return;
    emit(state.copyWith(status: AuthStatus.loading, errorMessage: null));
    try {
      await _authRepository.register(username.trim(), password);
      _afterAuthSuccess();
      emit(state.copyWith(status: AuthStatus.success));
    } on AuthException catch (e) {
      emit(state.copyWith(status: AuthStatus.failure, errorMessage: e.message));
    } catch (e) {
      emit(state.copyWith(
        status: AuthStatus.failure,
        errorMessage: '网络异常，请检查后端服务是否启动',
      ));
    }
  }

  /// 登录/注册成功后立刻同步一次（push 本地老数据 + pull 服务端增量）。
  /// 不 await，让 UI 切换不阻塞。
  void _afterAuthSuccess() {
    // 启动网络监听（只在登录后才需要），同时触发一次同步
    deps?.syncEngine.startConnectivityWatcher();
    deps?.syncEngine.syncNow();
  }

  bool _validate(String username, String password) {
    if (username.trim().isEmpty || password.isEmpty) {
      emit(state.copyWith(
        status: AuthStatus.failure,
        errorMessage: '用户名和密码不能为空',
      ));
      return false;
    }
    return true;
  }
}
