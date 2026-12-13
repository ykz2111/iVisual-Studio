import SwiftUI

struct RepoManageView: View {
    let onOpenWorkspace: (Workspace) -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @State private var search = ""
    @State private var visibility = "all"
    @State private var repos: [GitHubClient.Repository] = []
    @State private var selected: GitHubClient.Repository?
    @State private var opening: GitHubClient.Repository?
    @State private var signedIn = GitHubClient.isSignedIn
    @State private var loading = false
    @State private var loadError: String?
    @State private var openError: String?

    private var filtered: [GitHubClient.Repository] {
        repos.filter { repo in
            (visibility == "all" || visibility == repo.visibility) &&
                (search.isEmpty || repo.fullName.localizedCaseInsensitiveContains(search))
        }
    }

    var body: some View {
        List {
            if !signedIn {
                Text("Sign in with GitHub to list repositories. Public repositories can also be cloned without signing in.")
                Button("Back to GitHub") { dismiss() }
                    .frame(minHeight: IDETheme.minimumHitTarget)
            } else if let opening {
                ProgressView("Opening \(opening.fullName)…")
            } else {
                if loading { ProgressView("Loading repositories…") }
                if let loadError {
                    Text(loadError).foregroundStyle(IDETheme.coral)
                    Button("Retry") { Task { await loadRepos() } }
                        .frame(minHeight: IDETheme.minimumHitTarget)
                }
                if !repos.isEmpty {
                    Picker("Visibility", selection: $visibility) {
                        ForEach(["all", "public", "private", "internal"], id: \.self) { value in
                            Text(value.capitalized).tag(value)
                        }
                    }
                    .frame(minHeight: IDETheme.minimumHitTarget)
                    let matches = filtered
                    if matches.isEmpty {
                        Text("No matching repositories. Try a different name or visibility.")
                    }
                    ForEach(matches) { repo in
                        Button { selected = repo } label: {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(repo.fullName).font(.headline).foregroundStyle(IDETheme.primary)
                                Text(details(repo)).font(.subheadline).foregroundStyle(IDETheme.secondary)
                            }
                            .frame(maxWidth: .infinity, minHeight: IDETheme.minimumHitTarget, alignment: .leading)
                            .contentShape(Rectangle())
                        }
                        .accessibilityHint("Show editor and GitHub actions")
                        .listRowBackground(IDETheme.chassis)
                    }
                } else if !loading && loadError == nil {
                    Text("No accessible repositories for this GitHub account. Pull down to refresh.")
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(IDETheme.canvas)
        .navigationTitle("Repositories")
        .navigationBarTitleDisplayMode(.inline)
        .pocketNavigationChrome()
        .searchable(text: $search, prompt: "Owner or repository")
        .refreshable { await loadRepos() }
        .task { await loadRepos() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { Task { await loadRepos() } }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Link(destination: URL(string: "https://github.com/new")!) {
                Label("New repository on GitHub", systemImage: "arrow.up.right.square")
                    .font(.body.weight(.semibold))
                    .frame(maxWidth: .infinity, minHeight: IDETheme.recommendedHitTarget)
                    .foregroundStyle(IDETheme.onAccent)
                    .background(IDETheme.azure, in: RoundedRectangle(cornerRadius: IDETheme.cardRadius))
            }
            .padding(IDETheme.pageGutter)
            .background(IDETheme.thumbBar)
        }
        .sheet(item: $selected) { repo in
            NavigationStack {
                List {
                    Section {
                        Text(repo.fullName).font(.headline).textSelection(.enabled)
                        Text(details(repo)).foregroundStyle(IDETheme.secondary)
                    }
                    Section {
                        Link("View repository", destination: repo.webURL)
                        Link("Fork repository", destination: repo.webURL.appending(path: "fork"))
                        Link("Repository settings", destination: repo.webURL.appending(path: "settings"))
                    } header: {
                        Text("On GitHub")
                    } footer: {
                        Text("Edit details, archive or delete in GitHub Settings if you have permission. These links use your browser sign-in.")
                    }
                }
                .environment(\.defaultMinListRowHeight, IDETheme.minimumHitTarget)
                .scrollContentBackground(.hidden)
                .background(IDETheme.canvas)
                .navigationTitle("Repository")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { Button("Done") { selected = nil } }
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    Button {
                        selected = nil
                        opening = repo
                    } label: {
                        Label("Open in editor", systemImage: "chevron.left.forwardslash.chevron.right")
                            .font(.body.weight(.semibold))
                            .frame(maxWidth: .infinity, minHeight: IDETheme.recommendedHitTarget)
                            .foregroundStyle(IDETheme.onAccent)
                            .background(IDETheme.azure, in: RoundedRectangle(cornerRadius: IDETheme.cardRadius))
                    }
                    .padding(IDETheme.pageGutter)
                    .background(IDETheme.thumbBar)
                }
            }
            .presentationDetents([.medium, .large])
        }
        .task(id: opening?.id) {
            guard let repo = opening else { return }
            defer { opening = nil }
            do {
                let workspace = try await WorkspaceSync.shared.cloneGitHub(
                    owner: repo.owner.login, repo: repo.name, branch: repo.defaultBranch
                )
                try Task.checkCancellation()
                Haptics.success()
                onOpenWorkspace(workspace)
            } catch {
                if !Task.isCancelled { openError = error.localizedDescription }
            }
        }
        .alert("Couldn’t open repository", isPresented: Binding(
            get: { openError != nil }, set: { if !$0 { openError = nil } }
        )) { Button("OK", role: .cancel) {} } message: { Text(openError ?? "") }
    }

    private func details(_ repo: GitHubClient.Repository) -> String {
        "\(repo.visibility.capitalized) · \(repo.defaultBranch)" + (repo.archived ? " · Archived" : "")
    }

    private func loadRepos() async {
        guard !loading, opening == nil else { return }
        signedIn = GitHubClient.isSignedIn
        guard signedIn else {
            repos = []
            selected = nil
            return
        }
        loading = true
        loadError = nil
        defer { loading = false }
        do {
            let token = try await GitHubClient.activeToken()
            let list = try await GitHubClient(token: token).repositories()
            try Task.checkCancellation()
            repos = list
            if let selected { self.selected = list.first { $0.id == selected.id } }
        } catch {
            guard !Task.isCancelled else { return }
            loadError = error.localizedDescription
        }
    }
}
