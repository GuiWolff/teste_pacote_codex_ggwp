# Atualização incremental da estrutura Codex

Execute a atualização diretamente no projeto atual. Não apenas descreva os
comandos.

## Objetivo

Buscar a revisão mais recente da branch `dart_run`, alocar somente arquivos que
ainda não existem no projeto e converter esses novos artefatos para a identidade,
a arquitetura e as convenções locais.

## Garantias obrigatórias

- Preservar todo arquivo que já existia antes da atualização, mesmo quando o
  pacote contiver uma versão diferente.
- Não usar `--force` e não substituir customizações locais.
- Comparar o inventário atual com `.codex/pacote-manifest.json`, sem tratar como
  novidade um arquivo antigo apenas porque foi renomeado ou não adotado localmente.
- Limitar a conversão aos caminhos listados em `criados` no relatório da
  atualização e às menores referências necessárias para ativá-los.
- Não migrar, renomear ou refatorar código preexistente fora desse recorte.
- Não executar `git add`, commit, push, reset ou checkout.

## Etapa 1 — Preparar e atualizar o pacote

1. Leia integralmente `AGENTS.md`, `.codex/rules/RULE.md` e
   `.codex/modelos-tarefas.json`.
2. Confirme que o `pubspec.yaml` declara `flutter_codex_ggwp_init` como
   dependência Git com `ref: dart_run`.
3. Se a dependência estiver ausente, adicione-a como `dev_dependency` apontando
   para `https://github.com/GuiWolff/flutter_codex_ggwp.git`, branch `dart_run`.
4. Garanta que `.gitignore` contenha `.codex/temporarios/`, sem remover regras
   existentes, para que o relatório operacional não seja versionado.
5. Execute:

```bash
flutter pub upgrade flutter_codex_ggwp_init
dart run flutter_codex_ggwp_init --atualizar
```

Se o projeto não for Flutter, use `dart pub upgrade` somente quando o template
instalado for compatível com a stack detectada. Não prossiga após falha de
resolução de dependências.

## Etapa 2 — Ler o recorte criado

Leia `.codex/temporarios/ultima-atualizacao.json` e trate seus campos assim:

- `baseline_inicializada`: indica que esta foi a primeira atualização rastreada
  e que o manifesto atual foi adotado como linha de base;
- `criados`: único conjunto de novos arquivos autorizado para conversão;
- `existentes_preservados`: arquivos locais que não podem ser sobrescritos;
- `inalterados`: arquivos idênticos que não precisam de edição.

Se `baseline_inicializada` for `true`, informe que a linha de base foi registrada.
Se `criados` também estiver vazio, encerre sem editar arquivos. Nas execuções
seguintes, somente caminhos ausentes no manifesto anterior poderão entrar em
`criados`.

## Etapa 3 — Converter somente os novos artefatos

1. Inspecione o `pubspec.yaml`, os caminhos próximos e as regras locais antes de
   editar cada arquivo novo.
2. Substitua identidade, nome humano, slug, imports `package:`, exemplos de
   domínio e caminhos herdados somente nos arquivos criados.
3. Para nova skill, leia a skill global `skill-creator`, valide frontmatter,
   pasta, `agents/openai.yaml` e referências; renomeie o diretório novo quando o
   prefixo de origem não representar o projeto atual.
4. Atualize arquivos preexistentes somente quando estritamente necessário para:
   - adicionar em `AGENTS.md` o gatilho de uma skill nova;
   - corrigir uma referência cruzada que permita carregar o artefato novo;
   - declarar dependência realmente importada por código novo.
5. Antes de qualquer edição preexistente, confirme que ela é aditiva e não
   altera ou remove uma regra, API ou comportamento local.
6. Para novo código em `lib/` ou `test/`, adapte imports ao `name` real do
   pacote, compare implementações equivalentes e não crie consumidor artificial.

## Etapa 4 — Validar

- Pesquise referências acidentais a `Painel Admin`, `painel_admin`,
  `painel-admin`, `EVoltBR` e `package:painel_admin` nos arquivos criados.
- Rode `quick_validate.py` para cada skill nova ou renomeada.
- Rode `dart format` somente nos arquivos Dart criados ou ajustados.
- Rode `git diff --check`.
- Se houver novo código Flutter, rode `flutter analyze` e os testes relacionados;
  rode `flutter test` quando o recorte for amplo.
- Confirme no diff que nenhum caminho de `existentes_preservados` foi
  sobrescrito pela alocação.
- Confirme que `.codex/pacote-manifest.json` contém o inventário da nova versão.

## Relatório final

Informe:

- revisão e versão do pacote obtidas;
- arquivos novos alocados;
- arquivos existentes preservados;
- conversões e renomeações aplicadas;
- referências preexistentes alteradas e a necessidade objetiva de cada uma;
- dependências adicionadas;
- validações executadas e bloqueios.
