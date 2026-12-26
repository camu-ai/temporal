# Imagem oficial do servidor com só o binário trocado: 1.32.1 + ChunkSize no
# archiver GCS (temporalio/temporal#12412). Sai de uso quando o upstream tiver a correção.
FROM temporalio/server:1.32.1
COPY --chmod=755 temporal-server /usr/local/bin/temporal-server
