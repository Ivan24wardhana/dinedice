import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../models/category_model.dart';
import '../providers/dice_provider.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  Future<void> _showCategoryDialog(
    BuildContext context,
    DiceProvider provider, {
    CategoryModel? existingCategory,
  }) async {
    final TextEditingController controller = TextEditingController(
      text: existingCategory?.name ?? '',
    );
    String? errorText;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                existingCategory == null ? 'Tambah Kategori' : 'Ubah Kategori',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppTheme.deepNavy,
                ),
              ),
              content: TextField(
                controller: controller,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  hintText: 'Contoh: Makan Berat, Kafe, Bakso',
                  errorText: errorText,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryBlue,
                    foregroundColor: AppTheme.pureWhite,
                  ),
                  onPressed: () async {
                    final String? validationError = existingCategory == null
                        ? await provider.addCategory(controller.text)
                        : await provider.updateCategory(
                            existingCategory,
                            controller.text,
                          );

                    if (validationError != null) {
                      setDialogState(() {
                        errorText = validationError;
                      });
                      return;
                    }

                    if (!dialogContext.mounted) return;
                    Navigator.of(dialogContext).pop();
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    DiceProvider provider,
    CategoryModel category,
    int spotCount,
  ) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Kategori?'),
        content: Text(
          spotCount > 0
              ? 'Kategori "${category.name}" sedang digunakan oleh $spotCount tempat makan. Hapus kategori ini?'
              : 'Hapus kategori "${category.name}" dari daftar?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await provider.deleteCategory(category);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Kategori "${category.name}" dihapus.'),
          backgroundColor: AppTheme.primaryBlue,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Kelola Kategori',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Consumer<DiceProvider>(
        builder: (context, provider, _) {
          final categories = provider.categories;

          if (categories.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: const BoxDecoration(
                        color: AppTheme.blueOpacity8,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.category_outlined,
                        size: 40,
                        color: AppTheme.primaryBlue,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Belum Ada Kategori',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.deepNavy,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Buat kategori terlebih dahulu (misalnya: Makan Berat, Kopi, atau Camilan) sebelum menambahkan tempat makan.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppTheme.mutedSlate,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryBlue,
                        foregroundColor: AppTheme.pureWhite,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => _showCategoryDialog(context, provider),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text(
                        'Tambah Kategori Pertama',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
            itemCount: categories.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final CategoryModel category = categories[index];
              final int spotCount = provider.spots
                  .where((spot) => spot.category == category.name)
                  .length;

              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.pureWhite,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.blueOpacity18),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.blueOpacity8,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.label_rounded,
                        color: AppTheme.primaryBlue,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            category.name,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.deepNavy,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$spotCount tempat terdaftar',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.mutedSlate,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Ubah kategori',
                      icon: const Icon(
                        Icons.edit_outlined,
                        color: AppTheme.primaryBlue,
                        size: 20,
                      ),
                      onPressed: () => _showCategoryDialog(
                        context,
                        provider,
                        existingCategory: category,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Hapus kategori',
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: Colors.red,
                        size: 20,
                      ),
                      onPressed: () => _confirmDelete(
                        context,
                        provider,
                        category,
                        spotCount,
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: Consumer<DiceProvider>(
        builder: (context, provider, _) {
          return FloatingActionButton(
            backgroundColor: AppTheme.primaryBlue,
            foregroundColor: AppTheme.pureWhite,
            onPressed: () => _showCategoryDialog(context, provider),
            child: const Icon(Icons.add_rounded),
          );
        },
      ),
    );
  }
}
