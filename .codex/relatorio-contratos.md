# Relatório de contratos de tela

Data da análise: 2026-07-23

## Estado atual

- Não existem arquivos `*-contrato.md` no projeto.
- A aplicação possui somente `lib/main.dart`, ainda no formato do contador gerado pelo template Flutter.
- A única tela é composta por `MyApp` e `MyHomePage`; não há `lib/features/`, pages separadas, dialogs ou ViewModels.
- O teste atual é `test/widget_test.dart` e cobre apenas o incremento do contador.

## Arquitetura-alvo

Foi escolhida a estratégia `preservar-arquitetura-codex`. Futuras tarefas podem migrar o código gradualmente para `lib/core/` e `lib/features/`, mas este relatório não afirma que essa estrutura já exista.

Quando uma tarefa futura criar ou separar uma Page/View/Tela com comportamento público relevante, avalie criar `[nome-da-tela]-contrato.md` ao lado do arquivo Dart. Para mudanças sem impacto em UI, registre explicitamente que não há contrato a criar ou atualizar.

## Critérios para contratos futuros

Um contrato deve registrar, conforme aplicável:

- objetivo e comportamento observável da tela;
- estados visuais, dados necessários e ações disponíveis;
- navegação, callbacks, permissões e mensagens funcionais;
- widgets principais e responsável pelo estado;
- invariantes que refatorações devem preservar;
- testes que verificam o contrato público.

Não crie contratos para widgets puramente internos sem comportamento público próprio.

## Validação realizada

- Busca por `*-contrato.md`: nenhuma ocorrência.
- Conferência de `lib/` e `test/`: somente `lib/main.dart` e `test/widget_test.dart`.
- Nenhum código ou teste foi alterado durante esta inicialização.
