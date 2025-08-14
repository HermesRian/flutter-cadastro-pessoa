class Pessoa {
  final int? id;
  final String nome;
  final int idade;

  Pessoa({
    this.id,
    required this.nome,
    required this.idade,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nome': nome,
      'idade': idade,
    };
  }

  factory Pessoa.fromMap(Map<String, dynamic> map) {
    return Pessoa(
      id: map['id'],
      nome: map['nome'] ?? '',
      idade: map['idade'] ?? 0,
    );
  }

  @override
  String toString() {
    return 'Pessoa{id: $id, nome: $nome, idade: $idade}';
  }
}
