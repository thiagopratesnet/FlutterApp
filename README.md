# App Acadêmico UESB — Cadastro e Consulta de Alunos e Notas

Aplicação **Flutter Web** integrada ao **Google Firebase Cloud Firestore**, desenvolvida no roteiro prático da disciplina
**Desenvolvimento Mobile II** (ADS — UESB/UAB, 2026.2).

- **Autor:** Thiago Ferreira Prates Neves — matrícula 202511865 (atividade realizada individualmente)
- **Branch de entrega:** `semana2`
- **Projeto Firebase:** `flutterapp-uesb` (Cloud Firestore `(default)`, coleção `alunos`)

## Estrutura (conforme o roteiro)

```
lib/
  firebase_options.dart          # gerado por: flutterfire configure --project=flutterapp-uesb --platforms=web
  main.dart                      # 5.3 Interface gráfica (Material 3, DataTable)
  models/aluno.dart              # 5.1 POO: classe abstrata Pessoa, mixin Ano, classe Aluno
  services/database_service.dart # 5.2 Acesso a dados (Singleton, transação contra matrícula duplicada)
test/
  aluno_test.dart                # 5.4 Testes de unidade da classe Aluno
firestore.rules                  # 4.2 Regras da coleção alunos (uso didático)
```

## Como executar (Windows)

```powershell
git clone -b semana2 https://github.com/thiagocloudnet/FlutterApp.git
cd FlutterApp
flutter pub get
flutter test
flutter run -d chrome
```

`lib/firebase_options.dart` e `pubspec.lock` são versionados de propósito (roteiro, item 4.4).

> **Segurança:** a regra `allow read, write: if true` da coleção `alunos` é apenas para esta atividade didática.
> Não cadastre dados reais.
