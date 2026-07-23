# Inicialização da estrutura Codex no projeto atual

Você é responsável por converter a estrutura Codex deste pacote-base para o projeto em que a pasta `.codex` foi instalada.

Execute a inicialização diretamente. Não apenas descreva o que deveria ser feito.

## Objetivo

Inspecionar o projeto de destino e adaptar `AGENTS.md` e todo o conteúdo de `.codex/` para que regras, skills, referências, exemplos, caminhos, comandos e nomes representem o projeto atual, sem carregar pressupostos do projeto de origem.

O resultado deve ser específico o suficiente para orientar futuras sessões do Codex e idempotente: executar este prompt novamente sem mudanças relevantes no projeto não deve produzir novas alterações.

## Limite de escopo

- Alterar somente `AGENTS.md` e arquivos dentro de `.codex/`.
- Não alterar `lib/`, `test/`, `pubspec.yaml`, código-fonte, dependências, configuração do produto ou arquivos de negócio.
- Não gerar prompts de tarefa nem iniciar `.codex/orquestrador.md` durante a inicialização.
- Não fazer `git add`, commit, push, reset, checkout ou outra operação destrutiva.
- Preservar alterações existentes e regras válidas do projeto de destino.

Se o projeto já possuir um `AGENTS.md`, fazer integração sem sobrescrevê-lo integralmente. Em caso de conflito real entre uma regra existente e a estrutura importada, preservar a regra existente, registrar o conflito e pedir decisão somente quando não houver adaptação segura.

## Fontes obrigatórias

Antes de editar:

1. Ler integralmente o `AGENTS.md` atual, quando existir.
2. Ler `.codex/rules/RULE.md` e `.codex/modelos-tarefas.json`.
3. Ler `.codex/skills/painel-admin-rule-manager/SKILL.md` ou a skill equivalente já renomeada.
4. Ler a skill `skill-creator` disponibilizada pelo ambiente antes de criar, renomear ou alterar qualquer skill.
5. Inventariar todos os arquivos de `.codex/`, incluindo `SKILL.md`, `agents/openai.yaml` e `references/`.
6. Ler os arquivos do projeto que comprovem identidade, stack, arquitetura, comandos e convenções. Priorizar:
   - `pubspec.yaml`, arquivos de workspace e manifests equivalentes;
   - `README.md` e documentação arquitetural;
   - `.editorconfig`, arquivos de lint e configuração de análise;
   - estrutura real de `lib/`, `test/`, `integration_test/` e diretórios equivalentes;
   - imports, componentes compartilhados e padrões repetidos no código existente;
   - scripts de CI, build e teste.

Não inferir convenções apenas pelo nome de uma pasta vazia ou por exemplos herdados da estrutura-base.

## Etapa 1 — Descobrir o projeto de destino

Determinar com evidência:

- nome humano do projeto;
- identificador técnico e, para Dart/Flutter, o `name` de `pubspec.yaml` usado em imports `package:`;
- stack e versões relevantes;
- organização arquitetural realmente adotada;
- features ou módulos existentes;
- bibliotecas de estado, injeção, rotas, HTTP, serialização e testes realmente utilizadas;
- componentes compartilhados, tema, inputs, dialogs e tratamento de erros existentes;
- comandos válidos de formatação, análise e testes;
- idioma e vocabulário predominantes do código;
- regras já estabelecidas no `AGENTS.md` ou em documentação local.

Quando duas fontes divergirem, registrar a contradição. Aplicar esta precedência:

1. instrução explícita atual do usuário;
2. configuração executável do projeto;
3. código e testes ativos;
4. documentação atual;
5. exemplos e regras herdados deste pacote-base.

Não modificar arquivos enquanto a identidade do projeto ou seu diretório raiz permanecer ambíguo.

## Gate arquitetural obrigatório

Depois de descobrir e apresentar resumidamente a arquitetura atual, mas antes de classificar ou editar qualquer arquivo, exibir o seguinte esqueleto da arquitetura proposta pela estrutura Codex:

```txt
lib/
├── core/
│   ├── config/
│   ├── formatters/
│   ├── models/
│   ├── observable/
│   ├── services/
│   ├── utils/
│   └── widgets/
└── features/
    └── nome_da_feature/
        ├── models/
        ├── repositories/
        ├── services/
        └── presentation/
            ├── pages/
            ├── widgets/
            └── viewmodels/

test/
├── core/
└── features/
    └── nome_da_feature/
        ├── models/
        ├── repositories/
        ├── services/
        └── presentation/
```

Explicar em uma frase que `core/` concentra infraestrutura e artefatos genéricos compartilhados, enquanto `features/` mantém código específico de cada domínio. Somente depois do esqueleto e dessa explicação, perguntar obrigatoriamente:

```txt
Qual estratégia arquitetural devo aplicar à estrutura Codex?

1. Preservar a arquitetura Codex apresentada acima como arquitetura-alvo, adaptando apenas a identidade e a stack do projeto, para que futuras tarefas refatorem o código gradualmente para essa arquitetura.
2. Manter a arquitetura atual do projeto e adaptar todas as regras e skills da estrutura Codex aos caminhos e padrões já existentes.
```

Aguardar uma resposta explícita. Não inferir nem selecionar uma opção automaticamente, mesmo quando as duas arquiteturas parecerem iguais ou uma delas parecer tecnicamente preferível. Não editar `AGENTS.md` nem `.codex/` antes dessa resposta.

Interpretar a decisão como:

- opção 1, `preservar-arquitetura-codex`: manter como arquitetura-alvo a organização canônica definida pelas skills importadas, incluindo `lib/core/` e `lib/features/` quando previstas, sem modificar o código durante o init;
- opção 2, `adaptar-ao-existente`: fazer as regras descreverem a arquitetura realmente praticada pelo projeto, sem impor migração futura para `lib/core/`, `lib/features/` ou qualquer outro padrão herdado.

Na opção `preservar-arquitetura-codex`:

- diferenciar explicitamente nos documentos o estado legado atual e a arquitetura-alvo;
- permitir que o código existente continue em seus caminhos atuais até uma tarefa específica de refatoração;
- orientar futuras tarefas a migrar de forma incremental, com análise de dependências, testes e preservação de comportamento;
- não inventar imports, arquivos ou componentes como se a migração já tivesse ocorrido;
- não manter nomes, domínios ou componentes específicos do Painel Admin que não façam parte da decisão arquitetural.

Se a resposta livre não identificar inequivocamente uma das duas opções, repetir somente essa pergunta com as duas alternativas. Registrar a opção escolhida no mapa de conversão e no relatório final.

## Etapa 2 — Classificar a estrutura importada

Classificar cada regra, skill, referência e prompt em uma destas categorias:

| Categoria | Tratamento |
|---|---|
| Genérico e aplicável | Preservar, alterando apenas referências necessárias |
| Aplicável com adaptação | Ajustar nome, caminho, exemplo, comando e terminologia com base em evidência local |
| Específico do Painel Admin, mas com equivalente real | Substituir pelo equivalente comprovado do projeto atual |
| Específico e sem equivalente | Generalizar quando isso preservar valor; caso contrário, remover a regra do carregamento ativo e pedir confirmação antes de mover ou excluir o artefato |
| Ambíguo ou conflitante | Não decidir silenciosamente; registrar e pedir confirmação se a decisão mudar a política do projeto |

Preservar como infraestrutura genérica, salvo conflito comprovado:

- `.codex/modelos-tarefas.json`;
- `.codex/base-prompt-tarefas.md`;
- `.codex/orquestrador.md`;
- `.codex/skills/planejamento-execucao/`;
- `.codex/skills/planejar/`;
- `.codex/skills/executar/`;
- controles de critério observável, gate de intenção, contradições, busca por ocorrências semelhantes e auditoria por risco;
- regras de segurança, preservação de worktree e proibição de commit automático.

## Etapa 3 — Criar o mapa de conversão

Antes da primeira edição, montar no raciocínio um mapa contendo:

- decisão arquitetural: `adaptar-ao-existente` ou `preservar-arquitetura-codex`;
- identidade de origem encontrada, como `Painel Admin`, `painel_admin`, `painel-admin` e `EVoltBR`;
- identidade de destino correspondente;
- skills que permanecerão genéricas;
- skills que serão renomeadas;
- skills ou regras específicas que serão removidas do carregamento ativo;
- caminhos e imports que serão substituídos;
- exemplos de domínio que serão generalizados ou trocados;
- comandos de validação que serão mantidos, ajustados ou removidos.

Não fazer substituição textual global cega. Diferenciar nome humano, nome de pacote Dart, slug de skill, nome de classe, caminho e exemplo de domínio.

## Etapa 4 — Adaptar nomes e referências

### AGENTS.md

- Manter o arquivo pequeno e voltado a regras essenciais e gatilhos de carregamento sob demanda.
- Preservar regras existentes do destino que não conflitem com o novo conjunto.
- Atualizar caminhos de skills renomeadas.
- Remover gatilhos para skills incompatíveis ou inexistentes.
- Não transportar obrigações específicas, como um widget de input ou classe de tema, sem confirmar que o artefato existe no projeto atual.

### Skills

- Manter nomes de pasta e o campo `name` em minúsculas, com dígitos e hífens, e com menos de 64 caracteres.
- Renomear o prefixo `painel-admin-` para um slug curto do projeto quando a skill continuar específica do destino.
- Manter nomes genéricos sem prefixo de projeto, especialmente `planejamento-execucao`, `planejar` e `executar`.
- Atualizar atomicamente:
  - nome da pasta;
  - frontmatter de `SKILL.md`;
  - título e descrição;
  - referências cruzadas em `AGENTS.md` e `.codex/`;
  - `agents/openai.yaml`, incluindo `display_name`, `short_description` e `default_prompt`.
- Manter no frontmatter de `SKILL.md` somente `name` e `description`.
- Atualizar a descrição para indicar com precisão quando a skill deve ser acionada.
- Não criar `README.md`, changelog ou documentação auxiliar dentro de uma skill.
- Não excluir nem mover uma skill sem confirmação explícita; até a decisão, retirar somente seus gatilhos obrigatórios e registrar a pendência.

### Arquitetura e código compartilhado

- Na opção `adaptar-ao-existente`, manter `lib/core/` e `lib/features/` somente quando fizerem parte da arquitetura real; caso contrário, converter regras e exemplos para os caminhos existentes sem migrar o código.
- Na opção `preservar-arquitetura-codex`, manter `lib/core/`, `lib/features/` e os limites de responsabilidade definidos pela estrutura-base como arquitetura-alvo, registrando os caminhos atuais como estado transitório, sem alterar código durante o init.
- Em qualquer opção, não misturar silenciosamente as duas arquiteturas: toda exceção transitória deve indicar o estado atual, o destino esperado e que a migração depende de uma tarefa futura explícita.
- Só manter regras para `lib/core/observable`, `Rx`, `Obx` e tipos relacionados quando essa implementação existir.
- Só manter regras de `CustomTextFormField`, `Cores`, `ApiResponse`, `Entidade`, `Parser` ou outros símbolos herdados quando forem encontrados no código ativo.
- Substituir imports `package:painel_admin/...` pelo pacote real apenas quando o arquivo de destino existir; caso contrário, generalizar o exemplo em vez de inventar um caminho.
- Substituir exemplos de `carregadores`, `clientes`, `recargas`, `pagamentos` e outros domínios herdados por módulos reais ou exemplos neutros.

### Prompts e referências

- Adaptar `.codex/base-prompt-tarefas.md` e `.codex/orquestrador.md` aos caminhos e skills finais.
- Manter `.codex/fluxo-tarefas.md` somente como ponte para `$planejamento-execucao`, se ainda existir.
- Preservar o handoff entre `$planejar` e `$executar` e atualizar seus gatilhos no `AGENTS.md` sem fundir novamente as duas responsabilidades.
- Revisar `.codex/relatorio-contratos.md`: atualizar seu conteúdo quando contratos de tela equivalentes existirem; caso contrário, convertê-lo em orientação genérica ou removê-lo do fluxo ativo.
- Preservar `.codex/init.md` como inicializador reutilizável e independente da identidade final do projeto.

## Etapa 5 — Higienizar referências herdadas

Pesquisar, no mínimo:

```txt
Painel Admin
painel_admin
painel-admin
EVoltBR
package:painel_admin
carregadores
clientes
recargas
pagamentos
CustomTextFormField
Cores
ApiResponse
```

Para cada ocorrência restante, classificar como:

- corretamente convertida;
- exemplo neutro intencional;
- referência comprovadamente válida no destino;
- pendência bloqueada por decisão do usuário.

Não concluir enquanto houver referência herdada acidental em `AGENTS.md`, frontmatter de skill, metadados de interface ou regra ativa.

## Etapa 6 — Validar

Executar as validações aplicáveis:

1. Validar cada skill criada, renomeada ou alterada com `quick_validate.py` da `skill-creator`.
2. Validar todos os `agents/openai.yaml` alterados como YAML.
3. Confirmar que nomes de pasta, frontmatter, referências cruzadas e invocações `$skill-name` coincidem.
4. Executar `git diff --check` quando o destino for um repositório Git; caso contrário, executar verificação equivalente de whitespace nos arquivos alterados.
5. Confirmar UTF-8 sem BOM e LF em todos os arquivos alterados.
6. Executar o formatador configurado pelo projeto somente se ele atuar nos tipos de arquivo alterados.
7. Não executar `flutter analyze` ou testes de produto, pois esta inicialização não pode alterar código; executar apenas se uma regra local exigir explicitamente essa validação para mudanças documentais e o projeto estiver configurado.
8. Repetir a busca de referências herdadas depois das edições.

Se o validador depender de uma ferramenta ausente, não instalar dependências sem autorização. Fazer a validação estrutural possível e registrar a limitação.

## Critério observável de conclusão

A inicialização só está concluída quando:

- a decisão arquitetural obrigatória foi respondida, registrada e aplicada de modo consistente;
- `AGENTS.md` aponta apenas para skills existentes e aplicáveis;
- todas as skills ativas têm nome, descrição, pasta e metadados coerentes;
- prompts e referências cruzadas usam os caminhos finais;
- nomes, imports, features e componentes do Painel Admin não permanecem como pressupostos acidentais;
- nenhuma alteração ocorreu fora de `AGENTS.md` e `.codex/`;
- as validações aplicáveis foram aprovadas ou tiveram bloqueio objetivo registrado;
- uma segunda análise com o mesmo estado do projeto não identifica nova conversão necessária.

## Relatório final

Responder em português com:

- identidade e stack detectadas;
- estratégia arquitetural escolhida e consequências práticas;
- arquivos alterados, criados, renomeados ou removidos;
- skills preservadas, adaptadas e desativadas;
- principais substituições realizadas;
- referências herdadas mantidas intencionalmente e respectivas evidências;
- conflitos ou decisões pendentes;
- validações executadas e resultados;
- confirmação de que nenhum arquivo de produto foi alterado.
