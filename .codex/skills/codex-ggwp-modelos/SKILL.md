---
name: codex-ggwp-modelos
description: Orientação local para criar, alterar ou revisar models Dart no projeto teste_pacote_codex_ggwp. Use com classes de dados, imutabilidade, fromJson, toJson, copyWith, igualdade, serialização ou adaptação de contratos externos.
---

# Codex GGWP Modelos

## Contexto

O projeto ainda não possui models de domínio, classe base de entidade, parser próprio nem biblioteca de geração de código. Não presuma que esses artefatos existam.

## Fluxo

1. Ler `.codex/rules/RULE.md`, a skill Flutter geral e o contrato consumidor.
2. Confirmar a origem dos dados e os campos realmente necessários.
3. Procurar models próximos antes de definir novo padrão.
4. Colocar model específica em `lib/features/[feature]/models/`; usar `lib/core/models/` apenas para contrato genérico compartilhado comprovado.
5. Criar testes para conversões, defaults e invariantes relevantes.

## Estrutura

- Preferir campos `final` e construtor explícito.
- Implementar `fromJson`/`toJson` somente quando houver serialização real.
- Manter chaves externas na borda sem renomeá-las silenciosamente.
- Implementar `copyWith`, igualdade ou `toString` quando houver consumidor ou benefício de teste/depuração claro.
- Não criar `Parser`, `Entidade`, DTO paralelo, mapper ou gerador de código sem necessidade comprovada e escopo autorizado.
- Evitar casts frágeis; validar nulabilidade e tipos conforme o contrato externo.

## Arquitetura-alvo

- Models de feature não devem depender da camada `presentation`.
- Conversão de payload externo pode ficar na model ou em adaptador próximo à integração, conforme complexidade e reutilização.
- Não criar pastas vazias nem mover o contador atual durante uma tarefa não relacionada.

## Validação

- Rodar `dart format`, `flutter analyze` e testes específicos para models alteradas.
