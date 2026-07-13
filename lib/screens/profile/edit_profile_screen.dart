import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_toast.dart';
import '../../providers/auth_provider.dart';
import '../../services/user_service.dart';
import '../../widgets/buttons/app_buttons.dart';
import '../../widgets/common/rating_avatar.dart';
import '../../widgets/inputs/app_text_field.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _service = UserService();
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _cityController;

  String? _pickedAvatarPath;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    _nameController = TextEditingController(text: user?.name ?? '');
    _phoneController = TextEditingController(text: user?.phone ?? '');
    _cityController = TextEditingController(text: user?.city ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1024,
    );
    if (file != null) {
      setState(() => _pickedAvatarPath = file.path);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    final auth = context.read<AuthProvider>();

    try {
      var user = await _service.updateProfile(
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        city: _cityController.text.trim(),
      );

      if (_pickedAvatarPath != null) {
        user = await _service.uploadAvatar(_pickedAvatarPath!);
      }

      auth.setUser(user);
      if (mounted) {
        AppToast.success(context, 'Perfil actualizado');
        context.pop();
      }
    } catch (e) {
      if (mounted) AppToast.error(context, e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final previewUrl = _pickedAvatarPath == null ? user?.avatarUrl : null;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: Icon(
            PhosphorIconsLight.arrowLeft,
            color: AppColors.forestDeep,
          ),
        ),
        title: Text(
          'Editar perfil',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              GestureDetector(
                onTap: _pickAvatar,
                child: Stack(
                  children: [
                    if (_pickedAvatarPath != null)
                      CircleAvatar(
                        radius: 52,
                        backgroundColor: AppColors.sageLight,
                        backgroundImage: FileImage(File(_pickedAvatarPath!)),
                      )
                    else
                      UserAvatar(
                        name: user?.name ?? '',
                        imageUrl: previewUrl,
                        radius: 52,
                      ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: const BoxDecoration(
                          color: AppColors.forestDeep,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          PhosphorIconsLight.camera,
                          size: 18,
                          color: AppColors.cream,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Toca para cambiar foto',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 32),
              AppTextField(
                label: 'Nombre',
                controller: _nameController,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Requerido' : null,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Teléfono',
                controller: _phoneController,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Ciudad',
                controller: _cityController,
              ),
              const SizedBox(height: 32),
              PrimaryButton(
                label: 'Guardar',
                isLoading: _saving,
                onPressed: _saving ? null : _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
