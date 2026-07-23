# RULE — Regras obrigatórias do projeto

Use este arquivo antes de alterar código, revisar implementação, gerar prompts de tarefa ou orientar outro agente neste projeto.

## Estado atual e arquitetura-alvo

- O estado atual é o template Flutter em `lib/main.dart`, com `StatefulWidget`, `setState` e um teste em `test/widget_test.dart`.
- A arquitetura-alvo usa `lib/core/` para infraestrutura compartilhada e `lib/features/` para código de domínio; sua adoção deve ocorrer apenas em tarefas futuras explícitas e incrementais.
- Não descreva arquivos, componentes, APIs ou dependências da arquitetura-alvo como existentes antes de confirmá-los no projeto.
- Preserve o comportamento legado até que uma tarefa específica autorize sua migração.

## Código e segurança

- Preserve padrões e alterações existentes e faça mudanças pequenas e localizadas.
- Não altere APIs públicas nem remova código legado sem necessidade confirmada pelo pedido.
- Antes de criar artefato reutilizável, procure implementação equivalente e consumidores reais.
- Não invente componentes compartilhados, bibliotecas de estado, injeção, rotas, HTTP ou serialização ausentes do `pubspec.yaml` e do código ativo.
- Use o nome de pacote `teste_pacote_codex_ggwp` em imports absolutos, somente quando o arquivo de destino existir.
- Não execute `git add`, commit, push, reset ou checkout automaticamente. Esta pasta pode não estar inicializada como repositório Git.

## Validação

- Para arquivos Dart alterados, rode `dart format` somente nesses arquivos.
- Para mudanças em `lib/`, rode `flutter analyze` e os testes específicos relacionados; rode `flutter test` para mudanças amplas ou de risco relevante, quando viável.
- Para mudanças apenas em `AGENTS.md` ou `.codex/`, execute as validações documentais e das skills aplicáveis, sem exigir `flutter analyze` ou testes do produto.
- Informe qualquer validação não executada e o motivo objetivo.
