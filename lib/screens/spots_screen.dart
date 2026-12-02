import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../models/spot_model.dart';
import '../providers/dice_provider.dart';
import '../widgets/spot_form_modal.dart';
import 'categories_screen.dart';

class SpotsScreen extends StatelessWidget {
  const SpotsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Daftar Tempat',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          TextButton.icon(
            style: TextButton.styleFrom(foregroundColor: AppTheme.pureWhite),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const CategoriesScreen(),
                ),
              );
            },
            icon: const Icon(Icons.category_rounded, size: 18),
            label: const Text(
              'Kategori',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Consumer<DiceProvider>(
        builder: (context, provider, _) {
          final List<SpotModel> spots = provider.searchedSpots;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: TextField(
                  onChanged: provider.setSearchQuery,
                  decoration: InputDecoration(
                    hintText: 'Cari nama tempat, kategori, atau menu...',
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppTheme.primaryBlue,
                    ),
                    filled: true,
                    fillColor: AppTheme.pureWhite,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppTheme.blueOpacity18,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppTheme.primaryBlue,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: provider.spots.isEmpty
                    ? Center(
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
                                  Icons.storefront_outlined,
                                  size: 40,
                                  color: AppTheme.primaryBlue,
                                ),
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'Belum Ada Tempat Makan',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.deepNavy,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Mulai dengan membuat kategori terlebih dahulu, lalu tambahkan tempat makan favoritmu sendiri.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppTheme.mutedSlate,
                                ),
                              ),
                              const SizedBox(height: 20),
                              Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                alignment: WrapAlignment.center,
                                children: [
                                  OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: AppTheme.primaryBlue,
                                      side: const BorderSide(
                                        color: AppTheme.primaryBlue,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 12,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    onPressed: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) =>
                                              const CategoriesScreen(),
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.category_rounded),
                                    label: const Text('Kelola Kategori'),
                                  ),
                                  ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppTheme.primaryBlue,
                                      foregroundColor: AppTheme.pureWhite,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 12,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    onPressed: () =>
                                        SpotFormModal.show(context),
                                    icon: const Icon(Icons.add_rounded),
                                    label: const Text('Tambah Tempat'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      )
                    : spots.isEmpty
                    ? const Center(
                        child: Text(
                          'Tempat makan tidak ditemukan.',
                          style: TextStyle(color: AppTheme.mutedSlate),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                        itemCount: spots.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final SpotModel spot = spots[index];
                          return Dismissible(
                            key: ValueKey(spot.id ?? '${spot.name}_$index'),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Icon(
                                Icons.delete_outline_rounded,
                                color: AppTheme.pureWhite,
                              ),
                            ),
                            onDismissed: (_) async {
                              if (spot.id != null) {
                                await provider.deleteSpot(spot.id!);
                              }
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('${spot.name} dihapus'),
                                  backgroundColor: AppTheme.primaryBlue,
                                  action: SnackBarAction(
                                    label: 'Urungkan',
                                    textColor: AppTheme.pureWhite,
                                    onPressed: () => provider.restoreSpot(spot),
                                  ),
                                ),
                              );
                            },
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () => SpotFormModal.show(
                                context,
                                existingSpot: spot,
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: AppTheme.pureWhite,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: AppTheme.blueOpacity18,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: AppTheme.blueOpacity8,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(
                                        Icons.restaurant_rounded,
                                        color: AppTheme.primaryBlue,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            spot.name,
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w700,
                                              color: AppTheme.deepNavy,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            spot.category,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: AppTheme.primaryBlue,
                                            ),
                                          ),
                                          if (spot.notes.isNotEmpty) ...[
                                            const SizedBox(height: 4),
                                            Text(
                                              spot.notes,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: AppTheme.mutedSlate,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppTheme.blueOpacity8,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        spot.priceTier,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: AppTheme.primaryBlue,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: AppTheme.pureWhite,
        onPressed: () => SpotFormModal.show(context),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}
