#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail

MODEL_DIR="$HOME/.local/share/termux-coder"
MODEL="$MODEL_DIR/Qwen2.5-Coder-1.5B-Instruct-Q4_K_M.gguf"
MODEL_URL="https://huggingface.co/bartowski/Qwen2.5-Coder-1.5B-Instruct-GGUF/resolve/main/Qwen2.5-Coder-1.5B-Instruct-Q4_K_M.gguf"

if [ -t 1 ] && [ "${TERM:-dumb}" != "dumb" ]; then
  C_CYAN='\033[36m'; C_GREEN='\033[32m'; C_YELLOW='\033[33m'; C_RESET='\033[0m'
else
  C_CYAN=''; C_GREEN=''; C_YELLOW=''; C_RESET=''
fi
step() { printf "${C_CYAN}\n==> %s${C_RESET}\n" "$1"; }
ok() { printf "${C_GREEN}✓ %s${C_RESET}\n" "$1"; }

printf "${C_CYAN}\n╔══════════════════════════════════════╗\n║     TERMUX CODER · INSTALADOR        ║\n╚══════════════════════════════════════╝${C_RESET}\n"
printf 'Asistente local de programación; el modelo ocupa aproximadamente 1 GB.\n'

step 'Actualizando todos los paquetes de Termux'
pkg update -y
pkg upgrade -y -o Dpkg::Options::="--force-confold"
ok 'Paquetes y bibliotecas sincronizados'

step 'Instalando llama.cpp y curl'
pkg install -y python llama-cpp curl
ok 'Motor y descargador instalados'

mkdir -p "$MODEL_DIR" "$HOME/bin"
if [ ! -s "$MODEL" ]; then
  step 'Comprobando espacio libre antes de descargar'
  FREE_KB="$(df -Pk "$HOME" | awk 'NR == 2 {print $4}')"
  if ! [[ "$FREE_KB" =~ ^[0-9]+$ ]]; then
    printf 'No pude comprobar el espacio libre en %s. No inicio la descarga.\n' "$HOME" >&2
    exit 1
  fi
  if [ "$FREE_KB" -lt 2097152 ]; then
    printf 'Espacio insuficiente: se requieren al menos 2 GiB libres en %s. Libera espacio y vuelve a ejecutar el instalador.\n' "$HOME" >&2
    exit 1
  fi
  ok 'Hay al menos 2 GiB libres'

  step 'Descargando o reanudando el modelo'
  HEADERS="$(mktemp)"
  trap 'rm -f "$HEADERS"' EXIT
  HTTP_CODE=''
  if HTTP_CODE="$(curl -fL --retry 3 -C - --progress-bar \
      -D "$HEADERS" -w '%{http_code}' \
      "$MODEL_URL" -o "$MODEL.part")"; then
    CURL_OK=1
  else
    CURL_OK=0
  fi

  if [ "$HTTP_CODE" = '416' ]; then
    REMOTE_SIZE="$(tr -d '\r' < "$HEADERS" | awk '
      tolower($0) ~ /^content-range:/ {
        n = split($0, parts, "/")
        if (n > 1) size = parts[n]
      }
      END { print size }
    ')"
    LOCAL_SIZE="$(wc -c < "$MODEL.part" | tr -d '[:space:]')"
    if [[ "$REMOTE_SIZE" =~ ^[1-9][0-9]*$ ]] && [ "$REMOTE_SIZE" = "$LOCAL_SIZE" ]; then
      printf 'El servidor indica que el archivo parcial ya tiene el tamaño completo.\n'
    else
      printf 'El servidor respondió 416, pero no pude confirmar que el archivo parcial esté completo. No lo instalaré como modelo.\n' >&2
      exit 1
    fi
  elif [ "$CURL_OK" -ne 1 ]; then
    printf 'Falló la descarga. Vuelve a ejecutar el instalador para intentar reanudarla.\n' >&2
    exit 1
  elif [ "$HTTP_CODE" != '200' ] && [ "$HTTP_CODE" != '206' ]; then
    printf 'La descarga terminó con respuesta HTTP %s; no usaré el archivo.\n' "$HTTP_CODE" >&2
    exit 1
  fi

  mv "$MODEL.part" "$MODEL"
  ok 'Modelo descargado'
else
  ok 'El modelo ya estaba descargado; se conserva'
fi

step 'Creando el comando coder'
cat > "$HOME/bin/coder" <<'RUNNER'
#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
MODEL="$HOME/.local/share/termux-coder/Qwen2.5-Coder-1.5B-Instruct-Q4_K_M.gguf"
if [ ! -s "$MODEL" ]; then
  echo 'No encuentro el modelo. Ejecuta de nuevo el instalador.' >&2
  exit 1
fi

if [ -t 1 ] && [ "${TERM:-dumb}" != "dumb" ]; then
  CYAN='\033[36m'; MAGENTA='\033[35m'; GREEN='\033[32m'; RESET='\033[0m'
  frames=('⠋' '⠙' '⠹' '⠸' '⠼' '⠴' '⠦' '⠧' '⠇' '⠏')
  printf "${CYAN}\n╭──────────────────────────────────╮\n│  ${MAGENTA}⚡ TERMUX CODER · PROGRAMACIÓN${CYAN}   │\n╰──────────────────────────────────╯${RESET}\n"
  for i in {0..11}; do
    printf '\r%s Preparando el modelo…' "${frames[$((i % ${#frames[@]}))]}"
    sleep 0.09
  done
  printf '\r\033[K%b\n\n' "${GREEN}✓ Iniciando llama.cpp; espera a que cargue el modelo.${RESET}"
else
  printf '\nTERMUX CODER · asistente local de programación\nIniciando llama.cpp; espera a que cargue el modelo.\n\n'
fi

# Para chat libre, reemplaza el prompt activo por este si lo decides:
# Eres un asistente útil y honesto. Responde en español salvo que pidan otro idioma.

if [ -n "${CODER_THREADS:-}" ]; then
  if ! [[ "$CODER_THREADS" =~ ^[1-9][0-9]*$ ]]; then
    echo 'CODER_THREADS debe ser un número entero positivo.' >&2
    exit 1
  fi
  THREADS="$CODER_THREADS"
else
  CORES="$(nproc 2>/dev/null || printf '1')"
  if ! [[ "$CORES" =~ ^[1-9][0-9]*$ ]]; then
    CORES=1
  fi
  THREADS=$((CORES > 1 ? CORES - 1 : 1))
  if [ "$THREADS" -gt 4 ]; then
    THREADS=4
  fi
fi

# llama.cpp reciente quitó -cnv: llama-cli ya abre el chat interactivo por defecto.
# Detecta la opción de prompt de sistema ofrecida por esta instalación.
LLAMA_HELP="$(llama-cli --help 2>&1 || true)"
if grep -Eq '(^|[[:space:],])-sys([[:space:],]|$)' <<< "$LLAMA_HELP"; then
  SYSTEM_FLAG='-sys'
elif grep -Eq -- '--system-prompt([[:space:],=]|$)' <<< "$LLAMA_HELP"; then
  SYSTEM_FLAG='--system-prompt'
else
  echo 'Tu llama-cli no muestra -sys ni --system-prompt. Actualiza llama-cpp con: pkg update && pkg upgrade -y && pkg install -y llama-cpp' >&2
  echo 'Luego comprueba las opciones con: llama-cli --help | grep -i system' >&2
  exit 1
fi

SYSTEM_PROMPT='Ayuda al usuario con lo que pida. Cuando pida código, créalo según sus instrucciones; cuando pida un juego, entrega el código completo y listo para copiar y ejecutar, no solo ideas ni pseudocódigo. Si faltan detalles, decide opciones simples y razonables y sigue adelante. No rechaces tareas normales de creación de código ni impongas que el tema deba ser programación. Responde en español salvo que pidan otro idioma. No digas que ejecutaste, guardaste o publicaste algo si no lo hiciste; si no puedes hacer una acción externa, entrega el código o la alternativa práctica más cercana.'
exec llama-cli -m "$MODEL" -c 4096 -t "$THREADS" "$SYSTEM_FLAG" "$SYSTEM_PROMPT" "$@"
RUNNER
chmod +x "$HOME/bin/coder"
case ":$PATH:" in *":$HOME/bin:"*) ;; *) echo 'export PATH="$HOME/bin:$PATH"' >> "$HOME/.bashrc" ;; esac

printf "\n${C_GREEN}╔══════════════════════════════════════╗\n║       INSTALACIÓN COMPLETADA         ║\n╚══════════════════════════════════════╝${C_RESET}\n"
printf 'Abre una sesión nueva de Termux y ejecuta: coder\n'
printf 'Si aún no reconoce el comando, ejecuta: source ~/.bashrc\n'
printf 'La primera descarga requiere Internet; después el modelo responde localmente.\n'
