// =============================================================================
// ARQUIVO: login_screen.dart
// RESPONSABILIDADE: interface de entrada para usuários que possuem uma conta.
//
// Lê e valida o e-mail e a senha, solicita a autenticação ao AuthService,
// mostra carregamento e mensagens de erro, e permite abrir o cadastro.
// =============================================================================

import 'package:auth_app/screen/cadastro_screen.dart';
import 'package:auth_app/screen/home_screen.dart';
import 'package:auth_app/services/auth_service.dart';
import 'package:auth_app/widgets/auth_text_field.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

/// Representa a tela de login. É um StatefulWidget porque o carregamento
/// muda enquanto a operação de autenticação está sendo executada.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  // Cria o objeto que mantém os dados mutáveis e constrói a interface.
  State<LoginScreen> createState() => _LoginScreenState();
}

/// Estado da tela de login. O sublinhado torna a classe privada à biblioteca.
class _LoginScreenState extends State<LoginScreen> {
  // Os controladores permitem recuperar o texto digitado em cada campo.
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();

  // Delega as operações de autenticação ao serviço, separando interface
  // e comunicação com o Firebase.
  final _authService = AuthService();

  // Estado local usado para impedir vários envios ao mesmo tempo.
  bool _carregando = false;

  @override
  void dispose() {
    // Libera os recursos quando a tela deixa de existir.
    _emailController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  // Mostra uma mensagem temporária sem precisar criar outra tela.
  void _avisar(String mensagem) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(mensagem)));
  }

  /// Executa o fluxo de login: leitura, validação, autenticação e tratamento
  /// de erros. Future<void> indica uma operação assíncrona sem valor de retorno.
  Future<void> _entrar() async {
    // trim remove espaços das extremidades do e-mail. A senha é lida
    // exatamente como foi digitada, pois espaços podem fazer parte dela.
    final email = _emailController.text.trim();
    final senha = _senhaController.text;

    // A validação local evita enviar campos vazios. O return encerra a função.
    if (email.isEmpty || senha.isEmpty) {
      _avisar('Informe e-mail e senha.');
      return;
    }

    // setState avisa ao Flutter que deve reconstruir a interface.
    setState(() => _carregando = true);

    try {
      // O serviço solicita a autenticação ao Firebase.
      await _authService.entrar(email: email, senha: senha);

      // Evita usar o context se a tela já foi descartada durante o await.
      if (!mounted) return;

      // Substitui a rota atual pela Home. SessaoScreen também observa
      // a autenticação; este código mantém a navegação explícita original.
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } on FirebaseAuthException catch (erro) {
      // Uma exceção do Firebase traz um código que identifica o erro.
      if (!mounted) return;

      if (erro.code == 'invalid-credential' ||
          erro.code == 'wrong-password' ||
          erro.code == 'user-not-found') {
        _avisar('E-mail ou senha inválidos');
      } else if (erro.code == 'invalid-email') {
        _avisar('Informe um email válido.');
      } else if (erro.code == 'too-many-requests') {
        _avisar('Muitas tentativas. Aguarde e tente novamente');
      } else {
        _avisar(' Não foi possivel entrar. Tente novamente.');
      }
    } catch (erro) {
      // Trata falhas inesperadas que não foram capturadas acima.
      if (!mounted) return;
      _avisar('Falha inesperada. Verifique a conexão.');
    } finally {
      // finally é executado tanto em caso de sucesso quanto de erro.
      // mounted verifica se a tela ainda existe antes de atualizá-la.
      if (mounted) setState(() => _carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Scaffold fornece a estrutura da tela. Padding define margens
    // internas e Column organiza os campos e os botões verticalmente.
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'AuthApp - Login', // titulo do app
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AuthTextField(controller: _emailController, label: 'E-mail'),

            const SizedBox(height: 12),

            AuthTextField(
              controller: _senhaController,
              label: 'Senha',
              // Oculta visualmente os caracteres da senha.
              obscureText: true,
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              // onPressed recebe null enquanto carrega, desativando o botão.
              // O operador ternário também alterna o conteúdo visual.
              onPressed: _carregando ? null : _entrar,
              child: _carregando
                  ? const CircularProgressIndicator()
                  : const Text('Entrar'),
            ),

            TextButton(
              onPressed: () {
                // push empilha uma nova tela sobre a tela atual.
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CadastroScreen()),
                );
              },
              child: const Text('Criar conta'),
            ),
          ],
        ),
      ),
    );
  }
}
