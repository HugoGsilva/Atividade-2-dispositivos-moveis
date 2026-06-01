# Planejamento — financial_tracker

Três frentes solicitadas: **(1) edição de transações**, **(2) novas funcionalidades**
(categorias, busca por texto, tema claro/escuro, resumo mensal) e **(3) redesign visual
ousado**. Persistência permanece **em memória** (`TransactionFakeServiceImpl`) — edição e
categorias não sobrevivem ao fechar o app, conforme escopo acordado. Testes de unidade
(use cases + comandos do controller) acompanham cada fase.

## Decisões técnicas
- `updateData` no fake repo será **determinístico** (sem a falha aleatória que o `addData`
  simula), para a edição ser confiável e testável.
- Categorias alteram `TransactionEntity` (e toda a serialização), então entram **antes** do
  redesign, para a nova UI já contemplar categoria.
- Edição mantém o `type` da transação (o sheet abre por tipo). Trocar income↔expense fica
  como melhoria futura.
- O arquivo com espaço no nome (`get_all_ transactions_use_case_impl.dart`) não será renomeado.

## Fase 0 — Preparação
- Baseline git; `.codex_flutter_*` no `.gitignore`.
- Criar `test/` espelhando `lib/`.
- Dependências: `google_fonts` (tipografia) e `flutter_animate` (animações).
- Rodar gate `flutter-dev` (analyze/format/test) e registrar baseline.

## Fase 1 — Edição (requisito central) + testes
Fatia vertical em todas as camadas:
- **Storage:** `updateTransacion` no contrato + `TransactionFakeServiceImpl`; implementar
  `updateData` no `helper/transaction_fake_repository.dart` (busca por id, substitui,
  `RecordNotFound` se não achar).
- **Repository:** `updateTransacion` no contrato + impl.
- **Use case:** novo `update_transaction_use_case_impl.dart`; registrar em
  `dependencies.dart`; adicionar ao `TransactionFacadeUseCases`.
- **Controller:** `Command1 updateTransaction` + `_updateTransaction` (substitui na lista por id).
- **UI:** `TransactionForm` aceita `TransactionEntity? initial` (pré-preenche, usa `copyWith`
  para manter id, troca comando e label); `TransactionSheet.show` ganha modo edição;
  `TransactionCardSheets` ganha gatilho de editar; `home_screen` abre o sheet em edição.
- **Testes:** use case de update + comando do controller.

## Fase 2 — Categorias + testes
- Campo `category` (enum `TransactionCategory`, rótulos pt-BR + ícone) em `TransactionEntity`
  (`copyWith`/`toMap`/`fromMap`/`==`/`hashCode`) e no `transaction_fake_factory.dart`.
- Dropdown no form; ícone por categoria na lista; filtro por categoria no controller.
- Teste de serialização da entity com categoria.

## Fase 3 — Busca por texto + tema claro/escuro
- **Busca:** `Signal<String> _searchQuery`; computeds filtram por título + categoria; campo de busca na UI.
- **Tema:** `ThemeController`/signal com `themeMode` no DI; `main.dart` usa
  `MaterialApp(theme, darkTheme, themeMode)`; botão de alternância na AppBar.

## Fase 4 — Resumo mensal / gráfico
- Evoluir `summary_chart.dart` (fl_chart): agrupar por mês (receita × despesa × saldo);
  computeds de agregação mensal no controller.

## Fase 5 — Redesign ousado
- Design system com `google_fonts`; header com gradiente e saldo; cards animados
  (`flutter_animate`); itens de lista redesenhados; transições + `Hero` para o sheet de
  edição; estados vazios ilustrados; loading/shimmer; dark mode polido. Pass por
  `home_screen`, `summary_*`, `transaction_*`.

## Fase 6 — Fechamento
- `analyze` limpo para o código novo, `dart format`, `flutter test` verde, `flutter build windows`.
- Atualizar skills `financial-tracker-architecture` e `-ui` com os novos padrões.

## Riscos
- Falha aleatória do `addData` afeta a UX de salvar (não será alterada para adição).
- Sem persistência: dados resetam ao reabrir.
- Alterar a entity (categoria) invalida dados serializados antigos — sem impacto por ser em memória.
