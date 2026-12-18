import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/utils/validators.dart';
import '../../models/item_status.dart';
import '../../models/lost_found_item.dart';
import '../../repositories/image_storage_repository.dart';
import '../../repositories/item_repository.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/item_form_viewmodel.dart';
import '../widgets/loading_button.dart';
import '../widgets/offline_banner.dart';

class ItemFormScreen extends StatelessWidget {
  const ItemFormScreen({super.key, this.item});

  static const route = '/item-form';

  final LostFoundItem? item;

  @override
  Widget build(BuildContext context) {
    final user = context.read<AuthViewModel>().user!;
    return ChangeNotifierProvider(
      create: (context) => ItemFormViewModel(
        items: context.read<ItemRepository>(),
        images: context.read<ImageStorageRepository>(),
        ownerId: user.uid,
        existing: item,
      ),
      child: _ItemFormBody(item: item),
    );
  }
}

class _ItemFormBody extends StatefulWidget {
  const _ItemFormBody({required this.item});

  final LostFoundItem? item;

  @override
  State<_ItemFormBody> createState() => _ItemFormBodyState();
}

class _ItemFormBodyState extends State<_ItemFormBody> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _location;
  late String _category;
  late ItemStatus _status;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _title = TextEditingController(text: item?.title ?? '');
    _description = TextEditingController(text: item?.description ?? '');
    _location = TextEditingController(text: item?.location ?? '');
    _category = item?.category ?? ItemCategories.all.first;
    _status = item?.status ?? ItemStatus.lost;
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _location.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
      maxWidth: 1400,
    );
    if (file != null && mounted) {
      context.read<ItemFormViewModel>().setLocalPhoto(file.path);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final ok = await context.read<ItemFormViewModel>().save(
          title: _title.text,
          description: _description.text,
          category: _category,
          location: _location.text,
          status: _status,
        );
    if (ok && mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final form = context.watch<ItemFormViewModel>();
    return Scaffold(
      appBar: AppBar(
        title: Text(form.isEditing ? 'Modifier l\'objet' : 'Nouvel objet'),
      ),
      body: Column(
        children: [
          const OfflineBanner(),
          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  SegmentedButton<ItemStatus>(
                    segments: [
                      for (final status in ItemStatus.values)
                        ButtonSegment(value: status, label: Text(status.label)),
                    ],
                    selected: {_status},
                    onSelectionChanged: (value) => setState(() => _status = value.first),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _title,
                    decoration: const InputDecoration(labelText: 'Titre'),
                    validator: (value) => Validators.requiredText(value, 'Le titre'),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _category,
                    decoration: const InputDecoration(labelText: 'Catégorie'),
                    items: [
                      for (final category in ItemCategories.all)
                        DropdownMenuItem(value: category, child: Text(category)),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _category = value);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _location,
                    decoration: const InputDecoration(
                      labelText: 'Lieu',
                      hintText: 'Bibliothèque, hall A, cafétéria…',
                    ),
                    validator: (value) => Validators.requiredText(value, 'Le lieu'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _description,
                    minLines: 3,
                    maxLines: 5,
                    decoration: const InputDecoration(labelText: 'Description'),
                    validator: (value) =>
                        Validators.requiredText(value, 'La description'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _pickPhoto,
                    icon: const Icon(Icons.photo_outlined),
                    label: Text(
                      form.localPhotoPath == null
                          ? 'Ajouter une photo'
                          : 'Photo sélectionnée',
                    ),
                  ),
                  if (form.error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      form.error!,
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  ],
                  const SizedBox(height: 20),
                  LoadingButton(
                    label: form.isEditing ? 'Enregistrer' : 'Ajouter',
                    loading: form.saving,
                    onPressed: _save,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
