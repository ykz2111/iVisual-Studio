import Foundation

enum IDEAppearance: String, CaseIterable, Hashable {
    case system, dark, light

    static let defaultValue: Self = .system
}

/// The native picker is independent of the browser Studio's surface previews.
enum IDEThemeName: String, CaseIterable, Hashable {
    case obsidian, oled, vscode, sunlight

    static let defaultValue: Self = .vscode

    var title: String {
        switch self {
        case .obsidian: return "Machined Obsidian"
        case .oled: return "OLED True-Black"
        case .vscode: return "VS Code Dark+"
        case .sunlight: return "Outdoor High-Contrast"
        }
    }
}

extension IDEThemeName {
    var palette: IDEPalette {
        switch self {
        case .obsidian: return .obsidian
        case .oled: return .oled
        case .vscode: return .vscode
        case .sunlight: return .sunlight
        }
    }
}

/// The SVG generator and native views share the same RGB pairs. For adaptive
/// iOS greys the light sample is used only for the static artwork.
struct IDESemanticColor {
    enum SystemLight {
        case background, grouped, row, fill, label, secondaryLabel
    }

    let dark: UInt32
    let light: UInt32
    let systemLight: SystemLight?

    init(_ dark: UInt32, light: UInt32, system: SystemLight? = nil) {
        self.dark = dark
        self.light = light
        self.systemLight = system
    }
}

/// One theme's resolved palette: every semantic colour the app paints with.
struct IDEPalette {
    let editorSurface, canvas, chassis, elevated, thumbBar, onAccent: IDESemanticColor
    let primary, secondary, muted: IDESemanticColor
    let azure, vscode, cyan, emerald, violet, amber, coral: IDESemanticColor

    var activeLine: IDESemanticColor {
        semantic(blend(editorSurface.dark, toward: azure.dark, amount: 0.14),
                 light: blend(editorSurface.light, toward: azure.light, amount: 0.14))
    }
}

// MARK: - Palette construction helpers

private func semantic(_ dark: UInt32, light: UInt32, system: IDESemanticColor.SystemLight? = nil) -> IDESemanticColor {
    IDESemanticColor(dark, light: light, system: system)
}

private func blend(_ rgb: UInt32, toward target: UInt32, amount: Double) -> UInt32 {
    func channel(_ shift: Int) -> UInt32 {
        let a = Double((rgb >> shift) & 255)
        let b = Double((target >> shift) & 255)
        return UInt32((a + (b - a) * amount).rounded()) << shift
    }
    return channel(16) | channel(8) | channel(0)
}

/// Keep the theme hues while giving small text enough contrast on tinted rows.
private func inkPair(_ dark: UInt32, light: UInt32, lift: Double = 0, shade: Double = 0.12) -> IDESemanticColor {
    semantic(blend(dark, toward: 0xFFFFFF, amount: lift),
             light: blend(light, toward: 0x000000, amount: shade))
}

extension IDEPalette {
    static let obsidian = brand(blackCanvas: false)
    static let oled = brand(blackCanvas: true)

    private static func brand(blackCanvas: Bool) -> IDEPalette {
        func accent(_ rgb: UInt32, darkLift: Double = 0) -> IDESemanticColor {
            inkPair(rgb, light: rgb, lift: darkLift, shade: 0.56)
        }
        return IDEPalette(
            editorSurface: semantic(0x000000, light: 0xFFFFFF, system: .background),
            canvas: semantic(blackCanvas ? 0x000000 : 0x05080E, light: 0xF5F5F5, system: .grouped),
            chassis: semantic(blackCanvas ? 0x05080E : 0x0A0F18, light: 0xFFFFFF, system: .row),
            elevated: semantic(blackCanvas ? 0x0A0F18 : 0x111926, light: 0xE4E6EB, system: .fill),
            thumbBar: semantic(blackCanvas ? 0x0E1520 : 0x131E2E, light: 0xFFFFFF, system: .row),
            onAccent: semantic(0x000000, light: 0xFFFFFF),
            primary: semantic(0xF4F9FD, light: 0x000000, system: .label),
            secondary: semantic(blackCanvas ? 0x93A9BE : 0x9BB0C5, light: 0x5A6672),
            muted: semantic(0x64748B, light: 0x8A8A8A, system: .secondaryLabel),
            azure: accent(0x38BDF8),
            vscode: accent(0x007ACC),
            cyan: accent(0x14F1D9),
            emerald: accent(0x34D399),
            // Keep keyword text above 4.5:1 on the active line's azure wash.
            violet: accent(0xA855F7, darkLift: 0.02),
            amber: accent(0xFBBF24),
            coral: accent(0xFC6D26)
        )
    }

    /// VS Code Dark+ (and Light+ in light appearance), with the editor token
    /// hues the real theme uses for keywords, types, numbers and errors.
    static let vscode = IDEPalette(
        editorSurface: semantic(0x1E1E1E, light: 0xFFFFFF),
        canvas: semantic(0x181818, light: 0xF5F5F5),
        chassis: semantic(0x252526, light: 0xF3F3F3),
        elevated: semantic(0x2D2D30, light: 0xE4E6EB),
        thumbBar: semantic(0x333333, light: 0xE4E6EB),
        onAccent: semantic(0x000000, light: 0xFFFFFF),
        primary: semantic(0xD4D4D4, light: 0x3B3B3B),
        secondary: inkPair(0x8E949E, light: 0x6F6F6F, lift: 0.10),
        muted: semantic(0x6A6A6A, light: 0x8A8A8A),
        azure: inkPair(0x3794FF, light: 0x0066BF, lift: 0.10),
        vscode: semantic(0x007ACC, light: 0x005A9E),
        cyan: inkPair(0x22D3EE, light: 0x0891B2, shade: 0.24),
        emerald: inkPair(0x4EC9B0, light: 0x0F8A6E, shade: 0.18),
        violet: semantic(0xC586C0, light: 0x953D8C),
        amber: inkPair(0xDCDCAA, light: 0x8F7A00, shade: 0.18),
        coral: inkPair(0xF14C4C, light: 0xC93030, lift: 0.24)
    )

    /// Outdoor High-Contrast: white on black, inverted in light appearance.
    static let sunlight = IDEPalette(
        editorSurface: semantic(0x000000, light: 0xFFFFFF),
        canvas: semantic(0x000000, light: 0xFFFFFF),
        chassis: semantic(0x0E0E0E, light: 0xEEF1F4),
        elevated: semantic(0x161616, light: 0xDDE3E9),
        thumbBar: semantic(0x1C1C1C, light: 0xDDE3E9),
        onAccent: semantic(0x000000, light: 0xFFFFFF),
        primary: semantic(0xFFFFFF, light: 0x000000),
        secondary: semantic(0xDCE3EB, light: 0x2A3440),
        muted: semantic(0x9AA6B2, light: 0x5A6672),
        azure: inkPair(0x5AC8FF, light: 0x0072D6),
        vscode: semantic(0x33B1FF, light: 0x005A9E),
        cyan: inkPair(0x2CF1E4, light: 0x007A8A),
        emerald: inkPair(0x5CF0A8, light: 0x0A7A4A),
        violet: semantic(0xC48CFF, light: 0x7A2FB8),
        amber: inkPair(0xFFCC4D, light: 0x9A6A00),
        coral: inkPair(0xFF7A45, light: 0xC24A10)
    )
}

#if canImport(UIKit)
import SwiftUI
import UIKit

extension IDEAppearance {
    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .dark: return .dark
        case .light: return .light
        }
    }
}

extension IDESemanticColor {
    private func ink(_ rgb: UInt32) -> UIColor {
        UIColor(red: CGFloat(rgb >> 16) / 255, green: CGFloat((rgb >> 8) & 255) / 255,
                blue: CGFloat(rgb & 255) / 255, alpha: 1)
    }

    var uiColor: UIColor {
        let lightInk: UIColor
        switch systemLight {
        case .background: lightInk = .systemBackground
        case .grouped: lightInk = .systemGroupedBackground
        case .row: lightInk = .secondarySystemGroupedBackground
        case .fill: lightInk = .tertiarySystemFill
        case .label: lightInk = .label
        case .secondaryLabel: lightInk = .secondaryLabel
        case nil: lightInk = ink(light)
        }
        let darkInk = ink(dark)
        return UIColor { traits in
            (traits.userInterfaceStyle == .dark ? darkInk : lightInk).resolvedColor(with: traits)
        }
    }

    var color: Color { Color(uiColor: uiColor) }
}

/// Native SwiftUI equivalents of the canonical values in brand/tokens.css,
/// resolved against the theme selected in Settings (IDESettings.theme).
enum IDETheme {
    static var editorSurface: Color { current.editorSurface.color }
    static var canvas: Color { current.canvas.color }
    static var chassis: Color { current.chassis.color }
    static var elevated: Color { current.elevated.color }
    static var thumbBar: Color { current.thumbBar.color }
    static var onAccent: Color { current.onAccent.color }

    static var primary: Color { current.primary.color }
    static var secondary: Color { current.secondary.color }
    static var muted: Color { current.muted.color }

    static var azure: Color { current.azure.color }
    static var vscode: Color { current.vscode.color }
    static var cyan: Color { current.cyan.color }
    static var emerald: Color { current.emerald.color }
    static var violet: Color { current.violet.color }
    static var amber: Color { current.amber.color }
    static var coral: Color { current.coral.color }

    // Derived structural borders using existing ink tokens (no new hexes).
    static var border: Color { secondary.opacity(0.18) }
    static var borderStrong: Color { secondary.opacity(0.28) }

    static let pageGutter: CGFloat = 16
    static let cardRadius: CGFloat = 14
    static let groupRadius: CGFloat = 18
    static let iconTileRadius: CGFloat = 12
    static let iconTileSize: CGFloat = 40
    static let rowHeight: CGFloat = 68
    static let buttonHeight: CGFloat = 54
    static let minimumHitTarget: CGFloat = 44
    static let recommendedHitTarget: CGFloat = 48
    static let minimumGap: CGFloat = 8
    static let codeSize: CGFloat = 13.5

    // Track palette reads in SwiftUI bodies without resetting the navigation
    // stack, dismissing Settings, or replacing a live editor on another iPad window.
    // The conformance synthesized by @Observable must name this type at file scope.
    @Observable fileprivate final class Selection {
        var palette = IDESettings.theme.palette
    }

    private static let selection = Selection()
    private static var current: IDEPalette { selection.palette }

    @MainActor
    static func configureAppearance(for theme: IDEThemeName) {
        selection.palette = theme.palette
        let nav = UINavigationBarAppearance()
        nav.configureWithOpaqueBackground()
        nav.backgroundColor = UIColor(canvas)
        nav.shadowColor = UIColor(border)
        nav.titleTextAttributes = [.foregroundColor: UIColor(primary)]
        nav.largeTitleTextAttributes = [.foregroundColor: UIColor(primary)]
        UINavigationBar.appearance().standardAppearance = nav
        UINavigationBar.appearance().scrollEdgeAppearance = nav
        UINavigationBar.appearance().compactAppearance = nav
        UINavigationBar.appearance().tintColor = UIColor(azure)

        UITableView.appearance().backgroundColor = UIColor(canvas)
        UITableView.appearance().separatorColor = UIColor(border)
        UICollectionView.appearance().backgroundColor = UIColor(canvas)

        UISegmentedControl.appearance().backgroundColor = UIColor(chassis)
        UISegmentedControl.appearance().selectedSegmentTintColor = UIColor(azure)
        UISegmentedControl.appearance().setTitleTextAttributes(
            [.foregroundColor: UIColor(secondary)],
            for: .normal
        )
        UISegmentedControl.appearance().setTitleTextAttributes(
            [.foregroundColor: UIColor(onAccent)],
            for: .selected
        )
    }
}

struct PocketIconTile: View {
    let systemImage: String
    var color: Color = IDETheme.azure

    var body: some View {
        Image(systemName: systemImage)
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(color)
            .frame(width: IDETheme.iconTileSize, height: IDETheme.iconTileSize)
            .background(
                IDETheme.elevated,
                in: RoundedRectangle(cornerRadius: IDETheme.iconTileRadius, style: .continuous)
            )
    }
}

struct PocketEmptyStateCard: View {
    let title: String
    let systemImage: String
    let description: String

    var body: some View {
        VStack(spacing: 12) {
            PocketIconTile(systemImage: systemImage, color: IDETheme.azure)
            Text(title)
                .font(.headline)
                .foregroundStyle(IDETheme.primary)
            Text(description)
                .font(.subheadline)
                .foregroundStyle(IDETheme.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
        .padding(.horizontal, 20)
        .background(
            IDETheme.chassis,
            in: RoundedRectangle(cornerRadius: IDETheme.groupRadius, style: .continuous)
        )
        .overlay(
            RoundedRectangle(cornerRadius: IDETheme.groupRadius, style: .continuous)
                .stroke(IDETheme.border, lineWidth: 1)
        )
    }
}

extension View {
    func pocketNavigationChrome() -> some View {
        self
            .tint(IDETheme.azure)
            .toolbarBackground(IDETheme.canvas, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
    }

    func pocketCard(radius: CGFloat = IDETheme.groupRadius) -> some View {
        self
            .background(IDETheme.chassis, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .stroke(IDETheme.border, lineWidth: 1)
            )
    }

    func ideThumbTarget(minWidth: CGFloat = IDETheme.minimumHitTarget, height: CGFloat = IDETheme.recommendedHitTarget) -> some View {
        self
            .frame(minWidth: minWidth, minHeight: height)
            .contentShape(Rectangle())
    }

    func ideCodingBarButton() -> some View {
        self
            .frame(width: IDETheme.recommendedHitTarget, height: IDETheme.recommendedHitTarget)
            .background(IDETheme.elevated, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(IDETheme.border, lineWidth: 1)
            )
            .contentShape(Rectangle())
    }
}

extension EnvironmentValues {
    @Entry var ideTheme: IDEThemeName = .defaultValue
}
#endif
