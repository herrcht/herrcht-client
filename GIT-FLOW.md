# Fluxo de Git e Releases — Herrcht Client

> **Status:** proposta em fase de teste no repositório `herrcht-client`.
>
> Este documento descreve o fluxo de desenvolvimento, lançamento e manutenção de versões. A adoção em outros repositórios depende da validação prática deste processo.

## 1. Objetivos

O fluxo separa três responsabilidades:

- `main`: linha principal do produto e origem das novas versões.
- `release/X.Y`: linha de manutenção de uma versão já lançada.
- Tags `vX.Y.Z`: marcam os commits exatos publicados como releases.

A intenção é permitir que a versão estável continue recebendo correções sem obrigar a incorporar prematuramente todo o desenvolvimento da próxima versão.

## 2. Convenção de branches

| Branch | Finalidade |
|---|---|
| `main` | Linha principal. Contém a versão mais recente aprovada e serve de origem para novos lançamentos. |
| `release/0.3` | Manutenção da série `0.3.x`. |
| `release/0.4` | Manutenção da série `0.4.x`. |
| `feature/<assunto>` | Desenvolvimento isolado de uma funcionalidade, quando necessário. |
| `fix/<assunto>` | Correção pontual antes de integrar na linha de destino. |

As branches `release/X.Y` são criadas a partir do commit da primeira release `vX.Y.0`, depois que a publicação dessa release termina com sucesso.

Não se deve reutilizar uma branch de manutenção para outra série de versão.

## 3. Convenção de tags

O formato obrigatório é:

```text
vMAJOR.MINOR.PATCH
```

Exemplos:

- `v0.3.0`: lançamento inicial da série `0.3`.
- `v0.3.1`: primeira correção da série `0.3`.
- `v0.3.2`: segunda correção da série `0.3`.
- `v0.4.0`: lançamento inicial da série `0.4`.

### Origem permitida

| Tipo de release | Tag | Commit deve pertencer a |
|---|---|---|
| Lançamento inicial | `vX.Y.0` | `main` |
| Correção/manutenção | `vX.Y.Z`, com `Z > 0` | `release/X.Y` |

O workflow valida se o commit marcado pela tag é ancestral da branch de origem esperada. Isso permite publicar um commit já integrado à branch, sem exigir que a tag esteja obrigatoriamente no HEAD mais recente.

Uma tag que não respeitar essa regra será rejeitada antes dos builds.

## 4. Fluxo de lançamento inicial

Exemplo: lançamento da versão `v0.3.0`.

1. Finalizar e revisar as alterações destinadas à versão.
2. Integrar as alterações aprovadas na `main`.
3. Confirmar que a `main` está no commit que deve ser lançado.
4. Criar e enviar a tag `v0.3.0`.
5. O GitHub Actions valida a origem da tag.
6. O pipeline executa `flutter pub get`, geração de localizações, `flutter analyze`, `flutter test` e os builds.
7. Os pacotes Web, Linux e Windows são anexados ao GitHub Release.
8. O GitHub Pages é atualizado com a versão originada da `main`.
9. Após a publicação bem-sucedida, o workflow cria `release/0.3` no mesmo commit da tag, caso a branch ainda não exista.

A branch de manutenção não é criada se os builds ou a publicação falharem.

## 5. Fluxo de manutenção

Exemplo: correção da versão `0.3.x`.

1. Partir de `release/0.3`.
2. Criar uma branch de correção, se a mudança justificar isolamento.
3. Implementar e testar a correção.
4. Integrar a correção em `release/0.3`.
5. Criar a tag `v0.3.1` no commit aprovado dessa branch.
6. Enviar a tag para o GitHub.
7. O workflow valida a origem, executa os builds e publica a nova GitHub Release.

Releases de manutenção **não atualizam o GitHub Pages**. Isso impede que a publicação de uma versão antiga substitua a versão Web principal.

A branch de manutenção continua existindo para receber novas correções da mesma série.

## 6. Próxima versão

Quando a próxima versão estiver pronta, ela é lançada a partir da `main`.

Exemplo:

```text
main
  └── v0.4.0
       └── release/0.4
```

A criação de `release/0.4` ocorre automaticamente depois da publicação bem-sucedida de `v0.4.0`.

A `release/0.3` continua independente e pode receber `v0.3.1`, `v0.3.2` etc., mesmo depois do lançamento da `v0.4.0`.

## 7. Levar correções da manutenção para a linha principal

O workflow não faz merge automático de `release/X.Y` para `main`.

Quando uma correção de manutenção também for necessária na linha principal:

1. Identificar os commits que implementam a correção.
2. Avaliar a compatibilidade com o estado atual da `main`.
3. Levar a correção para `main` por PR ou cherry-pick.
4. Executar os testes da linha principal.

Não se deve fazer merge cego de uma branch de manutenção antiga para `main`: ela pode conter contexto, arquivos ou decisões que não devem voltar para o desenvolvimento atual.

## 8. O que o pipeline executa

O workflow `.github/workflows/release.yml` é acionado por tags `v*`.

### Validação

- Confere o formato exato `vX.Y.Z`.
- Para `vX.Y.0`, verifica se o commit pertence à história da `main`.
- Para `vX.Y.Z`, com `Z > 0`, verifica se o commit pertence à história de `release/X.Y`.

### Qualidade e builds

- Instala a versão Flutter definida no workflow.
- Executa `flutter pub get`.
- Executa `flutter gen-l10n`.
- Executa `flutter analyze`.
- Executa `flutter test`.
- Constrói o Web.
- Constrói Linux x64.
- Constrói Windows x64.

### Publicação

- Publica os artefatos no GitHub Releases.
- Atualiza GitHub Pages somente para releases originadas da `main`.
- Cria a branch de manutenção somente para a primeira release `vX.Y.0`, depois da publicação.

## 9. Artefatos publicados

| Plataforma | Arquivo |
|---|---|
| Web | `herrcht-client-web.zip` |
| Linux x64 | `herrcht-client-linux-x64.tar.gz` |
| Windows x64 | `herrcht-client-windows-x64.zip` |

O pacote Web é publicado como artefato da release. Para releases da `main`, o mesmo build também é usado no deploy do GitHub Pages.

## 10. Requisitos do repositório GitHub

Verificar em **Settings → Actions → General → Workflow permissions** se o `GITHUB_TOKEN` tem permissão de leitura e escrita.

O workflow precisa conseguir:

- Criar GitHub Releases.
- Criar a branch `release/X.Y` com `git push`.
- Publicar no GitHub Pages.

Se houver rulesets ou proteção de branches, verificar se eles permitem que o `GITHUB_TOKEN` crie a branch de manutenção. Se não permitirem, ajustar a regra ou criar a branch manualmente; não remover proteções importantes apenas para fazer o pipeline passar.

O GitHub Pages deve estar configurado para publicação por **GitHub Actions**.

## 11. Substituição da tag `v0.3.0`

Como o pipeline anterior falhou e a intenção é relançar a versão já corrigida pelo novo workflow, a tag antiga precisa ser removida antes de ser criada novamente.

Antes de executar os comandos:

- Confirmar que o novo workflow já está integrado à `main`.
- Confirmar qual commit da `main` representa exatamente a versão `0.3.0`.
- Confirmar se existe uma GitHub Release associada à tag antiga. Se existir, removê-la ou verificar seu estado antes de republicar.

### 11.1 Atualizar referências remotas

```bash
git fetch origin --tags
git fetch origin main
git switch main
git pull --ff-only origin main
```

### 11.2 Remover a tag antiga

```bash
git tag -d v0.3.0
git push origin :refs/tags/v0.3.0
```

O primeiro comando remove a tag local. O segundo remove a tag remota.

### 11.3 Criar novamente a tag

Depois de confirmar que o `HEAD` da `main` é o commit correto para a release:

```bash
git tag -a v0.3.0 -m "Release v0.3.0"
git push origin v0.3.0
```

Se o commit correto não for o `HEAD` da `main`, não execute esses dois comandos sem antes posicionar a tag no commit correto. A tag deve marcar o código que realmente será publicado.

### 11.4 Acompanhar o resultado

No GitHub Actions, verificar:

- validação da origem;
- análise e testes;
- build Web;
- build Linux;
- build Windows;
- publicação do GitHub Release;
- deploy do Pages;
- criação da branch `release/0.3`.

Ao final, conferir se `release/0.3` aponta para o mesmo commit da tag `v0.3.0`.

## 12. Checklist para cada release

### Antes da tag

- [ ] Código integrado na branch de origem correta.
- [ ] Testes locais executados quando aplicável.
- [ ] Número da versão revisado.
- [ ] Commit de release identificado.
- [ ] Tag ainda não utilizada ou tag antiga removida de forma intencional.

### Depois da execução

- [ ] Validação da origem aprovada.
- [ ] `flutter analyze` aprovado.
- [ ] `flutter test` aprovado.
- [ ] Build Web aprovado.
- [ ] Build Linux aprovado.
- [ ] Build Windows aprovado.
- [ ] GitHub Release criada com os três artefatos.
- [ ] Pages atualizado, quando a release veio da `main`.
- [ ] Branch de manutenção criada, quando se trata de `vX.Y.0`.

## 13. Limites e decisões do fluxo atual

- O workflow não cria tags automaticamente.
- O workflow não faz merge automático entre branches.
- O workflow não remove tags nem releases existentes.
- O workflow não atualiza Pages em releases de manutenção.
- A branch de manutenção é criada somente depois da primeira publicação bem-sucedida.
- A branch de manutenção existente nunca é sobrescrita pelo workflow.
- A adoção deste fluxo em outros repositórios deve ocorrer somente depois de um período de teste no `herrcht-client`.

---

**Regra central:** `main` lança novas séries; `release/X.Y` mantém a série já publicada; tags identificam exatamente o código entregue.
