import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/utils/validators.dart';
import '../../models/app_user.dart';
import '../../repositories/image_storage_repository.dart';
import '../../repositories/user_repository.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/profile_viewmodel.dart';
import '../widgets/loading_button.dart';
import '../widgets/offline_banner.dart';
import '../widgets/user_avatar.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const route = '/profile';

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ProfileViewModel(
        users: context.read<UserRepository>(),
        images: context.read<ImageStorageRepository>(),
      ),
      child: const _ProfileBody(),
    );
  }
}

class _ProfileBody extends StatefulWidget {
  const _ProfileBody();

  @override
  State<_ProfileBody> createState() => _ProfileBodyState();
}

class _ProfileBodyState extends State<_ProfileBody> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  String? _localPhoto;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthViewModel>().user!;
    _name = TextEditingController(text: user.displayName);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
      maxWidth: 1000,
    );
    if (file != null) {
      setState(() => _localPhoto = file.path);
    }
  }

  Future<void> _save(AppUser user) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final ok = await context.read<ProfileViewModel>().save(
          user: user,
          displayName: _name.text,
          localPhotoPath: _localPhoto,
        );
    if (ok && mounted) {
      await context.read<AuthViewModel>().refreshUser();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final profile = context.watch<ProfileViewModel>();
    final user = auth.user!;

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: Column(
        children: [
          const OfflineBanner(),
          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Center(
                    child: Stack(
                      children: [
                        UserAvatar(user: user, radius: 48),
                        if (_localPhoto != null)
                          const Positioned(
                            left: 0,
                            top: 0,
                            child: CircleAvatar(
                              radius: 12,
                              child: Icon(Icons.check, size: 14),
                            ),
                          ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: IconButton.filled(
                            onPressed: _pickPhoto,
                            icon: const Icon(Icons.photo_camera_outlined),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(user.email, textAlign: TextAlign.center),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _name,
                    decoration: const InputDecoration(labelText: 'Nom'),
                    validator: Validators.displayName,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'La photo est envoyée sur Cloudinary. Seul votre compte peut modifier ce profil.',
                  ),
                  if (profile.error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      profile.error!,
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  ],
                  if (profile.success != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      profile.success!,
                      style: TextStyle(color: Theme.of(context).colorScheme.primary),
                    ),
                  ],
                  const SizedBox(height: 20),
                  LoadingButton(
                    label: 'Enregistrer',
                    loading: profile.saving || auth.busy,
                    onPressed: () => _save(user),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: auth.busy
                        ? null
                        : () => context.read<AuthViewModel>().signOut(),
                    icon: const Icon(Icons.logout),
                    label: const Text('Se déconnecter'),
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
