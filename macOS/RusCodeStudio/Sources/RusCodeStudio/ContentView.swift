import SwiftUI
import AppKit

struct ContentView: View {
    @State private var source = """
молвить("Добро пожаловать в РусКодъ!")

для число в диапазон(1, 6):
    молвить("Число:", число)
"""
    @State private var output = "Здесь появятся результат выполнения и сообщения об ошибках."
    @State private var currentFile: URL?
    @State private var isRunning = false

    private let parchment = Color(red: 0.055, green: 0.060, blue: 0.070)
    private let editorSurface = Color(red: 0.035, green: 0.040, blue: 0.048)
    private let bronze = Color(red: 0.66, green: 0.49, blue: 0.27)

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider().overlay(bronze.opacity(0.35))
            HStack(spacing: 0) {
                editor
                Divider().overlay(bronze.opacity(0.25))
                console
                    .frame(minWidth: 260, idealWidth: 320)
            }
        }
        .background(parchment)
        .preferredColorScheme(.dark)
    }

    private var header: some View {
        HStack(spacing: 12) {
            Image(systemName: "scroll")
                .font(.system(size: 23))
                .foregroundStyle(bronze)
            VStack(alignment: .leading, spacing: 2) {
                Text("РусКодъ Studio")
                    .font(.system(size: 18, weight: .semibold, design: .serif))
                    .foregroundStyle(Color(red: 0.92, green: 0.84, blue: 0.68))
                Text(currentFile?.lastPathComponent ?? "Новый документ · .rsk")
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button(action: openFile) {
                Label("Открыть", systemImage: "folder")
            }
            .buttonStyle(.bordered)
            Button(action: saveFile) {
                Label("Сохранить", systemImage: "square.and.arrow.down")
            }
            .buttonStyle(.bordered)
            Button(action: runProgram) {
                Label(isRunning ? "Исполняется…" : "Запустить", systemImage: "play.fill")
                    .fontWeight(.semibold)
            }
            .tint(bronze)
            .buttonStyle(.borderedProminent)
            .disabled(isRunning)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 13)
        .background(Color(red: 0.075, green: 0.080, blue: 0.092))
    }

    private var editor: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("ИСХОДНЫЙ КОД")
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .tracking(1.4)
                .foregroundStyle(bronze)
            RusCodeTextEditor(text: $source)
                .background(editorSurface)
                .clipShape(RoundedRectangle(cornerRadius: 9))
                .overlay {
                    RoundedRectangle(cornerRadius: 9)
                        .stroke(Color.white.opacity(0.075), lineWidth: 1)
                        .allowsHitTesting(false)
                }
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var console: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("ЖУРНАЛ ИСПОЛНЕНИЯ")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .tracking(1.2)
                    .foregroundStyle(bronze)
                Spacer()
                Button("Очистить") { output = "" }
                    .font(.system(size: 11))
                    .buttonStyle(.plain)
                    .foregroundStyle(.secondary)
            }
            ScrollView {
                Text(output)
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundStyle(Color(red: 0.83, green: 0.82, blue: 0.75))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .textSelection(.enabled)
                    .padding(10)
            }
            .background(editorSurface)
            .clipShape(RoundedRectangle(cornerRadius: 9))
            .overlay {
                RoundedRectangle(cornerRadius: 9)
                    .stroke(Color.white.opacity(0.075), lineWidth: 1)
                    .allowsHitTesting(false)
            }
        }
        .padding(14)
    }

    private func openFile() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.init(filenameExtension: "rsk")!]
        panel.allowsMultipleSelection = false
        if panel.runModal() == .OK, let url = panel.url {
            do {
                source = try String(contentsOf: url, encoding: .utf8)
                currentFile = url
            } catch {
                output = "Не удалось открыть файл: \(error.localizedDescription)"
            }
        }
    }

    private func saveFile() {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.init(filenameExtension: "rsk")!]
        panel.nameFieldStringValue = currentFile?.lastPathComponent ?? "Новая программа.rsk"
        if panel.runModal() == .OK, let url = panel.url {
            do {
                try source.write(to: url, atomically: true, encoding: .utf8)
                currentFile = url
                output = "Файл сохранён: \(url.path)"
            } catch {
                output = "Не удалось сохранить файл: \(error.localizedDescription)"
            }
        }
    }

    private func runProgram() {
        isRunning = true
        output = "Сударь, программа отправлена на исполнение…"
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
            process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
            process.arguments = ["ruscode", temporaryURL.path]
            process.standardOutput = pipe
            process.standardError = pipe

            do {
                try process.run()
                let data = pipe.fileHandleForReading.readDataToEndOfFile()
                process.waitUntilExit()
                let text = String(data: data, encoding: .utf8) ?? "Не удалось прочитать вывод."
                DispatchQueue.main.async {
                    output = text.isEmpty ? "Исполнение завершено. Код возврата: \(process.terminationStatus)" : text
                    isRunning = false
                    try? FileManager.default.removeItem(at: temporaryURL)
                }
            } catch {
                DispatchQueue.main.async {
                    output = """
Не удалось запустить команду ruscode.

Установи движок РусКодъ и убедись, что команда доступна приложению:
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
        let scrollView = NSScrollView()
        scrollView.hasVerticalScroller = true
        scrollView.hasHorizontalScroller = true
        scrollView.autohidesScrollers = true
        scrollView.drawsBackground = false
        scrollView.borderType = .noBorder

        let textView = NSTextView()
        textView.delegate = context.coordinator
        textView.isEditable = true
        textView.isSelectable = true
        textView.isRichText = false
        textView.allowsUndo = true
        textView.usesFindBar = true
        textView.isAutomaticQuoteSubstitutionEnabled = false
        textView.isAutomaticDashSubstitutionEnabled = false
        textView.isAutomaticTextReplacementEnabled = false
        textView.font = NSFont.monospacedSystemFont(ofSize: 14, weight: .regular)
        textView.textColor = NSColor(red: 0.84, green: 0.86, blue: 0.89, alpha: 1)
        textView.insertionPointColor = NSColor(red: 0.82, green: 0.65, blue: 0.39, alpha: 1)
        textView.backgroundColor = NSColor(red: 0.035, green: 0.040, blue: 0.048, alpha: 1)
        textView.textContainerInset = NSSize(width: 14, height: 14)
        textView.isVerticallyResizable = true
        textView.isHorizontallyResizable = false
        textView.autoresizingMask = [.width]
        textView.textContainer?.widthTracksTextView = true
        textView.string = text

        scrollView.documentView = textView
        return scrollView
    }

    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        guard let textView = scrollView.documentView as? NSTextView else { return }
        if textView.string != text {
            let selectedRange = textView.selectedRange()
            textView.string = text
            let safeLocation = min(selectedRange.location, (text as NSString).length)
            textView.setSelectedRange(NSRange(location: safeLocation, length: 0))
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    final class Coordinator: NSObject, NSTextViewDelegate {
        private var parent: RusCodeTextEditor

        init(_ parent: RusCodeTextEditor) {
            self.parent = parent
        }

        func textDidChange(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else { return }
            parent.text = textView.string
        }
    }
}
