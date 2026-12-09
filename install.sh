#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail

MODEL_DIR="$HOME/.local/share/termux-coder"
MODEL="$MODEL_DIR/Qwen2.5-Coder-1.5B-Instruct-Q4_K_M.gguf"
MODEL_URL="https://huggingface.co/bartowski/Qwen2.5-Coder-1.5B-Instruct-GGUF/resolve/main/Qwen2.5-Coder-1.5B-Instruct-Q4_K_M.gguf"

printf '\n== Termux Coder: asistente local de programación ==\n'
printf 'Se instalará llama.cpp y se descargará un modelo GGUF (~1 GB).\n\n'
pkg update -y
pkg install -y llama-cpp curl
mkdir -p "$MODEL_DIR" "$HOME/bin"
if [ ! -s "$MODEL" ]; then
  echo 'Descargando Qwen2.5-Coder 1.5B Q4_K_M (~1 GB)...'
  curl -fL --retry 3 "$MODEL_URL" -o "$MODEL.part"
  mv "$MODEL.part" "$MODEL"
fi
cat > "$HOME/bin/coder" <<'RUNNER'
#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
MODEL="$HOME/.local/share/termux-coder/Qwen2.5-Coder-1.5B-Instruct-Q4_K_M.gguf"
if [ ! -s "$MODEL" ]; then
  echo 'No encuentro el modelo. Ejecuta de nuevo el instalador.' >&2
  exit 1
fi
exec llama-cli -m "$MODEL" -c 4096 -cnv -p 'Eres Termux Coder, un asistente dedicado exclusivamente a programación y desarrollo de software. Ayudas a escribir, explicar, depurar, probar y mejorar código; das instrucciones concretas y ejemplos seguros. Si te preguntan algo ajeno a programación, di brevemente que solo ayudas con programación y redirige la consulta. Responde en español salvo que pidan otro idioma. No afirmes haber ejecutado código si no lo hiciste.' "$@"
RUNNER
chmod +x "$HOME/bin/coder"
case ":$PATH:" in *":$HOME/bin:"*) ;; *) echo 'export PATH="$HOME/bin:$PATH"' >> "$HOME/.bashrc" ;; esac
printf '\nInstalación lista. Abre otra sesión de Termux y escribe: coder\n'
echo 'Requisitos: Termux actualizado, conexión para descargar y espacio libre para el modelo.'
