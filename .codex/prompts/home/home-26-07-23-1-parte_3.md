# Contexto

Você é um desenvolvedor sênior em Dart/Flutter. Este é o slice 3/4 de `.codex/prompts/home/home-26-07-23-1.md`.

## Perfil de execução

- `perfil_modelo: execucao_padrao`
- Justificativa: implementar duas telas Material e seus testes sobre models/ViewModels já definidos.

## Fontes de verdade

- `AGENTS.md`
- `.codex/rules/RULE.md`
- `.codex/modelos-tarefas.json`
- `.codex/skills/codex-ggwp-flutter-dev/SKILL.md`
- `.codex/skills/codex-ggwp-estado-flutter/SKILL.md`
- `.codex/skills/codex-ggwp-ciclo-vida-flutter/SKILL.md`
- `.codex/skills/codex-ggwp-layout/SKILL.md`
- `.codex/skills/codex-ggwp-flutter-dev/references/tema.md`
- `.codex/prompts/home/home-26-07-23-1-analise.md`
- `.codex/prompts/home/home-26-07-23-1.md`
- `.codex/prompts/home/home-26-07-23-1-parte_2-resumo.md`

## Continuidade

- Ler os resumos dos slices 1 e 2. Parar se contratos de repositories/ViewModels ou testes planejados estiverem ausentes.

## Objetivo

Criar uma Home responsiva e bonita, o formulário completo de endereço, os contratos de tela e widget tests isolados.

## Arquitetura e arquivos

- Criar `lib/features/home/presentation/pages/home_page.dart`.
- Criar `lib/features/home/presentation/pages/home_page-contrato.md`.
- Criar `lib/features/home/presentation/pages/endereco_form_page.dart`.
- Criar `lib/features/home/presentation/pages/endereco_form_page-contrato.md`.
- Criar `lib/features/home/presentation/widgets/endereco_card.dart` somente se reduzir a composição da Home; mantê-lo específico da feature.
- Criar widget tests em `test/features/home/presentation/pages/`.
- Não alterar `lib/main.dart` nem remover o contador ainda.

## HomePage

- Receber dependências por construtor e criar/descartar `HomeViewModel` conforme propriedade clara.
- Carregar o storage no ciclo inicial sem chamar async em `build`.
- Estados: carregando; erro com ação de tentar novamente; vazio com texto explicativo e botão `Novo endereço`; salvo com card e botão `Editar endereço`.
- O card deve usar `Theme.of(context).colorScheme`/`textTheme`, espaçamento consistente, ícone semântico e strings detalhadas.
- Exibir logradouro/número, complemento quando não vazio, bairro, cidade/UF e CEP formatado sem vírgulas ou separadores órfãos.
- Navegar ao formulário e, ao receber um `Endereco`, aguardar `salvar`; verificar `mounted` antes de mensagens/navegação pós-`await`.

## EnderecoFormPage

- Criar e descartar `GlobalKey<FormState>`, `EnderecoFormViewModel` e controllers de CEP, logradouro, número, complemento, bairro, cidade e UF.
- Todos os campos de endereço devem ser `TextFormField` com labels, tipos de teclado, ações de teclado e validações adequadas.
- CEP: `FilteringTextInputFormatter.digitsOnly`, limite de oito, `onChanged` ligado à ViewModel.
- Quando a ViewModel devolver a resposta vigente, atribuir aos controllers de CEP, logradouro, complemento, bairro, cidade e UF mesmo quando o valor for `''`; isso deve limpar valor anterior.
- Nunca alterar o controller de número pela resposta do ViaCEP.
- Mostrar progresso de consulta sem bloquear edição; mostrar erro funcional próximo ao CEP ou por Material apropriado.
- Salvar somente com CEP de oito dígitos e campos obrigatórios válidos; retornar `Endereco` pela rota.
- Proteger toda continuação assíncrona com `mounted` e identidade da consulta vigente.

## Layout e acessibilidade

- Usar `Scaffold`, `SafeArea`, rolagem no formulário e largura máxima centralizada para Web/telas grandes.
- Evitar overflow em viewport estreita e texto ampliado.
- Usar Material 3 existente, sem hexadecimais, classes de cores ou wrappers inexistentes.
- Incluir labels e mensagens em português do Brasil.

## Contratos de tela

- Documentar objetivo, estados visuais, dados, ações, validações, navegação, dependências, widgets, ViewModels, ciclo de vida, regra de string vazia e testes de cada tela.

## Testes a criar sem executar

- Home: carregamento, vazio e botão `Novo endereço`; endereço salvo detalhado; erro/retry; edição.
- Form: campos e validação; CEP incompleto não consulta; oito dígitos consultam; loading/erro.
- Autopreenchimento: valores novos sobrescrevem antigos; strings vazias limpam logradouro/complemento/bairro/cidade/UF; número permanece.
- Salvamento retorna `Endereco` válido.
- Usar fakes; nenhuma chamada real a ViaCEP ou plugin.

## Critério observável

- Duas pages e dois contratos existem.
- Presentation não importa `package:http` nem `shared_preferences`.
- Cada controller criado possui descarte correspondente.
- `onChanged` do CEP está conectado à busca e o teste de string vazia existe.
- Verificar com `rg -n "TextFormField|TextEditingController|onChanged|dispose\\(|Novo endereço|Editar endereço" lib/features/home/presentation test/features/home/presentation`.

## Restrições

- Não alterar `lib/main.dart` nem `test/widget_test.dart`.
- Não executar comandos de teste neste slice.
- Não executar `dart format` ou variações.
- Não fazer commit ou staging.

## Resumo obrigatório

Salvar `.codex/prompts/home/home-26-07-23-1-parte_3-resumo.md` com UI criada, contratos, comportamento visual, controllers/donos/descarte, proteção tardia, testes criados e não executados, validações estruturais e indicação do slice 4.
