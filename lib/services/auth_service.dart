import 'package:firebase_auth/firebase_auth.dart';

// Centraliza as operações de autenticação do aplicativo
class AuthService {
  // instancia acessa a intancia do firebase authentication
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Future<UserCredential> representa uma resposta assincrona
  // O firebase retorna informações sobre a conta criada.
  Future<UserCredential> cadastrar({
    required String email,
    required String senha,
  }) async {
    // firebase cria uma conta usandp email e senha
    return await _auth.createUserWithEmailAndPassword(
      email: email,
      password: senha,
    );
  }

  // Faz o login com conta ja criada
  Future<UserCredential> entrar({
    required String email,
    required String senha,
  }) async {
    // Se as credenciais estiver invalida lança uma execeção
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: senha,
    );
  }

  // Retornar um Fluxo  de mudanças na autenticação
  // User? indicar que podemos receber
  // -User: existe um usuario autenticado
  // -null: não existe um usuario ativo
  // firebase emite eventos quando o usuario entrar ou sai da sua conta
  Stream<User?> observarSessao() {
    return _auth.authStateChanges();
  }

  // signOut encerra a sessão autenticada neste dispositivo
  Future<void> sair() async {
    await _auth.signOut();
  }
}
