import 'package:flutter/widgets.dart';

import 'app/di/app_dependencies.dart';

/// 应用启动初始化：确保绑定就绪并组装依赖。
///
/// 后续可在此加入：日志、崩溃上报、同步引擎启动等。
Future<AppDependencies> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dependencies = AppDependencies.create();
  return dependencies;
}
