import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/home_shell.dart';
import 'services/shop_state.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final state = ShopState(prefs);
  await state.load();
  runApp(GlowBeautyApp(state: state));
}

class GlowBeautyApp extends StatelessWidget {
  const GlowBeautyApp({super.key, required this.state});

  final ShopState state;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Glow Beauty',
      theme: AppTheme.lightTheme,
      home: HomeShell(state: state),
    );
  }
}
