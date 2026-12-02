import 'package:auth_app/models/tarefa.dart';
import 'package:auth_app/screen/tarefa_form_screen.dart';
import 'package:auth_app/services/tarefa_service.dart';
import 'package:flutter/material.dart';

class TarefasScreen extends StatefulWidget {
  const TarefasScreen({super.key});

  @override
  State<TarefasScreen> createState() => _TarefasScreenState();
}

class _TarefasScreenState extends State<TarefasScreen> {
  final _servico = TarefaService();
  // Criamos o Stream uma vez para não refazer a consulta a cada reconstrução da interface.
  late final Stream<List<Tarefa>> _tarefas;

  @override
  void initState() {
    super.initState();
    _tarefas = _servico.obeservarTarefa();
  }

  void _abrirCadastro() {
    debugPrint('Clicou no botão cadastra!');
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const TarefaFormSecreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Minhas Tarefas')),
      floatingActionButton: FloatingActionButton(
        onPressed: _abrirCadastro,
        tooltip: 'Nova Tarefa',
        child: const Icon(Icons.add),
      ),

      // StreamBuilder é um widget que escuta um fluxo de dados e reconstroi parte da interface quando recebe atualização
      body: StreamBuilder<List<Tarefa>>(
        // stream recebe os dados que serão monitorados
        stream: _tarefas,
        builder: (context, snapshot) {
          debugPrint('Estado: ${snapshot.connectionState}');
          debugPrint('tem dados: ${snapshot.hasData}');
          debugPrint('tem erro: ${snapshot.hasError}');
          debugPrint('Dados: ${snapshot.data}');
          // Verificar se houve erro e apresentar mensagem para o usuario
          if (snapshot.hasError) {
            debugPrint('ERRO FIRESTORE: ${snapshot.error}');
            return Center(child: Text('Erro: ${snapshot.error}'));
          }
          // verifica se os dados foram recebidos
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          // recuperamos a tarefas
          // O perador ! depois do data afirmar que o valor não é nulo
          final tarefas = snapshot.data!;

          // verifica  se a lista não esta vazia
          if (tarefas.isEmpty) {
            return const Center(child: Text('Nenhuma tarefa cadastrada.'));
          }

          // Contruimos a lista com os dados
          return ListView.builder(
            itemCount: tarefas.length,
            itemBuilder: (context, indice) {
              final tarefa = tarefas[indice];
              debugPrint('Titulo: ${tarefa.titulo}');
              debugPrint('Descrição: ${tarefa.descricao}');
              return ListTile(
                leading: const Icon(Icons.task_alt),
                title: Text(tarefa.titulo),
                subtitle: Text(tarefa.descricao),
              );
            },
          );
        },
      ),
    );
  }
}
