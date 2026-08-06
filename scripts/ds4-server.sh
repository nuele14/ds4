#!/bin/bash
# Script per avviare il server HTTP ds4 (API compatibile OpenAI / Anthropic) per Mac 64 GB
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$PROJECT_DIR" || exit 1

echo "🌐 Avvio di ds4 Server HTTP (SSD Streaming)..."
exec ./ds4-server \
  -m ./ds4flash.gguf \
  --ssd-streaming \
  --ctx 32768 \
  --kv-disk-dir /tmp/ds4-kv \
  --kv-disk-space-mb 8192 \
  --power 70 \
  "$@"
