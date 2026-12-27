"""Преобразование ключевых слов РусКода в синтаксис Python.

Используется стандартный токенизатор Python: слова внутри строк и комментариев
не заменяются. Это начальный транслятор; полноценный AST-парсер появится позже.
"""

from __future__ import annotations

import io
import tokenize


KEYWORDS: dict[str, str] = {
    "ежели": "if",
    "иначе": "else",
    "доколе": "while",
    "для": "for",
    "в": "in",
    "сочинить": "def",
    "сословие": "class",
    "пожаловать_назад": "return",
    "прервать": "break",
    "продолжить": "continue",
    "Истинно": "True",
    "Ложно": "False",
    "Пусто": "None",
    "и": "and",
    "или": "or",
    "не": "not",
    "есть": "is",
    "подключить": "import",
    "из": "from",
    "как": "as",
    "попробовать": "try",
    "исключение": "except",
    "наконец": "finally",
    "возбудить": "raise",
    "утвердить": "assert",
    "удалить": "del",
    "глобально": "global",
    "не_локально": "nonlocal",
    "ничего_не_делать": "pass",
    "асинхронно": "async",
    "ожидать": "await",
    "с": "with",
}


class RusCodeSyntaxError(Exception):
    """Ошибка синтаксиса РусКода с дружелюбным сообщением."""


def translate(source: str) -> str:
    """Перевести исходный текст РусКода в Python-код."""
    try:
        tokens = tokenize.generate_tokens(io.StringIO(source).readline)
        converted = []
        for token in tokens:
            if token.type == tokenize.NAME:
                token = token._replace(string=KEYWORDS.get(token.string, token.string))
            converted.append(token)
        return tokenize.untokenize(converted)
    except (tokenize.TokenError, IndentationError) as exc:
        raise RusCodeSyntaxError(
            f"Помилуйте, сударь! Не удалось разобрать строку: {exc}"
        ) from exc
