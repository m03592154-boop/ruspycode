import SwiftUI
import AppKit
import UniformTypeIdentifiers

struct ContentView: View {
    @State private var source = """
# РусКодъ — программа товарищества

доложить("Добро пожаловать в РусКодъ!")

для номер в пятилетка(1, 6):
    доложить("Этап:", номер)
"""
    @State private var output = "Оболочка РусКодъ готова к работе. Нажмите F5 или ⌘R для запуска."
    @State private var currentFile: URL?
    @State private var isRunning = false

    private let bronze = Color(red: 0.72, green: 0.53, blue: 0.29)
    private let background = Color(red: 0.075, green: 0.082, blue: 0.095)

    var body: some View {
        VStack(spacing: 0) {
            titleBar
            toolbar
            Divider().overlay(bronze.opacity(0.35))

            VStack(spacing: 0) {
                editorHeader
                RusCodeTextEditor(text: $source)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color(red: 0.045, green: 0.050, blue: 0.060))
                Divider().overlay(bronze.opacity(0.25))
                shellHeader
                ScrollView {
                    Text(output.isEmpty ? " " : output)
                        .font(.system(size: 12, weight: .regular, design: .monospaced))
                        .foregroundStyle(Color(red: 0.84, green: 0.85, blue: 0.81))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .textSelection(.enabled)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                }
                .frame(height: 155)
                .background(Color(red: 0.035, green: 0.040, blue: 0.048))
            }
        }
        .background(background)
        .preferredColorScheme(.dark)
        .frame(minWidth: 850, minHeight: 620)
    }

    private var titleBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "terminal")
                .font(.system(size: 19, weight: .medium))
                .foregroundStyle(bronze)
            VStack(alignment: .leading, spacing: 2) {
                Text("РусКодъ Studio")
                    .font(.system(size: 16, weight: .semibold, design: .serif))
                    .foregroundStyle(Color(red: 0.94, green: 0.87, blue: 0.73))
                Text(currentFile?.lastPathComponent ?? "Безымянная программа.rsk")
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Circle().fill(Color(red: 0.48, green: 0.68, blue: 0.43)).frame(width: 7, height: 7)
            Text("ГОТОВ")
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .tracking(1)
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .background(Color(red: 0.09, green: 0.095, blue: 0.105))
    }

    private var toolbar: some View {
        HStack(spacing: 8) {
            Button(action: newFile) {
                Label("Новый", systemImage: "doc")
            }
            .keyboardShortcut("n", modifiers: .command)

            Button(action: openFile) {
                Label("Открыть", systemImage: "folder")
            }
            .keyboardShortcut("o", modifiers: .command)

            Button(action: saveFile) {
                Label("Сохранить", systemImage: "square.and.arrow.down")
            }
            .keyboardShortcut("s", modifiers: .command)

            Divider().frame(height: 22).padding(.horizontal, 5)

            Button(action: runProgram) {
                Label(isRunning ? "Выполняется…" : "Запустить", systemImage: "play.fill")
                    .fontWeight(.semibold)
            }
            .tint(bronze)
            .buttonStyle(.borderedProminent)
            .keyboardShortcut("r", modifiers: .command)
            .disabled(isRunning)

            Spacer()

            Text("F5 · ЗАПУСК")
                .font(.system(size: 10, weight: .medium, design: .monospaced))
                .foregroundStyle(.secondary)
        }
        .buttonStyle(.bordered)
        .controlSize(.regular)
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
        .background(Color(red: 0.065, green: 0.072, blue: 0.083))
    }

    private var editorHeader: some View {
        HStack {
            Image(systemName: "chevron.left.forwardslash.chevron.right")
                .foregroundStyle(bronze)
            Text("РЕДАКТОР")
                .tracking(1.3)
                .foregroundStyle(bronze)
            Text("·")
                .foregroundStyle(.secondary)
            Text("РусКодъ")
                .foregroundStyle(.secondary)
            Spacer()
            Text("UTF-8")
                .foregroundStyle(.secondary)
            Text("  ·  ")
                .foregroundStyle(.secondary)
            Text(".rsk")
                .foregroundStyle(.secondary)
        }
        .font(.system(size: 10, weight: .semibold, design: .monospaced))
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(Color(red: 0.08, green: 0.087, blue: 0.10))
    }

    private var shellHeader: some View {
        HStack {
            Image(systemName: "terminal.fill")
                .foregroundStyle(bronze)
            Text("ОБОЛОЧКА / ВЫВОД")
                .tracking(1.2)
                .foregroundStyle(bronze)
            Spacer()
            Button("Очистить") { output = "" }
                .buttonStyle(.plain)
                .foregroundStyle(.secondary)
                .font(.system(size: 11))
        }
        .font(.system(size: 10, weight: .semibold, design: .monospaced))
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(Color(red: 0.08, green: 0.087, blue: 0.10))
    }

    private func newFile() {
        source = ""
        currentFile = nil
        output = "Создана новая программа РусКодъ."
    }

    private func openFile() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [UTType(filenameExtension: "rsk") ?? .plainText]
        panel.allowsMultipleSelection = false
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            source = try String(contentsOf: url, encoding: .utf8)
            currentFile = url
            output = "Открыт файл: \(url.path)"
        } catch {
            output = "Не удалось открыть файл: \(error.localizedDescription)"
        }
    }

    private func saveFile() {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [UTType(filenameExtension: "rsk") ?? .plainText]
        panel.nameFieldStringValue = currentFile?.lastPathComponent ?? "Новая программа.rsk"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            try source.write(to: url, atomically: true, encoding: .utf8)
            currentFile = url
            output = "Файл сохранён: \(url.path)"
        } catch {
            output = "Не удалось сохранить файл: \(error.localizedDescription)"
        }
    }

    private func runProgram() {
        isRunning = true
        output = "Товарищи, программа передана на исполнение…"
        let code = source
        let temporaryURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("RusCode-\(UUID().uuidString).rsk")

        do {
            try code.write(to: temporaryURL, atomically: true, encoding: .utf8)
        } catch {
            output = "Не удалось подготовить файл: \(error.localizedDescription)"
            isRunning = false
            return
        }

        DispatchQueue.global(qos: .userInitiated).async {
            let process = Process()
            let pipe = Pipe()
            process.executableURL = URL(fileURLWithPath: "/bin/zsh")
            process.arguments = ["-lc", "exec ruscode \"$1\"", "RusCodeStudio", temporaryURL.path]
            process.standardOutput = pipe
            process.standardError = pipe

            do {
                try process.run()
                let data = pipe.fileHandleForReading.readDataToEndOfFile()
                process.waitUntilExit()
                let result = String(data: data, encoding: .utf8) ?? "Не удалось прочитать вывод."
                DispatchQueue.main.async {
                    if process.terminationStatus == 0 {
                        output = result.isEmpty ? "Исполнение завершено без ошибок." : result
                    } else {
                        output = result.isEmpty ? "Программа завершилась с кодом \(process.terminationStatus)." : result
                    }
                    isRunning = false
                    try? FileManager.default.removeItem(at: temporaryURL)
                }
            } catch {
                DispatchQueue.main.async {
                    output = """
Не удалось запустить РусКодъ.

Убедитесь, что движок установлен:
python3 -m pip install -e ".[dev]"

Подробности: \(error.localizedDescription)
"""
                    isRunning = false
                    try? FileManager.default.removeItem(at: temporaryURL)
                }
            }
        }
    }
}

private struct RusCodeTextEditor: NSViewRepresentable {
    @Binding var text: String

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSScrollView(frame: NSRect(x: 0, y: 0, width: 900, height: 500))
        scrollView.hasVerticalScroller = true
        scrollView.hasHorizontalScroller = true
        scrollView.autohidesScrollers = false
        scrollView.drawsBackground = true
        scrollView.backgroundColor = NSColor(red: 0.045, green: 0.050, blue: 0.060, alpha: 1)
        scrollView.borderType = .noBorder

        let textView = NSTextView(frame: NSRect(x: 0, y: 0, width: 900, height: 500))
        textView.delegate = context.coordinator
        textView.isEditable = true
        textView.isSelectable = true
        textView.isRichText = false
        textView.importsGraphics = false
        textView.allowsUndo = true
        textView.usesFindBar = true
        textView.isAutomaticQuoteSubstitutionEnabled = false
        textView.isAutomaticDashSubstitutionEnabled = false
        textView.isAutomaticTextReplacementEnabled = false
        textView.isContinuousSpellCheckingEnabled = false
        textView.font = NSFont.monospacedSystemFont(ofSize: 14, weight: .regular)
        textView.textColor = NSColor(red: 0.88, green: 0.89, blue: 0.87, alpha: 1)
        textView.insertionPointColor = NSColor(red: 0.88, green: 0.66, blue: 0.34, alpha: 1)
        textView.backgroundColor = NSColor(red: 0.045, green: 0.050, blue: 0.060, alpha: 1)
        textView.drawsBackground = true
        textView.textContainerInset = NSSize(width: 16, height: 14)
        textView.isVerticallyResizable = true
        textView.isHorizontallyResizable = false
        textView.minSize = NSSize(width: 0, height: 0)
        textView.maxSize = NSSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
        textView.autoresizingMask = [.width]
        textView.textContainer?.widthTracksTextView = true
        textView.textContainer?.containerSize = NSSize(width: 900, height: CGFloat.greatestFiniteMagnitude)
        textView.string = text
        textView.allowsDocumentBackgroundColorChange = false

        scrollView.documentView = textView
        DispatchQueue.main.async {
            textView.window?.makeFirstResponder(textView)
        }
        return scrollView
    }

    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        context.coordinator.parent = self
        guard let textView = scrollView.documentView as? NSTextView else { return }
        if textView.string != text {
            let selectedRange = textView.selectedRange()
            textView.string = text
            let length = (text as NSString).length
            let safeLocation = min(selectedRange.location, length)
            textView.setSelectedRange(NSRange(location: safeLocation, length: 0))
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    final class Coordinator: NSObject, NSTextViewDelegate {
        var parent: RusCodeTextEditor

        init(_ parent: RusCodeTextEditor) {
            self.parent = parent
        }

        func textDidChange(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else { return }
            parent.text = textView.string
        }
    }
}
