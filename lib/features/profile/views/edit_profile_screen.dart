import 'package:adool_build/core/providers/firebase_providers.dart';
import 'package:adool_build/core/theme/app_colors.dart';
import 'package:adool_build/features/auth/widgets/auth_buttons.dart';
import 'package:adool_build/features/auth/widgets/auth_text_field.dart';
import 'package:adool_build/features/profile/controllers/profile_controller.dart';
import 'package:adool_build/features/profile/models/profile_form_state.dart';
import 'package:adool_build/features/profile/models/user_profile.dart';
import 'package:adool_build/features/profile/widgets/profile_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

class EditProfileScreen extends ConsumerWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(userProfileProvider);
    final formState = ref.watch(profileControllerProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Edit Profile',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        centerTitle: true,
      ),
      body: profileAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const Center(child: Text('Failed to load profile.')),
        data: (profile) {
          if (profile == null) {
            return const Center(
              child: Text('Please sign in to edit your profile.'),
            );
          }

          return _EditProfileForm(
            key: ValueKey(
              '${profile.uid}_${profile.fullName}_${profile.photoUrl ?? ''}',
            ),
            profile: profile,
            formState: formState,
          );
        },
      ),
    );
  }
}

class _EditProfileForm extends ConsumerStatefulWidget {
  const _EditProfileForm({
    super.key,
    required this.profile,
    required this.formState,
  });

  final UserProfile profile;
  final ProfileFormState formState;

  @override
  ConsumerState<_EditProfileForm> createState() => _EditProfileFormState();
}

class _EditProfileFormState extends ConsumerState<_EditProfileForm> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();
  late final TextEditingController _fullNameController;
  late final TextEditingController _emailController;
  late final TextEditingController _jobTitleController;
  late final TextEditingController _aboutController;
  String? _localImagePath;
  String? _photoUrl;

  @override
  void initState() {
    super.initState();
    _fullNameController = TextEditingController(text: widget.profile.fullName);
    _emailController = TextEditingController(text: widget.profile.email);
    _jobTitleController = TextEditingController(text: widget.profile.jobTitle);
    _aboutController = TextEditingController(text: widget.profile.about);
    _photoUrl = widget.profile.photoUrl;
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _jobTitleController.dispose();
    _aboutController.dispose();
    super.dispose();
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final image = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image == null || !mounted) return;

      setState(() => _localImagePath = image.path);

      final success = await ref
          .read(profileControllerProvider.notifier)
          .uploadProfilePhoto(image);

      if (!mounted) return;

      if (success) {
        setState(() {
          _photoUrl = ref.read(firebaseAuthProvider).currentUser?.photoURL;
          _localImagePath = null;
        });
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Profile photo updated.')));
        return;
      }

      final error = ref.read(profileControllerProvider).errorMessage;
      if (error != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error)));
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not pick image. Please try again.'),
        ),
      );
    }
  }

  void _showPhotoOptions() {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickPhoto(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Take a photo'),
              onTap: () {
                Navigator.pop(context);
                _pickPhoto(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleUpdate() async {
    if (!_formKey.currentState!.validate()) return;

    final success = await ref
        .read(profileControllerProvider.notifier)
        .updateProfile(
          fullName: _fullNameController.text,
          jobTitle: _jobTitleController.text,
          about: _aboutController.text,
          photoUrl: _photoUrl,
        );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully.')),
      );
      Navigator.of(context).pop();
      return;
    }

    final error = ref.read(profileControllerProvider).errorMessage;
    if (error != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(profileControllerProvider);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 16),
              ProfileAvatar(
                initials: _initials(_fullNameController.text),
                photoUrl: _photoUrl,
                localImagePath: _localImagePath,
                isUploading: formState.isUploadingPhoto,
                onCameraTap: _showPhotoOptions,
              ),
              const SizedBox(height: 32),
              AuthTextField(
                label: 'Full Name',
                hint: 'Enter your full name',
                controller: _fullNameController,
                textInputAction: TextInputAction.next,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              AuthTextField(
                label: 'Email',
                hint: 'Your email address',
                controller: _emailController,
                readOnly: true,
                validator: (_) => null,
              ),
              const SizedBox(height: 20),
              AuthTextField(
                label: 'Job Title',
                hint: 'Enter your job title',
                controller: _jobTitleController,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 20),
              AuthTextField(
                label: 'About',
                hint: 'Tell us about yourself',
                controller: _aboutController,
                keyboardType: TextInputType.multiline,
                maxLines: 4,
              ),
              const SizedBox(height: 32),
              AuthPrimaryButton(
                label: 'Update Profile',
                isLoading: formState.isLoading,
                onPressed: _handleUpdate,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
