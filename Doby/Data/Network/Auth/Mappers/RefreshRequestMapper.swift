nonisolated struct RefreshRequestMapper {
    static func map(input: RefreshInput) -> RefreshRequest {
        RefreshRequest(
            refresh: input.refresh
        )
    }
}
