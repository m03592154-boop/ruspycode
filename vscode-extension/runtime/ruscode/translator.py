"""Преобразование ключевых слов РусьКодъ в синтаксис Python."""
import io
import tokenize

KEYWORDS = {
    "если": "if", "иначе_если": "elif", "иначе": "else",
    "пока": "while", "для": "for", "в": "in",
    "остановить": "break", "следующий_шаг": "continue",
    "поручение": "def", "коллектив": "class", "отчитаться": "return",
    "Принято": "True", "Отклонено": "False", "Не_назначено": "None",
    "и": "and", "или": "or", "не": "not", "есть": "is",
    "подключить": "import", "из": "from", "как": "as",
    "попробовать": "try", "исключение": "except", "наконец": "finally",
    "возбудить": "raise", "утвердить": "assert", "удалить": "del",
    "глобально": "global", "не_локально": "nonlocal",
    "ничего_не_делать": "pass", "асинхронно": "async",
    "ожидать": "await", "с": "with",
    "ежели": "if", "иначе_ежели": "elif", "доколе": "while",
    "сочинить": "def", "сословие": "class", "пожаловать_назад": "return",
    "прервать": "break", "продолжить": "continue",
    "Истинно": "True", "Ложно": "False", "Пусто": "None",
}

class RusCodeSyntaxError(Exception):
    pass

def translate(source):
    try:
        tokens = tokenize.generate_tokens(io.StringIO(source).readline)
        converted = []
        for token in tokens:
            if token.type == tokenize.NAME:
                token = token._replace(string=KEYWORDS.get(token.string, token.string))
            converted.append(token)
        return tokenize.untokenize(converted)
    except (tokenize.TokenError, IndentationError) as exc:
        raise RusCodeSyntaxError(f"Помилуйте, товарищ программист! Не удалось разобрать запись: {exc}") from exc
