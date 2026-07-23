---
name: codex-ggwp-layout
description: Regras de layout para widgets, pages, dialogs e componentes Flutter do projeto teste_pacote_codex_ggwp. Use ao criar, alterar, revisar ou auditar composição, espaçamento, responsividade, tema, acessibilidade visual ou comportamento de layout.
---

# Codex GGWP Layout

## Fluxo

1. Usar esta skill junto de `.codex/skills/codex-ggwp-flutter-dev/SKILL.md`.
2. Ler o widget atual e testes relacionados antes de alterar sua composição.
3. Procurar componentes equivalentes existentes; atualmente o projeto usa apenas widgets Material padrão.
4. Preservar comportamento, callbacks, foco, labels e navegação.
5. Verificar larguras pequenas e estados de texto maiores quando o componente puder variar.

## Tema e aparência

- Seguir `Theme.of(context).colorScheme` e `textTheme`.
- Ler `references/tema.md` da skill Flutter para mudanças de tema ou cores.
- Não importar classes como `Cores`, wrappers de dialog ou botões compartilhados que não existam.
- Evitar hexadecimais e estilos repetidos quando o tema já fornecer valor adequado.

## Composição

- Fazer a menor mudança que resolva o pedido.
- Usar `Flexible`, `Expanded`, `Wrap`, constraints ou rolagem quando o conteúdo puder ultrapassar o espaço disponível.
- Usar builders para coleções que podem crescer.
- Evitar aninhamento visual e abstrações sem ganho concreto.
- Manter widgets específicos em sua feature futura; extrair para `lib/core/widgets/` somente componentes genéricos com reutilização comprovada.
- Não criar `lib/widgets/` como alternativa à arquitetura-alvo.

## Dialogs e contratos

- Usar `AlertDialog` ou outro componente Material adequado enquanto não houver wrapper compartilhado local.
- Preservar retorno do modal, `Navigator.pop`, validação, foco e ações.
- Criar ou atualizar contrato somente quando Page/View/Tela ou dialog tiver comportamento público relevante.

## Validação

- Rodar `dart format`, `flutter analyze` e testes específicos para código alterado.
- Em mudança visual relevante, verificar overflow e comportamento nos tamanhos suportados pela tarefa.
