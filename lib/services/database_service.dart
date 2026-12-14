// lib/services/database_service.dart
// Importa as classes necessárias para consultar e gravar dados no Cloud Firestore.
import 'package:cloud_firestore/cloud_firestore.dart';

// Importa a classe Aluno para converter documentos em objetos Dart e vice-versa.
import '../models/aluno.dart';

// Serviço que concentra o acesso ao banco, separando persistência da interface.
class DatabaseService {
  // Cria uma única instância do serviço durante a execução (padrão Singleton).
  static final DatabaseService _instancia = DatabaseService._interno();
  // Obtém a instância padrão do cliente Firestore já inicializado no main.dart.
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Construtor privado: impede que outras classes criem instâncias diretamente.
  DatabaseService._interno();

  // O construtor factory sempre devolve a instância única criada acima.
  factory DatabaseService() => _instancia;

  // Getter que referencia a coleção 'alunos'; cada documento contém campos em formato Map.
  CollectionReference<Map<String, dynamic>> get _alunosRef =>
      _firestore.collection('alunos');

  // Método assíncrono que grava um aluno; Future<void> indica que não retorna um valor.
  Future<void> salvarAluno(Aluno aluno) async {
    // Usa a matrícula convertida para texto como ID do documento no Firestore.
    final documento = _alunosRef.doc(aluno.id.toString());

    try {
      // CORREÇÃO (Flutter Web): um erro lançado DENTRO da transação atravessa o
      // JavaScript do Firebase e volta embrulhado, deixando de ser StateError.
      // Por isso a transação só marca a duplicidade, e o erro é lançado fora dela.
      var duplicada = false;

      // Inicia uma transação para consultar e gravar de forma coordenada.
      await _firestore.runTransaction((transacao) async {
        // Consulta se já existe um documento com a matrícula informada.
        final existente = await transacao.get(documento);

        // Se existir, não grava, para evitar sobrescrever outro aluno.
        if (existente.exists) {
          duplicada = true;
          return;
        }

        // Se não existir, grava os dados do aluno convertidos para Map.
        transacao.set(documento, aluno.toMap());
      });

      // Lança o erro específico de duplicidade, agora como StateError legítimo.
      if (duplicada) {
        throw StateError('Já existe um aluno com essa matrícula.');
      }
      // Captura erros ocorridos durante a transação.
    } catch (e) {
      // Reenvia o erro de matrícula duplicada sem alterar seu tipo.
      if (e is StateError) rethrow;
      // Converte outras falhas em uma mensagem de erro mais descritiva.
      throw Exception('Falha ao gravar no Firestore: $e');
    }
  }

  // MELHORIA (além do roteiro): exclui o documento cujo ID é a matrícula.
  // Mantém o padrão do serviço: a interface não acessa o Firestore diretamente.
  Future<void> excluirAluno(int matricula) async {
    try {
      // delete() remove o documento; se ele não existir, o Firestore não gera erro.
      await _alunosRef.doc(matricula.toString()).delete();
    } catch (e) {
      throw Exception('Falha ao excluir no Firestore: $e');
    }
  }

  // Consulta a coleção e devolve uma lista de objetos Aluno.
  Future<List<Aluno>> listarAlunos() async {
    try {
      // get() busca os documentos existentes neste momento; não mantém escuta em tempo real.
      final consulta = await _alunosRef.get();

      // map percorre cada documento retornado pela consulta.
      return consulta.docs.map((doc) {
        // doc.data() fornece os campos do documento e fromMap cria o objeto Aluno.
        return Aluno.fromMap(doc.data());
        // toList transforma o resultado de map em uma List<Aluno>.
      }).toList();
    } catch (e) {
      throw Exception('Falha ao consultar o Firestore: $e');
    }
  }
}
