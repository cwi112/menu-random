import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/utils/asset_licenses.dart';
import 'menu/menu_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AssetLicenses.register();
  final prefs = await SharedPreferences.getInstance();
  runApp(MenuApp(store: MenuStore(prefs)));
}
