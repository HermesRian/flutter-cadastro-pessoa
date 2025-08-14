import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/pessoa.dart';

class CadastroScreen extends StatefulWidget {
  @override
  _CadastroScreenState createState() => _CadastroScreenState();
}

class _CadastroScreenState extends State<CadastroScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _idadeController = TextEditingController();
  final _dbHelper = DatabaseHelper();
  bool _isSaving = false;

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final novaPessoa = Pessoa(
        nome: _nomeController.text.trim(),
        idade: int.parse(_idadeController.text.trim()),
      );
      await _dbHelper.inserirPessoa(novaPessoa);
      Navigator.pop(context, true);
    } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('Erro ao salvar pessoa: $e')),
  );
} finally {
  setState(() => _isSaving = false);
}
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _idadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Nova Pessoa')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nomeController,
                decoration: InputDecoration(labelText: 'Nome'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Informe o nome';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _idadeController,
                decoration: InputDecoration(labelText: 'Idade'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  final idade = int.tryParse(value ?? '');
                  if (idade == null || idade < 1 || idade > 120) {
                    return 'Informe uma idade válida';
                  }
                  return null;
                },
              ),
              SizedBox(height: 32),
              ElevatedButton(
                onPressed: _isSaving ? null : _salvar,
                child: _isSaving
                    ? CircularProgressIndicator(color: Colors.white)
                    : Text('Salvar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
