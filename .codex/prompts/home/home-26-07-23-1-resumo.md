# Resumo geral do planejamento

## Tarefa

Criar e executar a feature `home` para exibir, cadastrar, consultar via CEP e persistir um endereço completo.

## Artefatos de planejamento

- Análise: `.codex/prompts/home/home-26-07-23-1-analise.md`
- Prompt mestre: `.codex/prompts/home/home-26-07-23-1.md`
- Slice 1: `.codex/prompts/home/home-26-07-23-1-parte_1.md`
- Slice 2: `.codex/prompts/home/home-26-07-23-1-parte_2.md`
- Slice 3: `.codex/prompts/home/home-26-07-23-1-parte_3.md`
- Slice 4: `.codex/prompts/home/home-26-07-23-1-parte_4.md`

## Ordem e perfis

1. Slice 1 — `execucao_padrao` → `gpt-5.6-terra`, esforço `medium`.
2. Slice 2 — `execucao_complexa` → `gpt-5.6-sol`, esforço `high`.
3. Slice 3 — `execucao_padrao` → `gpt-5.6-terra`, esforço `medium`.
4. Slice 4 — `execucao_padrao` → `gpt-5.6-terra`, esforço `medium`.
5. Auditoria final — `analise_arquitetural` → `gpt-5.6-sol`, esforço `high`.

## Risco

- Classificação: `alto`.
- Motivos: primeira migração para `lib/features/`, dependências novas, persistência, integração externa, duas telas, controllers, navegação e concorrência de resultados assíncronos.

## Critérios observáveis

- Sem endereço salvo, a Home mostra `Novo endereço`.
- Com endereço salvo, a Home apresenta endereço completo em strings legíveis.
- Oito dígitos no CEP disparam uma consulta; quantidade diferente não dispara.
- Apenas a consulta mais recente pode atualizar o formulário.
- Strings vazias retornadas pelo ViaCEP limpam os campos mapeados anteriores.
- O número digitado permanece após o autopreenchimento.
- Salvar persiste e atualiza a Home.
- Erros de CEP/rede não fecham nem inutilizam o formulário.
- `flutter analyze` e `flutter test` terminam com sucesso.
- Não há acesso direto a HTTP/storage na camada presentation nem símbolos do contador no produto final.

## Testes previstos por slice

- Slice 1: serialização de `Endereco`, parse do ViaCEP, CEP inexistente, HTTP/JSON inválidos e storage por fake/adapter substituível.
- Slice 2: carga vazia/salva, persistência, mensagens de erro, consulta mais nova vencendo corrida, CEP incompleto invalidando resposta e ausência de notificação após descarte.
- Slice 3: estados da Home, abertura do formulário, validações, `onChanged` com oito dígitos, preenchimento inclusive vazio, preservação de número e descarte de controllers/ViewModel.
- Slice 4: composição do app, navegação completa, substituição do teste legado e execução acumulada.
- Nenhum comando de teste deve ser executado antes do slice 4.

## Contratos de tela

- Criar no slice 3: `lib/features/home/presentation/pages/home_page-contrato.md`.
- Criar no slice 3: `lib/features/home/presentation/pages/endereco_form_page-contrato.md`.
- Revisar ambos no slice 4 conforme a composição real.

## Correções pós-teste

- Falha no slice 4 gera `home-26-07-23-1-correcao_1-parte_N.md` e respectivos resumos.
- A execução que detecta falha apenas registra evidência e cria a rodada; não corrige na mesma sessão.
- Rodadas continuam sequencialmente até aprovação ou bloqueio objetivo.

## Auditoria final

- Obrigatória por risco alto.
- Deve comparar pedido, análise, prompts, resumos, código, contratos e testes.
- Deve reproduzir `flutter analyze` e `flutter test` quando viável.
- Deve salvar `.codex/prompts/home/home-26-07-23-1-auditoria.md` e emitir exatamente `VERIFICADA`, `VERIFICADA COM RESSALVAS` ou `REFUTADA`.

## Handoff

- `status_planejamento: pronto_para_execucao`
- `gerado_por: $planejamento-execucao`
- Prompt mestre: `.codex/prompts/home/home-26-07-23-1.md`
- Slices: `parte_1`, `parte_2`, `parte_3`, `parte_4`.
- Decisões pendentes: nenhuma.
