"""Исполнение программ РусКода поверх Python."""
from __future__ import annotations

from pathlib import Path
from typing import Any

from .translator import translate


BUILTINS = {
    # Доклад и запрос данных
    "молвить": print,
    "осведомиться": input,
    "доложить": print,
    "запросить": input,
    # Перебор и планирование
    "диапазон": range,
    "пятилетка": range,
    "перечислить": enumerate,
    "сочетать": zip,
    "обратить": reversed,
    # Коллекции
    "длина": len,
    "численность": len,
    "список": list,
    "кортеж": tuple,
    "словарь": dict,
    "множество": set,
    "отсортировать": sorted,
    "упорядочить": sorted,
    # Математика
    "сумма": sum,
    "минимум": min,
    "максимум": max,
    "модуль": abs,
    "округлить": round,
    # Преобразование типов
    "целое": int,
    "дробное": float,
    "строка": str,
    "булево": bool,
    "тип": type,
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
    if file_path.suffix.lower() not in {".rsk", ".ruspy"}:
        raise ValueError("Товарищ, извольте подать файл с расширением .rsk или .ruspy")
    source = file_path.read_text(encoding="utf-8")
    return execute(source, str(file_path))
