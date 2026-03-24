// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'El Salvador App';

  @override
  String get splashTitle => 'El Salvador';

  @override
  String get splashSubtitle => 'app';

  @override
  String get authHeader => 'La nueva forma de turistear en El Salvador';

  @override
  String get authEmailHint => 'Correo electrónico';

  @override
  String get authPasswordHint => 'Contraseña';

  @override
  String get authLoginButton => 'Iniciar Sesión';

  @override
  String get authSignUpButton => 'Registrarse';

  @override
  String get authOrContinue => 'O continuar con';

  @override
  String get authGoogle => 'Google';

  @override
  String get authApple => 'Apple';

  @override
  String get authFacebook => 'Facebook';

  @override
  String get onboardingAge => '¿Cuántos años tienes?';

  @override
  String get onboardingGroup => '¿Cuántas personas viajan?';

  @override
  String get onboardingDays => '¿Cuántos días te quedarás?';

  @override
  String get onboardingZone => '¿Qué zona prefieres?';

  @override
  String get onboardingInterests => '¿Cuáles son tus intereses?';

  @override
  String get onboardingNext => 'Siguiente';

  @override
  String get onboardingStart => '¡Comienza a Explorar!';

  @override
  String get onboardingYears => 'años';

  @override
  String get onboardingPeople => 'personas';

  @override
  String get onboardingDaysLabel => 'días';

  @override
  String get zoneCentral => 'Central';

  @override
  String get zoneOccidental => 'Occidental';

  @override
  String get zoneOriental => 'Oriental';

  @override
  String get interestAdventure => 'Aventura';

  @override
  String get interestHistory => 'Historia';

  @override
  String get interestReligious => 'Religioso';

  @override
  String get interestGastronomy => 'Gastronomía';

  @override
  String get interestCultural => 'Cultural';

  @override
  String get interestBeaches => 'Playas/Lagos/Cascadas';

  @override
  String get interestBusiness => 'Negocios';

  @override
  String get interestWellness => 'Bienestar';

  @override
  String get interestMitur => 'MITUR';

  @override
  String get interestSports => 'Deportes';

  @override
  String get interestInstagrammable => 'Instagrameable';

  @override
  String get tabHome => 'Inicio';

  @override
  String get tabExplore => 'Explorar';

  @override
  String get tabItinerary => 'Itinerario';

  @override
  String get tabSaved => 'Guardados';

  @override
  String get tabProfile => 'Perfil';

  @override
  String get homePopular => 'Selecciones Populares';

  @override
  String get homeRecommendations => 'Recomendaciones de la App';

  @override
  String get homeRecent => 'Visitados Recientemente';

  @override
  String get homeEvents => 'Próximos Eventos y Festivales';

  @override
  String get explorePlaceholder => 'Buscar destinos...';

  @override
  String get exploreFilterRegion => 'Región';

  @override
  String get exploreFilterFood => 'Tipo de Comida';

  @override
  String get exploreFilterCategory => 'Categoría';

  @override
  String get detailDescription => 'Descripción';

  @override
  String get detailReviews => 'Reseñas';

  @override
  String get detailOpenMaps => 'Abrir en Google Maps';

  @override
  String get detailOpenWaze => 'Abrir en Waze';

  @override
  String get detailAddItinerary => 'Agregar al Itinerario';

  @override
  String get reviewLocal => 'Residente Local';

  @override
  String get reviewForeigner => 'Extranjero';

  @override
  String get savedTitle => 'Lugares Guardados';

  @override
  String get savedEmpty => 'Aún no hay lugares guardados';

  @override
  String get savedSwipeHint => 'Desliza a la derecha para guardar destinos';

  @override
  String get profileDaysInSV => 'Días en El Salvador';

  @override
  String get profileMyReviews => 'Mis Reseñas';

  @override
  String get profileMyPhotos => 'Mis Fotos';

  @override
  String get profileSettings => 'Configuración';

  @override
  String get profileLanguage => 'Idioma';

  @override
  String get profileDistanceUnit => 'Unidad de Distancia';

  @override
  String get profileSupport => 'Soporte';

  @override
  String get profileLogout => 'Cerrar Sesión';

  @override
  String get itineraryTitle => 'Mi Itinerario';

  @override
  String get itineraryEmpty => 'Aún no hay actividades';

  @override
  String get itineraryAutoGenerate => 'Auto-Generar Ruta';

  @override
  String get itineraryNotification => 'Notificación';

  @override
  String itineraryDay(int number) {
    return 'Día $number';
  }

  @override
  String rating(String value) {
    return '$value estrellas';
  }

  @override
  String get swipeDiscover => 'Descubrir';

  @override
  String get swipeNoMore => '¡Has visto todos los destinos!';

  @override
  String get swipeReset => 'Reiniciar y Descubrir Más';

  @override
  String get swipeUndo => 'Deshacer';

  @override
  String get swipeDislike => 'No me gusta';

  @override
  String get swipeAddItinerary => 'Agregar al Itinerario';

  @override
  String get swipeSave => 'Guardar';

  @override
  String get swipeShare => 'Compartir';

  @override
  String get swipeSaved => '¡Guardado!';

  @override
  String get swipeRemoved => 'Eliminado';

  @override
  String get swipeUndone => '¡Deshecho!';

  @override
  String swipeSharedLink(String name) {
    return '¡Mira $name en El Salvador App!';
  }

  @override
  String get detailDifficulty => 'Dificultad';

  @override
  String get detailActivities => 'Actividades';

  @override
  String get detailSpecifications => 'Información Clave';

  @override
  String get detailRecentReviews => 'Reseñas Recientes';

  @override
  String get detailDistance => 'Distancia';

  @override
  String get notificationsTitle => 'Notificaciones';

  @override
  String get notificationsEmpty => 'Sin notificaciones';

  @override
  String get notificationsMarkAllRead => 'Marcar todo como leído';

  @override
  String get guideBubbleWelcome => '¡Bienvenido! Te mostraremos la app.';

  @override
  String get guideBubbleSwipe =>
      '¡Desliza a la derecha para guardar, a la izquierda para saltar!';

  @override
  String get guideBubbleExplore => 'Descubre destinos increíbles aquí.';

  @override
  String get guideBubbleItinerary => 'Planifica tu itinerario perfecto.';

  @override
  String get guideBubbleProfile => 'Personaliza tus preferencias de viaje.';

  @override
  String get guideBubbleSkip => 'Saltar';

  @override
  String get guideBubbleNext => 'Siguiente';

  @override
  String get guideBubbleDone => '¡Entendido!';

  @override
  String get seeAll => 'Ver Todo';
}
