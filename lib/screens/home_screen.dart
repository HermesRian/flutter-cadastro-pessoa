import 'package:flutter/material.dart';
import '../models/pessoa.dart';
import '../database/database_helper.dart';
import 'cadastro_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Pessoa> pessoas = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    carregarPessoas();
  }

  Future<void> carregarPessoas() async {
  setState(() => isLoading = true);
  try {
    final lista = await _dbHelper.listarPessoas();
    setState(() {
      pessoas = lista;
      isLoading = false;
    });
  } catch (e) {
    // Se der qualquer erro (ex.: plugin no web/desktop sem FFI), não trave o loading
    setState(() => isLoading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Erro ao carregar pessoas: $e')),
    );
  }
}


  Future<void> deletarPessoa(Pessoa pessoa) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Excluir pessoa'),
        content: Text('Deseja excluir ${pessoa.nome}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Excluir', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmar == true && pessoa.id != null) {
      await _dbHelper.deletarPessoa(pessoa.id!);
      carregarPessoas();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${pessoa.nome} foi excluído!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Cadastro de Pessoas'),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: carregarPessoas,
          ),
        ],
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : pessoas.isEmpty
              ? Center(child: Text('Nenhuma pessoa cadastrada.'))
              : ListView.builder(
                  itemCount: pessoas.length,
                  itemBuilder: (context, index) {
                    final pessoa = pessoas[index];
                    return Card(
                      margin: EdgeInsets.all(8),
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Text(pessoa.nome[0].toUpperCase()),
                        ),
                        title: Text(pessoa.nome),
                        subtitle: Text('${pessoa.idade} anos'),
                        trailing: IconButton(
                          icon: Icon(Icons.delete, color: Colors.red),
                          onPressed: () => deletarPessoa(pessoa),
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final resultado = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => CadastroScreen()),
          );
          if (resultado == true) {
            carregarPessoas();
          }
        },
        child: Icon(Icons.add),
      ),
    );
  }
}
