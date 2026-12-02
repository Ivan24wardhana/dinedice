import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../models/spot_model.dart';
import '../providers/dice_provider.dart';
import '../widgets/spot_form_modal.dart';

class SpotsScreen extends StatefulWidget {
  const SpotsScreen({super.key});

  @override
  State<SpotsScreen> createState() => _SpotsScreenState();
}

class _SpotsScreenState extends State<SpotsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final Set<int> _dismissedIds = <int>{};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  IconData _iconForCategory(String category) {
    switch (category) {
      case 'Makan Berat':
        return Icons.rice_bowl_rounded;
      case 'Kopi & Nongkrong':
        return Icons.local_cafe_rounded;
      case 'Mie / Tanggal Tua':
        return Icons.ramen_dining_rounded;
      default:
        return Icons.bakery_dining_rounded;
    }
  }

  Future<void> _handleDismiss(DiceProvider provider, SpotModel spot) async {
    final int? spotId = spot.id;
    if (spotId == null) return;

    setState(() {
      _dismissedIds.add(spotId);
    });

    await provider.deleteSpot(spotId);
    if (!mounted) return;

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${spot.name}" dihapus.'),
        action: SnackBarAction(
          label: 'Urungkan',
          onPressed: () async {
            await provider.restoreSpot(spot);
            if (!mounted) return;
            setState(() {
              _dismissedIds.remove(spotId);
            });
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Daftar Tempat',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: AppTheme.pureWhite,
        onPressed: () => SpotFormModal.show(context),
        child: const Icon(Icons.add_rounded),
      ),
      body: Consumer<DiceProvider>(
        builder: (context, provider, _) {
          final List<SpotModel> visibleSpots = provider.searchedSpots
              .where((spot) => !_dismissedIds.contains(spot.id))
              .toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: TextField(
                  controller: _searchController,
                  onChanged: provider.setSearchQuery,
                  decoration: InputDecoration(
                    hintText: 'Cari nama tempat atau catatan menu...',
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppTheme.mutedSlate,
                    ),
                    suffixIcon: provider.searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () {
                              _searchController.clear();
                              provider.setSearchQuery('');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: AppTheme.pureWhite,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppTheme.blueOpacity18,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppTheme.blueOpacity18,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: visibleSpots.isEmpty
                    ? const Center(
                        child: Text(
                          'Tidak ada tempat makan yang sesuai.',
                          style: TextStyle(
                            color: AppTheme.mutedSlate,
                            fontSize: 15,
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                        itemCount: visibleSpots.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final SpotModel spot = visibleSpots[index];
                          return Dismissible(
                            key: ValueKey<int?>(spot.id),
                            direction: DismissDirection.endToStart,
                            onDismissed: (_) => _handleDismiss(provider, spot),
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              decoration: BoxDecoration(
                                color: Colors.red.shade600,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Icon(
                                Icons.delete_outline_rounded,
                                color: AppTheme.pureWhite,
                              ),
                            ),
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
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: AppTheme.blueOpacity8,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Icon(
                                        _iconForCategory(spot.category),
                                        color: AppTheme.primaryBlue,
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            spot.name,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w700,
                                              color: AppTheme.deepNavy,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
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
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 13,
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
                                          fontWeight: FontWeight.w800,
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
    );
  }
}
