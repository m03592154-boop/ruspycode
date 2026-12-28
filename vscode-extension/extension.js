const vscode = require("vscode");
const path = require("path");
const fs = require("fs");
const fsp = require("fs/promises");
const os = require("os");
const https = require("https");
const { execFile } = require("child_process");
const { promisify } = require("util");
const runFile = promisify(execFile);

const RELEASE_API = "https://api.github.com/repos/astral-sh/python-build-standalone/releases/latest";

function platformTarget() {
  if (process.platform === "darwin") return process.arch === "arm64" ? "aarch64-apple-darwin" : "x86_64-apple-darwin";
  if (process.platform === "win32" && process.arch === "x64") return "x86_64-pc-windows-msvc";
  if (process.platform === "linux" && process.arch === "x64") return "x86_64-unknown-linux-gnu";
  if (process.platform === "linux" && process.arch === "arm64") return "aarch64-unknown-linux-gnu";
  throw new Error("Для этой системы пока нет автоматической сборки Python: " + process.platform + "/" + process.arch);
}

async function download(url, destination) {
  const response = await fetch(url, { headers: { "User-Agent": "RusCode-VSCode-Extension", "Accept": "application/octet-stream" } });
  if (!response.ok) throw new Error("Не удалось скачать Python (" + response.status + ").");
  const buffer = Buffer.from(await response.arrayBuffer());
  await fsp.writeFile(destination, buffer);
}

async function ensurePython(context) {
  const target = platformTarget();
  const root = path.join(context.globalStorageUri.fsPath, "python-runtime");
  const executable = process.platform === "win32"
    ? path.join(root, "python", "python.exe")
    : path.join(root, "python", "bin", "python3.12");
  if (fs.existsSync(executable)) return executable;

  await fsp.mkdir(root, { recursive: true });
  const progress = await vscode.window.withProgress({
    location: vscode.ProgressLocation.Notification,
    title: "РусьКодъ: подготовка встроенного исполнителя",
    cancellable: false
  }, async (report) => {
    report({ message: "Получаем список доступных сборок Python…" });
    const releaseResponse = await fetch(RELEASE_API, { headers: { "User-Agent": "RusCode-VSCode-Extension" } });
    if (!releaseResponse.ok) throw new Error("Не удалось получить список сборок Python.");
    const release = await releaseResponse.json();
    const asset = (release.assets || []).find(item =>
      item.name.includes("cpython-3.12") &&
      item.name.includes(target) &&
      item.name.endsWith("install_only.tar.gz")
    );
    if (!asset) throw new Error("Не найдена подходящая сборка Python для " + target + ".");
    const archive = path.join(root, "python-runtime.tar.gz");
    report({ message: "Скачиваем Python 3.12…" });
    await download(asset.browser_download_url, archive);
    report({ message: "Распаковываем исполнитель…" });
    await runFile("tar", ["-xzf", archive, "-C", root]);
    await fsp.unlink(archive).catch(() => {});
    if (!fs.existsSync(executable)) throw new Error("Архив Python распакован, но исполняемый файл не найден.");
    return executable;
  });
  return progress;
}

function shellQuote(value) {
  if (process.platform === "win32") return '"' + value.replace(/"/g, '""') + '"';
  return "'" + value.replace(/'/g, "'\\''") + "'";
}

function activate(context) {
  const run = vscode.commands.registerCommand("ruscode.runFile", async (uri) => {
    const editor = vscode.window.activeTextEditor;
    const file = uri && uri.fsPath ? uri.fsPath : editor && editor.document.uri.fsPath;
    if (!file || !/\.(ruspy|rsk)$/i.test(file)) {
      vscode.window.showWarningMessage("Откройте файл .ruspy или .rsk перед запуском.");
      return;
    }
    if (editor && editor.document.uri.fsPath === file && editor.document.isDirty) {
      if (!(await editor.document.save())) return;
    }

    try {
      const python = await ensurePython(context);
      const runtimePath = path.join(context.extensionPath, "runtime");
      const terminal = vscode.window.createTerminal({
        name: "РусьКодъ",
        cwd: path.dirname(file),
        env: { PYTHONPATH: runtimePath }
      });
      terminal.show(true);
      terminal.sendText(shellQuote(python) + " -m ruscode " + shellQuote(file));
    } catch (error) {
      vscode.window.showErrorMessage("РусьКодъ: " + (error && error.message ? error.message : String(error)));
    }
  });

  const create = vscode.commands.registerCommand("ruscode.newFile", async () => {
    const document = await vscode.workspace.openTextDocument({
      language: "ruscode",
      content: 'доложить("Здравия желаю, мир!")\n'
    });
    await vscode.window.showTextDocument(document);
    await vscode.commands.executeCommand("workbench.action.files.saveAs");
  });

  context.subscriptions.push(run, create);
}

function deactivate() {}
module.exports = { activate, deactivate };
