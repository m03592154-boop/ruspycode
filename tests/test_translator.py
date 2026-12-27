from ruscode.translator import translate


def test_keywords_are_translated():
    source = "ежели Истинно:\n    молвить('здравия желаю')\n"
    result = translate(source)
    assert "if True:" in result
    assert "молвить" in result


def test_strings_and_comments_are_not_translated():
    source = "# если это комментарий\nтекст = 'если'\n"
    result = translate(source)
    assert "# если это комментарий" in result
    assert "'если'" in result


def test_function_and_return():
    source = "сочинить сумма(а, б):\n    пожаловать_назад а + б\n"
    result = translate(source)
    assert "def сумма" in result
    assert "return а + б" in result


def test_else_if_is_translated():
    source = "ежели Истинно:\n    молвить('да')\nиначе_ежели Ложно:\n    молвить('нет')\n"
    result = translate(source)
    assert "elif False:" in result


def test_new_thematic_keywords_are_translated():
    source = (
        "если Принято:\n"
        "    поручение привет():\n"
        "        отчитаться 'Привет, товарищ!'\n"
        "иначе_если Отклонено:\n"
        "    пока Не_назначено:\n"
        "        остановить\n"
    )
    result = translate(source)
    assert "if True:" in result
    assert "def привет():" in result
    assert "return 'Привет, товарищ!'" in result
    assert "elif False:" in result
    assert "while None:" in result
    assert "break" in result


def test_old_keywords_remain_supported():
    source = "ежели Истинно:\n    пожаловать_назад Пусто\n"
    result = translate(source)
    assert "if True:" in result
    assert "return None" in result
