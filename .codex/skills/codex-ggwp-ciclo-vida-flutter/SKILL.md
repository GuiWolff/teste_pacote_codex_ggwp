---
name: codex-ggwp-ciclo-vida-flutter
description: Checklist de ciclo de vida para tarefas Dart/Flutter no teste_pacote_codex_ggwp. Use com dispose(), Future, Stream, Timer, Completer, callbacks pós-frame, listeners, controllers, FocusNode, notifiers, resultado tardio, mounted, cancelamento ou testes de descarte.
---

# Codex GGWP Ciclo de Vida Flutter

## Fluxo

1. Ler `.codex/rules/RULE.md` e `.codex/skills/codex-ggwp-flutter-dev/SKILL.md`.
2. Inventariar recursos criados, recebidos ou mantidos pela mudança.
3. Definir o dono de cada recurso e quem não deve descartá-lo.
4. Implementar cancelamento, descarte, remoção de listener ou invalidação no ponto correto.
5. Proteger continuações assíncronas contra resultado tardio.
6. Adicionar testes quando houver risco observável.

## Inventário mínimo

Verificar `Future`, `Completer`, `StreamSubscription`, `StreamController`, `Timer`, callbacks pós-frame, notifiers, ViewModels, `TextEditingController`, `ScrollController`, `AnimationController`, `FocusNode` e listeners manuais.

Para cada recurso, registrar criação, dono, encerramento, possível atualização tardia e cobertura de teste.

## Regras

- O objeto que cria um recurso normalmente é responsável por encerrá-lo.
- Não descartar instância injetada ou compartilhada sem contrato explícito de propriedade.
- Cancelar subscriptions e timers; remover listeners antes de descartar observador ou observado.
- Descartar controllers, focus nodes, animation controllers e notifiers pertencentes ao objeto atual.
- Tratar `Future` já iniciada como não cancelável quando a API não oferecer cancelamento real; invalidar seu resultado por versão, token, flag de descarte ou mecanismo equivalente.
- Em `StatefulWidget`, validar `mounted` antes de usar `context` ou chamar `setState` após `await`.
- Impedir emissão ou notificação depois de `dispose`.

## Testes

Priorizar cenários de resposta tardia ignorada, cancelamento no descarte, timer substituído, operação nova vencendo uma corrida e ausência de atualização de UI após descarte. Usar fakes determinísticos, `Completer`, `StreamController` ou tempo controlado quando necessário.

## Entregável

No resumo da tarefa, registrar recursos revisados, donos, descarte/cancelamento/invalidação, proteção contra resultado tardio, testes e riscos residuais. Quando não houver recurso com ciclo de vida próprio, justificar em uma frase.
