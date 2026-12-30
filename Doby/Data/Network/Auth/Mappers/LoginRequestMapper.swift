nonisolated struct LoginRequestMapper {
    static func map(input: LoginInput) -> LoginRequest {
        LoginRequest(
            username: input.username,
            password: input.password
        )
    }
}
