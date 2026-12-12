import 'package:flutter/material.dart';

import '../models/portfolio_collection.dart';
import '../theme/app_theme.dart';

class CollectionCard extends StatelessWidget {
  const CollectionCard({super.key, required this.project});
  final PortfolioCollection project;

  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: line),
      borderRadius: BorderRadius.circular(4),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AspectRatio(
          aspectRatio: 4 / 3,
          child: ColoredBox(
            color: cover,
            child: Center(child: Text('Нет обложки')),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                project.title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (project.description.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(project.description),
                ),
              const SizedBox(height: 8),
              const Text('0 работ · локальный черновик'),
            ],
          ),
        ),
      ],
    ),
  );
}
