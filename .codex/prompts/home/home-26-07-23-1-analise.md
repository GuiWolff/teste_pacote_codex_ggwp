# Análise da tarefa

## Pedido original

- Criar a feature `home`.
- Exibir um endereço salvo como texto completo, detalhado e visualmente bem apresentado.
- Quando não houver endereço salvo, mostrar a ação `Novo endereço`.
- Abrir um formulário completo de endereço ao acionar essa opção.
- Consultar automaticamente o ViaCEP pelo `onChanged` do CEP assim que houver oito dígitos.
- Preencher os `TextFormField` com a resposta nova. Campos retornados vazios pelo ViaCEP devem limpar e substituir valores anteriormente preenchidos nos campos correspondentes.

## Fontes externas verificadas

- ViaCEP oficial: `https://viacep.com.br/`. O endpoint é `https://viacep.com.br/ws/{cep}/json/`; o CEP deve conter oito dígitos, formato inválido pode retornar HTTP 400 e CEP inexistente retorna JSON com `erro: true`.
- Pacote HTTP oficial: `https://pub.dev/packages/http`, versão estável verificada `1.6.0`, multiplataforma e compatível com Web.
- Persistência simples: `https://pub.dev/packages/shared_preferences`, versão estável verificada `2.5.5`. Para código novo, preferir `SharedPreferencesAsync` em vez da API legada.

## Feature correspondente

- Feature: `home`.
- Estado atual: não existe `lib/features/home/`; todo o produto está no contador de `lib/main.dart`.
- Arquitetura esperada:

```txt
lib/
├── main.dart
└── features/
    └── home/
        ├── models/
        │   ├── endereco.dart
        │   └── endereco_via_cep.dart
        ├── repositories/
        │   ├── endereco_storage_repository.dart
        │   └── via_cep_repository.dart
        └── presentation/
            ├── pages/
            │   ├── endereco_form_page.dart
            │   ├── endereco_form_page-contrato.md
            │   ├── home_page.dart
            │   └── home_page-contrato.md
            ├── viewmodels/
            │   ├── endereco_form_view_model.dart
            │   └── home_view_model.dart
            └── widgets/
                └── endereco_card.dart

test/
└── features/
    └── home/
        ├── models/
        ├── repositories/
        └── presentation/
            ├── pages/
            └── viewmodels/
```

- Não criar `lib/core/` nesta tarefa: não há segundo consumidor que justifique promover abstrações da feature para infraestrutura compartilhada.
- Não criar service apenas para repassar chamadas. A consulta e a persistência pertencem aos repositories; a coordenação de estado pertence às ViewModels.

## Arquivos relacionados

- Existentes: `pubspec.yaml`, `pubspec.lock`, `lib/main.dart` e `test/widget_test.dart`.
- Novos: models, repositories, ViewModels, pages, widget e testes espelhados em `test/features/home/`.
- Contratos novos: `home_page-contrato.md` e `endereco_form_page-contrato.md`, criados junto das páginas no slice de UI.

## Estado atual

- `lib/main.dart` contém `MyApp`, `MyHomePage`, `_counter` e `setState` do template Flutter.
- `test/widget_test.dart` verifica somente o incremento do contador.
- Não existem HTTP, storage, models, repositories, ViewModels, rotas próprias ou componentes reutilizáveis.
- As únicas dependências de produto são Flutter e `cupertino_icons`.

## Estado esperado

- A aplicação inicia na `HomePage` e carrega assincronamente um único endereço salvo.
- Durante a carga inicial, a tela apresenta progresso sem piscar incorretamente o estado vazio.
- Sem endereço salvo, a Home exibe estado vazio explicativo e botão `Novo endereço`.
- Com endereço salvo, exibe um card Material com strings legíveis: logradouro e número; complemento quando houver; bairro; cidade/UF; CEP formatado. Também disponibiliza `Editar endereço`.
- O formulário possui `TextFormField` para CEP, logradouro, número, complemento, bairro, cidade e UF.
- O CEP aceita apenas dígitos e no máximo oito caracteres. Ao atingir oito dígitos pelo `onChanged`, inicia consulta ao ViaCEP.
- Respostas do ViaCEP sobrescrevem CEP, logradouro, complemento, bairro, cidade e UF, inclusive com string vazia. O número permanece como digitado porque o ViaCEP não fornece esse campo.
- CEP incompleto não dispara rede. CEP inválido/inexistente ou falha de rede mantém o formulário editável e apresenta mensagem funcional.
- Salvar valida os campos obrigatórios, persiste o endereço e retorna à Home, que passa a exibir o dado novo.

## Gate de intenção

- Comportamento atual: contador sem endereço, storage ou integração.
- Comportamento esperado pelo pedido: fluxo de cadastro e exibição de endereço com preenchimento automático por CEP.
- Regra explícita determinante: valores vazios vindos do ViaCEP também substituem valores existentes nos campos mapeados.
- Decisões seguras adotadas: armazenar um único endereço; usar `shared_preferences` por ser dado pequeno e não crítico; oferecer edição quando já houver endereço; preservar o número durante autopreenchimento porque não há campo equivalente no ViaCEP.
- Não há contradição entre pedido, código ou teste atuais. O teste do contador ficará obsoleto e deverá ser substituído no último slice.

## Riscos e dependências

- Adição autorizada pelas necessidades da feature: `http: ^1.6.0` e `shared_preferences: ^2.5.5`.
- Acesso real ao ViaCEP nunca deve ocorrer em teste; usar `http.Client` injetado/`MockClient` ou fake do repository.
- Persistência deve ficar atrás de interface para permitir fake determinístico e evitar plugin real em widget tests.
- Uma resposta antiga não pode sobrescrever o CEP mais recente nem atualizar estado após descarte.
- `SharedPreferencesAsync` é adequado a preferências simples, mas a escrita não representa armazenamento crítico ou transacional.
- A migração substitui o contador; imports, classes e testes legados devem desaparecer no último slice.

## Ciclo de vida

- `http.Client`: criado na composição do app, usado pelo repository e fechado apenas pelo dono no `dispose`.
- `HomeViewModel` e `EnderecoFormViewModel`: criadas pelas páginas e descartadas pelas mesmas páginas.
- `TextEditingController`: criados pelo estado do formulário e descartados em `dispose`.
- Consulta `Future`: não é realmente cancelável; usar geração/token crescente. Toda mudança no CEP invalida a geração anterior, e somente a resposta da geração atual pode alterar estado ou controllers.
- Antes de atualizar UI após `await`, verificar `mounted`; ViewModels não devem usar `BuildContext`.
- Cobrir em teste: resposta antiga ignorada, mudança para CEP incompleto durante consulta, erro de CEP, descarte e preenchimento com strings vazias.

## Contratos de tela

- Criar `lib/features/home/presentation/pages/home_page-contrato.md` junto da `HomePage`.
- Criar `lib/features/home/presentation/pages/endereco_form_page-contrato.md` junto do formulário.
- Ambos devem registrar estados visuais, ações, validações, navegação, dependências, comportamento assíncrono e regra de sobrescrita por valores vazios.

## Estratégia

1. Criar dependências, models e adapters de HTTP/storage com testes determinísticos.
2. Criar ViewModels e testar carga, persistência, erros e concorrência da consulta de CEP.
3. Criar as duas páginas, card, controllers e contratos, com widget tests isolados por fakes.
4. Compor dependências em `main.dart`, remover o contador/teste legado e executar todas as validações.

## Decisão sobre slices

- Haverá quatro slices porque a tarefa altera dependências, integração externa, persistência, estado assíncrono com risco de corrida, duas telas e a entrada principal da aplicação.
- Risco geral: `alto`, por combinar migração arquitetural inicial, comportamento público, persistência e resultado assíncrono tardio.

## Perfis de execução

- Slice 1: `execucao_padrao` — cria models e duas integrações com contratos já definidos.
- Slice 2: `execucao_complexa` — coordena estado assíncrono, invalidação de resultados tardios e persistência.
- Slice 3: `execucao_padrao` — implementa UI e testes sobre contratos de estado definidos.
- Slice 4: `execucao_padrao` — integra o app, substitui o legado e executa validação acumulada.
- Auditoria: `analise_arquitetural` — revisão independente de arquitetura, comportamento, concorrência e evidências finais.

## Validações recomendadas

- Slices 1 a 3: criar os testes do próprio recorte sem executar comandos de teste.
- Slice 4: executar `flutter analyze` e `flutter test`.
- Auditar apresentação sem integração direta: `rg -n "package:http|shared_preferences" lib/features/home/presentation` deve retornar zero.
- Auditar remoção do contador: `rg -n "MyHomePage|_counter|_incrementCounter|Counter increments" lib test` deve retornar zero.
- Auditar ciclo de vida e formulário: `rg -n "TextEditingController|onChanged|dispose\\(|mounted|close\\(" lib/features/home lib/main.dart`.
- Se teste falhar no slice final, criar uma rodada `home-26-07-23-1-correcao_1-parte_N.md`, registrar o erro e parar sem corrigir na mesma execução.
