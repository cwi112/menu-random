import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'menu/menu_store.dart';
import 'ui/home/home_page.dart';

class MenuApp extends StatelessWidget {
  const MenuApp({super.key, required this.store});

  final MenuStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '오늘 뭐 먹지',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: HomePage(store: store),
    );
  }
}
