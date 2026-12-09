# Termux Coder

Asistente local enfocado en programación para Termux, con llama.cpp y Qwen2.5-Coder-1.5B-Instruct en GGUF Q4_K_M. El modelo se descarga al teléfono (~1 GB); no se envían tus prompts a un servicio remoto. El modelo es pequeño para funcionar en Android: la velocidad y calidad dependen de la RAM y el procesador.

## Instalar

1. Instala Termux desde F-Droid o los lanzamientos oficiales de GitHub; evita mezclar Termux y complementos de distintas fuentes.
2. En Termux, clona el repositorio y ejecuta:

```sh
pkg install git -y
git clone https://github.com/isaacmtz123490po-arch/termux-coder.git
cd termux-coder
bash install.sh
```

3. Abre una sesión nueva y escribe `coder`.

El instalador actualiza y sincroniza los paquetes de Termux antes de instalar `llama-cpp` y `curl`; esto evita errores por bibliotecas antiguas. Si una instalación anterior se detuvo al descargar, vuelve a ejecutar `bash install.sh`. La instalación muestra etapas con marcas de verificación y una barra de progreso durante la descarga. Al ejecutar `coder`, aparece un breve indicador animado en color antes de abrir el chat. La primera instalación usa Internet y descarga el modelo de Hugging Face (~1 GB); después, la inferencia funciona localmente sin conexión. Mantén Termux abierto y en primer plano; Android puede cerrar procesos si se queda sin memoria. Si el teléfono se queda sin memoria, esta versión no será adecuada para ese dispositivo.

## Reinstalar/actualizar

```sh
cd ~/termux-coder
git pull
bash install.sh
```

## Contenido

- `install.sh`: instala llama.cpp, obtiene el modelo y crea el comando `coder`.
- El modelo no se incluye en Git: se descarga en el teléfono durante la instalación.

Modelo: [Qwen2.5-Coder-1.5B-Instruct-GGUF](https://huggingface.co/bartowski/Qwen2.5-Coder-1.5B-Instruct-GGUF). Motor: [llama.cpp](https://github.com/ggml-org/llama.cpp).
