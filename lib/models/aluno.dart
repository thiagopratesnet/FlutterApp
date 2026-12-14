// lib/models/aluno.dart

/// 1. CLASSE ABSTRATA:
/// Funciona como um contrato ou molde base da hierarquia de entidades.
/// Não pode ser instanciada diretamente por 'Pessoa()'.
/// Obriga a implementação ou herança por subclasses concretas.
abstract class Pessoa {
  /// Atributo privado indicado pelo prefixo underscore '_'.
  /// O modificador 'late' assegura ao compilador do Dart (com Sound Null Safety)
  /// que a variável será inicializada antes de seu primeiro uso real.
  // Campo privado que armazena a matrícula/identificador da pessoa.
  late int _id;

  /// Atributo público de instância: pode ser lido e alterado diretamente.
  // Nome da pessoa; String representa uma sequência de caracteres.
  String nome;

  /// Construtor posicional com atribuição automática direta ('this.nome').
  // Construtor: recebe nome e inicializa o atributo com this.nome.
  Pessoa(this.nome);

  /// GETTER: Método acessor que permite leitura do atributo privado '_id' por classes externas.
  // Getter: permite consultar _id sem expor diretamente o campo privado.
  int get id => _id;

  /// SETTER: Porta de controle de entrada para atribuição de valor.
  /// Contém barreira de validação para impedir dados inconsistentes no domínio da aplicação.
  // Setter: recebe um novo ID e aplica a regra de validação antes de guardar.
  set id(int novoId) {
    if (novoId > 0) {
      _id = novoId; // Atribuição autorizada
    } else {
      // Dispara exceção de argumento inválido, interrompendo o fluxo em caso de erro
      throw ArgumentError('O identificador deve ser estritamente positivo.');
    }
  }
}

/// 2. MIXIN:
/// Permite injetar atributos e métodos reutilizáveis em classes distintas
/// sem exigir herança múltipla (mecanismo não permitido na linguagem Dart).
mixin Ano {
  // Campo privado do mixin; late informa que será inicializado antes da leitura.
  late int _ano;

  // Getter que disponibiliza o ano armazenado.
  int get ano => _ano;

  // Setter que valida o ano letivo recebido.
  set ano(int novoAno) {
    if (novoAno >= 2020 && novoAno <= DateTime.now().year + 1) {
      _ano = novoAno;
    } else {
      throw ArgumentError(
        'Ano letivo inválido (deve estar entre 2020 e o próximo ano).',
      );
    }
  }
}

/// 3. SUBCLASSE CONCRETA:
/// 'extends Pessoa': Herda os atributos e regras de encapsulamento de Pessoa.
/// 'with Ano': Acopla as funcionalidades providas pelo mixin Ano.
// Aluno herda os recursos de Pessoa e incorpora os recursos do mixin Ano.
class Aluno extends Pessoa with Ano {
  // Armazena a primeira nota; double permite valores decimais.
  double nota1;
  // Armazena a segunda nota.
  double nota2;

  /// Construtor com parâmetros nomeados (envoltos por chaves '{ }'):
  /// 'required': Exige o fornecimento obrigatório do parâmetro no ato da instanciação.
  /// 'super(nome)': Encaminha o nome do aluno para o construtor da superclasse base (Pessoa).
  Aluno({
    required String nome,
    required int id,
    required int anoLetivo,
    this.nota1 = 0.0,
    this.nota2 = 0.0,
    // super(nome) chama o construtor da classe Pessoa e inicializa o nome.
  }) : super(nome) {
    // Inicializa os atributos protegidos acionando os respectivos Setters de validação
    this.id = id;
    ano = anoLetivo;
  }

  /// PROPRIEDADE CALCULADA (GETTER):
  /// Calcula a média aritmética simples sob demanda, sem duplicar dados em memória.
  // Getter calculado: retorna a média aritmética sem armazenar um campo extra.
  double get media => (nota1 + nota2) / 2;

  /// MELHORIA (além do roteiro): SITUAÇÃO ACADÊMICA.
  /// Constante de classe ('static const'): pertence à classe Aluno, não a cada
  /// objeto, e concentra num só lugar a média mínima usada pela aplicação.
  static const double mediaAprovacao = 7.0;

  /// Getter calculado: indica se o aluno atingiu a média de aprovação.
  bool get aprovado => media >= mediaAprovacao;

  /// Getter calculado: texto da situação, usado na tabela da interface.
  /// Não é gravado no Firestore porque pode ser obtido a partir das notas.
  String get situacao => aprovado ? 'Aprovado' : 'Reprovado';

  /// CONVERSÃO PARA MAP:
  /// Serializa a instância em um dicionário (Map<String, dynamic>).
  /// Este formato de chave/valor é a estrutura nativa de documentos aceita pelo Firestore NoSQL.
  // Converte o objeto em Map, estrutura chave/valor que o Firestore aceita.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nome': nome,
      'ano': ano,
      'nota1': nota1,
      'nota2': nota2,
      'media': media,
    };
  }

  /// CONSTRUTOR FACTORY:
  /// Diferente dos construtores tradicionais, uma 'factory' pode retornar objetos
  /// preexistentes ou reconstruir instâncias a partir de fontes de dados externas.
  /// Aqui, ele extrai os campos do documento vindo da nuvem e remonta o objeto Aluno.
  // Factory que reconstrói um Aluno a partir dos dados de um documento Firestore.
  factory Aluno.fromMap(Map<String, dynamic> map) {
    return Aluno(
      // O operador '??' provê um valor de fallback caso o campo retorne nulo do banco
      // Lê nome; ?? usa 'Sem nome' se o campo estiver ausente ou nulo.
      nome: map['nome'] as String? ?? 'Sem nome',
      // Converte o ID numérico para int; ?? fornece 1 como valor alternativo.
      id: (map['id'] as num?)?.toInt() ?? 1,
      // Recupera o ano; se estiver ausente, usa o ano atual.
      anoLetivo: (map['ano'] as num?)?.toInt() ?? DateTime.now().year,
      // Converte a nota para double; usa zero se o campo não existir.
      nota1: (map['nota1'] as num?)?.toDouble() ?? 0.0,
      // Recupera a segunda nota com a mesma regra de conversão.
      nota2: (map['nota2'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
