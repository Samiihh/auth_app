import 'package:auth_app/models/tarefa.dart';
import 'package:auth_app/services/tarefa_service.dart';
import 'package:flutter/material.dart';

class TarefaFormSecreen extends StatefulWidget {
  final Tarefa? tarefa;
  const TarefaFormSecreen({super.key, this.tarefa});

  @override
  State<TarefaFormSecreen> createState() => _TarefaFormScreenState();
}

class _TarefaFormScreenState extends State<TarefaFormSecreen> {
  final _formKey = GlobalKey<FormState>();
  final _titulo = TextEditingController();
  final _descricao = TextEditingController();
  final _servico = TarefaService();
  bool _concluida = false;
  bool _salvando = false;

  // suporte para edição, assim conseguimos iniciar com os dados na hora de editar
  @override
  void initState() {
    super.initState();
    final tarefa = widget.tarefa;
    if (tarefa != null) {
      _titulo.text = tarefa.titulo;
      _descricao.text = tarefa.descricao;
      _concluida = tarefa.concluida;
    }
  }

  @override
  void dispose() {
    // Liberar os controles quando a tela é descartada
    _titulo.dispose();
    _descricao.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _salvando = true);

    try {
      if (widget.tarefa == null) {
        await _servico.cadastrar(
          titulo: _titulo.text,
          descricao: _descricao.text,
        );
      } else {
        await _servico.atualizar(
          id: widget.tarefa!.id,
          titulo: _titulo.text,
          descricao: _descricao.text,
          concluida: _concluida,
        );
      }
      if (!mounted) return;
      // Retorna a lista; snapshots mostrara a nova tarefa
      Navigator.pop(context);
    } catch (erro) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Erro ao salvar: $erro')));
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final editando = widget.tarefa != null;
    return Scaffold(
      appBar: AppBar(title: Text(editando ? 'Editar Tarefa' : 'Nova Tarefa')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _titulo,
                decoration: const InputDecoration(labelText: 'Titulo'),
                validator: (valor) => valor == null || valor.trim().isEmpty
                    ? 'Informe o título'
                    : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _descricao,
                decoration: const InputDecoration(labelText: 'Descricao'),
                maxLines: 3,
              ),
              const SizedBox(height: 20),

              if (editando)
                SwitchListTile(
                  title: const Text('Tarefa concluída'),
                  value: _concluida,
                  onChanged: _salvando
                      ? null
                      : (valor) => setState(() => _concluida = valor),
                ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _salvando ? null : _salvar,
                child: Text(_salvando ? 'Salvando ...' : 'Salvar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
