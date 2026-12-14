// lib/models/turma.dart
// MELHORIAS (além do roteiro): estatísticas da turma e busca de alunos.
// As regras ficam fora da interface, em Dart puro, para que possam ser
// testadas sem abrir o navegador nem acessar o Firestore.
import 'aluno.dart';

/// Remove acentos e converte para minúsculas, para comparar textos
/// sem diferenciar "João" de "joao".
String normalizarTexto(String texto) {
  const comAcento = 'áàâãäéèêëíìîïóòôõöúùûüçñ';
  const semAcento = 'aaaaaeeeeiiiiooooouuuucn';
  final minusculo = texto.toLowerCase().trim();
  final resultado = StringBuffer();
  for (final letra in minusculo.split('')) {
    final posicao = comAcento.indexOf(letra);
    resultado.write(posicao >= 0 ? semAcento[posicao] : letra);
  }
  return resultado.toString();
}

/// Filtra a lista por parte do nome ou da matrícula.
/// Termo vazio devolve a lista inteira; a lista original não é alterada.
List<Aluno> filtrarAlunos(List<Aluno> alunos, String termo) {
  final busca = normalizarTexto(termo);
  if (busca.isEmpty) return List.of(alunos);
  return alunos
      .where(
        (a) =>
            normalizarTexto(a.nome).contains(busca) ||
            a.id.toString().contains(busca),
      )
      .toList();
}

/// Resumo numérico de uma lista de alunos.
/// Objeto imutável: todos os campos são 'final' e o construtor é 'const'.
class EstatisticasTurma {
  /// Quantidade total de alunos considerados.
  final int total;

  /// Quantidade de alunos com média igual ou superior a Aluno.mediaAprovacao.
  final int aprovados;

  /// Média aritmética das médias dos alunos (0 quando a lista está vazia).
  final double mediaTurma;

  const EstatisticasTurma({
    required this.total,
    required this.aprovados,
    required this.mediaTurma,
  });

  /// Getter calculado: reprovados são os que não foram aprovados.
  int get reprovados => total - aprovados;

  /// Percentual de aprovação de 0 a 100 (0 quando a lista está vazia).
  double get percentualAprovacao => total == 0 ? 0 : aprovados * 100 / total;

  /// Construtor factory: calcula as estatísticas a partir da lista de alunos.
  /// fold percorre a lista acumulando a soma das médias.
  factory EstatisticasTurma.calcular(List<Aluno> alunos) {
    if (alunos.isEmpty) {
      return const EstatisticasTurma(total: 0, aprovados: 0, mediaTurma: 0);
    }
    final soma = alunos.fold<double>(0, (acumulado, a) => acumulado + a.media);
    return EstatisticasTurma(
      total: alunos.length,
      aprovados: alunos.where((a) => a.aprovado).length,
      mediaTurma: soma / alunos.length,
    );
  }
}
