import SwiftUI

/// Keep the action cluster pinned when both clusters and a key fit.
struct ThumbBar: View {
    @ObservedObject var handle: EditorHandle
    @State private var showsSymbolsPage = false

    private static let codeKeys = ["Tab", "{", "}", "(", ")", "[", "]", ";", "="]
    private static let symbolKeys = ["<", ">", "\"", "'", "`", ":", "!", "&", "|", "⇤"]

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: IDETheme.minimumGap) {
                cursorCluster
                ScrollView(.horizontal, showsIndicators: false) { keyPage }
                    .frame(minWidth: IDETheme.recommendedHitTarget)
                trailingCluster
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: IDETheme.minimumGap) {
                    cursorCluster
                    trailingCluster
                    keyPage
                }
            }
        }
        .frame(height: IDETheme.recommendedHitTarget)
        .frame(maxWidth: .infinity)
        .background(IDETheme.thumbBar)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(IDETheme.border)
                .frame(height: 1)
        }
    }

    private var cursorCluster: some View {
        HStack(spacing: IDETheme.minimumGap) {
            iconButton("chevron.left", label: "Move cursor left") { handle.moveCursor(.left) }
            iconButton("chevron.up", label: "Move cursor up") { handle.moveCursor(.up) }
            iconButton("chevron.down", label: "Move cursor down") { handle.moveCursor(.down) }
            iconButton("chevron.right", label: "Move cursor right") { handle.moveCursor(.right) }
        }
        .padding(.horizontal, 2)
    }

    private var keyPage: some View {
        HStack(spacing: IDETheme.minimumGap) {
            ForEach(showsSymbolsPage ? Self.symbolKeys : Self.codeKeys, id: \.self) { key in
                keyButton(key)
            }
        }
    }

    private var trailingCluster: some View {
        HStack(spacing: IDETheme.minimumGap) {
            Button {
                Haptics.light()
                showsSymbolsPage.toggle()
            } label: {
                Text(showsSymbolsPage ? "abc" : "#+")
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .frame(width: IDETheme.recommendedHitTarget, height: IDETheme.recommendedHitTarget)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .foregroundStyle(IDETheme.azure)
            .accessibilityLabel(showsSymbolsPage ? "Show code keys" : "Show symbol keys")

            iconButton("arrow.uturn.backward", label: "Undo") {
                Haptics.medium()
                handle.undo()
            }
            iconButton("arrow.uturn.forward", label: "Redo") {
                Haptics.medium()
                handle.redo()
            }
            iconButton("keyboard.chevron.compact.down", label: "Hide keyboard") {
                Haptics.light()
                handle.dismissKeyboard()
            }
        }
        .padding(.horizontal, 2)
    }

    private func iconButton(_ systemName: String, label: String, action: @escaping () -> Void) -> some View {
        Button {
            action()
        } label: {
            Image(systemName: systemName)
                .font(.system(size: 15, weight: .semibold))
                .frame(width: IDETheme.recommendedHitTarget, height: IDETheme.recommendedHitTarget)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .foregroundStyle(IDETheme.primary)
        .accessibilityLabel(label)
    }

    private func keyButton(_ key: String) -> some View {
        Button {
            Haptics.light()
            switch key {
            case "Tab": handle.tabKey()
            case "⇤": handle.dedent()
            default: handle.insert(key)
            }
        } label: {
            Text(key)
                .font(.system(size: 16, weight: .medium, design: .monospaced))
                .ideCodingBarButton()
        }
        .buttonStyle(.plain)
        .foregroundStyle(IDETheme.primary)
        .accessibilityLabel(key == "⇤" ? "Dedent" : key)
    }
}

/// Haptics wired to the token table, and silenced from Settings (Phase 6).
enum Haptics {
    static func light() {
        guard IDESettings.hapticsEnabled else { return }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    static func medium() {
        guard IDESettings.hapticsEnabled else { return }
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    /// Build or task finished cleanly.
    static func success() {
        guard IDESettings.hapticsEnabled else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    /// Push rejected, auth failed, command exited non-zero.
    static func error() {
        guard IDESettings.hapticsEnabled else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.error)
    }
}
