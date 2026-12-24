#!/bin/bash
# OpenJarvis Quick Start Script
# Autostart (Task Scheduler) veya terminalden calistirmak icin

cd "$(dirname "$0")"

# API key'leri bir .env dosyasindan yukle.
# Varsayilan: depo kokundeki .env (gitignore'lu). Baska bir yol kullanmak
# icin JARVIS_ENV_FILE degiskenini ver:
#   JARVIS_ENV_FILE=~/gizli/jarvis.env ./start-jarvis.sh
ENV_FILE="${JARVIS_ENV_FILE:-.env}"
# "." egik cizgi icermeyen bir operandi PATH'te arar, bu yuzden ./ ekle.
case "$ENV_FILE" in
    */*) ;;
    *) ENV_FILE="./$ENV_FILE" ;;
esac
if [ -f "$ENV_FILE" ]; then
    echo "[env] $ENV_FILE yukleniyor"
    set -a
    # shellcheck disable=SC1090
    . "$ENV_FILE"
    set +a
else
    echo "[env] $ENV_FILE bulunamadi, ortam degiskenleri oldugu gibi kullanilacak"
fi

ENGINE="${JARVIS_ENGINE:-cloud}"
MODEL="${JARVIS_MODEL:-claude-sonnet-4-6}"
PORT="${JARVIS_PORT:-8000}"

echo "=== OpenJarvis Starting ==="
echo "  Engine: $ENGINE"
echo "  Model:  $MODEL"
echo "  Port:   $PORT"
echo ""

# uv sync sonrasi croniter ve Rust modulu kayboluyor — her baslatmada kontrol et
echo "[pre-flight] Checking croniter..."
if ! uv run python -c "import croniter" 2>/dev/null; then
    echo "[pre-flight] croniter eksik, kuruluyor..."
    uv pip install croniter 2>&1
fi

echo "[pre-flight] Checking openjarvis-rust..."
if ! uv run python -c "import openjarvis_rust" 2>/dev/null; then
    echo "[pre-flight] openjarvis-rust eksik, build ediliyor..."
    PYO3_USE_ABI3_FORWARD_COMPATIBILITY=1 uv run maturin develop -m rust/crates/openjarvis-python/Cargo.toml 2>&1
fi

echo "[pre-flight] OK"
echo ""

uv run jarvis serve \
    --host 127.0.0.1 \
    --port "$PORT" \
    -e "$ENGINE" \
    -m "$MODEL" \
    -a react
