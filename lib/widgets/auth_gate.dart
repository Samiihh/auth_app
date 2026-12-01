//  Este widget  escolhe qual tela aparece conforme o firebase
import 'package:auth_app/screen/home_screen.dart';
import 'package:auth_app/screen/login_screen.dart';
import 'package:auth_app/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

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
