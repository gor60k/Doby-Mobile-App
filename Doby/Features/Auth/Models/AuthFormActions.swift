struct AuthFormActions {
    let register: () -> Void
    let login: () -> Void
    let openSignUp: () -> Void
    let openSignIn: () -> Void
    
    init(
    register: @escaping () -> Void = {},
    login: @escaping () -> Void = {},
    openSignUp: @escaping () -> Void = {},
    openSignIn: @escaping () -> Void = {}
    ) {
        self.register = register
        self.login = login
        self.openSignUp = openSignUp
        self.openSignIn = openSignIn
    }
}
