---
name: codex-ggwp-flutter-dev
description: Guia local para implementar, revisar ou planejar mudanças Dart/Flutter no projeto teste_pacote_codex_ggwp. Use em tarefas que toquem lib/, test/, UI, widgets, arquitetura, estado, models, repositories, services, testes, performance ou validações Flutter.
---

# Codex GGWP Flutter Dev

## Evidências do projeto

- Pacote Dart: `teste_pacote_codex_ggwp`.
- Stack: Flutter 3.44.7, Dart 3.12.2 e `flutter_lints` 6.x.
- Estado atual: template do contador em `lib/main.dart`, com `MaterialApp`, `StatefulWidget` e `setState`.
- Testes atuais: `test/widget_test.dart` com `flutter_test`.
- Dependências de produto: Flutter e `cupertino_icons`; não há biblioteca de estado, injeção, rotas, HTTP ou serialização.

Confirme novamente essas evidências antes de depender delas, pois o projeto pode evoluir.

## Fluxo

1. Ler `.codex/rules/RULE.md` e os arquivos próximos ao escopo.
2. Distinguir o estado atual da arquitetura-alvo; não tratar caminhos futuros como existentes.
3. Procurar implementações equivalentes antes de criar componentes ou abstrações.
4. Carregar as skills especializadas indicadas em `AGENTS.md` conforme o recorte.
5. Fazer a menor mudança que preserve comportamento público e permita migração incremental.
6. Criar ou ajustar testes para lógica, estado ou comportamento observável alterado.
7. Validar conforme a seção final.

## Arquitetura-alvo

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
```

- `core/` concentra infraestrutura genérica compartilhada; `features/` concentra código específico de domínio.
- O projeto ainda não usa essa estrutura. Criar somente as pastas necessárias para uma tarefa explícita.
- Migrar `lib/main.dart` gradualmente, analisando dependências e preservando o teste e o comportamento existentes.
- Não criar `lib/core/observable/` nem escolher mecanismo reativo até existir uma necessidade explícita e um contrato definido.
- Antes de extrair para `core/`, confirmar reutilização real ou responsabilidade inequivocamente transversal.

## Responsabilidades-alvo

- Page/dialog: composição, ciclo de vida local, navegação e conexão com estado.
- Widget: apresentação e callbacks, sem acesso direto a dados externos.
- ViewModel: estado e coordenação do fluxo, sem `BuildContext` quando puder permanecer independente da UI.
- Repository: integração externa e conversão na borda.
- Service: regra reutilizável ou coordenação sem dependência de widgets.
- Model: representação de dados e serialização quando o contrato exigir.

Não crie uma camada sem responsabilidade concreta na tarefa.

## UI, estado e imports

- Reutilizar widgets Material e componentes locais comprovados antes de criar wrappers compartilhados.
- O projeto não possui componente próprio de input; `TextField` e `TextFormField` são permitidos conforme a necessidade.
- Seguir `Theme.of(context).colorScheme` e `textTheme`; para detalhes, ler `references/tema.md`.
- O estado atual usa `setState`; para escolher ou alterar gerenciamento de estado, ler `.codex/skills/codex-ggwp-estado-flutter/SKILL.md`.
- Usar `package:teste_pacote_codex_ggwp/...` para imports entre áreas do pacote somente quando o destino existir; imports curtos na mesma pasta continuam válidos.
- Preservar o vocabulário do código próximo. Não impor tradução global de identificadores sem tarefa explícita.

## Testes e contratos

- Espelhar em `test/` a estrutura criada em `lib/` quando a arquitetura-alvo começar a ser adotada.
- Usar testes unitários para lógica pura e widget tests para comportamento visual ou interação.
- Cobrir estados principais, callbacks públicos e regressões relacionadas ao pedido.
- Criar ou atualizar `*-contrato.md` somente para Page/View/Tela com comportamento público relevante; justificar ausência quando não houver impacto em UI.

## Validação

- Rodar `dart format` somente nos arquivos Dart alterados.
- Rodar `flutter analyze` para mudanças em `lib/`.
- Rodar testes específicos relacionados; para mudanças amplas ou de maior risco, rodar `flutter test` quando viável.
- Para mudanças apenas em regras ou skills, usar as validações documentais aplicáveis sem exigir análise do produto.
