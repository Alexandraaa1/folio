import 'package:flutter/material.dart';

import 'screens/projects_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const FolioApp());
}

class FolioApp extends StatelessWidget {
  const FolioApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'folio.',
    debugShowCheckedModeBanner: false,
    theme: appTheme,
    home: const ProjectsScreen(),
  );
}
