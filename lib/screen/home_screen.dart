// =============================================================================
// ARQUIVO: home_screen.dart
// RESPONSABILIDADE: mostrar a área do usuário autenticado e permitir logout.
//
// Consulta o usuário atual no Firebase, apresenta seu e-mail e solicita o
// encerramento da sessão pelo AuthService. A tela não apaga a conta.
// =============================================================================

import 'package:auth_app/services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

/// Tela com estado mutável para controlar o botão enquanto ocorre o logout.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeSreenState();
}

class _HomeSreenState extends State<HomeScreen> {
  // O serviço encapsula a chamada ao Firebase responsável pelo logout.
  final _authService = AuthService();

  // false: botão disponível. true: solicitação de saída em andamento.
  bool _saindo = false;

  /// Encerra a sessão atual sem excluir o usuário do Firebase.
  Future<void> _sair() async {
    // Bloqueia o botão enquanto o Firebase encerra a sessão.
    setState(() => _saindo = true);

    try {
      // Após signOut(), authStateChanges() emite null.
      await _authService.sair();
    } catch (_) {
      // O sublinhado ignora o objeto da exceção porque ele não será usado.
      // O SnackBar informa a falha sem abrir uma nova tela.
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Não foi possivel sair.')));
    } finally {
      // Evita reconstruir a Home caso ela já tenha sido removida após o logout.
      if (mounted) setState(() => _saindo = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // currentUser representa a conta autenticada neste momento.
    final User? usuario = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Àrea do usuário.')
      ),
      body: Center(
        child: Padding(
          padding:  const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.verified_user, size: 64),
              const SizedBox(height: 16),
              const  Text('Você esta autenticado!'),
              const SizedBox(height: 8),
              // ?. acessa o e-mail somente se usuario não for null.
              // ?? mostra um texto alternativo quando o resultado é null.
              Text(usuario?.email ?? 'Email não disponivel.'),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                // O ternário desativa o botão enquanto a saída está ocorrendo.
                onPressed: _saindo ? null : _sair, 
                icon: const Icon(Icons.logout),
                label: Text(_saindo ? 'Saindo...' : 'Sair'),
              )
            ],
          ),
        ),
      ),
    );
  }
}
