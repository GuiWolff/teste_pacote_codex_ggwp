---
name: codex-ggwp-estado-flutter
description: Orientação local para criar, alterar ou revisar estado Flutter no projeto teste_pacote_codex_ggwp. Use em tarefas com StatefulWidget, setState, ValueNotifier, ChangeNotifier, reconstruções, estado compartilhado ou escolha de biblioteca de gerenciamento de estado.
---

# Codex GGWP Estado Flutter

## Estado atual

O projeto usa apenas `StatefulWidget` e `setState` em `lib/main.dart`. Não há `Rx`, `Obx`, Provider, Riverpod, Bloc, GetX ou infraestrutura em `lib/core/observable/`.

## Fluxo

1. Ler `.codex/rules/RULE.md`, a skill Flutter geral e o código próximo.
2. Identificar alcance, dono e tempo de vida do estado.
3. Manter `setState` para estado local e efêmero quando ele resolver o fluxo com clareza.
4. Usar APIs do SDK, como `ValueNotifier` ou `ChangeNotifier`, somente quando reduzirem acoplamento ou permitirem teste mais direto.
5. Não adicionar pacote de estado nem criar infraestrutura reativa genérica sem tarefa explícita, justificativa e atualização autorizada de dependências.
6. Cobrir o comportamento observável alterado com teste.

## Regras

- Não colocar regra de negócio extensa dentro de `build`.
- Limitar reconstruções ao menor subtree útil sem fragmentar widgets prematuramente.
- Validar `mounted` antes de `setState` ou uso de `context` após operação assíncrona.
- Não chamar `setState` depois de `dispose`.
- Definir claramente quem cria e descarta notifiers, controllers e listeners.
- Para recursos assíncronos ou descartáveis, carregar `.codex/skills/codex-ggwp-ciclo-vida-flutter/SKILL.md`.
- Se uma futura tarefa escolher uma biblioteca de estado, basear a decisão nos requisitos reais, registrar a migração e adaptar esta skill depois que a implementação existir.

## Arquitetura-alvo

Estado específico de feature deve permanecer próximo da apresentação, preferencialmente em `lib/features/[feature]/presentation/viewmodels/` quando houver uma ViewModel concreta. `lib/core/observable/` é apenas um destino reservado da arquitetura-alvo e não deve ser criado até existir infraestrutura genérica comprovada.

## Validação

- Rodar `dart format` nos arquivos Dart alterados.
- Rodar `flutter analyze` e testes específicos para mudanças em estado.
- Cobrir descarte, resultados tardios e corridas quando aplicável.
