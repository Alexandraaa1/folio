import 'package:flutter/material.dart';

import '../models/portfolio_collection.dart';

class CollectionDialog extends StatefulWidget {
  const CollectionDialog({super.key});

  @override
  State<CollectionDialog> createState() => _CollectionDialogState();
}

class _CollectionDialogState extends State<CollectionDialog> {
  final form = GlobalKey<FormState>();
  String title = '';
  String description = '';

  void save() {
    // Сначала проверяем поля, затем вызываем onSaved для каждого поля.
    if (!form.currentState!.validate()) {
      return;
    }
    form.currentState!.save();
    Navigator.pop(
      context,
      PortfolioCollection(title: title, description: description),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    title: const Text('Новая подборка'),
    content: SizedBox(
      width: 420,
      child: Form(
        key: form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Подборка хранится только до обновления страницы.'),
            const SizedBox(height: 24),
            TextFormField(
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Название'),
              textInputAction: TextInputAction.next,
              validator: (text) {
                if (text == null || text.trim().isEmpty) {
                  return 'Введите название';
                }
                return null;
              },
              onSaved: (text) => title = text!.trim(),
            ),
            const SizedBox(height: 16),
            TextFormField(
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Описание',
                hintText: 'Необязательно',
                alignLabelWithHint: true,
              ),
              onSaved: (text) => description = text!.trim(),
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Отмена'),
      ),
      FilledButton(onPressed: save, child: const Text('Создать')),
    ],
  );
}
