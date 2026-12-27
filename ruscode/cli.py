"""Командная строка РусКода."""

from __future__ import annotations

import argparse
import sys
import traceback

from . import __version__
from .runtime import execute_file
from .translator import RusCodeSyntaxError


def main() -> int:
    parser = argparse.ArgumentParser(
        prog="ruscode",
        description="РусКодъ — программирование с достоинством, сударь.",
    )
    parser.add_argument("--version", action="version", version=f"РусКодъ {__version__}")
    parser.add_argument("file", help="путь к файлу .ruspy или .rsk")
    args = parser.parse_args()

    try:
        execute_file(args.file)
    except FileNotFoundError:
        print("Помилуйте, сударь! Таковой рукописи не сыскать.", file=sys.stderr)
        return 2
    except RusCodeSyntaxError as exc:
        print(str(exc), file=sys.stderr)
        return 2
    except SyntaxError as exc:
        line = f", строка {exc.lineno}" if exc.lineno else ""
        print(f"Сударь, в записи обнаружена синтаксическая оказия{line}: {exc.msg}", file=sys.stderr)
        return 2
    except Exception as exc:
        print(f"Батюшки! Во время исполнения приключилась беда: {exc}", file=sys.stderr)
        if sys.stderr.isatty():
            traceback.print_exc()
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
