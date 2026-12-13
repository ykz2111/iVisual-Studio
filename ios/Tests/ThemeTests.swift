// swiftc ios/iDE/IDETheme.swift ios/Tests/ThemeTests.swift -o /tmp/ThemeTests && /tmp/ThemeTests
import Foundation

@main
struct ThemeTests {
    static func main() {
        precondition(IDEThemeName.defaultValue == .vscode)
        precondition(IDEAppearance.defaultValue == .system)
        precondition(IDEThemeName.allCases.map(\.rawValue) == ["obsidian", "oled", "vscode", "sunlight"])
        precondition(IDEAppearance.allCases.map(\.rawValue) == ["system", "dark", "light"])
        print("Theme preferences passed")
        for theme in IDEThemeName.allCases {
            for dark in [false, true] {
                checkContrast(theme, dark: dark)
            }
        }
        print("Contrast passed for all four palettes in both appearances")
    }

    static func checkContrast(_ theme: IDEThemeName, dark: Bool) {
        let p = theme.palette
        func rgb(_ color: IDESemanticColor) -> UInt32 { dark ? color.dark : color.light }
        func check(_ ink: IDESemanticColor, on surface: UInt32, _ label: String) {
            let a = luminance(rgb(ink)) + 0.05, b = luminance(surface) + 0.05
            let ratio = max(a, b) / min(a, b)
            precondition(ratio >= 4.5, "\(theme) \(dark ? "dark" : "light") \(label): \(ratio)")
        }
        check(p.onAccent, on: rgb(p.azure), "selected key")
        check(p.onAccent, on: rgb(p.emerald), "primary action")
        for ink in [p.primary, p.secondary, p.amber, p.emerald, p.coral, p.azure] {
            check(ink, on: rgb(p.chassis), "status")
        }
        for ink in [p.primary, p.violet, p.cyan, p.azure, p.emerald, p.amber, p.secondary] {
            check(ink, on: rgb(p.editorSurface), "code")
            check(ink, on: rgb(p.activeLine), "active line")
        }
    }

    static func luminance(_ rgb: UInt32) -> Double {
        func channel(_ shift: Int) -> Double {
            let c = Double((rgb >> shift) & 255) / 255
            return c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4)
        }
        return channel(16) * 0.2126 + channel(8) * 0.7152 + channel(0) * 0.0722
    }
}
