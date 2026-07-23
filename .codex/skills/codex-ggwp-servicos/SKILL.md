---
name: codex-ggwp-servicos
description: Orientação local para criar, alterar ou revisar services no projeto teste_pacote_codex_ggwp. Use quando a tarefa exigir regra reutilizável, cálculo, coordenação de repositories, transformação, ordenação, filtro ou preparação de dados fora da UI.
---

# Codex GGWP Serviços

## Contexto

O projeto ainda não possui services, repositories ou padrão de resultado. Crie um service somente quando houver responsabilidade concreta que não pertença ao widget, model ou repository.

## Fluxo

1. Ler `.codex/rules/RULE.md`, a skill Flutter geral e os consumidores.
2. Identificar a regra ou coordenação que justifica o service.
3. Manter service de feature em `lib/features/[feature]/services/`; usar `lib/core/services/` apenas para comportamento genérico compartilhado comprovado.
4. Injetar dependências pelo construtor quando isso tornar contrato e testes claros.
5. Testar regras e combinações de resultados com dados determinísticos.

## Responsabilidade

Services podem aplicar regras, calcular, ordenar, filtrar, agrupar, combinar dados e coordenar repositories. Não devem usar `BuildContext`, widgets, `Navigator`, `ScaffoldMessenger` ou estado visual.

## Regras

- Não fazer HTTP ou persistência direta quando essa responsabilidade pertencer a um repository criado pela tarefa.
- Não depender de implementação concreta quando uma abstração real já existir.
- Não introduzir `ApiResponse` ou outro wrapper herdado; seguir o contrato de erro definido pela integração atual.
- Preferir nomes que descrevam a ação ou regra; evitar `Manager`, `Helper` e `Utils` genéricos.
- Não extrair lógica trivial apenas para preencher a arquitetura-alvo.

## Validação

- Rodar `dart format`, `flutter analyze` e testes unitários específicos.
