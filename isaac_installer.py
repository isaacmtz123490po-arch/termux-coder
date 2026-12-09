#!/usr/bin/env python3
"""Animación de inicio para Termux Coder y ejecución del instalador real.

Uso desde la carpeta termux-coder:
    python isaac_installer.py
    python isaac_installer.py --reset-model

La animación es visual. El trabajo real lo hace install.sh: actualiza Termux,
instala llama.cpp/curl y descarga el modelo con el progreso real de curl.
--reset-model borra únicamente el modelo GGUF descargado y su archivo parcial;
no borra conversaciones ni otros archivos personales.
"""
import argparse
import math
import random
import shutil
import subprocess
import sys
import time
from pathlib import Path

RESET = "\033[0m"
BOLD = "\033[1m"
DIM = "\033[2m"
RED = "\033[31m"
BRED = "\033[91m"
GREEN = "\033[92m"
CYAN = "\033[96m"
HIDE = "\033[?25l"
SHOW = "\033[?25h"
HOME = "\033[H"
CLEAR = "\033[2J\033[H"
CHARS = "01ABCDEFGHIJKLMNOPQRSTUVWXYZ#$%&@*+=<>/\\|"
SPINNER = "|/-\\"
FONT = {
    "I": ["███", " █ ", " █ ", " █ ", "███"],
    "S": ["████", "█   ", "████", "   █", "████"],
    "A": [" ██ ", "█  █", "████", "█  █", "█  █"],
    "C": ["████", "█   ", "█   ", "█   ", "████"],
    "M": ["█   █", "██ ██", "█ █ █", "█   █", "█   █"],
    "T": ["█████", "  █  ", "  █  ", "  █  ", "  █  "],
    "Z": ["█████", "   █ ", "  █  ", " █   ", "█████"],
}


def out(text):
    sys.stdout.write(text)
    sys.stdout.flush()


def animate():
    cols, rows = shutil.get_terminal_size((80, 24))
    width, height = max(10, cols - 1), max(5, rows - 1)
    heads = [random.uniform(-height, 0) for _ in range(width)]
    tails = [random.randint(5, max(6, height // 2)) for _ in range(width)]
    speeds = [random.uniform(0.5, 1.3) for _ in range(width)]
    spawn_end = time.time() + 2.0
    end = spawn_end + 0.8
    while time.time() < end:
        active = time.time() < spawn_end
        lines = []
        for row in range(height):
            parts = []
            previous = None
            for col in range(width):
                dist = math.floor(heads[col]) - row
                if 0 <= dist < tails[col]:
                    color = BOLD + BRED if dist == 0 else (BRED if dist < 3 else (RED if dist < tails[col] * .7 else DIM + RED))
                    if color != previous:
                        parts.append(RESET + color)
                        previous = color
                    parts.append(random.choice(CHARS))
                else:
                    parts.append(" ")
            lines.append("".join(parts))
        out(HOME + "\n".join(lines) + RESET)
        for col in range(width):
            heads[col] += speeds[col]
            if active and heads[col] - tails[col] > height:
                heads[col] = random.uniform(-10, 0)
                tails[col] = random.randint(5, max(6, height // 2))
        time.sleep(1 / 24)


def render(word):
    return ["  ".join(FONT[ch][i] for ch in word) for i in range(5)]


def show_banner():
    cols = shutil.get_terminal_size((80, 24)).columns
    width = max(10, cols - 1)
    isaac, mtz = render("ISAAC"), render("MTZ")
    if len(isaac[0]) + 4 + len(mtz[0]) <= width:
        lines = [left + "    " + right for left, right in zip(isaac, mtz)]
    else:
        lines = isaac + [""] + mtz
    lines = [line.center(width) for line in lines]
    for progress in (1.0, .8, .6, .4, .2, 0.0):
        frame = []
        for line in lines:
            rendered = ""
            for char in line:
                if char == "█" and random.random() < progress:
                    rendered += RED + random.choice(CHARS)
                elif char == "█":
                    rendered += BOLD + BRED + "█"
                else:
                    rendered += " "
            frame.append(rendered + RESET)
        out("\n".join(frame) + "\n")
        if progress:
            out(f"\033[{len(lines)}A\r")
            time.sleep(.12)


def typed(text, color, delay=.018):
    cols = shutil.get_terminal_size((80, 24)).columns
    out(" " * max(0, (cols - len(text)) // 2) + color)
    for char in text:
        out(char)
        time.sleep(delay)
    out(RESET + "\n")


def run_installer(reset_model):
    script_dir = Path(__file__).resolve().parent
    shell_installer = script_dir / "install.sh"
    if not shell_installer.is_file():
        print("No encuentro install.sh. Ejecuta este script desde la carpeta del repositorio.", file=sys.stderr)
        return 2

    model = Path.home() / ".local/share/termux-coder/Qwen2.5-Coder-1.5B-Instruct-Q4_K_M.gguf"
    partial = Path(str(model) + ".part")
    if reset_model:
        for path in (model, partial):
            try:
                path.unlink()
                print(f"Quitado: {path.name}")
            except FileNotFoundError:
                pass

    print("\nEl avance real de paquetes y descarga aparecerá abajo.\n")
    result = subprocess.run(["bash", str(shell_installer)], cwd=str(script_dir))
    if result.returncode == 0:
        print(f"\n{GREEN}✔ Instalador terminado. Abre otra sesión y ejecuta: coder{RESET}")
    else:
        print(f"\n{RED}El instalador salió con código {result.returncode}. Lee el error anterior y envíame una foto.{RESET}")
    return result.returncode


def main():
    parser = argparse.ArgumentParser(description="Animación y arranque del instalador real de Termux Coder")
    parser.add_argument("--reset-model", action="store_true", help="borra el modelo local (~1 GB) para descargarlo de nuevo")
    args = parser.parse_args()
    ansi = sys.stdout.isatty() and "TERM" in __import__("os").environ
    try:
        if ansi:
            out(HIDE + CLEAR)
            animate()
            out(CLEAR)
            show_banner()
            out("\n")
            typed("[ ACCESS GRANTED ]", BOLD + BRED)
            typed("TERMUX CODER :: by Isaac MTZ", RED, .01)
            time.sleep(.3)
            out(RESET + SHOW)
        else:
            print("TERMUX CODER :: by Isaac MTZ")
        return run_installer(args.reset_model)
    except KeyboardInterrupt:
        print("\nAnimación/interrupción recibida.")
        return 130
    finally:
        if ansi:
            out(RESET + SHOW + "\n")


if __name__ == "__main__":
    sys.exit(main())
