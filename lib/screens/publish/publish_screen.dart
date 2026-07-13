import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_toast.dart';
import '../../models/category.dart';
import '../../services/item_service.dart';
import '../../widgets/buttons/app_buttons.dart';
import '../../widgets/common/ui_components.dart';
import '../../widgets/inputs/app_text_field.dart';
import '../../widgets/navigation/app_bottom_nav.dart';

class PublishScreen extends StatefulWidget {
  const PublishScreen({super.key});

  @override
  State<PublishScreen> createState() => _PublishScreenState();
}

class _PublishScreenState extends State<PublishScreen> {
  final _itemService = ItemService();
  final _picker = ImagePicker();

  int _step = 1;
  static const _totalSteps = 4;

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _wantsController = TextEditingController();
  final _cityController = TextEditingController();

  List<Category> _categories = [];
  Category? _selectedCategory;
  String _condition = 'buen_estado';
  final List<XFile> _photos = [];
  bool _submitting = false;

  static const _conditions = [
    ('nuevo', 'Nuevo'),
    ('como_nuevo', 'Como nuevo'),
    ('buen_estado', 'Buen estado'),
    ('usado', 'Usado'),
  ];

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final cats = await _itemService.fetchCategories();
      if (mounted) setState(() => _categories = cats);
    } catch (_) {}
  }

  Future<void> _pickPhotos() async {
    final images = await _picker.pickMultiImage(imageQuality: 85);
    if (images.isNotEmpty) {
      setState(() => _photos.addAll(images.take(5 - _photos.length)));
    }
  }

  Future<void> _submit() async {
    if (_selectedCategory == null) return;
    setState(() => _submitting = true);
    try {
      final item = await _itemService.createItem({
        'category_id': _selectedCategory!.id,
        'title': _titleController.text.trim(),
        'description': _descriptionController.text.trim(),
        'condition': _condition,
        if (_wantsController.text.isNotEmpty)
          'wants_description': _wantsController.text.trim(),
        if (_cityController.text.isNotEmpty)
          'city': _cityController.text.trim(),
      });
      if (_photos.isNotEmpty) {
        await _itemService.uploadImages(
          item.id,
          _photos.map((p) => p.path).toList(),
        );
      }
      if (mounted) {
        AppToast.success(context, '¡Publicación creada!');
        context.go('/home');
      }
    } catch (e) {
      if (mounted) AppToast.error(context, e);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _next() {
    if (_step < _totalSteps) {
      setState(() => _step++);
    } else {
      _submit();
    }
  }

  void _back() {
    if (_step > 1) setState(() => _step--);
  }

  @override
  Widget build(BuildContext context) {
    return MainShell(
      currentIndex: 2,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Publicar objeto',
              style: Theme.of(context).textTheme.displaySmall,
            ),
            const SizedBox(height: 24),
            LineProgressIndicator(current: _step, total: _totalSteps),
            const SizedBox(height: 32),
            Expanded(child: _buildStep()),
            const SizedBox(height: 24),
            Row(
              children: [
                if (_step > 1)
                  Expanded(
                    child: SecondaryButton(
                      label: 'Atrás',
                      onPressed: _back,
                    ),
                  ),
                if (_step > 1) const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: PrimaryButton(
                    label: _step == _totalSteps ? 'Publicar' : 'Continuar',
                    isLoading: _submitting,
                    onPressed: _next,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep() {
    return switch (_step) {
      1 => _photosStep(),
      2 => _detailsStep(),
      3 => _conditionStep(),
      _ => _reviewStep(),
    };
  }

  Widget _photosStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Fotos', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(
          'Agrega hasta 5 fotos de tu objeto',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        Expanded(
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: _photos.length + 1,
            itemBuilder: (_, i) {
              if (i == _photos.length) {
                return GestureDetector(
                  onTap: _photos.length < 5 ? _pickPhotos : null,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.mintPale,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.sageLight,
                        width: 1.5,
                      ),
                    ),
                    child: Icon(
                      PhosphorIconsLight.plus,
                      color: AppColors.forestDeep,
                    ),
                  ),
                );
              }
              return Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.file(
                      File(_photos[i].path),
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: GestureDetector(
                      onTap: () => setState(() => _photos.removeAt(i)),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: AppColors.cream,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          PhosphorIconsLight.x,
                          size: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _detailsStep() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Detalles', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 24),
          AppTextField(
            label: 'Título',
            controller: _titleController,
            hint: 'Ej. Bicicleta urbana',
          ),
          const SizedBox(height: 20),
          AppTextField(
            label: 'Descripción',
            controller: _descriptionController,
            hint: 'Describe el estado y características',
            maxLines: 4,
          ),
          const SizedBox(height: 20),
          Text('Categoría', style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _categories.map((c) {
              final selected = _selectedCategory?.id == c.id;
              return CategoryChip(
                label: c.name,
                selected: selected,
                onTap: () => setState(() => _selectedCategory = c),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          AppTextField(
            label: 'Ciudad',
            controller: _cityController,
            hint: 'Tu ciudad',
          ),
        ],
      ),
    );
  }

  Widget _conditionStep() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Estado', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(
            '¿En qué condición está tu objeto?',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          ..._conditions.map((c) {
            final selected = _condition == c.$1;
            return GestureDetector(
              onTap: () => setState(() => _condition = c.$1),
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                decoration: BoxDecoration(
                  color:
                      selected ? AppColors.mintPale : AppColors.surfaceSoft,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: selected
                        ? AppColors.forestDeep
                        : Colors.transparent,
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    Text(c.$2, style: Theme.of(context).textTheme.titleSmall),
                    const Spacer(),
                    if (selected)
                      Icon(
                        PhosphorIconsLight.check,
                        color: AppColors.forestDeep,
                        size: 18,
                      ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 24),
          AppTextField(
            label: 'Busca a cambio de... (opcional)',
            controller: _wantsController,
            hint: '¿Qué te gustaría recibir?',
            maxLines: 3,
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _reviewStep() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Revisar', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 24),
          _reviewRow('Título', _titleController.text),
          _reviewRow('Descripción', _descriptionController.text),
          _reviewRow('Categoría', _selectedCategory?.name ?? '—'),
          _reviewRow(
            'Estado',
            _conditions.firstWhere((c) => c.$1 == _condition).$2,
          ),
          _reviewRow('Fotos', '${_photos.length} seleccionadas'),
          if (_wantsController.text.isNotEmpty)
            _reviewRow('Busca', _wantsController.text),
        ],
      ),
    );
  }

  Widget _reviewRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 4),
          Text(value, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }
}
