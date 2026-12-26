#!/bin/bash
# Sincroniza o repo com o temporalio/temporal. Ver docker/camu/README.md.
#   docker/camu/sync.sh           atualiza a main e as tags de release, e diz se há versão nova
#   docker/camu/sync.sh v1.32.4   cria camu/v1.32.4 com as nossas correções, só local
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
UP=https://github.com/temporalio/temporal.git
git remote get-url upstream >/dev/null 2>&1 || git remote add upstream "$UP"

atual=$(git ls-remote --symref origin HEAD | sed -n 's#^ref: refs/heads/camu/\([^[:space:]]*\).*#\1#p')
[ -n "$atual" ] || { echo "a branch padrão do repo deveria ser camu/vX.Y.Z" >&2; exit 1; }

# Só releases (vX.Y.Z); o upstream tem milhares de tags internas.
novas=$(comm -13 \
  <(git ls-remote --tags --refs origin | sed 's#.*refs/tags/##' | sort) \
  <(git ls-remote --tags --refs upstream | sed 's#.*refs/tags/##' | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' | sort))
git fetch -q --no-tags upstream "+refs/heads/main:refs/remotes/upstream/main" $(printf ' refs/tags/%s:refs/tags/%s' $(for t in $novas "$atual"; do echo "$t $t"; done))
# Sem força: se a main do repo tiver commit nosso, o push falha em vez de apagar.
git push -q origin refs/remotes/upstream/main:refs/heads/main $(for t in $novas; do echo "refs/tags/$t"; done)
echo "main e $(echo $novas | wc -w | tr -d ' ') tag(s) sincronizadas"
echo "em uso: $atual | última de ${atual%.*}: $(git ls-remote --tags --refs origin "refs/tags/${atual%.*}.*" | sed 's#.*refs/tags/##' | sort -V | tail -1) | última de todas: $(git ls-remote --tags --refs origin | sed 's#.*refs/tags/##' | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' | sort -V | tail -1)"

[ $# -eq 0 ] && exit 0
nova=$1
git rev-parse -q --verify "refs/tags/$nova" >/dev/null || git fetch -q --no-tags origin "refs/tags/$nova:refs/tags/$nova"
git fetch -q --no-tags origin "+refs/heads/camu/$atual:refs/remotes/origin/camu/$atual"
[ -z "$(git status --porcelain)" ] || { echo "há mudanças não commitadas" >&2; exit 1; }
git switch -q -c "camu/$nova" "$nova"
git cherry-pick "$atual..origin/camu/$atual" || {
  echo "conflito: resolva e rode 'git cherry-pick --continue' (ou --skip, se o upstream já corrigiu)" >&2; exit 1; }
echo "camu/$nova criada. Falta testar, revisar a versão no Dockerfile e enviar."
