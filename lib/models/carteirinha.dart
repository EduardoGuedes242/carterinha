import 'dart:typed_data';

/// Modelo com os parâmetros da carteirinha digital.
class Carteirinha {
  final int id;
  final String matricula;
  final String nome;
  final String curso;
  final Uint8List? foto;
  final String dataValidade;
  final String dataExpedicao;
  final String identidade;
  final String cpf;

  const Carteirinha({
    this.id = 1,
    this.matricula = '',
    this.nome = '',
    this.curso = '',
    this.foto,
    this.dataValidade = '',
    this.dataExpedicao = '',
    this.identidade = '',
    this.cpf = '',
  });

  Carteirinha copyWith({
    String? matricula,
    String? nome,
    String? curso,
    Uint8List? foto,
    String? dataValidade,
    String? dataExpedicao,
    String? identidade,
    String? cpf,
  }) {
    return Carteirinha(
      id: id,
      matricula: matricula ?? this.matricula,
      nome: nome ?? this.nome,
      curso: curso ?? this.curso,
      foto: foto ?? this.foto,
      dataValidade: dataValidade ?? this.dataValidade,
      dataExpedicao: dataExpedicao ?? this.dataExpedicao,
      identidade: identidade ?? this.identidade,
      cpf: cpf ?? this.cpf,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'matricula': matricula,
      'nome': nome,
      'curso': curso,
      'foto': foto,
      'data_validade': dataValidade,
      'data_expedicao': dataExpedicao,
      'identidade': identidade,
      'cpf': cpf,
    };
  }

  factory Carteirinha.fromMap(Map<String, Object?> map) {
    return Carteirinha(
      id: (map['id'] as int?) ?? 1,
      matricula: (map['matricula'] as String?) ?? '',
      nome: (map['nome'] as String?) ?? '',
      curso: (map['curso'] as String?) ?? '',
      foto: map['foto'] as Uint8List?,
      dataValidade: (map['data_validade'] as String?) ?? '',
      dataExpedicao: (map['data_expedicao'] as String?) ?? '',
      identidade: (map['identidade'] as String?) ?? '',
      cpf: (map['cpf'] as String?) ?? '',
    );
  }
}
