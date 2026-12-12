import Foundation

/// The GitHub OAuth App that signs in to Codespaces and REST Git by default.
/// It belongs to the project (named iVisual-Studio, device flow enabled), so the
/// ID is public and shipped. Users who run their own App can replace it in
/// Connections; the value is only a default for the stored field.
enum GitHubApp {
    static let oauthClientID = "Ov23litUTLB4dT0LQiBE"
}
