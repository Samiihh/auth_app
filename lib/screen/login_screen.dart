import 'package:auth_app/screen/cadastro_screen.dart';
import 'package:auth_app/screen/home_screen.dart';
import 'package:auth_app/services/auth_service.dart';
import 'package:auth_app/widgets/auth_text_field.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();
  final _authService = AuthService();

  // estado local usado para impedir multiplos envios.
  bool _carregando = false;

  @override
  void dispose() {
    // liberar os recursos quando a tela deixar de existir
    _emailController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  // void _mostrarAviso() {
  //   ScaffoldMessenger.of(context).showSnackBar(
  //     const SnackBar(content: Text('Login será implementado na proxima aula')),
  //   );
  // }

  // Mostrar uma mensagem sem precisar criar outra tela.
  void _avisar(String mensagem) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(mensagem)));
  }

  Future<void> _entrar() async {
    final email = _emailController.text.trim();
    final senha = _senhaController.text;

    if (email.isEmpty || senha.isEmpty) {
      _avisar('Informe e-mail e senha.');
      return;
    }

    setState(() => _carregando = true);

    try {
      // O serviço solicita a autenticação real so firebase.
      await _authService.entrar(email: email, senha: senha);

      // Evita usar context se a tela já foi descartada
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } on FirebaseAuthException catch (erro) {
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
      if (!mounted) return;
      _avisar('Falha inesperada. Verifique a conexão.');
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
              obscureText: true,
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed:_carregando ? null : _entrar,
              child: _carregando
                   ? const CircularProgressIndicator()
                   : const Text('Entrar'),
            ),

            TextButton(
              onPressed: () {
                // push empilhar uma nova tela sobre a atual
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CadastroScreen()),
                );
              },
              child: const Text('Criar conta'),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const HomeScreen()),
                );
              },
              child: const Text('Visualizar Home (protótipo)'),
            ),
          ],
        ),
      ),
    );
  }
}
