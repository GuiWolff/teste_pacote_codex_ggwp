# Contexto

Você é um desenvolvedor sênior em Dart/Flutter. Este é o slice 1/4 de `.codex/prompts/home/home-26-07-23-1.md`.

## Perfil de execução

- `perfil_modelo: execucao_padrao`
- Justificativa: implementar models e integrações HTTP/storage de complexidade moderada com contratos já definidos.

## Fontes de verdade

- `AGENTS.md`
- `.codex/rules/RULE.md`
- `.codex/modelos-tarefas.json`
- `.codex/skills/codex-ggwp-flutter-dev/SKILL.md`
- `.codex/skills/codex-ggwp-ciclo-vida-flutter/SKILL.md`
- `.codex/skills/codex-ggwp-modelos/SKILL.md`
- `.codex/skills/codex-ggwp-repositorios/SKILL.md`
- `.codex/prompts/home/home-26-07-23-1-analise.md`
- `.codex/prompts/home/home-26-07-23-1.md`
- ViaCEP oficial: `https://viacep.com.br/`.

## Continuidade

- Primeiro slice; não há resumo anterior.

## Objetivo

Criar a base de dados da feature Home: dependências, models imutáveis, integração ViaCEP e persistência substituível por fake.

## Arquitetura e arquivos

- Alterar `pubspec.yaml` e `pubspec.lock` para incluir `http: ^1.6.0` e `shared_preferences: ^2.5.5`.
- Criar `lib/features/home/models/endereco.dart` para o endereço persistido: CEP, logradouro, número, complemento, bairro, cidade e UF.
- Criar `lib/features/home/models/endereco_via_cep.dart` para a resposta de autopreenchimento, sem inventar número.
- Criar `lib/features/home/repositories/via_cep_repository.dart` com contrato e implementação HTTP injetável.
- Criar `lib/features/home/repositories/endereco_storage_repository.dart` com contrato e implementação usando `SharedPreferencesAsync` e JSON em uma chave estável/namespaced.
- Criar testes espelhados em `test/features/home/models/` e `test/features/home/repositories/`.
- Manter tudo específico em `features/home`; não criar `core/`, service, wrapper `ApiResponse`, parser genérico ou interface com prefixo `I`.

## Contratos técnicos

- `Endereco` deve serializar/desserializar todas as strings sem perder vazio e fornecer apresentação/partes formatáveis sem misturar widget.
- Normalizar CEP apenas para dígitos na borda adequada; o repository só consulta quando recebe oito dígitos válidos.
- Endpoint: `https://viacep.com.br/ws/{cep}/json/`.
- Tratar `erro: true`, status não 200, JSON malformado e falha do client como falhas tipadas/controladas, sem `BuildContext`.
- Mapear `logradouro`, `complemento`, `bairro`, `localidade` e `uf` preservando strings vazias.
- O repository HTTP recebe um `http.Client`; não deve fechá-lo se não for seu dono.
- O storage deve salvar um único endereço e retornar `null` na ausência da chave.

## Ciclo de vida

- Registrar que `http.Client` é recebido e não descartado pelo repository.
- Não criar `TextEditingController` ou ViewModel neste slice.
- Os testes nunca fazem rede real nem dependem de plugin real; usar `MockClient`, fake ou abstração pequena e local ao repository.

## Testes a criar sem executar

- Round-trip JSON de `Endereco`, inclusive strings vazias.
- Parse completo e parse com campos vazios de `EnderecoViaCep`.
- Sucesso no ViaCEP, `erro: true`, status inesperado e JSON inválido.
- Ausência, leitura, escrita e substituição do único endereço no contrato de storage usando fake determinístico.

## Critério observável

- `pubspec.yaml` contém as duas dependências nas versões planejadas.
- Models e repositories existem sob `lib/features/home/` e não importam Flutter UI.
- Testes correspondentes existem e não contêm acesso real ao endpoint.
- Verificar com `rg -n "viacep|SharedPreferencesAsync|Endereco" lib/features/home test/features/home`.

## Restrições

- Não alterar `lib/main.dart`, `test/widget_test.dart` ou criar UI/ViewModels.
- Não executar comandos de teste neste slice.
- Não executar `dart format` ou variações.
- Não fazer commit ou staging.

## Resumo obrigatório

Salvar `.codex/prompts/home/home-26-07-23-1-parte_1-resumo.md` com arquivos alterados, dependências, contratos, testes criados e não executados, validações estruturais, ausência de UI, ciclo de vida do client, riscos e indicação do slice 2.
