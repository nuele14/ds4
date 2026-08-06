#!/bin/bash
# Script per avviare la chat interattiva ds4 per Mac 64 GB (con SSD Streaming Auto-Budget)
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$PROJECT_DIR" || exit 1

echo "🚀 Avvio di ds4 Chat (SSD Streaming)..."
exec ./ds4 \
  -m ./ds4flash.gguf \
  --ssd-streaming \
  --ctx 32768 \
  --nothink \
  --power 70 \
  "$@"
