#!/bin/bash

# Diretórios a sincronizar
DIRS=("usr3" "usr5" "usr6" "usr8" "usr9" "usr10" "usr11" "usr12" "usr13")

REMOTE_HOST="100.100.101.10"
REMOTE_BASE="/home"
LOCAL_BASE="/home"

LOG_DIR="/home/logs"
LOG_FILE="$LOG_DIR/sync_$(date +%F_%H-%M-%S).log"

# Cria diretório de log
mkdir -p "$LOG_DIR"

echo "==== INÍCIO DA SINCRONIZAÇÃO: $(date) ====" >> "$LOG_FILE"

ERROR=0

for DIR in "${DIRS[@]}"; do
    LOCAL_PATH="${LOCAL_BASE}/${DIR}/"
    REMOTE_PATH="root@svrclr:${REMOTE_BASE}/${DIR}/"

    echo "----- Sincronizando $DIR -----" >> "$LOG_FILE"

    rsync -avz \
        --delete \
        --partial \
        --stats \
        --human-readable \
        -e ssh \
        "$REMOTE_PATH" "$LOCAL_PATH" >> "$LOG_FILE" 2>&1

    RSYNC_EXIT_CODE=$?

    if [ $RSYNC_EXIT_CODE -eq 0 ]; then
        echo "[OK] $DIR sincronizado com sucesso" >> "$LOG_FILE"
    else
        echo "[ERRO] $DIR falhou (código: $RSYNC_EXIT_CODE)" >> "$LOG_FILE"
        ERROR=1
    fi

done

if [ $ERROR -eq 0 ]; then
    echo "==== SINCRONIZAÇÃO FINALIZADA COM SUCESSO: $(date) ====" >> "$LOG_FILE"
else
    echo "==== SINCRONIZAÇÃO FINALIZADA COM ERROS: $(date) ====" >> "$LOG_FILE"
fi
