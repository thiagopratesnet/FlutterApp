// test/melhorias_test.dart
// Testes das melhorias acrescentadas ao roteiro por Thiago Ferreira Prates Neves.
// Não acessam o Firebase: verificam apenas regras de negócio em Dart puro.
import 'package:flutter_test/flutter_test.dart';
import 'package:app_uesb_academico/models/aluno.dart';

// Cria um aluno de teste no ano atual com as notas informadas.
Aluno _aluno(int id, String nome, double n1, double n2) => Aluno(
  nome: nome,
  id: id,
  anoLetivo: DateTime.now().year,
  nota1: n1,
  nota2: n2,
);

void main() {
  group('Melhoria 1 — situação do aluno', () {
    test('Média 7,0 é aprovação (limite incluído)', () {
      final aluno = _aluno(1, 'Maria', 8.0, 6.0);
      expect(aluno.media, Aluno.mediaAprovacao);
      expect(aluno.aprovado, isTrue);
      expect(aluno.situacao, 'Aprovado');
    });

    test('Média abaixo de 7,0 é reprovação', () {
      final aluno = _aluno(2, 'João', 7.0, 6.9);
      expect(aluno.media, closeTo(6.95, 1e-9));
      expect(aluno.aprovado, isFalse);
      expect(aluno.situacao, 'Reprovado');
    });

    test('A situação não é gravada no Map do Firestore', () {
      final mapa = _aluno(3, 'Ana', 10.0, 9.0).toMap();
      expect(mapa.containsKey('situacao'), isFalse);
    });
  });
}
