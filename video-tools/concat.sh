#!/bin/bash

BASE_DIR="/opt/video-tools"
LOG_FILE="$BASE_DIR/logs/app.log"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

SAFE_MODE=false
if [[ "$1" == "--safe" ]]; then
    SAFE_MODE=true
fi

read -e -p "Ruta donde están los videos: " INPUT_DIR

if [[ ! -d "$INPUT_DIR" ]]; then
    echo "Ruta inválida"
    exit 1
fi

mapfile -t FILES < <(ls "$INPUT_DIR"/*.mp4 2>/dev/null)

if [[ "${#FILES[@]}" -eq 0 ]]; then
    echo "No se encontraron .mp4"
    exit 1
fi

echo ""
echo "Videos encontrados:"
for i in "${!FILES[@]}"; do
    printf "%d) %s\n" $((i+1)) "$(basename "${FILES[$i]}")"
done

echo ""
read -p "Selecciona videos (ej: 1,2,3): " SELECTION

IFS=',' read -ra IDX <<< "$SELECTION"

SELECTED_FILES=()
for i in "${IDX[@]}"; do
    SELECTED_FILES+=("${FILES[$((i-1))]}")
done

read -e -p "Ruta + nombre del archivo final (.mp4): " OUTPUT_FILE

if [[ -d "$OUTPUT_FILE" ]]; then
    echo "Debes poner un archivo, no una carpeta"
    exit 1
fi

LIST_FILE="/tmp/concat_list.txt"
rm -f "$LIST_FILE"

for f in "${SELECTED_FILES[@]}"; do
    echo "file '$f'" >> "$LIST_FILE"
done

log "Iniciando FFmpeg..."

if [[ "$SAFE_MODE" == true ]]; then
    ffmpeg -f concat -safe 0 -i "$LIST_FILE" \
        -fflags +genpts \
        -c:v libx264 -preset fast -crf 18 \
        -c:a aac -b:a 192k \
        -stats \
        "$OUTPUT_FILE"
else
    ffmpeg -f concat -safe 0 -i "$LIST_FILE" \
        -c copy \
        -stats \
        "$OUTPUT_FILE"
fi

log "Finalizado: $OUTPUT_FILE"

