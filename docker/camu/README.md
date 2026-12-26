# Temporal da Camu

Fork de [temporalio/temporal](https://github.com/temporalio/temporal) com correções próprias. Mantém a
licença MIT do original (`LICENSE`). Não é uma distribuição oficial do Temporal.

| Branch | O que é |
|---|---|
| `camu/vX.Y.Z` (padrão) | a release oficial `vX.Y.Z` mais os nossos commits |
| `main` | espelho do original. **Nunca commitar aqui** |

`git log v1.32.1..camu/v1.32.1` mostra tudo o que é nosso.

## Correções

1. **Buffer do upload no GCS** do tamanho do arquivo, em vez de 16 MiB. Upstream:
   [temporalio/temporal#12412](https://github.com/temporalio/temporal/pull/12412).
2. **Histórico acima de ~2 MB arquivado inteiro no GCS.** Todas as partes iam para o mesmo arquivo e
   sobrava só a última.

Quando o upstream trouxer uma delas, use `git cherry-pick --skip` ao subir de versão.

## Atualizar

1. `docker/camu/sync.sh` atualiza a `main` e as tags de release, e mostra se há versão nova.
2. `docker/camu/sync.sh v1.32.4` cria a branch da versão nova com as nossas correções.
3. Rode `go test ./common/archiver/gcloud/...` e troque a versão em `docker/camu/Dockerfile`.
4. `git push -u origin camu/v1.32.4` e torne-a a branch padrão do repo.

Leia as notas de cada release antes: uma versão menor nova (1.33) pode exigir migração de banco.

O GitHub Actions fica **desligado**: os workflows do upstream rodariam aqui a cada push.
Este repo é público: nada de credencial, endereço interno ou dado de cliente.
