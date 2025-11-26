import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app.dart';
import 'services/auth_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AuthService.instance.init();

  runApp(
    ChangeNotifierProvider.value(
      value: AuthService.instance,
      child: const InsuGuiaApp(),
    ),
  );
}
