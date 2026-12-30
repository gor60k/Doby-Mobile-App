nonisolated struct RegisterRequestMapper {
    static func map(input: RegisterInput) -> RegisterRequest {
        RegisterRequest(
            username: input.username,
            password: input.password
        )
    }
}
