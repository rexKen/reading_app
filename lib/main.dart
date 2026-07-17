import 'package:flutter/widgets.dart';

import 'app/view/app.dart';
import 'bootstrap.dart';

Future<void> main() async {
  final dependencies = await bootstrap();
  runApp(App(dependencies: dependencies));
}
