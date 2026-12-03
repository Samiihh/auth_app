// =============================================================================
// ARQUIVO: cadastro_screen.dart
// RESPONSABILIDADE: interface para criação de novas contas.
//
// Recebe e-mail, senha e confirmação; verifica os campos localmente;
// solicita a criação ao AuthService e trata os erros do Firebase.
// A confirmação é usada somente para comparar as senhas na própria tela.
// =============================================================================

import 'package:auth_app/services/auth_service.dart';
import 'package:auth_app/widgets/auth_text_field.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

/// Tela com estado mutável para indicar que um cadastro está em andamento.
class CadastroScreen extends StatefulWidget {
  const CadastroScreen({super.key});

  @override
  State<CadastroScreen> createState() => _CadastroScreenState();
}

class _CadastroScreenState extends State<CadastroScreen> {
  // Cada campo possui seu próprio controlador. Os controladores guardam
  // o texto digitado para que _cadastrar() possa consultá-lo.
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();
  final _confirmacaoController = TextEditingController();

  // Serviço que envia as credenciais ao Firebase.
  final _authService = AuthService();

  // Indica se há uma solicitação em andamento.
  bool _carregando = false;

  @override
  void dispose() {
    // Libera os três controladores quando o widget deixa de existir.
    // super.dispose() conclui a limpeza do ciclo de vida do State.
    _emailController.dispose();
    _senhaController.dispose();
    _confirmacaoController.dispose();
    super.dispose();
  }

  // void _avisarCadastroFuturo() {
  //   ScaffoldMessenger.of(context).showSnackBar(
  //     const SnackBar(content: Text('Cadastro será realizado na proxima aula')),
  //   );
  // }

  /// Exibe um SnackBar com uma orientação ou mensagem de erro.
  void _avisar(String mensagem) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(mensagem)));
  }

  /// Cria a conta após validar os dados. Por ser assíncrono, o método
  /// espera a resposta do Firebase sem bloquear a interface.
  Future<void> _cadastrar() async {
    final email = _emailController.text.trim();
    final senha = _senhaController.text;
    final confirmacao = _confirmacaoController.text;

    // Validações locais evitam uma chamada desnecessária ao Firebase.
    if (email.isEmpty || senha.isEmpty || confirmacao.isEmpty) {
      _avisar('Preencha todos os campos.');
      return;
    }

    // A confirmação não é enviada ao Firebase; serve para prevenir digitação
    // de uma senha diferente da pretendida.
    if (senha != confirmacao) {
      _avisar('As senhas não coincidem.');
      return;
    }
    // Atualiza a interface para bloquear novos envios durante a solicitação.
    setState(() => _carregando = true);

    try {
      // O Firebase cria a conta e autentica o novo usuário se der certo.
      await _authService.cadastrar(email: email, senha: senha);

      // Após um await, a tela pode ter sido removida; mounted evita usar
      // um contexto que já não está associado ao widget.
      if (!mounted) return;
      // Fecha o cadastro e retorna à tela anterior.
      Navigator.pop(context);
      
    } on FirebaseAuthException catch (erro) {
      if (!mounted) return;
      // switch escolhe a mensagem de acordo com o código retornado.
      switch (erro.code) {
        case 'email-already-in-use':
          _avisar('Este email já está cadastrado.');
          break;
        case 'invalid-email':
          _avisar('Informe um email válido.');
          break;
        case 'weak-password':
          _avisar('Escolha uma senha mais forte.');
          break;
        default:
          _avisar('Não foi possivel cadastrar. Tente Novamente.');
      }
    } catch (erro) {
      // Captura outros erros, por exemplo uma falha inesperada de comunicação.
      if (!mounted) return;
      _avisar('Ocorreu uma falha. Verifique a Conexão.');
    } finally {
      // Restaura o botão em caso de sucesso ou falha, se a tela ainda existir.
      if (mounted) setState(() => _carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // SingleChildScrollView permite rolar o formulário se a altura disponível
    // for pequena, por exemplo quando o teclado virtual está aberto.
    return Scaffold(
      appBar: AppBar(title: const Text('Criar conta')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Campo de e-mail reutilizando o widget AuthTextField.
              AuthTextField(controller: _emailController, label: 'E-mail'),
              const SizedBox(height: 12),
              // Campo de senha. Nesta versão, obscureText não foi informado.
              AuthTextField(controller: _senhaController, label: 'Senha'),

              const SizedBox(height: 12),

              // Campo que será comparado com a senha antes da solicitação.
              AuthTextField(
                controller: _confirmacaoController,
                label: 'Confirmar Senha',
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                // Durante o envio, o botão fica desativado e mostra progresso.
                onPressed: _carregando ? null : _cadastrar,
                child: _carregando
                    ? const CircularProgressIndicator()
                    : const Text('Cadastrar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
