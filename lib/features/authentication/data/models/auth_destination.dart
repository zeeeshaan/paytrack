/// Where the user should go after auth/session check.
enum AuthDestination {
  /// No active session — show login.
  login,

  /// Signed up but business profile not created yet.
  businessSetup,

  /// User has business profile — go to main app.
  home,
}
