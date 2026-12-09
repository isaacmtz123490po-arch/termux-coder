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
pkg upgrade -y
ok 'Paquetes y bibliotecas sincronizados'

step 'Instalando llama.cpp y curl'
pkg install -y python llama-cpp curl
ok 'Motor y descargador instalados'

mkdir -p "$MODEL_DIR" "$HOME/bin"
if [ ! -s "$MODEL" ]; then
  step 'Descargando el modelo (la barra indica el progreso)'
  curl -fL --retry 3 --progress-bar "$MODEL_URL" -o "$MODEL.part"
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

exec llama-cli -m "$MODEL" -c 4096 -cnv -p 'Eres Termux Coder, un asistente dedicado exclusivamente a programación y desarrollo de software. Ayudas a escribir, explicar, depurar, probar y mejorar código; das instrucciones concretas y ejemplos seguros. Si te preguntan algo ajeno a programación, di brevemente que solo ayudas con programación y redirige la consulta. Responde en español salvo que pidan otro idioma. No afirmes haber ejecutado código si no lo hiciste.' "$@"
RUNNER
chmod +x "$HOME/bin/coder"
case ":$PATH:" in *":$HOME/bin:"*) ;; *) echo 'export PATH="$HOME/bin:$PATH"' >> "$HOME/.bashrc" ;; esac

printf "\n${C_GREEN}╔══════════════════════════════════════╗\n║       INSTALACIÓN COMPLETADA         ║\n╚══════════════════════════════════════╝${C_RESET}\n"
printf 'Abre una sesión nueva de Termux y ejecuta: coder\n'
printf 'Si aún no reconoce el comando, ejecuta: source ~/.bashrc\n'
printf 'La primera descarga requiere Internet; después el modelo responde localmente.\n'
