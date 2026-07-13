import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_toast.dart';
import '../../models/category.dart';
import '../../models/item.dart';
import '../../services/item_service.dart';
import '../../widgets/cards/item_card.dart';
import '../../widgets/common/ui_components.dart';
import '../../widgets/navigation/app_bottom_nav.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  final _itemService = ItemService();

  List<Item> _items = [];
  List<Category> _categories = [];
  int? _selectedCategoryId;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load({String? search}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final cats = await _itemService.fetchCategories();
      final result = await _itemService.fetchItems(
        categoryId: _selectedCategoryId,
        search: search,
      );
      if (mounted) {
        setState(() {
          _categories = cats;
          _items = result.items;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = friendlyError(e);
          _loading = false;
        });
        AppToast.error(context, e);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MainShell(
      currentIndex: 0,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Explorar',
                        style: Theme.of(context).textTheme.displaySmall,
                      ),
                      IconButton(
                        onPressed: () => context.push('/notifications'),
                        icon: Icon(
                          PhosphorIconsLight.bell,
                          color: AppColors.forestDeep,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  FloatingSearchBar(
                    controller: _searchController,
                    onChanged: (v) {
                      Future.delayed(const Duration(milliseconds: 400), () {
                        if (_searchController.text == v) _load(search: v);
                      });
                    },
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 42,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        CategoryChip(
                          label: 'Todos',
                          selected: _selectedCategoryId == null,
                          onTap: () {
                            setState(() => _selectedCategoryId = null);
                            _load();
                          },
                        ),
                        ..._categories.map(
                          (c) => CategoryChip(
                            label: c.name,
                            selected: _selectedCategoryId == c.id,
                            onTap: () {
                              setState(() => _selectedCategoryId = c.id);
                              _load();
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
          if (_loading)
            const SliverFillRemaining(
              child: Center(
                child: CircularProgressIndicator(color: AppColors.forestDeep),
              ),
            )
          else if (_error != null)
            SliverFillRemaining(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'No pudimos cargar los objetos',
                        style: Theme.of(context).textTheme.titleMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: () => _load(),
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else if (_items.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Text(
                  'No hay objetos disponibles',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 0.68,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final item = _items[index];
                    return ItemCard(
                      item: item,
                      onTap: () => context.push('/items/${item.id}'),
                    );
                  },
                  childCount: _items.length,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
