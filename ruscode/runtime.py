"""Исполнение программ РусКода поверх Python."""

from __future__ import annotations

from pathlib import Path
from typing import Any

from .translator import translate


BUILTINS = {
    "молвить": print,
    "осведомиться": input,
}


def execute(source: str, filename: str = "<строка РусКода>") -> dict[str, Any]:
    """Выполнить исходный код в отдельном пространстве имён.

    ВНИМАНИЕ: как и обычный Python, РусКодъ исполняет произвольный код.
    Запускайте только программы, которым доверяете.
    """
    python_source = translate(source)
    namespace: dict[str, Any] = {"__name__": "__main__", "__file__": filename}
    namespace.update(BUILTINS)
    compiled = compile(python_source, filename, "exec")
    exec(compiled, namespace)
    return namespace


def execute_file(path: str | Path) -> dict[str, Any]:
    file_path = Path(path)
    if file_path.suffix != ".rsk":
        raise ValueError("Сударь, извольте подать файл с расширением .rsk")
    source = file_path.read_text(encoding="utf-8")
    return execute(source, str(file_path))
