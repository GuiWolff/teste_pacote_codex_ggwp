# Resumo — Slice 1/4: Dados e integrações

## Resultado

Implementada a base de dados da feature `home`, sem criar UI, ViewModels ou alterar os arquivos legados do contador.

## Arquivos alterados e criados

- Alterados: `pubspec.yaml` e `pubspec.lock`.
- Criados: `lib/features/home/models/endereco.dart` e `lib/features/home/models/endereco_via_cep.dart`.
- Criados: `lib/features/home/repositories/via_cep_repository.dart` e `lib/features/home/repositories/endereco_storage_repository.dart`.
- Criados: testes espelhados em `test/features/home/models/` e `test/features/home/repositories/`.

## Dependências

- `http: ^1.6.0` — resolução registrada em `pubspec.lock` na versão `1.6.0`.
- `shared_preferences: ^2.5.5` — resolução registrada em `pubspec.lock` na versão `2.5.5`.
- Foi executado apenas `flutter pub get` para atualizar o lockfile; não foi executado comando de teste, análise ou formatação.

## Contratos implementados

- `Endereco` é imutável, serializa todos os campos de endereço, preserva strings vazias e expõe CEP, logradouro/número e cidade/UF formatáveis fora de widgets.
- `EnderecoViaCep` mapeia CEP, logradouro, complemento, bairro, `localidade` para cidade e UF, sem campo de número e preservando respostas vazias.
- `ViaCepRepository` permite substituição em testes; `ViaCepHttpRepository` recebe `http.Client`, normaliza o CEP para dígitos, consulta apenas oito dígitos e expõe falhas tipadas para CEP inválido, CEP inexistente, status HTTP, JSON inválido e rede.
- `EnderecoStorageRepository` permite fake determinístico; `SharedPreferencesEnderecoStorageRepository` persiste um único JSON na chave namespaced estável `teste_pacote_codex_ggwp.home.endereco` e retorna `null` quando a chave está ausente.

## Ciclo de vida

- O `http.Client` é injetado no repository e não é fechado por ele; o fechamento continuará sendo responsabilidade do dono que o criar na composição futura.
- Não foram criados controllers, listeners, timers, ViewModels ou recursos assíncronos com descarte próprio neste slice.

## Testes criados, não executados

- Round-trip de `Endereco`, inclusive strings vazias.
- Parse completo e campos vazios de `EnderecoViaCep`.
- ViaCEP com sucesso, `erro: true`, status inesperado e JSON inválido usando `MockClient`, sem rede real.
- Fake determinístico do contrato de storage para ausência, escrita, leitura e substituição do endereço único.

## Validações estruturais

- `rg -n "viacep|SharedPreferencesAsync|Endereco" lib/features/home test/features/home`: confirmou models, repositories e testes esperados.
- Busca por `package:flutter`, `BuildContext`, `TextEditingController` e `ViewModel` em `lib/features/home`: nenhuma ocorrência.
- Conferidas as dependências e as versões efetivas no `pubspec.yaml` e no `pubspec.lock`.
- Não foram executados `dart format`, `flutter analyze` nem `flutter test`, conforme restrição deste slice.

## Riscos e próximo slice

- A implementação concreta de `SharedPreferencesAsync` depende do plugin e, por contrato, seus testes diretos ficam isolados por fake; a integração será composta somente nos slices posteriores.
- A coordenação de resultados tardios do ViaCEP, descarte e estado visual ainda não existe e será tratada no slice 2.
- Próximo passo: executar exclusivamente `.codex/prompts/home/home-26-07-23-1-parte_2.md`, lendo este resumo antes de iniciar.
