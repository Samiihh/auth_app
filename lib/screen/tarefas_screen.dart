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
  final Set<String> _excluindo = {};

  @override
  void initState() {
    super.initState();
    _tarefas = _servico.obeservarTarefa();
  }

  void _abrirFormulario({Tarefa? tarefa}) {
    debugPrint('Clicou no botão cadastra!');
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TarefaFormSecreen(tarefa: tarefa)),
    );
  }

  Future<void> _confirmarExclusao(Tarefa tarefa) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Excluir Tarefa?'),
        content: Text('Deseja excluir "${tarefa.titulo}?"'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmou != true || !mounted) return;
    // delete usa o ID: exclui o registro correto no firestore
    setState(() => _excluindo.add(tarefa.id));
    try {
      await _servico.excluir(tarefa.id);

      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Tarefa excluida!')));
    } catch (erro) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Erro ao excluir: $erro')));
    } finally {
      if (mounted) setState(() => _excluindo.remove(tarefa.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Minhas Tarefas')),
      floatingActionButton: FloatingActionButton(
        onPressed: _abrirFormulario,
        tooltip: 'Nova Tarefa',
        child: const Icon(Icons.add),
      ),

      // StreamBuilder é um widget que escuta um fluxo de dados e reconstroi parte da interface quando recebe atualização
      body: StreamBuilder<List<Tarefa>>(
        // stream recebe os dados que serão monitorados
        stream: _tarefas,
        builder: (context, snapshot) {
          // Verificar se houve erro e apresentar mensagem para o usuario
          if (snapshot.hasError) {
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
              final excluindo = _excluindo.contains(tarefa.id);
              return ListTile(
                leading: Icon(
                  tarefa.concluida
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                ),
                title: Text(tarefa.titulo),
                subtitle: Text(tarefa.descricao),
                trailing: Wrap(
                  spacing: 0,
                  children: [
                    IconButton(
                      tooltip: 'Editar',
                      onPressed: excluindo
                          ? null
                          : () => _abrirFormulario(tarefa: tarefa),
                      icon: Icon(Icons.edit),
                    ),
                    IconButton(
                      tooltip: 'Excluir',
                      onPressed: excluindo
                          ? null
                          : () => _confirmarExclusao(tarefa),
                      icon: Icon(Icons.delete_outline),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
