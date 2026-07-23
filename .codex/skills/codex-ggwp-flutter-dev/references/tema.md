# Tema, cores e mensagens

Use esta referência para mudanças em tema, cores, tipografia, superfícies, contraste ou mensagens visuais.

## Estado comprovado

`lib/main.dart` configura um `MaterialApp` com `ThemeData` e um `ColorScheme.fromSeed` baseado em `Colors.deepPurple`. Não existem classes próprias de cores, tema escuro, tokens semânticos ou componentes compartilhados de dialog.

Confirme o código atual antes de alterar essa configuração.

## Uso nos widgets

```dart
final colorScheme = Theme.of(context).colorScheme;
final textTheme = Theme.of(context).textTheme;
```

- Usar `colorScheme` para superfícies, contraste, estados Material e cores semânticas disponíveis.
- Usar `textTheme` como base e aplicar apenas variações necessárias com `copyWith`.
- Evitar repetir hexadecimais ou estilos completos em vários widgets.
- Manter cores locais quando forem estritamente ilustrativas e não representarem um token compartilhado.

## Evolução do tema

- Alterar a semente ou a identidade visual somente quando a tarefa solicitar mudança visual do produto.
- Criar tokens ou abstração própria apenas depois de identificar repetição e consumidores reais.
- Se a tarefa introduzir modo escuro, definir o contrato no `MaterialApp` e cobrir contraste e comportamento com testes adequados.
- Não importar `Cores`, `TemaApp`, `TemaService` ou qualquer classe herdada que não exista neste projeto.

## Dialogs e mensagens

- Usar componentes Material existentes, como `AlertDialog`, enquanto não houver wrapper compartilhado comprovado.
- Preservar retorno do modal, labels, callbacks, foco, validação e fechamento ao refatorar dialogs.
- Usar `ScaffoldMessenger.of(context).showSnackBar` quando `SnackBar` atender ao contrato; não criar mecanismo paralelo sem necessidade real.
