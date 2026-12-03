// =============================================================================
// ARQUIVO: auth_service.dart
// RESPONSABILIDADE: concentrar a comunicação com o Firebase Authentication.
//
// Oferece criar conta, entrar, observar a sessão e sair. As telas chamam
// estes métodos e ficam responsáveis pela interface e mensagens ao usuário.
// =============================================================================

import 'package:firebase_auth/firebase_auth.dart';

/// Serviço de autenticação reutilizado pelas diferentes telas.
class AuthService {
  // Esta instância dá acesso ao Firebase Authentication configurado no app.
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Cria uma conta usando os parâmetros obrigatórios email e senha.
  /// Future<UserCredential> representa uma resposta assíncrona que contém
  /// informações sobre a conta criada. Se falhar, a exceção chega à tela.
  Future<UserCredential> cadastrar({
    required String email,
    required String senha,
  }) async {
    // required obriga quem chama o método a fornecer os parâmetros nomeados.
    // A senha é enviada ao Firebase, e o serviço não a salva por conta própria.
    return await _auth.createUserWithEmailAndPassword(
      email: email,
      password: senha,
    );
  }

  /// Autentica uma conta existente usando e-mail e senha.
  /// Retorna UserCredential em caso de sucesso.
  Future<UserCredential> entrar({
    required String email,
    required String senha,
  }) async {
    // Credenciais inválidas fazem o Firebase lançar uma exceção.
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: senha,
    );
  }

  /// Retorna um Stream, ou seja, uma sequência de eventos ao longo do tempo.
  /// User? pode ser um usuário autenticado ou null (sem sessão ativa).
  /// O StreamBuilder usa os eventos para decidir entre LoginScreen e HomeScreen.
  Stream<User?> observarSessao() {
    return _auth.authStateChanges();
  }

  /// Encerra a sessão autenticada neste dispositivo, sem excluir a conta.
  /// Future<void> indica que esperamos a operação, mas não recebemos dados.
  Future<void> sair() async {
    await _auth.signOut();
  }
}
