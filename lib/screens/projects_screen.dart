import 'package:flutter/material.dart';

import '../models/portfolio_collection.dart';
import '../theme/app_theme.dart';
import '../widgets/collection_card.dart';
import '../widgets/collection_dialog.dart';

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});
  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  // Список живёт в памяти, пока открыт экран.
  final List<PortfolioCollection> projects = [];

  Future<void> createCollection() async {
    final project = await showDialog<PortfolioCollection>(
      context: context,
      builder: (context) => const CollectionDialog(),
    );

    // При отмене окно возвращает null.
    if (!mounted || project == null) {
      return;
    }
    setState(() {
      projects.insert(0, project);
    });
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final narrow = width < 640;
    double margin = 32;
    if (narrow) {
      margin = 20;
    } else if (width > 1056) {
      // На широком экране оставляем по центру 992 пикселя из макета.
      margin = (width - 992) / 2;
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            buildHeader(margin),
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(
                  horizontal: margin,
                  vertical: narrow ? 24 : 40,
                ),
                children: [
                  buildActions(narrow),
                  const SizedBox(height: 32),
                  if (projects.isEmpty)
                    buildEmptyView()
                  else
                    buildCards(narrow),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildHeader(double margin) {
    final styles = Theme.of(context).textTheme;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: margin),
      height: 67,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: line)),
      ),
      child: Row(
        children: [
          Text('folio.', style: styles.titleLarge),
          const Expanded(child: Text('Мои проекты', textAlign: TextAlign.end)),
        ],
      ),
    );
  }

  Widget buildActions(bool narrow) {
    final title = Text(
      'Мои проекты',
      style: Theme.of(context).textTheme.headlineMedium,
    );
    final button = FilledButton.icon(
      onPressed: createCollection,
      icon: const Icon(Icons.add, size: 18),
      label: const Text('Создать подборку'),
    );

    if (narrow) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [title, const SizedBox(height: 16), button],
      );
    }
    return Row(
      children: [
        Expanded(child: title),
        SizedBox(width: 210, child: button),
      ],
    );
  }

  Widget buildEmptyView() {
    final styles = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 96),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: line),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        children: [
          const Icon(Icons.folder_open_outlined, size: 40, color: muted),
          const SizedBox(height: 16),
          Text(
            'У вас пока нет подборок',
            style: styles.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'Создайте первую подборку своих работ',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget buildCards(bool narrow) {
    // Wrap сам переносит карточки, которые не помещаются в строку.
    return Wrap(
      spacing: 22,
      runSpacing: 24,
      children: [
        for (final project in projects)
          SizedBox(
            width: narrow ? double.infinity : 308,
            child: CollectionCard(project: project),
          ),
      ],
    );
  }
}
