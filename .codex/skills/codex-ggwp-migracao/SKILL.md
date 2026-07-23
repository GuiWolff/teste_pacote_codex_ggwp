---
name: codex-ggwp-migracao
description: Fluxo para migrar ou adaptar código, features, testes e documentação de outros projetos para teste_pacote_codex_ggwp. Use quando código externo ou legado precisar ser incorporado, renomeado ou traduzido sem carregar arquitetura, dependências ou contratos inexistentes.
---

# Codex GGWP Migração

## Objetivo

Adaptar código externo ao estado real e à arquitetura-alvo deste projeto, preservando comportamento e contratos externos sem importar pressupostos da origem.

## Fluxo

1. Ler `.codex/rules/RULE.md` e as skills do domínio afetado.
2. Inventariar origem, dependências, arquitetura, símbolos e vocabulário do trecho migrado.
3. Comparar cada dependência e componente com `pubspec.yaml` e o código ativo.
4. Montar um mapa de conversão para caminhos, imports, nomes, contratos externos e testes.
5. Migrar incrementalmente, atualizando consumidores e testes no mesmo recorte.
6. Pesquisar nomes e caminhos antigos com `rg` e justificar exceções restantes.

## Regras

- Usar `package:teste_pacote_codex_ggwp/...` somente para arquivos existentes ou criados pela própria tarefa.
- Não copiar widgets, temas, wrappers de resposta, parsers, estado reativo ou bibliotecas ausentes sem decisão explícita.
- Preservar nomes externos de payloads, APIs, rotas, assets e protocolos quando forem contratos reais.
- Para identificadores locais, seguir o vocabulário do código de destino e a linguagem definida pela tarefa; não impor tradução global automática.
- Em documentação e comunicação do projeto, usar português do Brasil.
- Não manter aliases ou wrappers transitórios depois que todos os consumidores do recorte tiverem sido migrados, salvo compatibilidade pública explicitamente necessária.
- Distinguir o estado legado atual da arquitetura-alvo `core/` + `features/`; não afirmar que a migração estrutural já aconteceu.

## Validação

- Executar busca pelos nomes, imports e caminhos antigos em `lib`, `test` e documentação afetada.
- Para mudanças Dart/Flutter, seguir `.codex/skills/codex-ggwp-flutter-dev/SKILL.md`.
- Registrar contratos externos preservados e pendências fora do escopo.
