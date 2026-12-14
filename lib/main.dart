// lib/main.dart
// Importa os componentes visuais Material usados na construção da interface.
import 'package:material_ui/material_ui.dart';
// Importa o núcleo do Firebase para inicializar os serviços do projeto.
import 'package:firebase_core/firebase_core.dart';

// Importa as configurações geradas pelo FlutterFire para conectar ao projeto correto.
import 'firebase_options.dart';
// Importa a classe que representa os dados de um aluno.
import 'models/aluno.dart';
// Melhoria: estatísticas e busca da turma, calculadas fora da interface.
import 'models/turma.dart';
// Importa o serviço responsável pelas operações no Firestore.
import 'services/database_service.dart';

// Ponto de entrada do aplicativo; async permite aguardar tarefas assíncronas.
void main() async {
  // Prepara a ligação entre Flutter e plugins antes de inicializar o Firebase.
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializa o Firebase com as opções da plataforma atual (neste roteiro, Web).
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Inicia a interface a partir do widget raiz AppAcademico.
  runApp(const AppAcademico());
}

// Widget raiz sem estado mutável: configura tema e tela inicial.
class AppAcademico extends StatelessWidget {
  const AppAcademico({super.key});

  @override
  // build descreve os elementos visuais que o Flutter deve apresentar.
  Widget build(BuildContext context) {
    // MaterialApp oferece tema, navegação e estrutura geral do aplicativo.
    return MaterialApp(
      // Define o título da aplicação.
      title: 'UESB Acadêmico',
      // Oculta a faixa de modo de depuração.
      debugShowCheckedModeBanner: false,
      // Define o tema visual global e ativa componentes Material 3.
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      // Define a tela principal como página inicial.
      home: const TelaPrincipal(),
    );
  }
}

// StatefulWidget permite que a tela mude conforme os dados e ações do usuário.
class TelaPrincipal extends StatefulWidget {
  const TelaPrincipal({super.key});

  @override
  // Cria o objeto State que guardará os dados mutáveis da tela.
  State<TelaPrincipal> createState() => _TelaPrincipalState();
}

// State contém controladores, lista de alunos e métodos de interação.
class _TelaPrincipalState extends State<TelaPrincipal> {
  // Obtém o serviço que comunica a interface com o Firestore.
  final _dbService = DatabaseService();

  // Controla o texto digitado no campo Nome.
  final _nomeController = TextEditingController();
  // Controla o texto digitado no campo Matrícula/ID.
  final _idController = TextEditingController();
  // Controla o texto digitado no campo Nota 1.
  final _nota1Controller = TextEditingController();
  // Controla o texto digitado no campo Nota 2.
  final _nota2Controller = TextEditingController();
  // Melhoria: controla o texto digitado no campo de busca da tabela.
  final _buscaController = TextEditingController();

  // Lista local usada para preencher as linhas da tabela.
  List<Aluno> _listaAlunos = [];
  // Indica se a consulta está em andamento e controla o indicador visual.
  bool _carregando = false;
  // Indica se a gravação está em andamento e evita cliques repetidos.
  bool _salvando = false;
  // Melhoria: matrícula que está sendo excluída (null quando nenhuma).
  int? _excluindo;

  @override
  // Executado uma vez quando a tela é criada.
  void initState() {
    super.initState();
    // Busca os registros existentes assim que a tela abre.
    _atualizarLista();
  }

  @override
  // Executado quando a tela é descartada; libera os controladores.
  void dispose() {
    // Libera os recursos usados pelo campo Nome.
    _nomeController.dispose();
    // Libera os recursos usados pelo campo Matrícula.
    _idController.dispose();
    // Libera os recursos usados pelo campo Nota 1.
    _nota1Controller.dispose();
    // Libera os recursos usados pelo campo Nota 2.
    _nota2Controller.dispose();
    // Libera os recursos usados pelo campo de busca.
    _buscaController.dispose();
    super.dispose();
  }

  // Busca os dados no Firestore e atualiza a tabela da interface.
  Future<void> _atualizarLista() async {
    // mounted verifica se a tela ainda existe; evita setState após ela ser fechada.
    if (!mounted) return;
    // setState informa ao Flutter que o estado mudou e a tela deve ser redesenhada.
    setState(() => _carregando = true);

    try {
      // Aguarda a consulta ao banco e recebe a lista de alunos.
      final alunos = await _dbService.listarAlunos();
      if (!mounted) return;
      // Atualiza a lista local e solicita uma nova renderização.
      setState(() => _listaAlunos = alunos);
      // Trata falhas de conexão, permissão ou leitura do banco.
    } catch (e) {
      if (!mounted) return;
      // Exibe uma mensagem temporária na parte inferior da tela.
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Falha ao obter dados: $e')));
      // finally executa mesmo se houver erro; encerra o indicador de carregamento.
    } finally {
      if (mounted) {
        setState(() => _carregando = false);
      }
    }
  }

  // Valida os campos, cria o objeto Aluno e solicita sua gravação.
  Future<void> _cadastrar() async {
    // Ignora um novo clique se já existir uma gravação em andamento.
    if (_salvando) return;

    // Lê o nome digitado e remove espaços no início e no fim.
    final nome = _nomeController.text.trim();
    // Converte a matrícula em inteiro; tryParse retorna null se o texto for inválido.
    final id = int.tryParse(_idController.text.trim());

    // Converte a primeira nota em decimal; replaceAll permite usar vírgula ou ponto.
    final n1 = double.tryParse(
      _nota1Controller.text.trim().replaceAll(',', '.'),
    );
    // Converte a segunda nota em decimal.
    final n2 = double.tryParse(
      _nota2Controller.text.trim().replaceAll(',', '.'),
    );

    // Verifica se as duas notas são números finitos dentro do intervalo de 0 a 10.
    final notasValidas =
        n1 != null &&
        n2 != null &&
        n1.isFinite &&
        n2.isFinite &&
        n1 >= 0 &&
        n1 <= 10 &&
        n2 >= 0 &&
        n2 <= 10;

    // Impede o cadastro se nome, matrícula ou notas não forem válidos.
    if (nome.isEmpty || id == null || id <= 0 || !notasValidas) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Informe nome, matrícula positiva e notas válidas entre 0 e 10.',
          ),
        ),
      );
      return;
    }

    // Atualiza a tela para desabilitar o botão durante a gravação.
    setState(() => _salvando = true);

    try {
      // Cria um objeto Aluno usando os dados validados do formulário.
      final novoAluno = Aluno(
        nome: nome,
        id: id,
        // Registra automaticamente o ano atual do computador.
        anoLetivo: DateTime.now().year,
        nota1: n1,
        nota2: n2,
      );

      // Aguarda a gravação no Firestore antes de limpar o formulário.
      await _dbService.salvarAluno(novoAluno);
      if (!mounted) return;

      // Limpa o campo Nome após o cadastro bem-sucedido.
      _nomeController.clear();
      // Limpa o campo Matrícula.
      _idController.clear();
      // Limpa o campo Nota 1.
      _nota1Controller.clear();
      // Limpa o campo Nota 2.
      _nota2Controller.clear();

      // Atualiza a tabela para incluir o aluno recém-cadastrado.
      await _atualizarLista();
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Aluno gravado com sucesso no Firebase!')),
      );
    } catch (e) {
      if (!mounted) return;
      // Matrícula duplicada (StateError) mostra só a mensagem, sem "Bad state:".
      final mensagem = e is StateError ? e.message : '$e';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não foi possível cadastrar: $mensagem')),
      );
    } finally {
      if (mounted) {
        setState(() => _salvando = false);
      }
    }
  }

  // Melhoria: pede confirmação e exclui o aluno pelo DatabaseService.
  Future<void> _excluir(Aluno aluno) async {
    // Impede duas exclusões ao mesmo tempo.
    if (_excluindo != null) return;

    // showDialog devolve true se o usuário confirmar.
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: const Text('Excluir aluno'),
        content: Text(
          'Excluir ${aluno.nome} (matrícula ${aluno.id})? '
          'O registro será apagado do Firestore.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(contexto, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(contexto, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmou != true || !mounted) return;

    setState(() => _excluindo = aluno.id);
    try {
      await _dbService.excluirAluno(aluno.id);
      // Atualiza a tabela para remover o aluno excluído.
      await _atualizarLista();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('${aluno.nome} foi excluído.')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Não foi possível excluir: $e')));
    } finally {
      if (mounted) setState(() => _excluindo = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Melhoria: lista exibida na tabela após aplicar o termo de busca.
    final alunosExibidos = filtrarAlunos(_listaAlunos, _buscaController.text);

    // Scaffold fornece a estrutura da tela: barra superior e área de conteúdo.
    return Scaffold(
      // Cria a barra superior com o título do aplicativo.
      appBar: AppBar(
        title: const Text('UESB - Cadastro e Consulta de Alunos'),
        centerTitle: true,
      ),
      // Permite rolar a página caso o conteúdo seja maior que a janela.
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Card agrupa os campos do formulário em um painel visual.
            Card(
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Text(
                      'Formulário de Cadastro',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    // TextField cria um campo de entrada de dados.
                    TextField(
                      // Liga o campo ao controlador que armazena a matrícula digitada.
                      controller: _idController,
                      // Solicita ao navegador/teclado uma entrada numérica.
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        // Texto de orientação exibido no campo quando está vazio.
                        labelText: 'Matrícula / ID',
                        // Desenha uma borda ao redor do campo.
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      // Liga o campo ao controlador do nome.
                      controller: _nomeController,
                      // Sugere iniciar cada palavra com letra maiúscula.
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Nome Completo',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            // Liga o campo à variável que lê a primeira nota.
                            controller: _nota1Controller,
                            keyboardType: const TextInputType.numberWithOptions(
                              // Solicita teclado numérico que permita casas decimais.
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Nota 1 (0 a 10)',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            // Liga o campo à variável que lê a segunda nota.
                            controller: _nota2Controller,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Nota 2 (0 a 10)',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Botão que inicia o cadastro; fica desabilitado enquanto salva.
                    ElevatedButton.icon(
                      // null desativa o botão; caso contrário, executa _cadastrar ao clicar.
                      onPressed: _salvando ? null : _cadastrar,
                      // Exibe o ícone de envio para a nuvem.
                      icon: const Icon(Icons.cloud_upload),
                      label: Text(
                        _salvando ? 'Salvando...' : 'Salvar no Firebase',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Flexible(
                  child: Text(
                    'Alunos Registrados no Firestore',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  onPressed: _carregando ? null : _atualizarLista,
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Atualizar tabela',
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Melhoria: painel com o resumo da turma, recalculado a cada build.
            if (!_carregando && _listaAlunos.isNotEmpty)
              _PainelEstatisticas(
                estatisticas: EstatisticasTurma.calcular(_listaAlunos),
              ),
            const SizedBox(height: 8),
            // Melhoria: busca por nome ou matrícula, sem nova consulta ao banco.
            if (_listaAlunos.isNotEmpty)
              TextField(
                controller: _buscaController,
                // Redesenha a tela a cada letra para atualizar o filtro.
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'Buscar por nome ou matrícula',
                  prefixIcon: const Icon(Icons.search),
                  border: const OutlineInputBorder(),
                  // Botão para limpar a busca, exibido só quando há texto.
                  suffixIcon: _buscaController.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Limpar busca',
                          icon: const Icon(Icons.clear),
                          onPressed: () =>
                              setState(() => _buscaController.clear()),
                        ),
                ),
              ),
            const SizedBox(height: 8),
            // Mostra um indicador enquanto o aplicativo consulta o banco.
            if (_carregando)
              const Center(child: CircularProgressIndicator())
            // Se a consulta terminou e não há alunos, apresenta uma mensagem.
            else if (_listaAlunos.isEmpty)
              const Center(
                child: Text('Nenhum aluno registrado no banco de dados.'),
              )
            // Melhoria: há alunos, mas nenhum corresponde à busca.
            else if (alunosExibidos.isEmpty)
              Center(
                child: Text(
                  'Nenhum aluno encontrado para "${_buscaController.text}".',
                ),
              )
            else
              // Permite rolar horizontalmente a tabela em telas estreitas.
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                // DataTable apresenta os registros em linhas e colunas.
                child: DataTable(
                  // Define os títulos das colunas da tabela.
                  columns: const [
                    // Primeira coluna: identificador do aluno.
                    DataColumn(label: Text('Matrícula')),
                    // Segunda coluna: nome do aluno.
                    DataColumn(label: Text('Nome')),
                    // Terceira coluna: primeira nota.
                    DataColumn(label: Text('Nota 1')),
                    // Quarta coluna: segunda nota.
                    DataColumn(label: Text('Nota 2')),
                    // Quinta coluna: média calculada.
                    DataColumn(label: Text('Média Final')),
                    // Sexta coluna (melhoria): situação calculada pela classe Aluno.
                    DataColumn(label: Text('Situação')),
                    // Sétima coluna (melhoria): ações sobre o registro.
                    DataColumn(label: Text('Ações')),
                  ],
                  // Cria uma linha da tabela para cada aluno da lista.
                  rows: alunosExibidos.map((aluno) {
                    return DataRow(
                      cells: [
                        DataCell(Text(aluno.id.toString())),
                        DataCell(Text(aluno.nome)),
                        DataCell(Text(aluno.nota1.toStringAsFixed(1))),
                        DataCell(Text(aluno.nota2.toStringAsFixed(1))),
                        DataCell(
                          Text(
                            aluno.media.toStringAsFixed(1),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              // A regra de aprovação fica na classe Aluno.
                              color: aluno.aprovado ? Colors.green : Colors.red,
                            ),
                          ),
                        ),
                        DataCell(
                          // Row em vez de Chip: o Chip era cortado pela altura
                          // padrão da linha da DataTable.
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                aluno.aprovado
                                    ? Icons.check_circle
                                    : Icons.cancel,
                                color: aluno.aprovado
                                    ? Colors.green
                                    : Colors.red,
                                size: 18,
                              ),
                              const SizedBox(width: 6),
                              Text(aluno.situacao),
                            ],
                          ),
                        ),
                        DataCell(
                          // Mostra progresso na linha que está sendo excluída.
                          _excluindo == aluno.id
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : IconButton(
                                  tooltip: 'Excluir aluno',
                                  icon: const Icon(Icons.delete_outline),
                                  color: Colors.red,
                                  onPressed: _excluindo == null
                                      ? () => _excluir(aluno)
                                      : null,
                                ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// Melhoria: widget sem estado que apresenta as estatísticas da turma.
// Recebe os dados prontos; não acessa o banco nem altera estado.
class _PainelEstatisticas extends StatelessWidget {
  const _PainelEstatisticas({required this.estatisticas});

  final EstatisticasTurma estatisticas;

  @override
  Widget build(BuildContext context) {
    // Wrap quebra os itens em várias linhas quando a janela é estreita.
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        Chip(
          avatar: const Icon(Icons.groups, size: 18),
          label: Text('Alunos: ${estatisticas.total}'),
        ),
        Chip(
          avatar: const Icon(Icons.calculate, size: 18),
          label: Text(
            'Média da turma: ${estatisticas.mediaTurma.toStringAsFixed(1)}',
          ),
        ),
        Chip(
          avatar: const Icon(Icons.check_circle, color: Colors.green, size: 18),
          label: Text(
            'Aprovados: ${estatisticas.aprovados} '
            '(${estatisticas.percentualAprovacao.toStringAsFixed(0)}%)',
          ),
        ),
        Chip(
          avatar: const Icon(Icons.cancel, color: Colors.red, size: 18),
          label: Text('Reprovados: ${estatisticas.reprovados}'),
        ),
      ],
    );
  }
}
