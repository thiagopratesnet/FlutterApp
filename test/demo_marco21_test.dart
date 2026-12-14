// test/demo_marco21_test.dart
// Demonstração do Marco 2.1 (Modelagem POO), no formato pedido pelo professor:
// criar a aluna Maria, consultar a média, converter para Map, reconstruir o
// objeto e mostrar as validações de matrícula e de ano letivo.
// Executar com: flutter test test/demo_marco21_test.dart -r expanded
// Os print() são intencionais: mostram os valores durante a demonstração.
// ignore_for_file: avoid_print
import 'package:flutter_test/flutter_test.dart';
import 'package:app_uesb_academico/models/aluno.dart';

void main() {
  // Ano corrente do computador, usado como ano letivo válido.
  final anoAtual = DateTime.now().year;

  group('Demonstração do Marco 2.1 — classe Aluno', () {
    test(
      '1. Cria o objeto Maria (matrícula 1234, ano atual, notas 8,0 e 6,0)',
      () {
        final maria = Aluno(
          nome: 'Maria',
          id: 1234,
          anoLetivo: anoAtual,
          nota1: 8.0,
          nota2: 6.0,
        );

        print(
          'Objeto criado: nome=${maria.nome}, matrícula=${maria.id}, '
          'ano=${maria.ano}, nota1=${maria.nota1}, nota2=${maria.nota2}',
        );

        // Pessoa é a superclasse e Ano é o mixin aplicado em Aluno.
        expect(maria, isA<Pessoa>());
        expect(maria, isA<Ano>());
        expect(maria.nome, 'Maria');
        expect(maria.id, 1234);
        expect(maria.ano, anoAtual);
      },
    );

    test('2. Consulta a média, que deve ser 7,0', () {
      final maria = Aluno(
        nome: 'Maria',
        id: 1234,
        anoLetivo: anoAtual,
        nota1: 8.0,
        nota2: 6.0,
      );

      print('Média calculada pelo getter media: ${maria.media}');
      expect(maria.media, 7.0);
    });

    test('3. Converte o objeto para Map e 4. reconstrói a partir do Map', () {
      final maria = Aluno(
        nome: 'Maria',
        id: 1234,
        anoLetivo: anoAtual,
        nota1: 8.0,
        nota2: 6.0,
      );

      final mapa = maria.toMap();
      print('toMap(): $mapa');
      expect(mapa, {
        'id': 1234,
        'nome': 'Maria',
        'ano': anoAtual,
        'nota1': 8.0,
        'nota2': 6.0,
        'media': 7.0,
      });

      final reconstruida = Aluno.fromMap(mapa);
      print(
        'fromMap(): nome=${reconstruida.nome}, matrícula=${reconstruida.id}, '
        'ano=${reconstruida.ano}, média=${reconstruida.media}',
      );
      expect(reconstruida.nome, maria.nome);
      expect(reconstruida.id, maria.id);
      expect(reconstruida.ano, maria.ano);
      expect(reconstruida.nota1, maria.nota1);
      expect(reconstruida.nota2, maria.nota2);
      expect(reconstruida.media, maria.media);
    });

    test('5a. Recusa matrícula inválida (0 e negativa)', () {
      for (final matricula in [0, -1234]) {
        expect(
          () => Aluno(nome: 'Maria', id: matricula, anoLetivo: anoAtual),
          throwsA(isA<ArgumentError>()),
        );
        try {
          Aluno(nome: 'Maria', id: matricula, anoLetivo: anoAtual);
        } on ArgumentError catch (erro) {
          print('Matrícula $matricula recusada: ${erro.message}');
        }
      }
    });

    test(
      '5b. Recusa ano letivo fora do intervalo (2020 até o próximo ano)',
      () {
        for (final ano in [2010, anoAtual + 2]) {
          expect(
            () => Aluno(nome: 'Maria', id: 1234, anoLetivo: ano),
            throwsA(isA<ArgumentError>()),
          );
          try {
            Aluno(nome: 'Maria', id: 1234, anoLetivo: ano);
          } on ArgumentError catch (erro) {
            print('Ano $ano recusado: ${erro.message}');
          }
        }
      },
    );

    test('5c. O setter também valida depois da criação do objeto', () {
      final maria = Aluno(nome: 'Maria', id: 1234, anoLetivo: anoAtual);

      expect(() => maria.id = -5, throwsA(isA<ArgumentError>()));
      expect(() => maria.ano = 1999, throwsA(isA<ArgumentError>()));
      // Os valores anteriores continuam preservados após a recusa.
      expect(maria.id, 1234);
      expect(maria.ano, anoAtual);
      print(
        'Após tentativas inválidas pelo setter: matrícula=${maria.id}, '
        'ano=${maria.ano} (valores preservados)',
      );
    });
  });
}
