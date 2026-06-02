class ProfileFormState {
  const ProfileFormState({
    this.isLoading = false,
    this.isUploadingPhoto = false,
    this.errorMessage,
  });

  final bool isLoading;
  final bool isUploadingPhoto;
  final String? errorMessage;

  ProfileFormState copyWith({
    bool? isLoading,
    bool? isUploadingPhoto,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ProfileFormState(
      isLoading: isLoading ?? this.isLoading,
      isUploadingPhoto: isUploadingPhoto ?? this.isUploadingPhoto,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
