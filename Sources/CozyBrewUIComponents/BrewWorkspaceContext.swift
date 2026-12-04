import CozyBrewService

/// ワークスペース Pane に渡す読取コンテキスト（CLI Manager の `WorkspaceContext` と同型）。
@MainActor
struct BrewWorkspaceContext {
    let manager: BrewManager
    let environmentRefreshGeneration: Int
}
