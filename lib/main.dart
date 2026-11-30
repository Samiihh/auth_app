import 'package:auth_app/screen/home_screen.dart';
import 'package:auth_app/services/auth_service.dart';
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
      home: const SessaoScreen(),
    );
  }
}

//  Este widget  escolhe qual tela aparece conforme o firebase
class SessaoScreen extends StatelessWidget {
  const SessaoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      // streem: fonte de eventos de login e logout
      stream: AuthService().observarSessao(),

      // builder é executado quando um novo evento
      // snapshot contém os estados e dos dados do Stream
      builder: (context, snapshot) {
        // antes do primeiro evento , mostramos um carregamento
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // se falhar mostramos uma mensagem simples
        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(child: Text('Erro ao verificar sessão.')),
          );
        }

        // verificamos se tem usuario logado se não tiver devolvemos para login
        if (snapshot.data == null) {
          return const LoginScreen();
        }

        // se tiver usuario enviamos para Home
        return const HomeScreen();
      },
    );
  }
}
