# Contexto

Você é um desenvolvedor sênior em Dart/Flutter. Este é o slice 2/4 de `.codex/prompts/home/home-26-07-23-1.md`.

## Perfil de execução

- `perfil_modelo: execucao_complexa`
- Justificativa: implementar estado assíncrono, corrida entre consultas, invalidação de resultado tardio e descarte seguro.

## Fontes de verdade

- `AGENTS.md`
- `.codex/rules/RULE.md`
- `.codex/modelos-tarefas.json`
- `.codex/skills/codex-ggwp-flutter-dev/SKILL.md`
- `.codex/skills/codex-ggwp-estado-flutter/SKILL.md`
- `.codex/skills/codex-ggwp-ciclo-vida-flutter/SKILL.md`
- `.codex/prompts/home/home-26-07-23-1-analise.md`
- `.codex/prompts/home/home-26-07-23-1.md`
- `.codex/prompts/home/home-26-07-23-1-parte_1-resumo.md`

## Continuidade

- Ler e validar o resumo do slice 1. Parar se models, repositories, testes ou dependências estiverem ausentes/incoerentes.

## Objetivo

Criar ViewModels testáveis para carga/persistência da Home e consulta segura de CEP do formulário.

## Arquitetura e arquivos

- Criar `lib/features/home/presentation/viewmodels/home_view_model.dart`.
- Criar `lib/features/home/presentation/viewmodels/endereco_form_view_model.dart`.
- Criar testes em `test/features/home/presentation/viewmodels/`.
- Usar APIs do SDK (`ChangeNotifier` ou mecanismo local equivalente) sem adicionar pacote de estado.
- ViewModels não podem importar ou receber `BuildContext`, `Navigator`, `ScaffoldMessenger`, `TextEditingController`, `http` ou `shared_preferences`.

## Contrato da HomeViewModel

- Expor estado de carga inicial, endereço atual e erro funcional.
- `carregar()` lê o storage uma vez por chamada controlada e diferencia carregando, vazio, sucesso e falha.
- `salvar(Endereco)` persiste e só atualiza o endereço após sucesso; falha mantém estado coerente e informa erro.
- Não notificar depois de `dispose`.

## Contrato da EnderecoFormViewModel

- Receber somente o contrato do repository ViaCEP.
- Aceitar CEP vindo do `onChanged`, normalizar para dígitos e invalidar imediatamente a geração anterior em toda alteração.
- Com quantidade diferente de oito dígitos: não consultar, encerrar indicador da consulta anterior e não devolver/aplicar resultado antigo.
- Com oito dígitos: iniciar consulta e expor carregamento/erro.
- Somente a geração mais recente pode publicar/devolver um `EnderecoViaCep` aplicável.
- Falha controlada não apaga manualmente os campos do formulário.
- Resultado contém strings vazias sem filtragem para que a UI possa sobrescrever campos antigos.
- Impedir notificação e aplicação de resultado após `dispose`.

## Ciclo de vida

- Usar contador de versão/token crescente em vez de alegar cancelamento real do `Future`.
- `dispose` invalida token e impede `notifyListeners` posterior.
- Registrar explicitamente a propriedade das ViewModels: as futuras pages as criarão e descartarão.

## Testes a criar sem executar

- Home: carga vazia, carga salva, erro de leitura, save com sucesso e falha de escrita.
- Form: CEP incompleto não chama repository; oito dígitos chamam uma vez; erro é exposto.
- Corrida: segunda consulta conclui antes da primeira e somente a segunda é aplicável.
- Alteração para CEP incompleto enquanto a consulta está aberta invalida a resposta.
- Resposta com strings vazias é preservada.
- Conclusão após `dispose` não notifica nem gera erro de estado.
- Usar fakes e `Completer` determinísticos.

## Critério observável

- ViewModels não contêm `BuildContext` nem imports de adapters.
- Testes registram explicitamente cenários de corrida e descarte.
- Verificar com `rg -n "BuildContext|package:http|shared_preferences" lib/features/home/presentation/viewmodels`; resultado esperado: zero.
- Verificar com `rg -n "Completer|dispose|oito|8|vazi|corrida|tardi" test/features/home/presentation/viewmodels`.

## Contratos de tela

- Nenhuma page é criada neste slice; registrar ausência de impacto visual direto. Os contratos serão criados no slice 3.

## Restrições

- Não alterar `lib/main.dart`, pages, widgets ou contratos de tela.
- Não executar comandos de teste neste slice.
- Não executar `dart format` ou variações.
- Não fazer commit ou staging.

## Resumo obrigatório

Salvar `.codex/prompts/home/home-26-07-23-1-parte_2-resumo.md` com estados implementados, recursos/donos, invalidação de resultado tardio, testes criados e não executados, validações estruturais, ausência de UI e indicação do slice 3.
