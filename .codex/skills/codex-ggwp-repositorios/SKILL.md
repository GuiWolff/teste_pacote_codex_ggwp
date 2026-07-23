---
name: codex-ggwp-repositorios
description: Orientação local para criar, alterar ou revisar repositories no projeto teste_pacote_codex_ggwp. Use quando a tarefa introduzir acesso externo, persistência, HTTP, armazenamento, conversão de respostas, interfaces de dados ou fakes de integração.
---

# Codex GGWP Repositórios

## Contexto

O projeto não possui repositories, cliente HTTP, persistência, `ApiResponse` ou padrão de interface. Não invente esses contratos antes de existir uma integração real.

## Fluxo

1. Ler `.codex/rules/RULE.md`, a skill Flutter geral, models e consumidores envolvidos.
2. Confirmar a fonte externa, biblioteca disponível e contrato de erro.
3. Manter repository em `lib/features/[feature]/repositories/` na arquitetura-alvo.
4. Criar interface somente quando houver necessidade concreta de substituição, múltiplas implementações ou isolamento de testes.
5. Criar fakes determinísticos e testar parse, erros e resultados relevantes.

## Responsabilidade

Repositories podem acessar fonte externa, montar requisições, converter payloads e expor resultados ao domínio. Não devem usar `BuildContext`, mostrar UI, navegar ou alterar estado visual.

## Regras

- Usar a biblioteca já configurada no projeto; adicionar dependência somente quando a tarefa autorizar e justificar.
- Não impor prefixo `I`, classe `ApiResponse`, helpers ou formato de erro herdados.
- Manter interface e implementação próximas quando uma interface for necessária.
- Tornar falhas esperadas explícitas por exceção tipada, resultado selado ou padrão local que venha a ser adotado; não misturar estratégias silenciosamente.
- Decodificar texto e JSON conforme o contrato real e testar entradas inválidas.
- Não promover repository específico de domínio para `core/` apenas por reutilização potencial.

## Validação

- Rodar `dart format`, `flutter analyze` e testes específicos da integração.
- Não fazer chamadas reais de rede em testes unitários.
