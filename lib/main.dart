import 'package:auth_app/screen/home_screen.dart';
import 'package:auth_app/services/auth_service.dart';
import 'package:auth_app/widgets/auth_gate.dart';
import 'package:flutter/material.dart';
import 'package:auth_app/screen/login_screen.dart';

//imports das configurações pelo flutterfire
import 'package:auth_app/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

// async permite esperar a inicialização antes de abrir o app
Future<void> main() async {
  // Prepara o flutter para usar os plugins antes do runApp()
  WidgetsFlutterBinding.ensureInitialized();

  //Conecta este apelicativo com o projeto firebase configurado
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // so inicializa a interface depois que o firebase estiver pronto
  runApp(const AuthApp());
}

class AuthApp extends StatelessWidget {
  const AuthApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const AuthGate(),
    );
  }
}
