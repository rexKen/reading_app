part of 'app_bloc.dart';

sealed class AppEvent extends Equatable {
  const AppEvent();
  @override
  List<Object?> get props => [];
}

/// 登录态发生变化（由 AuthRepository.user 流触发）。
class AppUserChanged extends AppEvent {
  const AppUserChanged(this.user);
  final User? user;
  @override
  List<Object?> get props => [user];
}

/// 用户主动登出。
class AppLogoutRequested extends AppEvent {
  const AppLogoutRequested();
}
