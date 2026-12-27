from ruscode.runtime import execute


def test_function_runs(capsys):
    execute("сочинить сложить(а, б):\n    пожаловать_назад а + б\nмолвить(сложить(2, 3))")
    assert capsys.readouterr().out.strip() == "5"


def test_condition_runs(capsys):
    execute("ежели Истинно:\n    молвить('Ура!')\nиначе:\n    молвить('Нет')")
    assert capsys.readouterr().out.strip() == "Ура!"


def test_for_range_runs(capsys):
    execute("для число в диапазон(3):\n    молвить(число)")
    assert capsys.readouterr().out.strip().splitlines() == ["0", "1", "2"]


def test_for_range_with_start_and_step(capsys):
    execute("для число в диапазон(2, 7, 2):\n    молвить(число)")
    assert capsys.readouterr().out.strip().splitlines() == ["2", "4", "6"]


def test_while_and_loop_control(capsys):
    source = (
        "счёт = 0\n"
        "доколе счёт < 6:\n"
        "    счёт = счёт + 1\n"
        "    ежели счёт == 2:\n"
        "        продолжить\n"
        "    ежели счёт == 5:\n"
        "        прервать\n"
        "    молвить(счёт)"
    )
    execute(source)
    assert capsys.readouterr().out.strip().splitlines() == ["1", "3", "4"]


def test_russian_collection_helpers(capsys):
    execute("молвить(сумма([1, 2, 3]), длина([4, 5]))")
    assert capsys.readouterr().out.strip() == "6 2"


def test_new_thematic_syntax_executes(capsys):
    source = (
        "поручение сумма_плана(числа):\n"
        "    отчитаться сумма(числа)\n"
        "если Принято:\n"
        "    доложить(сумма_плана(пятилетка(1, 4)))\n"
        "иначе:\n"
        "    доложить('План не принят')"
    )
    execute(source)
    assert capsys.readouterr().out.strip() == "6"


def test_ruspy_extension_is_accepted(tmp_path, capsys):
    program = tmp_path / "hello.ruspy"
    program.write_text('доложить("Привет!")', encoding="utf-8")
    from ruscode.runtime import execute_file

    execute_file(program)
    assert capsys.readouterr().out.strip() == "Привет!"
