// =============================================================================
// ARQUIVO: auth_text_field.dart
// RESPONSABILIDADE: criar um campo de texto padronizado e reutilizável.
//
// Login e cadastro utilizam o mesmo componente para manter aparência e
// configuração consistentes. Cada tela fornece o controlador e o rótulo.
// =============================================================================

import 'package:flutter/material.dart';

/// Componente sem estado próprio: recebe as configurações de quem o utiliza.
class AuthTextField extends StatelessWidget {
  // O controller permite que a tela leia e controle o texto digitado.
  final TextEditingController controller;

  // Texto que identifica o campo para o usuário.
  final String label;

  // Quando true, oculta os caracteres digitados (útil para senhas).
  final bool obscureText;

  /// Construtor com parâmetros nomeados: controller e label são obrigatórios;
  /// obscureText é opcional e recebe false por padrão.
  const AuthTextField({
    super.key,
    required this.controller,
    required this.label,
    this.obscureText = false,
  });

  @override
  Widget build(BuildContext context) {
    // O TextField recebe as configurações externas. InputDecoration
    // define o rótulo e a borda, sem modificar a lógica de autenticação.
    return TextField(
      controller: controller,
      obscureText: obscureText,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }
}
