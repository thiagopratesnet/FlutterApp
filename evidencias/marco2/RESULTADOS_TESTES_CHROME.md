# Testes no navegador — Marco 2.2, 2.3 e melhorias

- **Data:** 14/12/2026, madrugada (horário de Brasília); documento 1001 criado em 2026-12-14T04:32:36Z.
- **Autor do trabalho:** Thiago Ferreira Prates Neves (matrícula 202511865).
- **Projeto Firebase:** `flutterapp-uesb`, Cloud Firestore `(default)`, coleção `alunos` (regras abertas do roteiro, só dados fictícios).
- **Como foi executado:** `flutter build web` servido em `http://127.0.0.1:8765/` e aberto num navegador Chromium. Mesmo app de `flutter run -d chrome`.
- **Antes dos testes:** a coleção `alunos` estava vazia.

| # | Teste (roteiro 5.3 / Marcos de Entrega) | Ação | Resultado | Evidência |
|---|---|---|---|---|
| 1 | Cadastro | 1001, "Estudante UESB", 8,5 e 7,5 | "Aluno gravado com sucesso no Firebase!" | `23_01`, `23_02` |
| 2 | Consulta | Tabela após gravar | 1001 aparece na DataTable | `23_02` |
| 3 | Cálculo | Média de 8,5 e 7,5 | 8,0 em verde, situação Aprovado | `23_02` |
| 4 | Persistência | Recarregar a página | 1001 e 1002 continuam na tabela | `23_05` |
| 5 | Duplicidade (2.2) | 1001 de novo | Recusado: "Já existe um aluno com essa matrícula." | `22_06` |
| 6 | Validação | Nota 2 = 11 | Recusado: "Informe nome, matrícula positiva e notas válidas entre 0 e 10." | `23_03` |
| M1 | Situação | 1002 "João da Silva", 5 e 4 | Média 4,5 em vermelho, Reprovado | `23_04` |
| M2 | Estatísticas | Com 1001 e 1002 | Alunos 2, média 6,3 (6,25), aprovados 1 (50%), reprovados 1 | `23_04` |
| M3 | Busca | "joao", "100", "Pedro" | João; 1001 e 1002; "Nenhum aluno encontrado" | `m3_07` a `m3_09` |
| M4 | Exclusão | Lixeira no 1002, Cancelar e depois Excluir | Cancelar manteve; Excluir removeu e mostrou "João da Silva foi excluído." | `m4_10`, `m4_11` |

## Conferência independente do Firestore (API REST, após os testes)

`GET https://firestore.googleapis.com/v1/projects/flutterapp-uesb/databases/(default)/documents/alunos`

```
1001 {nome: Estudante UESB, id: 1001, ano: 2026, nota1: 8.5, nota2: 7.5, media: 8}
total: 1
```

O 1002 foi realmente apagado. O 1001 ficou no banco para a conferência no Firebase Console (item 7.1 do roteiro).

Observação: no Flutter Web, os números inteiros em `double` (8.0, 2026) são gravados como inteiros pelo JavaScript; `Aluno.fromMap` lê com `num`, então a leitura funciona.

## Defeitos encontrados nos testes e corrigidos

1. **Duplicidade na web (código do roteiro):** o `StateError` lançado dentro de `runTransaction` voltava embrulhado pelo JavaScript ("Exception: Falha ao gravar… Error: Dart exception: Bad state: …"), e `if (e is StateError) rethrow` não funcionava. Corrigido: a transação só marca a duplicidade e o `StateError` é lançado fora dela. A tela mostra só a mensagem. Evidência após a correção: `22_06`.
2. **Coluna Situação cortada:** o `Chip` não cabia na altura da linha da `DataTable`; trocado por ícone + texto.
3. **Título da aba "flutter_app":** sobra do projeto inicial em `web/index.html` e `web/manifest.json`; trocado por "UESB Acadêmico".

## Falta (feito pelo próprio Thiago)

- Captura do documento 1001 no Firebase Console (`flutterapp-uesb` → Firestore → `alunos`).
- Teste de Hot Reload (item 6.3) com `flutter run -d chrome` no VS Code.
- Teste do 2.4 com uma regra quebrada de propósito e restaurada.
