import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/connectivity_viewmodel.dart';

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final online = context.watch<ConnectivityViewModel>().online;
    if (online) {
      return const SizedBox.shrink();
    }
    return Material(
      color: const Color(0xFF8A3B12),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: const [
              Icon(Icons.wifi_off, color: Colors.white, size: 18),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Pas de connexion. Les données déjà chargées restent visibles.',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
