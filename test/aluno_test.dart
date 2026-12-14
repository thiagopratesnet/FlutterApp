// test/aluno_test.dart
// Importa as funções de teste: group, test e expect.
import 'package:flutter_test/flutter_test.dart';
// Importa a classe Aluno a ser testada; o nome do pacote vem do pubspec.yaml.
import 'package:app_uesb_academico/models/aluno.dart';

// Ponto de entrada da suíte de testes; o Flutter executa este método.
void main() {
  // group organiza testes relacionados à mesma classe.
  group('Testes da classe Aluno', () {
    // Verifica se a média de 8 e 6 é igual a 7.
    test('Calcula corretamente a média aritmética', () {
      final aluno = Aluno(
        nome: 'Lucas',
        id: 1,
        anoLetivo: DateTime.now().year,
        nota1: 8.0,
        nota2: 6.0,
      );

      // expect compara o resultado real com o valor esperado.
      expect(aluno.media, 7.0);
    });

    // Verifica se a classe rejeita identificadores inválidos.
    test('Rejeita matrícula menor ou igual a zero', () {
      expect(
        () => Aluno(
          nome: 'Ana',
          id: -1,
          anoLetivo: DateTime.now().year,
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    // Verifica se o ano letivo fora do intervalo gera uma exceção.
    test('Rejeita ano letivo fora do intervalo definido', () {
      expect(
        () => Aluno(
          nome: 'Ana',
          id: 2,
          anoLetivo: 2010,
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    // Verifica a conversão do objeto para Map e a reconstrução do objeto.
    test('Serializa e reconstrói os dados do aluno', () {
      final original = Aluno(
        nome: 'Carla',
        id: 15,
        anoLetivo: DateTime.now().year,
        nota1: 9.0,
        nota2: 10.0,
      );

      // Converte o aluno em um mapa de chave/valor.
      final mapa = original.toMap();
      // Cria outro aluno a partir dos dados do mapa.
      final reconstruido = Aluno.fromMap(mapa);

      // Confere se o nome foi preservado na conversão.
      expect(reconstruido.nome, 'Carla');
      expect(reconstruido.id, 15);
      expect(reconstruido.ano, DateTime.now().year);
      expect(reconstruido.media, 9.5);
    });
  });
}
