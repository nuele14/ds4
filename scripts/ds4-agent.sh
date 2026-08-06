#!/bin/bash
# Script per avviare l'agente autonomo ds4 per Mac 64 GB
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Imposta i percorsi dei kernel Metal puntando alla cartella del progetto ds4
for src in flash_attn dense moe dsv4_hc unary dsv4_kv dsv4_rope dsv4_misc argsort cpy concat get_rows sum_rows softmax repeat glu norm bin set_rows; do
  var_name="DS4_METAL_$(echo "$src" | tr '[:lower:]' '[:upper:]')_SOURCE"
  eval "export ${var_name}=\"$PROJECT_DIR/metal/${src}.metal\""
done

echo "🤖 Avvio di ds4 Agent (SSD Streaming)..."
exec "$PROJECT_DIR/ds4-agent" \
  -m "$PROJECT_DIR/ds4flash.gguf" \
  --ssd-streaming \
  --ctx 32768 \
  --nothink \
  --power 70 \
  "$@"
