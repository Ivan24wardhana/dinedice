import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_constants.dart';
import '../core/app_theme.dart';
import '../providers/dice_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmResetSeed(
    BuildContext context,
    DiceProvider provider,
  ) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset Data Tempat Bawaan?'),
        content: const Text(
          'Daftar tempat saat ini akan diganti kembali ke 6 data contoh bawaan aplikasi.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Reset Data'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await provider.resetToDefaultSpots();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('6 data tempat makan bawaan berhasil dipulihkan.'),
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
          'Pengaturan',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Consumer<DiceProvider>(
        builder: (context, provider, _) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                decoration: BoxDecoration(
                  color: AppTheme.pureWhite,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.blueOpacity18),
                ),
                child: Column(
                  children: [
                    SwitchListTile(
                      title: const Text(
                        'Getaran Haptic (Haptic Feedback)',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.deepNavy,
                        ),
                      ),
                      subtitle: const Text(
                        'Aktifkan getaran fisik saat roda pengacak berputar',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppTheme.mutedSlate,
                        ),
                      ),
                      activeThumbColor: AppTheme.primaryBlue,
                      value: provider.isHapticEnabled,
                      onChanged: provider.toggleHaptic,
                    ),
                    const Divider(height: 1, color: AppTheme.blueOpacity18),
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.blueOpacity8,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.restore_rounded,
                          color: AppTheme.primaryBlue,
                        ),
                      ),
                      title: const Text(
                        'Pulihkan Data Tempat Bawaan',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.deepNavy,
                        ),
                      ),
                      subtitle: const Text(
                        'Kembalikan 6 tempat makan contoh ke database lokal',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppTheme.mutedSlate,
                        ),
                      ),
                      onTap: () => _confirmResetSeed(context, provider),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppTheme.pureWhite,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.blueOpacity18),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tentang Aplikasi',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.deepNavy,
                      ),
                    ),
                    SizedBox(height: 12),
                    _InfoRow(
                      label: 'Nama Aplikasi',
                      value:
                          '${AppConstants.appName} (${AppConstants.appTagline})',
                    ),
                    SizedBox(height: 8),
                    _InfoRow(
                      label: 'Versi Rilis',
                      value: 'v${AppConstants.appVersion}',
                    ),
                    SizedBox(height: 8),
                    _InfoRow(
                      label: 'Database Lokal',
                      value:
                          '${AppConstants.dbName} (Schema v${AppConstants.dbVersion})',
                    ),
                    SizedBox(height: 8),
                    _InfoRow(
                      label: 'Pengembang',
                      value: 'Ivan Kusuma Wardhana',
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: AppTheme.mutedSlate),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppTheme.deepNavy,
          ),
        ),
      ],
    );
  }
}
