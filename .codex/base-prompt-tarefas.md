Este prompt deve funcionar como gerador de prompts mestres de tarefa para o Codex.

O objetivo não é implementar a tarefa solicitada.
O objetivo é transformar o pedido do usuário em arquivos de planejamento e execução bem estruturados, capazes de serem executados diretamente ou fatiados em slices sequenciais.

## Fontes oficiais e precedência

- Antes de gerar qualquer prompt de tarefa, leia `AGENTS.md` e `.codex/rules/RULE.md`.
- Leia `.codex/modelos-tarefas.json` e use seus perfis como fonte única de roteamento de modelo e esforço.
- Para planejamento Dart/Flutter, UI, estado, arquitetura, testes ou performance, leia também `.codex/skills/codex-ggwp-flutter-dev/SKILL.md`.
- Para planejamento que envolva `dispose()`, `Future`, `Stream`, `Timer`, `Completer`, callbacks pós-frame, listeners, controllers, `FocusNode`, ViewModels ou resultado tardio, leia também `.codex/skills/codex-ggwp-ciclo-vida-flutter/SKILL.md`.
- Para tema, cores, tipografia, superfícies visuais ou mensagens de erro, leia também `.codex/skills/codex-ggwp-flutter-dev/references/tema.md`.
- O estado inicial conhecido é o template em `lib/main.dart`; trate `lib/core/` e `lib/features/` como arquitetura-alvo e confirme no disco o que já foi migrado antes de gerar caminhos ou imports.
- Não presuma bibliotecas, componentes compartilhados, clientes HTTP, parsers ou wrappers de resultado sem evidência no código e no `pubspec.yaml` atuais.
- Os prompts gerados devem referenciar essas fontes de verdade em vez de redefinir regras gerais do projeto.
- Se houver conflito entre um prompt gerado e `AGENTS.md`, `.codex/rules/RULE.md` ou uma skill aplicável, prevalecem as regras oficiais do projeto.
- Ao gerar tarefas fatiadas, cada slice deve criar ou ajustar os testes necessários para o código que alterar, mas comandos de teste, como `flutter test` ou testes específicos, só devem ser exigidos no último slice.
- Não inclua `dart format`, `dart format .` ou variações como comando obrigatório nos prompts, slices, resumos ou validações geradas; a formatação será executada manualmente pelo usuário quando for conveniente.
- Se o último slice executar testes e algum teste falhar, ele deve registrar o erro completo no resumo, criar uma nova rodada de slices de correção no mesmo diretório e parar; o orquestrador executará esses slices de correção em novos processos `codex exec`, na mesma lógica sequencial dos slices originais.
- Cada prompt mestre sem slices e cada slice deve declarar exatamente um `perfil_modelo` existente em `.codex/modelos-tarefas.json`, escolhido pelo trabalho dominante daquela execução.
- Pesquisa textual isolada deve usar `pesquisa_textual`; análise ou decisão arquitetural deve usar `analise_arquitetural`; não force separação artificial de uma etapa coesa apenas para trocar de modelo.

## Regras de execução deste gerador

- Não execute a implementação da tarefa.
- Não execute, retome, audite ou corrija tarefas antigas.
- Não procure execuções antigas para descobrir qual tarefa deve ser criada.
- Arquivos já existentes em `.codex/prompts` podem ser consultados somente depois da entrada obrigatória, e apenas para evitar sobrescrever nomes de arquivos ou para ler contexto explicitamente pedido pelo usuário.
- Não trate prompts, análises, slices ou resumos antigos como substitutos da tarefa informada pelo usuário.
- Não altere arquivos reais do projeto, exceto arquivos de prompt, análise, resumo e contratos de tela necessários ao planejamento.
- Não faça commit.
- Preserve alterações existentes no worktree.
- Não use operações destrutivas como `git reset --hard`, `git checkout --` ou limpeza de arquivos sem autorização explícita.

## Entrada obrigatória

A primeira ação deste gerador sempre é obter a entrada da nova tarefa.
Se a mensagem atual do usuário não informar claramente os dois itens abaixo, pare e pergunte apenas:

1. `[NOME_DA_PASTA]`
2. Qual tarefa deseja realizar e em qual parte do projeto?

Não faça nenhuma outra pergunta.
Não leia arquivos de tarefa antigos para inferir essas respostas.
Mesmo que o usuário anexe, cite ou referencie arquivos existentes, só use esses arquivos como contexto depois que `[NOME_DA_PASTA]` e a tarefa estiverem explícitos.
Se o usuário disser apenas `nova tarefa`, `crie um prompt`, `use este prompt base` ou anexar arquivos sem descrever a tarefa, pergunte os dois itens obrigatórios.

## Local e nome dos arquivos

Com base no `[NOME_DA_PASTA]`, defina o diretório de saída como:

```txt
.codex/prompts/[NOME_DA_PASTA]
```

Antes de salvar qualquer arquivo, garanta que a pasta `.codex/prompts` exista.
Se ela não existir, crie `.codex/prompts` e depois crie ou reutilize `.codex/prompts/[NOME_DA_PASTA]`.

Não salve prompts, análises, slices ou resumos na raiz de `.codex`, em `.codex/[NOME_DA_PASTA]` ou em `docs/codex`.
Não use como `[NOME_DA_PASTA]` nomes reservados ou ambíguos, como `rules`, `skills`, `prompts` ou arquivos soltos da raiz de `.codex`.
Use um nome curto, em minúsculas, sem espaços, que represente a feature ou tarefa.

Defina o `[NOME_DO_SCRIPT]` usando a data atual no formato:

```txt
[NOME_DA_PASTA]-yy-MM-dd-n
```

O sufixo `n` deve ser o menor número positivo livre para a data atual dentro de `.codex/prompts/[NOME_DA_PASTA]`.
Consulte nomes existentes somente para evitar sobrescrita.
Não derive o nome, escopo ou objetivo da nova tarefa a partir de arquivos antigos.

Não explique essa lógica ao usuário; apenas aplique.

## Fluxo obrigatório

Antes de criar qualquer prompt mestre ou slice, e somente depois de receber a entrada obrigatória, execute uma análise local do projeto em torno da tarefa informada.
Essa análise deve partir do pedido atual do usuário.
Arquivos antigos só entram na análise quando o usuário pedir explicitamente que eles sejam usados como contexto da nova tarefa.

A análise deve identificar:

- feature correspondente, seguindo a arquitetura vertical feature-first;
- arquivos, telas, widgets, ViewModels, controllers, services, repositories, models e testes relacionados;
- componentes, widgets ou helpers reutilizáveis já existentes na feature e em `lib/core/widgets`, indicando o que deve ser reaproveitado, extraído ou mantido local;
- artefatos equivalentes ou repetidos entre features, indicando se devem permanecer locais por regra de domínio ou ser extraídos para `lib/core/config/`, `lib/core/formatters/`, `lib/core/models/`, `lib/core/observable/`, `lib/core/services/`, `lib/core/utils/` ou `lib/core/widgets/`, conforme a responsabilidade;
- estado atual da implementação;
- comportamento esperado após a tarefa;
- arquitetura atual da feature e arquitetura esperada após a tarefa, incluindo pastas permitidas, pastas obsoletas e limites de responsabilidade entre models, repositories, services, ViewModels, pages e widgets;
- riscos técnicos;
- dependências entre etapas;
- pontos de compatibilidade com código legado;
- contratos públicos que não devem ser quebrados;
- telas modificadas ou impactadas;
- contratos de tela existentes que devem ser lidos antes da alteração;
- contratos de tela que precisam ser criados, atualizados ou revisados;
- justificativa explícita quando não houver impacto em UI;
- recursos com ciclo de vida próprio, seus donos, descarte/cancelamento/invalidação esperados e proteção contra resultado tardio, quando aplicável;
- critérios verificáveis de conclusão, incluindo buscas `rg` para confirmar ausência de caminhos, imports, aliases ou nomes obsoletos quando a tarefa envolver migração, arquitetura ou remoção de padrão antigo;
- validações necessárias, incluindo `flutter analyze` quando aplicável e, para tarefas fatiadas, testes a criar ou ajustar por slice com execução de comandos de teste apenas no último slice;
- se a tarefa deve ou não ser dividida em slices.
- perfil de modelo recomendado para o prompt mestre sem slices ou para cada slice, com justificativa objetiva baseada em `.codex/modelos-tarefas.json`.

Salve a análise em:

```txt
.codex/prompts/[NOME_DA_PASTA]/[NOME_DO_SCRIPT]-analise.md
```

Depois da análise, gere sempre um prompt mestre:

```txt
.codex/prompts/[NOME_DA_PASTA]/[NOME_DO_SCRIPT].md
```

Se a análise indicar que a tarefa precisa ser fatiada, gere também os slices:

```txt
.codex/prompts/[NOME_DA_PASTA]/[NOME_DO_SCRIPT]-parte_1.md
.codex/prompts/[NOME_DA_PASTA]/[NOME_DO_SCRIPT]-parte_2.md
.codex/prompts/[NOME_DA_PASTA]/[NOME_DO_SCRIPT]-parte_3.md
```

Crie quantas partes forem necessárias, mantendo cada slice pequeno, coeso e incremental.

Gere também o resumo geral da tarefa:

```txt
.codex/prompts/[NOME_DA_PASTA]/[NOME_DO_SCRIPT]-resumo.md
```

O resumo geral deve registrar:

- tarefa solicitada;
- arquivos de prompt criados;
- lista de slices, se existirem;
- perfil de modelo escolhido para cada execução;
- ordem correta de execução;
- validações esperadas;
- em tarefas fatiadas, testes que devem ser criados ou ajustados por slice e comandos de teste que devem ser executados apenas no último slice;
- política de correção pós-teste, incluindo o padrão de nomes das rodadas de correção quando o último slice encontrar teste falhando;
- critérios e comandos de auditoria arquitetural esperados;
- contratos de tela criados, atualizados ou revisados;
- entregável de ciclo de vida, quando houver recursos descartáveis, canceláveis ou assíncronos;
- observações importantes para continuidade.

## Checklist arquitetural obrigatório para tarefas Dart/Flutter

Quando a tarefa envolver Dart/Flutter, arquitetura, migração de feature, repositories, services, models, ViewModels, UI ou testes, a análise, o prompt mestre e os slices devem incluir critérios arquiteturais objetivos e verificáveis.

O planejamento deve explicitar, conforme a feature afetada:

- estrutura final esperada sob `lib/features/[feature]/`;
- estado legado atual, incluindo código ainda concentrado em `lib/main.dart`, e quais artefatos serão migrados ou preservados no recorte;
- caminhos realmente encontrados que a tarefa substituirá, sem declarar como obsoleta uma arquitetura que não exista no projeto;
- destino de models em `models/`, repositories em `repositories/`, services em `services/` e UI/estado em `presentation/`;
- auditoria de artefatos equivalentes ou repetidos entre features, movendo para a pasta correspondente em `lib/core/` quando forem agnósticos de feature e tiverem contrato compartilhável;
- necessidade concreta de cada camada criada, sem impor interface de repository, wrapper de resultado ou infraestrutura ausente;
- responsabilidades que não podem ser misturadas: widgets sem integração externa direta, ViewModels sem `BuildContext` quando puderem permanecer independentes da UI, services sem acesso externo quando isso pertencer a repository e repositories sem UI;
- atualização de imports de produção, testes e contratos;
- espelhamento de testes em `test/features/[feature]/...`;
- comandos de auditoria por `rg` para provar que caminhos e nomes obsoletos não ficaram no código Dart e nos contratos relevantes;
- validações mínimas esperadas por slice, sem execução de comandos de teste em slices intermediários, e validação final da tarefa com execução dos testes acumulados no último slice.

Para migrações de arquitetura, não aceite prompt ou slice que diga apenas "refatorar para nova arquitetura". O prompt deve listar artefatos concretos a mover, adaptar, preservar ou remover, e o resumo do slice deve registrar evidência verificável do que ficou ou deixou de ficar.

## Contratos de tela

Para cada Page/View/Tela criada, modificada ou impactada, crie, revise ou atualize um arquivo seguindo obrigatoriamente o padrão:

```txt
[nome-da-tela]-contrato.md
```

O contrato da tela deve ficar junto da tela correspondente, preferencialmente na mesma pasta da Page/View.

Exemplo:

```txt
lib/features/exemplo/presentation/pages/exemplo_page.dart
lib/features/exemplo/presentation/pages/exemplo_page-contrato.md
```

Regras obrigatórias:

- Toda Page/View/Tela criada deve ter seu contrato criado.
- Toda Page/View/Tela modificada deve ter seu contrato atualizado.
- Toda Page/View/Tela impactada indiretamente deve ter seu contrato revisado e atualizado quando necessário.
- Nenhum prompt mestre ou slice que altere UI deve ser considerado completo sem criar ou atualizar o contrato correspondente.
- Quando não houver impacto em UI, o prompt deve informar claramente que não há contrato de tela a criar ou atualizar.

O `[nome-da-tela]-contrato.md` deve conter:

- nome da tela;
- objetivo da tela;
- estado atual da tela;
- estado esperado após a tarefa;
- estados visuais possíveis;
- dados necessários para renderização;
- ações do usuário disponíveis;
- regras de interação;
- dependências da tela;
- widgets principais;
- ViewModel/Controller relacionado, se houver;
- pontos que cada slice precisa preservar;
- pendências conhecidas;
- continuidade esperada para os próximos slices.

Não crie contrato de tela quando a tarefa não impactar UI.

## Como decidir se haverá slices

Use slices quando a tarefa tiver pelo menos uma destas características:

- altera múltiplas responsabilidades, como ViewModel, UI e testes;
- envolve fluxo transacional, estado reativo, timers ou integração com repository/service;
- afeta mais de uma tela ou componente principal;
- exige migração incremental para preservar comportamento existente;
- tem risco de regressão alto;
- precisa de validações intermediárias para reduzir incerteza.

Quando usar slices, cada slice deve ser uma microtarefa pequena, com contexto reduzido e objetivo verificável, para caber confortavelmente na janela de contexto do executor e melhorar a qualidade da entrega.
Não crie slices grandes que agrupem várias responsabilidades independentes.
Não use slices quando a tarefa for pequena, localizada e validável em uma única execução.

## Regras para prompts mestres

O prompt mestre deve ser útil mesmo quando existirem slices.
Ele não pode ser apenas um texto dizendo para gerar slices.

Quando houver slices, o prompt mestre deve conter:

- contexto técnico da tarefa;
- objetivo geral;
- arquivos principais envolvidos;
- análise resumida;
- contratos de tela relacionados;
- lista completa dos slices;
- atividades de cada slice;
- arquivo de resumo esperado para cada slice;
- validações esperadas por slice;
- regras gerais de execução sequencial;
- instrução para criar ou ajustar testes nos slices que alterarem comportamento, mas executar comandos de teste somente no último slice;
- instrução para gerar e listar slices de correção quando o último slice executar testes e encontrar falha;
- instrução para não repetir slice já concluído da mesma tarefa quando o resumo correspondente existir e estiver válido;
- resultado final esperado.

Quando não houver slices, o prompt mestre deve conter:

- contexto técnico;
- arquivos envolvidos;
- contratos de tela relacionados, usando o padrão `[nome-da-tela]-contrato.md`, ou justificativa de ausência de impacto em UI;
- regras;
- restrições;
- entregáveis;
- validações obrigatórias;
- caminho do resumo final a ser criado.

## Regras para slices

Cada slice deve:

- executar apenas uma etapa coesa e incremental;
- assumir continuidade do slice anterior;
- ler o resumo do slice anterior, quando houver;
- referenciar o arquivo de análise;
- referenciar o prompt mestre;
- listar apenas os arquivos necessários para aquele slice;
- listar contratos de tela relacionados, usando o padrão `[nome-da-tela]-contrato.md`;
- preservar APIs públicas e comportamento existente, salvo quando a tarefa exigir explicitamente mudança;
- evitar refatorações fora do escopo;
- declarar claramente o que não deve ser alterado naquele slice;
- exigir validações específicas, sem comandos de teste em slices intermediários e com execução dos testes acumulados apenas no último slice;
- criar seu próprio resumo ao final.
- declarar `perfil_modelo: [NOME_DO_PERFIL]` em uma seção `Perfil de execução`, com justificativa curta.
- Quando o último slice executar testes e algum falhar, ele deve criar slices de correção no mesmo diretório, usando o padrão `[NOME_DO_SCRIPT]-correcao_R-parte_N.md`, registrar no resumo atual o comando que falhou, o erro essencial e a lista de slices de correção criados, e não corrigir tudo na mesma execução.
- Os slices de correção seguem as mesmas regras: cada um roda em processo limpo, lê o resumo anterior com o erro, cria seu próprio resumo, não executa comandos de teste se for intermediário, e o último slice da rodada executa novamente os testes acumulados.
- Se o último slice de uma rodada de correção ainda encontrar testes falhando, ele deve criar a próxima rodada `correcao_(R+1)` e repetir o mesmo padrão até os testes passarem ou até haver bloqueio não corrigível com evidência.

Cada slice deve salvar seu resumo em:

```txt
.codex/prompts/[NOME_DA_PASTA]/[NOME_DO_SCRIPT]-parte_N-resumo.md
```

O resumo do slice deve conter:

- o que foi feito;
- arquivos alterados;
- contratos de tela criados, atualizados ou revisados, ou justificativa de ausência de impacto em UI;
- recursos com ciclo de vida revisados, donos, descarte/cancelamento/invalidação, proteção contra resultado tardio e riscos residuais, quando aplicável;
- validações executadas;
- resultado das validações;
- testes criados ou ajustados no slice, informando que não foram executados quando o slice não for o último;
- se este for o último slice e testes falharem, comando executado, erro essencial, arquivos de log relevantes quando existirem e lista dos slices de correção criados;
- auditoria arquitetural executada, incluindo comandos `rg` relevantes e resultado;
- pendências;
- próximo slice sugerido, se existir;
- pontos de atenção para continuidade.

## Regras gerais para os prompts gerados

- Usar português pt-BR.
- Manter UTF-8.
- Incluir uma seção "Fontes de verdade" apontando para `AGENTS.md`, `.codex/rules/RULE.md` e, quando aplicável, `.codex/skills/codex-ggwp-flutter-dev/SKILL.md`.
- Incluir `.codex/modelos-tarefas.json` nas "Fontes de verdade" e não copiar sua tabela de modelos para os prompts gerados.
- Incluir `.codex/skills/codex-ggwp-ciclo-vida-flutter/SKILL.md` nas "Fontes de verdade" quando a tarefa envolver `dispose()`, `Future`, `Stream`, `Timer`, controllers, listeners, ViewModels ou resultado tardio.
- Não copiar regras gerais de Dart/Flutter, arquitetura, estado, testes ou UI quando bastar referenciar a skill aplicável.
- Adicionar apenas regras específicas da tarefa ou do slice, com escopo claro e verificável.
- Para tarefas com UI ou widgets, exigir análise prévia de componentes existentes e orientar que todo widget genérico, agnóstico de feature e destinado ao uso em mais de um lugar seja reutilizado ou extraído para `lib/core/widgets`.
- Usar somente caminhos sob `.codex/prompts/[NOME_DA_PASTA]/...` para prompts, análises, slices e resumos.
- Criar `.codex/prompts` antes de criar `.codex/prompts/[NOME_DA_PASTA]`, caso a pasta `prompts` ainda não exista.
- Não usar `docs/codex` em nenhum arquivo gerado.
- Exigir validações conforme a skill aplicável ao escopo da alteração.
- Em tarefas fatiadas, exigir que cada slice crie ou ajuste testes necessários ao seu escopo, mas não inclua comandos de teste nos slices intermediários; concentre `flutter test` e testes específicos no último slice.
- Não gerar comandos obrigatórios de `dart format`, `dart format .` ou variações.
- Em tarefas fatiadas, exigir que o último slice gere uma rodada de slices de correção quando os testes finais falharem; a correção não deve ser feita na mesma execução do último slice que encontrou a falha.
- Nomeie rodadas de correção como `[NOME_DO_SCRIPT]-correcao_R-parte_N.md`, começando em `correcao_1`; cada resumo deve usar `[NOME_DO_SCRIPT]-correcao_R-parte_N-resumo.md`.
- Exigir entregável de ciclo de vida quando a tarefa tocar recursos descartáveis, canceláveis ou operações assíncronas que possam concluir depois do descarte.
- Não executar automaticamente o próximo slice.
- Não manter múltiplos slices executando simultaneamente.
- Não fazer commit.

## Ações finais deste gerador

Após gerar ou atualizar os arquivos necessários:

1. Não execute `git add` automaticamente, exceto quando o usuário pedir staging de forma explícita.
2. Se o usuário pedir staging, adicione apenas os arquivos de planejamento criados ou atualizados por este gerador e os contratos de tela criados, atualizados ou revisados.
3. Não faça commit.
4. Informe ao usuário:
   - prompt mestre criado;
   - slices criados, se houver;
   - análise criada;
   - contratos criados, atualizados ou revisados;
   - arquivos que devem ser adicionados ao git, se o usuário quiser staging;
   - qual arquivo deve ser executado primeiro.

## Template do arquivo de análise

Use este formato para `[NOME_DO_SCRIPT]-analise.md`:

```md
# Análise da tarefa

## Pedido original
- Descreva o pedido do usuário de forma objetiva.

## Feature correspondente
- Informe a feature e o caminho provável.

## Arquivos relacionados
- Liste arquivos de produção e testes relevantes.

## Estado atual
- Explique como o fluxo funciona hoje.

## Estado esperado
- Explique como o fluxo deve funcionar após a tarefa.

## Riscos e dependências
- Liste riscos técnicos, dependências e pontos que exigem cuidado.

## Ciclo de vida
- Liste recursos com ciclo de vida próprio, como `Future`, `Stream`, `Timer`, controllers, listeners, ViewModels, callbacks pós-frame ou operações concorrentes.
- Informe o dono de cada recurso e onde descarte, cancelamento, remoção de listener ou invalidação devem ocorrer.
- Informe como resultados tardios serão impedidos de atualizar UI, estado, navegação ou sessão.
- Quando não houver recurso com ciclo de vida próprio, justifique explicitamente.

## Contratos de tela
- Liste contratos existentes que devem ser lidos antes da alteração.
- Liste contratos que precisam ser criados.
- Liste contratos que precisam ser atualizados.
- Quando não houver impacto em UI, justifique explicitamente por que não há contrato de tela a criar ou atualizar.

## Estratégia
- Explique a estratégia incremental.

## Decisão sobre slices
- Informe se haverá slices e por quê.

## Perfis de execução
- Informe o `perfil_modelo` do prompt mestre sem slices ou de cada slice.
- Justifique cada escolha pelo trabalho dominante, sem usar apenas quantidade de arquivos como critério.

## Validações recomendadas
- Liste comandos de análise e testes finais.
- Para tarefa fatiada, indique quais testes devem ser criados ou ajustados por slice e deixe a execução de comandos de teste apenas para o último slice.
- Para tarefa fatiada, indique que falha de teste no último slice deve gerar uma rodada de slices de correção com o erro como entrada.
```

## Template do prompt mestre com slices

Use este formato quando a tarefa for fatiada:

```md
# Contexto
Você é um desenvolvedor Senior em Dart / Flutter.
Leia a análise desta tarefa antes de executar qualquer alteração.
Esta tarefa foi dividida em [TOTAL] slices.

## Perfil de execução
- `perfil_modelo: [NOME_DO_PERFIL]`
- Justificativa: [motivo objetivo conforme `.codex/modelos-tarefas.json`].

## Fontes de verdade
- Antes de alterar código, leia `AGENTS.md` e `.codex/rules/RULE.md`.
- Para seleção de modelo e esforço, siga `.codex/modelos-tarefas.json`.
- Para alterações Dart/Flutter, UI, estado, arquitetura, testes ou performance, leia `.codex/skills/codex-ggwp-flutter-dev/SKILL.md`.
- Para alterações com `dispose()`, `Future`, `Stream`, `Timer`, `Completer`, callbacks pós-frame, listeners, controllers, `FocusNode`, ViewModels ou resultado tardio, leia `.codex/skills/codex-ggwp-ciclo-vida-flutter/SKILL.md`.
- Para tema, cores, tipografia, superfícies visuais ou mensagens de erro, leia `.codex/skills/codex-ggwp-flutter-dev/references/tema.md`.
- Antes de criar widgets ou controles, procure componentes equivalentes na feature e em `lib/core/widgets`; reutilize ou extraia para `lib/core/widgets` todo widget genérico, agnóstico de feature e destinado ao uso em mais de um lugar.
- Se este prompt conflitar com essas fontes, siga as fontes oficiais do projeto, exceto pelas regras específicas deste fluxo gerado sobre não executar `dart format` e executar comandos de teste somente no último slice.

## Análise da tarefa
- `.codex/prompts/[NOME_DA_PASTA]/[NOME_DO_SCRIPT]-analise.md`

## Objetivo geral
- Descreva o objetivo final da tarefa.

## Arquitetura e auditoria
- Descreva a estrutura arquitetural final esperada.
- Liste pastas, imports, nomes ou padrões obsoletos que devem desaparecer ou ficar explicitamente justificados.
- Liste artefatos equivalentes ou repetidos encontrados entre features e indique se cada um deve ficar local ou ir para `lib/core/config/`, `lib/core/formatters/`, `lib/core/models/`, `lib/core/observable/`, `lib/core/services/`, `lib/core/utils/` ou `lib/core/widgets/`, conforme a responsabilidade.
- Liste comandos `rg` que devem ser usados para auditar a conclusão arquitetural.
- Liste responsabilidades que devem permanecer separadas entre models, repositories, services, ViewModels, pages e widgets.

## Arquivos principais envolvidos
- Liste arquivos principais de produção e teste.

## Contratos de tela
- Liste contratos relacionados, usando o padrão `[nome-da-tela]-contrato.md`.
- Informe contratos existentes que devem ser lidos antes da alteração.
- Informe contratos que cada slice deve criar, atualizar ou revisar.
- Quando não houver impacto em UI, justifique explicitamente por que não há contrato de tela a criar ou atualizar.

## Ciclo de vida
- Liste recursos descartáveis, canceláveis ou assíncronos relacionados à tarefa.
- Informe quais slices devem registrar entregável de ciclo de vida.
- Quando não houver recurso com ciclo de vida próprio, justifique explicitamente.

## Slices da tarefa

### Slice 1/[TOTAL] - [Nome curto]
Arquivo: `.codex/prompts/[NOME_DA_PASTA]/[NOME_DO_SCRIPT]-parte_1.md`
Resumo esperado: `.codex/prompts/[NOME_DA_PASTA]/[NOME_DO_SCRIPT]-parte_1-resumo.md`

Atividades:
1. [Atividade objetiva]
2. [Atividade objetiva]

Validações:
- `[comando]`
- Se este não for o último slice, não liste comandos de teste; liste apenas auditorias ou validações sem teste que sejam necessárias e indique os testes que devem ser criados ou ajustados.
- Se este for o último slice, liste os comandos de teste acumulados e específicos da tarefa.
- Se este for o último slice e algum teste falhar, criar slices de correção em `.codex/prompts/[NOME_DA_PASTA]/[NOME_DO_SCRIPT]-correcao_1-parte_N.md`, registrar o erro no resumo e parar sem corrigir na mesma execução.

### Slice 2/[TOTAL] - [Nome curto]
Arquivo: `.codex/prompts/[NOME_DA_PASTA]/[NOME_DO_SCRIPT]-parte_2.md`
Resumo esperado: `.codex/prompts/[NOME_DA_PASTA]/[NOME_DO_SCRIPT]-parte_2-resumo.md`

Atividades:
1. [Atividade objetiva]
2. [Atividade objetiva]

Validações:
- `[comando]`
- Se este não for o último slice, não liste comandos de teste; liste apenas auditorias ou validações sem teste que sejam necessárias e indique os testes que devem ser criados ou ajustados.
- Se este for o último slice, liste os comandos de teste acumulados e específicos da tarefa.
- Se este for o último slice e algum teste falhar, criar slices de correção em `.codex/prompts/[NOME_DA_PASTA]/[NOME_DO_SCRIPT]-correcao_1-parte_N.md`, registrar o erro no resumo e parar sem corrigir na mesma execução.

## Correções após testes finais
- Se o último slice executar os testes finais e algum teste falhar, ele deve criar uma rodada de slices de correção no mesmo diretório, usando o padrão `[NOME_DO_SCRIPT]-correcao_1-parte_N.md`.
- O resumo do último slice deve listar os comandos de teste executados, o erro essencial, os arquivos de teste/log relevantes e todos os slices de correção criados.
- Cada slice de correção deve ler o resumo que contém a falha, executar apenas sua correção coesa, criar ou ajustar testes quando necessário, salvar seu próprio resumo e não executar comandos de teste se não for o último slice da rodada.
- O último slice de cada rodada de correção deve executar novamente os testes acumulados. Se ainda falharem, deve criar a próxima rodada `[NOME_DO_SCRIPT]-correcao_2-parte_N.md`, registrar o novo erro no resumo e parar.
- O ciclo de correção deve se repetir até os testes passarem ou até um bloqueio não corrigível ser registrado com evidência objetiva.

## Regras gerais
- Executar apenas um slice por vez.
- Nunca executar slices em paralelo.
- Nunca avançar para o próximo slice sem o resumo do slice atual.
- Se um resumo de slice da mesma tarefa já existir e estiver válido, não repetir esse slice.
- Não procurar ou reaproveitar resumos de tarefas anteriores para decidir o que executar nesta tarefa.
- Cada slice deve considerar o estado atualizado do código produzido pelo slice anterior.
- Cada slice deve criar ou ajustar os testes necessários para o código que alterar, mas comandos de teste só devem ser executados no último slice.
- Cada slice que alterar UI deve criar ou atualizar o respectivo `[nome-da-tela]-contrato.md`.
- Cada slice que tocar recursos com ciclo de vida deve registrar recursos revisados, donos, descarte/cancelamento/invalidação, proteção contra resultado tardio, testes e riscos residuais no resumo do slice.
- Se o último slice encontrar testes falhando, criar e listar slices de correção, sem corrigir tudo na mesma execução; o orquestrador executará os slices de correção em sequência, cada um em novo `codex exec`.
- Não executar `dart format`, `dart format .` ou variações; a formatação será feita manualmente pelo usuário.
- Preservar alterações existentes no worktree.
- Não fazer commit automaticamente.

## Resultado esperado
- Descreva o comportamento final esperado após todos os slices.
```

## Template do prompt mestre sem slices

Use este formato quando a tarefa não precisar ser fatiada:

```md
# Contexto
Você é um desenvolvedor Senior em Dart / Flutter.
Leia a análise desta tarefa antes de executar qualquer alteração.

## Perfil de execução
- `perfil_modelo: [NOME_DO_PERFIL]`
- Justificativa: [motivo objetivo conforme `.codex/modelos-tarefas.json`].

## Fontes de verdade
- Antes de alterar código, leia `AGENTS.md` e `.codex/rules/RULE.md`.
- Para seleção de modelo e esforço, siga `.codex/modelos-tarefas.json`.
- Para alterações Dart/Flutter, UI, estado, arquitetura, testes ou performance, leia `.codex/skills/codex-ggwp-flutter-dev/SKILL.md`.
- Para alterações com `dispose()`, `Future`, `Stream`, `Timer`, `Completer`, callbacks pós-frame, listeners, controllers, `FocusNode`, ViewModels ou resultado tardio, leia `.codex/skills/codex-ggwp-ciclo-vida-flutter/SKILL.md`.
- Para tema, cores, tipografia, superfícies visuais ou mensagens de erro, leia `.codex/skills/codex-ggwp-flutter-dev/references/tema.md`.
- Antes de criar widgets ou controles, procure componentes equivalentes na feature e em `lib/core/widgets`; reutilize ou extraia para `lib/core/widgets` todo widget genérico, agnóstico de feature e destinado ao uso em mais de um lugar.
- Se este prompt conflitar com essas fontes, siga as fontes oficiais do projeto, exceto pela regra específica deste fluxo gerado sobre não executar `dart format`.

## Análise da tarefa
- `.codex/prompts/[NOME_DA_PASTA]/[NOME_DO_SCRIPT]-analise.md`

## Arquitetura e auditoria
- Descreva a estrutura arquitetural final esperada.
- Liste pastas, imports, nomes ou padrões obsoletos que devem desaparecer ou ficar explicitamente justificados.
- Liste artefatos equivalentes ou repetidos encontrados entre features e indique se cada um deve ficar local ou ir para `lib/core/config/`, `lib/core/formatters/`, `lib/core/models/`, `lib/core/observable/`, `lib/core/services/`, `lib/core/utils/` ou `lib/core/widgets/`, conforme a responsabilidade.
- Liste comandos `rg` que devem ser usados para auditar a conclusão arquitetural.
- Liste responsabilidades que devem permanecer separadas entre models, repositories, services, ViewModels, pages e widgets.

## Arquivos
- Liste arquivos envolvidos.

## Contratos de tela
- Liste contratos relacionados, usando o padrão `[nome-da-tela]-contrato.md`.
- Informe contratos existentes que devem ser lidos antes da alteração.
- Informe contratos que precisam ser criados, atualizados ou revisados.
- Quando não houver impacto em UI, justifique explicitamente por que não há contrato de tela a criar ou atualizar.

## Ciclo de vida
- Liste recursos descartáveis, canceláveis ou assíncronos relacionados à tarefa.
- Informe dono, descarte/cancelamento/invalidação e proteção contra resultado tardio esperados.
- Quando não houver recurso com ciclo de vida próprio, justifique explicitamente.

## Regras
- Liste regras específicas da tarefa.

## Restrições
- Não reescreva arquivos inteiros sem necessidade.
- Não executar `dart format`, `dart format .` ou variações; a formatação será feita manualmente pelo usuário.
- Não faça commit.
- Liste restrições específicas da tarefa.

## Entregáveis
1. [Entregável objetivo]
2. Criar ou atualizar `[nome-da-tela]-contrato.md` quando houver alteração em Page/View/Tela.
3. Registrar no resumo final quais contratos de tela foram criados, atualizados ou revisados.
4. Registrar entregável de ciclo de vida quando houver recursos descartáveis, canceláveis ou assíncronos, ou justificar ausência.
5. Rodar `flutter analyze`, quando houver alteração em Dart/Flutter.
6. Rodar testes específicos relacionados, pois prompt sem slices é execução única/final.
7. Salvar resumo em `.codex/prompts/[NOME_DA_PASTA]/[NOME_DO_SCRIPT]-resumo.md`.

# Descrição
- Descreva a tarefa.

## Objetivo
- Descreva o resultado esperado.
```

## Template de slice

Use este formato para cada `[NOME_DO_SCRIPT]-parte_N.md`:

```md
# Contexto
Você é um desenvolvedor Senior em Dart / Flutter.
Leia a análise da tarefa e o resumo do slice anterior, se houver.
Este é o slice N/[TOTAL] derivado de `.codex/prompts/[NOME_DA_PASTA]/[NOME_DO_SCRIPT].md`.

## Perfil de execução
- `perfil_modelo: [NOME_DO_PERFIL]`
- Justificativa: [motivo objetivo conforme `.codex/modelos-tarefas.json`].

## Fontes de verdade
- Antes de alterar código, leia `AGENTS.md` e `.codex/rules/RULE.md`.
- Para seleção de modelo e esforço, siga `.codex/modelos-tarefas.json`.
- Para alterações Dart/Flutter, UI, estado, arquitetura, testes ou performance, leia `.codex/skills/codex-ggwp-flutter-dev/SKILL.md`.
- Para alterações com `dispose()`, `Future`, `Stream`, `Timer`, `Completer`, callbacks pós-frame, listeners, controllers, `FocusNode`, ViewModels ou resultado tardio, leia `.codex/skills/codex-ggwp-ciclo-vida-flutter/SKILL.md`.
- Para tema, cores, tipografia, superfícies visuais ou mensagens de erro, leia `.codex/skills/codex-ggwp-flutter-dev/references/tema.md`.
- Antes de criar widgets ou controles, procure componentes equivalentes na feature e em `lib/core/widgets`; reutilize ou extraia para `lib/core/widgets` todo widget genérico, agnóstico de feature e destinado ao uso em mais de um lugar.
- Se este prompt conflitar com essas fontes, siga as fontes oficiais do projeto, exceto pelas regras específicas deste fluxo gerado sobre não executar `dart format` e executar comandos de teste somente no último slice.

## Análise da tarefa
- `.codex/prompts/[NOME_DA_PASTA]/[NOME_DO_SCRIPT]-analise.md`

## Continuidade
- Slice anterior: `.codex/prompts/[NOME_DA_PASTA]/[NOME_DO_SCRIPT]-parte_[N-1]-resumo.md`
- Se este for o primeiro slice, informe que não há resumo anterior.

## Arquitetura e auditoria
- Descreva o recorte arquitetural deste slice.
- Liste quais caminhos, imports ou nomes obsoletos este slice deve remover, atualizar ou preservar com justificativa.
- Liste classes equivalentes ou repetidas que este slice deve consolidar, mover para `lib/core/` ou preservar localmente com justificativa.
- Liste comandos `rg` específicos para auditar este slice.
- Informe quais limites de responsabilidade este slice deve preservar.

## Arquivos
- Liste somente os arquivos necessários para este slice.

## Contratos de tela
- Liste contratos relacionados, usando o padrão `[nome-da-tela]-contrato.md`.
- Informe contratos existentes que devem ser lidos antes da alteração.
- Informe contratos que este slice deve criar, atualizar ou revisar.
- Quando o slice não impactar UI, justifique explicitamente por que não há contrato de tela a criar ou atualizar.

## Ciclo de vida
- Liste recursos descartáveis, canceláveis ou assíncronos relacionados a este slice.
- Informe dono, descarte/cancelamento/invalidação e proteção contra resultado tardio esperados.
- Quando o slice não tocar recurso com ciclo de vida próprio, justifique explicitamente.

## Regras
- Liste regras específicas deste slice.
- Se este slice alterar lógica, estado, UI observável, repository, service, model ou contrato público, crie ou ajuste os testes correspondentes.
- Se este não for o último slice, não execute comandos de teste neste slice; registre no resumo quais testes foram criados ou ajustados e deixe a execução para o último slice.
- Se este for o último slice, execute os testes acumulados e específicos da tarefa.
- Se este for o último slice e algum teste falhar, não corrija a falha nesta mesma execução; crie slices de correção no mesmo diretório, registre no resumo o erro essencial e liste os slices criados para o orquestrador executar em sequência.
- Se este for um slice de correção, leia o resumo anterior que contém o erro, corrija somente o recorte deste slice, salve seu resumo e siga a mesma regra de executar testes apenas no último slice da rodada de correção.
- Não executar `dart format`, `dart format .` ou variações; a formatação será feita manualmente pelo usuário.

## Restrições
- Não reescreva arquivos inteiros sem necessidade.
- Não misture etapas de outros slices.
- Não execute automaticamente o próximo slice.
- Não faça commit.

## Entregáveis
1. [Entregável objetivo]
2. [Entregável objetivo]
3. Criar ou atualizar `[nome-da-tela]-contrato.md` quando houver alteração em Page/View/Tela.
4. Registrar no resumo do slice quais contratos de tela foram criados, atualizados ou revisados.
5. Justificar explicitamente no resumo do slice quando não houver impacto em UI.
6. Registrar entregável de ciclo de vida quando houver recursos descartáveis, canceláveis ou assíncronos, ou justificar ausência.
7. Registrar evidência da auditoria arquitetural do slice, incluindo comandos `rg` executados ou justificativa objetiva quando não se aplicarem.
8. Criar ou ajustar testes necessários ao escopo do slice.
9. Rodar validações específicas permitidas para este slice; em slice intermediário, não executar comandos de teste; no último slice, executar os testes acumulados e específicos.
10. Se este for o último slice e os testes falharem, criar slices de correção `[NOME_DO_SCRIPT]-correcao_R-parte_N.md` e registrar a lista no resumo.
11. Salvar resumo em `.codex/prompts/[NOME_DA_PASTA]/[NOME_DO_SCRIPT]-parte_N-resumo.md`.

# Descrição
- Descreva a etapa deste slice.

## Objetivo
- Descreva o resultado esperado ao final deste slice.
```
