import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../models/history_model.dart';
import '../providers/dice_provider.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  String _formatDateTime(DateTime dateTime) {
    const List<String> months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final String day = dateTime.day.toString().padLeft(2, '0');
    final String month = months[dateTime.month - 1];
    final String hour = dateTime.hour.toString().padLeft(2, '0');
    final String minute = dateTime.minute.toString().padLeft(2, '0');
    return '$day $month ${dateTime.year} • $hour:$minute';
  }

  Future<void> _confirmClearHistory(
    BuildContext context,
    DiceProvider provider,
  ) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Semua Riwayat?'),
        content: const Text(
          'Seluruh catatan tempat yang pernah dipilih akan dihapus permanen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await provider.clearHistory();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DiceProvider>(
      builder: (context, provider, _) {
        final List<HistoryModel> items = provider.historyList;

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Riwayat Pilihan',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            actions: [
              if (items.isNotEmpty)
                IconButton(
                  tooltip: 'Bersihkan Riwayat',
                  icon: const Icon(Icons.delete_sweep_rounded),
                  onPressed: () => _confirmClearHistory(context, provider),
                ),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppTheme.pureWhite,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppTheme.blueOpacity18),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            Text(
                              '${provider.totalHistoryCount}',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.primaryBlue,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Total Terpilih',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.mutedSlate,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 40,
                        color: AppTheme.blueOpacity18,
                      ),
                      Expanded(
                        flex: 2,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Column(
                            children: [
                              Text(
                                provider.mostFrequentSpot,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.deepNavy,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Paling Sering Dikunjungi',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.mutedSlate,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: items.isEmpty
                    ? const Center(
                        child: Text(
                          'Belum ada riwayat.\nTekan "Gas Ke Sini!" setelah mengacak tempat.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppTheme.mutedSlate,
                            fontSize: 14,
                            height: 1.5,
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final HistoryModel entry = items[index];
                          return Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppTheme.pureWhite,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppTheme.blueOpacity18),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: const BoxDecoration(
                                    color: AppTheme.blueOpacity8,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.check_rounded,
                                    size: 20,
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
                                        entry.spotName,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: AppTheme.deepNavy,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${entry.category} • ${_formatDateTime(entry.pickedAt)}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppTheme.mutedSlate,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
