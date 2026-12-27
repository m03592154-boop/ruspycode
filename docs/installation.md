# Установка РусКода

Сейчас РусКодъ предназначен для разработки и запуска из исходного кода. Нативный установщик macOS будет подготовлен позднее.

## Требования

- macOS с установленным Command Line Tools for Xcode.
- Python 3.10 или новее.
- Git.

Проверить Python:

```bash
python3 --version
```

## Получение исходников

```bash
git clone https://github.com/m03592154-boop/ruspycode.git
cd ruspycode
```

## Установка в режиме разработки

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install --upgrade pip
python -m pip install -e ".[dev]"
```

## Проверка установки

```bash
ruscode --version
pytest
```

## Запуск примера

```bash
ruscode examples/hello.rsk
```

Если команда `ruscode` не найдена, проверьте, активировано ли виртуальное окружение `.venv`.
