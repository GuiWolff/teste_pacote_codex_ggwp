# Resumo — Slice 3/4: UI e contratos

## Resultado

Implementadas as telas Material da feature `home`, o card específico de endereço, os contratos de tela e widget tests isolados. `lib/main.dart` e `test/widget_test.dart` não foram alterados.

## Arquivos criados

- `lib/features/home/presentation/pages/home_page.dart`
- `lib/features/home/presentation/pages/home_page-contrato.md`
- `lib/features/home/presentation/pages/endereco_form_page.dart`
- `lib/features/home/presentation/pages/endereco_form_page-contrato.md`
- `lib/features/home/presentation/widgets/endereco_card.dart`
- `test/features/home/presentation/pages/home_page_test.dart`
- `test/features/home/presentation/pages/endereco_form_page_test.dart`

## UI e comportamento

- A Home carrega o endereço após o primeiro frame, mostra estados de carregamento, vazio, falha com retry e endereço salvo detalhado com CEP formatado.
- As ações `Novo endereço` e `Editar endereço` abrem o formulário; um resultado válido é persistido pela `HomeViewModel` e erro de escrita é comunicado por SnackBar.
- O formulário possui CEP, logradouro, número, complemento, bairro, cidade e UF, rolagem e largura máxima centralizada para telas grandes.
- CEP aceita apenas dígitos, até oito caracteres, e chama a consulta automática na ViewModel. O progresso não bloqueia a edição e erros funcionais aparecem junto do campo.
- A resposta vigente do ViaCEP sobrescreve CEP, logradouro, complemento, bairro, cidade e UF, inclusive strings vazias; o número permanece intacto.

## Recursos e ciclo de vida

- `HomePage` cria, escuta e descarta `HomeViewModel`; `EnderecoFormPage` cria, escuta e descarta `EnderecoFormViewModel`.
- O formulário cria e descarta os sete `TextEditingController`s. Repositories injetados não são descartados pelas páginas.
- Após navegação ou consulta assíncrona, as páginas verificam `mounted`. O formulário também confirma que o CEP de origem ainda é o valor atual antes de aplicar uma resposta; a ViewModel já invalida gerações antigas e o descarte.

## Testes criados, não executados

- Home: carregamento, vazio, endereço detalhado, retry, abertura de cadastro e edição.
- Formulário: campos e validação, CEP incompleto sem consulta, consulta com oito dígitos, preenchimento, erro, strings vazias limpando campos mapeados, preservação do número e retorno de endereço válido.
- Todos usam fakes; não há chamada real ao ViaCEP ou ao plugin.

## Validações estruturais

- `rg -n 'TextFormField|TextEditingController|onChanged|dispose\\(|Novo endereço|Editar endereço' lib/features/home/presentation test/features/home/presentation`: ocorrências confirmadas nas telas, controllers, descarte e testes.
- Busca por `package:http|shared_preferences` em `lib/features/home/presentation`: zero ocorrências (`aprovado`).
- Existência confirmada de duas pages, dois contratos e dois widget tests.
- Critério estrutural: `aprovado`.
- Critério comportamental por comandos de teste: `não verificável`, pois este slice proíbe testes, análise e formatação.

## Próximo slice

Executar exclusivamente `.codex/prompts/home/home-26-07-23-1-parte_4.md`. Ele deve compor dependências em `main.dart`, substituir o contador e seu teste legado, revisar os contratos e rodar `flutter analyze` e `flutter test`.
