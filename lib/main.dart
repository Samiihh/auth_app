// =============================================================================
// ARQUIVO: main.dart
// RESPONSABILIDADE: ponto de entrada e gerenciamento da sessão do aplicativo.
//
// Aqui o Firebase é inicializado antes da interface. Em seguida, AuthApp
// configura o aplicativo e SessaoScreen decide qual tela exibir de acordo
// com os eventos de autenticação: login ou área do usuário.
// =============================================================================

// Imports disponibilizam classes e funções de outros arquivos e pacotes.
import 'package:auth_app/screen/home_screen.dart';
import 'package:auth_app/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:auth_app/screen/login_screen.dart';

// Configurações geradas pelo FlutterFire e pacote que inicializa o Firebase.
import 'package:auth_app/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

// `async` permite esperar a inicialização do Firebase antes de abrir o app.
Future<void> main() async {
  // Prepara o Flutter para usar plugins antes de chamar runApp().
  WidgetsFlutterBinding.ensureInitialized();

  // Conecta o aplicativo ao projeto Firebase da plataforma atual.
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // A interface só é iniciada depois que o Firebase estiver pronto.
  runApp(const AuthApp());
}

/// Widget raiz: define as configurações gerais da interface.
/// StatelessWidget não possui estado mutável próprio.
class AuthApp extends StatelessWidget {
  const AuthApp({super.key});

  @override
  Widget build(BuildContext context) {
    // build descreve a interface. O Flutter pode chamá-lo várias vezes.
    // MaterialApp fornece tema, navegação e recursos do Material Design.
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const SessaoScreen(),
    );
  }
}

/// Observa a sessão e escolhe a tela conforme o estado de autenticação.
/// Não precisa guardar um estado local: o StreamBuilder acompanha os eventos.
class SessaoScreen extends StatelessWidget {
  const SessaoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // User? aceita um objeto User ou null. O ponto de interrogação permite
    // representar a ausência de um usuário autenticado.
    return StreamBuilder<User?>(
      // O Stream é a fonte de eventos de login e logout.
      stream: AuthService().observarSessao(),

      // O builder é executado a cada novo evento. O snapshot contém o estado
      // da conexão e o dado mais recente emitido pelo Stream.
      builder: (context, snapshot) {
        // Antes do primeiro evento, mostramos um indicador de carregamento.
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Se a observação falhar, mostramos uma mensagem simples.
        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(child: Text('Erro ao verificar sessão.')),
          );
        }

        // `null` significa que não existe usuário autenticado.
        if (snapshot.data == null) {
          return const LoginScreen();
        }

        // Um objeto User significa que existe usuário autenticado.
        return const HomeScreen();
      },
    );
  }
}
