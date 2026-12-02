import 'dart:async';
import 'dart:math';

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
  final Random _previewRandom = Random();
  Timer? _spinTimer;
  bool _isSpinning = false;
  String _spinningName = '';

  @override
  void dispose() {
    _spinTimer?.cancel();
    super.dispose();
  }

  void _startSpin(DiceProvider provider) {
    final List<SpotModel> candidates = provider.filteredSpots;
    if (candidates.isEmpty || _isSpinning) return;

    setState(() {
      _isSpinning = true;
      _spinningName =
          candidates[_previewRandom.nextInt(candidates.length)].name;
    });

    int elapsedMs = 0;
    const int tickMs = 90;
    const int durationMs = 2000;

    _spinTimer?.cancel();
    _spinTimer = Timer.periodic(const Duration(milliseconds: tickMs), (timer) {
      elapsedMs += tickMs;
      if (provider.isHapticEnabled) {
        HapticFeedback.selectionClick();
      }

      if (elapsedMs >= durationMs) {
        timer.cancel();
        provider.rollDice();
        if (provider.isHapticEnabled) {
          HapticFeedback.mediumImpact();
        }
        if (mounted) {
          setState(() {
            _isSpinning = false;
          });
        }
      } else if (mounted) {
        setState(() {
          _spinningName =
              candidates[_previewRandom.nextInt(candidates.length)].name;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          AppConstants.appName,
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: Consumer<DiceProvider>(
        builder: (context, provider, _) {
          final List<String> filterOptions = [
            AppConstants.categoryAll,
            ...provider.categoryNames,
          ];
          final List<SpotModel> candidates = provider.filteredSpots;
          final SpotModel? winner = provider.currentWinner;

          return Column(
            children: [
              SizedBox(
                height: 58,
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  scrollDirection: Axis.horizontal,
                  itemCount: filterOptions.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final String category = filterOptions[index];
                    final bool isSelected =
                        provider.selectedCategory == category;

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
                    children: [
                      if (_isSpinning)
                        _buildSpinningCard()
                      else if (winner != null)
                        _buildWinnerCard(context, provider, winner)
                      else
                        _buildIdleCard(provider, candidates.length),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryBlue,
                            foregroundColor: AppTheme.pureWhite,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          onPressed: _isSpinning || candidates.isEmpty
                              ? null
                              : () => _startSpin(provider),
                          icon: const Icon(Icons.casino_rounded),
                          label: Text(
                            _isSpinning ? 'MENGACAK...' : 'ACAK TEMPAT!',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildIdleCard(DiceProvider provider, int candidateCount) {
    final bool hasNoDataAtAll = provider.spots.isEmpty;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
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
              Icons.casino_rounded,
              size: 44,
              color: AppTheme.primaryBlue,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            hasNoDataAtAll
                ? 'Daftar Tempat Masih Kosong'
                : 'Bingung Mau Makan di Mana?',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppTheme.deepNavy,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            hasNoDataAtAll
                ? 'Tambahkan kategori dan tempat makan pribadimu terlebih dahulu di tab Tempat untuk mulai mengacak.'
                : 'Tersedia $candidateCount pilihan tempat pada kategori "${provider.selectedCategory}".',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, color: AppTheme.mutedSlate),
          ),
        ],
      ),
    );
  }

  Widget _buildSpinningCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppTheme.pureWhite,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.primaryBlue, width: 1.5),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.autorenew_rounded,
            size: 42,
            color: AppTheme.primaryBlue,
          ),
          const SizedBox(height: 16),
          const Text(
            'Mencari rekomendasi terbaik...',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppTheme.mutedSlate,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _spinningName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppTheme.deepNavy,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWinnerCard(
    BuildContext context,
    DiceProvider provider,
    SpotModel winner,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1D4ED8), Color(0xFF2563EB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.pureWhite.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${winner.category} • ${winner.priceTier}',
              style: const TextStyle(
                color: AppTheme.pureWhite,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            winner.name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppTheme.pureWhite,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (winner.notes.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              winner.notes,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppTheme.pureWhite.withValues(alpha: 0.9),
                fontSize: 13,
              ),
            ),
          ],
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.pureWhite,
                    side: const BorderSide(color: AppTheme.pureWhite),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => _startSpin(provider),
                  child: const Text(
                    'Acak Ulang',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.pureWhite,
                    foregroundColor: AppTheme.primaryBlue,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () async {
                    await provider.confirmCurrentWinner();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Pilihan "${winner.name}" dicatat ke Riwayat!',
                        ),
                        backgroundColor: AppTheme.primaryBlue,
                      ),
                    );
                  },
                  child: const Text(
                    'Gas Ke Sini!',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
