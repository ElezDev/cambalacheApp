import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_toast.dart';
import '../../models/item.dart';
import '../../providers/auth_provider.dart';
import '../../services/item_service.dart';
import '../../services/proposal_service.dart';
import '../../widgets/buttons/app_buttons.dart';
import '../../widgets/cards/item_card.dart';
import '../../widgets/inputs/app_text_field.dart';

class ProposeExchangeScreen extends StatefulWidget {
  const ProposeExchangeScreen({super.key, required this.itemId});

  final int itemId;

  @override
  State<ProposeExchangeScreen> createState() => _ProposeExchangeScreenState();
}

class _ProposeExchangeScreenState extends State<ProposeExchangeScreen> {
  final _itemService = ItemService();
  final _proposalService = ProposalService();
  final _messageController = TextEditingController();

  Item? _requestedItem;
  List<Item> _myItems = [];
  Item? _selectedOffered;
  bool _loading = true;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final myId = context.read<AuthProvider>().user?.id;
    try {
      final requested = await _itemService.fetchItem(widget.itemId);
      final all = await _itemService.fetchItems();
      if (mounted) {
        setState(() {
          _requestedItem = requested;
          _myItems = all.items
              .where((i) => i.user?.id == myId && i.id != requested.id)
              .toList();
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _submit() async {
    if (_selectedOffered == null || _requestedItem == null) return;
    setState(() => _submitting = true);
    try {
      await _proposalService.create(
        offeredItemId: _selectedOffered!.id,
        requestedItemId: _requestedItem!.id,
        message: _messageController.text.trim().isEmpty
            ? null
            : _messageController.text.trim(),
      );
      if (mounted) {
        AppToast.success(context, '¡Propuesta enviada!');
        context.pop();
      }
    } catch (e) {
      if (mounted) AppToast.error(context, e);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: Text(
          'Proponer intercambio',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.forestDeep),
            )
          : Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Elige qué ofreces a cambio de:',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  if (_requestedItem != null)
                    Text(
                      _requestedItem!.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: _myItems.isEmpty
                        ? Center(
                            child: Text(
                              'Publica un objeto primero para poder proponer',
                              style: Theme.of(context).textTheme.bodyMedium,
                              textAlign: TextAlign.center,
                            ),
                          )
                        : ListView.builder(
                            itemCount: _myItems.length,
                            itemBuilder: (_, i) {
                              final item = _myItems[i];
                              final selected =
                                  _selectedOffered?.id == item.id;
                              return GestureDetector(
                                onTap: () =>
                                    setState(() => _selectedOffered = item),
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: selected
                                          ? AppColors.forestDeep
                                          : Colors.transparent,
                                      width: 2,
                                    ),
                                  ),
                                  child: ItemCard(
                                    item: item,
                                    variant: ItemCardVariant.list,
                                    onTap: () => setState(
                                      () => _selectedOffered = item,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'Mensaje (opcional)',
                    controller: _messageController,
                    hint: 'Cuéntale por qué es un buen intercambio',
                    maxLines: 3,
                  ),
                  const SizedBox(height: 20),
                  PrimaryButton(
                    label: 'Enviar propuesta',
                    isLoading: _submitting,
                    onPressed:
                        _selectedOffered != null ? _submit : null,
                  ),
                ],
              ),
            ),
    );
  }
}
