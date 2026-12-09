# Termux Coder

Asistente local de programación para Termux con llama.cpp y Qwen2.5-Coder-1.5B-Instruct en GGUF Q4_K_M. El modelo ocupa alrededor de 1 GB y, una vez descargado, responde localmente.

## Instalación nueva con animación

Instala Termux desde F-Droid o desde los lanzamientos oficiales de GitHub. Evita mezclar instalaciones de distintas fuentes.

```bash
pkg update -y
pkg install python git -y
git clone https://github.com/isaacmtz123490po-arch/termux-coder.git
cd termux-coder
python isaac_installer.py
```

La animación de ISAAC MTZ es solo una intro visual. Después se ejecuta `install.sh`, que actualiza los paquetes, instala `llama-cpp` y `curl`, y descarga el modelo con el progreso real. No muestra barras inventadas por cada paquete. Si la pantalla no es una terminal interactiva, omite la animación y ejecuta directamente el instalador.

Al terminar, abre una sesión nueva de Termux y ejecuta:

```bash
coder
```

## Actualizar si ya clonaste el proyecto

```bash
cd ~/termux-coder
git pull
python isaac_installer.py
```

## Volver a empezar la descarga del modelo

Esto borra solo el modelo GGUF y la descarga parcial (~1 GB) y vuelve a descargarlo. No borra tus otros archivos:

```bash
cd ~/termux-coder
python isaac_installer.py --reset-model
```

## Si `curl` o `git` no arrancan por bibliotecas incompatibles

Primero selecciona un mirror en Termux:

```bash
termux-change-repo
```

Selecciona **Main repository**. Después sincroniza por APT y reinstala las herramientas que fallan:

```bash
apt update
apt full-upgrade
apt install --reinstall curl git python -y
```

Si te pide confirmar, acepta la actualización. Luego vuelve a la carpeta del proyecto y ejecuta el instalador. `git pull` solo sirve si `git` ya puede arrancar.

## Archivos

- `isaac_installer.py`: animación de inicio y control del reinicio opcional del modelo.
- `install.sh`: actualización real de Termux, instalación del motor y descarga del modelo.
- El modelo no va incluido en GitHub; se descarga directamente en Termux.
