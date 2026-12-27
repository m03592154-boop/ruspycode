const vscode = require("vscode");
const path = require("path");

function activate(context) {
  const run = vscode.commands.registerCommand("ruscode.runFile", async (uri) => {
    const editor = vscode.window.activeTextEditor;
    const file = uri && uri.fsPath ? uri.fsPath : editor && editor.document.uri.fsPath;

    if (!file || !/\.(ruspy|rsk)$/i.test(file)) {
      vscode.window.showWarningMessage("Откройте файл .ruspy или .rsk перед запуском.");
      return;
    }

    if (editor && editor.document.uri.fsPath === file && editor.document.isDirty) {
      const saved = await editor.document.save();
      if (!saved) return;
    }

    const terminal = vscode.window.createTerminal({
      name: "РусьКодъ",
      cwd: path.dirname(file)
    });
    terminal.show(true);

    const escaped = file.replace(/'/g, "'\\''");
    terminal.sendText("ruscode '" + escaped + "'");
  });

  context.subscriptions.push(run);
}

function deactivate() {}

module.exports = { activate, deactivate };