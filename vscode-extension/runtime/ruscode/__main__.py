"""Запуск файла РусьКодъ."""
import argparse
import sys
import traceback
from pathlib import Path
from .translator import translate, RusCodeSyntaxError

BUILTINS = {
    "молвить": print, "осведомиться": input, "доложить": print, "запросить": input,
    "диапазон": range, "пятилетка": range, "перечислить": enumerate,
    "сочетать": zip, "обратить": reversed, "длина": len, "численность": len,
    "список": list, "кортеж": tuple, "словарь": dict, "множество": set,
    "отсортировать": sorted, "упорядочить": sorted, "сумма": sum,
    "минимум": min, "максимум": max, "модуль": abs, "округлить": round,
    "целое": int, "дробное": float, "строка": str, "булево": bool, "тип": type,
}

def main():
    parser = argparse.ArgumentParser(prog="РусьКодъ")
    parser.add_argument("file")
    args = parser.parse_args()
    file_path = Path(args.file)
    if file_path.suffix.lower() not in {".rsk", ".ruspy"}:
        print("Поддерживаются только файлы .rsk и .ruspy", file=sys.stderr)
        return 2
    try:
        source = file_path.read_text(encoding="utf-8")
        code = compile(translate(source), str(file_path), "exec")
        namespace = {"__name__": "__main__", "__file__": str(file_path), **BUILTINS}
        exec(code, namespace)
        return 0
    except FileNotFoundError:
        print("Помилуйте, сударь! Таковой рукописи не сыскать.", file=sys.stderr)
        return 2
    except (RusCodeSyntaxError, SyntaxError) as exc:
        print(f"Сударь, ошибка записи: {exc}", file=sys.stderr)
        return 2
    except Exception as exc:
        print(f"Батюшки! Во время исполнения приключилась беда: {exc}", file=sys.stderr)
        traceback.print_exc()
        return 1

if __name__ == "__main__":
    raise SystemExit(main())
