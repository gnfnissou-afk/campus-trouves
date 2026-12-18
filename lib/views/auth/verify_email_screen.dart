import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/auth_viewmodel.dart';
import '../widgets/loading_button.dart';
import '../widgets/offline_banner.dart';

class VerifyEmailScreen extends StatelessWidget {
  const VerifyEmailScreen({super.key});

  static const route = '/verify-email';

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final email = auth.user?.email ?? 'votre adresse';
    return Scaffold(
      appBar: AppBar(title: const Text('Vérification')),
      body: Column(
        children: [
          const OfflineBanner(),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.mark_email_unread_outlined, size: 72),
                  const SizedBox(height: 16),
                  Text(
                    'Confirmez $email',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Un email de vérification a été envoyé. Ouvrez le lien, puis revenez ici.',
                  ),
                  const SizedBox(height: 24),
                  if (auth.error != null)
                    Text(
                      auth.error!,
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  const Spacer(),
                  LoadingButton(
                    label: 'J\'ai vérifié mon email',
                    loading: auth.busy,
                    onPressed: () => context.read<AuthViewModel>().refreshUser(),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: auth.busy
                        ? null
                        : () => context.read<AuthViewModel>().resendVerification(),
                    child: const Text('Renvoyer l\'email'),
                  ),
                  TextButton(
                    onPressed: auth.busy
                        ? null
                        : () => context.read<AuthViewModel>().signOut(),
                    child: const Text('Se déconnecter'),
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
