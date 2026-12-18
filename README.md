# Campus Trouvés

Application Flutter de suivi d’objets perdus et trouvés sur un campus. Chaque étudiant ne voit et ne modifie que ses propres déclarations.

## Fonctionnalités

- Inscription email / mot de passe, avec email de vérification
- Connexion email / mot de passe
- Connexion Google
- Mot de passe oublié
- Déconnexion et session conservée au redémarrage (persistance Firebase Auth)
- CRUD Firestore en temps réel : ajouter, afficher, modifier, supprimer
- Profil : nom et photo, images envoyées sur Cloudinary
- Validation des formulaires, indicateurs de chargement, bandeau hors connexion

## Écrans

1. Connexion
2. Inscription
3. Mot de passe oublié
4. Vérification de l’email
5. Liste des objets (temps réel, recherche, filtres)
6. Formulaire d’ajout / modification
7. Détail d’un objet
8. Profil

## Architecture MVVM

```
lib/
  models/            classes métier (AppUser, LostFoundItem)
  repositories/      interfaces
  data/              implémentations Firebase et Cloudinary
  viewmodels/        état et actions
  views/             écrans
```

L’interface ne parle pas directement à Firebase : elle passe par un ViewModel, qui appelle une interface de repository.

## Firebase

Projet : `flutterapptp6-284f3` (flutterAppTP6).

- Auth : email/mot de passe et Google activés
- Firestore : base `(default)`, région `eur3`
- Règles : `firestore.rules` — un utilisateur n’accède qu’à `users/{son uid}` et aux `items` dont `ownerId` est le sien
- Android : `com.campus.campus_trouves`, empreinte SHA-1 de debug déjà enregistrée

Déployer les règles :

```bash
firebase deploy --only firestore:rules
```

## Cloudinary

Upload non signé, sans secret dans l’application.

- Cloud name : `dvffr6r0p`
- Preset : `campus_trouves`

## Lancer

```bash
flutter pub get
flutter run
```

APK :

```bash
flutter build apk --release
```

Le fichier est dans `build/app/outputs/flutter-apk/app-release.apk`. L’APK de release est signé avec la clé debug, la même que celle enregistrée pour Google Sign-In.

## Démo orale (10 min)

1. Montrer l’arborescence MVVM et une interface (`ItemRepository`).
2. Inscription, message « email déjà utilisé » ou « mot de passe trop court ».
3. Vérification de l’email, puis connexion. Fermer et rouvrir l’app : la session est toujours là.
4. Ajouter un objet, le voir apparaître sans recharger (snapshot Firestore), le modifier, le supprimer.
5. Profil : changer le nom et la photo (URL Cloudinary).
6. Ouvrir `firestore.rules` et expliquer `ownerId == request.auth.uid`.
7. Couper le réseau : le bandeau « Pas de connexion » s’affiche.
