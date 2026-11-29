import 'package:flutter/material.dart';

import 'app.dart';
import 'services/app_controller.dart';
import 'services/app_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await SharedPreferencesStorage.create();
  runApp(KerekasztalApp(controller: AppController(storage)));
}
