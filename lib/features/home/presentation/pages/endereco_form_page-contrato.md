# Contrato de tela — EnderecoFormPage

## Objetivo

Cadastrar ou editar um endereço e retornar um `Endereco` válido para a rota anterior.

## Campos e validação

Há campos para CEP, logradouro, número, complemento, bairro, cidade e UF. CEP aceita somente oito dígitos. Logradouro, número, bairro, cidade e UF são obrigatórios; complemento é opcional.

## Consulta e estados

Cada alteração do CEP é entregue à ViewModel. Apenas oito dígitos iniciam consulta. O progresso não bloqueia a edição e uma falha é exibida perto do CEP. A resposta vigente sobrescreve CEP, logradouro, complemento, bairro, cidade e UF, inclusive quando algum valor é string vazia; o número nunca é modificado pela consulta.

## Dependências e ciclo de vida

Recebe `ViaCepRepository`, cria e descarta `EnderecoFormViewModel`, `GlobalKey<FormState>` e os sete `TextEditingController`s. Repositories injetados não são descartados. Depois de `await`, verifica `mounted` e que o CEP de origem continua vigente antes de aplicar a resposta.

O repositório é composto pela entrada do app e, em produção, recebe o client HTTP pertencente a `MyApp`; o formulário não cria nem fecha recursos de rede ou persistência.

## Navegação e testes

`Salvar endereço` valida o formulário e retorna `Endereco` por `Navigator.pop`. Cobrir validação, CEP incompleto, consulta, carregamento/erro, sobrescrita por resposta incluindo strings vazias e preservação do número, usando fakes sem rede ou plugin.
