import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AreaPrivadaScreen extends StatelessWidget {
  const AreaPrivadaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final usuario = FirebaseAuth.instance.currentUser;

    if (usuario == null) {
      return Scaffold(
        body: Center(child: Text('Acesso restrito. Faça Login novamente.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Àrea Privada')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.verified_user, size: 64),
              const SizedBox(height: 16),
              const Text('Acesso permitido!'),
              const SizedBox(height: 8),
              //?? mostra um texto alternativo caso o email seja null.
              Text(usuario.email ?? 'Usuario sem e-mail.'),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
