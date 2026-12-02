import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_constants.dart';
import '../core/app_theme.dart';
import '../models/spot_model.dart';
import '../providers/dice_provider.dart';
import '../screens/categories_screen.dart';

class SpotFormModal extends StatefulWidget {
  final SpotModel? existingSpot;

  const SpotFormModal({super.key, this.existingSpot});

  static Future<void> show(BuildContext context, {SpotModel? existingSpot}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.pureWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => SpotFormModal(existingSpot: existingSpot),
    );
  }

  @override
  State<SpotFormModal> createState() => _SpotFormModalState();
}

class _SpotFormModalState extends State<SpotFormModal> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _notesController;

  String? _selectedCategory;
  late String _selectedPriceTier;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.existingSpot?.name ?? '',
    );
    _notesController = TextEditingController(
      text: widget.existingSpot?.notes ?? '',
    );
    _selectedCategory = widget.existingSpot?.category;
    _selectedPriceTier =
        widget.existingSpot?.priceTier ?? AppConstants.priceTiers.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit(DiceProvider provider) async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategory == null || _selectedCategory!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih kategori tempat makan terlebih dahulu.'),
          backgroundColor: AppTheme.primaryBlue,
        ),
      );
      return;
    }

    if (widget.existingSpot == null) {
      await provider.addSpot(
        name: _nameController.text,
        category: _selectedCategory!,
        priceTier: _selectedPriceTier,
        notes: _notesController.text,
      );
    } else {
      await provider.updateSpot(
        widget.existingSpot!.copyWith(
          name: _nameController.text.trim(),
          category: _selectedCategory!,
          priceTier: _selectedPriceTier,
          notes: _notesController.text.trim(),
        ),
      );
    }

    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final double bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Consumer<DiceProvider>(
      builder: (context, provider, _) {
        final List<String> availableCategories = List<String>.from(
          provider.categoryNames,
        );
        if (_selectedCategory != null &&
            _selectedCategory!.isNotEmpty &&
            !availableCategories.contains(_selectedCategory)) {
          availableCategories.add(_selectedCategory!);
        }

        if ((_selectedCategory == null || _selectedCategory!.isEmpty) &&
            availableCategories.isNotEmpty) {
          _selectedCategory = availableCategories.first;
        }

        return Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, bottomInset + 24),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppTheme.blueOpacity18,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.existingSpot == null
                        ? 'Tambah Tempat Makan'
                        : 'Edit Tempat Makan',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.deepNavy,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: 'Nama Tempat Makan',
                      hintText: 'Contoh: Warung Makan Bu Ida',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Nama tempat makan wajib diisi';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Kategori',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.deepNavy,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const CategoriesScreen(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.settings_outlined, size: 16),
                        label: const Text('Kelola Kategori'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  if (availableCategories.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.blueOpacity8,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.blueOpacity18),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Belum ada kategori tersedia.',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.deepNavy,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Tambahkan minimal 1 kategori terlebih dahulu untuk mengelompokkan tempat makanmu.',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.mutedSlate,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryBlue,
                              foregroundColor: AppTheme.pureWhite,
                            ),
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const CategoriesScreen(),
                                ),
                              );
                            },
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: const Text('Buat Kategori Sekarang'),
                          ),
                        ],
                      ),
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: availableCategories.map((category) {
                        final bool isSelected = _selectedCategory == category;
                        return ChoiceChip(
                          label: Text(category),
                          selected: isSelected,
                          selectedColor: AppTheme.primaryBlue,
                          backgroundColor: AppTheme.blueOpacity8,
                          labelStyle: TextStyle(
                            color: isSelected
                                ? AppTheme.pureWhite
                                : AppTheme.deepNavy,
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (_) {
                            setState(() {
                              _selectedCategory = category;
                            });
                          },
                        );
                      }).toList(),
                    ),
                  const SizedBox(height: 16),
                  const Text(
                    'Estimasi Harga',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.deepNavy,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: AppConstants.priceTiers.map((tier) {
                      final bool isSelected = _selectedPriceTier == tier;
                      return ChoiceChip(
                        label: Text(tier),
                        selected: isSelected,
                        selectedColor: AppTheme.primaryBlue,
                        backgroundColor: AppTheme.blueOpacity8,
                        labelStyle: TextStyle(
                          color: isSelected
                              ? AppTheme.pureWhite
                              : AppTheme.deepNavy,
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (_) {
                          setState(() {
                            _selectedPriceTier = tier;
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _notesController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: 'Catatan Menu (Opsional)',
                      hintText: 'Contoh: Es teh jumbo dan magelangan spesial',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryBlue,
                        foregroundColor: AppTheme.pureWhite,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: availableCategories.isEmpty
                          ? null
                          : () => _submit(provider),
                      child: Text(
                        widget.existingSpot == null
                            ? 'Simpan Tempat'
                            : 'Simpan Perubahan',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
