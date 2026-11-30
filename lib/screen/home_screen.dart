import 'package:auth_app/services/auth_service.dart';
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
    setState(() => _saindo = true;

    try {
      await _authService.sair();
    } catch (_) {
      if(!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não foi possivel sair.')),
      );
    } finally {
      if (mounted) setState(() => _saindo = false);
    }
  }

}
