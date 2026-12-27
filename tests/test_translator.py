from ruscode.translator import translate


def test_keywords_are_translated():
    source = "ежели Истинно:\n    молвить('здравия желаю')\n"
    result = translate(source)
    assert "if True:" in result
    assert "молвить" in result


def test_strings_and_comments_are_not_translated():
    source = "# ежели это комментарий\nтекст = 'ежели'\n"
    result = translate(source)
    assert "# ежели это комментарий" in result
    assert "'ежели'" in result


def test_function_and_return():
    source = "сочинить сумма(а, б):\n    пожаловать_назад а + б\n"
    result = translate(source)
    assert "def сумма" in result
    assert "return а + б" in result


def test_else_if_is_translated():
    source = "ежели Истинно:\n    молвить('да')\nиначе_ежели Ложно:\n    молвить('нет')\n"
    result = translate(source)
    assert "elif False:" in result
