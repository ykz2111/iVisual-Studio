import SwiftUI
import UIKit

/// Software-keyboard shortcut bar for the web workspace. It is the on-screen
/// counterpart of the editor strip: sticky ⌘ ⌃ ⌥ ⇧ modifiers, then one key. Hardware
/// keyboards are not used. Keys are at least 48 pt with 8 pt gaps.
struct WebKeyBarView: View {
    @ObservedObject var controller: WebKeyController
    let onRoute: (WebKeyRoute) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ScaledMetric(relativeTo: .footnote) private var keyFontSize: CGFloat = 13

    private var keys: [KeyboardAccessoryKey] { IDESettings.accessoryKeys(for: .web) }
    private var modifiers: KeyboardModifierState { controller.modifiers }
    private var barHeight: CGFloat { max(IDETheme.recommendedHitTarget + 6, keyFontSize + 16) }

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: IDETheme.minimumGap) {
                ForEach(keys) { key in
                    keyButton(key)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 3)
        }
        .frame(height: barHeight)
        .frame(maxWidth: .infinity)
        .background(IDETheme.thumbBar)
        .overlay(alignment: .top) {
            Rectangle().fill(IDETheme.border).frame(height: 1)
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Keyboard shortcuts for the web workspace")
    }

    private func keyButton(_ key: KeyboardAccessoryKey) -> some View {
        let isActive = isArmed(key.action)
        return Button {
            tap(key)
        } label: {
            Text(key.label)
                .font(.system(size: keyFontSize, weight: .semibold, design: .monospaced))
                .padding(.horizontal, key.label.count > 2 ? 10 : 6)
                .frame(minWidth: IDETheme.recommendedHitTarget, minHeight: IDETheme.recommendedHitTarget)
                .foregroundStyle(isActive ? IDETheme.onAccent : IDETheme.primary)
                .background(
                    isActive ? IDETheme.azure : IDETheme.elevated,
                    in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(isActive ? IDETheme.azure : IDETheme.border, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(key.spokenName)
        .accessibilityAddTraits(isActive ? .isSelected : [])
        .accessibilityHint(key.isModifier ? "Applies to the next key" : "")
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.12), value: isActive)
    }

    private func tap(_ key: KeyboardAccessoryKey) {
        Haptics.light()
        if key.isModifier {
            controller.toggleModifier(key.action)
            return
        }

        // A shortcut button spends any armed modifiers. A character entered by
        // the software keyboard is intercepted separately by the page bridge.
        let armed = modifiers
        controller.clearModifiers()
        onRoute(WebKeyRouter.route(for: key.action, modifiers: armed))
    }

    private func isArmed(_ action: KeyboardAccessoryAction) -> Bool {
        switch action {
        case .meta: return modifiers.meta
        case .ctrl: return modifiers.ctrl
        case .alt: return modifiers.alt
        case .shift: return modifiers.shift
        default: return false
        }
    }

}
