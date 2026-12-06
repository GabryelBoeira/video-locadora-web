---
description: Cria commit(s) em PT-BR seguindo as regras do projeto
---

Analise as mudanças atuais do repositório e crie o(s) commit(s).

## Contexto

Status e diff (apenas o que importa; os gerados já estão filtrados abaixo):

- `git status --short`
- `git diff` (não-staged) e `git diff --staged`

Orientação opcional do usuário: $ARGUMENTS

## Regras

1. **Commite apenas o que está em staged:** trabalhe sobre `git diff --staged`. Não faça `git add` de arquivos que o usuário não preparou. Se **nada** estiver staged, pare e avise que é preciso dar `git add` antes (ou, se o usuário indicou em $ARGUMENTS o que commitar, prepare só esses arquivos).
2. **Idioma:** mensagens sempre em PT-BR.
3. **Ignore arquivos gerados:** se `.idea/`, `build/`, `.gradle/`, `target/`, `node_modules/` ou binários/artefatos de build estiverem staged, remova-os do stage com `git restore --staged` antes de commitar.
4. **Separe por responsabilidade:** se o que está staged mistura assuntos distintos (ex.: infra docker vs. documentação vs. código), faça commits separados, um por tema, usando `git restore --staged`/`git add` para isolar os arquivos de cada commit (sem puxar nada que não estava staged).
5. **Sem coautoria:** NÃO adicione linha `Co-Authored-By` nem qualquer trailer de atribuição.
6. **Branch:** se estiver na branch `main`, pare e avise antes de commitar — crie/aponte uma branch primeiro.

## Formato da mensagem

Título curto no imperativo (seguindo o padrão conventional do repo quando fizer sentido: `feat(docker): ...`, `docs: ...`, `chore: ...`), seguido de corpo com um item por arquivo/classe:

```
[Título curto no imperativo]

- [Arquivo/Classe]: [o que mudou e o motivo]
- [Arquivo/Classe]: [o que mudou e o motivo]
```

## Passos

1. Rode `git status` e `git diff --staged` para ver o que está preparado. Se nada estiver staged, pare (regra 1).
2. Agrupe o que está staged por responsabilidade e decida quantos commits fazer.
3. Para cada grupo: isole os arquivos no stage e `git commit` com a mensagem no formato acima.
4. Ao final, mostre `git log --oneline -n <n>` dos commits criados.
