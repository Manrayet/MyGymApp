import 'package:flutter/widgets.dart';

/// Tiny string table (no code generation). Column order: en, it, es, fr, de.
/// A missing or empty translation falls back to English.
abstract final class AppStrings {
  static const List<Locale> supported = [
    Locale('en'),
    Locale('it'),
    Locale('es'),
    Locale('fr'),
    Locale('de'),
  ];

  static const Map<String, List<String>> _table = {
    'home': ['Home', 'Home', 'Inicio', 'Accueil', 'Start'],
    'timer': ['Timer', 'Timer', 'Timer', 'Minuteur', 'Timer'],
    'stats': ['Stats', 'Statistiche', 'Datos', 'Stats', 'Statistik'],
    'account': ['Account', 'Account', 'Cuenta', 'Compte', 'Konto'],
    'mySchedule': ['My schedule', 'La mia scheda', 'Mi plan', 'Mon programme', 'Mein Plan'],
    'upcoming': ['Upcoming', 'In programma', 'Próximos', 'À venir', 'Demnächst'],
    'noUpcoming': ['Nothing else planned in this period.', 'Nient’altro in programma nel periodo.', 'Nada más en este periodo.', 'Rien d’autre sur la période.', 'Nichts weiter in diesem Zeitraum.'],
    'nothingPlanned': ['Nothing planned for this day.', 'Niente in programma per oggi.', 'Nada planificado este día.', 'Rien de prévu ce jour.', 'Nichts geplant.'],
    'addWorkout': ['Add workout', 'Aggiungi scheda', 'Añadir rutina', 'Ajouter', 'Training anlegen'],
    'today': ['Today', 'Oggi', 'Hoy', 'Aujourd’hui', 'Heute'],
    'profile': ['Profile', 'Profilo', 'Perfil', 'Profil', 'Profil'],
    'preferences': ['Preferences', 'Preferenze', 'Preferencias', 'Préférences', 'Einstellungen'],
    'workouts': ['Workouts', 'Allenamenti', 'Entrenos', 'Séances', 'Trainings'],
    'data': ['Data', 'Dati', 'Datos', 'Données', 'Daten'],
    'about': ['About', 'Info', 'Información', 'À propos', 'Info'],
    'nickname': ['Nickname', 'Nickname', 'Apodo', 'Pseudo', 'Spitzname'],
    'weight': ['Weight', 'Peso', 'Peso', 'Poids', 'Gewicht'],
    'height': ['Height', 'Altezza', 'Altura', 'Taille', 'Größe'],
    'heightHint': ['Used for future weights only', 'Vale solo per i pesi futuri', 'Solo para pesos futuros', 'Pour les futurs poids', 'Nur für künftige Werte'],
    'athlete': ['Athlete', 'Atleta', 'Atleta', 'Athlète', 'Athlet'],
    'changePhoto': ['Change photo', 'Cambia foto', 'Cambiar foto', 'Changer la photo', 'Foto ändern'],
    'removePhoto': ['Remove photo', 'Rimuovi foto', 'Quitar foto', 'Retirer la photo', 'Foto entfernen'],
    'theme': ['Theme', 'Tema', 'Tema', 'Thème', 'Design'],
    'system': ['System', 'Sistema', 'Sistema', 'Système', 'System'],
    'light': ['Light', 'Chiaro', 'Claro', 'Clair', 'Hell'],
    'dark': ['Dark', 'Scuro', 'Oscuro', 'Sombre', 'Dunkel'],
    'timerHeader': ['Timer header', 'Intestazione timer', 'Cabecera del timer', 'En-tête minuteur', 'Timer-Kopfzeile'],
    'dots': ['Minimal (Dots)', 'Minimale (punti)', 'Mínima (puntos)', 'Minimal (points)', 'Minimal (Punkte)'],
    'segmented': ['Labeled', 'Con nomi', 'Con nombres', 'Avec noms', 'Mit Namen'],
    'language': ['Language', 'Lingua', 'Idioma', 'Langue', 'Sprache'],
    'weightUnit': ['Weight unit', 'Unità di peso', 'Unidad de peso', 'Unité de poids', 'Gewichtseinheit'],
    'heightUnit': ['Height unit', 'Unità di altezza', 'Unidad de altura', 'Unité de taille', 'Längeneinheit'],
    'haptics': ['Touch vibration', 'Vibrazione al tocco', 'Vibración táctil', 'Vibration tactile', 'Haptik'],
    'hapticsHint': ['Timers still vibrate when they end', 'I timer vibrano comunque alla fine', 'Los timers vibran al terminar', 'Les minuteurs vibrent à la fin', 'Timer vibrieren trotzdem'],
    'upcomingWindow': ['Upcoming: days after this week', 'In programma: giorni oltre la settimana', 'Próximos: días extra', 'À venir : jours en plus', 'Demnächst: Zusatztage'],
    'retention': ['Keep workouts for', 'Conserva le schede per', 'Conservar rutinas', 'Conserver les séances', 'Trainings behalten'],
    'months': ['{n} months', '{n} mesi', '{n} meses', '{n} mois', '{n} Monate'],
    'forever': ['Forever', 'Sempre', 'Siempre', 'Toujours', 'Immer'],
    'retentionHint': ['Older ones are deleted at launch', 'Le più vecchie vengono eliminate all’avvio', 'Las antiguas se borran al abrir', 'Les anciennes sont supprimées au démarrage', 'Ältere werden beim Start gelöscht'],
    'cleanNow': ['Clean now', 'Pulisci ora', 'Limpiar ahora', 'Nettoyer', 'Jetzt aufräumen'],
    'willDelete': ['{n} old workouts will be deleted. This cannot be undone.', '{n} schede vecchie verranno eliminate. Non si può annullare.', 'Se borrarán {n} rutinas antiguas. No se puede deshacer.', '{n} anciennes séances seront supprimées. Irréversible.', '{n} alte Trainings werden gelöscht. Unwiderruflich.'],
    'deleted': ['{n} workouts deleted', '{n} schede eliminate', '{n} rutinas borradas', '{n} séances supprimées', '{n} Trainings gelöscht'],
    'export': ['Export data', 'Esporta dati', 'Exportar datos', 'Exporter', 'Daten exportieren'],
    'exportHint': ['JSON backup, photos not included', 'Backup JSON, foto escluse', 'Copia JSON, sin fotos', 'Sauvegarde JSON sans photos', 'JSON-Backup ohne Fotos'],
    'import': ['Import data', 'Importa dati', 'Importar datos', 'Importer', 'Daten importieren'],
    'importWarning': ['Your data will be replaced with: {n} workouts.', 'I tuoi dati verranno sostituiti. Schede nel file: {n}.', 'Tus datos se reemplazarán. Rutinas: {n}.', 'Vos données seront remplacées. Séances : {n}.', 'Deine Daten werden ersetzt. Trainings: {n}.'],
    'imported': ['Data imported', 'Dati importati', 'Datos importados', 'Données importées', 'Daten importiert'],
    'invalidFile': ['This is not a valid backup', 'Il file non è un backup valido', 'El archivo no es válido', 'Fichier non valide', 'Ungültige Datei'],
    'failed': ['Something went wrong', 'Qualcosa è andato storto', 'Algo ha fallado', 'Une erreur est survenue', 'Etwas ist schiefgelaufen'],
    'notifications': ['Notifications', 'Notifiche', 'Notificaciones', 'Notifications', 'Mitteilungen'],
    'notificationsInfo': ['Notifications are not available yet.', 'Le notifiche non sono ancora disponibili.', 'Las notificaciones aún no están disponibles.', 'Les notifications ne sont pas encore disponibles.', 'Mitteilungen sind noch nicht verfügbar.'],
    'repository': ['GitHub repository', 'Repository GitHub', 'Repositorio GitHub', 'Dépôt GitHub', 'GitHub-Repository'],
    'copyLink': ['Copy link', 'Copia link', 'Copiar enlace', 'Copier le lien', 'Link kopieren'],
    'copied': ['Link copied', 'Link copiato', 'Enlace copiado', 'Lien copié', 'Link kopiert'],
    'version': ['Version', 'Versione', 'Versión', 'Version', 'Version'],
    'save': ['Save', 'Salva', 'Guardar', 'Enregistrer', 'Speichern'],
    'cancel': ['Cancel', 'Annulla', 'Cancelar', 'Annuler', 'Abbrechen'],
    'ok': ['OK', 'OK', 'OK', 'OK', 'OK'],
    'confirm': ['Confirm', 'Conferma', 'Confirmar', 'Confirmer', 'Bestätigen'],
    'invalidValue': ['Check the value', 'Controlla il valore', 'Revisa el valor', 'Vérifiez la valeur', 'Wert prüfen'],
  };

  static String of(String language, String key) {
    final row = _table[key];
    if (row == null) return key;
    final i = supported.indexWhere((l) => l.languageCode == language);
    final value = i < 0 || i >= row.length ? '' : row[i];
    return value.isEmpty ? row.first : value;
  }
}

extension AppStringsContext on BuildContext {
  /// Translated string; also makes the widget rebuild on language changes.
  String tr(String key, [Object? n]) {
    final text =
        AppStrings.of(Localizations.localeOf(this).languageCode, key);
    return n == null ? text : text.replaceFirst('{n}', '$n');
  }
}
