import 'package:cloud_firestore/cloud_firestore.dart';

class Tarefa {
  final String id;
  final String titulo;
  final String descricao;
  final bool concluida;
  final DateTime? criadoEm;

  const Tarefa({
    required this.id,
    required this.titulo,
    required this.descricao,
    required this.concluida,
    required this.criadoEm,
  });

  factory Tarefa.fromDocument(
    DocumentSnapshot<Map<String, dynamic>> documento,
  ) {
    final dados = documento.data() ?? {};
    final data = dados['criadoEm'];

    return Tarefa(
      id: documento.id,
      titulo: dados['titulo'] as String? ?? '',
      descricao: dados['descricao'] as String? ?? '',
      concluida: dados['concluida'] as bool? ?? false,
      // Timestamp é o tipo de data usado no Firestore
      criadoEm: data is Timestamp ? data.toDate() : null,
    );
  }
}
