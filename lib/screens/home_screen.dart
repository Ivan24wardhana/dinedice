import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_constants.dart';
import '../core/app_theme.dart';
import '../models/spot_model.dart';
import '../providers/dice_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Timer? _spinTimer;
  bool _isSpinning = false;
  String _spinPreviewName = '';

  @override
  void dispose() {
    _spinTimer?.cancel();
    super.dispose();
  }

  void _startGacha(DiceProvider provider) {
    final List<SpotModel> candidates = provider.filteredSpots;
    if (candidates.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Belum ada tempat di kategori ini. Tambahkan dulu di tab Tempat!',
          ),
        ),
      );
      return;
    }

    _spinTimer?.cancel();
    setState(() {
      _isSpinning = true;
      _spinPreviewName = candidates.first.name;
    });

    int tickCount = 0;
    const int totalTicks = 25;

    _spinTimer = Timer.periodic(const Duration(milliseconds: 80), (timer) {
      tickCount++;
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (provider.isHapticEnabled) {
        HapticFeedback.selectionClick();
      }

      if (tickCount >= totalTicks) {
        timer.cancel();
        provider.rollDice();
        setState(() {
          _isSpinning = false;
        });
        if (provider.isHapticEnabled) {
          HapticFeedback.heavyImpact();
        }
      } else {
        final SpotModel preview = candidates[tickCount % candidates.length];
        setState(() {
          _spinPreviewName = preview.name;
        });
      }
    });
  }

  Future<void> _confirmWinner(DiceProvider provider) async {
    final SpotModel? winner = provider.currentWinner;
    if (winner == null) return;

    await provider.confirmCurrentWinner();
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Mantap! "${winner.name}" disimpan ke Riwayat.'),
        backgroundColor: AppTheme.primaryBlue,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<String> allCategories = [
      AppConstants.categoryAll,
      ...AppConstants.spotCategories,
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppConstants.appName,
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20),
            ),
            Text(
              AppConstants.appTagline,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
            ),
          ],
        ),
      ),
      body: Consumer<DiceProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 16),
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: allCategories.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final String category = allCategories[index];
                      final bool isSelected =
                          provider.selectedCategory == category;

                      return ChoiceChip(
                        label: Text(
                          category,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? AppTheme.pureWhite
                                : AppTheme.primaryBlue,
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: AppTheme.primaryBlue,
                        backgroundColor: AppTheme.blueOpacity8,
                        showCheckmark: false,
                        side: BorderSide.none,
                        onSelected: _isSpinning
                            ? null
                            : (_) => provider.selectCategory(category),
                      );
                    },
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildArenaCard(provider),
                        const SizedBox(height: 24),
                        _buildActionControls(provider),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildArenaCard(DiceProvider provider) {
    if (_isSpinning) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
        decoration: BoxDecoration(
          color: AppTheme.pureWhite,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppTheme.primaryBlue, width: 2),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: AppTheme.blueOpacity8,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.casino_rounded,
                size: 48,
                color: AppTheme.primaryBlue,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'MENGACAK PILIHAN...',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
                color: AppTheme.primaryBlue,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _spinPreviewName,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: AppTheme.deepNavy,
              ),
            ),
          ],
        ),
      );
    }

    final SpotModel? winner = provider.currentWinner;
    if (winner != null) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: AppTheme.winnerCardGradient,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.whiteOpacity15,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    winner.category,
                    style: const TextStyle(
                      color: AppTheme.pureWhite,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.whiteOpacity15,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    winner.priceTier,
                    style: const TextStyle(
                      color: AppTheme.pureWhite,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Icon(
              Icons.restaurant_rounded,
              size: 44,
              color: AppTheme.pureWhite,
            ),
            const SizedBox(height: 12),
            Text(
              winner.name,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: AppTheme.pureWhite,
              ),
            ),
            if (winner.notes.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                winner.notes,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppTheme.pureWhite,
                  height: 1.4,
                ),
              ),
            ],
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      decoration: BoxDecoration(
        color: AppTheme.pureWhite,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.blueOpacity18),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: const BoxDecoration(
              color: AppTheme.blueOpacity8,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.casino_outlined,
              size: 52,
              color: AppTheme.primaryBlue,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Bingung Mau Makan di Mana?',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppTheme.deepNavy,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tersedia ${provider.filteredSpots.length} pilihan tempat di kategori "${provider.selectedCategory}".',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              color: AppTheme.mutedSlate,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionControls(DiceProvider provider) {
    if (_isSpinning) {
      return const ElevatedButton(
        onPressed: null,
        child: Text('SEDANG MENGACAK...'),
      );
    }

    if (provider.currentWinner != null) {
      return Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _startGacha(provider),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Acak Ulang'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.primaryBlue,
                side: const BorderSide(color: AppTheme.primaryBlue, width: 1.5),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                textStyle: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => _confirmWinner(provider),
              icon: const Icon(Icons.check_circle_outline_rounded),
              label: const Text('Gas Ke Sini!'),
            ),
          ),
        ],
      );
    }

    return ElevatedButton.icon(
      onPressed: () => _startGacha(provider),
      icon: const Icon(Icons.casino_rounded),
      label: const Text('ACAK TEMPAT!'),
    );
  }
}
