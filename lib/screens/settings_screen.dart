import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_constants.dart';
import '../core/app_theme.dart';
import '../providers/dice_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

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
              Material(
                color: AppTheme.pureWhite,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: AppTheme.blueOpacity18),
                ),
                child: SwitchListTile(
                  title: const Text(
                    'Getaran Haptic (Haptic Feedback)',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.deepNavy,
                    ),
                  ),
                  subtitle: const Text(
                    'Aktifkan getaran fisik saat roda pengacak berputar',
                    style: TextStyle(fontSize: 13, color: AppTheme.mutedSlate),
                  ),
                  activeThumbColor: AppTheme.primaryBlue,
                  value: provider.isHapticEnabled,
                  onChanged: provider.toggleHaptic,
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
