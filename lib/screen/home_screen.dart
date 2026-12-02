import 'package:auth_app/screen/area_privada_screen.dart';
import 'package:auth_app/screen/tarefas_screen.dart';
import 'package:auth_app/services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeSreenState();
}

class _HomeSreenState extends State<HomeScreen> {
  final _authService = AuthService();
  bool _saindo = false;

  Future<void> _sair() async {
    // Bloqueia o botão enquanto o firebase não encerra a sessão
    setState(() => _saindo = true);

    try {
      // Apos o signOut, authStateChanges emite null.
      await _authService.sair();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Não foi possivel sair.')));
    } finally {
      // Evitar reconstruir a home ja removida após logout
      if (mounted) setState(() => _saindo = false);
    }
  }

  void _abrirAreaPrivada() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AreaPrivadaScreen()),
    );
  }

  void _abrirTarefas() {
    
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const TarefasScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    //currentUser representa a conta autenticada neste momento
    final User? usuario = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('AuthApp - Home')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.verified_user, size: 64),
              const SizedBox(height: 16),
              Text('Bem-Vindo, ${usuario?.email ?? 'usuário'}!'),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _abrirTarefas,
                child: const Text('Minhas Tarefas.'),
              ),
              const SizedBox(height: 12),
              //?? mostra um texto alternativo caso o email seja null.
              ElevatedButton(
                onPressed: _abrirAreaPrivada,
                child: const Text('Abrir Area Prinvada'),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: _saindo ? null : _sair,
                icon: const Icon(Icons.logout),
                label: Text(_saindo ? 'Saindo...' : 'Sair'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
