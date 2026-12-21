# App Acadêmico UESB — Cadastro e Consulta de Alunos e Notas

Aplicação **Flutter Web** integrada ao **Google Firebase Cloud Firestore**, desenvolvida no roteiro prático da disciplina
**Desenvolvimento Mobile II** (ADS — UESB/UAB, 2026.2).

- **Dupla:** Thiago Ferreira Prates Neves (polo Brumado) e Marcelo Rian Bomfim Silva (polo Itapetinga)
- **Branch de entrega:** `semana2`
- **Projeto Firebase:** `flutterapp-uesb` (Cloud Firestore `(default)`, coleção `alunos`)

## Estrutura (conforme o roteiro)

```
lib/
  firebase_options.dart          # gerado por: flutterfire configure --project=flutterapp-uesb --platforms=web
  main.dart                      # 5.3 Interface gráfica (Material 3, DataTable)
  models/aluno.dart              # 5.1 POO: classe abstrata Pessoa, mixin Ano, classe Aluno
  models/turma.dart              # Estatísticas e busca da turma (melhoria além do roteiro)
  services/database_service.dart # 5.2 Acesso a dados (Singleton, transação contra matrícula duplicada)
  demo/demo_servico.dart         # Marco 2.2: demonstração executável do DatabaseService
test/
  aluno_test.dart                # 5.4 Testes de unidade da classe Aluno
  demo_marco21_test.dart         # Marco 2.1: demonstração da classe Aluno
  melhorias_test.dart            # Testes da situação, das estatísticas e da busca
firestore.rules                  # 4.2 Regras da coleção alunos (uso didático)
```

## Como executar (Windows)

```powershell
git clone -b semana2 https://github.com/thiagopratesnet/FlutterApp.git
cd FlutterApp
flutter pub get
flutter test
flutter run -d chrome
```

## Demonstração da camada de dados (Marco 2.2)

```powershell
flutter run -d chrome -t lib/demo/demo_servico.dart
```

O ponto de entrada `lib/demo/demo_servico.dart` cria um aluno fictício (matrícula 2201), chama `salvarAluno()`,
consulta com `listarAlunos()`, confirma que o aluno está na lista e tenta repetir a matrícula, que deve ser recusada.
O resultado aparece na tela e no terminal, e o documento fica em `alunos/2201` para conferência no Firebase Console.

## Marcos

| Marco | Conteúdo | Arquivos principais |
|---|---|---|
| 1 | Ambiente, GitHub e Firebase | `pubspec.yaml`, `firebase.json`, `firestore.rules`, `lib/firebase_options.dart` |
| 2.1 | Modelagem com POO | `lib/models/aluno.dart`, `test/demo_marco21_test.dart` |
| 2.2 | Camada de acesso a dados | `lib/services/database_service.dart`, `lib/demo/demo_servico.dart` |
| 2.3 | Interface gráfica | `lib/main.dart` |
| 2.4 | Testes automatizados | `test/` |

## Observações

`lib/firebase_options.dart` e `pubspec.lock` são versionados de propósito (roteiro, item 4.4).

> **Segurança:** a regra `allow read, write: if true` da coleção `alunos` é apenas para esta atividade didática.
> Não cadastre dados reais.
