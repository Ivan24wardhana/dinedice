import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/app_constants.dart';
import 'core/app_theme.dart';
import 'providers/dice_provider.dart';
import 'screens/main_navigation.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DineDiceApp());
}

class DineDiceApp extends StatelessWidget {
  const DineDiceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<DiceProvider>(
      create: (_) => DiceProvider()..loadInitialData(),
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const MainNavigation(),
      ),
    );
  }
}
