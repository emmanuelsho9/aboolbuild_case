import 'package:adool_build/core/providers/firebase_providers.dart';
import 'package:adool_build/core/theme/app_colors.dart';
import 'package:adool_build/features/auth/widgets/auth_buttons.dart';
import 'package:adool_build/features/auth/widgets/auth_text_field.dart';
import 'package:adool_build/features/properties/controllers/property_controller.dart';
import 'package:adool_build/features/properties/models/property.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PropertyFormScreen extends ConsumerStatefulWidget {
  const PropertyFormScreen({super.key, this.property});

  final Property? property;

  bool get isEditing => property != null;

  @override
  ConsumerState<PropertyFormScreen> createState() => _PropertyFormScreenState();
}

class _PropertyFormScreenState extends ConsumerState<PropertyFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;
  late final TextEditingController _addressController;
  late final TextEditingController _bedroomsController;
  late final TextEditingController _bathroomsController;
  late final TextEditingController _areaController;
  late PropertyType _propertyType;

  @override
  void initState() {
    super.initState();
    final property = widget.property;
    _titleController = TextEditingController(text: property?.title ?? '');
    _descriptionController = TextEditingController(
      text: property?.description ?? '',
    );
    _priceController = TextEditingController(
      text: property != null ? property.price.toStringAsFixed(0) : '',
    );
    _addressController = TextEditingController(text: property?.address ?? '');
    _bedroomsController = TextEditingController(
      text: property?.bedrooms.toString() ?? '',
    );
    _bathroomsController = TextEditingController(
      text: property?.bathrooms.toString() ?? '',
    );
    _areaController = TextEditingController(
      text: property?.areaSqFt?.toStringAsFixed(0) ?? '',
    );
    _propertyType = property?.propertyType ?? PropertyType.house;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _addressController.dispose();
    _bedroomsController.dispose();
    _bathroomsController.dispose();
    _areaController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    final user = ref.read(authStateChangesProvider).value;
    if (user == null) return;

    final controller = ref.read(propertyControllerProvider.notifier);
    final price = double.parse(_priceController.text.trim());
    final bedrooms = int.parse(_bedroomsController.text.trim());
    final bathrooms = int.parse(_bathroomsController.text.trim());
    final areaText = _areaController.text.trim();
    final areaSqFt = areaText.isEmpty ? null : double.parse(areaText);

    final success = widget.isEditing
        ? await controller.updateProperty(
            property: widget.property!,
            title: _titleController.text,
            description: _descriptionController.text,
            price: price,
            address: _addressController.text,
            bedrooms: bedrooms,
            bathrooms: bathrooms,
            propertyType: _propertyType,
            areaSqFt: areaSqFt,
          )
        : await controller.addProperty(
            userId: user.uid,
            title: _titleController.text,
            description: _descriptionController.text,
            price: price,
            address: _addressController.text,
            bedrooms: bedrooms,
            bathrooms: bathrooms,
            propertyType: _propertyType,
            areaSqFt: areaSqFt,
          );

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pop();
      return;
    }

    final error = ref.read(propertyControllerProvider).errorMessage;
    if (error != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(propertyControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Property' : 'Add Property'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AuthTextField(
                  label: 'Title',
                  hint: 'e.g. Modern Family Home',
                  controller: _titleController,
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a title';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                AuthTextField(
                  label: 'Address',
                  hint: 'Enter property address',
                  controller: _addressController,
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter an address';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                AuthTextField(
                  label: 'Price',
                  hint: 'Enter listing price',
                  controller: _priceController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a price';
                    }
                    if (double.tryParse(value.trim()) == null) {
                      return 'Please enter a valid price';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                const Text(
                  'Property Type',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<PropertyType>(
                  initialValue: _propertyType,
                  decoration: InputDecoration(
                    hintText: 'Select property type',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: PropertyType.values
                      .map(
                        (type) => DropdownMenuItem(
                          value: type,
                          child: Text(type.label),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _propertyType = value);
                    }
                  },
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: AuthTextField(
                        label: 'Bedrooms',
                        hint: '0',
                        controller: _bedroomsController,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Required';
                          }
                          if (int.tryParse(value.trim()) == null) {
                            return 'Invalid';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: AuthTextField(
                        label: 'Bathrooms',
                        hint: '0',
                        controller: _bathroomsController,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Required';
                          }
                          if (int.tryParse(value.trim()) == null) {
                            return 'Invalid';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                AuthTextField(
                  label: 'Area (sq ft)',
                  hint: 'Optional',
                  controller: _areaController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    if (value != null &&
                        value.trim().isNotEmpty &&
                        double.tryParse(value.trim()) == null) {
                      return 'Please enter a valid area';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                AuthTextField(
                  label: 'Description',
                  hint: 'Describe your property',
                  controller: _descriptionController,
                  textInputAction: TextInputAction.done,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a description';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),
                AuthPrimaryButton(
                  label: widget.isEditing ? 'Save Changes' : 'Add Property',
                  isLoading: formState.isLoading,
                  onPressed: _handleSubmit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
