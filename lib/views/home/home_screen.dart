import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/item_status.dart';
import '../../models/lost_found_item.dart';
import '../../repositories/item_repository.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/item_list_viewmodel.dart';
import '../items/item_detail_screen.dart';
import '../items/item_form_screen.dart';
import '../profile/profile_screen.dart';
import '../widgets/offline_banner.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthViewModel>().user!;
    return ChangeNotifierProvider(
      create: (context) => ItemListViewModel(
        repository: context.read<ItemRepository>(),
        ownerId: user.uid,
      ),
      child: const _HomeBody(),
    );
  }
}

class _HomeBody extends StatelessWidget {
  const _HomeBody();

  @override
  Widget build(BuildContext context) {
    final list = context.watch<ItemListViewModel>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes objets'),
        actions: [
          IconButton(
            tooltip: 'Profil',
            onPressed: () => Navigator.pushNamed(context, ProfileScreen.route),
            icon: const Icon(Icons.account_circle_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          const OfflineBanner(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Rechercher un titre ou un lieu',
              ),
              onChanged: context.read<ItemListViewModel>().setQuery,
            ),
          ),
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: [
                _FilterChip(label: 'Tous', selected: list.filter == null, onTap: () => list.setFilter(null)),
                for (final status in ItemStatus.values)
                  _FilterChip(
                    label: status.label,
                    selected: list.filter == status,
                    onTap: () => list.setFilter(status),
                  ),
              ],
            ),
          ),
          Expanded(child: _ItemList(viewModel: list)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, ItemFormScreen.route),
        icon: const Icon(Icons.add),
        label: const Text('Déclarer'),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
      ),
    );
  }
}

class _ItemList extends StatelessWidget {
  const _ItemList({required this.viewModel});

  final ItemListViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    if (viewModel.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (viewModel.error != null && viewModel.items.isEmpty) {
      return Center(child: Text(viewModel.error!));
    }
    if (viewModel.items.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Aucun objet pour le moment.\nDéclarez un objet perdu ou trouvé.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      itemCount: viewModel.items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final item = viewModel.items[index];
        return _ItemTile(item: item);
      },
    );
  }
}

class _ItemTile extends StatelessWidget {
  const _ItemTile({required this.item});

  final LostFoundItem item;

  @override
  Widget build(BuildContext context) {
    final date = DateFormat('d MMM yyyy', 'fr').format(item.createdAt);
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          child: Icon(
            item.status == ItemStatus.found
                ? Icons.search
                : item.status == ItemStatus.returned
                    ? Icons.check
                    : Icons.report_gmailerrorred,
          ),
        ),
        title: Text(item.title),
        subtitle: Text('${item.status.label} · ${item.location}\n$date'),
        isThreeLine: true,
        onTap: () => Navigator.pushNamed(
          context,
          ItemDetailScreen.route,
          arguments: item,
        ),
      ),
    );
  }
}
