#!/bin/bash

# Diretórios a sincronizar
DIRS=("usr3" "usr5" "usr6" "usr8" "usr9" "usr10" "usr11" "usr12" "usr13")

REMOTE_HOST="100.100.101.10"
REMOTE_BASE="/home"
LOCAL_BASE="/home"
LOG_DIR="/home/logs"
LOG_FILE="$LOG_DIR/sync_log.txt"

# Cria o diretório de logs se não existir
mkdir -p "$LOG_DIR"

# Início do log
echo "==== Sincronização iniciada em $(date) ====" >> "$LOG_FILE"

for DIR in "${DIRS[@]}"; do
    LOCAL_PATH="$LOCAL_BASE/$DIR/"
    REMOTE_PATH="root@$REMOTE_HOST:$REMOTE_BASE/$DIR/"

    echo "Sincronizando $DIR..." >> "$LOG_FILE"

    # RSYNC COM TRATAMENTO PARA ARQUIVOS DINÂMICOS
    rsync -avz -e ssh \
    --update \
    --partial \
    --timeout=300 \
    --ignore-errors \
    --exclude="*/mvob/*" \
    "$REMOTE_PATH" "$LOCAL_PATH" >> "$LOG_FILE" 2>&1

    RET=$?

    # Tratamento inteligente do retorno
    if [ $RET -eq 0 ]; then
        echo "[$DIR] Sucesso" >> "$LOG_FILE"

    elif [ $RET -eq 23 ]; then
        echo "[$DIR] Concluído com avisos (arquivos em uso ou modificados durante cópia)" >> "$LOG_FILE"

    else
        echo "[$DIR] ERRO (código $RET)" >> "$LOG_FILE"
    fi

done

# Fim do log
echo "==== Sincronização finalizada em $(date) ====" >> "$LOG_FILE"
