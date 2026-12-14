// test/melhorias_test.dart
// Testes das melhorias acrescentadas ao roteiro por Thiago Ferreira Prates Neves.
// Não acessam o Firebase: verificam apenas regras de negócio em Dart puro.
import 'package:flutter_test/flutter_test.dart';
import 'package:app_uesb_academico/models/aluno.dart';
import 'package:app_uesb_academico/models/turma.dart';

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

  group('Melhoria 2 — estatísticas da turma', () {
    test('Lista vazia não divide por zero', () {
      final e = EstatisticasTurma.calcular([]);
      expect(e.total, 0);
      expect(e.aprovados, 0);
      expect(e.reprovados, 0);
      expect(e.mediaTurma, 0);
      expect(e.percentualAprovacao, 0);
    });

    test('Calcula total, média da turma, aprovados e reprovados', () {
      final e = EstatisticasTurma.calcular([
        _aluno(1, 'Maria', 8.0, 6.0), // média 7,0 -> aprovado
        _aluno(2, 'João', 5.0, 4.0), // média 4,5 -> reprovado
        _aluno(3, 'Ana', 10.0, 9.0), // média 9,5 -> aprovado
        _aluno(4, 'Lucas', 6.0, 7.0), // média 6,5 -> reprovado
      ]);
      expect(e.total, 4);
      expect(e.aprovados, 2);
      expect(e.reprovados, 2);
      expect(e.mediaTurma, closeTo((7.0 + 4.5 + 9.5 + 6.5) / 4, 1e-9));
      expect(e.percentualAprovacao, 50);
    });
  });

  group('Melhoria 3 — busca por nome ou matrícula', () {
    final turma = [
      _aluno(1001, 'João Silva', 8.0, 7.0),
      _aluno(1002, 'Maria Souza', 9.0, 9.0),
      _aluno(2001, 'Ângela Lima', 5.0, 6.0),
    ];

    test('Normaliza maiúsculas e acentos', () {
      expect(normalizarTexto('  ÂNGELA João  '), 'angela joao');
    });

    test('Termo vazio devolve todos sem alterar a lista original', () {
      final resultado = filtrarAlunos(turma, '   ');
      expect(resultado.length, 3);
      expect(identical(resultado, turma), isFalse);
    });

    test('Encontra pelo nome sem acento e sem diferenciar maiúsculas', () {
      expect(filtrarAlunos(turma, 'joao').map((a) => a.id), [1001]);
      expect(filtrarAlunos(turma, 'ANGELA').map((a) => a.id), [2001]);
    });

    test('Encontra por parte da matrícula', () {
      expect(filtrarAlunos(turma, '100').map((a) => a.id), [1001, 1002]);
    });

    test('Devolve lista vazia quando nada corresponde', () {
      expect(filtrarAlunos(turma, 'Pedro'), isEmpty);
    });
  });
}
