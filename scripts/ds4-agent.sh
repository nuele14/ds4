#!/bin/bash
# Script per avviare l'agente autonomo ds4 per Mac 64 GB
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$PROJECT_DIR" || exit 1

echo "🤖 Avvio di ds4 Agent (SSD Streaming)..."
exec ./ds4-agent \
  -m ./ds4flash.gguf \
  --ssd-streaming \
  --ctx 32768 \
  --nothink \
  --power 70 \
  "$@"
