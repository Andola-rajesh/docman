class SecurityState {
  const SecurityState({
    required this.initialized,
    required this.pinConfigured,
    required this.biometricAvailable,
    required this.biometricEnabled,
    required this.locked,
    this.errorMessage,
  });

  factory SecurityState.initial() {
    return const SecurityState(
      initialized: false,
      pinConfigured: false,
      biometricAvailable: false,
      biometricEnabled: false,
      locked: true,
    );
  }

  final bool initialized;
  final bool pinConfigured;
  final bool biometricAvailable;
  final bool biometricEnabled;
  final bool locked;
  final String? errorMessage;

  SecurityState copyWith({
    bool? initialized,
    bool? pinConfigured,
    bool? biometricAvailable,
    bool? biometricEnabled,
    bool? locked,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SecurityState(
      initialized: initialized ?? this.initialized,
      pinConfigured: pinConfigured ?? this.pinConfigured,
      biometricAvailable: biometricAvailable ?? this.biometricAvailable,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      locked: locked ?? this.locked,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

