import Foundation
import NIOCore
import NIOPosix
import NIOSSH

enum BetaWorkflowCases {
    static func run() async throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        WorkspaceStorage.rootOverride = root
        defer {
            WorkspaceStorage.rootOverride = nil
            try? FileManager.default.removeItem(at: root)
        }
        try sampleEdits(root)
        try await repositories()
        try await hostKeys()
        try inbox(root)
        try await erase(root)
        print("Passed sample, repository, SSH trust, inbox and credential cleanup cases")
    }

    private static func sampleEdits(_ root: URL) throws {
        let path = "Sources/EditorView.swift"
        let file = CodeFile(workspace: .sample, relativePath: path)
        let original = try file.readText()
        let base = WorkspaceStorage.digest(original)
        try file.writeText("", matching: base)
        let disk = WorkspaceStorage.workspaceDirectory(for: Workspace.sample.id).appendingPathComponent(path)
        let persisted = try Data(contentsOf: disk)
        precondition(persisted.isEmpty)
        WorkspaceStorage.rootOverride = root.appendingPathComponent("another-install")
        let pristine = try file.readText()
        precondition(pristine == original && !pristine.isEmpty)
        WorkspaceStorage.rootOverride = root
        let reopened = CodeFile(workspace: .sample, relativePath: path)
        let empty = try reopened.readText()
        precondition(empty.isEmpty)
        let emptyBase = WorkspaceStorage.digest(empty)
        try reopened.saveDraft("draft", baseDigest: emptyBase)
        let recovered = file.readDraft()
        precondition(recovered?.text == "draft" && recovered?.baseDigest == emptyBase)
        try Data("external".utf8).write(to: disk, options: .atomic)
        do {
            try file.writeText("draft", matching: emptyBase)
            preconditionFailure("overwrote an external change")
        } catch WorkspaceReadError.changed {}
        let untouched = try file.readText()
        precondition(untouched == "external" && file.readDraft()?.text == "draft")
        try file.writeText("saved", matching: WorkspaceStorage.digest(untouched))
        precondition(file.readDraft() == nil)
        let invalid = CodeFile(workspace: .sample, relativePath: "../outside")
        do {
            try invalid.writeText("invalid", matching: emptyBase)
            preconditionFailure("wrote a non-sample path")
        } catch WorkspaceReadError.fileNotFound {}
        let blocked = root.appendingPathComponent("blocked")
        try Data().write(to: blocked)
        WorkspaceStorage.rootOverride = blocked
        defer { WorkspaceStorage.rootOverride = root }
        do {
            try file.writeText("lost", matching: base)
            preconditionFailure("reported success on an unwritable root")
        } catch { precondition((error as NSError).domain == NSCocoaErrorDomain) }
    }

    private static func repositories() async throws {
        for input in ["acme/demo", "https://github.com/acme/demo.git", "git@github.com:acme/demo.git", "github.com/acme/demo/"] {
            let slug = try GitHubClient.parseRepository(input)
            precondition(slug.owner == "acme" && slug.repo == "demo")
        }
        for input in ["http://github.com/a/b", "https://github.com.invalid/a/b", "https://user@github.com/a/b", "a//b", "a/..", "a/b/c", "a/b?x", "https://github.com/a%2Fb/c"] {
            precondition((try? GitHubClient.parseRepository(input)) == nil, "accepted \(input)")
        }
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [RepositoryReplies.self]
        let signedIn = GitHubClient(token: "test-only", configuration: config)
        let repos = try await signedIn.repositories()
        precondition(repos.map(\.fullName) == ["acme/demo", "acme/other"])
        precondition(repos[1].visibility == "private" && repos[1].archived && repos[1].defaultBranch == "trunk")
        precondition(repos[1].webURL.appending(path: "settings").absoluteString == "https://github.com/acme/other/settings")
        let empty = try await GitHubClient(token: "empty", configuration: config).repositories()
        precondition(empty.isEmpty)
        do {
            _ = try await GitHubClient(token: "denied", configuration: config).repositories()
            preconditionFailure("listing failure presented as an empty list")
        } catch GitHubError.http(let status, _) { precondition(status == 401) }
        let anonymous = GitHubClient(token: nil, configuration: config)
        do {
            try await anonymous.updateRef(owner: "acme", repo: "demo", branch: "trunk", sha: "new")
            preconditionFailure("sent a write without sign-in")
        } catch GitHubError.notSignedIn {}
        try await signedIn.updateRef(owner: "acme", repo: "demo", branch: "trunk", sha: "new")
        let sync = WorkspaceSync()
        let opened = try await sync.cloneGitHub(owner: "acme", repo: "demo", branch: "", client: anonymous)
        precondition(opened.github?.branch == "trunk")
        let file = CodeFile(workspace: opened, relativePath: "file.txt")
        let text = try file.readText()
        precondition(text == "hello")
        let clean = try await sync.changes(binding: opened.github!)
        precondition(clean.isEmpty)
        try file.writeText("my edits", matching: WorkspaceStorage.digest(text))
        let pending = try await sync.changes(binding: opened.github!)
        precondition(pending.map(\.path) == ["file.txt"] && pending.first?.status == .modified)
        for archived in [false, true] {
            var library = WorkspaceLibrary.load()
            if archived { library.archiveRemote(id: opened.id); try library.persist() }
            let again = try await sync.cloneGitHub(owner: "acme", repo: "demo", branch: "trunk", client: anonymous)
            let edited = try CodeFile(workspace: again, relativePath: "file.txt").readText()
            precondition(edited == "my edits" && !WorkspaceLibrary.load().isArchived(id: opened.id))
        }
        do {
            _ = try await sync.cloneGitHub(owner: "acme", repo: "limited", branch: "", client: anonymous)
            preconditionFailure("reported success on a rate-limited clone")
        } catch GitHubError.http(let status, _) { precondition(status == 403) }
        precondition(WorkspaceLibrary.load().github.count == 1)
    }

    private static func hostKeys() async throws {
        let group = MultiThreadedEventLoopGroup(numberOfThreads: 1)
        let generated = OpenSSHKey.generate()
        let key = try NIOSSHPublicKey(openSSHPublicKey: generated.publicKey)
        guard let decoded = OpenSSHKey.privateKey(from: generated.privateKey) else {
            preconditionFailure("could not load the key generated by Connections")
        }
        precondition(String(openSSHPublicKey: decoded.publicKey) == String(openSSHPublicKey: key))
        precondition(OpenSSHKey.privateKey(from: "not a key") == nil)
        let loop = group.next()
        func verify(_ pin: String?) async throws -> String {
            let validator = SSHConnection.HostKeyValidator(expected: pin)
            let promise = loop.makePromise(of: Void.self)
            validator.validateHostKey(hostKey: key, validationCompletePromise: promise)
            try await promise.futureResult.get()
            return validator.acceptedFingerprint!
        }
        let observed: String
        do {
            _ = try await verify(nil)
            preconditionFailure("accepted an unknown host")
        } catch SSHError.untrustedHostKey(let value) { observed = value }
        do {
            _ = try await verify("SHA256:previous")
            preconditionFailure("accepted a changed key")
        } catch SSHError.hostKeyChanged(let expected, let actual) {
            precondition(expected == "SHA256:previous" && actual == observed)
        }
        let verified = try await verify(observed)
        precondition(verified == observed)
        let target = SSHBinding(host: "one.local", port: 22, username: "dev", remotePath: "/work")
        let approval = SSHBinding.Approval(target: target, fingerprint: observed, allowSharedCredential: false)
        precondition(approval.fingerprint(for: target) == observed)
        precondition(approval.fingerprint(for: SSHBinding(host: "two.local", port: 22, username: "dev", remotePath: "/work")) == nil)
        precondition(approval.fingerprint(for: SSHBinding(host: "one.local", port: 23, username: "dev", remotePath: "/work")) == nil)
        try await group.shutdownGracefully()
    }

    private static func inbox(_ root: URL) throws {
        let directory = root.appendingPathComponent("inbox")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false)
        let good = UUID(), bad = UUID()
        let record = ["id": good.uuidString, "fileName": "note.txt", "contents": Data("incoming".utf8).base64EncodedString()]
        try JSONEncoder().encode(record).write(to: directory.appendingPathComponent(good.uuidString + ".json"))
        try Data("broken".utf8).write(to: directory.appendingPathComponent(bad.uuidString + ".json"))
        let entries = try ShareInbox.items(in: directory)
        guard case .file(let item)? = entries.first(where: { $0.id == good }),
              case .unreadable? = entries.first(where: { $0.id == bad }) else { preconditionFailure("lost an inbox item") }
        let destination = root.appendingPathComponent("note.txt")
        try Data("existing".utf8).write(to: destination)
        do {
            _ = try ShareInbox.write(item, into: root)
            preconditionFailure("overwrote an existing file")
        } catch ShareInbox.Failure.destinationExists {}
        let existing = try Data(contentsOf: destination)
        precondition(existing == Data("existing".utf8))
        try ShareInbox.remove(bad, in: directory)
        let retry = try ShareInbox.items(in: directory)
        precondition(retry.map(\.id) == [good])
        let imported = try ShareInbox.write(item, into: directory)
        let contents = try Data(contentsOf: imported)
        precondition(contents == Data("incoming".utf8))
    }

    private static func erase(_ root: URL) async throws {
        let original = try Data(contentsOf: WorkspaceStorage.libraryFile)
        let broken = Data("invalid library".utf8)
        try broken.write(to: WorkspaceStorage.libraryFile)
        var cleared: [String] = []
        let issues = await CredentialErasure.run(clearSecrets: {
            cleared.append("secrets")
            throw CocoaError(.fileWriteNoPermission)
        }, clearBrowser: { cleared.append("browser") }, disconnect: { cleared.append("ssh") })
        let preserved = try Data(contentsOf: WorkspaceStorage.libraryFile)
        precondition(issues.count == 2 && preserved == broken && Set(cleared) == ["secrets", "browser", "ssh"])
        try original.write(to: WorkspaceStorage.libraryFile)
        let success = await CredentialErasure.run(clearSecrets: { cleared.append("keys") }, clearBrowser: { cleared.append("web") }, disconnect: { cleared.append("sessions") })
        let library = WorkspaceLibrary.load()
        let saved = try CodeFile(workspace: library.workspaces().first!, relativePath: "file.txt").readText()
        precondition(success.isEmpty && saved == "my edits" && Set(cleared.suffix(3)) == ["keys", "web", "sessions"])
    }
}

/// The session used by these cases never reaches the network.
private final class RepositoryReplies: URLProtocol {
    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func stopLoading() {}
    override func startLoading() {
        let url = request.url!
        precondition(url.host == "api.github.com")
        let auth = request.value(forHTTPHeaderField: "Authorization")
        if url.path != "/user/repos" && request.httpMethod != "PATCH" {
            precondition(auth == nil && request.httpMethod == "GET")
        }
        let repo = #"{"id":1,"owner":{"login":"acme"},"name":"demo","visibility":"public","archived":false,"default_branch":"trunk"}"#
        var headers = [String: String]()
        var status = 200
        let body: String
        switch url.path {
        case "/repos/acme/demo/git/refs/heads/trunk":
            precondition(request.httpMethod == "PATCH" && auth == "Bearer test-only")
            var data = request.httpBody ?? Data()
            if let stream = request.httpBodyStream {
                stream.open()
                defer { stream.close() }
                var bytes = [UInt8](repeating: 0, count: 512)
                while true {
                    let count = stream.read(&bytes, maxLength: 512)
                    if count <= 0 { break }
                    data.append(contentsOf: bytes.prefix(count))
                }
            }
            let json = try! JSONSerialization.jsonObject(with: data) as! [String: Any]
            precondition(json["force"] as? Bool == false && json["sha"] as? String == "new")
            body = "{}"
        case "/user/repos" where auth == "Bearer empty": body = "[]"
        case "/user/repos" where auth == "Bearer denied": status = 401; body = "{}"
        case "/user/repos":
            precondition(auth == "Bearer test-only")
            let page = URLComponents(url: url, resolvingAgainstBaseURL: true)?.queryItems?.first { $0.name == "page" }?.value
            if page == "2" {
                body = #"[{"id":2,"owner":{"login":"acme"},"name":"other","visibility":"private","archived":true,"default_branch":"trunk"}]"#
            } else {
                headers["Link"] = "<https://api.github.com/user/repos?page=2>; rel=\"next\""
                body = "[\(repo)]"
            }
        case "/repos/acme/demo": body = repo
        case "/repos/acme/demo/branches/trunk": body = #"{"commit":{"sha":"commit","commit":{"tree":{"sha":"tree"}}}}"#
        case "/repos/acme/demo/git/trees/tree": body = #"{"truncated":false,"tree":[{"type":"blob","mode":"100644","path":"file.txt","sha":"b6fc4c620b67d95f953a5c1c1230aaab5db5a1b0","size":5}]}"#
        case "/repos/acme/demo/git/blobs/b6fc4c620b67d95f953a5c1c1230aaab5db5a1b0": body = #"{"content":"aGVsbG8=","encoding":"base64"}"#
        case "/repos/acme/limited": status = 403; body = #"{"message":"Rate limit"}"#
        default: preconditionFailure("Unexpected GitHub request: \(url.path)")
        }
        let response = HTTPURLResponse(url: url, statusCode: status, httpVersion: nil, headerFields: headers)!
        client!.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client!.urlProtocol(self, didLoad: Data(body.utf8))
        client!.urlProtocolDidFinishLoading(self)
    }
}
