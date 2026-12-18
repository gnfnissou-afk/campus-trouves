/// Constantes publiques de l'application.
///
/// Le secret Cloudinary n'est jamais embarqué : l'upload mobile utilise
/// un preset non signé (`campus_trouves`).
class AppConfig {
  const AppConfig._();

  static const String appName = 'Campus Trouvés';

  static const String cloudinaryCloudName = 'dvffr6r0p';
  static const String cloudinaryUploadPreset = 'campus_trouves';

  /// Client OAuth web (type 3) requis par Google Sign-In sur Android.
  static const String googleServerClientId =
      '334527805089-6uvo4ielli137hp7ilu1copaqhoq7c83.apps.googleusercontent.com';
}
