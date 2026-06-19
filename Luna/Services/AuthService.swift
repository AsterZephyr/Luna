import LocalAuthentication

actor AuthService {
    static let shared = AuthService()

    func authenticate() async -> Bool {
        let context = LAContext()
        var error: NSError?

        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            return context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error)
                ? await evaluatePolicy(context, policy: .deviceOwnerAuthentication)
                : true
        }

        return await evaluatePolicy(context, policy: .deviceOwnerAuthenticationWithBiometrics)
    }

    private func evaluatePolicy(_ context: LAContext, policy: LAPolicy) async -> Bool {
        do {
            return try await context.evaluatePolicy(policy, localizedReason: "解锁 Luna")
        } catch {
            return false
        }
    }
}
