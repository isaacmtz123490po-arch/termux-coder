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

La animación de ISAAC MTZ es solo una intro visual. Después se ejecuta `install.sh`, que actualiza paquetes conservando la configuración, instala `llama-cpp` y `curl`, comprueba que haya al menos 2 GiB libres, y descarga o reanuda el modelo con el progreso real.

Al terminar, abre una sesión nueva y ejecuta:

```bash
coder
```

El lanzador omite el antiguo argumento `-cnv`, que tu llama-cli rechazó. Detecta si el prompt de sistema se llama `-sys` o `--system-prompt` en la ayuda de la versión instalada, y usa un número moderado de hilos. Puedes modificarlo así:

```bash
CODER_THREADS=2 coder
```

El prompt no limita las consultas a programación y pide crear el código que el usuario solicite; para juegos, debe entregar código completo listo para copiar y ejecutar, no solo ideas. El modelo es compacto (~1 GB), por lo que la calidad y el seguimiento de instrucciones complejas pueden variar; no realiza acciones externas por sí solo.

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
apt full-upgrade -y -o Dpkg::Options::="--force-confold"
apt install --reinstall curl git python -y
```

Si `git` no puede arrancar, no podrás usar `git pull` hasta reparar el paquete.

## Archivos

- `isaac_installer.py`: animación de inicio y control del reinicio opcional del modelo.
- `install.sh`: actualización de Termux, comprobación de espacio, instalación del motor, descarga reanudable del modelo y creación del comando `coder`.
- El modelo no va incluido en GitHub; se descarga directamente en Termux.
