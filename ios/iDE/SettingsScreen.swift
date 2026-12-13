import SwiftUI
import WebKit

/// S13 · Settings, and the one place the Advanced webview toggle lives.
struct SettingsScreen: View {
    @Environment(\.dismiss) private var dismiss

    @AppStorage("ide.haptics.enabled") private var haptics = true
    @AppStorage("ide.appearance") private var appearance: IDEAppearance = .defaultValue
    @AppStorage("ide.theme") private var theme: IDEThemeName = .defaultValue
    @AppStorage("ide.editor.codeSize") private var codeSize = 13.5
    @AppStorage("ide.advanced.webview") private var advancedWeb = false
    @AppStorage("ide.advanced.webURL") private var webURL = ""
    @AppStorage("ide.lsp.command") private var lspCommand = ""
    @AppStorage("ide.assist.endpoint") private var assistEndpoint = ""
    @AppStorage("ide.assist.model") private var assistModel = ""
    @State private var assistKey = KeychainStore.read(KeychainStore.assistKeyAccount) ?? ""
    @State private var credentialError: String?
    @State private var isErasingCredentials = false
    @State private var confirmErase = false
    @State private var didEraseCredentials = false

    var body: some View {
        Form {
            Section("Appearance") {
                Picker("Appearance", selection: $appearance) {
                    ForEach(IDEAppearance.allCases, id: \.self) { mode in
                        Text(mode.rawValue.capitalized).tag(mode)
                    }
                }
                .listRowBackground(IDETheme.chassis)

                Picker("Theme", selection: $theme) {
                    ForEach(IDEThemeName.allCases, id: \.self) { name in
                        Text(name.title).tag(name)
                    }
                }
                .listRowBackground(IDETheme.chassis)
            }

            Section("Editor") {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Code size")
                        Spacer()
                        Text("\(Int(codeSize)) pt")
                            .font(.system(size: 13, design: .monospaced))
                            .foregroundStyle(IDETheme.secondary)
                    }
                    Slider(value: $codeSize, in: 11...20, step: 1)
                        .tint(IDETheme.azure)
                }
                .listRowBackground(IDETheme.chassis)

                Toggle(isOn: $haptics) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Haptics")
                        Text("Light on keys, success on push")
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundStyle(IDETheme.secondary)
                    }
                }
                .tint(IDETheme.emerald)
                .listRowBackground(IDETheme.chassis)

                NavigationLink {
                    KeyboardToolbarSettingsView()
                } label: {
                    Label("Keyboard toolbar", systemImage: "keyboard")
                        .frame(minHeight: IDETheme.minimumHitTarget)
                }
                .listRowBackground(IDETheme.chassis)
            }
            .font(.system(size: 15))

            Section {
                Toggle(isOn: $advancedWeb) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Web workspace")
                        Text("Remote VS Code in WebKit, never the default surface")
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundStyle(IDETheme.secondary)
                    }
                }
                .tint(IDETheme.azure)
                .listRowBackground(IDETheme.chassis)

                if advancedWeb {
                    TextField("https://host/?folder=/workspace", text: $webURL)
                        .font(.system(size: 13, design: .monospaced))
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                        .keyboardType(.URL)
                        .listRowBackground(IDETheme.chassis)
                }

                // Beta scope: the language server and lpBOT are gated off. Their fields appear only when enabled.
                if BetaScope.aiAndLanguageEnabled {
                    TextField("Language server command", text: $lspCommand)
                        .font(.system(size: 13, design: .monospaced))
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                        .listRowBackground(IDETheme.chassis)

                    TextField("https://host/v1/chat/completions", text: $assistEndpoint)
                        .font(.system(size: 13, design: .monospaced))
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                        .keyboardType(.URL)
                        .listRowBackground(IDETheme.chassis)

                    TextField("Model name", text: $assistModel)
                        .font(.system(size: 13, design: .monospaced))
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                        .listRowBackground(IDETheme.chassis)

                    SecureField("Model key (optional)", text: $assistKey)
                        .font(.system(size: 13, design: .monospaced))
                        .listRowBackground(IDETheme.chassis)
                        .onChange(of: assistKey) { _, newValue in
                            if newValue.isEmpty {
                                KeychainStore.remove(KeychainStore.assistKeyAccount)
                            } else {
                                try? KeychainStore.save(newValue, for: KeychainStore.assistKeyAccount)
                            }
                        }
                }
            } header: {
                Text("ADVANCED")
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .foregroundStyle(IDETheme.secondary)
            } footer: {
                Text(advancedFooter)
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(IDETheme.muted)
            }

            Section {
                Button(role: .destructive) {
                    confirmErase = true
                } label: {
                    Text(isErasingCredentials ? "Erasing credentials…" : "Erase stored credentials")
                        .frame(minHeight: IDETheme.recommendedHitTarget)
                }
                .disabled(isErasingCredentials)
                .listRowBackground(IDETheme.chassis)
                .confirmationDialog("Erase stored credentials on this device?", isPresented: $confirmErase, titleVisibility: .visible) {
                    Button("Erase stored credentials", role: .destructive) {
                        isErasingCredentials = true
                        Task { await eraseCredentials() }
                    }
                    Button("Cancel", role: .cancel) {}
                } message: {
                    Text("You’ll be signed out of providers and web sessions. SSH connections will close and saved host trust will be removed. Your workspace files will stay on this device.")
                }
                if didEraseCredentials {
                    Label("Credentials erased. Workspace files were kept.", systemImage: "checkmark.circle")
                        .foregroundStyle(IDETheme.secondary)
                        .listRowBackground(IDETheme.chassis)
                }
            } header: {
                Text("CREDENTIALS")
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .foregroundStyle(IDETheme.secondary)
            } footer: {
                Text("Clears provider OAuth credentials, Web IDE browser sessions, SSH host trust, and the model key. Disconnects active SSH sessions.")
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(IDETheme.muted)
            }

            Section("ABOUT") {
                LabeledContent("Version", value: Bundle.main.appVersion)
                    .listRowBackground(IDETheme.chassis)
                LabeledContent("Editor", value: "Native UIKit text view")
                    .listRowBackground(IDETheme.chassis)
                LabeledContent("SSH", value: "swift-nio-ssh")
                    .listRowBackground(IDETheme.chassis)
                LabeledContent("Fonts", value: "System mono")
                    .listRowBackground(IDETheme.chassis)
                #if DEBUG
                NavigationLink {
                    ArchitectureReviewView()
                } label: {
                    Label("Architecture review", systemImage: "doc.text")
                        .frame(minHeight: IDETheme.minimumHitTarget)
                }
                .listRowBackground(IDETheme.chassis)

                #endif
                Link(destination: URL(string: "https://ykz2111.github.io/iVisualStudio/privacy.html")!) {
                    Label("Privacy policy", systemImage: "hand.raised")
                        .frame(minHeight: IDETheme.minimumHitTarget)
                }
                .listRowBackground(IDETheme.chassis)

                #if DEBUG
                NavigationLink {
                    NextStepsView()
                } label: {
                    Label("Next steps research", systemImage: "map")
                        .frame(minHeight: IDETheme.minimumHitTarget)
                }
                .listRowBackground(IDETheme.chassis)
                #endif
            }
            .font(.system(size: 13, design: .monospaced))
            .listRowSeparatorTint(IDETheme.border)
        }
        .scrollContentBackground(.hidden)
        .background(IDETheme.canvas)
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .pocketNavigationChrome()
        .interactiveDismissDisabled(isErasingCredentials)
        .alert("Some credentials couldn’t be erased", isPresented: Binding(
            get: { credentialError != nil },
            set: { if !$0 { credentialError = nil } }
        )) {
            Button("OK", role: .cancel) { credentialError = nil }
        } message: {
            Text(credentialError ?? "")
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Done") { dismiss() }
                    .frame(minHeight: IDETheme.minimumHitTarget)
                    .disabled(isErasingCredentials)
            }
        }
    }

    private var advancedFooter: String {
        let base = "Show an HTTPS web workspace alongside your native workspaces. Web sign-in is separate from GitHub sign-in and Safari."
        return BetaScope.aiAndLanguageEnabled ? base + " lpBOT sends only the selection, to the endpoint you name." : base
    }

    private func eraseCredentials() async {
        didEraseCredentials = false
        defer { isErasingCredentials = false }
        let issues = await CredentialErasure.run(
            clearSecrets: { try await OAuthSessionStore.shared.eraseCredentials() },
            clearBrowser: {
                await WKWebsiteDataStore.default().removeData(
                    ofTypes: WKWebsiteDataStore.allWebsiteDataTypes(), modifiedSince: .distantPast
                )
            },
            disconnect: { await WorkspaceSync.shared.disconnectAllSSH() }
        )
        assistKey = ""
        if issues.isEmpty {
            didEraseCredentials = true
            Haptics.success()
        } else {
            credentialError = issues.joined(separator: "\n") + "\nTry erasing again."
            Haptics.error()
        }
    }
}

extension Bundle {
    var appVersion: String {
        let short = infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(short) (\(build))"
    }
}
