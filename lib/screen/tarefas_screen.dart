import 'package:auth_app/models/tarefa.dart';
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
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const TarefasScreen()),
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
      body: StreamBuilder(
        // stream recebe os dados que serão monitorados
        stream: _tarefas,
        builder: (context, snapshot) {
          // Verificar se houve erro e apresentar mensagem para o usuario
          if (snapshot.hasError) {
            return const Center(
              child: Text('Não foi possivel carregar tarefas.'),
            );
          }
          // verifica se os dados foram recebidos
          if (snapshot.hasData) {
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
