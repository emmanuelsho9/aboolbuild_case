class PropertyFormState {
  const PropertyFormState({this.isLoading = false, this.errorMessage});

  final bool isLoading;
  final String? errorMessage;

  PropertyFormState copyWith({
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return PropertyFormState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
