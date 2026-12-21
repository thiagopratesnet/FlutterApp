// lib/demo/demo_servico.dart
// Demonstração da camada de serviço (Marco 2.2, item 5.2 do roteiro).
//
// Ponto de entrada provisório, separado do aplicativo principal. Executa os
// cinco passos pedidos no Marco 2.2 usando somente o DatabaseService:
//   flutter run -d chrome -t lib/demo/demo_servico.dart
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import '../firebase_options.dart';
import '../models/aluno.dart';
import '../services/database_service.dart';

// Dados fictícios reservados para a demonstração.
const int matriculaDemo = 2201;
const String nomeDemo = 'Aluno Demonstração 2.2';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const DemoServicoApp());
}

// Executa os passos na ordem do enunciado e informa cada resultado por
// [registrar]. Devolve true somente se todos os resultados forem os esperados.
Future<bool> executarDemonstracao(void Function(String) registrar) async {
  final servico = DatabaseService();

  // Singleton: duas chamadas ao construtor devolvem a mesma instância.
  final mesmaInstancia = identical(servico, DatabaseService());
  registrar('Singleton: mesma instância = $mesmaInstancia');

  // Remove o registro de uma execução anterior, para poder repetir a demonstração.
  // Só exclui se o documento for mesmo o da demonstração.
  final anteriores = (await servico.listarAlunos()).where(
    (a) => a.id == matriculaDemo,
  );
  if (anteriores.isNotEmpty) {
    if (anteriores.first.nome != nomeDemo) {
      registrar('Matrícula $matriculaDemo pertence a outro aluno. Encerrado.');
      return false;
    }
    await servico.excluirAluno(matriculaDemo);
    registrar('Preparação: registro da execução anterior removido');
  }

  // Passo 1: cria o objeto Aluno.
  final aluno = Aluno(
    nome: nomeDemo,
    id: matriculaDemo,
    anoLetivo: DateTime.now().year,
    nota1: 8.0,
    nota2: 7.0,
  );
  registrar('1. Objeto criado: ${aluno.toMap()}');

  // Passo 2: envia o objeto para salvarAluno().
  await servico.salvarAluno(aluno);
  registrar('2. salvarAluno(): gravado em alunos/$matriculaDemo');

  // Passo 3: consulta os registros com listarAlunos().
  final alunos = await servico.listarAlunos();
  registrar('3. listarAlunos(): ${alunos.length} registro(s) retornado(s)');

  // Passo 4: mostra que o aluno cadastrado está na lista retornada.
  final encontrados = alunos.where((a) => a.id == matriculaDemo);
  final encontrado = encontrados.isNotEmpty;
  registrar(
    encontrado
        ? '4. Encontrado na lista: ${encontrados.first.id} - '
              '${encontrados.first.nome} - média ${encontrados.first.media}'
        : '4. ERRO: aluno não encontrado na lista',
  );

  // Passo 5: tenta gravar a mesma matrícula; o serviço deve recusar.
  var recusada = false;
  try {
    await servico.salvarAluno(aluno);
    registrar('5. ERRO: a matrícula duplicada foi aceita');
  } on StateError catch (e) {
    recusada = true;
    registrar('5. Duplicidade recusada: ${e.message}');
  }

  return mesmaInstancia && encontrado && recusada;
}

// Tela mínima que apresenta o registro da demonstração.
class DemoServicoApp extends StatefulWidget {
  const DemoServicoApp({super.key});

  @override
  State<DemoServicoApp> createState() => _DemoServicoAppState();
}

class _DemoServicoAppState extends State<DemoServicoApp> {
  final List<String> _linhas = [];

  @override
  void initState() {
    super.initState();
    _executar();
  }

  // Mostra a linha na tela e também no terminal do flutter run.
  void _registrar(String linha) {
    debugPrint('[demo 2.2] $linha');
    if (mounted) setState(() => _linhas.add(linha));
  }

  Future<void> _executar() async {
    try {
      final sucesso = await executarDemonstracao(_registrar);
      _registrar(
        sucesso
            ? 'RESULTADO: demonstração concluída com sucesso'
            : 'RESULTADO: demonstração com falha',
      );
    } catch (e) {
      _registrar('RESULTADO: falha na demonstração: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Demonstração do DatabaseService',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Marco 2.2 - Demonstração do DatabaseService'),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final linha in _linhas)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: SelectableText(linha),
              ),
          ],
        ),
      ),
    );
  }
}
