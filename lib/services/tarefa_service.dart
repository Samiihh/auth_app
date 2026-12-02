import 'package:auth_app/models/tarefa.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TarefaService {
  final FirebaseFirestore _banco = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  //Retorna  a Referencia da coleção tarefas pertencentes ao usuario
  CollectionReference<Map<String, dynamic>> _tarefasDoUsuario() {
    //Recupera o usuario autenticado
    final usuario = _auth.currentUser;
    // Verificamos se existe ususario
    if (usuario == null) {
      throw StateError('È necessario fazer login.');
    }

    // Retorna a referencia da subcoleção da tarefa associada a UID do usuario autenticado
    return _banco
        // acessa a coleção usuarios
        .collection('users')
        // identifica o documento usuario atraves do seu identificador
        .doc(usuario.uid)
        // acessa a coleção de tarefas pertencentes a esse usuario
        .collection('tarefas');
  }

  Future<void> cadastrar({
    required String titulo,
    required String descricao,
  }) async {
    final tituloLimpo = titulo.trim();
    if (tituloLimpo.isEmpty) {
      throw ArgumentError('Informe um titulo.');
    }

    await _tarefasDoUsuario().add({
      'titulo': tituloLimpo,
      'descicao': descricao,
      'concluida': false,
      // Horario registrado pelo servidor do Firebase
      'criadoEm': FieldValue.serverTimestamp(),
    });
  }

  // Read: snapshots emite uma nova lista a cada mudança
  Stream<List<Tarefa>> obeservarTarefa() {
    return _tarefasDoUsuario().snapshots().map((foto) {
      return foto.docs.map((doc) => Tarefa.fromDocument(doc)).toList();
    });
  }

  // UPDATE: doc(id) encontra a tarefa.
  Future<void> atualizar({
    required String id,
    required String titulo,
    required String descricao,
    required bool concluida,
  }) async {
    final tituloLimpo = titulo.trim();
    if (tituloLimpo.isEmpty) {
      throw ArgumentError('Informe um titulo.');
    }

    await _tarefasDoUsuario().doc(id).update({
      'titulo': tituloLimpo,
      'descricao': descricao,
      'concluida': concluida,
      // criadoEm não é modificado: preservamos a data original
    });
  }

  Future<void> excluir(String id) async {
    await _tarefasDoUsuario().doc(id).delete();
  }
}
