import SwiftUI

enum GitProvider: String, CaseIterable, Hashable, Identifiable {
    case github
    case gitlab

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .github: return "GitHub"
        case .gitlab: return "GitLab"
        }
    }

    var reposTitle: String {
        switch self {
        case .github: return "Repositories"
        case .gitlab: return "Projects"
        }
    }

    var cloudWorkspaceTitle: String {
        switch self {
        case .github: return "Codespaces"
        case .gitlab: return "Workspaces"
        }
    }

    var accentColor: Color {
        switch self {
        case .github: return IDETheme.azure
        case .gitlab: return IDETheme.coral
        }
    }

    var oauthProvider: OAuthSessionStore.Provider {
        switch self {
        case .github: return .github
        case .gitlab: return .gitlab
        }
    }
}

enum CloneMode: String, CaseIterable, Hashable, Identifiable {
    case publicRepo = "Public"
    case github = "GitHub"
    case ssh = "SSH"

    var id: String { rawValue }
}

enum WelcomeRoute: Hashable {
    case providerHub(GitProvider)
    case clone(CloneMode)
    case repoManage
    case codespacesHub
}
