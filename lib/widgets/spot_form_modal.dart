import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_constants.dart';
import '../core/app_theme.dart';
import '../models/spot_model.dart';
import '../providers/dice_provider.dart';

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
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _notesController;
  late String _selectedCategory;
  late String _selectedPriceTier;
  bool _isSaving = false;

  bool get _isEditMode => widget.existingSpot != null;

  @override
  void initState() {
    super.initState();
    final SpotModel? spot = widget.existingSpot;
    _nameController = TextEditingController(text: spot?.name ?? '');
    _notesController = TextEditingController(text: spot?.notes ?? '');
    _selectedCategory = spot?.category ?? AppConstants.spotCategories.first;
    _selectedPriceTier = spot?.priceTier ?? AppConstants.priceTiers.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;

    setState(() => _isSaving = true);
    final DiceProvider provider = context.read<DiceProvider>();

    if (_isEditMode) {
      final SpotModel updated = widget.existingSpot!.copyWith(
        name: _nameController.text.trim(),
        category: _selectedCategory,
        priceTier: _selectedPriceTier,
        notes: _notesController.text.trim(),
      );
      await provider.updateSpot(updated);
    } else {
      await provider.addSpot(
        name: _nameController.text.trim(),
        category: _selectedCategory,
        priceTier: _selectedPriceTier,
        notes: _notesController.text.trim(),
      );
    }

    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final double bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 24 + bottomInset),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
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
                _isEditMode ? 'Edit Tempat Makan' : 'Tambah Tempat Baru',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.deepNavy,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: 'Nama Tempat',
                  hintText: 'Contoh: Warung Makan Bu Ida',
                  filled: true,
                  fillColor: AppTheme.backgroundSurface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppTheme.blueOpacity18),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppTheme.blueOpacity18),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nama tempat wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                decoration: InputDecoration(
                  labelText: 'Kategori',
                  filled: true,
                  fillColor: AppTheme.backgroundSurface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppTheme.blueOpacity18),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppTheme.blueOpacity18),
                  ),
                ),
                items: AppConstants.spotCategories.map((category) {
                  return DropdownMenuItem<String>(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedCategory = value);
                  }
                },
              ),
              const SizedBox(height: 14),
              const Text(
                'Estimasi Harga',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.mutedSlate,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: AppConstants.priceTiers.map((tier) {
                  final bool isSelected = _selectedPriceTier == tier;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                        label: Center(
                          child: Text(
                            tier,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: isSelected
                                  ? AppTheme.pureWhite
                                  : AppTheme.primaryBlue,
                            ),
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: AppTheme.primaryBlue,
                        backgroundColor: AppTheme.blueOpacity8,
                        showCheckmark: false,
                        side: BorderSide.none,
                        onSelected: (_) {
                          setState(() => _selectedPriceTier = tier);
                        },
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _notesController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'Catatan Menu / Suasana (Opsional)',
                  hintText: 'Contoh: Magelangan spesial & es teh jumbo',
                  filled: true,
                  fillColor: AppTheme.backgroundSurface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppTheme.blueOpacity18),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppTheme.blueOpacity18),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _isSaving ? null : _submitForm,
                child: Text(_isEditMode ? 'Simpan Perubahan' : 'Tambah Tempat'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
