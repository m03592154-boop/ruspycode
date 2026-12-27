from ruscode.runtime import execute


def test_function_runs(capsys):
    execute("сочинить сложить(а, б):\n    пожаловать_назад а + б\nмолвить(сложить(2, 3))")
    assert capsys.readouterr().out.strip() == "5"


def test_condition_runs(capsys):
    execute("ежели Истинно:\n    молвить('Ура!')\nиначе:\n    молвить('Нет')")
    assert capsys.readouterr().out.strip() == "Ура!"
