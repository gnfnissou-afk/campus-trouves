import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/utils/auth_error_mapper.dart';
import '../../models/item_status.dart';
import '../../models/lost_found_item.dart';
import '../../repositories/item_repository.dart';
import 'item_form_screen.dart';

class ItemDetailScreen extends StatelessWidget {
  const ItemDetailScreen({super.key, required this.item});

  static const route = '/item-detail';

  final LostFoundItem item;

  Future<void> _delete(BuildContext context, LostFoundItem current) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer cet objet ?'),
        content: const Text('Cette action est définitive.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) {
      return;
    }
    final ok = await _run(
      context,
      () => context.read<ItemRepository>().delete(current.id),
    );
    if (ok && context.mounted) {
      Navigator.pop(context);
    }
  }

  Future<void> _markReturned(BuildContext context, LostFoundItem current) async {
    final ok = await _run(
      context,
      () => context.read<ItemRepository>().update(
            current.copyWith(status: ItemStatus.returned),
          ),
    );
    if (!context.mounted) {
      return;
    }
    if (!ok) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Objet marqué comme rendu.')),
    );
  }

  Future<bool> _run(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    try {
      await action();
      return true;
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AuthErrorMapper.from(error).message)),
        );
      }
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<LostFoundItem>>(
      stream: context.read<ItemRepository>().watchMine(item.ownerId),
      builder: (context, snapshot) {
        final current = snapshot.data
                ?.where((entry) => entry.id == item.id)
                .firstOrNull ??
            item;
        return _DetailBody(
          item: current,
          onEdit: () => Navigator.pushNamed(
            context,
            ItemFormScreen.route,
            arguments: current,
          ),
          onDelete: () => _delete(context, current),
          onReturned: () => _markReturned(context, current),
        );
      },
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({
    required this.item,
    required this.onEdit,
    required this.onDelete,
    required this.onReturned,
  });

  final LostFoundItem item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onReturned;

  @override
  Widget build(BuildContext context) {
    final date = DateFormat("d MMMM yyyy 'à' HH:mm", 'fr').format(item.createdAt);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Détail'),
        actions: [
          IconButton(
            tooltip: 'Modifier',
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (item.photoUrl != null && item.photoUrl!.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: CachedNetworkImage(
                imageUrl: item.photoUrl!,
                height: 220,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          const SizedBox(height: 16),
          Text(item.title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              Chip(label: Text(item.status.label)),
              Chip(label: Text(item.category)),
            ],
          ),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.place_outlined),
            title: Text(item.location),
            subtitle: Text(date),
          ),
          Text(item.description),
          const SizedBox(height: 24),
          if (item.status != ItemStatus.returned)
            FilledButton.icon(
              onPressed: onReturned,
              icon: const Icon(Icons.check),
              label: const Text('Marquer comme rendu'),
            ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline),
            label: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }
}
