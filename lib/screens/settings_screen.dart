import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_constants.dart';
import '../core/app_theme.dart';
import '../providers/dice_provider.dart';
import 'categories_screen.dart';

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
                          Icons.category_rounded,
                          color: AppTheme.primaryBlue,
                        ),
                      ),
                      title: const Text(
                        'Kelola Kategori Tempat',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.deepNavy,
                        ),
                      ),
                      subtitle: Text(
                        '${provider.categories.length} kategori tersimpan',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.mutedSlate,
                        ),
                      ),
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        color: AppTheme.mutedSlate,
                      ),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const CategoriesScreen(),
                          ),
                        );
                      },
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Image.asset(
                          'assets/images/logodinedice.png',
                          width: 80,
                          height: 80,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Tentang Aplikasi',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.deepNavy,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const _InfoRow(
                      label: 'Nama Aplikasi',
                      value:
                          '${AppConstants.appName} (${AppConstants.appTagline})',
                    ),
                    const SizedBox(height: 8),
                    const _InfoRow(
                      label: 'Versi Rilis',
                      value: 'v${AppConstants.appVersion}',
                    ),
                    const SizedBox(height: 8),
                    const _InfoRow(
                      label: 'Database Lokal',
                      value:
                          '${AppConstants.dbName} (Schema v${AppConstants.dbVersion})',
                    ),
                    const SizedBox(height: 8),
                    const _InfoRow(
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
