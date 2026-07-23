# Contrato de tela — HomePage

## Objetivo

Apresentar o único endereço persistido e conduzir o cadastro ou a edição.

## Estados visuais

- Durante a leitura inicial, mostra indicador de progresso.
- Sem endereço, mostra explicação e a ação `Novo endereço`.
- Com endereço, mostra card com logradouro/número, complemento quando presente, bairro, cidade/UF e CEP formatado, além de `Editar endereço`.
- Em falha de leitura, mostra mensagem controlada e `Tentar novamente`.

## Ações e navegação

`Novo endereço` abre `EnderecoFormPage` sem valor inicial. `Editar endereço` abre a mesma página com o endereço atual. Um `Endereco` retornado pela rota é persistido; falha de gravação exibe SnackBar e mantém a tela atual.

## Dependências e ciclo de vida

Recebe `EnderecoStorageRepository` e `ViaCepRepository`, sem acessar storage ou HTTP diretamente. Cria, escuta e descarta `HomeViewModel`; não descarta repositories injetados. A carga inicial ocorre após o primeiro frame, e continuações de navegação/gravação verificam `mounted`.

Na composição final, `MyApp` cria o `http.Client` usado pelo `ViaCepHttpRepository` quando ele não é injetado e o fecha no próprio `dispose`. Repositories e client injetados não são descartados pela tela nem pelo app.

## Testes

Cobrir carregamento, vazio, retry, endereço detalhado, abertura de novo cadastro e edição com fakes dos repositories.
