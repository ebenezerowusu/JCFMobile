// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get begin => 'Comenzar';

  @override
  String get continueAsGuest => 'Continuar como invitado';

  @override
  String get signIn => 'Iniciar sesión';

  @override
  String get welcomeHeadline => 'Un camino de libertad y consciencia';

  @override
  String get welcomeSub =>
      'Enseñanzas, práctica y servicio para\nbuscadores sinceros listos para mirar hacia dentro.';

  @override
  String get onboardTitle1 => 'Sabiduría para el camino';

  @override
  String get onboardBody1 =>
      'Mira, escucha y lee enseñanzas que\nfomentan la consciencia y una vida despierta.';

  @override
  String get onboardTitle2 => 'Ve más profundo con InnerSpace';

  @override
  String get onboardBody2 =>
      'Construye una práctica constante, sigue tu progreso\ny avanza por un camino guiado de estudio interior.';

  @override
  String get onboardTitle3 => 'Aprender, reunirse y servir';

  @override
  String get onboardBody3 =>
      'Únete a programas, conecta con los centros\ny ayuda a llevar la obra adelante.';

  @override
  String get next => 'Siguiente';

  @override
  String get skip => 'Omitir';

  @override
  String get back => 'Atrás';

  @override
  String get continueLabel => 'Continuar';

  @override
  String pageCounter(int current, int total) {
    return '$current de $total';
  }

  @override
  String get chooseLanguage => 'Elige tu idioma';

  @override
  String get changeAnytimeSettings =>
      'Puedes cambiarlo en cualquier momento en Ajustes.';

  @override
  String get searchLanguages => 'Buscar idiomas';

  @override
  String get moreLanguages => 'Más idiomas';

  @override
  String get fewerLanguages => 'Menos idiomas';

  @override
  String get comingSoon => 'Próximamente';

  @override
  String get howToContinue => '¿Cómo deseas\ncontinuar?';

  @override
  String get pathSubtitle =>
      'Explora las enseñanzas públicas como invitado, o inicia sesión\npara tu experiencia de miembro o estudiante.';

  @override
  String get memberOrStudent => 'Miembro o estudiante';

  @override
  String get memberCardBody => 'Accede a tu aprendizaje, práctica y actividad.';

  @override
  String get guest => 'Invitado';

  @override
  String get guestCardBody => 'Explora enseñanzas y programas públicos.';

  @override
  String get otpNote =>
      'Sin contraseña. Te enviaremos un código de un solo uso.';

  @override
  String get brandTagline => 'VIDA CONSCIENTE PARA UNA HUMANIDAD MEJOR';

  @override
  String get stayConnected => 'Mantente conectado';

  @override
  String get stayConnectedSub =>
      'Recibe inspiración diaria, recordatorios de práctica\ny novedades importantes de los programas.';

  @override
  String get dailyInspiration => 'Inspiración diaria';

  @override
  String get practiceReminders => 'Recordatorios de práctica';

  @override
  String get programmeUpdates => 'Novedades de programas';

  @override
  String get enableNotifications => 'Activar notificaciones';

  @override
  String get notNow => 'Ahora no';

  @override
  String get welcomeBack => 'Bienvenido de nuevo';

  @override
  String get signInOptionsSub =>
      'Inicia sesión con el número de teléfono o el correo registrado en Jan Cosmic Foundation.';

  @override
  String get secureAndPrivate => 'SEGURO Y PRIVADO';

  @override
  String get continueWithPhone => 'Continuar con el teléfono';

  @override
  String get continueWithEmail => 'Continuar con el correo';

  @override
  String get noPasswordNeeded => 'No se necesita contraseña.';

  @override
  String get phoneNumber => 'Número de teléfono';

  @override
  String get emailAddress => 'Correo electrónico';

  @override
  String get sendCode => 'Enviar código';

  @override
  String get codeSentPhone =>
      'Te enviamos un código de 6 dígitos a tu teléfono.';

  @override
  String get codeSentEmail => 'Te enviamos un código de 6 dígitos a tu correo.';

  @override
  String get verificationCode => 'Código de 6 dígitos';

  @override
  String get verifySignIn => 'Verificar e iniciar sesión';

  @override
  String get invalidCode => 'Código no válido o caducado.';

  @override
  String get startOver => 'Usar otro teléfono o correo';

  @override
  String get genericError => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get signInWithPhone => 'Inicia sesión con tu teléfono';

  @override
  String get signInWithEmail => 'Inicia sesión con tu correo';

  @override
  String get oneTimeCodeSub =>
      'Te enviaremos un código de verificación de un solo uso.';

  @override
  String get useEmailInstead => 'Usar correo';

  @override
  String get usePhoneInstead => 'Usar teléfono';

  @override
  String get phoneMatchNote =>
      'Tu número debe coincidir con tu\nregistro JCF aprobado.';

  @override
  String get emailMatchNote =>
      'Tu correo debe coincidir con tu\nregistro JCF aprobado.';

  @override
  String get enterVerificationCode => 'Introduce el código de verificación';

  @override
  String codeSentToMasked(String destination) {
    return 'Enviamos un código de 6 dígitos a $destination.';
  }

  @override
  String get verifyAndContinue => 'Verificar y continuar';

  @override
  String resendCodeIn(String time) {
    return 'Reenviar código en $time';
  }

  @override
  String get changePhoneNumber => 'Cambiar número de teléfono';

  @override
  String get changeEmailAddress => 'Cambiar correo electrónico';

  @override
  String get didntReceiveCode => '¿No te llegó el código?';

  @override
  String get resendHelpSub =>
      'Revisa tus mensajes o pide un nuevo código de verificación.';

  @override
  String get resendCode => 'Reenviar código';

  @override
  String get contactSupport => 'Contactar con soporte';

  @override
  String get recordNotFoundTitle => 'No encontramos tus datos';

  @override
  String get recordNotFoundSub =>
      'El número o correo que has introducido no está\nvinculado a un registro JCF aprobado.';

  @override
  String get tryAnotherDetail => 'Probar con otro dato';

  @override
  String get approvalPendingChip => 'Aprobación pendiente';

  @override
  String get accessReviewTitle => 'Estamos revisando tu acceso';

  @override
  String get accessReviewSub =>
      'Encontramos tu registro, pero tu acceso de miembro o estudiante aún no está aprobado.';

  @override
  String get browseWhileWaiting =>
      'Puedes seguir explorando las\nenseñanzas públicas mientras esperas.';

  @override
  String get checkAgain => 'Comprobar de nuevo';

  @override
  String get stillPending => 'Aún pendiente: vuelve a intentarlo pronto.';

  @override
  String get memberStudentContent => 'CONTENIDO DE ESTUDIANTE';

  @override
  String get signInToContinue => 'Inicia sesión para continuar';

  @override
  String get premiumTeachingSub =>
      'Esta enseñanza está disponible para estudiantes aprobados de JCF.';

  @override
  String get returnToPublicTeachings => 'Volver a las enseñanzas públicas';

  @override
  String get sessionExpiredTitle => 'Tu sesión ha expirado';

  @override
  String get sessionExpiredSub =>
      'Por tu seguridad, verifica de nuevo tu identidad para continuar.';

  @override
  String get signInAgain => 'Iniciar sesión de nuevo';

  @override
  String get signOutQuestion => '¿Cerrar sesión?';

  @override
  String get signOutWarning =>
      'Necesitarás un nuevo código de verificación para volver a entrar en tu cuenta.';

  @override
  String get signOutConfirm => 'Cerrar sesión';

  @override
  String get staySignedIn => 'Seguir conectado';

  @override
  String get tabHome => 'Inicio';

  @override
  String get tabLearn => 'Aprender';

  @override
  String get tabPractice => 'Práctica';

  @override
  String get tabPrograms => 'Programas';

  @override
  String get tabMore => 'Más';

  @override
  String get dailyInspirationEyebrow => 'INSPIRACIÓN DIARIA';

  @override
  String get defaultQuote =>
      '«La libertad comienza cuando la consciencia se vuelve tu forma de vivir.»';

  @override
  String get readReflection => 'Leer la reflexión';

  @override
  String get beginYourJourney => 'Comienza tu camino';

  @override
  String get seeAll => 'Ver todo';

  @override
  String get watchATeaching => 'Mira una enseñanza';

  @override
  String get watchTeachingSub => 'Ideas para un mañana más brillante';

  @override
  String get tryAPractice => 'Prueba una práctica';

  @override
  String get tryPracticeSub => 'Herramientas sencillas para el día a día';

  @override
  String get findAProgramme => 'Encuentra un programa';

  @override
  String get findProgrammeSub => 'Profundiza a tu ritmo';

  @override
  String get liveUpcoming => 'En directo y próximos';

  @override
  String get latestPublicTeachings => 'Últimas enseñanzas públicas';

  @override
  String get signInBanner =>
      'Inicia sesión en tu experiencia de miembro o estudiante';

  @override
  String get signInBannerSub =>
      'Inicia sesión para prácticas, programas y más.';

  @override
  String greetingMorning(String name) {
    return 'Buenos días, $name';
  }

  @override
  String greetingAfternoon(String name) {
    return 'Buenas tardes, $name';
  }

  @override
  String greetingEvening(String name) {
    return 'Buenas noches, $name';
  }

  @override
  String welcomeBackName(String name) {
    return 'Bienvenido de nuevo,\n$name';
  }

  @override
  String get studentChip => 'Estudiante';

  @override
  String get studentTagline => 'Una mente más serena. Un tú más luminoso.';

  @override
  String get continueLearningEyebrow => 'CONTINUAR APRENDIENDO';

  @override
  String get resume => 'Reanudar';

  @override
  String get upcomingEyebrow => 'PRÓXIMO';

  @override
  String get viewDetails => 'Ver detalles';

  @override
  String get announcementEyebrow => 'ANUNCIO';

  @override
  String get learnMore => 'Saber más';

  @override
  String get myCard => 'Mi tarjeta';

  @override
  String get consultationAction => 'Consulta';

  @override
  String get consultationSub => 'Buscar orientación';

  @override
  String get giveAction => 'Donar';

  @override
  String get giveSub => 'Apoya nuestra labor';

  @override
  String get myGroups => 'Mis grupos';

  @override
  String get myGroupsSub => 'Conectar y crecer';

  @override
  String get innerspaceJourneyEyebrow => 'CAMINO INNERSPACE';

  @override
  String get continueLesson => 'Continuar la lección';

  @override
  String get todaysPractice => 'La práctica de hoy';

  @override
  String get startLabel => 'Comenzar';

  @override
  String get quickActions => 'Acciones rápidas';

  @override
  String get quickActionsSub => 'Todo lo que necesitas, al alcance de la mano.';

  @override
  String get membershipCardTitle => 'Tarjeta de miembro';

  @override
  String get membershipCardSub => 'Tu identidad Jan Cosmic';

  @override
  String get bookConsultation => 'Reservar consulta';

  @override
  String get bookConsultationSub => 'Conecta con nuestros guías';

  @override
  String get giveTileSub => 'Apoya un mañana mejor';

  @override
  String get myGroupsTileSub => 'Encuentra tu comunidad';

  @override
  String get guidanceRequest => 'Orientación';

  @override
  String get guidanceRequestSub => 'Pregunta. Explora. Evoluciona.';

  @override
  String get findCentre => 'Encuentra un centro';

  @override
  String get findCentreSub => 'Localiza un centro Jan Cosmic cerca de ti';

  @override
  String get myRegistrations => 'Mis inscripciones';

  @override
  String get myRegistrationsSub => 'Eventos y programas en los que participas';

  @override
  String get shopTitle => 'Tienda';

  @override
  String get shopSub => 'Elecciones conscientes para un mundo mejor';

  @override
  String get downloadsTitle => 'Descargas';

  @override
  String get downloadsSub => 'Recursos para tu camino';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsSub => 'Personaliza tu experiencia';

  @override
  String get comingSoonTitle => 'Próximamente';

  @override
  String get comingSoonBody =>
      'Esta parte de la app está en camino.\nVuelve pronto.';

  @override
  String get exploreRelated => 'Explorar la enseñanza relacionada';

  @override
  String get shareLabel => 'Compartir';

  @override
  String get shareInspirationTitle => 'Compartir inspiración';

  @override
  String get shareInspirationSub =>
      'Crea y comparte un mensaje que eleva.\nDifunde consciencia. Inspira un mañana mejor.';

  @override
  String get chooseStyle => 'Elige un estilo';

  @override
  String get differentLooks => 'Distintos estilos. El mismo mensaje.';

  @override
  String get styleLight => 'Claro';

  @override
  String get styleCosmic => 'Cósmico';

  @override
  String get styleMinimal => 'Minimalista';

  @override
  String get continueLearningTitle => 'Continuar aprendiendo';

  @override
  String activeSeriesCount(int count) {
    return '$count series activas';
  }

  @override
  String lessonsCompletedCount(int count) {
    return '$count lecciones completadas';
  }

  @override
  String get resumeLesson => 'Reanudar lección';

  @override
  String lessonXofY(int x, int y) {
    return 'Lección $x de $y';
  }

  @override
  String get recentlyViewed => 'Visto recientemente';

  @override
  String get filterAll => 'Todo';

  @override
  String get filterVideo => 'Vídeo';

  @override
  String get filterAudio => 'Audio';

  @override
  String get viewedToday => 'Visto hoy';

  @override
  String get viewedYesterday => 'Visto ayer';

  @override
  String viewedDaysAgo(int days) {
    return 'Visto hace $days días';
  }

  @override
  String get markComplete => 'Marcar como completada';

  @override
  String get completedLabel => 'Completada';

  @override
  String get nothingInProgress =>
      'Nada en curso todavía.\nAbre una lección para comenzar tu camino.';

  @override
  String get continuePracticeTitle => 'Continuar la práctica';

  @override
  String get practiceTagline => 'Un tú más consciente, un mundo más luminoso.';

  @override
  String dayStreak(int days) {
    return 'Racha de $days días';
  }

  @override
  String get keepGoing => '¡Sigue así!';

  @override
  String practicesCount(int count) {
    return '$count prácticas';
  }

  @override
  String get thisWeekShort => 'esta semana';

  @override
  String get todaysPracticeEyebrow => 'Práctica de hoy';

  @override
  String get guidedAudio => 'Audio guiado';

  @override
  String minutesShort(int min) {
    return '$min min';
  }

  @override
  String get thisWeekTitle => 'Esta semana';

  @override
  String get yourProgress => 'Tu progreso';

  @override
  String get weeklyGoal => 'Meta semanal';

  @override
  String nOfGoalPractices(int done, int goal) {
    return '$done de $goal prácticas';
  }

  @override
  String get yourPractices => 'Tus prácticas';

  @override
  String get viewPracticeHistory => 'Ver historial de prácticas';

  @override
  String get playAudio => 'Reproducir audio';

  @override
  String get markDone => 'Marcar como hecha';

  @override
  String get doneToday => 'Hecha por hoy';

  @override
  String get upcomingActivitiesTitle => 'Próximas actividades';

  @override
  String get upcomingActivitiesTagline => 'Únete, aprende y crece en comunidad';

  @override
  String get filterProgrammes => 'Programas';

  @override
  String get filterLive => 'En vivo';

  @override
  String get filterPractice => 'Práctica';

  @override
  String get todaySection => 'Hoy';

  @override
  String get tomorrowSection => 'Mañana';

  @override
  String get laterSection => 'Más adelante';

  @override
  String get liveSoonBadge => 'Pronto en vivo';

  @override
  String get onlineLabel => 'En línea';

  @override
  String get audiencePublic => 'Todos son bienvenidos';

  @override
  String get audienceStudents => 'Solo estudiantes';

  @override
  String get reminderOnSnack => 'Recordatorio activado: te avisaremos.';

  @override
  String get reminderOffSnack => 'Recordatorio eliminado.';

  @override
  String get signInForReminders => 'Inicia sesión para crear recordatorios.';

  @override
  String get noUpcoming => 'No hay nada programado todavía. Vuelve pronto.';

  @override
  String get announcementsTitle => 'Anuncios';

  @override
  String get announcementsTagline =>
      'Mantente al día con lo último de la comunidad JCF.';

  @override
  String get chipGeneral => 'General';

  @override
  String get chipStudents => 'Estudiantes';

  @override
  String get pinnedAnnouncement => 'Anuncio fijado';

  @override
  String get noAnnouncements => 'No hay anuncios todavía. Vuelve pronto.';

  @override
  String get headerTagline => 'Conciencia para un mañana mejor';

  @override
  String get searchTitle => 'Buscar';

  @override
  String get searchJcfTitle => 'Buscar en JCF';

  @override
  String get searchHint => 'Enseñanzas, programas y más';

  @override
  String get recentSearches => 'Búsquedas recientes';

  @override
  String get clearLabel => 'Borrar';

  @override
  String get browseByCategory => 'Explorar por categoría';

  @override
  String get categoryTeachings => 'Enseñanzas';

  @override
  String get categoryPractices => 'Prácticas';

  @override
  String get categoryProgrammes => 'Programas';

  @override
  String get categoryEvents => 'Eventos';

  @override
  String get categoryCentres => 'Centros';

  @override
  String get popularSearches => 'Búsquedas populares';

  @override
  String resultsFor(int count, String query) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count resultados',
      one: '1 resultado',
    );
    return '$_temp0 para “$query”';
  }

  @override
  String noResults(String query) {
    return 'Sin resultados para “$query”. Prueba con otra palabra.';
  }

  @override
  String get allLevelsChip => 'Todos los niveles';

  @override
  String get kindVideo => 'Vídeo';

  @override
  String get kindAudio => 'Audio';

  @override
  String get kindPractice => 'Práctica';

  @override
  String get kindProgramme => 'Programa';

  @override
  String get kindEvent => 'Evento';

  @override
  String get kindCentre => 'Centro';

  @override
  String get kindAnnouncement => 'Anuncio';

  @override
  String get alreadyPartOfJcf => '¿Miembro o estudiante?';

  @override
  String get statusLive => 'En vivo';

  @override
  String get statusStartingSoon => 'Comienza pronto';

  @override
  String get statusUpcoming => 'Próximamente';

  @override
  String get joinLive => 'Unirse en vivo';

  @override
  String get welcomeBackGeneric => 'Bienvenido de nuevo';

  @override
  String get continueYourJourney => 'Continúa tu camino';

  @override
  String get viewActivity => 'Ver actividad';

  @override
  String get continueLearningCta => 'Seguir aprendiendo';

  @override
  String get continuePracticeCta => 'Seguir practicando';

  @override
  String get watchNow => 'Ver ahora';

  @override
  String get listenNow => 'Escuchar';

  @override
  String get readNow => 'Leer';

  @override
  String get startCourse => 'Empezar curso';

  @override
  String get exploreSeries => 'Explorar serie';

  @override
  String get communitySection => 'Comunidad';

  @override
  String get readUpdate => 'Leer novedad';

  @override
  String get quickActionsTitle => 'Acciones rápidas';

  @override
  String get myLibrary => 'Mi biblioteca';

  @override
  String get myPrograms => 'Mis programas';

  @override
  String get savedLabel => 'Guardados';

  @override
  String get downloadsLabel => 'Descargas';

  @override
  String lessonProgress(int done, int total) {
    return '$done de $total lecciones';
  }

  @override
  String remainingTime(int minutes) {
    return '$minutes min restantes';
  }

  @override
  String get watchReplay => 'Ver repetición';

  @override
  String get noUpcomingEvents => 'No hay eventos próximos';

  @override
  String get offlineShowingSaved => 'Sin conexión: contenido guardado';

  @override
  String get retryLabel => 'Reintentar';

  @override
  String get sectionUnavailable => 'Esta sección no se pudo cargar.';

  @override
  String get notificationsTitle => 'Notificaciones';

  @override
  String get profileTitle => 'Perfil';

  @override
  String get studentChipLabel => 'Estudiante';

  @override
  String get myProgramEyebrow => 'MI PROGRAMA';

  @override
  String get continueProgram => 'Continuar programa';

  @override
  String get viewAllPrograms => 'Ver todos los programas';

  @override
  String get todaysLearning => 'Práctica de hoy';

  @override
  String get nextLiveClass => 'Próxima clase en vivo';

  @override
  String get viewSchedule => 'Ver horario';

  @override
  String get yourProgressTitle => 'Tu progreso';

  @override
  String get mentorSupport => 'Acompañamiento';

  @override
  String get importantUpdates => 'Avisos importantes';

  @override
  String get startLesson => 'Empezar lección';

  @override
  String get nextLesson => 'Siguiente lección';

  @override
  String get reviewLesson => 'Repasar lección';

  @override
  String get beginPractice => 'Empezar práctica';

  @override
  String get reviewPractice => 'Repasar práctica';

  @override
  String get completeNow => 'Completar ahora';

  @override
  String get allCaughtUp => 'Estás al día';

  @override
  String get joinClass => 'Unirse a la clase';

  @override
  String get viewClassSummary => 'Ver resumen';

  @override
  String get viewUpdate => 'Ver actualización';

  @override
  String get statusMissed => 'Perdida';

  @override
  String get statusCancelled => 'Cancelada';

  @override
  String get statusReplay => 'Repetición';

  @override
  String get statusNotStarted => 'Sin empezar';

  @override
  String get statusInProgress => 'En curso';

  @override
  String get statusCompleted => 'Completada';

  @override
  String get statusDueSoon => 'Vence pronto';

  @override
  String get statusOverdue => 'Vencida';

  @override
  String get statusExcused => 'Excusada';

  @override
  String get priorityUrgent => 'Urgente';

  @override
  String get priorityImportant => 'Importante';

  @override
  String get messageMentor => 'Escribir al mentor';

  @override
  String get viewMentor => 'Ver mentor';

  @override
  String get noMentorAssigned =>
      'Aún no tienes mentor asignado; el equipo del programa puede ayudarte.';

  @override
  String get viewProgress => 'Ver progreso';

  @override
  String get milestoneLocked => 'Bloqueado';

  @override
  String get milestoneAchieved => 'Logrado';

  @override
  String get myCourses => 'Mis cursos';

  @override
  String get scheduleLabel => 'Horario';

  @override
  String get assignmentsLabel => 'Tareas';

  @override
  String lessonsCompleted(int done, int total) {
    return '$done de $total lecciones';
  }

  @override
  String practicesCompleted(int done, int total) {
    return '$done de $total prácticas';
  }

  @override
  String programProgressSemantics(int percent) {
    return 'Progreso del programa, $percent por ciento.';
  }

  @override
  String dueLabel(String date) {
    return 'Vence el $date';
  }

  @override
  String get accessExpiredTitle => 'Tu acceso ha caducado';

  @override
  String get programPausedTitle => 'Este programa está en pausa';

  @override
  String get noProgramEnrolled => 'Todavía no estás inscrito en un programa.';

  @override
  String get pauseAndReflect => 'Pausa y reflexiona';

  @override
  String get markAsReflected => 'Marcar como reflexionado';

  @override
  String get reflectedLabel => 'Reflexionado';

  @override
  String get undoReflected => 'Deshacer';

  @override
  String get saveForLater => 'Guardar';

  @override
  String get savedLabel2 => 'Guardado';

  @override
  String get continueReflecting => 'Sigue reflexionando';

  @override
  String get shareAsImage => 'Compartir como imagen';

  @override
  String get shareLink => 'Compartir enlace';

  @override
  String get copyLink => 'Copiar enlace';

  @override
  String get linkCopied => 'Enlace copiado';

  @override
  String get previewCard => 'Vista previa';

  @override
  String get previousInspiration => 'Anterior';

  @override
  String get nextInspiration => 'Siguiente';

  @override
  String get backToHome => 'Volver al inicio';

  @override
  String readingTime(int minutes) {
    return '$minutes min de lectura';
  }

  @override
  String get inspirationUnavailable =>
      'Esta inspiración ya no está disponible.';

  @override
  String get exploreLatest => 'Ver las últimas inspiraciones';

  @override
  String get signInToSave => 'Inicia sesión para guardar esta inspiración.';

  @override
  String get signInToReflect => 'Inicia sesión para registrar tu reflexión.';

  @override
  String get textSize => 'Tamaño del texto';

  @override
  String get openInBrowser => 'Abrir en el navegador';

  @override
  String get listenToReflection => 'Escuchar esta reflexión';

  @override
  String get createShareCard => 'Crear tarjeta';

  @override
  String get resetLabel => 'Restablecer';

  @override
  String get formatSquare => 'Cuadrado';

  @override
  String get formatStory => 'Historia';

  @override
  String get chooseAStyle => 'Elige un estilo';

  @override
  String get textAlignment => 'Alineación del texto';

  @override
  String get alignStart => 'Inicio';

  @override
  String get alignCenter => 'Centro';

  @override
  String get alignEnd => 'Final';

  @override
  String get textColor => 'Color del texto';

  @override
  String get textLight => 'Claro';

  @override
  String get textDark => 'Oscuro';

  @override
  String get sizeSmall => 'Pequeño';

  @override
  String get sizeMedium => 'Mediano';

  @override
  String get sizeLarge => 'Grande';

  @override
  String get showLogo => 'Mostrar logo';

  @override
  String get showSource => 'Mostrar fuente';

  @override
  String get showWebsite => 'Mostrar sitio web';

  @override
  String get saveImage => 'Guardar imagen';

  @override
  String get imageSaved => 'Imagen guardada en tu galería';

  @override
  String get unableToGenerate => 'No se pudo generar la imagen.';

  @override
  String get unableToSave => 'No se pudo guardar la imagen.';

  @override
  String get permissionDenied =>
      'Permiso de fotos denegado. Actívalo en Ajustes.';

  @override
  String get sharingNotAllowed => 'Esta inspiración no se puede compartir.';

  @override
  String get templateCosmic => 'Cósmico';

  @override
  String get templateDawn => 'Amanecer';

  @override
  String get templateStillness => 'Quietud';

  @override
  String get templateLight => 'Claridad';

  @override
  String get templatePhoto => 'Foto';

  @override
  String shareCardPreviewLabel(String style, String format, String alignment) {
    return 'Vista previa. Estilo $style, formato $format, texto $alignment.';
  }

  @override
  String get liveNow => 'En vivo';

  @override
  String get liveEvent => 'Evento en vivo';

  @override
  String get replayTitle => 'Repetición';

  @override
  String get statusScheduled => 'Programado';

  @override
  String get statusEnded => 'Finalizado';

  @override
  String get goLive => 'Ir al directo';

  @override
  String get reconnecting => 'Reconectando…';

  @override
  String get chatTab => 'Chat';

  @override
  String get aboutTab => 'Información';

  @override
  String get joinTheConversation => 'Únete a la conversación';

  @override
  String get signInToParticipate => 'Inicia sesión para participar';

  @override
  String get chatReadOnly => 'Solo lectura';

  @override
  String get chatClosed => 'Chat cerrado';

  @override
  String get viewProfile => 'Ver perfil';

  @override
  String get followLabel => 'Seguir';

  @override
  String get remindMe => 'Recordarme';

  @override
  String get addToCalendar => 'Añadir al calendario';

  @override
  String get replayProcessing => 'Repetición en proceso';

  @override
  String get streamWillBeginHere => 'La transmisión comenzará aquí';

  @override
  String get streamUnavailable => 'Esta transmisión no está disponible ahora.';

  @override
  String get eventCancelled => 'Este evento fue cancelado.';

  @override
  String get eventRescheduled => 'Este evento fue reprogramado.';

  @override
  String get signInToWatch => 'Inicia sesión para ver esta sesión.';

  @override
  String get studentsOnlyEvent => 'Esta sesión es para estudiantes inscritos.';

  @override
  String viewerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count viendo',
      one: '1 viendo',
    );
    return '$_temp0';
  }

  @override
  String get reportMessage => 'Reportar mensaje';

  @override
  String get blockUser => 'Bloquear';

  @override
  String get messageReported => 'Reportado a los moderadores.';

  @override
  String get userBlocked => 'No verás sus mensajes.';

  @override
  String slowModeOn(int seconds) {
    return 'Modo lento activo. Inténtalo en $seconds s.';
  }

  @override
  String get reactAppreciate => 'Gratitud';

  @override
  String get reactThanks => 'Gracias';

  @override
  String get reactInsight => 'Revelador';

  @override
  String get reactLabel => 'Reaccionar';

  @override
  String get eventLanguage => 'Idioma';

  @override
  String get eventSchedule => 'Horario';

  @override
  String get eventFacilitator => 'Facilitador';

  @override
  String get captionsLabel => 'Subtítulos';

  @override
  String startsIn(String time) {
    return 'Comienza en $time';
  }

  @override
  String get playLabel => 'Reproducir';

  @override
  String get pauseLabel => 'Pausa';

  @override
  String get readMore => 'Leer más';

  @override
  String get readLess => 'Leer menos';

  @override
  String get activitiesListView => 'Vista de lista';

  @override
  String get activitiesCalendarView => 'Vista de calendario';

  @override
  String get activitiesSearchHint => 'Buscar actividades';

  @override
  String get activitiesFilterButton => 'Filtros';

  @override
  String get activitiesFiltersTitle => 'Filtrar actividades';

  @override
  String get activitiesFilterTypeGroup => 'Tipo de actividad';

  @override
  String get activitiesFilterLanguageGroup => 'Idioma';

  @override
  String get activitiesFilterFeeGroup => 'Coste';

  @override
  String get activitiesFilterAccessGroup => 'Acceso';

  @override
  String get activitiesFilterFeeAny => 'Cualquiera';

  @override
  String get activitiesFilterFeeFree => 'Gratis';

  @override
  String get activitiesFilterFeePaid => 'De pago';

  @override
  String get activitiesFilterOpenToMe => 'Solo a lo que puedo asistir';

  @override
  String get activitiesFilterApply => 'Ver resultados';

  @override
  String get activitiesFilterClearAll => 'Borrar todo';

  @override
  String get activitiesChipAll => 'Todo';

  @override
  String get activitiesChipLive => 'En directo';

  @override
  String get activitiesChipOnline => 'En línea';

  @override
  String get activitiesChipInPerson => 'Presencial';

  @override
  String get activitiesFeaturedEyebrow => 'Destacado';

  @override
  String get activitiesToday => 'Hoy';

  @override
  String get activitiesTomorrow => 'Mañana';

  @override
  String get activitiesThisWeek => 'Esta semana';

  @override
  String get activitiesAllDay => 'Todo el día';

  @override
  String get activitiesFormatOnline => 'En línea';

  @override
  String get activitiesFormatInPerson => 'Presencial';

  @override
  String get activitiesFormatHybrid => 'Presencial y en línea';

  @override
  String get activitiesFree => 'Gratis';

  @override
  String get activitiesRegister => 'Inscribirse';

  @override
  String get activitiesRegistered => 'Estás inscrito';

  @override
  String get activitiesJoinWaitlist => 'Unirse a la lista de espera';

  @override
  String get activitiesWaitlisted => 'Estás en la lista de espera';

  @override
  String get activitiesRegistrationFull => 'Completo';

  @override
  String get activitiesRegistrationClosed => 'Inscripción cerrada';

  @override
  String activitiesRegistrationOpensOn(String date) {
    return 'Abre el $date';
  }

  @override
  String get activitiesRegisterExternally => 'Inscribirse en la web';

  @override
  String get activitiesCancelRegistration => 'Cancelar mi plaza';

  @override
  String activitiesSeatsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $count plazas',
      one: 'Queda 1 plaza',
    );
    return '$_temp0';
  }

  @override
  String get activitiesCancelled => 'Cancelado';

  @override
  String get activitiesRescheduled => 'Reprogramado';

  @override
  String get activitiesStudentsOnly => 'Solo estudiantes';

  @override
  String get activitiesSignInToJoin => 'Inicia sesión para asistir';

  @override
  String get activitiesNothingScheduled => 'No hay nada programado';

  @override
  String get activitiesNothingScheduledBody =>
      'Todavía no hay actividades ese día. Prueba otra semana.';

  @override
  String get activitiesNoMatches => 'Ninguna actividad coincide';

  @override
  String get activitiesNoMatchesBody => 'Prueba otro filtro o bórralos todos.';

  @override
  String get activitiesLoadFailed => 'No pudimos cargar el programa';

  @override
  String get activitiesLoadFailedBody =>
      'Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String get activitiesRetry => 'Reintentar';

  @override
  String activitiesOfflineNotice(String when) {
    return 'Copia guardada del $when';
  }

  @override
  String get activitiesRegistrationFailed =>
      'No pudimos completarlo. Inténtalo de nuevo.';

  @override
  String activitiesRegistrationConfirmed(String title) {
    return 'Estás inscrito en $title';
  }

  @override
  String activitiesWaitlistConfirmed(String title) {
    return 'Estás en la lista de espera de $title';
  }

  @override
  String get activitiesPlaceReleased => 'Tu plaza ha sido liberada';

  @override
  String get activitiesSavedSnack => 'Guardado en tu lista';

  @override
  String get activitiesUnsavedSnack => 'Quitado de tu lista';

  @override
  String get activitiesPreviousWeek => 'Semana anterior';

  @override
  String get activitiesNextWeek => 'Semana siguiente';

  @override
  String get activitiesPreviousMonth => 'Mes anterior';

  @override
  String get activitiesNextMonth => 'Mes siguiente';

  @override
  String get activitiesClearDay => 'Mostrar todas las fechas';

  @override
  String activitiesFilterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filtros ($count)',
      one: 'Filtros (1)',
      zero: 'Filtros',
    );
    return '$_temp0';
  }

  @override
  String get learnHubTitle => 'Continuar aprendiendo';

  @override
  String get learnResumeLabel => 'Continúa donde lo dejaste';

  @override
  String get learnResumeSection => 'Continúa donde lo dejaste';

  @override
  String get learnStartLesson => 'Empezar lección';

  @override
  String get learnContinue => 'Continuar';

  @override
  String get learnNextLesson => 'Siguiente lección';

  @override
  String get learnReviewLesson => 'Repasar lección';

  @override
  String get learnJoinLive => 'Unirse al directo';

  @override
  String get learnRetryDownload => 'Reintentar descarga';

  @override
  String get learnViewAccess => 'Ver acceso';

  @override
  String learnRemaining(int minutes) {
    return 'Quedan $minutes min';
  }

  @override
  String learnPercentComplete(int percent) {
    return '$percent % completado';
  }

  @override
  String get learnSummaryLessons => 'Lecciones hechas';

  @override
  String get learnSummaryStreak => 'Días seguidos';

  @override
  String get learnSummaryDownloads => 'Descargadas';

  @override
  String get learnSummaryCourses => 'Cursos terminados';

  @override
  String get learnActiveCourses => 'Tus cursos activos';

  @override
  String get learnSeeAll => 'Ver todo';

  @override
  String get learnStartCourse => 'Empezar curso';

  @override
  String get learnReviewCourse => 'Repasar curso';

  @override
  String get learnViewCourse => 'Ver curso';

  @override
  String get learnUpNext => 'A continuación';

  @override
  String get learnRecommended => 'Recomendado para ti';

  @override
  String learnLessonCount(int modules, int lessons) {
    String _temp0 = intl.Intl.pluralLogic(
      modules,
      locale: localeName,
      other: '$modules módulos',
      one: '1 módulo',
    );
    String _temp1 = intl.Intl.pluralLogic(
      lessons,
      locale: localeName,
      other: '$lessons lecciones',
      one: '1 lección',
    );
    String _temp2 = intl.Intl.pluralLogic(
      modules,
      locale: localeName,
      other: '$_temp0',
      zero: '$_temp1',
    );
    return '$_temp2';
  }

  @override
  String learnLessonsOnly(int lessons) {
    String _temp0 = intl.Intl.pluralLogic(
      lessons,
      locale: localeName,
      other: '$lessons lecciones',
      one: '1 lección',
    );
    return '$_temp0';
  }

  @override
  String get learnTypeVideo => 'Vídeo';

  @override
  String get learnTypeAudio => 'Audio';

  @override
  String get learnTypeWritten => 'Escrito';

  @override
  String get learnTypeReflection => 'Reflexión';

  @override
  String get learnTypePractice => 'Práctica';

  @override
  String get learnTypeQuiz => 'Cuestionario';

  @override
  String get learnTypeLive => 'Sesión en directo';

  @override
  String get learnTypeResource => 'Recurso';

  @override
  String get learnStatusNotStarted => 'Sin empezar';

  @override
  String get learnStatusInProgress => 'En curso';

  @override
  String get learnStatusCompleted => 'Completada';

  @override
  String get learnStatusLocked => 'Bloqueada';

  @override
  String get learnStatusExpired => 'Acceso caducado';

  @override
  String get learnStatusPaused => 'En pausa';

  @override
  String get learnDownloadDownloaded => 'Disponible sin conexión';

  @override
  String get learnDownloadDownloading => 'Descargando';

  @override
  String get learnDownloadQueued => 'En cola';

  @override
  String get learnDownloadPaused => 'Descarga en pausa';

  @override
  String get learnDownloadFailed => 'Descarga fallida';

  @override
  String get learnDownloadExpired => 'Descarga caducada';

  @override
  String get learnDownloadUpdate => 'Actualización necesaria';

  @override
  String get learnPrerequisiteTitle => 'Termina esto primero';

  @override
  String learnPrerequisiteBody(String title) {
    return 'Completa $title para desbloquear esta lección.';
  }

  @override
  String learnOpenPrerequisite(String title) {
    return 'Abrir $title';
  }

  @override
  String get learnEmptyResumeTitle => 'Nada que retomar todavía';

  @override
  String get learnEmptyResumeBody => 'Empieza un curso y te esperará aquí.';

  @override
  String get learnEmptyResumeAction => 'Empezar un curso';

  @override
  String get learnEmptyCoursesTitle => 'No tienes cursos activos';

  @override
  String get learnEmptyCoursesBody => 'Explora la biblioteca o los programas.';

  @override
  String get learnEmptyCoursesAction => 'Explorar';

  @override
  String get learnEmptyUpNextTitle => 'Estás al día';

  @override
  String get learnEmptyUpNextBody =>
      'No hay nada pendiente. Mira lo que recomendamos.';

  @override
  String get learnErrorTitle => 'No pudimos cargar tu aprendizaje';

  @override
  String get learnErrorBody => 'Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String get learnRetry => 'Reintentar';

  @override
  String learnOfflineNotice(String when) {
    return 'Copia guardada del $when';
  }

  @override
  String get learnFiltersTitle => 'Filtrar lecciones';

  @override
  String get learnFilterStatus => 'Progreso';

  @override
  String get learnFilterType => 'Tipo de lección';

  @override
  String get learnFilterDownloaded => 'Solo descargadas';

  @override
  String get learnFilterApply => 'Ver resultados';

  @override
  String get learnFilterClear => 'Borrar todo';

  @override
  String get learnFilterAny => 'Cualquiera';

  @override
  String learnFilterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filtros ($count)',
      zero: 'Filtros',
    );
    return '$_temp0';
  }

  @override
  String get learnMyDownloads => 'Mis descargas';

  @override
  String get learnHistory => 'Historial';

  @override
  String get learnCompletedCourses => 'Cursos completados';

  @override
  String get learnHelp => 'Ayuda';

  @override
  String learnSemanticCourse(String title, int percent, String lesson) {
    return '$title. $percent por ciento completado. Lección actual: $lesson.';
  }

  @override
  String get splashFoundationName => 'JAN COSMIC FOUNDATION';

  @override
  String get splashTagline => 'Despertar · Aprender · Transformar';

  @override
  String get splashPreparing => 'Preparando tu experiencia…';

  @override
  String get splashStillPreparing => 'Todavía preparando…';

  @override
  String get splashStartupFailed => 'No pudimos iniciar la aplicación.';

  @override
  String get splashCheckConnection =>
      'Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String get splashTryAgain => 'Reintentar';

  @override
  String get splashContinueOffline => 'Continuar sin conexión';

  @override
  String get splashUpdateRequiredTitle => 'Se requiere una nueva versión';

  @override
  String get splashUpdateRequiredMessage =>
      'Actualiza para seguir usando la aplicación. Esta versión ya no es compatible.';

  @override
  String get splashUpdateApp => 'Actualizar';

  @override
  String get splashMaintenanceTitle => 'Volvemos enseguida';

  @override
  String get splashMaintenanceMessage =>
      'La aplicación no está disponible mientras hacemos una mejora.';

  @override
  String get splashGenericError => 'Algo salió mal.';

  @override
  String get splashLogoLabel => 'Logotipo de Jan Cosmic Foundation';

  @override
  String get splashLoadingLabel => 'Cargando';

  @override
  String get welcomeEyebrow => 'BIENVENIDO';

  @override
  String get welcomeTitle => 'Comienza tu viaje interior';

  @override
  String get welcomeDescription =>
      'Explora enseñanzas atemporales, prácticas guiadas y una comunidad dedicada a la vida consciente.';

  @override
  String get welcomeAccountAction => 'Iniciar sesión o crear cuenta';

  @override
  String get welcomeGuestAction => 'Continuar como invitado';

  @override
  String get welcomeAgreementPrefix => 'Al continuar, aceptas los';

  @override
  String get welcomeAgreementJoin => 'y la';

  @override
  String get welcomeTermsOfUse => 'Términos de uso';

  @override
  String get welcomePrivacyPolicy => 'Política de privacidad';

  @override
  String welcomeLanguageSelector(String language) {
    return 'Idioma: $language';
  }

  @override
  String get welcomeChooseLanguage => 'Elige un idioma';

  @override
  String get welcomeGuestFailure =>
      'No pudimos continuar como invitado. Inténtalo de nuevo.';

  @override
  String get welcomeLanguageFailure => 'No pudimos cambiar el idioma.';

  @override
  String get welcomeRetry => 'Reintentar';

  @override
  String get legalUnavailableTitle => 'Aún no publicado';

  @override
  String get legalUnavailableBody =>
      'Este documento no se ha publicado. Vuelve más tarde o contacta con la fundación.';

  @override
  String get legalLoadFailed => 'No pudimos cargar este documento.';

  @override
  String legalLastUpdated(String date) {
    return 'Actualizado el $date';
  }

  @override
  String get legalShownInEnglish =>
      'Se muestra en inglés; la traducción aún no está disponible.';

  @override
  String get onboardingSkip => 'Omitir';

  @override
  String get onboardingBack => 'Atrás';

  @override
  String get onboardingNext => 'Siguiente';

  @override
  String get onboardingGetStarted => 'Empezar';

  @override
  String onboardingPagePosition(int current, int total) {
    return 'Página $current de $total';
  }

  @override
  String get onboardingCompletionFailed =>
      'No pudimos guardar tu progreso. Inténtalo de nuevo.';

  @override
  String get onboardingTeachingsEyebrow => 'APRENDER · ENSEÑANZAS';

  @override
  String get onboardingTeachingsTitle => 'Descubre enseñanzas atemporales';

  @override
  String get onboardingTeachingsDescription =>
      'Explora la sabiduría con enseñanzas en vídeo, audio y texto, pensadas para la vida cotidiana.';

  @override
  String get onboardingInnerSpaceEyebrow => 'PRÁCTICA · INNERSPACE';

  @override
  String get onboardingInnerSpaceTitle => 'Profundiza en tu interior';

  @override
  String get onboardingInnerSpaceDescription =>
      'Construye una práctica personal con meditación guiada, reflexión y herramientas de conciencia interior, y mira cómo tu camino se despliega, nivel a nivel.';

  @override
  String get onboardingCommunityEyebrow => 'CONECTAR Y DAR';

  @override
  String get onboardingCommunityTitle => 'Crecer juntos. Servir con propósito.';

  @override
  String get onboardingCommunityDescription =>
      'Encuentra un centro, únete a programas y grupos, y apoya la obra con un donativo: cada acto de servicio la impulsa.';

  @override
  String get languageSelectionTitle => 'Elige tu idioma';

  @override
  String get languageSelectionDescription =>
      'Puedes cambiarlo más tarde en Ajustes.';

  @override
  String get languageSearchHint => 'Buscar idiomas';

  @override
  String get languageSearchClear => 'Borrar el campo de búsqueda';

  @override
  String get languageContinue => 'Continuar';

  @override
  String get languageNoResultsTitle => 'No se encontraron idiomas';

  @override
  String get languageNoResultsDescription =>
      'Prueba con otro nombre o código de idioma.';

  @override
  String get languageClearSearch => 'Borrar búsqueda';

  @override
  String get languageSelected => 'Seleccionado';

  @override
  String get languageDirectionRtl => 'RTL';

  @override
  String get languageDirectionRtlLabel => 'Escritura de derecha a izquierda';

  @override
  String get languageSaveFailed =>
      'No pudimos guardar tu idioma. Inténtalo de nuevo.';

  @override
  String get languageRetry => 'Reintentar';

  @override
  String languageResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count idiomas',
      one: '1 idioma',
      zero: 'Ningún idioma',
    );
    return '$_temp0';
  }

  @override
  String get languageEnglish => 'Inglés';

  @override
  String get languageFrench => 'Francés';

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageGerman => 'Alemán';

  @override
  String get languagePortuguese => 'Portugués';

  @override
  String get languageArabic => 'Árabe';

  @override
  String get languageSwahili => 'Suajili';

  @override
  String get notificationPermissionEyebrow => 'MANTENTE CONECTADO';

  @override
  String get notificationPermissionTitle => 'No te pierdas lo que te importa';

  @override
  String get notificationPermissionDescription =>
      'Las notificaciones son opcionales. Solo enviaremos lo que elijas.';

  @override
  String get notificationBenefitLiveSessions =>
      'Recordatorios de sesiones en directo';

  @override
  String get notificationBenefitPractice => 'Avisos de práctica diaria';

  @override
  String get notificationBenefitUpdates => 'Novedades importantes';

  @override
  String get notificationPermissionEnable => 'Activar notificaciones';

  @override
  String get notificationPermissionNotNow => 'Ahora no';

  @override
  String get notificationPermissionControlMessage =>
      'Puedes cambiarlo cuando quieras en Ajustes.';

  @override
  String get notificationPermissionRequesting => 'Consultando tu dispositivo…';

  @override
  String get notificationPermissionEnabled =>
      'Las notificaciones están activadas';

  @override
  String get notificationPermissionDeniedTitle =>
      'Las notificaciones están desactivadas';

  @override
  String get notificationPermissionDeniedMessage =>
      'Puedes activarlas cuando quieras en Ajustes. Todo lo demás funciona con normalidad.';

  @override
  String get notificationPermissionBlockedTitle =>
      'Las notificaciones están bloqueadas';

  @override
  String get notificationPermissionBlockedMessage =>
      'Tu dispositivo está bloqueando las notificaciones de esta aplicación. Puedes permitirlas en Ajustes.';

  @override
  String get notificationPermissionRestrictedMessage =>
      'Las notificaciones están restringidas en este dispositivo y no se pueden activar desde aquí.';

  @override
  String get notificationPermissionUnsupportedMessage =>
      'Este dispositivo no admite notificaciones. Todo lo demás funciona con normalidad.';

  @override
  String get notificationPermissionNotReachableMessage =>
      'Permiso concedido. El envío de notificaciones aún no está activado en esta versión de la aplicación, así que por ahora no recibirás ninguna.';

  @override
  String get notificationPermissionRegistrationFailed =>
      'Permiso concedido, pero no se ha podido registrar este dispositivo, así que las notificaciones aún no llegarán.';

  @override
  String get notificationPermissionRequestFailed =>
      'No hemos podido solicitar el permiso. Inténtalo de nuevo.';

  @override
  String get notificationPermissionSaveFailed =>
      'No hemos podido guardar tu elección. Inténtalo de nuevo.';

  @override
  String get notificationPermissionSettingsUnavailable =>
      'No hemos podido abrir Ajustes. Abre los Ajustes del dispositivo, busca Jan Cosmic Foundation y permite las notificaciones allí.';

  @override
  String get notificationPermissionOpenSettings => 'Abrir Ajustes';

  @override
  String get notificationPermissionContinueWithout =>
      'Continuar sin notificaciones';

  @override
  String get notificationPermissionContinue => 'Continuar';

  @override
  String get notificationPermissionDone => 'Hecho';

  @override
  String get notificationPermissionRetry => 'Inténtalo de nuevo';

  @override
  String get notificationPermissionBellLabel =>
      'Ilustración de una campana de notificación';

  @override
  String get notificationSettingsTitle => 'Notificaciones';

  @override
  String get notificationSettingsSub =>
      'Elige qué puede enviarte esta aplicación';

  @override
  String get memberChip => 'Miembro';

  @override
  String get chipMembers => 'Miembros';

  @override
  String get practiceSignedIn => 'Con sesión';

  @override
  String get audienceMembers => 'Miembros y estudiantes';

  @override
  String get membersOnlyEvent => 'Esta sesión es para miembros y estudiantes.';

  @override
  String get activitiesMembersOnly => 'Solo miembros';

  @override
  String get learnLessonUnavailable =>
      'Esta lección no se puede abrir en este momento.';

  @override
  String get premiumStudentsOnlyTitle => 'Para estudiantes JCF';

  @override
  String get premiumStudentsOnlyBody =>
      'Tu cuenta da acceso a las enseñanzas generales. Esta forma parte del camino de estudiante: pregunta en tu centro cómo inscribirte.';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String splashYourVersion(String version) {
    return 'Tu versión $version';
  }

  @override
  String splashLatestVersion(String version) {
    return 'Última $version';
  }

  @override
  String get splashUpdateNote =>
      'Abre tu tienda de aplicaciones. Tu progreso se conserva.';

  @override
  String get splashMaintenanceBadge => 'Mantenimiento programado';

  @override
  String splashMaintenanceExpectedBack(String time) {
    return 'Volvemos hacia las $time.';
  }

  @override
  String get splashMaintenanceStaffNote => 'Mensaje del equipo de JCF.';

  @override
  String get splashMaintenanceOfflineNote =>
      'Sin conexión, puedes usar lo que está guardado en este teléfono.';

  @override
  String get splashOfflineTitle => 'Estás sin conexión';

  @override
  String get splashOfflineMessage =>
      'No pudimos conectar con Jan Cosmic Foundation. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get introBegin => 'Comenzar';

  @override
  String get introAlreadyMember => '¿Ya eres miembro o estudiante?';

  @override
  String get introSignIn => 'Iniciar sesión';

  @override
  String get notificationBenefitInspirationTitle => 'Inspiración diaria';

  @override
  String get notificationBenefitInspirationBody =>
      'Una breve enseñanza cada mañana';

  @override
  String get notificationBenefitLiveTitle => 'Sesiones en directo';

  @override
  String get notificationBenefitLiveBody =>
      'Un recordatorio antes de las sesiones a las que quieres unirte';

  @override
  String get notificationBenefitProgrammesTitle => 'Tus programas';

  @override
  String get notificationBenefitProgrammesBody =>
      'Inscripción, pago y cambios de horario';

  @override
  String get accessChoiceTitle => '¿Cómo te gustaría empezar?';

  @override
  String get accessChoiceSubtitle =>
      'Las cuentas provienen de los registros de la fundación: no hay nada que crear aquí.';

  @override
  String get accessChoiceMemberTitle => 'Soy miembro o estudiante';

  @override
  String get accessChoiceMemberBody =>
      'Inicia sesión con el correo que JCF tiene registrado. Sin contraseña: te enviamos un código.';

  @override
  String get accessChoiceGuestTitle => 'Explorar como invitado';

  @override
  String get accessChoiceGuestBody =>
      'Explora enseñanzas, prácticas y programas públicos. Inicia sesión cuando quieras.';

  @override
  String get accessChoiceBecomeMember =>
      '¿Quieres ser miembro? La membresía empieza en un centro.';

  @override
  String get accessChoiceFindCentre => 'Encuentra un centro cerca de ti';

  @override
  String get accessChoiceGuestFailure =>
      'No pudimos continuar como invitado. Inténtalo de nuevo.';

  @override
  String get signInPhoneSub =>
      'Usa el número que JCF tiene registrado. Te enviaremos un código de 6 dígitos por SMS.';

  @override
  String get signInEmailSub =>
      'Introduce tu correo electrónico. Te enviaremos un código de 6 dígitos.';

  @override
  String get phoneLocalFormatHint =>
      'También vale el formato local: 024 412 3824.';

  @override
  String get emailInvalidHint =>
      'Escribe un correo completo, como nombre@example.com.';

  @override
  String get phonePrivacyNote => 'Tu número solo se usa para iniciar sesión.';

  @override
  String get emailPrivacyNote => 'Tu correo solo se usa para iniciar sesión.';

  @override
  String get codeExpiryHint =>
      'Los códigos caducan a los 10 minutos. También puedes pegarlo.';

  @override
  String get resendTipTiming =>
      'El código puede tardar hasta un minuto en llegar.';

  @override
  String get resendTipRecord =>
      'Comprueba que el correo electrónico esté bien escrito.';

  @override
  String get resendTipSpam => 'Mira también en Spam o Promociones.';

  @override
  String newCodeOnItsWay(String destination) {
    return 'Un nuevo código va de camino a $destination.';
  }

  @override
  String sendToInstead(String destination) {
    return 'Enviar a $destination';
  }

  @override
  String get stillStuck => '¿Sigues sin poder?';

  @override
  String get contactYourCentre => 'Contacta con tu centro';

  @override
  String get notFoundBadge => 'Sin coincidencias';

  @override
  String recordNotFoundBody(String identifier) {
    return 'Ningún registro de JCF coincide con $identifier. Las cuentas vienen de los registros de la fundación.';
  }

  @override
  String get notFoundTip =>
      'Prueba con el correo que diste a tu centro al unirte. Si eres nuevo en JCF, la membresía empieza en un centro.';

  @override
  String get tryDifferentDetail => 'Probar otro correo';

  @override
  String get findCentreToJoin => 'Encontrar un centro para ser miembro';

  @override
  String get pendingNoteBrowse =>
      'Puedes seguir explorando las enseñanzas públicas mientras esperas.';

  @override
  String get pendingNoteCentre =>
      'Las aprobaciones las hace tu centro, normalmente en pocos días.';

  @override
  String get sessionExpiredSafe => 'Tu progreso y tus descargas están a salvo.';

  @override
  String get signOutNote =>
      'Tu progreso se queda en tu cuenta. Se borran los datos personales guardados en este teléfono.';

  @override
  String get memberHomeTagline =>
      'Un tú más consciente crea un mañana más brillante.';

  @override
  String get memberNoCourse => 'Aún no hay nada en curso';

  @override
  String get browseCourses => 'Explorar cursos';

  @override
  String get memberNoUpcoming => 'Aún no hay nada programado';

  @override
  String get browseActivities => 'Explorar actividades';

  @override
  String notificationsUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Notificaciones, $count sin leer',
      one: 'Notificaciones, 1 sin leer',
      zero: 'Notificaciones',
    );
    return '$_temp0';
  }

  @override
  String get guestNotificationsLabel =>
      'Notificaciones: inicia sesión para ver las tuyas';

  @override
  String get guestNotificationsTitle =>
      'Inicia sesión para ver tus notificaciones';

  @override
  String get welcomeBackLead => 'Hola de nuevo,';

  @override
  String levelLabel(int number) {
    return 'Nivel $number';
  }

  @override
  String continueLessonNumber(int number) {
    return 'Continuar la lección $number';
  }

  @override
  String get nextStepEyebrow => 'Siguiente paso';

  @override
  String lessonNumbered(int number, String title) {
    return 'Lección $number: $title';
  }

  @override
  String completeToUnlock(String name) {
    return 'Completa $name para desbloquear';
  }

  @override
  String get moreGroupMe => 'Yo';

  @override
  String get moreGroupConnect => 'Conecta';

  @override
  String get moreGroupGiveShop => 'Dar y tienda';

  @override
  String get consultationsLabel => 'Consultas';

  @override
  String get myActivity => 'Mi actividad';

  @override
  String get volunteerLabel => 'Voluntariado';

  @override
  String get testimoniesLabel => 'Testimonios';

  @override
  String get monthlyPartner => 'Socio mensual';

  @override
  String get jcfOrganic => 'JCF Organic';

  @override
  String get closeLabel => 'Cerrar';

  @override
  String get saveAction => 'Guardar';

  @override
  String get shareCardTitle => 'Tarjeta para compartir';

  @override
  String listenWithDuration(String duration) {
    return 'Escuchar · $duration';
  }

  @override
  String get listenAction => 'Escuchar';

  @override
  String get shareCardStyle => 'Estilo';

  @override
  String get showLogoAndWebsite => 'Mostrar logo y sitio web';

  @override
  String get moreOptions => 'Más opciones';

  @override
  String get muteLabel => 'Silenciar';

  @override
  String get unmuteLabel => 'Activar el sonido';

  @override
  String get sendMessage => 'Enviar mensaje';

  @override
  String get fullScreenLabel => 'Pantalla completa';

  @override
  String get exitFullScreenLabel => 'Salir de pantalla completa';

  @override
  String get liveChatHint => 'Di algo amable…';

  @override
  String get reminderOnLabel => 'Recordatorio activado';

  @override
  String get setReminderLabel => 'Crear un recordatorio';

  @override
  String hoursShort(int count) {
    return '$count h';
  }

  @override
  String get shareCardFormatLabel => 'Formato';

  @override
  String withFacilitator(String name) {
    return 'con $name';
  }

  @override
  String get learnSummaryHours => 'Horas de estudio';

  @override
  String learnPercent(int percent) {
    return '$percent %';
  }

  @override
  String learnHeroBadge(String type, int minutes) {
    return '$type · quedan $minutes min';
  }

  @override
  String learnLessonsOfTotal(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done de $total lecciones',
      one: '$done de 1 lección',
    );
    return '$_temp0';
  }

  @override
  String learnUpNextMeta(String type, int minutes, String status) {
    return '$type · $minutes min · $status';
  }

  @override
  String learnUpNextMetaNoDuration(String type, String status) {
    return '$type · $status';
  }

  @override
  String get practiceLibrary => 'Biblioteca de prácticas';

  @override
  String practiceWeekRatio(int done, int goal) {
    return '$done/$goal';
  }

  @override
  String practiceWeekSemantics(int done, int goal) {
    return '$done de $goal días de práctica esta semana';
  }

  @override
  String practiceDayDone(String day) {
    return '$day, practicado';
  }

  @override
  String practiceDayOpen(String day) {
    return '$day, todavía no';
  }

  @override
  String practiceMetaLine(int minutes, String detail) {
    return '$minutes min · $detail';
  }

  @override
  String practiceStartNamed(String title) {
    return 'Empezar $title';
  }

  @override
  String get practiceLibraryEmpty => 'Aún no hay prácticas. Vuelve pronto.';

  @override
  String get practiceErrorTitle => 'No pudimos cargar tu práctica';

  @override
  String get markAllRead => 'Marcar todo como leído';

  @override
  String get announcementsMarkedAllRead =>
      'Todos los anuncios marcados como leídos';

  @override
  String get announcementsEveryone => 'Todos';

  @override
  String get announcementsCentre => 'Centro';

  @override
  String get announcementsPinnedFrom => 'Fijado · de JCF';

  @override
  String get announcementUnread => 'No leído';

  @override
  String get announcementsErrorTitle => 'No pudimos cargar los anuncios';

  @override
  String get announcementsFilteredEmpty => 'Aún no hay nada con este filtro.';

  @override
  String get timeJustNow => 'Justo ahora';

  @override
  String timeMinutesAgo(int count) {
    return 'Hace $count min';
  }

  @override
  String timeHoursAgo(int count) {
    return 'Hace $count h';
  }

  @override
  String get timeYesterday => 'Ayer';

  @override
  String get searchCancel => 'Cancelar';

  @override
  String searchFilterCount(String label, int count) {
    return '$label $count';
  }

  @override
  String searchFilterSemantics(String label, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count resultados',
      one: '1 resultado',
    );
    return '$label, $_temp0';
  }

  @override
  String get searchKindTeaching => 'Enseñanza';

  @override
  String get searchPrivate => 'Privado';

  @override
  String searchEyebrow(String kind, String detail) {
    return '$kind · $detail';
  }

  @override
  String searchCategoryHint(String category) {
    return 'Buscar: $category';
  }

  @override
  String searchResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count resultados',
      one: '1 resultado',
    );
    return '$_temp0';
  }

  @override
  String get searchCategoryEmpty => 'Aún no hay nada aquí.';

  @override
  String get learnTabForYou => 'Para ti';

  @override
  String get learnTabTeachings => 'Enseñanzas';

  @override
  String get learnTabCourses => 'Cursos';

  @override
  String get learnTabMusic => 'Música y cantos';

  @override
  String learnContentLanguageButton(String languages) {
    return 'Idiomas de las enseñanzas: $languages';
  }

  @override
  String get learnSearchTeachings => 'Buscar enseñanzas';

  @override
  String get learnDownloadsSoon =>
      'Las descargas llegarán en una próxima actualización.';

  @override
  String get learnContinueWatching => 'Seguir viendo';

  @override
  String get learnContinueListening => 'Seguir escuchando';

  @override
  String get learnContinueReading => 'Seguir leyendo';

  @override
  String get learnStartHere => 'Empieza aquí';

  @override
  String learnAboutHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Alrededor de $hours horas',
      one: 'Alrededor de 1 hora',
    );
    return '$_temp0';
  }

  @override
  String learnAboutMinutes(int minutes) {
    return 'Alrededor de $minutes min';
  }

  @override
  String get learnFree => 'Gratis';

  @override
  String get learnNewTeachings => 'Nuevas enseñanzas';

  @override
  String get learnGuestTitle => 'Guarda tu progreso';

  @override
  String get learnGuestBody =>
      'Inicia sesión para guardar enseñanzas y seguir donde lo dejaste.';

  @override
  String get learnCoursesEmptyTitle => 'Todavía no hay cursos';

  @override
  String get learnCoursesEmptyBody =>
      'Los cursos aparecerán aquí cuando se publiquen.';

  @override
  String learnTeachingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enseñanzas',
      one: '1 enseñanza',
      zero: 'Ninguna enseñanza',
    );
    return '$_temp0';
  }

  @override
  String get learnSortNewest => 'Más recientes';

  @override
  String get learnSortOldest => 'Más antiguas';

  @override
  String get learnSortShortest => 'Más cortas';

  @override
  String get learnSortLongest => 'Más largas';

  @override
  String get learnSortTitle => 'Ordenar por';

  @override
  String learnSortSemantics(String order) {
    return 'Orden: $order';
  }

  @override
  String learnLockedPath(String path) {
    return 'Estudiantes · $path';
  }

  @override
  String get learnLanguageTwi => 'twi';

  @override
  String get learnFilterSheetTitle => 'Filtrar enseñanzas';

  @override
  String get learnFilterFormat => 'Formato';

  @override
  String get learnFilterTopic => 'Tema';

  @override
  String get learnFilterLanguage => 'Idioma';

  @override
  String get learnFilterLength => 'Duración';

  @override
  String get learnLengthShort => 'Menos de 10 min';

  @override
  String get learnLengthMedium => '10–30 min';

  @override
  String get learnLengthLong => 'Más de 30 min';

  @override
  String get learnFilterDownloadedSoon =>
      'Disponible cuando lleguen las descargas.';

  @override
  String learnShowTeachings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mostrar $count enseñanzas',
      one: 'Mostrar 1 enseñanza',
      zero: 'Ninguna enseñanza coincide',
    );
    return '$_temp0';
  }

  @override
  String get learnShowResults => 'Mostrar enseñanzas';

  @override
  String get learnFiltersEmptyTitle => 'Ninguna enseñanza coincide';

  @override
  String get learnFiltersEmptyBody => 'Prueba con menos filtros u otro idioma.';

  @override
  String get learnResetFilters => 'Restablecer filtros';

  @override
  String get learnLibraryEmptyTitle => 'Todavía no hay enseñanzas';

  @override
  String get learnLibraryEmptyBody =>
      'Las nuevas enseñanzas aparecerán aquí cuando se publiquen.';

  @override
  String learnSearchResultsEyebrow(int count) {
    return 'Enseñanzas · $count';
  }

  @override
  String get learnSearchPrompt => 'Busca por título, tema o ponente.';

  @override
  String get learnDownload => 'Descargar';

  @override
  String get learnDownloadSoonSemantics => 'Descargar, próximamente';

  @override
  String get learnSavedSnack => 'Guardado en tu biblioteca';

  @override
  String get learnUnsavedSnack => 'Quitado de tu biblioteca';

  @override
  String get learnSignInToSaveTitle => 'Inicia sesión para guardar enseñanzas';

  @override
  String learnShareText(String title, String url) {
    return '$title $url';
  }

  @override
  String get learnChapters => 'Capítulos';

  @override
  String learnChapterSemantics(String time, String title) {
    return 'Reproducir desde $time: $title';
  }

  @override
  String learnPlaySemantics(String title) {
    return 'Reproducir $title';
  }

  @override
  String get learnPlayFailed => 'No pudimos abrir esta enseñanza.';

  @override
  String get learnLoadTeachingFailed => 'No pudimos cargar esta enseñanza.';

  @override
  String get learnLockedPanelTitle => 'Parte del camino de estudiante';

  @override
  String learnAboutPath(String path) {
    return 'Sobre: $path';
  }

  @override
  String get learnSimilarFree => 'Ver enseñanzas gratuitas similares';

  @override
  String learnPrerequisiteUnlock(String prerequisite, String lesson) {
    return 'Completa $prerequisite para desbloquear $lesson.';
  }

  @override
  String get learnNotNow => 'Ahora no';

  @override
  String get learnContentLanguageTitle => 'Idiomas de las enseñanzas';

  @override
  String learnContentLanguageIntro(String appLanguage) {
    return 'Elige los idiomas en los que quieres escuchar y leer las enseñanzas. El idioma de la app sigue siendo $appLanguage.';
  }

  @override
  String get learnFallbackEnglish => 'Usar inglés como alternativa';

  @override
  String get learnFallbackEnglishSub =>
      'Cuando una enseñanza aún no está en tus idiomas';

  @override
  String get learnContentLanguageSaved => 'Idiomas de las enseñanzas guardados';

  @override
  String get learnContentLanguageNone => 'Elige al menos un idioma.';

  @override
  String learnMinRead(int minutes) {
    return '$minutes min de lectura';
  }

  @override
  String get learnRetryLoad => 'Reintentar';

  @override
  String get learnSortCourse => 'Orden del curso';

  @override
  String get playerNowPlaying => 'Reproduciendo';

  @override
  String get playerMinimise => 'Minimizar el reproductor';

  @override
  String playerSkipBack(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Retroceder $seconds segundos',
      one: 'Retroceder 1 segundo',
    );
    return '$_temp0';
  }

  @override
  String playerSkipForward(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Avanzar $seconds segundos',
      one: 'Avanzar 1 segundo',
    );
    return '$_temp0';
  }

  @override
  String get playerSpeed => 'Velocidad de reproducción';

  @override
  String playerSpeedValue(String speed) {
    return '$speed×';
  }

  @override
  String get playerPosition => 'Posición de reproducción';

  @override
  String playerPositionValue(String position, String duration) {
    return '$position de $duration';
  }

  @override
  String get playerSavesPlace => 'Guarda tu posición · Se completa al 90 %';

  @override
  String get playerChapterNow => 'Ahora';

  @override
  String playerChapterSemantics(String time, String title) {
    return '$time, $title, reproduciendo ahora';
  }

  @override
  String get playerNextTeaching => 'Siguiente enseñanza';

  @override
  String get playerSleepTimer => 'Temporizador';

  @override
  String get playerSleepOff => 'Desactivado';

  @override
  String get playerSleepEndOfTrack => 'Final de la pista';

  @override
  String playerSleepSet(int minutes) {
    return 'La reproducción se detiene en $minutes min';
  }

  @override
  String get playerSleepSetEnd =>
      'La reproducción se detiene al final de esta pista';

  @override
  String get playerQueue => 'Cola';

  @override
  String playerSeriesPosition(int index, int total) {
    return '$index de $total';
  }

  @override
  String get playerQueueUnavailable =>
      'Esta enseñanza se abre en su propia página.';

  @override
  String get playerLoadFailed => 'No pudimos reproducir esta enseñanza.';

  @override
  String playerOpenSemantics(String title) {
    return 'Reproduciendo: $title. Abrir el reproductor.';
  }

  @override
  String get playerStop => 'Detener y cerrar el reproductor';

  @override
  String get learnOpensYouTube => 'Se abre en YouTube';

  @override
  String get learnOpensYouTubeNote =>
      'Por ahora, esta enseñanza se reproduce en YouTube.';

  @override
  String learnPlayOnYouTubeSemantics(String title) {
    return 'Reproducir $title en YouTube';
  }

  @override
  String learnReadSemantics(String title) {
    return 'Leer $title';
  }

  @override
  String get readerTextSize => 'Tamaño del texto';

  @override
  String get readerTextSmall => 'Pequeño';

  @override
  String get readerTextDefault => 'Predeterminado';

  @override
  String get readerTextLarge => 'Grande';

  @override
  String get readerTextLargest => 'Muy grande';

  @override
  String readerAlsoIn(String language) {
    return 'También en $language';
  }

  @override
  String get readerMarkAsRead => 'Marcar como leído';

  @override
  String get readerMarkedRead => 'Marcado como leído';

  @override
  String get readerProgress => 'Progreso de lectura';

  @override
  String get readerEmptyBody =>
      'El texto de esta enseñanza aún no está disponible.';

  @override
  String get continueTitle => 'Continuar';

  @override
  String get continueWatching => 'Viendo';

  @override
  String get continueListening => 'Escuchando';

  @override
  String get continueRemove => 'Quitar de Continuar';

  @override
  String get continueRemoved => 'Quitado de Continuar';

  @override
  String get continueEmptyTitle => 'Nada en curso';

  @override
  String get continueEmptyBody =>
      'Las enseñanzas que empieces te esperarán aquí.';

  @override
  String get historyTitle => 'Historial';

  @override
  String get historyEntry => 'Historial de visualización y escucha';

  @override
  String get historyClearAll => 'Borrar todo';

  @override
  String get historyClearTitle => '¿Borrar tu historial?';

  @override
  String get historyClearBody =>
      'Se conservan tu progreso en los cursos y las lecciones terminadas.';

  @override
  String get historyClearConfirm => 'Borrar historial';

  @override
  String get historyCleared => 'Historial borrado';

  @override
  String historyRemove(String title) {
    return 'Quitar $title del historial';
  }

  @override
  String get historyRemoved => 'Quitado del historial';

  @override
  String get historyToday => 'Hoy';

  @override
  String historyWatched(int percent) {
    return 'visto al $percent %';
  }

  @override
  String historyListened(int percent) {
    return 'escuchado al $percent %';
  }

  @override
  String get historyOpened => 'abierto';

  @override
  String get historyRead => 'leído';

  @override
  String get historyFinished => 'terminado';

  @override
  String get historyEmptyTitle => 'Aún no hay historial';

  @override
  String get historyEmptyBody =>
      'Las enseñanzas que abras o reproduzcas aparecerán aquí.';

  @override
  String get historySignInTitle => 'Inicia sesión para guardar tu historial';

  @override
  String get historySignInBody =>
      'Tu historial de visualización y escucha es privado de tu cuenta.';

  @override
  String get historyLoadFailed => 'No pudimos cargar tu historial.';

  @override
  String get courseCategoryAwareness => 'Consciencia';

  @override
  String get courseCategoryPractice => 'Práctica';

  @override
  String get courseCategoryCommunication => 'Comunicación';

  @override
  String get courseCategoryOther => 'Otros';

  @override
  String get courseAudienceMembers => 'Miembros';

  @override
  String get courseAudienceStudents => 'Estudiantes';

  @override
  String get courseAudienceMixed => 'Empieza gratis';

  @override
  String courseProgressPercent(int percent) {
    return '$percent % completado';
  }

  @override
  String get courseCategoryEmpty => 'Aún no hay cursos en esta categoría.';

  @override
  String courseEyebrow(String category) {
    return 'Curso · $category';
  }

  @override
  String get courseEyebrowPlain => 'Curso';

  @override
  String courseModulesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count módulos',
      one: '1 módulo',
    );
    return '$_temp0';
  }

  @override
  String courseWithFacilitator(String name) {
    return 'con $name';
  }

  @override
  String courseCountOf(int done, int total) {
    return '$done de $total';
  }

  @override
  String get courseStart => 'Empezar el curso';

  @override
  String courseContinueLesson(int index) {
    return 'Continuar · Lección $index';
  }

  @override
  String get courseReview => 'Repasar el curso';

  @override
  String get courseYourProgress => 'Tu progreso';

  @override
  String get courseDownloadAll => 'Descargar todo';

  @override
  String get courseDownloadAllSoon => 'Descargar todo, próximamente';

  @override
  String courseModuleHeader(int index, String title) {
    return 'Módulo $index · $title';
  }

  @override
  String courseModuleNumber(int index) {
    return 'Módulo $index';
  }

  @override
  String courseNumbered(int index, String title) {
    return '$index · $title';
  }

  @override
  String get courseLessonDone => 'Hecho';

  @override
  String courseLessonPercent(int percent) {
    return '$percent %';
  }

  @override
  String courseLessonFinishFirst(String title) {
    return 'Termina $title para desbloquear';
  }

  @override
  String courseLessonSemantics(int index, String title, String details) {
    return 'Lección $index, $title. $details';
  }

  @override
  String courseStateInProgressPercent(int percent) {
    return 'En curso, $percent por ciento';
  }

  @override
  String get courseNoLessons => 'Este curso aún no tiene lecciones.';

  @override
  String courseContextPosition(int module, int index, int total) {
    return 'Módulo $module · Lección $index de $total';
  }

  @override
  String courseContextPositionNoModule(int index, int total) {
    return 'Lección $index de $total';
  }

  @override
  String get courseBackToCourse => 'Volver al curso';

  @override
  String courseLessonNumber(int index) {
    return 'Lección $index';
  }

  @override
  String coursePreviousSemantics(String title) {
    return 'Lección anterior: $title';
  }

  @override
  String courseNextSemantics(String title) {
    return 'Lección siguiente: $title';
  }

  @override
  String get courseResources => 'Recursos';

  @override
  String get courseResourcePdf => 'PDF';

  @override
  String get courseResourceLink => 'Enlace';

  @override
  String get courseResourceOpensOutside => 'Se abre fuera de la app';

  @override
  String get courseResourceOpenFailed => 'No pudimos abrir este recurso.';

  @override
  String courseTimeToGo(String time) {
    return 'Quedan unos $time';
  }

  @override
  String courseHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String courseHours(int hours) {
    return '$hours h';
  }

  @override
  String get courseTimeSpent => 'Tiempo dedicado';

  @override
  String get courseDayStreak => 'Días seguidos';

  @override
  String get courseModulesDone => 'Módulos hechos';

  @override
  String get courseByModule => 'Por módulo';

  @override
  String courseCertificateNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Termina las $count lecciones para recibir tu certificado del curso.',
      one: 'Termina la lección para recibir tu certificado del curso.',
    );
    return '$_temp0';
  }

  @override
  String get courseCertificateDone =>
      'Has terminado todas las lecciones de este curso.';

  @override
  String courseRingSemantics(int percent) {
    return '$percent por ciento completado';
  }

  @override
  String get courseProgressSignInTitle => 'Inicia sesión para ver tu progreso';

  @override
  String get courseProgressSignInBody => 'Tu progreso se guarda en tu cuenta.';

  @override
  String courseLastActivity(String when) {
    return 'Última actividad: $when';
  }

  @override
  String get musicTypeChant => 'Canto';

  @override
  String get musicTypeSong => 'Canción';

  @override
  String get musicTypeInstrumental => 'Instrumental';

  @override
  String get musicTypeSleep => 'Sueño';

  @override
  String get musicKindChants => 'Cantos';

  @override
  String get musicKindSongs => 'Canciones';

  @override
  String get musicKindInstrumental => 'Instrumental';

  @override
  String get musicKindSleep => 'Sueño';

  @override
  String get musicPlaylistOfWeek => 'Lista de la semana';

  @override
  String musicPlayPlaylist(String title) {
    return 'Reproducir $title';
  }

  @override
  String musicPlayTrack(String title) {
    return 'Reproducir $title';
  }

  @override
  String get musicRecentlyPlayed => 'Escuchado recientemente';

  @override
  String get musicSearchAction => 'Buscar música';

  @override
  String get musicSearchHint => 'Busca cantos y canciones';

  @override
  String get musicEmptyTitle => 'Todavía no hay nada';

  @override
  String get musicEmptyBody =>
      'Las nuevas pistas aparecerán aquí cuando la JCF las añada.';

  @override
  String musicNoResults(String query) {
    return 'Nada coincide con «$query»';
  }

  @override
  String get musicNoResultsBody =>
      'Prueba con otra palabra o una búsqueda más corta.';

  @override
  String get musicLoadFailed => 'No pudimos cargar la música.';

  @override
  String get musicPlayFailed => 'No pudimos reproducir esta pista.';

  @override
  String get musicAddToPlaylist => 'Añadir a una lista';

  @override
  String musicAddTrackToPlaylist(String title) {
    return 'Añadir $title a una lista';
  }

  @override
  String musicChantCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cantos',
      one: '1 canto',
    );
    return '$_temp0';
  }

  @override
  String musicTrackCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pistas',
      one: '1 pista',
    );
    return '$_temp0';
  }

  @override
  String musicSizeMb(String size) {
    return '$size MB';
  }

  @override
  String get musicSignInTitle => 'Inicia sesión para guardar y crear listas';

  @override
  String get musicSignInBody =>
      'Lo que guardas y tus listas se conservan en tu cuenta.';

  @override
  String get chantRepeat => 'Repeticiones';

  @override
  String get chantRepeatTitle => 'Repetir este canto';

  @override
  String chantRepeatTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count veces',
      one: 'Una vez',
    );
    return '$_temp0';
  }

  @override
  String get chantRepeatForever => 'Repetir hasta que lo pare';

  @override
  String chantRepeatProgress(int pass, int total) {
    return 'Repetición $pass de $total';
  }

  @override
  String chantRepeatForeverProgress(int pass) {
    return 'Repetición $pass · hasta que pares';
  }

  @override
  String get chantPrevious => 'Pista anterior';

  @override
  String get chantNext => 'Pista siguiente';

  @override
  String get chantWords => 'Letra';

  @override
  String get chantMeaning => 'Significado';

  @override
  String get chantNoWords => 'Esta pista no tiene letra.';

  @override
  String get chantNoMeaning => 'Todavía no se ha añadido el significado.';

  @override
  String get playlistsTitle => 'Listas de reproducción';

  @override
  String get playlistsFromJcf => 'De la JCF';

  @override
  String get playlistsYours => 'Tuyas';

  @override
  String get playlistsEmptyJcf => 'Las listas de la JCF aparecerán aquí.';

  @override
  String get playlistsEmptyMine => 'Todavía no tienes listas.';

  @override
  String get playlistsSignInTitle => 'Crea tus propias listas';

  @override
  String get playlistsSignInBody =>
      'Inicia sesión para reunir cantos y enseñanzas, solo para ti.';

  @override
  String get playlistNew => 'Nueva lista';

  @override
  String get playlistNameLabel => 'Nombre';

  @override
  String get playlistNameHint => 'Por ejemplo, Antes de dormir';

  @override
  String get playlistNameRequired => 'Ponle un nombre a la lista.';

  @override
  String get playlistCreate => 'Crear';

  @override
  String get playlistCancel => 'Cancelar';

  @override
  String get playlistCreated => 'Lista creada';

  @override
  String get playlistRename => 'Cambiar nombre';

  @override
  String get playlistRenameTitle => 'Cambiar el nombre de la lista';

  @override
  String get playlistRenamed => 'Nombre cambiado';

  @override
  String get playlistDelete => 'Eliminar lista';

  @override
  String playlistDeleteTitle(String title) {
    return '¿Eliminar «$title»?';
  }

  @override
  String get playlistDeleteBody =>
      'La lista se elimina de tu cuenta. Sus cantos y enseñanzas siguen en la biblioteca.';

  @override
  String get playlistDeleted => 'Lista eliminada';

  @override
  String playlistOptions(String title) {
    return 'Opciones de $title';
  }

  @override
  String playlistItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos',
      one: '1 elemento',
      zero: 'Vacía',
    );
    return '$_temp0';
  }

  @override
  String get playlistCuratedByJcf => 'Seleccionada por la JCF';

  @override
  String get playlistYours => 'Tu lista';

  @override
  String get playlistPlay => 'Reproducir';

  @override
  String get playlistShuffle => 'Aleatorio';

  @override
  String playlistDownloadAll(String size) {
    return 'Descargar todo · $size';
  }

  @override
  String get playlistEmptyTitle => 'Esta lista está vacía';

  @override
  String get playlistEmptyBody =>
      'Añade cantos y enseñanzas desde la biblioteca o el reproductor.';

  @override
  String get playlistNothingToPlay =>
      'Nada de esta lista se puede reproducir aquí todavía.';

  @override
  String get playlistLoadFailed => 'No pudimos cargar esta lista.';

  @override
  String get playlistMoveUp => 'Subir';

  @override
  String get playlistMoveDown => 'Bajar';

  @override
  String get playlistRemoveItem => 'Quitar de la lista';

  @override
  String playlistItemRemoved(String title) {
    return 'Quitado de $title';
  }

  @override
  String playlistAdded(String title) {
    return 'Añadido a $title';
  }

  @override
  String playlistAlreadyIn(String title) {
    return 'Ya está en $title';
  }

  @override
  String get savedScreenTitle => 'Guardados';

  @override
  String savedAllCount(int count) {
    return 'Todo $count';
  }

  @override
  String get savedKindMusic => 'Música';

  @override
  String get savedKindInspirations => 'Inspiraciones';

  @override
  String get savedKindActivities => 'Actividades';

  @override
  String get savedKindReplays => 'Repeticiones';

  @override
  String savedEyebrowTeaching(String kind) {
    return 'Enseñanza · $kind';
  }

  @override
  String get savedEyebrowPlaylist => 'Lista';

  @override
  String get savedEyebrowInspiration => 'Inspiración';

  @override
  String get savedEyebrowActivity => 'Actividad';

  @override
  String savedOn(String when) {
    return 'Guardado $when';
  }

  @override
  String savedRemove(String title) {
    return 'Quitar $title de guardados';
  }

  @override
  String get savedRemoved => 'Quitado de guardados';

  @override
  String get savedUndo => 'Deshacer';

  @override
  String get savedEmptyTitle => 'Todavía no has guardado nada';

  @override
  String get savedEmptyKind => 'No hay nada guardado aquí';

  @override
  String get savedEmptyBody =>
      'Toca Guardar en una enseñanza, un canto o una inspiración para tenerlo aquí.';

  @override
  String get savedSignInTitle => 'Inicia sesión para ver lo que guardaste';

  @override
  String get savedSignInBody =>
      'Las enseñanzas, cantos e inspiraciones que guardas se conservan en tu cuenta.';

  @override
  String get savedLoadFailed => 'No pudimos cargar lo que guardaste.';

  @override
  String sizeGb(String size) {
    return '$size GB';
  }

  @override
  String get learnDownloaded => 'Descargado';

  @override
  String get learnFilterDownloadedNote =>
      'Solo lo que está en este dispositivo; funciona sin internet';

  @override
  String get downloadsManage => 'Gestionar';

  @override
  String get downloadsManageTitle => 'Gestionar descargas';

  @override
  String get downloadsView => 'Ver';

  @override
  String get downloadsSettingsSub => 'Solo wifi, calidad y almacenamiento';

  @override
  String get downloadsSignInTitle => 'Inicia sesión para descargar';

  @override
  String get downloadsSignInBody =>
      'Las descargas van con tu cuenta, para que las enseñanzas y los cantos se reproduzcan sin internet.';

  @override
  String get downloadsEmptyTitle => 'Aún no hay descargas';

  @override
  String get downloadsEmptyBody =>
      'Descarga una enseñanza, un curso o un canto para tenerlo sin internet.';

  @override
  String get downloadsBrowse => 'Explorar enseñanzas';

  @override
  String downloadsReady(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos listos sin internet · $size',
      one: '1 elemento listo sin internet · $size',
    );
    return '$_temp0';
  }

  @override
  String downloadsInProgressCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count descargas en curso',
      one: '1 descarga en curso',
    );
    return '$_temp0';
  }

  @override
  String downloadsInProgressHeader(int count) {
    return 'En curso · $count';
  }

  @override
  String downloadsGroupSummary(int count, String size) {
    return '$count · $size';
  }

  @override
  String get downloadsGroupCourses => 'Cursos';

  @override
  String get downloadsGroupMusic => 'Música';

  @override
  String downloadsCourseLessons(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done de $total lecciones',
      one: '$done de 1 lección',
    );
    return '$_temp0';
  }

  @override
  String get downloadsUsedByAlarm => 'lo usa tu alarma';

  @override
  String get downloadsStorage => 'Almacenamiento';

  @override
  String downloadsStorageOf(String used, String limit) {
    return '$used de $limit de límite';
  }

  @override
  String get downloadsWifiOnly => 'Descargar solo con wifi';

  @override
  String get downloadsWifiOnlyNote => 'Ahorra tus datos móviles';

  @override
  String get downloadsQuality => 'Calidad de vídeo';

  @override
  String get downloadsQualityNote =>
      'Se aplica a las nuevas descargas de vídeo. El audio tiene una sola calidad.';

  @override
  String get downloadsQualityStandard => 'Estándar (ahorra datos)';

  @override
  String get downloadsQualityHigh => 'Alta';

  @override
  String get downloadsLimit => 'Límite de almacenamiento';

  @override
  String get downloadsLimitNote =>
      'Las descargas se detienen si superarían este límite.';

  @override
  String get downloadsRemoveAll => 'Eliminar todas las descargas';

  @override
  String get downloadsRemoveAllTitle => '¿Eliminar todas las descargas?';

  @override
  String get downloadsRemoveAllBody =>
      'Todo lo descargado se elimina de este dispositivo. Podrás volver a descargarlo.';

  @override
  String get downloadsRemoveAllConfirm => 'Eliminar todo';

  @override
  String get downloadsRemovedAll => 'Se eliminaron todas las descargas';

  @override
  String downloadsExpiryNote(int days) {
    return 'Las descargas se reproducen sin internet durante $days días; después la app comprueba en línea que puedes conservarlas.';
  }

  @override
  String downloadQueued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Descargando $count elementos…',
      one: 'Descargando…',
    );
    return '$_temp0';
  }

  @override
  String get downloadAlready => 'Ya descargado o en camino';

  @override
  String get downloadSignIn => 'Inicia sesión para descargar';

  @override
  String get downloadUnavailable => 'Esto no se puede descargar';

  @override
  String get downloadOffline => 'Estás sin conexión. Conéctate para descargar.';

  @override
  String get downloadWifiRequired =>
      'Conéctate a una red wifi o desactiva «Solo wifi».';

  @override
  String get downloadOverCap =>
      'No hay espacio suficiente dentro de tu límite de almacenamiento.';

  @override
  String get downloadRemoved => 'Descarga eliminada';

  @override
  String downloadRemove(String title) {
    return 'Eliminar $title';
  }

  @override
  String downloadExpiresIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Caduca en $days días',
      one: 'Caduca en 1 día',
    );
    return '$_temp0';
  }

  @override
  String get downloadExpiresToday => 'Caduca hoy';

  @override
  String get downloadExpiredRenew => 'Caducado: conéctate para renovarlo';

  @override
  String get downloadExpiredOffline =>
      'Esta descarga ha caducado. Conéctate a internet para renovarla.';

  @override
  String get downloadAccessEnded =>
      'Ya no tienes acceso a esto, así que se eliminó.';

  @override
  String get downloadDownloading => 'Descargando…';

  @override
  String downloadPercent(int percent) {
    return '$percent %';
  }

  @override
  String downloadProgressOf(String done, String total) {
    return '$done de $total';
  }

  @override
  String downloadPausedAt(String progress) {
    return 'En pausa · $progress';
  }

  @override
  String get downloadWaiting => 'En espera';

  @override
  String get downloadFailed => 'Error: se perdió la conexión';

  @override
  String get downloadRetryShort => 'Reintentar';

  @override
  String downloadRetry(String title) {
    return 'Reintentar $title';
  }

  @override
  String downloadPause(String title) {
    return 'Pausar la descarga de $title';
  }

  @override
  String downloadResume(String title) {
    return 'Reanudar la descarga de $title';
  }

  @override
  String downloadCancel(String title) {
    return 'Cancelar la descarga de $title';
  }

  @override
  String downloadProgressSemantics(String title, int percent) {
    return '$title, $percent % descargado';
  }

  @override
  String get alarmTitle => 'Canto para despertar';

  @override
  String get alarmOn => 'Alarma activada';

  @override
  String get alarmOff => 'Desactivada';

  @override
  String alarmIn(int hours, int minutes) {
    return 'en $hours h $minutes min';
  }

  @override
  String alarmTimeSemantics(String time) {
    return 'Hora de la alarma, $time. Cambiar';
  }

  @override
  String get alarmRepeatOnce => 'Suena una vez';

  @override
  String get alarmRepeatDaily => 'Todos los días';

  @override
  String alarmRepeatDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días a la semana',
      one: '1 día a la semana',
    );
    return '$_temp0';
  }

  @override
  String get alarmChooseChant => 'Elige un canto';

  @override
  String get alarmChooseChantNote =>
      'Solo los cantos descargados pueden despertarte, así la alarma funciona sin internet.';

  @override
  String get alarmNoChants => 'Aún no tienes cantos descargados.';

  @override
  String get alarmBrowseChants => 'Explorar cantos';

  @override
  String get alarmNoChantChosen => 'Sin canto';

  @override
  String get alarmChantNotDownloaded => 'No descargado';

  @override
  String get alarmChoose => 'Elegir';

  @override
  String get alarmChange => 'Cambiar';

  @override
  String alarmChantSemantics(String title) {
    return 'Canto para despertar: $title. Cambiar';
  }

  @override
  String get alarmDownloadChant => 'Descargar este canto';

  @override
  String get alarmRiseGently => 'Despertar suave';

  @override
  String get alarmRiseGentlyNote => 'El volumen sube durante 60 segundos';

  @override
  String get alarmSnooze => 'Posponer';

  @override
  String get alarmSnoozeNote => '10 minutos';

  @override
  String get alarmSnoozeAction => 'Posponer 10 min';

  @override
  String get alarmIosNote =>
      'En iPhone, la alarma es una notificación: suena un sonido breve y el canto empieza cuando la abres. Mantén activados las notificaciones y el sonido.';

  @override
  String get alarmSave => 'Guardar alarma';

  @override
  String alarmSaved(String time) {
    return 'Alarma programada a las $time';
  }

  @override
  String get alarmTurnedOff => 'Alarma desactivada';

  @override
  String get alarmChooseChantFirst => 'Primero elige un canto';

  @override
  String get alarmNeedsDownload =>
      'Descarga primero el canto para que la alarma funcione sin internet.';

  @override
  String get alarmPermissionDenied =>
      'Activa las notificaciones de JCF para que la alarma pueda sonar.';

  @override
  String get alarmNotificationTitle => 'Hora de despertar';

  @override
  String alarmNotificationBody(String title) {
    return 'Abre para escuchar $title';
  }

  @override
  String get alarmNotificationBodyPlain =>
      'Abre para escuchar tu canto para despertar';

  @override
  String get alarmChannelName => 'Canto para despertar';

  @override
  String get alarmRinging => 'Tu canto para despertar está sonando';

  @override
  String get chantUseAsWakeUp => 'Usar para despertar';

  @override
  String get wallpapersTitle => 'Fondos de pantalla y medios';

  @override
  String get wallpapersTab => 'Fondos';

  @override
  String get mediaKitTab => 'Kit de medios';

  @override
  String get wallpapersAll => 'Todos';

  @override
  String get wallpaperCategoryCosmic => 'Cósmico';

  @override
  String get wallpaperCategoryNature => 'Naturaleza';

  @override
  String get wallpaperCategoryLight => 'Luz';

  @override
  String get wallpaperCategorySymbols => 'Símbolos';

  @override
  String get wallpapersLoadFailed => 'No se cargaron los fondos';

  @override
  String get wallpapersEmpty => 'Aún no hay fondos aquí';

  @override
  String get wallpapersEmptyBody => 'Se añaden fondos nuevos de vez en cuando.';

  @override
  String wallpaperOpen(String title) {
    return 'Fondo $title. Vista previa';
  }

  @override
  String wallpaperPreviewSemantics(String title) {
    return 'Vista previa del fondo $title';
  }

  @override
  String wallpaperPosition(String category, int index, int total) {
    return '$category · $index de $total';
  }

  @override
  String get wallpaperSizePhone => 'Teléfono';

  @override
  String get wallpaperSizeTablet => 'Tableta';

  @override
  String get wallpaperSizeDesktop => 'Ordenador';

  @override
  String get wallpaperSaveToPhotos => 'Guardar en fotos';

  @override
  String get wallpaperSaved => 'Guardado en tus fotos';

  @override
  String get wallpaperSetFromPhotos =>
      'Ponlo como fondo de pantalla desde la app Fotos de tu teléfono.';

  @override
  String get mediaKitNote =>
      'Kit de medios: logotipos, pancartas de los centros y plantillas para redes sociales para compartir eventos de JCF; solo para miembros.';

  @override
  String get mediaKitSignInTitle => 'Inicia sesión para abrir el kit de medios';

  @override
  String get mediaKitSignInBody => 'El kit de medios es para miembros de JCF.';

  @override
  String get mediaKitMembersOnly =>
      'El kit de medios es para miembros. Pregunta en tu centro si crees que deberías tener acceso.';

  @override
  String get mediaKitLoadFailed => 'No se cargó el kit de medios';

  @override
  String get mediaKitEmpty => 'El kit de medios aún está vacío';

  @override
  String get mediaKitLogo => 'Logotipo';

  @override
  String get mediaKitPhoto => 'Foto';

  @override
  String get mediaKitDocument => 'Documento';

  @override
  String mediaKitOpen(String title) {
    return 'Abrir $title';
  }

  @override
  String get practiceCategoryAll => 'Todo';

  @override
  String get practiceCategoryMeditation => 'Meditación';

  @override
  String get practiceCategoryBreath => 'Respiración';

  @override
  String get practiceCategoryBody => 'Cuerpo';

  @override
  String get practiceCategorySleep => 'Sueño';

  @override
  String get practiceLengthAny => 'Cualquier duración';

  @override
  String get practiceLengthShort => '≤ 10 min';

  @override
  String get practiceLengthMedium => '10–20 min';

  @override
  String get practiceLengthLong => '20+ min';

  @override
  String get practiceCategoryFilter => 'Categoría';

  @override
  String get practiceLengthFilter => 'Duración';

  @override
  String get practiceLibraryTitle => 'Prácticas guiadas';

  @override
  String get practiceLibraryNoMatch =>
      'Ninguna práctica coincide con estos filtros.';

  @override
  String get practiceLibraryClearFilters => 'Quitar filtros';

  @override
  String practiceOpensAtLevel(int number) {
    return 'Se abre en el nivel $number';
  }

  @override
  String get practiceQuickTimer => 'Temporizador';

  @override
  String get practiceQuickLog => 'Registrar práctica';

  @override
  String get practiceQuickReminders => 'Recordatorios';

  @override
  String get practiceJourneyEyebrow => 'Camino InnerSpace';

  @override
  String practiceJourneySemantics(String level, int percent) {
    return 'Camino InnerSpace: $level. $percent % completado. Abre tu camino.';
  }

  @override
  String get practiceForYou => 'Para ti';

  @override
  String practiceBeginNamed(String title) {
    return 'Empezar $title';
  }

  @override
  String get practiceBeginPractice => 'Empezar la práctica';

  @override
  String get practiceHowItUnfolds => 'Cómo se desarrolla';

  @override
  String practiceGuidedBy(String name) {
    return 'Guiada por $name';
  }

  @override
  String get practiceBeforeYouBegin =>
      'Antes de empezar: siéntate erguido, en un lugar donde nadie te moleste. Los auriculares ayudan.';

  @override
  String practiceLockedBody(int number) {
    return 'Esta práctica pertenece al nivel $number de tu camino. Se abre cuando llegas a ese nivel.';
  }

  @override
  String get practiceNoAudioNote =>
      'Esta práctica aún no tiene audio guiado. El temporizador llevará el tiempo por ti.';

  @override
  String get practiceDownloadLater =>
      'Las descargas de prácticas llegarán en una próxima actualización.';

  @override
  String practiceStepOf(int number, int total) {
    return 'Paso $number de $total';
  }

  @override
  String get practiceSessionEnd => 'Terminar la sesión';

  @override
  String get practiceSessionListen => 'Escucha y sigue la guía';

  @override
  String get practiceSessionScreenOn => 'La pantalla se mantiene encendida';

  @override
  String get practiceSessionTip =>
      'Consejo: activa No molestar para una sesión tranquila.';

  @override
  String get practiceSessionError =>
      'No hemos podido reproducir esta práctica.';

  @override
  String get practiceEndTitle => '¿Terminar esta sesión?';

  @override
  String get practiceEndBody =>
      'Los minutos que has practicado se guardarán en tu registro.';

  @override
  String get practiceEndKeepGoing => 'Seguir';

  @override
  String get practiceTimerTitle => 'Sentada en silencio';

  @override
  String get practiceTimerDrag => 'Arrastra para ajustar';

  @override
  String get practiceTimerLength => 'Duración de la sesión';

  @override
  String practiceTimerMinutesValue(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutos',
      one: '1 minuto',
    );
    return '$_temp0';
  }

  @override
  String get practiceIntervalBell => 'Campana de intervalo';

  @override
  String practiceIntervalEvery(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Cada $minutes minutos',
      one: 'Cada minuto',
    );
    return '$_temp0';
  }

  @override
  String get practiceIntervalOff => 'Desactivada';

  @override
  String get practiceBackgroundSound => 'Sonido de fondo';

  @override
  String get practiceSoundNone => 'Ninguno';

  @override
  String get practiceSoundRain => 'Lluvia suave';

  @override
  String get practiceTimerEnd => 'Terminar';

  @override
  String get practiceTimerPaused => 'En pausa';

  @override
  String practiceTimerRemaining(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Quedan $minutes minutos',
      one: 'Queda 1 minuto',
      zero: 'Queda menos de un minuto',
    );
    return '$_temp0';
  }

  @override
  String practiceTimerAlertBody(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Tu sesión de $minutes minutos ha terminado.',
      one: 'Tu sesión de 1 minuto ha terminado.',
    );
    return '$_temp0';
  }

  @override
  String get practiceTimerChannel => 'Temporizador de práctica';

  @override
  String get practiceCompleteTitle => 'Práctica completada';

  @override
  String practiceCompleteSummary(String title, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutos',
      one: '1 minuto',
    );
    return '$title · $_temp0';
  }

  @override
  String get practiceMoodQuestion => '¿Cómo te sientes?';

  @override
  String get practiceOptional => '(opcional)';

  @override
  String get practiceMoodRestless => 'Inquieto';

  @override
  String get practiceMoodTired => 'Cansado';

  @override
  String get practiceMoodSteady => 'Estable';

  @override
  String get practiceMoodCalm => 'En calma';

  @override
  String get practiceMoodClear => 'Claro';

  @override
  String get practiceNoteLabel => 'Una nota para ti';

  @override
  String get practiceNoteHint => '¿Qué has notado?';

  @override
  String get practiceNotePrivate => 'Solo tú puedes ver tus notas.';

  @override
  String get practiceSaveToTracker => 'Guardar en mi registro';

  @override
  String get practiceSavedSnack => 'Guardado en tu registro';

  @override
  String get practiceSaveFailed =>
      'No hemos podido guardarlo. Inténtalo de nuevo.';

  @override
  String get practiceLogTitle => 'Registrar una práctica';

  @override
  String get practiceLogIntro =>
      'Para una práctica que hiciste fuera de la app.';

  @override
  String get practiceLogWhat => '¿Qué practicaste?';

  @override
  String get practiceLogOwn => 'Mi propia práctica';

  @override
  String get practiceLogHowLong => '¿Cuánto tiempo?';

  @override
  String get practiceLogWhen => '¿Cuándo?';

  @override
  String get practiceLogToday => 'Hoy';

  @override
  String get practiceLogYesterday => 'Ayer';

  @override
  String practiceLoggedSnack(int days) {
    return 'Práctica registrada · racha de $days días';
  }

  @override
  String get practiceGuestCompleteNote =>
      'Inicia sesión para llevar un registro de tu práctica.';

  @override
  String get practiceDone => 'Listo';

  @override
  String get practiceLoadErrorTitle => 'No hemos podido cargar esta práctica';

  @override
  String get practiceOpenTracker => 'Ver tu seguimiento';

  @override
  String get practiceTrackingError => 'No pudimos cargar tu práctica';

  @override
  String practiceDurationHours(int hours) {
    return '$hours h';
  }

  @override
  String practiceDurationHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String practiceDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String practiceDayMinutesSemantics(String day, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutos',
      one: '1 minuto',
      zero: 'sin práctica',
    );
    return '$day, $_temp0';
  }

  @override
  String get practiceKindGuided => 'Guiada';

  @override
  String get practiceKindTimer => 'Temporizador';

  @override
  String get practiceKindLogged => 'Registrada';

  @override
  String get practiceTrackerTitle => 'Hoy';

  @override
  String get practiceTrackerToday => 'Practicado hoy';

  @override
  String get practiceTrackerStreak => 'Racha actual';

  @override
  String get practiceTrackerThisWeek => 'Esta semana';

  @override
  String get practiceTrackerLoggedToday => 'Registrado hoy';

  @override
  String get practiceTrackerNothingToday =>
      'Aún no hay nada registrado hoy. Cualquier práctica cuenta, incluso cinco minutos.';

  @override
  String get practiceTrackerLogByHand => 'Registrar una práctica a mano';

  @override
  String get practiceTrackerMore => 'Tu práctica';

  @override
  String get practiceGoalTitle => 'Meta semanal';

  @override
  String get practiceGoalIntro =>
      '¿Cuántos días a la semana quieres practicar? Elige algo amable, no estricto.';

  @override
  String get practiceGoalPickerLabel => 'Días a la semana';

  @override
  String practiceGoalDaysAWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días a la semana',
      one: '1 día a la semana',
    );
    return '$_temp0';
  }

  @override
  String practiceGoalLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Meta: $count días a la semana',
      one: 'Meta: 1 día a la semana',
    );
    return '$_temp0';
  }

  @override
  String get practiceGoalChange => 'Cambiar';

  @override
  String practiceGoalChangeSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Meta semanal, $count días. Cambiar',
      one: 'Meta semanal, 1 día. Cambiar',
    );
    return '$_temp0';
  }

  @override
  String get practiceGoalMet => 'Has cumplido tu meta esta semana. Bien hecho.';

  @override
  String get practiceGoalSaveFailed =>
      'No pudimos guardar tu meta. Inténtalo de nuevo.';

  @override
  String get practiceCalendarTitle => 'Calendario';

  @override
  String get practiceCalendarPrevious => 'Mes anterior';

  @override
  String get practiceCalendarNext => 'Mes siguiente';

  @override
  String get practiceCalendarLess => 'Menos';

  @override
  String get practiceCalendarMore => 'Más';

  @override
  String get practiceCalendarLegendSemantics =>
      'Los días más oscuros indican más minutos de práctica';

  @override
  String practiceCalendarDayNone(String day) {
    return '$day, sin práctica';
  }

  @override
  String practiceCalendarMonthSummary(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días de práctica · $time este mes',
      one: '1 día de práctica · $time este mes',
    );
    return '$_temp0';
  }

  @override
  String get practiceCalendarMonthEmpty =>
      'Aún no hay práctica registrada este mes.';

  @override
  String practiceCalendarDaySummary(int count, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count prácticas · $time',
      one: '1 práctica · $time',
    );
    return '$_temp0';
  }

  @override
  String get practiceCalendarDayEmpty => 'Sin práctica este día.';

  @override
  String get practiceStreakTitle => 'Tu racha';

  @override
  String practiceStreakLongestTotal(int longest, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      longest,
      locale: localeName,
      other: '$longest días',
      one: '1 día',
    );
    String _temp1 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total días en total',
      one: '1 día en total',
    );
    return 'Racha más larga: $_temp0 · $_temp1';
  }

  @override
  String get practiceStreakMilestones => 'Hitos';

  @override
  String practiceMilestoneDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'días',
      one: 'día',
    );
    return '$_temp0';
  }

  @override
  String get practiceMilestoneReached => 'Alcanzado';

  @override
  String practiceMilestoneToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'faltan $count',
      one: 'falta 1',
    );
    return '$_temp0';
  }

  @override
  String practiceMilestoneReachedSemantics(int days) {
    return 'Hito de $days días, alcanzado';
  }

  @override
  String practiceMilestoneReachedOnSemantics(int days, String date) {
    return 'Hito de $days días, alcanzado el $date';
  }

  @override
  String practiceMilestoneToGoSemantics(int days, int left) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: 'faltan $left días',
      one: 'falta 1 día',
    );
    return 'Hito de $days días, aún no alcanzado, $_temp0';
  }

  @override
  String get practiceStreakMissTitle => 'Si te saltas un día';

  @override
  String get practiceStreakMissBody =>
      'Tu racha vuelve a empezar desde uno; tus días totales y tus hitos se mantienen. Cualquier práctica cuenta, incluso cinco minutos.';

  @override
  String get practiceStreakBrokenTitle => 'Un nuevo comienzo';

  @override
  String practiceStreakBrokenBody(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other:
          'Tu próxima práctica empieza una nueva racha. Tus $total días de práctica y tus hitos se quedan contigo.',
      one:
          'Tu próxima práctica empieza una nueva racha. Tu día de práctica y tus hitos se quedan contigo.',
    );
    return '$_temp0';
  }

  @override
  String get practiceStreakFirstTitle => 'Tu primer día';

  @override
  String get practiceStreakFirstBody =>
      'Tu primera práctica inicia tu racha. Cualquier práctica cuenta, incluso cinco minutos.';

  @override
  String get practiceStatsTitle => 'Estadísticas';

  @override
  String get practiceStatsRangeLabel => 'Periodo';

  @override
  String get practiceStatsWeek => 'Semana';

  @override
  String get practiceStatsMonth => 'Mes';

  @override
  String get practiceStatsYear => 'Año';

  @override
  String get practiceStatsPractised => 'Practicado';

  @override
  String practiceStatsSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sesiones',
      one: 'Sesión',
    );
    return '$_temp0';
  }

  @override
  String get practiceStatsAverage => 'Sesión media';

  @override
  String get practiceStatsPerDay => 'Minutos por día';

  @override
  String get practiceStatsPerWeek => 'Minutos por semana';

  @override
  String get practiceStatsPerMonth => 'Minutos por mes';

  @override
  String practiceStatsWeekOf(String date) {
    return 'Semana del $date';
  }

  @override
  String get practiceStatsMostPractised => 'Lo más practicado';

  @override
  String practiceStatsTimes(int count) {
    return '$count×';
  }

  @override
  String practiceStatsTopSemantics(String title, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count veces',
      one: 'una vez',
    );
    return '$title, $_temp0';
  }

  @override
  String get practiceStatsWhen => 'Cuándo practicas';

  @override
  String practiceStatsTimeSemantics(String part, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sesiones',
      one: '1 sesión',
      zero: 'ninguna sesión',
    );
    return '$part, $_temp0';
  }

  @override
  String get practiceTimeEarlyMorning => 'Madrugada (antes de las 7)';

  @override
  String get practiceTimeMorning => 'Mañana';

  @override
  String get practiceTimeAfternoon => 'Tarde';

  @override
  String get practiceTimeEvening => 'Atardecer';

  @override
  String get practiceTimeNight => 'Noche';

  @override
  String get practiceStatsPeakEarlyMorning =>
      'Sobre todo de madrugada, antes de las 7.';

  @override
  String get practiceStatsPeakMorning => 'Sobre todo por la mañana.';

  @override
  String get practiceStatsPeakAfternoon => 'Sobre todo por la tarde.';

  @override
  String get practiceStatsPeakEvening => 'Sobre todo al atardecer.';

  @override
  String get practiceStatsPeakNight => 'Sobre todo por la noche.';

  @override
  String get practiceStatsEmptyWeek =>
      'Aún no hay práctica esta semana. Tus cifras aparecerán aquí.';

  @override
  String get practiceStatsEmptyMonth =>
      'Aún no hay práctica este mes. Tus cifras aparecerán aquí.';

  @override
  String get practiceStatsEmptyYear =>
      'Aún no hay práctica este año. Tus cifras aparecerán aquí.';

  @override
  String get practiceHistoryTitle => 'Historial de práctica';

  @override
  String get practiceHistoryFilter => 'Filtrar por tipo';

  @override
  String get practiceHistoryAll => 'Todo';

  @override
  String practiceHistoryMonthSummary(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días · $time',
      one: '1 día · $time',
    );
    return '$_temp0';
  }

  @override
  String get practiceHistoryEmpty =>
      'Tus sesiones de práctica aparecerán aquí.';

  @override
  String get practiceHistoryEmptyKind => 'Aún no hay sesiones de este tipo.';

  @override
  String get practiceHistoryLoadMore => 'Mostrar sesiones anteriores';

  @override
  String get practiceHistoryEditHint =>
      'Editar el estado de ánimo y la nota, o eliminar';

  @override
  String get practiceHistoryDelete => 'Eliminar';

  @override
  String get practiceHistoryDeleteTitle => '¿Eliminar esta sesión?';

  @override
  String get practiceHistoryDeleteBody =>
      'Se quitará de tu historial, tu racha y tus estadísticas, junto con su nota.';

  @override
  String get practiceHistoryKeep => 'Conservar';

  @override
  String get practiceHistoryDeleted => 'Sesión eliminada';

  @override
  String get practiceHistoryUndo => 'Deshacer';

  @override
  String get practiceHistoryDeleteFailed =>
      'No pudimos eliminar esa sesión. Ha vuelto a tu historial.';

  @override
  String get practiceRemindersTitle => 'Recordatorios de práctica';

  @override
  String get practiceRemindersIntro =>
      'Un suave aviso a las horas que elijas. No enviaremos más de los que configures.';

  @override
  String get practiceRemindersEmpty =>
      'Aún no hay recordatorios. Añade uno a una hora que encaje en tu día.';

  @override
  String get practiceRemindersAdd => 'Añadir un recordatorio';

  @override
  String practiceRemindersLimit(int count) {
    return 'Puedes configurar hasta $count recordatorios.';
  }

  @override
  String get practiceRemindersOff =>
      'Las notificaciones están desactivadas para esta app. Actívalas para recibir recordatorios.';

  @override
  String get practiceRemindersTurnOn => 'Activarlas';

  @override
  String get practiceRemindersOpenSettings => 'Abrir ajustes';

  @override
  String get practiceRemindersEveryDay => 'Todos los días';

  @override
  String get practiceRemindersWeekdays => 'Entre semana';

  @override
  String get practiceRemindersWeekends => 'Fines de semana';

  @override
  String get practiceReminderDefaultLabel => 'Recordatorio de práctica';

  @override
  String practiceReminderSemantics(String time, String label, String days) {
    return '$time, $label, $days';
  }

  @override
  String get practiceReminderEditHint => 'Editar recordatorio';

  @override
  String practiceReminderSwitch(String time) {
    return 'Recordatorio a las $time';
  }

  @override
  String get practiceReminderAddTitle => 'Nuevo recordatorio';

  @override
  String get practiceReminderEditTitle => 'Editar recordatorio';

  @override
  String practiceReminderTimeSemantics(String time) {
    return 'Hora, $time. Cambiar';
  }

  @override
  String get practiceReminderDays => 'Días';

  @override
  String get practiceReminderPickDay => 'Elige al menos un día.';

  @override
  String get practiceReminderLabel => 'Etiqueta (opcional)';

  @override
  String get practiceReminderLabelHint => 'Práctica de la mañana';

  @override
  String get practiceReminderDelete => 'Eliminar';

  @override
  String get practiceReminderNotificationTitle => 'Es hora de practicar';

  @override
  String get practiceReminderNotificationBody =>
      'Te esperan unos minutos de calma.';

  @override
  String get practiceReminderChannel => 'Recordatorios de práctica';

  @override
  String get journeyTitle => 'Tu camino';

  @override
  String get journeyIntro =>
      'A tu ritmo. Cada nivel se abre cuando completas el anterior.';

  @override
  String journeyLevelOf(int number, int count) {
    return 'Nivel $number de $count';
  }

  @override
  String journeyOverallPercent(int percent) {
    return '$percent % del curso completado';
  }

  @override
  String journeyCompletedOn(String date) {
    return 'Completado · $date';
  }

  @override
  String get journeyCompleted => 'Completado';

  @override
  String journeyInProgress(int percent) {
    return 'En curso · $percent %';
  }

  @override
  String journeyOpenStatus(int percent) {
    return 'Abierto · $percent %';
  }

  @override
  String journeyOpensAfter(int number) {
    return 'Se abre después del nivel $number';
  }

  @override
  String get journeyLocked => 'Bloqueado';

  @override
  String get journeySemanticsDone => 'completado';

  @override
  String journeySemanticsCurrent(int percent) {
    return 'actual, $percent por ciento';
  }

  @override
  String journeySemanticsOpen(int percent) {
    return 'abierto, $percent por ciento';
  }

  @override
  String get journeySemanticsLocked => 'bloqueado';

  @override
  String journeySemanticsLockedAfter(int number) {
    return 'bloqueado, se abre después del nivel $number';
  }

  @override
  String journeyLevelSemantics(int number, String title, String state) {
    return 'Nivel $number, $title, $state';
  }

  @override
  String get journeyMyProgress => 'Mi progreso';

  @override
  String get journeyCompletedLevels => 'Niveles completados';

  @override
  String get journeyEmptyTitle => 'Tu camino empieza con un programa';

  @override
  String get journeyEmptyBody =>
      'Cuando te inscribas en un programa, sus niveles aparecerán aquí, con dónde estás y lo que viene después.';

  @override
  String get journeyNoLevelsTitle => 'Aún no hay niveles';

  @override
  String get journeyNoLevelsBody =>
      'Tu curso aún no está organizado en niveles. Sus lecciones están en Aprender.';

  @override
  String get journeyOpenHint => 'Abre tu camino';

  @override
  String levelEyebrowCurrent(int number) {
    return 'Nivel $number · actual';
  }

  @override
  String levelEyebrowDone(int number) {
    return 'Nivel $number · completado';
  }

  @override
  String levelEyebrowOpen(int number) {
    return 'Nivel $number · abierto';
  }

  @override
  String get levelToComplete => 'Para completar este nivel';

  @override
  String get levelReqLessons => 'Lecciones completadas';

  @override
  String get levelReqPracticeDays => 'Días de práctica';

  @override
  String get levelReqReflection => 'Reflexión del nivel';

  @override
  String get levelReqDone => 'Hecho';

  @override
  String get levelReqToDo => 'Pendiente';

  @override
  String journeyFraction(int done, int total) {
    return '$done / $total';
  }

  @override
  String levelReqSemantics(String requirement, String value) {
    return '$requirement: $value';
  }

  @override
  String get levelStart => 'Empezar el nivel';

  @override
  String get levelReview => 'Repasar el nivel';

  @override
  String levelSeeAllLessons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ver las $count lecciones',
      one: 'Ver la lección',
    );
    return '$_temp0';
  }

  @override
  String get levelLessonsTitle => 'Lecciones de este nivel';

  @override
  String get levelPracticesTitle => 'Prácticas de este nivel';

  @override
  String levelCompletedOn(String date) {
    return 'Completado el $date';
  }

  @override
  String lockedBadge(int number, int after) {
    return 'Nivel $number · se abre después del nivel $after';
  }

  @override
  String lockedBadgePlain(int number) {
    return 'Nivel $number · bloqueado';
  }

  @override
  String lockedLessonCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lecciones',
      one: '1 lección',
    );
    return '$_temp0';
  }

  @override
  String lockedPracticeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count prácticas guiadas',
      one: '1 práctica guiada',
    );
    return '$_temp0';
  }

  @override
  String get lockedLeftTitle => 'Para abrirlo';

  @override
  String lockedLessonsLeft(int count, int level) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lecciones más del nivel $level',
      one: '1 lección más del nivel $level',
    );
    return '$_temp0';
  }

  @override
  String lockedDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días más de práctica',
      one: '1 día más de práctica',
    );
    return '$_temp0';
  }

  @override
  String lockedReflection(int level) {
    return 'Reflexión del nivel $level';
  }

  @override
  String lockedFinishFirst(String title) {
    return 'Termina primero $title';
  }

  @override
  String lockedDoneSemantics(String item) {
    return '$item, hecho';
  }

  @override
  String lockedContinue(int number) {
    return 'Continuar el nivel $number';
  }

  @override
  String get lockedNotify => 'Avisarme cuando se abra';

  @override
  String get lockedNotifyBody =>
      'Te enviaremos una notificación cuando se abra este nivel.';

  @override
  String get lockedNotifyError => 'No se pudo guardar. Inténtalo de nuevo.';

  @override
  String get progressTitle => 'Mi progreso';

  @override
  String progressEnrolled(String date) {
    return 'Inscripción: $date';
  }

  @override
  String get progressStatusActive => 'Activa';

  @override
  String get progressStatusPaused => 'En pausa';

  @override
  String get progressStatusCompleted => 'Completada';

  @override
  String get progressStatusExpired => 'Acceso caducado';

  @override
  String get progressStatusSuspended => 'Suspendida';

  @override
  String progressLevelMeta(int count, int percent) {
    return 'de $count · $percent %';
  }

  @override
  String get progressLessonsDone => 'Lecciones hechas';

  @override
  String get progressDaysPractised => 'Días de práctica';

  @override
  String get progressStreak => 'Días seguidos';

  @override
  String get progressAssignments => 'Tareas';

  @override
  String get progressYourMentor => 'Tu mentor';

  @override
  String get progressMessage => 'Mensaje';

  @override
  String get progressMessageSoon => 'Los mensajes llegarán pronto';

  @override
  String get progressNoCompleted =>
      'Aún no hay niveles completados. Aparecerán aquí cuando los termines.';

  @override
  String get progressViewJourney => 'Ver tu camino';

  @override
  String get progressEmptyTitle => 'Aún no tienes programa';

  @override
  String get progressEmptyBody =>
      'Cuando te unas a un programa, tus niveles, lecciones y tu mentor aparecerán aquí.';

  @override
  String get progressSeeAllCompleted => 'Ver todos los niveles completados';

  @override
  String get completedBadge => 'Completado';

  @override
  String completedStarted(String date) {
    return 'Empezado el $date';
  }

  @override
  String completedLessons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'lecciones',
      one: 'lección',
    );
    return '$_temp0';
  }

  @override
  String completedPracticeDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'días de práctica',
      one: 'día de práctica',
    );
    return '$_temp0';
  }

  @override
  String completedReflections(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'reflexiones',
      one: 'reflexión',
    );
    return '$_temp0';
  }

  @override
  String completedNextTitle(int number) {
    return 'El nivel $number es el siguiente';
  }

  @override
  String completedNextBody(int percent) {
    return 'Llevas el $percent %. Sigue así: aparecerá aquí cuando termines.';
  }

  @override
  String get completedEmpty => 'Aún no hay niveles completados';

  @override
  String completedStatsSemantics(int lessons, int days, int reflections) {
    return '$lessons lecciones, $days días de práctica, $reflections reflexiones';
  }

  @override
  String get certTitle => 'Certificados';

  @override
  String get certIssuedBadge => 'Emitido';

  @override
  String get certRevokedBadge => 'Revocado';

  @override
  String get certInProgressBadge => 'En curso';

  @override
  String get certCourseLabel => 'Curso';

  @override
  String certPercentComplete(int percent) {
    return '$percent % completado';
  }

  @override
  String get certFooter =>
      'Los certificados los emite Jan Cosmic Foundation. Cualquiera puede comprobar uno con su código QR o su ID.';

  @override
  String get certEmptyTitle => 'Aún no tienes certificados';

  @override
  String get certEmptyBody =>
      'Recibes un certificado cada vez que completas un nivel de tu camino o terminas todas las lecciones de un curso.';

  @override
  String get certVerifyAction => 'Verificar un certificado';

  @override
  String get certViewCertificate => 'Ver certificado';

  @override
  String get certSeeAll => 'Tus certificados';

  @override
  String get certDetailTitle => 'Certificado';

  @override
  String get certOfCompletion => 'Certificado de finalización';

  @override
  String get certCertifies => 'Se certifica que';

  @override
  String get certHasCompleted => 'ha completado';

  @override
  String certOfProgramme(String programme) {
    return 'del programa $programme';
  }

  @override
  String get certIssuedLabel => 'Emitido';

  @override
  String get certIdLabel => 'ID del certificado';

  @override
  String get certQrSemantics => 'Código QR para verificar este certificado';

  @override
  String certCardSemantics(
    String name,
    String title,
    String date,
    String code,
  ) {
    return 'Certificado de finalización. $name ha completado $title. Emitido el $date. ID $code.';
  }

  @override
  String get certDownloadPdf => 'Descargar PDF';

  @override
  String get certShare => 'Compartir';

  @override
  String get certRevokedNote =>
      'Jan Cosmic Foundation ha revocado este certificado. Ya no se puede descargar ni compartir.';

  @override
  String get certShareTitle => 'Comparte tu certificado';

  @override
  String get certPdfSub => 'A4, listo para imprimir';

  @override
  String get certSaveImage => 'Guardar como imagen';

  @override
  String get certSaveImageSub => 'Para tus fotos';

  @override
  String get certShareImage => 'Compartir imagen y enlace';

  @override
  String get certShareImageSub => 'WhatsApp, mensajes y más';

  @override
  String get certCopyLink => 'Copiar enlace de verificación';

  @override
  String get certMoreOptions => 'Más opciones';

  @override
  String get certMoreOptionsSub => 'Correo, LinkedIn y otros';

  @override
  String certShareText(String title, String url) {
    return 'Mi certificado de Jan Cosmic Foundation: $title. Compruébalo aquí: $url';
  }

  @override
  String get certPdfPreparing => 'Preparando tu PDF…';

  @override
  String certPdfDone(String fileName) {
    return '$fileName está listo';
  }

  @override
  String get certPdfFailed => 'No pudimos obtener el PDF. Inténtalo de nuevo.';

  @override
  String get certImageSaved => 'Guardado en tus fotos';

  @override
  String get certLinkCopied => 'Enlace de verificación copiado';

  @override
  String get certShareFailed =>
      'No pudimos compartir el certificado. Inténtalo de nuevo.';

  @override
  String get verifyTitle => 'Verificar certificado';

  @override
  String get verifyScanHint =>
      'Apunta la cámara al código QR de un certificado.';

  @override
  String get verifyCameraSemantics =>
      'Vista de la cámara para escanear el código QR de un certificado';

  @override
  String get verifyTypeInstead => 'O escribe el ID';

  @override
  String get verifyCodeHint => 'JCF-C-2026-0418';

  @override
  String get verifyCodeInvalid => 'Escribe un ID como JCF-C-2026-0418.';

  @override
  String get verifyAction => 'Verificar';

  @override
  String get verifyNotCertificate =>
      'Este código QR no es un certificado de JCF.';

  @override
  String get verifyCameraDeniedTitle =>
      'El acceso a la cámara está desactivado';

  @override
  String get verifyCameraDeniedBody =>
      'Para escanear un código QR, permite el acceso a la cámara en Ajustes. También puedes escribir el ID abajo.';

  @override
  String get verifyOpenSettings => 'Abrir ajustes';

  @override
  String get verifyCameraUnavailableTitle => 'La cámara no está disponible';

  @override
  String get verifyCameraUnavailableBody =>
      'Aún puedes escribir el ID del certificado abajo.';

  @override
  String get verifyValidBadge => 'Verificado';

  @override
  String get verifyValidTitle => 'Este certificado es auténtico';

  @override
  String get verifyValidBody => 'Emitido por Jan Cosmic Foundation.';

  @override
  String get verifyRevokedTitle => 'Este certificado ha sido revocado';

  @override
  String get verifyRevokedBody => 'Jan Cosmic Foundation ya no lo respalda.';

  @override
  String get verifyNotFoundTitle => 'No encontramos este certificado';

  @override
  String verifyNotFoundBody(String code) {
    return 'Revisa el ID $code e inténtalo de nuevo.';
  }

  @override
  String get verifyAwardedTo => 'Otorgado a';

  @override
  String get verifyAchievement => 'Logro';

  @override
  String get verifyPrivacyNote =>
      'Una verificación solo muestra el nombre, el logro y la fecha. Un ID que no coincide nunca muestra los datos de nadie.';

  @override
  String get verifyScanAnother => 'Escanear otro código';

  @override
  String get verifyError => 'No pudimos comprobar este certificado';

  @override
  String get courseCertificateReady => 'Tu certificado del curso está listo.';

  @override
  String get courseCertificateRevoked =>
      'Tu certificado de este curso ha sido revocado.';

  @override
  String get regSignInTitle => 'Inicia sesión para ver tus inscripciones';

  @override
  String get regSignInBody =>
      'Aquí aparecen los programas a los que te inscribes, sus tarjetas QR y sus recibos.';

  @override
  String get regSignInAction => 'Iniciar sesión';

  @override
  String get regUpcoming => 'Próximas';

  @override
  String get regPast => 'Pasadas';

  @override
  String regUpcomingCount(int count) {
    return 'Próximas · $count';
  }

  @override
  String regPastCount(int count) {
    return 'Pasadas · $count';
  }

  @override
  String get regUpcomingEmptyTitle => 'Nada próximamente';

  @override
  String get regUpcomingEmptyBody =>
      'Cuando te inscribas en un programa, aparecerá aquí con sus tarjetas QR.';

  @override
  String get regBrowsePrograms => 'Ver programas';

  @override
  String get regPastEmptyTitle => 'No hay inscripciones pasadas';

  @override
  String get regPastEmptyBody =>
      'Aquí se guardarán los programas a los que asististe o que cancelaste.';

  @override
  String get regPaymentNotFinished => 'Pago sin terminar';

  @override
  String regAmountHeldUntil(String amount, String time) {
    return '$amount · reservado hasta el $time';
  }

  @override
  String regHeldUntil(String time) {
    return 'Tus plazas están reservadas hasta el $time. Termina el pago para conservarlas.';
  }

  @override
  String get regFinishPaying => 'Terminar el pago';

  @override
  String get regHoldExpired =>
      'Esta inscripción no se pagó a tiempo y sus plazas se liberaron.';

  @override
  String get regExpiredNote =>
      'Esta inscripción no se pagó en 24 horas, así que sus plazas se liberaron. Vuelve a inscribirte si aún quedan plazas.';

  @override
  String get regPaidButFull =>
      'Recibimos tu pago, pero las plazas ya no estaban libres. Tu centro te contactará para el reembolso.';

  @override
  String get regNextUp => 'Lo siguiente';

  @override
  String regNextUpIn(String when) {
    return 'Lo siguiente · $when';
  }

  @override
  String regStartsIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'en $count días',
      one: 'mañana',
      zero: 'hoy',
    );
    return '$_temp0';
  }

  @override
  String regStartsInBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'En $count días',
      one: 'Mañana',
      zero: 'Hoy',
    );
    return '$_temp0';
  }

  @override
  String get regHappeningNow => 'En curso';

  @override
  String get regEnded => 'Terminado';

  @override
  String regPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '1 persona',
    );
    return '$_temp0';
  }

  @override
  String get regQrCards => 'Tarjetas QR';

  @override
  String get regOpenQrCards => 'Abrir tarjetas QR';

  @override
  String get regDetails => 'Detalles';

  @override
  String get regStatusPending => 'Pago sin terminar';

  @override
  String get regStatusConfirmed => 'Confirmada';

  @override
  String get regStatusConfirmedPaid => 'Confirmada · pagada';

  @override
  String get regStatusCancelled => 'Cancelada';

  @override
  String get regStatusExpired => 'No pagada a tiempo';

  @override
  String get regStatusAttended => 'Asististe';

  @override
  String get regStatusEnded => 'Terminado';

  @override
  String get regDetailTitle => 'Inscripción';

  @override
  String regPeopleTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '1 persona',
    );
    return '$_temp0';
  }

  @override
  String regQrFor(String name) {
    return 'Código QR de registro de $name';
  }

  @override
  String get regAccommodation => 'Alojamiento';

  @override
  String regRooms(int count, String tier) {
    return '$count × $tier';
  }

  @override
  String get regRoomsAssignedAtCheckIn =>
      'Los números de habitación se dan al registrarte en la entrada.';

  @override
  String get regPaymentTitle => 'Pago';

  @override
  String regLineTimes(String label, int count) {
    return '$label × $count';
  }

  @override
  String get regPaid => 'Pagado';

  @override
  String get regTotal => 'Total';

  @override
  String get regPaidWith => 'Pagado con';

  @override
  String get regReceipt => 'Recibo';

  @override
  String get regDirections => 'Cómo llegar';

  @override
  String get regDirectionsFailed => 'No se pudo abrir el mapa.';

  @override
  String get regCancelPlace => 'Cancelar mi plaza';

  @override
  String get regKeepPlace => 'Conservar mi plaza';

  @override
  String get regCancelConfirmTitle => '¿Cancelar tu plaza?';

  @override
  String get regCancelConfirmBody =>
      'Tus plazas se liberarán para otras personas.';

  @override
  String get regCancelConfirmPaid =>
      'Tus plazas se liberarán. Los reembolsos los hace tu centro, no la aplicación.';

  @override
  String get regCancelled => 'Tu inscripción se canceló.';

  @override
  String get regCancelFailed => 'No se pudo cancelar. Inténtalo de nuevo.';

  @override
  String get regCancelContactCentre =>
      'La cancelación gratuita ha terminado. Para cambiar o cancelar, contacta con tu centro.';

  @override
  String regFreeCancellationUntil(String date) {
    return 'Cancelación gratuita hasta el $date. Después, contacta con tu centro.';
  }

  @override
  String regCardOf(int index, int count) {
    return '$index de $count';
  }

  @override
  String get regIdCardEyebrow => 'Tarjeta de identificación del programa';

  @override
  String get regCheckedIn => 'Registrado';

  @override
  String get regCardsFooter =>
      'Brillo aumentado para escanear · Guardadas para usar sin conexión';

  @override
  String get regCardsShowingSaved =>
      'Sin conexión · mostrando tus tarjetas guardadas';

  @override
  String get regCardsOfflineNone =>
      'No tienes conexión y estas tarjetas aún no están guardadas en este teléfono. Ábrelas una vez con conexión para conservarlas.';

  @override
  String get regCardsNotYet =>
      'Las tarjetas QR aparecen cuando se confirma la inscripción.';

  @override
  String get regPaidOn => 'Pagado el';

  @override
  String get regMethod => 'Método';

  @override
  String get regRegistration => 'Inscripción';

  @override
  String get regTotalPaid => 'Total pagado';

  @override
  String get regReceiptFoundation => 'Jan Cosmic Foundation · Accra, Ghana';

  @override
  String get regRefundsByCentre =>
      'Los reembolsos y cambios los gestiona tu centro.';

  @override
  String get regReceiptNone => 'No hay recibo para esta inscripción.';

  @override
  String regReceiptShareText(String number, String program, String amount) {
    return 'Recibo $number · $program · $amount';
  }

  @override
  String regReceiptRegistration(String reference) {
    return 'Inscripción $reference';
  }

  @override
  String get regReceiptShareFailed => 'No se pudo compartir el recibo.';

  @override
  String get regReceiptPdfFailed =>
      'No se pudo obtener el PDF. Inténtalo de nuevo.';

  @override
  String get regMethodCard => 'Tarjeta';

  @override
  String get regMethodMobileMoney => 'Dinero móvil';

  @override
  String get regMethodBank => 'Banco';

  @override
  String get regMethodOther => 'Paystack';

  @override
  String regMethodWithDigits(String method, String digits) {
    return '$method ••• $digits';
  }

  @override
  String get regViewMine => 'Ver mi inscripción';

  @override
  String get regProgramFull => 'Completo';

  @override
  String get regFullError =>
      'Este programa está completo. Las plazas reservadas sin pagar se liberan a las 24 horas, así que vuelve a mirar más tarde.';

  @override
  String get regRoomsSoldOutError =>
      'No quedan suficientes habitaciones de ese tipo para tu grupo. Elige otra opción.';

  @override
  String regTooManyPeople(int count) {
    return 'Como máximo $count personas por inscripción.';
  }

  @override
  String get progSearchTooltip => 'Buscar programas';

  @override
  String get progFinderTooltip => 'Encontrar un programa';

  @override
  String get progTypeRetreat => 'Retiro';

  @override
  String get progTypeCourse => 'Curso';

  @override
  String get progTypeWorkshop => 'Taller';

  @override
  String get progTypeGathering => 'Encuentro';

  @override
  String get progTypeRetreats => 'Retiros';

  @override
  String get progTypeCourses => 'Cursos';

  @override
  String get progTypeWorkshops => 'Talleres';

  @override
  String get progTypeGatherings => 'Encuentros';

  @override
  String get progAll => 'Todos';

  @override
  String get progOnline => 'En línea';

  @override
  String get progAudienceEveryone => 'Abierto a todos';

  @override
  String get progAudienceMembers => 'Miembros';

  @override
  String get progAudienceStudents => 'Estudiantes';

  @override
  String get progStateOpen => 'Abierto';

  @override
  String progStatePlacesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $count plazas',
      one: 'Queda 1 plaza',
    );
    return '$_temp0';
  }

  @override
  String progStateOpensOn(String date) {
    return 'Abre el $date';
  }

  @override
  String get progStateOpeningSoon => 'Abre pronto';

  @override
  String get progStateClosed => 'Cerrado';

  @override
  String get progStateFull => 'Completo';

  @override
  String get progStateRegistered => 'Inscrito';

  @override
  String progHeroOpens(String date) {
    return 'Inscripciones desde el $date';
  }

  @override
  String get progFree => 'Gratis';

  @override
  String progFromPrice(String price) {
    return 'desde $price';
  }

  @override
  String progMyRegsUpcoming(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count próximas',
      one: '1 próxima',
      zero: 'Aún no tienes reservas',
    );
    return '$_temp0';
  }

  @override
  String get progMyRegsGuest => 'Inicia sesión para ver las tuyas';

  @override
  String get progOpenForRegistration => 'Inscripciones abiertas';

  @override
  String get progComingUp => 'Próximamente';

  @override
  String get progSeeAll => 'Ver todo';

  @override
  String get progEmptyTitle => 'Aún no hay programas';

  @override
  String get progEmptyBody =>
      'Los nuevos retiros, cursos y talleres aparecen aquí cuando se abren las inscripciones.';

  @override
  String get progFinderWhat => '1 · ¿Qué buscas?';

  @override
  String get progFinderNotSure => 'Aún no lo sé';

  @override
  String get progFinderWhere => '2 · ¿Dónde?';

  @override
  String get progFinderAnywhere => 'En cualquier lugar';

  @override
  String get progFinderIncludeOnline => 'Incluir programas en línea';

  @override
  String get progFinderWhen => '3 · ¿Cuándo?';

  @override
  String get progWhenAny => 'Cuando sea';

  @override
  String get progWhenThisMonth => 'Este mes';

  @override
  String get progWhenNext3Months => 'Próximos 3 meses';

  @override
  String get progWhenPickDates => 'Elegir fechas';

  @override
  String progShowPrograms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ver $count programas',
      one: 'Ver 1 programa',
      zero: 'Ningún programa',
    );
    return '$_temp0';
  }

  @override
  String get progShowResults => 'Ver programas';

  @override
  String progCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count programas',
      one: '1 programa',
    );
    return '$_temp0';
  }

  @override
  String get progSearchPrompt => 'Busca por nombre, lugar o centro.';

  @override
  String get progSearchEmptyBody =>
      'Prueba con un lugar, un centro o un tipo como retiro.';

  @override
  String get progFiltersTitle => 'Filtros';

  @override
  String progFiltersOn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filtros, $count activos',
      one: 'Filtros, 1 activo',
    );
    return '$_temp0';
  }

  @override
  String get progClearAll => 'Borrar todo';

  @override
  String get progFilterType => 'Tipo';

  @override
  String get progFilterCentre => 'Centro';

  @override
  String get progFilterCost => 'Precio';

  @override
  String get progCostAny => 'Cualquiera';

  @override
  String get progCostPaid => 'De pago';

  @override
  String get progFilterDates => 'Fechas';

  @override
  String get progAnyDates => 'Cualquier fecha';

  @override
  String get progClearDates => 'Borrar fechas';

  @override
  String get progFilterCanJoin => 'Solo los programas a los que puedo unirme';

  @override
  String get progFilterCanJoinNote =>
      'Deja fuera los cerrados y los de otros grupos';

  @override
  String get progAllTitle => 'Todos los programas';

  @override
  String get progOnlineTitle => 'Programas en línea';

  @override
  String get progListEmptyTitle => 'No hay coincidencias';

  @override
  String get progListEmptyBody => 'Prueba con menos filtros u otro tipo.';

  @override
  String get progClearFilters => 'Borrar filtros';

  @override
  String get progShowMore => 'Ver más';

  @override
  String get progFactWhen => 'Cuándo';

  @override
  String get progFactWhere => 'Dónde';

  @override
  String get progFactWho => 'Para quién';

  @override
  String get progFactPlaces => 'Plazas';

  @override
  String get progWhoEveryone => 'Todos';

  @override
  String get progWhoMembers => 'Miembros y estudiantes';

  @override
  String get progWhoStudents => 'Solo estudiantes';

  @override
  String progPlacesOf(int left, int total) {
    return 'Quedan $left de $total';
  }

  @override
  String get progPlacesNoLimit => 'Sin límite';

  @override
  String get progDatesToCome => 'Fechas por confirmar';

  @override
  String get progWhatsIncluded => 'Qué incluye';

  @override
  String get progStayTitle => 'Dónde te alojarás';

  @override
  String progPerPerson(String price) {
    return '$price por persona';
  }

  @override
  String progBedsPerRoom(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count camas por habitación',
      one: '1 cama por habitación',
    );
    return '$_temp0';
  }

  @override
  String get progSoldOut => 'Agotado';

  @override
  String get progCostsTitle => 'Cuánto cuesta';

  @override
  String get progFrom => 'Desde';

  @override
  String get progPrice => 'Precio';

  @override
  String get progRegister => 'Inscribirte';

  @override
  String get progRegisteredView => 'Inscrito — ver';

  @override
  String get progRegistrationClosed => 'Inscripciones cerradas';

  @override
  String get progStudentsOnlyButton => 'Para estudiantes';

  @override
  String get progNotEligibleStudents =>
      'Este programa es para estudiantes. Pregunta en tu centro por el camino de estudiante.';

  @override
  String get progMembersOnlyTitle => 'Para miembros';

  @override
  String get progMembersOnlyBody =>
      'Inicia sesión con tu membresía de JCF para ver este programa e inscribirte.';

  @override
  String get progLoadError => 'No se pudo cargar este programa.';

  @override
  String get progOnlineNote =>
      'En línea. El enlace para unirte aparece aquí cuando tu plaza esté confirmada.';

  @override
  String get progJoinOnline => 'Unirte en línea';

  @override
  String wizStepOf(int step, int total) {
    return 'Paso $step de $total';
  }

  @override
  String wizStepSemantics(int step, int total, String title) {
    return 'Paso $step de $total: $title';
  }

  @override
  String get wizStepDetails => 'Tus datos';

  @override
  String get wizStepPeople => '¿Quién asiste?';

  @override
  String get wizStepStay => '¿Dónde te alojarás?';

  @override
  String get wizStepReview => 'Revisar y pagar';

  @override
  String get wizStepReviewFree => 'Revisar e inscribirte';

  @override
  String get wizShortDetails => 'Datos';

  @override
  String get wizShortPeople => 'Personas';

  @override
  String get wizShortStay => 'Estancia';

  @override
  String get wizShortReview => 'Revisión';

  @override
  String get wizContinue => 'Continuar';

  @override
  String get wizChooseRooms => 'Elegir habitaciones';

  @override
  String get wizReviewButton => 'Revisar';

  @override
  String get wizContinueToPayment => 'Continuar al pago';

  @override
  String get wizRegisterFree => 'Inscribirme';

  @override
  String get wizFromRecord => 'De tu ficha de JCF';

  @override
  String wizOptionalLabel(String label) {
    return '$label (opcional)';
  }

  @override
  String get wizYes => 'Sí';

  @override
  String get wizNo => 'No';

  @override
  String get wizErrorRequired => 'Responde a esta pregunta.';

  @override
  String get wizErrorEmail => 'Escribe un correo electrónico válido.';

  @override
  String get wizErrorPhone => 'Escribe un número de teléfono válido.';

  @override
  String get wizErrorNumber => 'Escribe un número.';

  @override
  String get wizErrorChoice => 'Elige una de las opciones.';

  @override
  String get wizFixErrors => 'Revisa algunas respuestas.';

  @override
  String get wizNoQuestions => 'Este programa no tiene preguntas adicionales.';

  @override
  String get wizJustMe => 'Solo yo';

  @override
  String get wizMeAndOthers => 'Yo y otras personas';

  @override
  String get wizMeAndOthersHint => 'Familia o amigos. Tú pagas por todos.';

  @override
  String wizPlacesLeft(int count) {
    return 'Plazas libres: $count.';
  }

  @override
  String get wizHeldNote =>
      'Tus plazas quedan reservadas 24 horas en cuanto continúas al pago.';

  @override
  String get wizGroupIntro =>
      'Añade los datos de cada persona. Tú guardas las tarjetas QR de todos en la app.';

  @override
  String wizMaxPeople(int count) {
    return 'Hasta $count personas por inscripción.';
  }

  @override
  String get wizAddPerson => 'Añadir otra persona';

  @override
  String get wizYou => 'Tú';

  @override
  String wizPersonN(int number) {
    return 'Persona $number';
  }

  @override
  String get wizNeedsDetails => 'Faltan datos';

  @override
  String get wizComplete => 'Completo';

  @override
  String wizEditPerson(String name) {
    return 'Editar a $name';
  }

  @override
  String wizRemovePerson(String name) {
    return 'Quitar a $name';
  }

  @override
  String wizPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '1 persona',
    );
    return '$_temp0';
  }

  @override
  String get wizOptionsTitle => 'Opciones';

  @override
  String get wizIncludedForEveryone => 'Incluido para todos';

  @override
  String get wizOptionsHint => 'Elige los extras de cada persona.';

  @override
  String wizPerPersonPrice(String amount) {
    return '+ $amount por persona';
  }

  @override
  String wizFlatPrice(String amount) {
    return '+ $amount';
  }

  @override
  String wizOptionFor(String option, String name) {
    return '$option para $name';
  }

  @override
  String get wizMissingNames => 'Añade un nombre para cada persona del grupo.';

  @override
  String get wizSamePrice =>
      'Todos pagan el mismo precio salvo que el programa indique otra cosa.';

  @override
  String get wizAgeAdult => 'Adulto';

  @override
  String get wizAgeTeen => '13–17 años';

  @override
  String get wizAgeChild => 'Menos de 13 años';

  @override
  String get wizSheetAdd => 'Añadir una persona';

  @override
  String get wizFullName => 'Nombre completo';

  @override
  String get wizAgeGroup => 'Grupo de edad';

  @override
  String get wizRelationship => 'Relación contigo';

  @override
  String get wizRelationshipHint => 'Por ejemplo, hija o amigo';

  @override
  String get wizPhoneOptional => 'Teléfono (opcional)';

  @override
  String get wizEmailOptional => 'Correo electrónico (opcional)';

  @override
  String get wizSameAnswers => 'Las mismas respuestas que yo';

  @override
  String get wizSavePerson => 'Guardar persona';

  @override
  String get wizEnterName => 'Escribe un nombre.';

  @override
  String wizRoomsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count habitaciones',
      one: '1 habitación',
    );
    return '$_temp0';
  }

  @override
  String wizRoomsForGroup(String people, String rooms) {
    return '$people → $rooms';
  }

  @override
  String wizRoomsForGroupSemantics(String people, String rooms) {
    return '$people necesitan $rooms';
  }

  @override
  String wizRoomsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $count habitaciones',
      one: 'Queda 1 habitación',
    );
    return '$_temp0';
  }

  @override
  String get wizAvailable => 'Disponible';

  @override
  String get wizFullyBooked => 'Completo';

  @override
  String get wizNotEnoughRooms =>
      'No quedan habitaciones suficientes para tu grupo';

  @override
  String get wizPlacementNote =>
      'Las habitaciones se cuentan para tu grupo. El equipo asigna las habitaciones al llegar, juntos si es posible.';

  @override
  String get wizJoinWaitlist => 'Avisarme si se libera una';

  @override
  String get wizLeaveWaitlist => 'Salir de la lista de espera';

  @override
  String get wizOnWaitlist =>
      'Estás en la lista de espera. Te avisaremos si se libera una habitación.';

  @override
  String get wizWaitlistNote =>
      'Las habitaciones se liberan cuando alguien cancela o un pago no se completa en 24 horas.';

  @override
  String get wizWaitlistFailed =>
      'No se pudo actualizar la lista de espera. Inténtalo de nuevo.';

  @override
  String get wizChooseRoom => 'Elige dónde te alojarás para continuar.';

  @override
  String get wizAllSoldOut =>
      'Todos los tipos de habitación están completos. Únete a una lista de espera y te avisaremos.';

  @override
  String get wizTotal => 'Total';

  @override
  String get wizTotalTapForDetails => 'Total · toca para ver el detalle';

  @override
  String get wizShowBreakdown => 'Mostrar el desglose';

  @override
  String get wizCostSummary => 'Resumen de costes';

  @override
  String get wizLive => 'En vivo';

  @override
  String wizUnitTimes(String unit, String count) {
    return '$unit × $count';
  }

  @override
  String wizRoomLineMeta(String unit, String people, String rooms) {
    return '$unit × $people · $rooms';
  }

  @override
  String get wizOncePerRegistration => 'Una vez por inscripción';

  @override
  String wizCalculatedNote(String currency) {
    return 'Calculado por JCF con tus elecciones. Se paga en $currency.';
  }

  @override
  String get wizDone => 'Listo';

  @override
  String get wizQuoteError =>
      'No se pudo actualizar el total. Se vuelve a comprobar antes de pagar.';

  @override
  String get wizCalculating => 'Calculando…';

  @override
  String get wizReviewProgramme => 'Programa';

  @override
  String get wizReviewStay => 'Habitación y opciones';

  @override
  String get wizEdit => 'Editar';

  @override
  String wizEditSection(String section) {
    return 'Editar: $section';
  }

  @override
  String get wizNoRoom => 'Sin alojamiento';

  @override
  String get wizNoOptions => 'Sin extras';

  @override
  String wizAnswersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count respuestas',
      one: '1 respuesta',
      zero: 'Sin respuestas',
    );
    return '$_temp0';
  }

  @override
  String get wizAgreeGuidelines => 'Acepto las normas del programa';

  @override
  String get wizAgreePolicy => 'Acepto la política de cancelación';

  @override
  String get wizReadGuidelines => 'Leer las normas';

  @override
  String get wizReadPolicy => 'Leer la política de cancelación';

  @override
  String get wizGuidelinesTitle => 'Normas del programa';

  @override
  String get wizPolicyTitle => 'Política de cancelación';

  @override
  String wizPolicyDefaultUntil(String date) {
    return 'Puedes cancelar en la app hasta el $date. Después, contacta con tu centro para cambiar o cancelar. Los reembolsos los gestiona tu centro.';
  }

  @override
  String get wizPolicyDefault =>
      'Después de pagar, contacta con tu centro para cambiar o cancelar. Los reembolsos los gestiona tu centro.';

  @override
  String get wizConsentRequired => 'Marca las dos casillas para continuar.';

  @override
  String get wizClosedError =>
      'Las inscripciones para este programa están cerradas.';

  @override
  String get wizNotOpenError => 'Las inscripciones aún no están abiertas.';

  @override
  String get wizOptionsError =>
      'Un extra que elegiste ya no se ofrece. Revisa las opciones.';

  @override
  String get wizGenericError =>
      'No se pudo completar la inscripción. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get wizBackToProgramme => 'Volver al programa';

  @override
  String get progScheduleTitle => 'Horario';

  @override
  String get progScheduleSeeAll => 'Ver el horario completo';

  @override
  String get progScheduleEmpty => 'El horario se compartirá pronto.';

  @override
  String get progScheduleError => 'No se pudo cargar el horario.';

  @override
  String progScheduleWith(String name) {
    return 'Con $name';
  }

  @override
  String progScheduleTimeRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get payMethodTitle => '¿Cómo quieres pagar?';

  @override
  String get payAmountDue => 'Importe a pagar';

  @override
  String get payMobileMoney => 'Dinero móvil';

  @override
  String get payMobileMoneyNetworks =>
      'MTN MoMo, Telecel Cash, AirtelTigo Money';

  @override
  String get payCard => 'Tarjeta';

  @override
  String get payCardBrands => 'Visa, Mastercard, Verve';

  @override
  String get paySecuredByPaystack =>
      'Pago seguro con Paystack. JCF nunca ve tu tarjeta ni tu PIN.';

  @override
  String get payContinueToCheckout => 'Continuar al pago seguro';

  @override
  String get payStartFailed =>
      'No pudimos abrir el pago. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get payCheckoutTitle => 'Pago seguro';

  @override
  String get payCheckoutClose => 'Cerrar el pago';

  @override
  String get payCheckoutLoading => 'Cargando el pago';

  @override
  String get payClose => 'Cerrar';

  @override
  String get payProcessingTitle => 'Confirmando tu pago';

  @override
  String get payStepApprovedPhone => 'Aprobado en tu teléfono';

  @override
  String get payStepSubmitted => 'Pago enviado';

  @override
  String get payStepChecking => 'Comprobando con Paystack';

  @override
  String payStepReservingPlaces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Reservando tus $count plazas',
      one: 'Reservando tu plaza',
    );
    return '$_temp0';
  }

  @override
  String payStepReservingRooms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Reservando tus $count habitaciones',
      one: 'Reservando tu habitación',
    );
    return '$_temp0';
  }

  @override
  String payStepDoneLabel(String step) {
    return '$step, hecho';
  }

  @override
  String payStepActiveLabel(String step) {
    return '$step, en curso';
  }

  @override
  String payStepWaitingLabel(String step) {
    return '$step, en espera';
  }

  @override
  String get paySafeToClose =>
      'Puedes cerrar la app. Confirmaremos tu pago y te avisaremos.';

  @override
  String get payPendingTitle => 'Aún no hemos confirmado tu pago';

  @override
  String get payPendingBody =>
      'Si lo completaste en Paystack, no se pierde nada. Lo confirmaremos automáticamente y te avisaremos.';

  @override
  String get payCheckAgain => 'Comprobar de nuevo';

  @override
  String get payDone => 'Listo';

  @override
  String get payReference => 'Referencia';

  @override
  String get payAmount => 'Importe';

  @override
  String get paySuccessTitle => 'Pago recibido';

  @override
  String paySuccessBody(String amount) {
    return 'Hemos recibido $amount. Gracias.';
  }

  @override
  String get payReceiptNumber => 'Número de recibo';

  @override
  String get payPaystackReference => 'Ref. de Paystack';

  @override
  String get payViewReceipt => 'Ver el recibo';

  @override
  String get payFailedTitle => 'El pago no se completó';

  @override
  String get payFailedCard =>
      'Paystack informa de que el pago con tarjeta fue rechazado.';

  @override
  String get payFailedMobileMoney =>
      'Paystack informa de que la solicitud de dinero móvil fue rechazada o caducó.';

  @override
  String get payFailedGeneric => 'Paystack no pudo completar el pago.';

  @override
  String payGatewaySaid(String message) {
    return 'Paystack dice: $message';
  }

  @override
  String get payNoMoneyTaken => 'No se ha cobrado nada.';

  @override
  String get payMaybeReversed =>
      'Si salió dinero de tu cuenta o monedero, normalmente se devuelve en 24 horas.';

  @override
  String get payTryAgain => 'Intentar de nuevo';

  @override
  String get payUseAnotherMethod => 'Usar otro método';

  @override
  String get payNotCompletedTitle => 'Pago no completado';

  @override
  String get payNotCompletedBody =>
      'Cerraste el pago antes de que terminara. No se ha confirmado nada.';

  @override
  String get payExpiredTitle => 'Se acabó el plazo para pagar';

  @override
  String get payPaidIssueTitle => 'Pago recibido, pero no quedan plazas';

  @override
  String regYoureRegistered(String program) {
    return 'Estás inscrito en $program';
  }

  @override
  String get regBeforeYouGo => 'Antes de ir';

  @override
  String get regAddToCalendar => 'Añadir al calendario';

  @override
  String get regCalendarFailed => 'No se pudo abrir tu calendario.';

  @override
  String get regRegistrationDetails => 'Detalles de la inscripción';

  @override
  String get regNotConfirmedYet => 'Esta inscripción aún no está confirmada.';

  @override
  String get eventsCategoryCentre => 'Centro';

  @override
  String get eventsCategoryOnline => 'En línea';

  @override
  String get eventsCategoryProgramme => 'Programa';

  @override
  String get eventsCategorySpecialDay => 'Día especial';

  @override
  String get eventsCategoryCentreLong => 'Encuentro en el centro';

  @override
  String get eventsCategoryOnlineLong => 'Sesión en línea';

  @override
  String get eventsLegendLabel => 'Leyenda de colores';

  @override
  String eventsDayCentre(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count encuentros en el centro',
      one: '1 encuentro en el centro',
    );
    return '$_temp0';
  }

  @override
  String eventsDayOnline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sesiones en línea',
      one: '1 sesión en línea',
    );
    return '$_temp0';
  }

  @override
  String eventsDayProgramme(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count programas',
      one: '1 programa',
    );
    return '$_temp0';
  }

  @override
  String eventsDaySpecial(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días especiales',
      one: '1 día especial',
    );
    return '$_temp0';
  }

  @override
  String eventsDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eventos',
      one: '1 evento',
    );
    return '$_temp0';
  }

  @override
  String get eventsDayNothing => 'Nada programado';

  @override
  String get eventsChipMyCentre => 'Mi centro';

  @override
  String get eventsChipProgrammes => 'Programas';

  @override
  String get eventsChipSpecialDays => 'Días especiales';

  @override
  String get eventsNoCentreTitle => 'Aún no hay un centro vinculado';

  @override
  String get eventsNoCentreBody =>
      'Tu cuenta aún no está vinculada a un centro. Tu centro puede añadirte; mientras tanto, mira todos los eventos.';

  @override
  String eventsRecurringWeekly(String weekday) {
    return 'Cada $weekday';
  }

  @override
  String eventsRecurringWeeklyAt(String weekday, String time) {
    return 'Cada $weekday · $time';
  }

  @override
  String eventsRecurringYearly(String date) {
    return 'Cada año el $date';
  }

  @override
  String eventsRecurringUntil(String rule, String date) {
    return '$rule, hasta el $date';
  }

  @override
  String get eventsSeeSpecialDays => 'Ver todos los días especiales';

  @override
  String get eventDetailDirections => 'Cómo llegar';

  @override
  String get eventDetailMap => 'Mapa';

  @override
  String get eventDetailAlsoOnline => 'también en línea';

  @override
  String get eventDetailJoinOnline => 'Unirte en línea';

  @override
  String get eventDetailJoinReady => 'Enlace para unirte disponible';

  @override
  String get eventDetailJoinRegister => 'Inscríbete para recibir el enlace';

  @override
  String get eventDetailJoinSignIn => 'Inicia sesión para recibir el enlace';

  @override
  String get eventDetailJoinLater =>
      'El enlace aparecerá aquí antes de empezar';

  @override
  String get eventDetailLeader => 'Responsable';

  @override
  String eventDetailMoreAtCentre(String centre) {
    return 'Más eventos en $centre';
  }

  @override
  String get eventDetailRemindMe => 'Recuérdamelo';

  @override
  String get eventDetailReminderOn => 'Recordatorio activado';

  @override
  String get eventDetailNotFound => 'Este evento no está disponible';

  @override
  String get eventAddToCalendar => 'Añadir al calendario';

  @override
  String get eventReminderTitle => 'Recuérdamelo';

  @override
  String get eventReminderAtStart => 'Cuando empiece';

  @override
  String get eventReminder15 => '15 minutos antes';

  @override
  String get eventReminder1h => '1 hora antes';

  @override
  String get eventReminder1d => '1 día antes';

  @override
  String eventReminderOnTheDay(String time) {
    return 'Ese día a las $time';
  }

  @override
  String eventReminderDayBefore(String time) {
    return 'El día anterior a las $time';
  }

  @override
  String get eventReminderNote =>
      'Se envía como notificación a este teléfono. Puedes elegir más de uno.';

  @override
  String get eventReminderSave => 'Guardar recordatorios';

  @override
  String get eventReminderTurnOff =>
      'Desactivar los recordatorios de este evento';

  @override
  String get eventReminderPast => 'Ya pasó';

  @override
  String eventReminderSavedSnack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recordatorios guardados',
      one: 'Recordatorio guardado',
    );
    return '$_temp0';
  }

  @override
  String get eventReminderOffSnack => 'Recordatorios desactivados';

  @override
  String get eventReminderFull =>
      'Este teléfono ya tiene el máximo de recordatorios. Desactiva algunos primero.';

  @override
  String get eventReminderNeedsPermission =>
      'Los recordatorios están guardados, pero las notificaciones de JCF están desactivadas.';

  @override
  String get eventReminderOpenSettings => 'Abrir ajustes';

  @override
  String get eventReminderChannel => 'Recordatorios de eventos';

  @override
  String get eventReminderBodyNow => 'Empieza ahora';

  @override
  String get eventReminderBody15 => 'Empieza en 15 minutos';

  @override
  String get eventReminderBody1h => 'Empieza en 1 hora';

  @override
  String eventReminderBodyTomorrowAt(String time) {
    return 'Mañana a las $time';
  }

  @override
  String get eventReminderBodyToday => 'Hoy';

  @override
  String get eventReminderBodyTomorrow => 'Mañana';

  @override
  String get eventCalendarTitle => 'Añadir a tu calendario';

  @override
  String get eventCalendarAlert => 'Aviso';

  @override
  String get eventCalendarAlertNone => 'Ninguno';

  @override
  String get eventCalendarNote =>
      'Tu teléfono pide acceso al calendario la primera vez. Las indicaciones y el enlace del evento se añaden a las notas.';

  @override
  String eventCalendarNotesDirections(String url) {
    return 'Cómo llegar: $url';
  }

  @override
  String eventCalendarNotesJoin(String url) {
    return 'Unirte en línea: $url';
  }

  @override
  String centreEventsLeader(String name) {
    return 'Responsable: $name';
  }

  @override
  String get centreEventsEveryWeek => 'Cada semana';

  @override
  String get centreEventsComingUp => 'Próximamente';

  @override
  String get centreEventsOpenToAll => 'Abierto a todos';

  @override
  String get centreEventsEmpty => 'Aún no hay eventos en este centro';

  @override
  String get centreEventsEmptyBody =>
      'Cuando el centro programe algo, aparecerá aquí.';

  @override
  String get specialDaysTitle => 'Días especiales';

  @override
  String specialDaysNextIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Próximo · en $days días',
      one: 'Próximo · mañana',
      zero: 'Próximo · hoy',
    );
    return '$_temp0';
  }

  @override
  String get specialDaysFooter =>
      'La fundación fija los días especiales y aparecen en el calendario de todos.';

  @override
  String get specialDaysEmpty => 'No hay días especiales próximos';

  @override
  String get specialDaysEmptyBody =>
      'La fundación añade aquí las celebraciones a lo largo del año.';

  @override
  String get specialDaysReminderOnSnack => 'Te lo recordaremos ese día.';

  @override
  String get liveQuickAction => 'Directos y repeticiones';

  @override
  String get liveHubTitle => 'Directo';

  @override
  String get liveUpNext => 'A continuación';

  @override
  String get liveRecentReplays => 'Repeticiones recientes';

  @override
  String get liveLibraryLink => 'Biblioteca';

  @override
  String liveStartedAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'empezó hace $count min',
      one: 'empezó hace 1 min',
      zero: 'acaba de empezar',
    );
    return '$_temp0';
  }

  @override
  String get liveNothingOnNow => 'No hay nada en directo ahora';

  @override
  String get liveNothingOnBody =>
      'Los próximos directos están abajo. Activa un recordatorio para no perderte ninguno.';

  @override
  String get liveNoUpcoming => 'Aún no hay directos programados.';

  @override
  String get liveNoReplays =>
      'Las repeticiones aparecen aquí después de un directo.';

  @override
  String get liveLoadError =>
      'No se pudo cargar. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get liveUpcomingTitle => 'Próximos directos';

  @override
  String get liveFilterAll => 'Todo';

  @override
  String get liveToday => 'Hoy';

  @override
  String liveDayToday(String date) {
    return 'Hoy · $date';
  }

  @override
  String liveDayTomorrow(String date) {
    return 'Mañana · $date';
  }

  @override
  String get liveAccessEveryone => 'Todos';

  @override
  String get liveAccessMembers => 'Miembros';

  @override
  String get liveAccessStudents => 'Estudiantes';

  @override
  String liveMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min',
      one: '1 min',
    );
    return '$_temp0';
  }

  @override
  String liveHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get liveReminderTitle => 'Te lo recordaremos';

  @override
  String liveReminderBody(String title, String when, String times) {
    return '$title empieza $when. Recibirás una notificación a las $times.';
  }

  @override
  String liveReminderStarts(String title, String when) {
    return '$title empieza $when.';
  }

  @override
  String liveReminderWhenToday(String time) {
    return 'hoy a las $time';
  }

  @override
  String liveReminderWhenTomorrow(String time) {
    return 'mañana a las $time';
  }

  @override
  String liveReminderWhenOn(String date, String time) {
    return 'el $date a las $time';
  }

  @override
  String get liveReminderAtStart => 'Al empezar';

  @override
  String get liveReminder15 => '15 min antes';

  @override
  String get liveReminder1h => '1 hora antes';

  @override
  String get liveReminderAddToCalendar => 'Añadir también a mi calendario';

  @override
  String get liveReminderTurnOff => 'Desactivar este recordatorio';

  @override
  String get liveChatHost => 'Anfitrión';

  @override
  String liveChatSlowModeBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Modo lento activado: un mensaje cada $count segundos.',
      one: 'Modo lento activado: un mensaje por segundo.',
    );
    return '$_temp0';
  }

  @override
  String liveChatSendIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enviar en $count segundos',
      one: 'Enviar en 1 segundo',
    );
    return '$_temp0';
  }

  @override
  String get liveChatCopy => 'Copiar texto';

  @override
  String get liveChatCopied => 'Mensaje copiado';

  @override
  String liveChatHideFrom(String name) {
    return 'Ocultar mensajes de $name';
  }

  @override
  String get liveGiveSheetLabel => 'Dar durante la sesión';

  @override
  String liveGiveDuring(String title) {
    return 'Donación durante $title';
  }

  @override
  String get liveGiveGeneral => 'Apoya la labor de la JCF';

  @override
  String liveGiveRaised(String raised, String goal) {
    return '$raised recaudados de $goal';
  }

  @override
  String liveGiveSessionGifts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count donaciones durante esta sesión',
      one: '1 donación durante esta sesión',
    );
    return '$_temp0';
  }

  @override
  String get liveGiveOther => 'Otro';

  @override
  String liveGiveOtherLabel(String currency) {
    return 'Importe en $currency';
  }

  @override
  String liveGiveAmountError(String min, String max) {
    return 'Introduce un importe entre $min y $max.';
  }

  @override
  String get liveGiveEmail => 'Correo para tu recibo';

  @override
  String get liveGiveEmailError => 'Introduce un correo válido.';

  @override
  String get liveGiveAnonymous => 'Donar de forma anónima';

  @override
  String get liveGiveChooseAmount => 'Elige un importe';

  @override
  String liveGiveButton(String amount) {
    return 'Dar $amount';
  }

  @override
  String get liveGiveSecure =>
      'Pago seguro con Paystack. El directo sigue reproduciéndose.';

  @override
  String get liveGiveStepRecording => 'Registrando tu donación';

  @override
  String get liveGiveClosed =>
      'Las donaciones están cerradas para este directo. No se cobró nada.';

  @override
  String get liveGiveBackToStream => 'Volver al directo';

  @override
  String liveGiveTo(String cause) {
    return 'Dar a $cause';
  }

  @override
  String get liveSessionEnded => 'Sesión terminada';

  @override
  String get liveThanksForJoining => 'Gracias por acompañarnos';

  @override
  String get liveStatWatched => 'Has visto';

  @override
  String get liveStatJoined => 'En directo';

  @override
  String get liveStatGiven => 'Donado';

  @override
  String get liveReplayPreparing => 'La repetición se está preparando';

  @override
  String get liveReplayPreparingBody =>
      'Suele estar lista en menos de una hora';

  @override
  String get liveCheckAgain => 'Comprobar de nuevo';

  @override
  String get liveNoReplayYet => 'Aún no hay repetición';

  @override
  String get liveNoReplayYetBody =>
      'Si se publica una repetición, aparecerá en la biblioteca.';

  @override
  String get liveReplayLibrary => 'Biblioteca de repeticiones';

  @override
  String get liveNextLive => 'Próximo directo';

  @override
  String get liveOpensBySelf =>
      'El directo se abre aquí solo, no hace falta actualizar.';

  @override
  String get liveWhileYouWait => 'Mientras esperas';

  @override
  String get liveTipHeadphones =>
      'Los auriculares te ayudan a oír con claridad';

  @override
  String get liveTipQuiet => 'Busca un lugar tranquilo para sentarte';

  @override
  String get liveTipChat => 'El chat ya está abierto, saluda';

  @override
  String get liveOpenChat => 'Abrir el chat';

  @override
  String get liveReplaysTitle => 'Repeticiones';

  @override
  String get liveLoadMore => 'Cargar más';

  @override
  String get liveLocked => 'Bloqueado';

  @override
  String get liveWatched => 'Visto';

  @override
  String get liveResumeReplay => 'Reanudar la repetición';

  @override
  String get livePlayReplay => 'Ver la repetición';

  @override
  String liveStoppedAt(String time) {
    return 'Te quedaste en $time';
  }

  @override
  String get liveReplayNotReady => 'Esta repetición aún no está lista.';

  @override
  String get liveOpenStream => 'Abrir el directo';

  @override
  String get liveAboutSession => 'Sobre esta sesión';

  @override
  String get liveChatReplayToggle => 'Mostrar el chat tal como ocurrió';

  @override
  String get liveTabChatReplay => 'Chat';

  @override
  String get liveTabNotes => 'Notas';

  @override
  String get liveNoChapters => 'Esta repetición no tiene capítulos.';

  @override
  String get liveNoNotes => 'No hay notas de esta sesión.';

  @override
  String get livePrevChapter => 'Capítulo anterior';

  @override
  String get liveNextChapter => 'Capítulo siguiente';

  @override
  String get liveChatReplayOff => 'El chat está desactivado.';

  @override
  String get liveChatReplayEmpty =>
      'Los mensajes del chat aparecen aquí a medida que avanza la repetición.';

  @override
  String get liveRestrictedStudentsBody =>
      'Forma parte del camino de estudiantes, así que solo está abierta a estudiantes inscritos. Su repetición también.';

  @override
  String get liveRestrictedMembersBody =>
      'Está abierta a miembros y estudiantes de la JCF. Su repetición también.';

  @override
  String get liveRestrictedSignInNote =>
      '¿Ya eres miembro o estudiante? Inicia sesión y se abrirá para ti.';

  @override
  String get liveRestrictedOpenNow => 'Abierto para ti ahora';

  @override
  String liveRestrictedOpenNowBody(String title) {
    return '$title está en directo y abierto para ti.';
  }

  @override
  String liveRestrictedWatch(String title) {
    return 'Ver $title';
  }

  @override
  String get liveRestrictedAboutPath => 'Sobre el camino de estudiantes';

  @override
  String get liveBackToLive => 'Volver a Directo';

  @override
  String get qaSessionsTitle => 'Sesiones en línea';

  @override
  String get qaSessionsHubSubtitle =>
      'Preguntas y respuestas, reuniones de miembros y círculos de estudio';

  @override
  String get qaOpenSessionPage => 'Preguntas, asistencia y confirmación';

  @override
  String get qaUpcoming => 'Próximas';

  @override
  String get qaPast => 'Pasadas';

  @override
  String get qaFilterAll => 'Todas';

  @override
  String get qaFilterQa => 'Preguntas';

  @override
  String get qaFilterMeetings => 'Reuniones';

  @override
  String get qaFilterStudyCircles => 'Círculos de estudio';

  @override
  String get qaTypeQa => 'Preguntas en línea';

  @override
  String get qaTypeMeeting => 'Reunión';

  @override
  String get qaTypeStudyCircle => 'Círculo de estudio';

  @override
  String get qaAudienceEveryone => 'Todos';

  @override
  String get qaAudienceMembers => 'Miembros';

  @override
  String get qaAudienceStudents => 'Estudiantes';

  @override
  String get qaCancelled => 'Cancelada';

  @override
  String get qaLoadError =>
      'No pudimos cargar esto. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get qaNoUpcoming => 'No hay sesiones en línea próximas';

  @override
  String get qaNoPast => 'Todavía no hay sesiones pasadas';

  @override
  String get qaQuestionsOpenNow => 'Preguntas abiertas';

  @override
  String get qaInTheApp => 'en la app';

  @override
  String qaQuestionsSoFar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count preguntas hasta ahora',
      one: '1 pregunta hasta ahora',
    );
    return '$_temp0';
  }

  @override
  String get qaAskAQuestion => 'Haz una pregunta';

  @override
  String get qaRsvpGoingBadge => 'Asistiré';

  @override
  String get qaRsvpMaybeBadge => 'Quizás';

  @override
  String get qaRsvpNotGoingBadge => 'No podré';

  @override
  String qaMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min',
      one: '1 min',
    );
    return '$_temp0';
  }

  @override
  String qaHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count h',
      one: '1 h',
    );
    return '$_temp0';
  }

  @override
  String get qaSessionTitle => 'Sesión';

  @override
  String get qaSessionNotFound => 'Esta sesión no está disponible';

  @override
  String get qaWhereInApp =>
      'JCF Live, dentro de la app · no necesitas otra app';

  @override
  String qaWhereOutside(String platform) {
    return 'En $platform, fuera de la app';
  }

  @override
  String get qaWhereOutsideGeneric => 'En línea, fuera de la app';

  @override
  String qaHostedBy(String name) {
    return 'Con $name';
  }

  @override
  String qaHostedByRole(String name, String role) {
    return 'Con $name · $role';
  }

  @override
  String get qaJoinNow => 'Unirme ahora';

  @override
  String get qaIllAttend => 'Asistiré';

  @override
  String get qaSignInToTakePart =>
      'Inicia sesión para confirmar y hacer preguntas';

  @override
  String get qaCalendarFailed => 'No se pudo abrir tu calendario';

  @override
  String get qaWatchRecording => 'Ver la grabación';

  @override
  String get qaJoinOpenNow => 'Ya puedes unirte.';

  @override
  String qaJoinOpensAt(String time) {
    return 'Podrás unirte a las $time, 15 minutos antes del inicio.';
  }

  @override
  String get qaRemindersTitle => 'Recordatorios';

  @override
  String get qaRemindersOn => 'Activados para esta sesión';

  @override
  String get qaRemindersOff => 'Desactivados';

  @override
  String get qaAddToCalendar => 'Añadir a mi calendario';

  @override
  String get qaQuestionsAreOpen => 'Las preguntas están abiertas';

  @override
  String get qaQuestionsClosed => 'Preguntas';

  @override
  String qaAskedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enviadas',
      one: '1 enviada',
    );
    return '$_temp0';
  }

  @override
  String qaMostUpvoted(String question) {
    return 'La más votada: «$question»';
  }

  @override
  String get qaSeeQuestions => 'Ver preguntas y votar';

  @override
  String get qaDidYouAttend => '¿Asististe?';

  @override
  String get qaDidYouAttendBody =>
      'Cuéntanos para que cuente en tu participación.';

  @override
  String get qaConfirmAttendance => 'Responder';

  @override
  String get qaRsvpTitle => '¿Asistirás?';

  @override
  String get qaRsvpYes => 'Sí, estaré';

  @override
  String get qaRsvpMaybe => 'Quizás';

  @override
  String get qaRsvpNo => 'No podré ir';

  @override
  String get qaRsvpRemind => 'Recuérdamelo 15 minutos antes';

  @override
  String get qaRsvpCalendar => 'Añadir a mi calendario';

  @override
  String get qaRsvpNote =>
      'Esto ayuda a los anfitriones a organizarse. No se reserva plaza y puedes cambiar tu respuesta cuando quieras.';

  @override
  String get qaSave => 'Guardar';

  @override
  String get qaRsvpSaved => 'Tu respuesta se guardó';

  @override
  String get qaAskTitle => 'Haz una pregunta';

  @override
  String get qaEditTitle => 'Edita tu pregunta';

  @override
  String get qaClose => 'Cerrar';

  @override
  String get qaSignInToAsk => 'Inicia sesión para hacer una pregunta';

  @override
  String get qaYourQuestion => 'Tu pregunta';

  @override
  String get qaYourQuestionHint => '¿Qué te gustaría preguntar?';

  @override
  String qaCharacterCount(int count, int max) {
    return '$count / $max';
  }

  @override
  String get qaTopic => 'Tema';

  @override
  String get qaTopicMeditation => 'Meditación';

  @override
  String get qaTopicDailyLife => 'Vida diaria';

  @override
  String get qaTopicPath => 'El camino';

  @override
  String get qaTopicOther => 'Otro';

  @override
  String get qaAskAnonymously => 'Preguntar de forma anónima';

  @override
  String get qaAskAnonymouslyBody =>
      'Los demás no verán tu nombre. Los anfitriones sí.';

  @override
  String get qaReviewNote =>
      'El equipo revisa las preguntas antes de que aparezcan. Las preguntas muy parecidas pueden unirse para que más personas reciban respuesta.';

  @override
  String get qaSendQuestion => 'Enviar pregunta';

  @override
  String get qaSaveChanges => 'Guardar cambios';

  @override
  String get qaQuestionEmpty => 'Escribe primero tu pregunta';

  @override
  String get qaQuestionSent =>
      'Pregunta enviada. El equipo la revisará pronto.';

  @override
  String get qaQuestionUpdated => 'Tu pregunta se actualizó';

  @override
  String get qaQuestionRejected =>
      'No se pudo enviar esta pregunta. Puede que sea demasiado larga o que ya la hayas hecho.';

  @override
  String get qaQuestionTooMany =>
      'Espera a que se revisen tus otras preguntas.';

  @override
  String get qaQuestionsTitle => 'Preguntas';

  @override
  String get qaQuestionsTab => 'Preguntas';

  @override
  String get qaSortTop => 'Más votadas';

  @override
  String get qaSortNew => 'Nuevas';

  @override
  String qaSortAnswered(int count) {
    return 'Respondidas ($count)';
  }

  @override
  String get qaAsk => 'Preguntar';

  @override
  String get qaNoQuestions => 'Todavía no hay preguntas';

  @override
  String get qaNoQuestionsBody => 'Sé la primera persona en preguntar.';

  @override
  String get qaNoAnswered => 'Todavía no hay preguntas respondidas';

  @override
  String get qaAnsweringNow => 'Respondiendo ahora';

  @override
  String get qaYours => 'Tuya';

  @override
  String get qaAskerYou => 'Tú';

  @override
  String get qaAskerAnonymous => 'Anónimo';

  @override
  String qaUpvote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Votar, $count votos',
      one: 'Votar, 1 voto',
    );
    return '$_temp0';
  }

  @override
  String qaRemoveUpvote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quitar voto, $count votos',
      one: 'Quitar voto, 1 voto',
    );
    return '$_temp0';
  }

  @override
  String qaUpvoteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count votos',
      one: '1 voto',
    );
    return '$_temp0';
  }

  @override
  String get qaSignInToVote => 'Inicia sesión para votar preguntas';

  @override
  String get qaVoteFailed => 'No se pudo guardar tu voto. Inténtalo de nuevo.';

  @override
  String get qaStatusInReview => 'En revisión';

  @override
  String get qaStatusInQueue => 'En la cola';

  @override
  String qaStatusInQueuePosition(int position) {
    return 'En la cola · n.º $position';
  }

  @override
  String get qaStatusAnswered => 'Respondida';

  @override
  String get qaHiddenMerged => 'Unida';

  @override
  String get qaHiddenNotReached => 'No se llegó';

  @override
  String get qaHiddenOffTopic => 'Fuera de tema';

  @override
  String get qaHiddenOther => 'No mostrada';

  @override
  String get qaHiddenMergedBody =>
      'Se hizo una pregunta muy parecida, así que la tuya se unió a ella.';

  @override
  String get qaHiddenNotReachedBody =>
      'No hubo tiempo de llegar a ella en esta sesión.';

  @override
  String get qaHiddenOffTopicBody =>
      'Encaja mejor en otra sesión o en una consulta.';

  @override
  String get qaHiddenOtherBody => 'El equipo decidió no mostrarla.';

  @override
  String get qaQuestionTitle => 'Pregunta';

  @override
  String get qaQuestionNotFound => 'Esta pregunta no está disponible';

  @override
  String qaAskedOn(String date) {
    return 'enviada el $date';
  }

  @override
  String qaAnsweredAt(String time) {
    return 'Respondida en $time';
  }

  @override
  String get qaInTheRecording => 'En la grabación';

  @override
  String get qaWatchTheAnswer => 'Ver la respuesta';

  @override
  String get qaWrittenAnswer => 'Respuesta escrita';

  @override
  String get qaWhereItWent => 'Su recorrido';

  @override
  String get qaStepSent => 'Enviada';

  @override
  String get qaStepApproved => 'Aprobada por el equipo';

  @override
  String get qaStepAnswered => 'Respondida en directo';

  @override
  String get qaMyQuestionsTitle => 'Mis preguntas';

  @override
  String get qaUpvotedTitle => 'Preguntas que voté';

  @override
  String get qaSignInToSeeQuestions => 'Inicia sesión para ver tus preguntas';

  @override
  String qaTabWaiting(int count) {
    return 'En espera ($count)';
  }

  @override
  String get qaTabAnswered => 'Respondidas';

  @override
  String get qaTabNotShown => 'No mostradas';

  @override
  String get qaMyQuestionsEmpty => 'No hay nada aquí';

  @override
  String get qaMyQuestionsEmptyBody =>
      'Las preguntas que envíes a una sesión aparecen aquí.';

  @override
  String qaSentAgo(String when) {
    return 'Enviada · $when';
  }

  @override
  String get qaEdit => 'Editar';

  @override
  String get qaWithdraw => 'Retirar';

  @override
  String get qaWithdrawTitle => '¿Retirar esta pregunta?';

  @override
  String get qaWithdrawBody => 'Se eliminará antes de que el equipo la revise.';

  @override
  String get qaKeepIt => 'Conservarla';

  @override
  String get qaWithdrawn => 'Pregunta retirada';

  @override
  String get qaWatchThatAnswer => 'Ver esa respuesta';

  @override
  String get qaUpvotedEmpty => 'Todavía no has votado ninguna pregunta';

  @override
  String qaWatchAt(String time) {
    return 'Ver · $time';
  }

  @override
  String get qaUpvoteOnceNote =>
      'Puedes votar cada pregunta una vez. Toca la flecha otra vez para quitar tu voto.';

  @override
  String get qaLiveQuestionsOff =>
      'Las preguntas no están abiertas en esta sesión';

  @override
  String get qaLiveQuestionsOffBody =>
      'Aún puedes unirte a la conversación en el chat.';

  @override
  String qaHostIsAnswering(String name) {
    return '$name está respondiendo';
  }

  @override
  String get qaUpNext => 'A continuación';

  @override
  String get qaAskHint => 'Haz una pregunta…';

  @override
  String qaAskHostHint(String name) {
    return 'Hazle una pregunta a $name…';
  }

  @override
  String get qaJoinTitle => 'Unirse a la reunión';

  @override
  String get qaTheMeeting => 'la reunión';

  @override
  String get qaSessionEnded => 'Esta sesión ha terminado';

  @override
  String get qaOnNow => 'En curso';

  @override
  String qaStartsInMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Empieza en $count minutos',
      one: 'Empieza en 1 minuto',
    );
    return '$_temp0';
  }

  @override
  String qaOnPlatform(String platform) {
    return 'en $platform';
  }

  @override
  String get qaOnline => 'en línea';

  @override
  String qaJoinOnPlatform(String platform) {
    return 'Unirme en $platform';
  }

  @override
  String qaIfPlatformAsks(String platform) {
    return 'Si $platform te los pide';
  }

  @override
  String get qaMeetingId => 'ID de la reunión';

  @override
  String get qaPasscode => 'Código de acceso';

  @override
  String get qaCopy => 'Copiar';

  @override
  String get qaCopyMeetingId => 'Copiar el ID de la reunión';

  @override
  String get qaCopyPasscode => 'Copiar el código de acceso';

  @override
  String get qaCopied => 'Copiado';

  @override
  String get qaBeforeYouJoin => 'Antes de unirte';

  @override
  String qaChecklistName(String platform) {
    return 'Usa tu nombre completo en $platform para que el anfitrión pueda admitirte.';
  }

  @override
  String get qaChecklistQuiet =>
      'Busca un lugar tranquilo y mantén el micrófono silenciado hasta que te pidan hablar.';

  @override
  String qaChecklistNoApp(String platform) {
    return '¿No tienes la app de $platform? El enlace se abre en tu navegador.';
  }

  @override
  String get qaDontShare =>
      'Solo quienes pueden asistir ven estos datos. Por favor, no los compartas.';

  @override
  String get qaJoinNeedsSignIn => 'Inicia sesión para unirte a esta sesión.';

  @override
  String get qaJoinNeedsRegistration =>
      'Inscríbete en esta sesión para recibir los datos de acceso.';

  @override
  String get qaSeeEvent => 'Ver el evento';

  @override
  String get qaJoinCancelled => 'Esta sesión se canceló.';

  @override
  String get qaJoinNoLink =>
      'Los anfitriones aún no han añadido el enlace. Vuelve más cerca del inicio.';

  @override
  String get qaJoinNotAllowed => 'Esta sesión es para otro grupo.';

  @override
  String qaCouldNotOpen(String platform) {
    return 'No se pudo abrir $platform';
  }

  @override
  String qaOpenPlatform(String platform) {
    return '¿Abrir $platform?';
  }

  @override
  String qaOpenPlatformButton(String platform) {
    return 'Abrir $platform';
  }

  @override
  String qaLeavingBody(String platform) {
    return 'La reunión es en $platform, fuera de la app de JCF. Vuelve aquí después y te pediremos que confirmes que asististe.';
  }

  @override
  String get qaPasscodeCopied => 'Código copiado, listo para pegar';

  @override
  String qaDontAskAgain(String platform) {
    return 'No volver a preguntar para $platform';
  }

  @override
  String get qaStayInApp => 'Quedarme en la app';

  @override
  String get qaAttendanceExplain =>
      'Tu respuesta cuenta para tu participación. Si la lista del anfitrión es distinta, se usa la suya.';

  @override
  String get qaYesIAttended => 'Sí, asistí';

  @override
  String get qaNoIDidnt => 'No, no asistí';

  @override
  String get qaThanksForJoining => 'Gracias por unirte';

  @override
  String get qaYouOpenedIt => 'La abriste';

  @override
  String get qaBackInApp => 'De vuelta en la app';

  @override
  String get qaAttendanceRecorded =>
      'Tu asistencia quedó registrada. Si la lista del anfitrión es distinta, se usa la suya.';

  @override
  String get qaAttendanceHostList =>
      'El anfitrión ya registró la asistencia de esta sesión y se usa su lista.';

  @override
  String get qaHowWasIt => '¿Qué tal fue?';

  @override
  String get qaFeedbackHelpful => 'Útil';

  @override
  String get qaFeedbackVeryHelpful => 'Muy útil';

  @override
  String get qaFeedbackHard => 'Difícil de seguir';

  @override
  String get qaDone => 'Listo';

  @override
  String get qaDidntActuallyJoin => 'En realidad no me uní';

  @override
  String get qaNotCounted => 'Anotado';

  @override
  String get qaNotCountedBody =>
      'Esta sesión no contará para tu participación.';

  @override
  String get qaAttendanceFailed => 'No se pudo guardar tu respuesta';

  @override
  String get qaRecordingTitle => 'Grabación';

  @override
  String get qaRecordingBadge => 'Grabación';

  @override
  String get qaRecordingNotReady => 'La grabación aún no está disponible';

  @override
  String get qaRecordingOpenFailed => 'No se pudo abrir la grabación';

  @override
  String qaSkipTo(String time) {
    return 'Avanza hasta $time para la respuesta';
  }

  @override
  String get qaPlayRecording => 'Reproducir la grabación';

  @override
  String qaPlayFrom(String time) {
    return 'Reproducir desde $time';
  }

  @override
  String qaQuestionsAnswered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count preguntas respondidas',
      one: '1 pregunta respondida',
    );
    return '$_temp0';
  }

  @override
  String qaChaptersHeading(int count) {
    return 'Preguntas ($count)';
  }

  @override
  String get qaNoChapters => 'No se marcaron preguntas en esta grabación.';

  @override
  String qaChapterLabel(String time, String question) {
    return '$time: $question';
  }

  @override
  String get qaYourQuestionBadge => 'Tu pregunta';

  @override
  String get qaYouUpvoted => 'La votaste';

  @override
  String get qaBeforeItStarts => 'Antes de empezar';

  @override
  String get qaLeadDay => '1 día antes';

  @override
  String get qaLeadHour => '1 hora antes';

  @override
  String get qaLead15 => '15 minutos antes';

  @override
  String get qaLeadStart => 'Cuando empiece';

  @override
  String get qaLeadPassed => 'Esta hora ya pasó';

  @override
  String get qaRemindersFull =>
      'Tienes demasiados recordatorios. Desactiva algunos e inténtalo de nuevo.';

  @override
  String get qaRemindersPermission =>
      'Los recordatorios se guardaron, pero las notificaciones están desactivadas para esta app.';

  @override
  String get qaOpenSettings => 'Abrir ajustes';

  @override
  String get qaAboutThisSession => 'Sobre esta sesión';

  @override
  String get qaRemindersFootnote =>
      'Cuando respondan tu pregunta, lo verás en Notificaciones. Tus ajustes para todas las sesiones están en Ajustes › Notificaciones.';

  @override
  String get consultHomeTitle => 'Consultas';

  @override
  String get consultHomeIntro =>
      'Una conversación privada a solas, en persona o por vídeo.';

  @override
  String get consultNextEyebrow => 'Tu próxima consulta';

  @override
  String get consultView => 'Ver';

  @override
  String get consultBook => 'Reservar una consulta';

  @override
  String get consultMine => 'Mis consultas';

  @override
  String get consultHowItWorks => 'Cómo funcionan las consultas';

  @override
  String get consultSignInTitle => 'Inicia sesión para reservar una consulta';

  @override
  String get consultSignInBody =>
      'Las consultas son privadas, así que se guardan en tu cuenta.';

  @override
  String get consultLoadError => 'No se pudieron cargar tus consultas.';

  @override
  String get consultNotFound => 'Esta consulta no está disponible.';

  @override
  String get consultInfoTitle => 'Cómo funciona';

  @override
  String get consultInfoIntro =>
      'Una consulta es un tiempo reservado para hablar de tu práctica, de tu camino o de algo que llevas dentro. Es tranquila y confidencial.';

  @override
  String consultInfoLength(int minutes) {
    return '$minutes minutos';
  }

  @override
  String get consultInfoLengthBody =>
      'Una persona, una conversación. Trae una libreta si te ayuda.';

  @override
  String get consultInfoWhere => 'En persona o por vídeo';

  @override
  String get consultInfoWhereBody =>
      'En un centro JCF o por videollamada desde casa.';

  @override
  String get consultInfoConfirm => 'Confirmada por la oficina';

  @override
  String consultInfoConfirmBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días laborables',
      one: '1 día laborable',
    );
    return 'Pides una hora y la oficina la confirma, normalmente en $_temp0.';
  }

  @override
  String get consultInfoChange => 'Fácil de cambiar';

  @override
  String consultInfoChangeBody(int hours) {
    return 'Puedes cambiar la hora o cancelar en la app hasta $hours horas antes.';
  }

  @override
  String get consultPrivacyNote =>
      'Lo que escribes en una reserva solo lo ves tú y el equipo de consultas. Las notificaciones nunca lo mencionan.';

  @override
  String get consultBookTitle => 'Reservar';

  @override
  String consultStepOf(int step, int total) {
    return 'Paso $step de $total';
  }

  @override
  String get consultTypeQuestion => '¿Cómo te gustaría reunirte?';

  @override
  String get consultRemote => 'A distancia';

  @override
  String get consultRemoteBody =>
      'Una videollamada desde donde estés. El enlace aparece en la app ese día.';

  @override
  String get consultRemoteClosed =>
      'Las consultas por vídeo no están abiertas por ahora.';

  @override
  String get consultOnsite => 'Presencial';

  @override
  String get consultOnsiteBody => 'En una sala tranquila de un centro JCF.';

  @override
  String get consultNoCentres => 'Ningún centro ofrece consultas por ahora.';

  @override
  String get consultCentre => 'Centro';

  @override
  String get consultCentreHint =>
      'Tu centro habitual está seleccionado. Solo aparecen los centros que ofrecen consultas.';

  @override
  String get consultDayQuestion => 'Elige un día';

  @override
  String get consultTimesFree => 'Horas libres';

  @override
  String get consultFullOrClosed => 'Completo o cerrado';

  @override
  String consultCentreDays(String centre, String days) {
    return '$centre ofrece consultas los $days.';
  }

  @override
  String consultRemoteDays(String days) {
    return 'Las consultas por vídeo son los $days.';
  }

  @override
  String get consultTimesLocal =>
      'Las horas se muestran en la zona horaria de tu teléfono.';

  @override
  String consultContinueDay(String day) {
    return 'Continuar · $day';
  }

  @override
  String get consultPrevMonth => 'Mes anterior';

  @override
  String get consultNextMonth => 'Mes siguiente';

  @override
  String consultDayFree(String day) {
    return '$day, horas libres';
  }

  @override
  String consultDayFull(String day) {
    return '$day, completo';
  }

  @override
  String consultDayClosed(String day) {
    return '$day, no disponible';
  }

  @override
  String consultDaySelected(String day) {
    return '$day, seleccionado';
  }

  @override
  String get consultTimeQuestion => 'Elige una hora';

  @override
  String get consultMorning => 'Mañana';

  @override
  String get consultAfternoon => 'Tarde';

  @override
  String get consultEvening => 'Noche';

  @override
  String consultSlotTaken(String time) {
    return '$time, ocupada';
  }

  @override
  String get consultSlotsNote =>
      'Puede que alguien más esté reservando. Si tu hora se ocupa antes de enviar, te pediremos que elijas otra.';

  @override
  String get consultNoSlots => 'No quedan horas este día. Elige otro día.';

  @override
  String consultContinueTime(String time) {
    return 'Continuar · $time';
  }

  @override
  String get consultDetailsQuestion => 'Un poco sobre ello';

  @override
  String get consultTopicQuestion => '¿De qué te gustaría hablar?';

  @override
  String get consultTopicPractice => 'Mi práctica';

  @override
  String get consultTopicPersonal => 'Vida personal';

  @override
  String get consultTopicHealth => 'Salud y bienestar';

  @override
  String get consultTopicPath => 'El camino';

  @override
  String get consultTopicOther => 'Otra cosa';

  @override
  String get consultNoteLabel =>
      '¿Algo que quieras que el consultor sepa antes?';

  @override
  String get consultOptional => 'Opcional';

  @override
  String get consultNoteTooLong => 'Esta nota es demasiado larga.';

  @override
  String get consultFirstQuestion => '¿Es tu primera consulta?';

  @override
  String get consultYes => 'Sí';

  @override
  String get consultNo => 'No';

  @override
  String get consultContactOn => 'Te contactaremos en el';

  @override
  String get consultNoPhone => 'El teléfono de tu perfil';

  @override
  String get consultChange => 'Cambiar';

  @override
  String get consultPhoneLabel => 'Número de teléfono';

  @override
  String get consultReview => 'Revisar';

  @override
  String get consultReviewTitle => 'Revisa tu solicitud';

  @override
  String get consultReviewHow => 'Cómo';

  @override
  String get consultReviewWhen => 'Cuándo';

  @override
  String get consultReviewAbout => 'Tema';

  @override
  String get consultReviewNote => 'Tu nota';

  @override
  String get consultReviewContact => 'Contacto';

  @override
  String get consultEdit => 'Editar';

  @override
  String consultEditLabel(String item) {
    return 'Editar: $item';
  }

  @override
  String get consultFirstSuffix => 'primera consulta';

  @override
  String consultReviewRule(int hours) {
    return 'Puedes cambiar la hora o cancelar en la app hasta $hours horas antes. Después, llama al centro.';
  }

  @override
  String get consultSend => 'Enviar solicitud';

  @override
  String get consultSlotGone => 'Esa hora se acaba de ocupar. Elige otra.';

  @override
  String get consultTooMany =>
      'Ya tienes el máximo de consultas que puedes reservar a la vez.';

  @override
  String get consultSendError => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get consultSentTitle => 'Solicitud enviada';

  @override
  String consultSentBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días laborables',
      one: '1 día laborable',
    );
    return 'La oficina confirmará tu hora, normalmente en $_temp0. Te avisaremos en la app.';
  }

  @override
  String get consultCalendarLater =>
      'Podrás añadirla a tu calendario cuando esté confirmada.';

  @override
  String get consultViewMine => 'Ver mis consultas';

  @override
  String get consultBackHome => 'Volver al inicio';

  @override
  String get consultUpcoming => 'Próximas';

  @override
  String get consultPast => 'Pasadas';

  @override
  String get consultBookAnother => 'Reservar otra';

  @override
  String get consultNoUpcoming => 'No tienes consultas próximas';

  @override
  String get consultNoPast => 'No hay consultas anteriores';

  @override
  String consultInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'En $count días',
      one: 'Mañana',
      zero: 'Hoy',
    );
    return '$_temp0';
  }

  @override
  String get consultNewTimeSuggested => 'Nueva hora propuesta';

  @override
  String get consultStatusWaiting => 'Pendiente de confirmación';

  @override
  String get consultStatusAnswer => 'Necesitamos tu respuesta';

  @override
  String get consultStatusConfirmed => 'Confirmada';

  @override
  String get consultStatusChange => 'Cambio solicitado';

  @override
  String get consultStatusCompleted => 'Realizada';

  @override
  String get consultStatusCancelled => 'Cancelada';

  @override
  String get consultStatusCancelledByYou => 'Cancelada por ti';

  @override
  String get consultStatusReleased => 'Liberada';

  @override
  String get consultVideoCall => 'videollamada';

  @override
  String get consultRemoteLine => 'A distancia · videollamada';

  @override
  String consultOnsiteLine(String centre) {
    return 'Presencial · $centre';
  }

  @override
  String get consultInPerson => 'En persona';

  @override
  String get consultFollowUpTitle => '¿Quieres continuar la conversación?';

  @override
  String get consultFollowUpBody =>
      'Un seguimiento mantiene el mismo tipo y centro. Solo eliges la hora.';

  @override
  String get consultBookFollowUp => 'Reservar un seguimiento';

  @override
  String get consultDetailTitle => 'Consulta';

  @override
  String get consultDirections => 'Cómo llegar';

  @override
  String get consultCentreOffice => 'Oficina del centro';

  @override
  String get consultCall => 'Llamar';

  @override
  String get consultPrepare => 'Para prepararte';

  @override
  String get consultPrepArrive => 'Llega 10 minutos antes';

  @override
  String get consultPrepBring => 'Trae lo que hayas escrito sobre tu práctica';

  @override
  String get consultAddCalendar => 'Añadir al calendario';

  @override
  String get consultReschedule => 'Cambiar hora';

  @override
  String get consultCancel => 'Cancelar';

  @override
  String get consultCalendarTitle => 'Consulta JCF';

  @override
  String get consultCalendarAdded => 'Abierto en tu calendario.';

  @override
  String get consultCalendarFailed => 'No se pudo abrir tu calendario.';

  @override
  String get consultTooLate =>
      'Ya es tarde para cambiarlo en la app. Llama al centro.';

  @override
  String get consultRemindersLine =>
      'Recordatorios un día antes y 15 minutos antes.';

  @override
  String consultPendingMove(String when) {
    return 'Pediste cambiar a $when. Tu hora actual se mantiene hasta que la oficina confirme.';
  }

  @override
  String get consultReleasedNote =>
      'No hubo respuesta a tiempo, así que la solicitud se liberó. Puedes reservar de nuevo.';

  @override
  String get consultCancelledByYouNote => 'Cancelaste esta consulta.';

  @override
  String get consultCancelledByOfficeNote =>
      'La oficina canceló esta consulta. Puedes reservar de nuevo.';

  @override
  String get consultYourNote => 'Lo que escribiste';

  @override
  String get consultJoin => 'Unirse a la videollamada';

  @override
  String get consultJoinOpen =>
      'La videollamada está abierta. El consultor te dejará entrar.';

  @override
  String get consultLinkOnTheDay =>
      'El enlace aparecerá aquí 15 minutos antes.';

  @override
  String get consultStatusHeading => 'Estado';

  @override
  String get consultOfficeSuggested => 'La oficina propuso una nueva hora';

  @override
  String consultAccept(String time) {
    return 'Aceptar $time';
  }

  @override
  String get consultAccepted => 'Nueva hora aceptada.';

  @override
  String get consultPickAnother => 'Elegir otra hora';

  @override
  String consultAnswerBy(String date) {
    return 'Si no respondes antes del $date, la solicitud se libera y tendrás que reservar de nuevo.';
  }

  @override
  String get consultStepSent => 'Solicitud enviada';

  @override
  String get consultStepSuggested => 'Nueva hora propuesta';

  @override
  String get consultStepConfirmed => 'Confirmada';

  @override
  String get consultStepCompleted => 'Realizada';

  @override
  String get consultStepCancelled => 'Cancelada';

  @override
  String get consultStepMoveAsked => 'Nueva hora solicitada';

  @override
  String consultStepWaitingYou(String when) {
    return '$when · esperando tu respuesta';
  }

  @override
  String get consultStepAfterAccept => 'Cuando aceptes';

  @override
  String get consultStepAfterOffice => 'Cuando la oficina confirme';

  @override
  String get consultRescheduleTitle => 'Cambiar hora';

  @override
  String get consultNow => 'Ahora';

  @override
  String get consultPickDay => 'Elige un nuevo día';

  @override
  String get consultPickTime => 'Elige una hora';

  @override
  String get consultKeptNote =>
      'Tu hora actual se mantiene hasta que la oficina confirme la nueva.';

  @override
  String consultAskFor(String when) {
    return 'Pedir $when';
  }

  @override
  String consultCurrentDay(String day) {
    return '$day, tu día actual';
  }

  @override
  String get consultRescheduleSent => 'Nueva hora solicitada.';

  @override
  String get consultNoDays => 'No hay días libres en las próximas semanas.';

  @override
  String get consultCancelTitle => '¿Cancelar esta consulta?';

  @override
  String consultCancelBody(String when) {
    return '$when. La hora se ofrecerá a otra persona.';
  }

  @override
  String get consultCancelWhy => '¿Nos dices por qué?';

  @override
  String get consultReasonCantMake => 'No puedo a esa hora';

  @override
  String get consultReasonNotNeeded => 'Ya no la necesito';

  @override
  String get consultReasonOther => 'Otro motivo';

  @override
  String get consultRescheduleInstead => '¿Te vendría mejor otra hora?';

  @override
  String get consultRescheduleInsteadAction => 'Cambiar la hora';

  @override
  String get consultCancelConfirm => 'Cancelar consulta';

  @override
  String get consultKeep => 'Mantenerla';

  @override
  String get consultCancelled => 'Consulta cancelada.';

  @override
  String get consultJoinTitle => 'Unirse';

  @override
  String get consultStartsIn => 'Tu consulta empieza en';

  @override
  String get consultStarted => 'Tu consulta ha empezado';

  @override
  String consultCountdown(String time) {
    return 'Empieza en $time';
  }

  @override
  String get consultBeforeJoin => 'Antes de unirte';

  @override
  String get consultJoinTip1 => 'Una habitación privada donde nadie te oiga';

  @override
  String get consultJoinTip2 => 'Auriculares y el teléfono cargado';

  @override
  String consultJoinTip3(String time) {
    return 'El consultor te dejará entrar a las $time';
  }

  @override
  String get consultCantConnect => '¿No puedes conectarte? Llama a la oficina';

  @override
  String get consultJoinNotOpen =>
      'El enlace se abre 15 minutos antes del inicio.';

  @override
  String get consultJoinEnded => 'Esta consulta ha terminado.';

  @override
  String get consultJoinNoLink =>
      'El enlace aún no está listo. Llama a la oficina.';

  @override
  String get consultJoinError => 'No se pudo abrir la videollamada.';

  @override
  String consultReminderTitle(String where) {
    return 'Consulta · $where';
  }

  @override
  String get guideTitle => 'Orientación';

  @override
  String get guideIntro =>
      'Escribe en privado al maestro para pedir orientación u oración. La respuesta llegará aquí.';

  @override
  String get guideWrite => 'Escribir una solicitud';

  @override
  String get guideYourRequests => 'Tus solicitudes';

  @override
  String get guideSeeAll => 'Ver todas';

  @override
  String get guideNewReply => 'Nueva respuesta';

  @override
  String get guidePrivacy =>
      'Solo tú y el equipo de orientación del maestro podéis leer tus solicitudes.';

  @override
  String get guideSignInTitle => 'Inicia sesión para escribir una solicitud';

  @override
  String get guideSignInBody =>
      'Tus solicitudes son privadas, así que se guardan en tu cuenta.';

  @override
  String get guideEmpty => 'Aún no hay solicitudes';

  @override
  String get guideLoadError => 'No se pudieron cargar tus solicitudes.';

  @override
  String get guideNotFound => 'Esta solicitud no está disponible.';

  @override
  String get guideToday => 'Hoy';

  @override
  String guideSentDate(String date) {
    return 'Enviada el $date';
  }

  @override
  String get guideStatusSent => 'Enviada';

  @override
  String get guideStatusWithMaster => 'Con el maestro';

  @override
  String get guideStatusAnswered => 'Respondida';

  @override
  String get guideStatusClosed => 'Cerrada';

  @override
  String get guideStatusWithdrawn => 'Retirada';

  @override
  String get guideKindGuidance => 'Orientación';

  @override
  String get guideKindPrayer => 'Petición de oración';

  @override
  String get guideNewTitle => 'Nueva solicitud';

  @override
  String guideStepOf(int step, int total) {
    return '$step de $total';
  }

  @override
  String get guideKindQuestion => '¿Qué te gustaría pedir?';

  @override
  String get guideKindGuidanceBody =>
      'Algo que tienes en mente o en tu práctica y sobre lo que te gustaría la palabra del maestro. Recibirás una respuesta escrita.';

  @override
  String get guideKindPrayerBody =>
      'Alguien o algo que te gustaría encomendar en oración. La respuesta es opcional.';

  @override
  String get guideTalkInPerson => '¿Necesitas hablar en persona?';

  @override
  String get guideBookInstead => 'Reserva una consulta';

  @override
  String get guideCategoryQuestion => '¿De qué se trata?';

  @override
  String get guideCategoryHint =>
      'Esto ayuda al equipo a hacerla llegar a la persona adecuada. Elige la más cercana.';

  @override
  String get guideTitleLabel => 'Un título breve';

  @override
  String get guideTitleHint => 'Mantener la calma en el trabajo';

  @override
  String get guideBodyLabel => 'Tu solicitud';

  @override
  String get guideBodyHint => 'Querido Maestro, …';

  @override
  String get guideDraftSaved => 'Borrador guardado';

  @override
  String guideCount(String count, String max) {
    return '$count / $max';
  }

  @override
  String get guideTooLong => 'Es demasiado largo.';

  @override
  String get guideWriteTip =>
      'Escribe como hablarías. No hay una forma correcta de pedir.';

  @override
  String get guideReviewTitle => 'Léela una vez más';

  @override
  String get guideReviewPrivacy =>
      'Solo la leen el maestro y el equipo de orientación. Nunca se comparte, y las notificaciones solo dicen que ha llegado una respuesta.';

  @override
  String get guideSend => 'Enviar al maestro';

  @override
  String get guideSendError => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get guideTooMany =>
      'Tienes varias solicitudes pendientes. Espera primero una respuesta.';

  @override
  String get guideSentTitle => 'Tu solicitud va de camino';

  @override
  String guideReplyTime(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String guideSentBody(String time) {
    return 'Las respuestas suelen tardar hasta $time. Te avisaremos en cuanto haya una.';
  }

  @override
  String get guideReference => 'Referencia';

  @override
  String get guideViewMine => 'Ver mis solicitudes';

  @override
  String get guideMyTitle => 'Mis solicitudes';

  @override
  String guideOpenCount(int count) {
    return 'Abiertas ($count)';
  }

  @override
  String get guideAnsweredTab => 'Respondidas';

  @override
  String get guideClosedTab => 'Cerradas';

  @override
  String get guideNoOpen => 'Nada pendiente';

  @override
  String get guideNoAnswered => 'No hay solicitudes respondidas';

  @override
  String get guideNoClosed => 'No hay solicitudes cerradas';

  @override
  String get guideRequestTitle => 'Solicitud';

  @override
  String guideSince(String date) {
    return 'Desde el $date';
  }

  @override
  String guideUsuallyWithin(String time) {
    return 'Normalmente en $time';
  }

  @override
  String guideYouWrote(String date) {
    return 'Lo que escribiste · $date';
  }

  @override
  String guideYouAdded(String date) {
    return 'Añadiste · $date';
  }

  @override
  String get guideReadAll => 'Leer todo';

  @override
  String get guideAddSomething => 'Añadir algo a esta solicitud';

  @override
  String get guideAddHint => 'Lo que quieras añadir';

  @override
  String get guideAddSend => 'Añadir';

  @override
  String get guideAdded => 'Añadido a tu solicitud.';

  @override
  String get guideWithdraw => 'Retirar solicitud';

  @override
  String get guideWithdrawTitle => '¿Retirar esta solicitud?';

  @override
  String get guideWithdrawBody => 'No se leerá. Seguirás viéndola en Cerradas.';

  @override
  String get guideWithdrawConfirm => 'Retirar';

  @override
  String get guideKeep => 'Mantenerla';

  @override
  String get guideWithdrawn => 'Solicitud retirada.';

  @override
  String guideReplyHeading(String date) {
    return 'La respuesta del maestro · $date';
  }

  @override
  String get guideSuggestedTeaching => 'Enseñanza sugerida';

  @override
  String get guideHelpfulQuestion => '¿Te ha sido útil esta respuesta?';

  @override
  String get guideHelpfulYes => 'Sí';

  @override
  String get guideHelpfulNo => 'No mucho';

  @override
  String get guideAskFollowUp => 'Hacer una pregunta de seguimiento';

  @override
  String get guideThankClose => 'Gracias, cerrar';

  @override
  String get guideClosedDone => 'Solicitud cerrada.';

  @override
  String guideClosedByYou(String date) {
    return 'Respondida el $date · cerrada por ti';
  }

  @override
  String guideClosedByTeam(String date) {
    return 'Respondida el $date · cerrada';
  }

  @override
  String guideWithdrawnOn(String date) {
    return 'Retirada el $date';
  }

  @override
  String get guideFollowUps => 'Seguimientos';

  @override
  String guideFollowUpOf(String reference) {
    return 'Seguimiento de $reference';
  }

  @override
  String get guideClosedNote =>
      'Las solicitudes cerradas se quedan aquí para que las releas. Las respuestas nunca se muestran a nadie más.';

  @override
  String guideReplyWeeks(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks semanas',
      two: 'dos semanas',
      one: 'una semana',
    );
    return '$_temp0';
  }

  @override
  String announcementsAllPinned(int count) {
    return 'Todas las fijadas ($count)';
  }

  @override
  String get announcementsPinnedTitle => 'Fijadas';

  @override
  String get announcementsPinnedIntro =>
      'Lo que la fundación quiere que todos tengan presente. Cada aviso sigue fijado hasta que pase su fecha.';

  @override
  String announcementsPinnedUntil(String date) {
    return 'Fijada hasta el $date';
  }

  @override
  String get announcementsPinnedEmpty => 'No hay nada fijado ahora mismo.';

  @override
  String get announcementPinned => 'Fijada';

  @override
  String get announcementFromJcf => 'De la oficina de la JCF';

  @override
  String announcementFromOn(String sender, String date) {
    return '$sender · $date';
  }

  @override
  String get announcementShare => 'Compartir';

  @override
  String get announcementNotFound => 'Este aviso ya no está disponible.';

  @override
  String get inboxMoreOptions => 'Más opciones';

  @override
  String get inboxMarkAllRead => 'Marcar todo como leído';

  @override
  String get inboxPreferences => 'Preferencias de notificaciones';

  @override
  String get inboxFilterAll => 'Todas';

  @override
  String inboxFilterUnread(int count) {
    return 'No leídas ($count)';
  }

  @override
  String get inboxFilterReplies => 'Respuestas';

  @override
  String get inboxFilterReminders => 'Recordatorios';

  @override
  String get inboxToday => 'Hoy';

  @override
  String get inboxThisWeek => 'Esta semana';

  @override
  String get inboxEarlier => 'Antes';

  @override
  String get inboxUnread => 'No leída';

  @override
  String inboxMarkedRead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notificaciones marcadas como leídas',
      one: '1 notificación marcada como leída',
    );
    return '$_temp0';
  }

  @override
  String get inboxUndo => 'Deshacer';

  @override
  String get inboxEmptyTitle => 'Aún no tienes notificaciones';

  @override
  String get inboxEmptyBody =>
      'Aquí aparecerán respuestas, recordatorios, recibos y cambios en tus reservas.';

  @override
  String get inboxFilteredEmpty => 'No hay nada aquí ahora mismo.';

  @override
  String get inboxErrorTitle => 'No pudimos cargar tus notificaciones';

  @override
  String get inboxSignInTitle => 'Inicia sesión para ver tus notificaciones';

  @override
  String get inboxSignInBody =>
      'Tu bandeja es personal: respuestas, recordatorios y recibos de tu cuenta.';

  @override
  String get inboxSignIn => 'Iniciar sesión';

  @override
  String get notificationDelete => 'Eliminar';

  @override
  String get notificationDeleted => 'Notificación eliminada';

  @override
  String get notificationDetailMissing =>
      'Esta notificación ya no está disponible.';

  @override
  String get notificationDetailWhy =>
      'Recibes mensajes así porque tienes una cuenta de la JCF.';

  @override
  String get notificationDetailChangePrefs => 'Cambiar en preferencias';

  @override
  String get prefsPhoneOff =>
      'Las notificaciones del teléfono están desactivadas para la JCF.';

  @override
  String get prefsTurnOn => 'Activar';

  @override
  String get prefsAnnouncements => 'Avisos';

  @override
  String get prefsAnnouncementsSub => 'Noticias de la fundación y de tu centro';

  @override
  String get prefsReplies => 'Respuestas';

  @override
  String get prefsRepliesSub => 'Orientación, consultas, tus preguntas';

  @override
  String get prefsReminders => 'Recordatorios';

  @override
  String get prefsRemindersSub =>
      'Eventos, sesiones en directo, tiempo de práctica';

  @override
  String get prefsInspiration => 'Inspiración diaria';

  @override
  String get prefsInspirationSub => 'Cada mañana';

  @override
  String get prefsGiving => 'Donaciones';

  @override
  String get prefsGivingSub => 'Novedades de las causas y metas alcanzadas';

  @override
  String get prefsAlsoSendBy => 'Enviar también por';

  @override
  String get prefsSmsBookings => 'SMS para reservas';

  @override
  String get prefsEmail => 'Correo';

  @override
  String get prefsQuietHours => 'Horas de silencio';

  @override
  String prefsQuietRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get prefsQuietOff => 'Desactivadas';

  @override
  String get prefsQuietSheetBody =>
      'En este horario no llegan notificaciones, salvo los códigos de inicio de sesión.';

  @override
  String get prefsQuietUse => 'Usar horas de silencio';

  @override
  String get prefsQuietFrom => 'Desde';

  @override
  String get prefsQuietUntil => 'Hasta';

  @override
  String get prefsSave => 'Guardar';

  @override
  String get prefsAlwaysSent =>
      'Los códigos de inicio de sesión, los recibos y los cambios en tus reservas siempre se envían.';

  @override
  String get prefsSaveFailed =>
      'No pudimos guardar el cambio. Inténtalo de nuevo.';

  @override
  String get prefsErrorTitle => 'No pudimos cargar tus preferencias';

  @override
  String get centresTitle => 'Centros';

  @override
  String get centresSearchHint => 'Ciudad o centro';

  @override
  String get centresSearchLabel => 'Buscar centros';

  @override
  String get centresClearSearch => 'Borrar búsqueda';

  @override
  String get centresViewMap => 'Mapa';

  @override
  String get centresViewList => 'Lista';

  @override
  String get centresFilters => 'Filtros';

  @override
  String centresFiltersCount(int count) {
    return 'Filtros · $count';
  }

  @override
  String get centresNearMe => 'Cerca de mí';

  @override
  String get centresSortedByDistance => 'Ordenados por distancia a ti';

  @override
  String get centresSortedByPlace => 'Ordenados por país y ciudad';

  @override
  String get centresMyCentre => 'Mi centro';

  @override
  String centresKm(String distance) {
    return '$distance km';
  }

  @override
  String centresKmAway(String distance) {
    return 'a $distance km';
  }

  @override
  String centresNext(String title, String when) {
    return 'Próximo: $title, $when';
  }

  @override
  String get centresOpen => 'Abrir';

  @override
  String get centresYouAreHere => 'Estás aquí';

  @override
  String get centresMapNoPins =>
      'Ninguno de estos centros tiene aún lugar en el mapa. Prueba la lista.';

  @override
  String get centresEmptyTitle => 'Ningún centro coincide';

  @override
  String get centresEmptyBody => 'Prueba otra ciudad o borra los filtros.';

  @override
  String get centresClearFilters => 'Borrar filtros';

  @override
  String get centresErrorTitle => 'No pudimos cargar los centros';

  @override
  String get centresErrorWebsite => 'Buscar un centro en la web';

  @override
  String get centresSearchCentres => 'Centros';

  @override
  String get centresSearchCities => 'Ciudades';

  @override
  String get centresSearchRecent => 'Recientes';

  @override
  String centresCityCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count centros',
      one: '1 centro',
    );
    return '$_temp0';
  }

  @override
  String get centresNoneNearTitle => '¿No hay un centro cerca?';

  @override
  String get centresNoneNearBody =>
      'Únete a las sesiones en línea, o dinos dónde estás y te pondremos en contacto.';

  @override
  String get centresContactFoundation => 'Contactar con la fundación';

  @override
  String get centresLocationPrimerTitle => 'Encuentra centros cerca de ti';

  @override
  String get centresLocationPrimerBody =>
      'La JCF usa una vez tu ubicación aproximada para ordenar los centros por distancia. No se guarda.';

  @override
  String get centresLocationAllow => 'Usar mi ubicación';

  @override
  String get centresNotNow => 'Ahora no';

  @override
  String get centresLocationDenied =>
      'La ubicación está desactivada para la JCF. Los centros siguen ordenados por país y ciudad.';

  @override
  String get centresLocationOpenSettings => 'Abrir ajustes';

  @override
  String get centresLocationServiceOff =>
      'Los servicios de ubicación están desactivados en este teléfono.';

  @override
  String get centresLocationFailed =>
      'No pudimos encontrar tu ubicación. Inténtalo de nuevo en un momento.';

  @override
  String get centresFiltersTitle => 'Filtros';

  @override
  String get centresClear => 'Borrar';

  @override
  String get centresCountry => 'País';

  @override
  String get centresKindLabel => 'Tipo de lugar';

  @override
  String get centresKindCentre => 'Centro';

  @override
  String get centresKindHomeCircle => 'Círculo en casa';

  @override
  String get centresKindRetreat => 'Casa de retiro';

  @override
  String get centresMeetsOn => 'Se reúne';

  @override
  String get centresWeekdays => 'Entre semana';

  @override
  String get centresSaturday => 'Sábado';

  @override
  String get centresSunday => 'Domingo';

  @override
  String get centresWheelchair => 'Acceso en silla de ruedas';

  @override
  String get centresChildren => 'Programa infantil';

  @override
  String centresShowCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ver $count centros',
      one: 'Ver 1 centro',
      zero: 'Ningún centro',
    );
    return '$_temp0';
  }

  @override
  String get centreNotFound => 'Este centro no está disponible.';

  @override
  String get centreDirections => 'Cómo llegar';

  @override
  String get centreCall => 'Llamar';

  @override
  String get centreFollow => 'Seguir';

  @override
  String get centreFollowing => 'Siguiendo';

  @override
  String get centreFollowSignIn => 'Inicia sesión para seguir centros.';

  @override
  String centreFollowed(String name) {
    return 'Sigues $name';
  }

  @override
  String centreUnfollowed(String name) {
    return 'Ya no sigues $name';
  }

  @override
  String get centreNextSitting => 'Próxima sesión';

  @override
  String centreNextSittingLine(String title, String when) {
    return '$title · $when';
  }

  @override
  String get centreAllTimes => 'Todos los horarios';

  @override
  String get centreFirstVisit => 'Tu primera visita';

  @override
  String get centreHomeCircleNote =>
      'Un círculo en casa se reúne en el hogar de un miembro. Contacta con el centro para la dirección.';

  @override
  String get centreEvents => 'Qué hay';

  @override
  String centreEventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count próximos eventos',
      one: '1 próximo evento',
      zero: 'No hay próximos eventos',
    );
    return '$_temp0';
  }

  @override
  String get centreTimesTitle => 'Horarios';

  @override
  String centreTimesSub(String centre) {
    return '$centre · hora local';
  }

  @override
  String get centreTimesEmpty => 'Aún no hay horarios fijos';

  @override
  String get centreTimesEmptyBody => 'Pregunta al centro cuándo se reúne.';

  @override
  String get centreOnNow => 'Ahora';

  @override
  String get centreToday => 'Hoy';

  @override
  String get centreTomorrow => 'Mañana';

  @override
  String centreNextInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'En $count días',
      one: 'En 1 día',
    );
    return '$_temp0';
  }

  @override
  String get centreWeekly => 'Semanal';

  @override
  String centreMinutes(int count) {
    return '$count min';
  }

  @override
  String get centreAudienceEveryone => 'Abierto a todos';

  @override
  String get centreAudienceMembers => 'Miembros';

  @override
  String get centreAudienceStudents => 'Estudiantes';

  @override
  String get centreContactTitle => 'Contacto';

  @override
  String get centrePhone => 'Teléfono';

  @override
  String get centreEmail => 'Correo';

  @override
  String get centreAddress => 'Dirección';

  @override
  String get centreCopyAddress => 'Copiar dirección';

  @override
  String get centreAddressCopied => 'Dirección copiada';

  @override
  String get centreGroups => 'Grupos de la comunidad';

  @override
  String get centreWhatsapp => 'Grupo de WhatsApp';

  @override
  String get centreTelegram => 'Telegram';

  @override
  String get centreGroupsNote =>
      'Los grupos los gestiona el centro. Al unirte, compartes tu número con el grupo.';

  @override
  String get centreGroupsSignIn =>
      'Inicia sesión para ver los grupos del centro.';

  @override
  String centreOfficeHours(String days, String opens, String closes) {
    return 'Horario de oficina: $days, $opens – $closes.';
  }

  @override
  String get centreOfficeOutside => 'Fuera de este horario, envía un correo.';

  @override
  String get centreNoContact =>
      'Este centro aún no ha añadido datos de contacto.';

  @override
  String get centreOpenFailed => 'No se pudo abrir. Inténtalo de nuevo.';

  @override
  String centreDirectionsTo(String name) {
    return 'Cómo llegar a $name';
  }

  @override
  String get centreGoogleMaps => 'Google Maps';

  @override
  String get centreAppleMaps => 'Mapas de Apple';

  @override
  String get centreWaze => 'Waze';

  @override
  String get centreAlwaysUseApp => 'Usar siempre esta app';

  @override
  String centreCallTitle(String name) {
    return '¿Llamar a $name?';
  }

  @override
  String get centreOfficeClosed => 'La oficina está cerrada ahora.';

  @override
  String centreOfficeClosedNext(String when) {
    return 'La oficina está cerrada ahora. Abre el $when.';
  }

  @override
  String get centreEmailInstead => 'Enviar un correo';

  @override
  String get centreCallAnyway => 'Llamar de todos modos';

  @override
  String get centreCancel => 'Cancelar';

  @override
  String get centreFollowCardTitle => 'Seguir este centro';

  @override
  String get centreFollowCardBody => 'Recibe sus noticias y cambios de horario';

  @override
  String get grpTitle => 'Grupos';

  @override
  String get grpMineTitle => 'Mis grupos';

  @override
  String get grpSignInTitle => 'Inicia sesión para unirte a un grupo';

  @override
  String get grpSignInBody =>
      'Los grupos son para miembros y estudiantes de la JCF. Inicia sesión para verlos y pedir unirte.';

  @override
  String get grpLoadError =>
      'No se pudieron cargar los grupos. Revisa tu conexión.';

  @override
  String get grpNotFound => 'Este grupo ya no está disponible.';

  @override
  String get grpSearchHint => 'Buscar grupos';

  @override
  String get grpKindAll => 'Todos';

  @override
  String get grpKindStudy => 'Estudio';

  @override
  String get grpKindService => 'Servicio';

  @override
  String get grpKindMusic => 'Música';

  @override
  String get grpKindPrayer => 'Oración';

  @override
  String get grpKindOther => 'Otro';

  @override
  String get grpOnline => 'En línea';

  @override
  String grpEvery(String day) {
    return 'Cada $day';
  }

  @override
  String get grpStatusMember => 'Miembro';

  @override
  String get grpStatusRequested => 'Solicitado';

  @override
  String get grpStatusNotAccepted => 'No aceptada esta vez';

  @override
  String get grpStatusFull => 'Completo';

  @override
  String get grpStatusOpen => 'Abierto a solicitudes';

  @override
  String get grpStatusWaiting => 'En espera';

  @override
  String grpPlacesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $count plazas',
      one: 'Queda 1 plaza',
    );
    return '$_temp0';
  }

  @override
  String grpSentOn(String date) {
    return 'Enviada el $date';
  }

  @override
  String grpMembersOf(int count, int capacity) {
    return '$count de $capacity';
  }

  @override
  String grpMemberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count miembros',
      one: '1 miembro',
    );
    return '$_temp0';
  }

  @override
  String grpMineCount(int count) {
    return 'Mis grupos ($count)';
  }

  @override
  String grpRequestsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count solicitudes en espera',
      one: '1 solicitud en espera',
    );
    return '$_temp0';
  }

  @override
  String get grpRemoveFilter => 'Toca dos veces para quitar este filtro';

  @override
  String get grpAddFilter => 'Filtrar';

  @override
  String get grpWeekdays => 'Entre semana';

  @override
  String get grpWeekends => 'Fines de semana';

  @override
  String get grpHasPlaces => 'Con plazas';

  @override
  String grpResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count grupos',
      one: '1 grupo',
    );
    return '$_temp0';
  }

  @override
  String get grpEmpty => 'Aún no hay grupos. El equipo los añadirá pronto.';

  @override
  String get grpNoMatch => 'Ningún grupo coincide. Prueba con menos filtros.';

  @override
  String get grpFiltersTitle => 'Filtros';

  @override
  String get grpFilterCentre => 'Centro';

  @override
  String get grpFilterMeets => 'Se reúne';

  @override
  String get grpOnlyWithPlaces => 'Solo grupos con plazas';

  @override
  String grpShowCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ver $count grupos',
      one: 'Ver 1 grupo',
    );
    return '$_temp0';
  }

  @override
  String get grpMemberOf => 'Miembro de';

  @override
  String get grpRequests => 'Solicitudes';

  @override
  String grpWaitingSent(String date) {
    return 'En espera · enviada el $date';
  }

  @override
  String get grpMineEmpty => 'Aún no estás en ningún grupo';

  @override
  String get grpMineEmptyBody => 'Encuentra uno que te encaje y pide unirte.';

  @override
  String get grpFindMore => 'Buscar más grupos';

  @override
  String get grpSeeRequest => 'Ver tu solicitud';

  @override
  String get grpAskToJoin => 'Pedir unirme';

  @override
  String get grpWatchOn => 'Te avisaremos cuando quede una plaza libre.';

  @override
  String get grpWatchOff => 'Ya no te avisaremos de plazas libres.';

  @override
  String grpFullOf(int count, int capacity) {
    return 'Completo · $count de $capacity';
  }

  @override
  String get grpFullTitle => 'Este grupo está completo por ahora';

  @override
  String get grpFullBody =>
      'Cuando quede una plaza, el equipo puede añadir miembros. Síguelo y te avisaremos.';

  @override
  String get grpWatching => 'Te avisaremos una vez cuando quede una plaza.';

  @override
  String get grpStopWatching => 'Dejar de avisarme';

  @override
  String get grpWatch => 'Avísame cuando haya una plaza';

  @override
  String get grpSimilar => 'Grupos parecidos con plazas';

  @override
  String get grpMembersLabel => 'Miembros';

  @override
  String get grpLedBy => 'Dirigido por';

  @override
  String get grpLeaderReplies =>
      'Un responsable lee cada solicitud y suele responder en una semana.';

  @override
  String get grpCalendarFailed => 'No se pudo abrir tu calendario.';

  @override
  String get grpOpenFailed => 'No se pudo abrir. Inténtalo de nuevo.';

  @override
  String get grpOptions => 'Opciones del grupo';

  @override
  String grpMemberSince(String month) {
    return 'Miembro desde $month';
  }

  @override
  String get grpNextMeeting => 'Próximo encuentro';

  @override
  String get grpNoNextMeeting => 'El responsable compartirá la próxima fecha.';

  @override
  String get grpAddToCalendar => 'Añadir al calendario';

  @override
  String grpFromLeader(String date) {
    return 'Del responsable · $date';
  }

  @override
  String get grpFromLeaderPlain => 'Del responsable';

  @override
  String get grpWhatsApp => 'Grupo de WhatsApp';

  @override
  String get grpMembersButton => 'Miembros';

  @override
  String get grpMembersPrivacy =>
      'Entre miembros solo se ven los nombres de pila y los centros.';

  @override
  String grpJoinTitle(String name) {
    return '¿Unirte a $name?';
  }

  @override
  String get grpJoinSeesName => 'El responsable ve tu nombre y tu centro';

  @override
  String get grpJoinHearBack =>
      'Recibirás respuesta en la app, normalmente en una semana';

  @override
  String get grpJoinWithdraw => 'Puedes retirarla mientras esté en espera';

  @override
  String get grpYourNote => 'Tu nota';

  @override
  String get grpAddNote => '+ Añadir una nota al responsable (opcional)';

  @override
  String get grpEditNote => 'Editar tu nota';

  @override
  String get grpSendRequest => 'Enviar solicitud';

  @override
  String get grpNoteTitle => 'Nota al responsable';

  @override
  String get grpDone => 'Listo';

  @override
  String get grpNoteIntro =>
      'Cuenta un poco sobre ti o por qué quieres unirte. Que sea breve.';

  @override
  String get grpNoteHint => 'Escribe tu nota';

  @override
  String get grpNoteSeenBy => 'Solo lo ven los responsables del grupo';

  @override
  String grpCounter(int count, int max) {
    return '$count / $max';
  }

  @override
  String get grpIdeas => 'Ideas';

  @override
  String get grpIdeaNew => 'Soy nuevo en la JCF.';

  @override
  String get grpIdeaFriend => 'Un amigo me invitó.';

  @override
  String get grpIdeaHelp => 'Puedo ayudar a dirigir.';

  @override
  String get grpSeeMine => 'Ver mis grupos';

  @override
  String get grpKeepBrowsing => 'Seguir explorando';

  @override
  String get grpSentTitle => 'Solicitud enviada';

  @override
  String grpSentBody(String name) {
    return 'Los responsables de $name la revisarán pronto. Te daremos su respuesta aquí, en la app.';
  }

  @override
  String get grpRequestTitle => 'Tu solicitud';

  @override
  String get grpWithdrawn => 'Solicitud retirada.';

  @override
  String get grpWithdraw => 'Retirar solicitud';

  @override
  String get grpAskAgain => 'Volver a pedir';

  @override
  String get grpOpenGroup => 'Abrir el grupo';

  @override
  String get grpWaitingLeader => 'Esperando al responsable';

  @override
  String get grpStepSent => 'Solicitud enviada';

  @override
  String get grpStepReviewing => 'El responsable la revisa';

  @override
  String get grpStepReviewingWhen => 'Normalmente en una semana';

  @override
  String get grpStepIn => 'Ya estás dentro';

  @override
  String get grpStepInWhen => 'Te avisaremos';

  @override
  String get grpDeclinedKind =>
      'No es un juicio sobre ti. Los responsables declinan por motivos prácticos, como el nivel, el tamaño o el horario.';

  @override
  String get grpYouMightLike => 'Quizá te guste';

  @override
  String get grpNoRequest => 'No has pedido unirte a este grupo.';

  @override
  String grpLeaveTitle(String name) {
    return '¿Salir de $name?';
  }

  @override
  String get grpLeaveStop =>
      'Dejarás de recibir los mensajes del grupo y los recordatorios de encuentros.';

  @override
  String get grpLeavePlace => 'Tu plaza puede ser para alguien que espera.';

  @override
  String get grpLeaveBack => 'Para volver, tendrías que pedir unirte de nuevo.';

  @override
  String get grpLeaveWhatsApp =>
      'El grupo de WhatsApp es aparte. Sal de él en WhatsApp si quieres.';

  @override
  String get grpLeave => 'Salir del grupo';

  @override
  String get grpStay => 'Quedarme';

  @override
  String grpLeft(String name) {
    return 'Has salido de $name.';
  }

  @override
  String get grpMembersOnly =>
      'Solo los miembros ven quién está en este grupo.';

  @override
  String grpMemberYou(String name) {
    return '$name (tú)';
  }

  @override
  String get grpErrorFull => 'Este grupo se acaba de llenar.';

  @override
  String get grpErrorAlreadyMember => 'Ya eres miembro de este grupo.';

  @override
  String get grpErrorAlreadyRequested =>
      'Tu solicitud ya la tiene el responsable.';

  @override
  String get grpErrorGeneric => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get volTitle => 'Voluntariado';

  @override
  String get volIntro =>
      'Dedica tu tiempo a los centros, la granja y los retiros.';

  @override
  String get volSignInTitle => 'Inicia sesión para hacer voluntariado';

  @override
  String get volSignInBody =>
      'Apuntarse a turnos es para miembros y estudiantes de la JCF. ¿Eres nuevo? El formulario de voluntariado de la web está abierto a todos.';

  @override
  String get volThisYear => 'Este año';

  @override
  String get volNextShift => 'Próximo turno';

  @override
  String get volNone => 'Ninguno aún';

  @override
  String volHoursLong(String hours) {
    return '$hours horas';
  }

  @override
  String volHoursShort(String hours) {
    return '$hours h';
  }

  @override
  String get volNeedsHelpSoon => 'Necesitan ayuda pronto';

  @override
  String get volAll => 'Todo';

  @override
  String get volNothingSoon => 'Nada urgente por ahora.';

  @override
  String get volSeeAllRoles => 'Ver todas las formas de ayudar';

  @override
  String get volMyActivities => 'Mis actividades';

  @override
  String get volLogHours => 'Registrar horas';

  @override
  String get volOpportunities => 'Oportunidades';

  @override
  String get volCatRetreat => 'Retiro';

  @override
  String get volCatFarm => 'Granja';

  @override
  String get volCatCentre => 'Centro';

  @override
  String get volCatOnline => 'En línea';

  @override
  String get volNoRoles => 'Aún no hay oportunidades aquí.';

  @override
  String get volCheckNeeded => 'Requiere validación';

  @override
  String volPeopleNeeded(int count) {
    return 'Se necesitan $count';
  }

  @override
  String volDaysOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días abiertos',
      one: '1 día abierto',
    );
    return '$_temp0';
  }

  @override
  String get volNoDays => 'Sin días abiertos';

  @override
  String get volChooseDay => 'Elegir un día';

  @override
  String get volNoDaysOpen => 'No hay días abiertos ahora';

  @override
  String get volTransportOffered => 'transporte disponible';

  @override
  String get volGoodForAnyone => 'Para cualquiera, sin experiencia';

  @override
  String volGoodForAge(int age) {
    return 'A partir de $age años, sin experiencia';
  }

  @override
  String get volApprovalNote =>
      'Un coordinador confirma cada inscripción en este puesto antes de que cuente.';

  @override
  String get volWhichDays => '¿Qué días puedes venir?';

  @override
  String get volChooseOneOrMore => 'Elige uno o varios.';

  @override
  String get volYoureGoing => 'Vas a ir';

  @override
  String get volYoureWaiting => 'En espera';

  @override
  String get volFull => 'Completo';

  @override
  String get volOpen => 'Abierto';

  @override
  String volPlaces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plazas',
      one: '1 plaza',
    );
    return '$_temp0';
  }

  @override
  String get volNeedTransport => 'Necesito transporte';

  @override
  String get volChooseDays => 'Elige tus días';

  @override
  String volSignUpFor(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Apuntarme a $count días',
      one: 'Apuntarme a 1 día',
    );
    return '$_temp0';
  }

  @override
  String get volThanks => 'Gracias';

  @override
  String volThanksName(String name) {
    return 'Gracias, $name';
  }

  @override
  String volDownFor(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Estás apuntado a $count días.',
      one: 'Estás apuntado a un día.',
    );
    return '$_temp0';
  }

  @override
  String volSeeYouThere(String name) {
    return '$name te verá allí.';
  }

  @override
  String volWaitingConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'El coordinador confirmará pronto tus $count días; te avisaremos.',
      one: 'El coordinador confirmará pronto tu día; te avisaremos.',
    );
    return '$_temp0';
  }

  @override
  String get volRemindDayBefore => 'Te lo recordaremos el día antes.';

  @override
  String get volSeeActivities => 'Mira tus turnos en Mis actividades.';

  @override
  String get volPhoneTime =>
      'Las horas se muestran en la zona horaria de tu teléfono.';

  @override
  String volAddToCalendar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Añadir los $count al calendario',
      one: 'Añadir al calendario',
    );
    return '$_temp0';
  }

  @override
  String get volDone => 'Listo';

  @override
  String get volCalendarFailed => 'No se pudo abrir tu calendario.';

  @override
  String get volFindMore => 'Buscar más formas de ayudar';

  @override
  String get volComingUp => 'Próximos';

  @override
  String volComingUpCount(int count) {
    return 'Próximos ($count)';
  }

  @override
  String get volDoneTab => 'Hechos';

  @override
  String get volNoUpcoming => 'No tienes turnos próximos.';

  @override
  String get volNoPast => 'Aún no hay turnos pasados.';

  @override
  String get volStatusConfirmed => 'Confirmado';

  @override
  String get volStatusWaiting => 'Esperando al coordinador';

  @override
  String get volStatusDeclined => 'No confirmado';

  @override
  String get volStatusCancelled => 'Cancelado';

  @override
  String get volYourShift => 'Tu turno';

  @override
  String get volCantCome => 'No puedo ir';

  @override
  String get volCantComeTitle => '¿No puedes ir?';

  @override
  String get volCantComeBody =>
      'Tu plaza será para otra persona. Gracias por avisar.';

  @override
  String get volKeepMyPlace => 'Mantener mi plaza';

  @override
  String get volFreePlace => 'Liberar mi plaza';

  @override
  String get volCancelled => 'Hecho. Tu plaza queda libre para otra persona.';

  @override
  String get volPendingNote =>
      'El coordinador aún no ha confirmado este día. Te avisaremos.';

  @override
  String volHoursRecorded(String hours) {
    return '$hours horas registradas. Gracias.';
  }

  @override
  String get volThisTime => 'Esta vez';

  @override
  String get volBring => 'Trae';

  @override
  String get volSeatSaved => 'Te guardamos un asiento';

  @override
  String get volMap => 'Mapa';

  @override
  String get volCall => 'Llamar';

  @override
  String get volWhatDidYouDo => '¿Qué hiciste?';

  @override
  String get volWhatHint => 'p. ej., equipo de bienvenida del domingo';

  @override
  String get volWhatRequired => 'Di qué hiciste.';

  @override
  String get volDate => 'Fecha';

  @override
  String get volHoursLabel => 'Horas';

  @override
  String get volFewerHours => 'Menos horas';

  @override
  String get volMoreHours => 'Más horas';

  @override
  String get volNoteOptional => 'Una nota breve (opcional)';

  @override
  String get volNoteHint => 'p. ej., recibí a los nuevos y coloqué sillas';

  @override
  String get volHoursConfirmNote =>
      'Un coordinador confirmará estas horas. Los turnos a los que te apuntaste en la app se registran solos.';

  @override
  String get volSendForConfirmation => 'Enviar para confirmar';

  @override
  String get volHoursSent => 'Enviado. Contarán cuando se confirmen.';

  @override
  String get volHoursTitle => 'Horas';

  @override
  String volYourService(int year) {
    return 'Tu servicio en $year';
  }

  @override
  String get volWaitingForConfirmation => 'Pendiente de confirmar';

  @override
  String get volNoHours => 'Aún no hay horas este año';

  @override
  String get volNoHoursBody =>
      'Los turnos se registran cuando el coordinador los marca como hechos.';

  @override
  String get volWaitingNotCounted =>
      'Las horas pendientes de confirmar aún no cuentan en los totales.';

  @override
  String get volFromShift => 'de tu turno';

  @override
  String get volLoggedByYou => 'registrado por ti';

  @override
  String get volConfirmed => 'Confirmado';

  @override
  String get volWaiting => 'En espera';

  @override
  String volAcross(String days, String places) {
    return 'en $days, en $places';
  }

  @override
  String volDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String volPlacesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lugares',
      one: '1 lugar',
    );
    return '$_temp0';
  }

  @override
  String get volThankYouQuote =>
      '«Gracias por los tomates, las sillas y la bienvenida. Cada hora se nota.»';

  @override
  String get volTeam => 'El equipo de voluntariado de la JCF';

  @override
  String get volLoadError => 'No se pudo cargar. Revisa tu conexión.';

  @override
  String get volNotFound => 'Esto ya no está disponible.';

  @override
  String get volErrorFull =>
      'Uno de esos días se acaba de llenar. Elige de nuevo.';

  @override
  String get volErrorTooYoung => 'Este puesto es para voluntarios de más edad.';

  @override
  String get volErrorAlready => 'Ya estás apuntado a uno de esos días.';

  @override
  String get volErrorClosed => 'Uno de esos días ya no está abierto.';

  @override
  String get volErrorStarted => 'Este turno ya ha empezado.';

  @override
  String get volErrorHours => 'Introduce entre ½ y 12 horas.';

  @override
  String get volErrorDate => 'Elige un día de los últimos 90 días.';

  @override
  String get volErrorGeneric => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get tmTitle => 'Testimonios';

  @override
  String get tmAll => 'Todos';

  @override
  String get tmThemePeace => 'Paz';

  @override
  String get tmThemePractice => 'Práctica';

  @override
  String get tmThemeFamily => 'Familia';

  @override
  String get tmThemeGratitude => 'Gratitud';

  @override
  String get tmThemeOther => 'Otro';

  @override
  String get tmShareYours => 'Comparte el tuyo';

  @override
  String get tmMineTitle => 'Mis testimonios';

  @override
  String get tmEmpty => 'Aún no hay testimonios aquí.';

  @override
  String get tmAMember => 'Un miembro';

  @override
  String tmSharedOn(String date) {
    return 'compartido el $date';
  }

  @override
  String get tmHealthNote => 'Una experiencia personal, no un consejo médico.';

  @override
  String get tmLoadError =>
      'No se pudieron cargar los testimonios. Revisa tu conexión.';

  @override
  String get tmNotFound => 'Este testimonio ya no está disponible.';

  @override
  String get tmShareTitle => 'Compartir un testimonio';

  @override
  String get tmSignInTitle => 'Inicia sesión para compartir un testimonio';

  @override
  String get tmSignInBody =>
      'Cualquiera puede leer testimonios. Compartir el tuyo es para miembros y estudiantes de la JCF.';

  @override
  String get tmContinue => 'Continuar';

  @override
  String get tmTitleLabel => 'Un título';

  @override
  String get tmTitleHint => 'p. ej., La paciencia volvió a casa';

  @override
  String tmTitleTooLong(int max) {
    return 'Que el título tenga menos de $max caracteres.';
  }

  @override
  String get tmBodyLabel => '¿Qué pasó?';

  @override
  String get tmBodyHint => 'Cuéntalo con tus palabras';

  @override
  String get tmDraftSaved => 'Borrador guardado';

  @override
  String tmCounter(String count, String max) {
    return '$count / $max';
  }

  @override
  String get tmBodyTooShort =>
      'Escribe un poco más, al menos una o dos frases.';

  @override
  String get tmThemeLabel => 'Tema';

  @override
  String get tmNoPhotosYet =>
      'Aún no se pueden añadir fotos en la app. Lo que importa son tus palabras.';

  @override
  String get tmBeforeYouSend => 'Antes de enviar';

  @override
  String get tmSendForReview => 'Enviar a revisión';

  @override
  String get tmEdit => 'Editar';

  @override
  String get tmShowNameAs => 'Mostrar mi nombre como';

  @override
  String get tmNameShortHint => 'Nombre, inicial y centro';

  @override
  String get tmNameFullHint => 'Nombre completo';

  @override
  String get tmNameNoneHint => 'Sin nombre';

  @override
  String get tmAlsoWebsite => 'También en la web de la JCF';

  @override
  String get tmAlsoWebsiteHint => 'Y en los materiales impresos de la JCF';

  @override
  String get tmConsentNote =>
      'Al enviarlo, aceptas que la JCF lo publique en la app como se indica arriba. Un editor lee cada testimonio y puede acortarlo. Verás cualquier cambio antes de que se publique, y puedes retirarlo cuando quieras.';

  @override
  String get tmSentTitle => 'Gracias por compartir';

  @override
  String get tmSentBody =>
      'Un editor lo leerá en una semana. Te diremos cuándo se publique o si queremos sugerir un cambio.';

  @override
  String get tmBackToFeed => 'Volver a los testimonios';

  @override
  String get tmShareAnother => 'Compartir otro';

  @override
  String get tmMineEmpty => 'Aún no has compartido ningún testimonio.';

  @override
  String get tmToday => 'Hoy';

  @override
  String tmSentOn(String date) {
    return 'Enviado el $date';
  }

  @override
  String get tmStatusWaiting => 'Pendiente de revisión';

  @override
  String get tmStatusInReview => 'En revisión';

  @override
  String get tmStatusAnswer => 'Se necesita tu respuesta';

  @override
  String get tmStatusPublished => 'Publicado';

  @override
  String get tmStatusDeclined => 'No publicado';

  @override
  String get tmStatusWithdrawn => 'Retirado';

  @override
  String get tmLineSuggested => 'El editor sugirió una versión más corta.';

  @override
  String get tmLineWaiting => 'Un editor lo leerá en una semana.';

  @override
  String tmLinePublished(String name) {
    return 'En la app · se muestra como $name';
  }

  @override
  String tmLinePublishedWeb(String name) {
    return 'En la app y en la web · se muestra como $name';
  }

  @override
  String get tmLineDeclined => 'Un editor decidió no publicarlo esta vez.';

  @override
  String get tmLineWithdrawn => 'Lo retiraste. No se muestra en ningún sitio.';

  @override
  String get tmYourTestimony => 'Tu testimonio';

  @override
  String tmFromEditor(String note) {
    return 'Del editor: «$note»';
  }

  @override
  String get tmSuggested => 'Sugerido';

  @override
  String get tmWhatYouWrote => 'Lo que escribiste';

  @override
  String get tmApprovePublish => 'Aprobar y publicar';

  @override
  String get tmKeepMine => 'Mantener mi versión';

  @override
  String get tmWithdraw => 'Retirar';

  @override
  String get tmPublishedNow => 'Publicado. Gracias por compartir.';

  @override
  String get tmKeptMine =>
      'Se mantiene tu versión. El editor la revisará de nuevo.';

  @override
  String get tmWithdrawTitle => '¿Retirar este testimonio?';

  @override
  String get tmWithdrawBody => 'Dejará de mostrarse en la app y en la web.';

  @override
  String get tmKeepIt => 'Mantenerlo';

  @override
  String get tmWithdrawn => 'Retirado.';

  @override
  String get tmEditorSaid => 'El editor dijo';

  @override
  String get tmSeeInApp => 'Verlo en la app';

  @override
  String get tmErrorBody => 'Escribe entre 20 y 2000 caracteres.';

  @override
  String get tmErrorTitle => 'Ponle un título breve.';

  @override
  String get tmErrorClosed => 'Este testimonio está cerrado.';

  @override
  String get tmErrorGeneric => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get gvTitle => 'Dar';

  @override
  String get gvHomeIntro =>
      'Tus donativos mantienen abiertos los centros, hacen crecer la granja y llevan la enseñanza a la gente.';

  @override
  String get gvGiveNow => 'Dar ahora';

  @override
  String get gvGiveMonthly => 'Dar cada mes';

  @override
  String get gvFeatured => 'Destacado';

  @override
  String get gvAllCauses => 'Todas las causas';

  @override
  String get gvSeeAll => 'Ver todo ›';

  @override
  String get gvNeededMost => 'Donde más se necesita';

  @override
  String get gvNeededMostSub => 'La fundación decide';

  @override
  String get gvMyGiving => 'Mis donativos';

  @override
  String gvThisYear(String amount) {
    return '$amount este año';
  }

  @override
  String get gvGuestHint =>
      'Cualquiera puede dar. Inicia sesión para guardar tu historial y tus recibos en un solo lugar.';

  @override
  String gvRaised(String amount) {
    return '$amount recaudados';
  }

  @override
  String gvPercentOf(int percent, String goal) {
    return '$percent % de $goal';
  }

  @override
  String gvRaisedOf(String raised, String goal) {
    return '$raised de $goal';
  }

  @override
  String get gvGoalReached => 'Meta alcanzada · gracias';

  @override
  String get gvOngoing => 'Continua';

  @override
  String gvOngoingWith(String impact) {
    return 'Continua · $impact';
  }

  @override
  String get gvCauses => 'Causas';

  @override
  String get gvChooseCause => '¿A dónde debe ir?';

  @override
  String get gvAll => 'Todas';

  @override
  String get gvNoCauses => 'No hay causas por ahora.';

  @override
  String get gvGiveToCause => 'Dar a esta causa';

  @override
  String gvGiversCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count donantes',
      one: '1 donante',
      zero: 'Aún no hay donantes',
    );
    return '$_temp0';
  }

  @override
  String gvOfGoalGivers(String goal, String givers) {
    return 'de $goal · $givers';
  }

  @override
  String get gvLatestUpdate => 'Última novedad';

  @override
  String gvLatestUpdateOn(String date) {
    return 'Última novedad · $date';
  }

  @override
  String gvStepOf(int step, int total) {
    return '$step de $total';
  }

  @override
  String get gvChooseAmount => 'Elige una cantidad';

  @override
  String gvContinueWith(String amount) {
    return 'Continuar · $amount';
  }

  @override
  String get gvGivingTo => 'Das a';

  @override
  String get gvChange => 'Cambiar';

  @override
  String get gvOneTime => 'Una vez';

  @override
  String get gvMonthly => 'Cada mes';

  @override
  String get gvOneTimeLower => 'Una vez';

  @override
  String get gvMonthlyCardOnly =>
      'Los donativos mensuales necesitan una tarjeta. Paystack la guarda de forma segura; JCF nunca la ve. El dinero móvil no se puede cobrar automáticamente.';

  @override
  String get gvAmount => 'Cantidad';

  @override
  String get gvOther => 'Otra';

  @override
  String gvOtherLabel(String currency) {
    return 'Cantidad en $currency';
  }

  @override
  String gvAmountError(String min, String max) {
    return 'Escribe una cantidad entre $min y $max.';
  }

  @override
  String gvImpactLine(String amount, String impact) {
    return '$amount: $impact.';
  }

  @override
  String get gvDetailsTitle => '¿A dónde enviamos tu recibo?';

  @override
  String get gvYourName => 'Tu nombre';

  @override
  String get gvEmail => 'Correo electrónico';

  @override
  String get gvPhoneOptional => 'Teléfono (opcional, para un recibo por SMS)';

  @override
  String get gvNameError => 'Escribe tu nombre.';

  @override
  String get gvEmailError => 'Escribe un correo para el recibo.';

  @override
  String get gvPhoneError => 'Escribe un número válido o déjalo vacío.';

  @override
  String get gvAnonymous => 'Dar de forma anónima';

  @override
  String get gvAnonymousSub =>
      'Tu nombre no aparecerá en ninguna lista de donantes';

  @override
  String get gvAreYouMember => '¿Eres miembro?';

  @override
  String get gvSignInInstead =>
      'Inicia sesión para rellenarlo y guardar tu historial';

  @override
  String get gvContinue => 'Continuar';

  @override
  String get gvSignIn => 'Iniciar sesión';

  @override
  String get gvReviewTitle => 'Revisa tu donativo';

  @override
  String gvGiveAmount(String amount) {
    return 'Dar $amount';
  }

  @override
  String get gvReceiptTo => 'Recibo para';

  @override
  String get gvShownAs => 'Se muestra como';

  @override
  String get gvAnonymousName => 'Anónimo';

  @override
  String get gvStepReceipt => 'Preparando tu recibo';

  @override
  String get gvStepMonthly => 'Activando tu donativo mensual';

  @override
  String get gvThankYou => 'Gracias';

  @override
  String gvThankYouName(String name) {
    return 'Gracias, $name';
  }

  @override
  String gvSuccessBody(String amount, String cause) {
    return 'Tus $amount ya son parte de $cause. Tu recibo está listo.';
  }

  @override
  String gvSuccessBodyGeneral(String amount) {
    return 'Tus $amount irán donde más se necesitan. Tu recibo está listo.';
  }

  @override
  String gvReceiptNumberIs(String number) {
    return 'Recibo $number';
  }

  @override
  String gvNowPercent(int percent) {
    return 'Ahora el $percent % de la meta';
  }

  @override
  String get gvMakeMonthly => '¿Hacerlo mensual?';

  @override
  String gvAmountOnDay(String amount, String day) {
    return '$amount $day de cada mes';
  }

  @override
  String gvOrdinalDay(int day, String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {'other': 'el día $day'});
    return '$_temp0';
  }

  @override
  String gvDayChip(int day, String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {'other': 'Día $day'});
    return '$_temp0';
  }

  @override
  String get gvSetUp => 'Configurar';

  @override
  String get gvViewReceipt => 'Ver recibo';

  @override
  String get gvDone => 'Listo';

  @override
  String get gvMonthlyTitle => 'Colaboración mensual';

  @override
  String gvPerMonth(String amount) {
    return '$amount / mes';
  }

  @override
  String get gvAddCardStart => 'Añadir tarjeta y empezar';

  @override
  String get gvPartnerTitle => 'Ya colaboras cada mes';

  @override
  String gvPartnerBody(String name, String amount, String date) {
    return 'Gracias, $name. Tus primeros $amount se han cobrado y el siguiente será el $date.';
  }

  @override
  String gvPartnerBodyNoDate(String name, String amount) {
    return 'Gracias, $name. Tus primeros $amount se han cobrado.';
  }

  @override
  String get gvPartnerNotStartedTitle =>
      'Tu donativo se ha cobrado, pero el mensual no se ha activado';

  @override
  String gvPartnerNotStartedBody(String amount) {
    return 'Tus $amount están registrados con su recibo. Esta tarjeta no se puede cobrar automáticamente cada mes. Puedes intentarlo con otra tarjeta.';
  }

  @override
  String get gvEachMonth => 'Cada mes';

  @override
  String get gvCard => 'Tarjeta';

  @override
  String get gvReceipts => 'Recibos';

  @override
  String get gvReceiptsEachMonth => 'En Mis donativos cada mes';

  @override
  String get gvManagePartnership => 'Gestionar colaboración';

  @override
  String get gvReceipt => 'Recibo';

  @override
  String get gvShare => 'Compartir';

  @override
  String get gvSavePdf => 'Guardar PDF';

  @override
  String get gvShareFailed => 'No se pudo abrir compartir. Inténtalo de nuevo.';

  @override
  String get gvPdfFailed => 'No se pudo crear el PDF. Inténtalo de nuevo.';

  @override
  String gvReceiptShareText(
    String number,
    String amount,
    String cause,
    String date,
  ) {
    return 'Recibo de Jan Cosmic Foundation $number: $amount para $cause, $date.';
  }

  @override
  String get gvPaid => 'Pagado';

  @override
  String get gvReceiptNo => 'N.º de recibo';

  @override
  String get gvDate => 'Fecha';

  @override
  String get gvCause => 'Causa';

  @override
  String get gvFrom => 'De';

  @override
  String get gvPaidBy => 'Pagado con';

  @override
  String get gvPaymentRef => 'Ref. de pago';

  @override
  String get gvReceiptFoot =>
      'Jan Cosmic Foundation · para tus registros. Gracias por tu generosidad.';

  @override
  String get gvForYourRecords => 'Para tus registros.';

  @override
  String get gvMethodCash => 'Efectivo';

  @override
  String gvMethodAtCentre(String method, String centre) {
    return '$method en $centre';
  }

  @override
  String get gvViaApp => 'En la app';

  @override
  String get gvStatusCompleted => 'Completado';

  @override
  String get gvStatusRecorded => 'Registrado';

  @override
  String get gvStatusRefunded => 'Reembolsado';

  @override
  String get gvStatusActive => 'Activo';

  @override
  String get gvStatusPaused => 'En pausa';

  @override
  String get gvMonthlyPartnership => 'Colaboración mensual';

  @override
  String get gvLiveGiving => 'Donativos en directo';

  @override
  String gvLiveGivingDuring(String title) {
    return 'Donativo en directo · $title';
  }

  @override
  String gvGroupWithCount(String label, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$label ($count donativos)',
    );
    return '$_temp0';
  }

  @override
  String get gvPlansIntro =>
      'Un donativo fijo cada mes permite a la fundación planificar. Cámbialo o detenlo cuando quieras.';

  @override
  String get gvPlansIntroShort => 'Cámbialo o detenlo cuando quieras';

  @override
  String gvAlreadyPartner(String amount) {
    return 'Ya das $amount cada mes. Gracias.';
  }

  @override
  String get gvOwnAmount => 'Elige tu propia cantidad';

  @override
  String get gvMonthlySignInTitle => 'Inicia sesión para dar cada mes';

  @override
  String get gvMonthlySignInBody =>
      'Una colaboración mensual va unida a tu cuenta para que puedas cambiarla, pausarla o detenerla en cualquier momento.';

  @override
  String get gvEdit => 'Editar';

  @override
  String get gvGoesTo => 'Destino';

  @override
  String get gvDayOfMonth => 'Día del mes';

  @override
  String gvFirstTodayThen(String day, String date) {
    return 'Primer donativo hoy y luego $day de cada mes. Siguiente: $date.';
  }

  @override
  String get gvCancelAnyTime =>
      'Te avisaremos tras cada donativo. Cancela cuando quieras en Mis donativos.';

  @override
  String get gvNoPartnership => 'Sin colaboración mensual';

  @override
  String get gvNoPartnershipBody => 'Empieza una cuando quieras.';

  @override
  String get gvChangedAmount => 'Cantidad cambiada desde el próximo donativo.';

  @override
  String get gvChangedCause => 'Causa cambiada.';

  @override
  String get gvChangedDay => 'Día cambiado.';

  @override
  String get gvPaused => 'En pausa. Se reanudará solo.';

  @override
  String get gvResumed => 'Tu donativo mensual se ha reanudado.';

  @override
  String get gvCancelled => 'Cancelado. No se cobrarán más donativos.';

  @override
  String gvPausedUntil(String date, String cause) {
    return 'En pausa hasta el $date · $cause';
  }

  @override
  String gvNextGiftLine(String date, String cause) {
    return 'Próximo donativo el $date · $cause';
  }

  @override
  String gvPartnerSince(String date, int count, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Colaborando desde el $date · $count donativos · $total',
      one: 'Colaborando desde el $date · 1 donativo · $total',
    );
    return '$_temp0';
  }

  @override
  String get gvLastGiftFailed =>
      'Tu último donativo mensual no se cobró. Cambia la tarjeta para seguir dando.';

  @override
  String get gvChangeAmount => 'Cambiar cantidad';

  @override
  String get gvFromNextGift => 'Desde el próximo donativo';

  @override
  String get gvChangeCause => 'Cambiar causa';

  @override
  String get gvChangeCardOrDate => 'Cambiar tarjeta o fecha';

  @override
  String get gvPause => 'Pausar';

  @override
  String get gvPauseSub => 'Durante 1, 2 o 3 meses';

  @override
  String get gvResumeNow => 'Reanudar ahora';

  @override
  String get gvResumeSub => 'El próximo donativo será en tu día habitual';

  @override
  String get gvCancelMonthly => 'Cancelar el donativo mensual';

  @override
  String get gvSave => 'Guardar';

  @override
  String get gvChangeCard => 'Cambiar tarjeta';

  @override
  String get gvChangeCardNote =>
      'La tarjeta se cambia en la página de Paystack. JCF nunca la ve.';

  @override
  String get gvPauseTitle => 'Pausar tu donativo mensual';

  @override
  String get gvPauseBody =>
      'No se cobra nada mientras está en pausa. Se reanuda solo.';

  @override
  String gvMonthsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meses',
      one: '1 mes',
    );
    return '$_temp0';
  }

  @override
  String gvPauseFor(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pausar $count meses',
      one: 'Pausar 1 mes',
    );
    return '$_temp0';
  }

  @override
  String get gvCancelTitle => '¿Cancelar tu donativo mensual?';

  @override
  String get gvCancelBody =>
      'No se cobrará nada más a partir de hoy. Tus donativos y recibos anteriores siguen en Mis donativos.';

  @override
  String get gvNeedBreak =>
      '¿Prefieres un descanso? Puedes pausarlo 1, 2 o 3 meses y se reanuda solo.';

  @override
  String get gvPauseInstead => 'Pausar en su lugar';

  @override
  String get gvWhyOptional => '¿Nos cuentas por qué? (opcional)';

  @override
  String get gvReasonMoney => 'Ando justo de dinero';

  @override
  String get gvReasonAnotherWay => 'Doy de otra forma';

  @override
  String get gvReasonCard => 'Cambié de tarjeta';

  @override
  String get gvReasonOther => 'Otro';

  @override
  String get gvCancelConfirm => 'Cancelar donativo mensual';

  @override
  String get gvKeepGiving => 'Seguir dando';

  @override
  String get gvMineSignInTitle => 'Inicia sesión para ver tus donativos';

  @override
  String get gvMineSignInBody =>
      'Aquí se guarda cada donativo vinculado a ti con su recibo: en la app, en la web o en un centro.';

  @override
  String gvGivenIn(String year) {
    return 'Dado en $year';
  }

  @override
  String gvGiftsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count donativos',
      one: '1 donativo',
      zero: 'Ningún donativo',
    );
    return '$_temp0';
  }

  @override
  String gvCausesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count causas',
      one: '1 causa',
    );
    return '$_temp0';
  }

  @override
  String gvGiftsToCauses(String gifts, String causes) {
    return '$gifts a $causes';
  }

  @override
  String gvYearSummaryLink(String year) {
    return 'Resumen de $year ›';
  }

  @override
  String gvYearSummaryTitle(String year) {
    return 'Resumen de $year';
  }

  @override
  String get gvRecentGifts => 'Donativos recientes';

  @override
  String get gvAllLink => 'Todo ›';

  @override
  String get gvNoGiftsYet => 'Aún no hay donativos';

  @override
  String gvMonthlyNextLine(String amount, String date) {
    return '$amount · próximo el $date';
  }

  @override
  String gvMonthlyPausedLine(String amount, String date) {
    return '$amount · en pausa hasta el $date';
  }

  @override
  String get gvHistory => 'Historial';

  @override
  String get gvAllCausesFilter => 'Todas las causas';

  @override
  String get gvNoGiftsFound => 'No hay donativos aquí';

  @override
  String get gvGift => 'Donativo';

  @override
  String gvToOnDate(String cause, String date) {
    return 'a $cause · $date';
  }

  @override
  String get gvRefundedNote =>
      'La oficina de finanzas reembolsó este donativo.';

  @override
  String get gvGiven => 'Dado';

  @override
  String get gvGivenOneTime => 'En la app · una vez';

  @override
  String get gvGivenMonthly => 'Colaboración mensual · tarjeta';

  @override
  String get gvGivenLive => 'Durante un directo';

  @override
  String get gvGivenRecorded => 'Registrado por la oficina';

  @override
  String get gvSomethingWrong =>
      '¿Algo no está bien con este donativo? Contacta con la oficina de finanzas.';

  @override
  String gvYearRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get gvTotalGiven => 'Total dado';

  @override
  String gvTotalGivenBy(String name) {
    return 'Total dado por $name';
  }

  @override
  String gvYearGiftsNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count donativos · cada número de recibo aparece en el PDF.',
      one: '1 donativo · su número de recibo aparece en el PDF.',
    );
    return '$_temp0';
  }

  @override
  String get gvYearNotFinal =>
      'El resumen del año es definitivo desde el 1 de enero. Este se irá actualizando hasta entonces.';

  @override
  String get gvEmailIt => 'Enviármelo por correo';

  @override
  String gvEmailedTo(String email) {
    return 'Enviado a $email.';
  }

  @override
  String get gvEmailFailed =>
      'No se pudo enviar el correo. Inténtalo de nuevo.';

  @override
  String get gvErrorPaystack =>
      'No se pudo contactar con Paystack. No se ha cambiado nada. Inténtalo de nuevo.';

  @override
  String get gvErrorAlreadyPartner =>
      'Ya tienes una colaboración mensual. Puedes cambiarla en Gestionar.';

  @override
  String get gvErrorCauseClosed =>
      'Esta causa ya no recibe donativos. Elige otra.';

  @override
  String get gvErrorGeneric => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get shEyebrow => 'De la granja de Aburi';

  @override
  String get shSearchHint => 'Busca miel, tés, arroz…';

  @override
  String shCartLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Carrito, $count artículos',
      one: 'Carrito, 1 artículo',
      zero: 'Carrito vacío',
    );
    return '$_temp0';
  }

  @override
  String get shHarvestTitle => 'Ya llegó la cosecha de esta semana';

  @override
  String get shHarvestSub => 'Empacado al pedir · recogida o entrega';

  @override
  String get shCategories => 'Categorías';

  @override
  String get shSeeAll => 'Ver todo';

  @override
  String get shPopular => 'Lo más pedido esta semana';

  @override
  String shAddToCart(String title) {
    return 'Añadir $title al carrito';
  }

  @override
  String shAdded(String title) {
    return '$title está en tu carrito';
  }

  @override
  String get shViewCart => 'Ver carrito';

  @override
  String get shEmptyShop => 'La tienda se está surtiendo. Vuelve pronto.';

  @override
  String get shMyOrdersLink => 'Mis pedidos';

  @override
  String shItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artículos',
      one: '1 artículo',
    );
    return '$_temp0';
  }

  @override
  String shPickupOnlySuffix(String items) {
    return '$items · solo recogida';
  }

  @override
  String shProductsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count productos',
      one: '1 producto',
    );
    return '$_temp0';
  }

  @override
  String get shFilter => 'Filtrar';

  @override
  String shSortChip(String sort) {
    return 'Orden: $sort';
  }

  @override
  String get shOutOfStock => 'Agotado';

  @override
  String get shNoProductsMatch => 'Ningún producto coincide con estos filtros.';

  @override
  String get shSortPopular => 'Populares';

  @override
  String get shSortNewest => 'Lo más nuevo';

  @override
  String get shSortPriceLow => 'Precio: de menor a mayor';

  @override
  String get shSortPriceHigh => 'Precio: de mayor a menor';

  @override
  String get shFilterTitle => 'Filtrar y ordenar';

  @override
  String get shClearAll => 'Borrar todo';

  @override
  String get shSortBy => 'Ordenar por';

  @override
  String get shPrice => 'Precio';

  @override
  String shPriceUnder(String amount) {
    return 'Menos de $amount';
  }

  @override
  String shPriceBetween(String low, String high) {
    return '$low–$high';
  }

  @override
  String shPriceOver(String amount) {
    return 'Más de $amount';
  }

  @override
  String get shInStockOnly => 'Solo en existencia';

  @override
  String get shCanBeDelivered => 'Se puede entregar';

  @override
  String get shCanBeDeliveredSub => 'Oculta los artículos solo de recogida';

  @override
  String shShowProducts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mostrar $count productos',
      one: 'Mostrar 1 producto',
      zero: 'Ningún producto',
    );
    return '$_temp0';
  }

  @override
  String get shClearSearch => 'Borrar búsqueda';

  @override
  String get shRecent => 'Recientes';

  @override
  String shResultsFor(int count, String query) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count resultados para «$query»',
      one: '1 resultado para «$query»',
      zero: 'Sin resultados para «$query»',
    );
    return '$_temp0';
  }

  @override
  String shDeliveryOrPickup(String size) {
    return '$size · entrega o recogida';
  }

  @override
  String shSizePickupOnly(String size) {
    return '$size · solo recogida';
  }

  @override
  String shOutOfStockBack(String note) {
    return 'Agotado · $note';
  }

  @override
  String get shAskShopNote =>
      '¿No encuentras algo? Pregunta a la tienda y te avisaremos cuando vuelva.';

  @override
  String get shSearchStart => 'Busca en la tienda por nombre o categoría.';

  @override
  String get shSearchEmpty => 'Prueba otra palabra o explora las categorías.';

  @override
  String shPhotoOf(int index, int total) {
    return '$index / $total';
  }

  @override
  String shGalleryCount(int index, int total) {
    return '$index de $total';
  }

  @override
  String get shCloseGallery => 'Cerrar galería';

  @override
  String get shOpenGallery => 'Abrir fotos';

  @override
  String get shInStock => 'En existencia';

  @override
  String shOnlyLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Solo quedan $count',
      one: 'Solo queda 1',
    );
    return '$_temp0';
  }

  @override
  String get shDeliveryInfo =>
      'Entrega en Accra, Tema y Kumasi, o recogida en un centro';

  @override
  String get shPickupOnlyInfo =>
      'Productos frescos: solo recogida en un centro, para que lleguen frescos';

  @override
  String get shQuantity => 'Cantidad';

  @override
  String get shFewer => 'Menos';

  @override
  String get shMore => 'Más';

  @override
  String shAddToCartPrice(String price) {
    return 'Añadir al carrito · $price';
  }

  @override
  String get shSizeLabel => 'Tamaño';

  @override
  String shPhotoOfProduct(String title) {
    return 'Foto de $title';
  }

  @override
  String get shCart => 'Carrito';

  @override
  String get shRemove => 'Quitar';

  @override
  String get shSubtotal => 'Subtotal';

  @override
  String get shDelivery => 'Entrega';

  @override
  String get shNextStep => 'Siguiente paso';

  @override
  String shCheckoutPrice(String price) {
    return 'Pagar · $price';
  }

  @override
  String shOnlyLeftCart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Solo quedan $count. Baja la cantidad para continuar.',
      one: 'Solo queda 1. Baja la cantidad para continuar.',
      zero: 'Agotado. Quítalo para continuar.',
    );
    return '$_temp0';
  }

  @override
  String get shUnavailable =>
      'Ya no está en la tienda. Quítalo para continuar.';

  @override
  String get shPricesUpdated => 'La tienda actualizó los precios.';

  @override
  String get shRepriceFailed =>
      'No pudimos comprobar los precios de hoy. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get shTryAgain => 'Intentar de nuevo';

  @override
  String shQuantityOf(String title, int count) {
    return 'Cantidad de $title: $count';
  }

  @override
  String get shCartEmptyTitle => 'Tu carrito está vacío';

  @override
  String get shCartEmptyBody =>
      'Miel, tés, granos y productos frescos de la granja de Aburi te esperan.';

  @override
  String get shBrowseShop => 'Explorar la tienda';

  @override
  String get shBuyAgain => 'Comprar de nuevo';

  @override
  String shBoughtIn(String price, String month) {
    return '$price · lo compraste en $month';
  }

  @override
  String get shCheckout => 'Pago';

  @override
  String shStepOf(int step, int total) {
    return '$step de $total';
  }

  @override
  String get shHowReach => '¿Cómo quieres recibirlo?';

  @override
  String get shDeliverToMe => 'Entrégamelo';

  @override
  String shZoneFee(String fee, String name) {
    return '$fee en $name';
  }

  @override
  String shWorkingDays(int min, int max) {
    return 'De $min a $max días hábiles';
  }

  @override
  String get shPickUpAtCentre => 'Recoger en un centro';

  @override
  String shPickupFreeAt(String places) {
    return 'Gratis · $places';
  }

  @override
  String get shReadyNextDay => 'Listo el siguiente día hábil';

  @override
  String get shFreshNoteNone =>
      'Los productos frescos, como las cestas de verduras y los huevos, son solo de recogida para que lleguen frescos. Tu carrito no tiene ninguno.';

  @override
  String get shFreshNoteSome =>
      'Tu carrito tiene productos frescos, que son solo de recogida para que lleguen frescos. Elige recogida o quítalos para que te entreguemos el resto.';

  @override
  String get shOutsideCities =>
      '¿Fuera de estas ciudades? Elige recogida en tu centro más cercano.';

  @override
  String get shContinue => 'Continuar';

  @override
  String get shDeliveryAddress => 'Dirección de entrega';

  @override
  String get shName => 'Nombre';

  @override
  String get shPhone => 'Teléfono';

  @override
  String get shEmail => 'Correo para tu recibo';

  @override
  String get shRegion => 'Región';

  @override
  String get shArea => 'Zona';

  @override
  String get shHouseStreet => 'Casa y calle';

  @override
  String get shLandmark => 'Punto de referencia';

  @override
  String get shLandmarkHint => 'ayuda al repartidor a encontrarte';

  @override
  String get shGps => 'GhanaPost GPS';

  @override
  String get shOptional => 'opcional';

  @override
  String shDeliveryTo(String area) {
    return 'Entrega en $area';
  }

  @override
  String get shSaveNextTime => 'Guardar para la próxima vez';

  @override
  String get shErrName => 'Escribe tu nombre.';

  @override
  String get shErrPhone => 'Escribe un teléfono al que podamos llamar.';

  @override
  String get shErrEmail => 'Escribe un correo para el recibo.';

  @override
  String get shErrRegion => 'Elige una región donde entregamos.';

  @override
  String get shErrArea => 'Escribe tu zona.';

  @override
  String get shErrStreet => 'Escribe la casa y la calle.';

  @override
  String get shErrGps =>
      'Escribe una dirección GhanaPost GPS como GA-123-4567, o déjalo vacío.';

  @override
  String get shPickupCentre => 'Centro de recogida';

  @override
  String get shYourCentre => 'Tu centro';

  @override
  String shReadyDesk(String date, String hours) {
    return 'Listo el $date · mostrador abierto $hours';
  }

  @override
  String shPickupNote(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'Te enviaremos un código de recogida cuando esté listo. Los pedidos se guardan $days días en el mostrador.',
      one:
          'Te enviaremos un código de recogida cuando esté listo. Los pedidos se guardan 1 día en el mostrador.',
    );
    return '$_temp0';
  }

  @override
  String get shYourDetails => 'Tus datos';

  @override
  String get shNoPickupCentres =>
      'Ningún centro acepta recogidas ahora mismo. Inténtalo más tarde.';

  @override
  String get shChooseCentre => 'Elige un centro.';

  @override
  String get shReviewOrder => 'Revisar pedido';

  @override
  String get shTotal => 'Total';

  @override
  String shDeliveryLine(String area) {
    return 'Entrega · $area';
  }

  @override
  String get shPickupLine => 'Recogida';

  @override
  String get shFree => 'Gratis';

  @override
  String get shChange => 'Cambiar';

  @override
  String shArrives(String range) {
    return 'Llega $range';
  }

  @override
  String shReadyOn(String date) {
    return 'Listo el $date';
  }

  @override
  String get shPayWith => 'Pagar con';

  @override
  String get shPaySecure => 'Pago seguro con Paystack.';

  @override
  String shPayAmount(String amount) {
    return 'Pagar $amount';
  }

  @override
  String get shErrOutOfStock =>
      'Algunos artículos se agotaron mientras pagabas. Tu carrito muestra lo que queda.';

  @override
  String get shErrPriceChanged =>
      'Los precios cambiaron. Revisa el nuevo total antes de pagar.';

  @override
  String get shErrFresh =>
      'Los productos frescos son solo de recogida. Elige recogida o quítalos del carrito.';

  @override
  String get shErrNoZone =>
      'Aún no entregamos en esa región. Elige recogida en un centro.';

  @override
  String get shErrGeneric => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get shStepFarm => 'Enviando tu pedido a la granja';

  @override
  String get shOrderPlaced => 'Pedido realizado';

  @override
  String shThanksName(String name) {
    return 'Gracias, $name. La granja ya está empacando tu pedido.';
  }

  @override
  String get shThanks => 'Gracias. La granja ya está empacando tu pedido.';

  @override
  String get shOrderLabel => 'Pedido';

  @override
  String get shArrivesLabel => 'Llega';

  @override
  String get shReadyLabel => 'Listo';

  @override
  String get shToLabel => 'A';

  @override
  String get shAtLabel => 'En';

  @override
  String get shPaidLabel => 'Pagado';

  @override
  String get shTextWhenOut => 'Te avisaremos por SMS cuando salga a entrega.';

  @override
  String get shTextWhenReady =>
      'Te enviaremos tu código de recogida cuando esté listo.';

  @override
  String get shTrackOrder => 'Seguir pedido';

  @override
  String get shKeepShopping => 'Seguir comprando';

  @override
  String get shViewOrder => 'Ver pedido';

  @override
  String shHeldUntil(String time) {
    return 'Tus artículos están reservados hasta las $time; después vuelven al estante. Tu carrito y tus datos de entrega están guardados.';
  }

  @override
  String shHeldMinutes(int minutes) {
    return 'Tus artículos están reservados $minutes minutos; después vuelven al estante. Tu carrito y tus datos de entrega están guardados.';
  }

  @override
  String get shHoldExpired =>
      'Se acabó el tiempo de reserva y tus artículos volvieron al estante. Vuelve a tu carrito para empezar de nuevo.';

  @override
  String get shSoldOutAfterPay =>
      'Tu pago llegó, pero un artículo se agotó justo antes. La tienda te devolverá el importe completo por el mismo medio de pago.';

  @override
  String get shMyOrders => 'Mis pedidos';

  @override
  String get shOnTheWay => 'En camino';

  @override
  String get shEarlier => 'Anteriores';

  @override
  String shOrderMeta(String date, String items, String how) {
    return '$date · $items · $how';
  }

  @override
  String get shHowDelivery => 'entrega';

  @override
  String get shHowPickup => 'recogida';

  @override
  String get shSoldOutMeta => 'agotado tras el pago';

  @override
  String get shStatusPending => 'Esperando el pago';

  @override
  String get shStatusPaid => 'Pagado';

  @override
  String get shStatusPacked => 'Empacado';

  @override
  String get shStatusReady => 'Listo para recoger';

  @override
  String get shStatusOut => 'En reparto';

  @override
  String get shStatusDelivered => 'Entregado';

  @override
  String get shStatusCollected => 'Recogido';

  @override
  String get shStatusExpired => 'No pagado';

  @override
  String get shStatusCancelled => 'Cancelado';

  @override
  String get shStatusRefundDue => 'Reembolso en camino';

  @override
  String get shStatusRefunded => 'Reembolsado';

  @override
  String get shNoOrdersTitle => 'Aún no hay pedidos';

  @override
  String get shNoOrdersBody =>
      'Cuando compres en JCF Organic, tus pedidos, códigos de recogida y recibos estarán aquí.';

  @override
  String get shVisitShop => 'Visitar la tienda';

  @override
  String get shNoOrdersNote =>
      '¿Pediste en la web? Inicia sesión con el mismo correo o teléfono y aparecerán aquí.';

  @override
  String get shPickupCode => 'Código de recogida';

  @override
  String shShowCode(String date) {
    return 'Muéstralo en el mostrador de la tienda. Recógelo antes del $date.';
  }

  @override
  String get shAwaitingCode =>
      'Tu código de recogida aparecerá aquí cuando el pedido esté listo.';

  @override
  String get shDirections => 'Cómo llegar';

  @override
  String shPaidVia(String method) {
    return 'Pagado · $method';
  }

  @override
  String get shReceipt => 'Recibo';

  @override
  String get shGetHelp => 'Obtener ayuda';

  @override
  String get shSomeoneElse =>
      '¿Lo recoge otra persona? Solo necesita el código y tu nombre.';

  @override
  String get shCancelOrder => 'Cancelar pedido';

  @override
  String get shCancelTitle => '¿Cancelar este pedido?';

  @override
  String get shCancelBody =>
      'Se puede cancelar hasta que la granja lo empaque. Un pedido pagado se reembolsa completo por el mismo medio de pago.';

  @override
  String get shCancelKeep => 'Mantener pedido';

  @override
  String get shCancelled => 'Pedido cancelado.';

  @override
  String get shCancelTooLate =>
      'La granja ya empacó este pedido y no se puede cancelar aquí. Usa Obtener ayuda.';

  @override
  String get shRefundNote =>
      'La tienda está reembolsando este pedido completo por el mismo medio de pago.';

  @override
  String shRefundedOn(String date) {
    return 'Reembolsado el $date.';
  }

  @override
  String get shDeliverTo => 'Entregar en';

  @override
  String get shOrderNotFound =>
      'No encontramos este pedido en este dispositivo. Inicia sesión con el correo con el que pediste para verlo.';

  @override
  String get shTrackTitle => 'Seguimiento';

  @override
  String get shArrivingToday => 'Llega hoy';

  @override
  String shArrivingRange(String range) {
    return 'Llega $range';
  }

  @override
  String shToAddress(String address) {
    return 'A $address';
  }

  @override
  String shAtCentre(String centre) {
    return 'En $centre';
  }

  @override
  String shRiderOnWay(String name) {
    return '$name va en camino';
  }

  @override
  String shRiderCalls(String name) {
    return '$name llamará antes de llegar';
  }

  @override
  String get shCallRider => 'Llamar al repartidor';

  @override
  String get shStepPlaced => 'Pedido realizado';

  @override
  String get shStepPaid => 'Pago confirmado';

  @override
  String get shStepPacked => 'Empacado en la granja';

  @override
  String get shStepOut => 'En reparto';

  @override
  String get shStepDelivered => 'Entregado';

  @override
  String get shStepReady => 'Listo para recoger';

  @override
  String get shStepCollected => 'Recogido';

  @override
  String get shStepNext => 'Próximamente';

  @override
  String get shNoLiveMap =>
      'El equipo marca cada paso cuando ocurre. No hay mapa en vivo; el repartidor llama antes de llegar.';

  @override
  String get shStepDone => 'Hecho';

  @override
  String get shStepNow => 'Ahora';

  @override
  String get shReceiptKind => 'JCF Organic · recibo de venta';

  @override
  String get shReceiptNo => 'N.º de recibo';

  @override
  String get shPaidBy => 'Pagado con';

  @override
  String get shPaymentRef => 'Ref. de pago';

  @override
  String shOrderOn(String reference, String date) {
    return '$reference · $date';
  }

  @override
  String get shShare => 'Compartir';

  @override
  String get shSavePdf => 'Guardar PDF';

  @override
  String get shReceiptFoot =>
      'Una compra en JCF Organic. No es una donación, así que no cuenta en Mis donaciones.';

  @override
  String shReceiptShareText(
    String number,
    String amount,
    String reference,
    String date,
  ) {
    return 'Recibo de venta de JCF Organic $number: $amount por el pedido $reference, $date.';
  }

  @override
  String get shShareFailed =>
      'No se pudo abrir el menú para compartir. Inténtalo de nuevo.';

  @override
  String get shPdfFailed => 'No se pudo obtener el PDF. Inténtalo de nuevo.';

  @override
  String get shReceiptNotReady =>
      'El recibo estará listo cuando se confirme el pago.';

  @override
  String get shLoadError => 'No se pudo cargar la tienda';

  @override
  String shDateRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get pfClose => 'Cerrar';

  @override
  String get pfEdit => 'Editar';

  @override
  String pfChangePhotoFor(String name) {
    return 'Foto de perfil de $name. Cambiar foto';
  }

  @override
  String pfStudentLevel(int level) {
    return 'Estudiante · Nivel $level';
  }

  @override
  String pfStudentLevelLong(int level) {
    return 'Estudiante, nivel $level';
  }

  @override
  String get pfPersonalInfo => 'Información personal';

  @override
  String get pfPersonalInfoSub => 'Nombre, fecha de nacimiento, profesión';

  @override
  String get pfContactInfo => 'Datos de contacto';

  @override
  String get pfPreferredCentre => 'Centro preferido';

  @override
  String get pfStatusTitle => 'Membresía y estado de estudiante';

  @override
  String get pfNoStatus => 'Lo define la oficina';

  @override
  String get pfActivitySub => 'Inscripciones, pedidos, donativos y más';

  @override
  String get pfChangesTitle => 'Cambios del perfil';

  @override
  String get pfChangesSub => 'Los cambios que enviaste a la oficina';

  @override
  String pfPendingNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cambios esperan a la oficina. Toca para verlos.',
      one: '1 cambio espera a la oficina. Toca para verlo.',
    );
    return '$_temp0';
  }

  @override
  String get pfCardWorksOffline => 'Funciona sin conexión';

  @override
  String pfCardRowSub(String number) {
    return '$number · funciona sin conexión';
  }

  @override
  String get pfPhotoTitle => 'Foto de perfil';

  @override
  String get pfPhotoNote =>
      'Tu foto va en tu carné de miembro, así que la oficina la revisa primero. Mira a la cámara, sin sombrero ni gafas de sol, sin filtros.';

  @override
  String get pfPhotosUnavailable =>
      'Las fotos de perfil aún no están disponibles. Tu carné muestra tus iniciales mientras tanto.';

  @override
  String get pfTakePhoto => 'Hacer una foto';

  @override
  String get pfChoosePhoto => 'Elegir de tus fotos';

  @override
  String get pfRemovePhoto => 'Quitar foto';

  @override
  String get pfCancel => 'Cancelar';

  @override
  String get pfRemovePhotoTitle => '¿Quitar tu foto?';

  @override
  String get pfRemovePhotoBody =>
      'Se quita de tu perfil y de tu carné al momento. Tu carné mostrará tus iniciales.';

  @override
  String get pfPhotoRemoved => 'Foto quitada';

  @override
  String get pfPhotoAdded => 'Foto nueva añadida a tus cambios';

  @override
  String get pfReviewChanges => 'Revisar cambios';

  @override
  String pfReviewChangesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Revisar $count cambios',
      one: 'Revisar 1 cambio',
    );
    return '$_temp0';
  }

  @override
  String pfOptionalLabel(String label) {
    return '$label (opcional)';
  }

  @override
  String get pfFieldWaiting => 'Un cambio espera la revisión de la oficina';

  @override
  String get pfOfficeChecks =>
      'La oficina revisa los cambios antes de que aparezcan, normalmente en 2 días laborables.';

  @override
  String get pfOfficeOnlyNote =>
      'Los nombres de los padres, la religión y cómo conociste JCF los gestiona la oficina. Pide a tu centro que los cambie.';

  @override
  String get pfPhoto => 'Foto de perfil';

  @override
  String get pfNewPhotoInChanges => 'Foto nueva en tus cambios';

  @override
  String get pfPhotoOptional => 'Opcional · la revisa la oficina';

  @override
  String get pfChange => 'Cambiar';

  @override
  String get pfGender => 'Género';

  @override
  String get pfFemale => 'Mujer';

  @override
  String get pfMale => 'Hombre';

  @override
  String get pfDateOfBirth => 'Fecha de nacimiento';

  @override
  String get pfFullName => 'Nombre completo';

  @override
  String get pfProfession => 'Profesión';

  @override
  String get pfResidence => 'Dónde vives';

  @override
  String get pfHometown => 'Ciudad natal';

  @override
  String get pfCountry => 'País';

  @override
  String get pfPhone => 'Teléfono';

  @override
  String get pfOtherPhone => 'Otro teléfono';

  @override
  String get pfEmail => 'Correo electrónico';

  @override
  String get pfPhoneNote =>
      'Tu centro puede llamarte a este número. Inicias sesión con tu correo.';

  @override
  String get pfSignInWithThis => 'inicias sesión con este';

  @override
  String get pfVerified => 'Verificado';

  @override
  String pfEmailConfirmedNote(String email) {
    return 'Correo nuevo $email confirmado. Cambia cuando la oficina lo apruebe.';
  }

  @override
  String get pfEmailCodeNote =>
      'Para cambiarlo, primero enviaremos un código al correo nuevo.';

  @override
  String get pfChangeEmail => 'Cambiar el correo de inicio de sesión';

  @override
  String get pfLeaderContact => 'El responsable del centro puede contactarme';

  @override
  String get pfLeaderContactSub =>
      'Teléfono y correo visibles para el responsable de tu centro';

  @override
  String get pfErrInvalidEmail => 'Escribe un correo como nombre@ejemplo.com.';

  @override
  String get pfEmailConfirmed =>
      'Correo confirmado. Revisa tus cambios para enviarlo.';

  @override
  String get pfEmailChangeIntro =>
      'Inicias sesión con tu correo. Enviaremos un código a la nueva dirección para comprobar que es tuya; después la oficina aprueba el cambio.';

  @override
  String get pfEmailChangeIntroNow =>
      'Inicias sesión con tu correo. Enviaremos un código a la nueva dirección para comprobar que es tuya; cambia en cuanto introduzcas el código.';

  @override
  String pfEmailChanged(String email) {
    return 'Ahora inicias sesión con $email. Se cerró la sesión en tus otros dispositivos.';
  }

  @override
  String get pfNewEmail => 'Correo nuevo';

  @override
  String pfCodeSentTo(String destination) {
    return 'Hemos enviado un código de 6 cifras a $destination. Caduca en 10 minutos.';
  }

  @override
  String get pfCode => 'Código';

  @override
  String get pfSendCode => 'Enviar código';

  @override
  String get pfConfirmCode => 'Confirmar código';

  @override
  String get pfUseAnotherEmail => 'Usar otro correo';

  @override
  String get pfSearchCentres => 'Buscar centros';

  @override
  String get pfNoCentresFound => 'Ningún centro coincide con esa búsqueda.';

  @override
  String get pfNoCentre => 'Aún sin centro';

  @override
  String get pfFollowOnline => 'Sigo en línea';

  @override
  String get pfCentreMoveNote =>
      '¿Cambias de centro? La oficina te presentará al nuevo responsable cuando se apruebe.';

  @override
  String get pfCurrent => 'Actual';

  @override
  String get pfSent => 'Enviado a la oficina';

  @override
  String pfSendChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enviar $count cambios',
      one: 'Enviar 1 cambio',
    );
    return '$_temp0';
  }

  @override
  String get pfNoChangesTitle => 'Nada que enviar todavía';

  @override
  String get pfNoChangesBody =>
      'Cambia primero tus datos y vuelve aquí para enviarlos a la oficina.';

  @override
  String get pfBackToProfile => 'Volver a mi perfil';

  @override
  String get pfReviewIntro =>
      'Se envían juntos a la oficina. Nada cambia hasta que se aprueben.';

  @override
  String get pfNoteForOffice => 'Nota para la oficina';

  @override
  String get pfUndo => 'Deshacer';

  @override
  String pfUndoField(String field) {
    return 'Deshacer el cambio de $field';
  }

  @override
  String pfWasValue(String value) {
    return 'Antes: $value';
  }

  @override
  String get pfInitialsOnly => 'Solo iniciales';

  @override
  String get pfNewPhoto => 'Foto nueva';

  @override
  String get pfNotGiven => 'Sin indicar';

  @override
  String get pfNoRequestsTitle => 'No has enviado cambios';

  @override
  String get pfNoRequestsBody =>
      'Cuando cambies tus datos, podrás seguir aquí la revisión de la oficina.';

  @override
  String get pfEarlier => 'Anteriores';

  @override
  String get pfWithdrawTitle => '¿Retirar esta solicitud?';

  @override
  String get pfWithdrawBody =>
      'Los cambios pendientes no se revisarán. Tu perfil conserva sus datos actuales.';

  @override
  String get pfKeepIt => 'Mantenerla';

  @override
  String get pfWithdraw => 'Retirar';

  @override
  String get pfWithdrawn => 'Solicitud retirada';

  @override
  String pfSentOn(String date) {
    return 'Enviado el $date · suele revisarse en 2 días laborables';
  }

  @override
  String get pfShowsCurrentUntil =>
      'Tu perfil muestra tus datos actuales hasta entonces.';

  @override
  String pfSentOnPlain(String date) {
    return 'Enviado el $date';
  }

  @override
  String pfBeforeAfter(String before, String after) {
    return '$before → $after';
  }

  @override
  String pfNotApprovedField(String field) {
    return '$field no aprobado:';
  }

  @override
  String get pfNoReasonGiven => 'Pregunta el motivo a tu centro.';

  @override
  String get pfSendNewPhoto => 'Enviar una foto nueva';

  @override
  String pfYourNote(String note) {
    return 'Tu nota: «$note»';
  }

  @override
  String get pfWithdrawRequest => 'Retirar esta solicitud';

  @override
  String get pfWaiting => 'Pendiente';

  @override
  String get pfApproved => 'Aprobado';

  @override
  String get pfNotApproved => 'No aprobado';

  @override
  String get pfWithdrawnBadge => 'Retirado';

  @override
  String get pfActive => 'Activo';

  @override
  String get pfInactive => 'No activo';

  @override
  String pfOnRecordSince(String date) {
    return 'registrado desde $date';
  }

  @override
  String get pfMemberOpens1 => 'Enseñanzas y grabaciones solo para miembros';

  @override
  String get pfMemberOpens2 => 'Preguntas en directo y programas para miembros';

  @override
  String get pfMemberOpens3 => 'Grupos del centro y voluntariado';

  @override
  String pfLevel(int level) {
    return 'Nivel $level';
  }

  @override
  String pfLevelProgress(String title, int done, int total) {
    return '$title · $done de $total lecciones';
  }

  @override
  String pfStudentOpens1(int level) {
    return 'Lecciones y prácticas del nivel $level';
  }

  @override
  String get pfStudentOpens1Plain => 'Las lecciones y prácticas de tu nivel';

  @override
  String get pfStudentOpens2 => 'Sesiones con profesores solo para estudiantes';

  @override
  String get pfNoStatusBody =>
      'Aún no constas como miembro ni estudiante. Lo define la oficina.';

  @override
  String get pfStatusSetByOffice =>
      'El estado lo define la oficina. ¿Crees que hay un error?';

  @override
  String get pfContactYourCentre => 'Contacta con tu centro';

  @override
  String get pfWhatItOpens => 'Lo que abre en la app';

  @override
  String pfCardOfflineNote(String date) {
    return 'Estás sin conexión. Este es el carné guardado en tu teléfono, actualizado el $date.';
  }

  @override
  String get pfShowQr => 'Mostrar mi código QR';

  @override
  String get pfQrStopped =>
      'El código de tu carné no funciona ahora. Contacta con tu centro para obtener uno nuevo.';

  @override
  String get pfCardInactive =>
      'Tu membresía no está activa, así que el carné no tiene código. Contacta con tu centro si es un error.';

  @override
  String get pfStatus => 'Estado';

  @override
  String get pfLastUpdated => 'Última actualización';

  @override
  String get pfOffline => 'Sin conexión';

  @override
  String get pfSavedOnPhone => 'Guardado en este teléfono';

  @override
  String get pfCardValidNote =>
      'El carné solo es válido en la app. Si tu estado cambia, se actualiza la próxima vez que tengas conexión.';

  @override
  String get pfNumberOnItsWay => 'Número en camino';

  @override
  String pfQrLabel(String name) {
    return 'Código QR de miembro de $name';
  }

  @override
  String get pfNewCodeTitle => '¿Obtener un código nuevo?';

  @override
  String get pfNewCodeBody =>
      'Tu código QR anterior deja de funcionar al momento, también cualquier copia que alguien haya hecho.';

  @override
  String get pfGetNewCode => 'Obtener un código nuevo';

  @override
  String get pfNewCodeDone => 'Código nuevo listo. El anterior ya no funciona.';

  @override
  String get pfQrTitle => 'Código QR de miembro';

  @override
  String get pfQrUnavailable => 'Sin código QR por ahora';

  @override
  String get pfFullScreen => 'Ver a pantalla completa';

  @override
  String get pfUseItFor => 'Úsalo para';

  @override
  String get pfUse1 => 'Registrar tu llegada en tu centro';

  @override
  String get pfUse2 => 'Entrar en programas para miembros';

  @override
  String get pfUse3 => 'Recoger pedidos de la tienda';

  @override
  String get pfDontPost =>
      'No lo publiques en internet. Si crees que alguien lo ha copiado, obtén un código nuevo.';

  @override
  String get pfBrightnessRaised => 'Brillo aumentado';

  @override
  String get pfFoundationName => 'Jan Cosmic Foundation';

  @override
  String get pfWorksOfflineHold =>
      'Funciona sin conexión · mantén el teléfono quieto ante el lector';

  @override
  String get pfKindRegistrations => 'Inscripciones';

  @override
  String get pfKindEvents => 'Eventos';

  @override
  String get pfKindOrders => 'Pedidos';

  @override
  String get pfKindGiving => 'Donativos';

  @override
  String get pfKindDownloads => 'Descargas';

  @override
  String get pfKindLearning => 'Aprendizaje';

  @override
  String get pfKindPractice => 'Práctica';

  @override
  String get pfKindVolunteering => 'Voluntariado';

  @override
  String pfActRegistered(String title) {
    return 'Inscripción en $title';
  }

  @override
  String pfActSignedUp(String title) {
    return 'Apuntado a $title';
  }

  @override
  String get pfActOrder => 'Pedido hecho en la tienda';

  @override
  String pfActGift(String title) {
    return 'Donativo para $title';
  }

  @override
  String get pfActGiftGeneral => 'Donativo a JCF';

  @override
  String pfActDownloaded(String title) {
    return 'Descargaste $title';
  }

  @override
  String pfActLevelDone(String title) {
    return 'Completaste $title';
  }

  @override
  String pfActLessonDone(String title) {
    return 'Terminaste $title';
  }

  @override
  String get pfActPracticeSession => 'Sesión de práctica';

  @override
  String get pfMediaVideo => 'Vídeo';

  @override
  String get pfMediaAudio => 'Audio';

  @override
  String pfSizeMb(int size) {
    return '$size MB';
  }

  @override
  String pfMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutos',
      one: '1 minuto',
    );
    return '$_temp0';
  }

  @override
  String pfHoursLogged(String hours) {
    return '$hours horas registradas';
  }

  @override
  String get pfStatusConfirmed => 'Confirmado';

  @override
  String get pfStatusPending => 'Pendiente de pago';

  @override
  String get pfStatusCancelled => 'Cancelado';

  @override
  String get pfStatusWaitlisted => 'En lista de espera';

  @override
  String pfTodayDate(String date) {
    return 'Hoy · $date';
  }

  @override
  String get pfYesterday => 'Ayer';

  @override
  String get pfAll => 'Todo';

  @override
  String get pfActivityEmptyTitle => 'Aún no hay nada';

  @override
  String get pfActivityEmptyBody =>
      'Aquí aparecerán tus inscripciones, pedidos, donativos, lecciones y prácticas.';

  @override
  String get pfShowOlder => 'Ver anteriores';

  @override
  String get pfActivity => 'Actividad';

  @override
  String get pfActivityGoneTitle => 'Esta entrada no está disponible';

  @override
  String get pfActivityGoneBody => 'Puede que se haya quitado de tu actividad.';

  @override
  String get pfRemoveActivityTitle => '¿Quitar de tu actividad?';

  @override
  String get pfRemoveActivityBody =>
      'Solo desaparece de esta lista. Tu progreso y tu racha la siguen contando.';

  @override
  String get pfRemove => 'Quitar';

  @override
  String get pfRemovedFromActivity => 'Quitado de tu actividad';

  @override
  String get pfWhen => 'Cuándo';

  @override
  String get pfLength => 'Duración';

  @override
  String get pfRecorded => 'Registrado';

  @override
  String get pfRecordedInApp => 'En la app';

  @override
  String get pfReference => 'Referencia';

  @override
  String get pfAmount => 'Importe';

  @override
  String get pfHours => 'Horas';

  @override
  String get pfStarts => 'Empieza';

  @override
  String get pfThisWeek => 'Esta semana';

  @override
  String pfSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sesiones',
      one: '1 sesión',
    );
    return '$_temp0';
  }

  @override
  String get pfInARow => 'Seguidos';

  @override
  String pfDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String get pfOpenOriginal => 'Abrir el registro completo';

  @override
  String get pfRemoveFromActivity => 'Quitar de mi actividad';

  @override
  String get pfLoadError => 'No se pudo cargar';

  @override
  String get pfLoadErrorBody => 'Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get pfTryAgain => 'Reintentar';

  @override
  String get pfSignInTitle => 'Inicia sesión para ver tu perfil';

  @override
  String get pfSignInBody =>
      'Tus datos, tu carné de miembro y tu actividad están en tu cuenta.';

  @override
  String get pfErrFieldPending =>
      'Ese dato ya tiene un cambio pendiente de la oficina.';

  @override
  String get pfErrEmailInUse =>
      'Ese correo ya está en otro registro. Pide ayuda a tu centro.';

  @override
  String get pfErrEmailNotVerified =>
      'Confirma primero el correo nuevo con su código.';

  @override
  String get pfErrInvalidCode => 'Ese código no es correcto o ha caducado.';

  @override
  String get pfErrTooManyAttempts =>
      'Demasiados intentos. Pide un código nuevo.';

  @override
  String pfErrInvalidValue(String field) {
    return 'Revisa $field e inténtalo de nuevo.';
  }

  @override
  String get pfErrNothingChanged => 'No ha cambiado nada.';

  @override
  String get pfErrPhoto => 'No se pudo usar esa foto. Prueba con otra.';

  @override
  String get pfErrNotPending => 'La oficina ya ha revisado esta solicitud.';

  @override
  String get pfErrGeneric => 'Algo ha fallado. Inténtalo de nuevo.';

  @override
  String get stateLoading => 'Cargando';

  @override
  String get stateStillLoading => 'Sigue cargando…';

  @override
  String get stateErrorTitle => 'No pudimos cargar esto';

  @override
  String get stateErrorBody => 'Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get stateTryAgain => 'Reintentar';

  @override
  String get stateRetry => 'Reintentar';

  @override
  String get stateReportProblem => 'Informar de un problema';

  @override
  String get stateOfflineSaved =>
      'Sin conexión. Se muestra una copia guardada.';

  @override
  String stateOfflineSavedAgo(String when) {
    return 'Sin conexión. Se muestra una copia guardada. Última actualización: $when.';
  }

  @override
  String get stateNotDownloaded => 'No descargado';

  @override
  String get stateNeedsConnection => 'Esto necesita conexión';

  @override
  String get stateNeedsConnectionBody =>
      'Esto no está guardado en este teléfono. Conéctate para abrirlo o descárgalo la próxima vez.';

  @override
  String stateNeedsConnectionBodyNamed(String title) {
    return '$title no está guardado en este teléfono. Conéctate para abrirlo o descárgalo la próxima vez.';
  }

  @override
  String get stateOpenDownloads => 'Abrir mis descargas';

  @override
  String get stateNotAvailable => 'No disponible';

  @override
  String get stateAccessDeniedTitle => 'Esto no está abierto para tu cuenta';

  @override
  String get stateAccessDeniedBody =>
      'Tu acceso ha terminado o tu centro lo ha cambiado. Si no lo esperabas, pueden ayudarte.';

  @override
  String get stateContactCentre => 'Contactar con tu centro';

  @override
  String get stateGoBack => 'Volver';

  @override
  String get stateMembersEyebrow => 'Miembros';

  @override
  String get stateStudentsEyebrow => 'Estudiantes';

  @override
  String get stateMemberOnlyTitle => 'Para miembros de la JCF';

  @override
  String get stateMemberOnlyBody =>
      'Esto es para miembros de un centro de la JCF. Inicia sesión con el correo que tiene tu centro.';

  @override
  String get stateFindCentre => 'Buscar un centro para hacerte miembro';

  @override
  String get stateStudentOnlyTitle => 'Parte del camino de estudiante';

  @override
  String get stateStudentOnlyBody =>
      'Tu cuenta abre las enseñanzas generales. Esto forma parte del camino de estudiante: pregunta a tu centro cómo inscribirte.';

  @override
  String stateStudentOnlyBodyNamed(String program) {
    return 'Tu cuenta abre las enseñanzas generales. Esto forma parte del programa $program: pregunta a tu centro cómo inscribirte.';
  }

  @override
  String get stateAboutStudentPath => 'Sobre el camino de estudiante';

  @override
  String get stateBackToPublic => 'Volver a las enseñanzas públicas';

  @override
  String get statePaymentPending => 'Pago pendiente';

  @override
  String get statePaymentPendingTitle => 'Aún no hemos confirmado tu pago';

  @override
  String get statePaymentPendingBody =>
      'Si lo completaste en Paystack, no se pierde nada: lo confirmamos automáticamente en unos minutos.';

  @override
  String get stateReference => 'Referencia';

  @override
  String get stateAmount => 'Importe';

  @override
  String get statePaidCheckNow => 'Ya he pagado: comprobar ahora';

  @override
  String get stateOpenPaystackAgain => 'Abrir Paystack de nuevo';

  @override
  String get stateConfirmingPayment => 'Confirmando tu pago';

  @override
  String get stateKeepAppOpen =>
      'Mantén la aplicación abierta. Suele tardar unos segundos.';

  @override
  String get stateScanQrTitle => 'Escanear un código QR';

  @override
  String get stateScanQrBody =>
      'Para registrarte en un programa o verificar un certificado, la aplicación necesita tu cámara. Solo se usa mientras escaneas.';

  @override
  String get stateAllowCamera => 'Permitir la cámara';

  @override
  String get stateEnterCodeInstead => 'Escribir el código';

  @override
  String get stateCameraOffTitle => 'El acceso a la cámara está desactivado';

  @override
  String get stateCameraOffBody =>
      'Antes rechazaste el acceso a la cámara, así que la aplicación no puede volver a pedirlo. Actívalo en Ajustes para hacer una foto de perfil o escanear códigos.';

  @override
  String get stateCameraStep1 => 'Abre Ajustes y luego Jan Cosmic Foundation';

  @override
  String get stateCameraStep2 => 'Activa Cámara';

  @override
  String get stateOpenSettings => 'Abrir Ajustes';

  @override
  String get stateChoosePhotosInstead => 'Elegir de las fotos';

  @override
  String get stateSaveToPhotosTitle => '¿Guardar en tus fotos?';

  @override
  String get stateSaveToPhotosBody =>
      'La aplicación necesita permiso para añadir esto a tu fototeca. Nunca lee tus fotos.';

  @override
  String get stateAllowAndSave => 'Permitir y guardar';

  @override
  String get stateShareInstead => 'Compartir';

  @override
  String get stateShare => 'Compartir';

  @override
  String get stateShareWhatsApp => 'WhatsApp';

  @override
  String get stateCopyLink => 'Copiar enlace';

  @override
  String get stateLinkCopied => 'Enlace copiado';

  @override
  String get stateShareCard => 'Tarjeta para compartir';

  @override
  String get stateSave => 'Guardar';

  @override
  String get stateMoreOptions => 'Más opciones';

  @override
  String get stateKeep => 'Conservar';

  @override
  String get stGroupLanguage => 'Idioma';

  @override
  String get stGroupNotifications => 'Notificaciones';

  @override
  String get stGroupMedia => 'Contenido multimedia';

  @override
  String get stGroupPrivacyAbout => 'Privacidad e información';

  @override
  String get stAppLanguage => 'Idioma de la aplicación';

  @override
  String get stContentLanguages => 'Idiomas del contenido';

  @override
  String get stNotifications => 'Notificaciones';

  @override
  String get stPracticeReminders => 'Recordatorios de práctica';

  @override
  String get stOff => 'Desactivado';

  @override
  String stRemindersOn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count activados',
      one: '1 activado',
    );
    return '$_temp0';
  }

  @override
  String get stQuality => 'Calidad de descarga';

  @override
  String get stOfflineDownloads => 'Descargas sin conexión';

  @override
  String get stWifiOnly => 'Solo wifi';

  @override
  String get stAnyNetwork => 'Wifi y datos móviles';

  @override
  String get stStorage => 'Almacenamiento';

  @override
  String get stDeleteDownloads => 'Eliminar el contenido descargado';

  @override
  String get stDataPrivacy => 'Datos y privacidad';

  @override
  String get stTerms => 'Condiciones de uso';

  @override
  String get stPrivacyPolicy => 'Política de privacidad';

  @override
  String get stAbout => 'Sobre la JCF';

  @override
  String get stContactSupport => 'Contacto y ayuda';

  @override
  String get stHelp => 'Ayuda y asistencia';

  @override
  String get stAppVersion => 'Versión de la aplicación';

  @override
  String get stSignOut => 'Cerrar sesión';

  @override
  String get stSaveFailed =>
      'No se ha guardado. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get stDone => 'Hecho';

  @override
  String get stWhatOthersSee => 'Lo que ven los demás';

  @override
  String get stNameInGroups => 'Mostrar mi nombre en las listas de grupos';

  @override
  String get stNameInGroupsSub =>
      'Los demás miembros de tus grupos ven tu nombre';

  @override
  String get stNameOnTestimonies => 'Mostrar mi nombre en los testimonios';

  @override
  String get stNameOnTestimoniesSub =>
      'Si no, los testimonios nuevos empiezan como «Un miembro»';

  @override
  String get stHelpingImprove => 'Ayúdanos a mejorar';

  @override
  String get stUsageStats => 'Estadísticas de uso';

  @override
  String get stUsageStatsSub => 'Qué pantallas se usan, nunca lo que escribes';

  @override
  String get stCrashReports => 'Informes de fallos';

  @override
  String get stCrashReportsSub =>
      'Se envían cuando la aplicación se cierra de forma inesperada';

  @override
  String get stNoAnalyticsNote =>
      'La aplicación aún no recoge estadísticas de uso ni informes de fallos. Tu elección se guarda en este teléfono y se respetará cuando se añadan.';

  @override
  String get stYourData => 'Tus datos';

  @override
  String get stGetCopy => 'Obtener una copia de mis datos';

  @override
  String get stGetCopySub => 'Se envía por correo en 30 días';

  @override
  String stExportPending(String date) {
    return 'Solicitada · te la enviaremos antes del $date';
  }

  @override
  String stExportSent(String date) {
    return 'Enviada el $date. Puedes pedirla de nuevo cuando quieras';
  }

  @override
  String get stExportConfirmTitle => '¿Pedir una copia de tus datos?';

  @override
  String get stExportConfirmBody =>
      'La oficina prepara un resumen de lo que guardamos sobre ti y lo envía a tu correo de acceso en 30 días.';

  @override
  String get stExportConfirm => 'Pedir mis datos';

  @override
  String get stExportRequested =>
      'Solicitado. Te enviaremos tus datos en 30 días.';

  @override
  String get stDeleteAccount => 'Eliminar mi cuenta';

  @override
  String get stDeleteAccountSub =>
      'Los registros de donativos y pedidos se conservan como exige la ley';

  @override
  String get stDeletionRequested => 'Eliminación de la cuenta solicitada';

  @override
  String stDeletionPendingSub(String date) {
    return 'Se hará antes del $date. Toca para cancelar la solicitud';
  }

  @override
  String get stDeletionInProgressSub => 'La oficina se está ocupando';

  @override
  String get stCancelDeletionTitle => '¿Cancelar la solicitud de eliminación?';

  @override
  String get stCancelDeletionBody =>
      'Tu cuenta sigue como está. Puedes volver a pedirlo cuando quieras.';

  @override
  String get stCancelDeletion => 'Cancelar la solicitud';

  @override
  String get stKeepRequest => 'Mantener la solicitud';

  @override
  String get stDeletionCancelled =>
      'Solicitud cancelada. Tu cuenta se mantiene.';

  @override
  String get stDeletionNotCancellable =>
      'La oficina ya ha empezado. Contacta con soporte para detenerlo.';

  @override
  String get stPrivacyGuestNote =>
      'Inicia sesión para elegir lo que ven los demás, pedir una copia de tus datos o eliminar tu cuenta.';

  @override
  String get stReadPrivacyPolicy => 'Leer la política de privacidad';

  @override
  String get stDeleteAccountTitle => 'Eliminar tu cuenta';

  @override
  String get stDeleteWhat30Days =>
      'La oficina completa tu solicitud en 30 días. Puedes cancelarla mientras esté pendiente.';

  @override
  String get stDeleteWhatSignedOut =>
      'Cuando termine, se cerrará tu sesión en todos los teléfonos y no podrás volver a entrar en la aplicación.';

  @override
  String get stDeleteWhatRemoved =>
      'Se eliminan tu perfil de la aplicación, tu foto, tu progreso y lo que hayas guardado.';

  @override
  String get stDeleteKept =>
      'Los registros de donativos y pedidos se conservan como exige la ley.';

  @override
  String get stDeleteReason => '¿Por qué te vas? (opcional)';

  @override
  String get stDeleteUnderstood =>
      'Entiendo que no se puede deshacer cuando la oficina lo complete';

  @override
  String get stRequestDeletion => 'Solicitar la eliminación de la cuenta';

  @override
  String get stDeleteConfirmTitle => '¿Eliminar tu cuenta?';

  @override
  String get stDeleteConfirmBody =>
      'La oficina eliminará tu cuenta en 30 días. Los registros de donativos y pedidos se conservan como exige la ley.';

  @override
  String get stDeleteConfirm => 'Eliminar mi cuenta';

  @override
  String get stKeepAccount => 'Mantener mi cuenta';

  @override
  String get stDeletionSentTitle => 'Solicitud enviada';

  @override
  String stDeletionSentBody(String date) {
    return 'La oficina la completará antes del $date. Hasta entonces puedes cancelarla en Datos y privacidad.';
  }

  @override
  String get stFoundationName => 'Jan Cosmic Foundation';

  @override
  String get stAboutBody =>
      'Una fundación espiritual en Ghana que enseña meditación y trabajo interior en sus centros, sus retiros y ahora esta aplicación, para quien quiera practicar.';

  @override
  String get stCentres => 'Centros';

  @override
  String get stTeachings => 'Enseñanzas';

  @override
  String get stLanguages => 'Idiomas';

  @override
  String get stOurStory => 'Nuestra historia';

  @override
  String get stOurCentres => 'Nuestros centros';

  @override
  String get stWebsite => 'Sitio web';

  @override
  String get stFollowUs => 'Síguenos';

  @override
  String get stCommonQuestions => 'Preguntas frecuentes';

  @override
  String get stTalkToUs => 'Habla con nosotros';

  @override
  String get stWhatsAppOffice => 'Escribir a la oficina por WhatsApp';

  @override
  String stWhatsAppSub(String number) {
    return '$number · suele responder en una hora';
  }

  @override
  String get stEmailSupport => 'Escribir a soporte';

  @override
  String stEmailSub(String email) {
    return '$email · en 2 días laborables';
  }

  @override
  String get stCallOffice => 'Llamar a la oficina';

  @override
  String stCallSub(String number) {
    return '$number · en horario de oficina';
  }

  @override
  String get stContactYourCentre => 'Contactar con tu centro';

  @override
  String get stNoChannels =>
      'La oficina aún no ha añadido sus datos de contacto. Usa Informar de un problema o busca un centro cercano.';

  @override
  String stOfficeHours(String days, String opens, String closes) {
    return 'La oficina atiende $days, de $opens a $closes.';
  }

  @override
  String get stAskTeacherNote =>
      'Para orientación sobre tu práctica, pregunta mejor a un maestro.';

  @override
  String get stAskTeacher => 'Preguntar a un maestro';

  @override
  String stVersionLabel(String version) {
    return 'Versión $version';
  }

  @override
  String stVersionBuildLabel(String version, String build) {
    return 'Versión $version ($build)';
  }

  @override
  String get stWhatsNew => 'Novedades de la 1.0';

  @override
  String get stWhatsNewBody =>
      'Enseñanzas, práctica y sesiones en directo en una sola aplicación, además de donativos, la tienda y tu carné de miembro.';

  @override
  String get stCopyDetails => 'Copiar datos para soporte';

  @override
  String get stDetailsCopied => 'Datos copiados';

  @override
  String get stLicences => 'Licencias de código abierto';

  @override
  String get stCopiedDetailsNote =>
      'Datos copiados: versión de la aplicación, sistema del teléfono y su versión, e idioma. Ningún dato personal.';

  @override
  String get stDeleteAllTitle => '¿Eliminar todas las descargas?';

  @override
  String stDeleteAllSummary(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos · se liberarán $size.',
      one: '1 elemento · se liberarán $size.',
    );
    return '$_temp0';
  }

  @override
  String get stDeleteAllStays =>
      'Tu progreso, tus notas y tus certificados se mantienen.';

  @override
  String get stDeleteAllAgain => 'Puedes volver a descargarlos con conexión.';

  @override
  String get stKeepLevelLessons => 'Conservar las lecciones de mi nivel actual';

  @override
  String stDeleteItems(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Eliminar $count elementos · $size',
      one: 'Eliminar 1 elemento · $size',
    );
    return '$_temp0';
  }

  @override
  String get stDownloadsDeleted => 'Descargas eliminadas';

  @override
  String stSignOutClears(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Se borran los datos personales guardados en este teléfono, incluidas $count descargas ($size) y tu carné de miembro guardado.',
      one:
          'Se borran los datos personales guardados en este teléfono, incluida 1 descarga ($size) y tu carné de miembro guardado.',
    );
    return '$_temp0';
  }

  @override
  String get stSignOutClearsCard =>
      'Se borran los datos personales guardados en este teléfono, incluido tu carné de miembro guardado.';

  @override
  String get stSignOutReminders =>
      'Se desactivan los recordatorios de práctica en este teléfono.';

  @override
  String get helpTitle => 'Ayuda y asistencia';

  @override
  String get helpSearchHint => '¿Cómo podemos ayudarte?';

  @override
  String get helpFaq => 'Preguntas frecuentes';

  @override
  String get helpFaqSub => 'Cuentas, pagos, práctica';

  @override
  String get helpContactFoundation => 'Contactar con la fundación';

  @override
  String get helpContactFoundationSub => 'WhatsApp, correo o teléfono';

  @override
  String get helpReportSub => 'Cuéntanos qué ha fallado';

  @override
  String get helpMyReports => 'Tus informes';

  @override
  String get helpMyReportsSub => 'Problemas que informaste y respuestas';

  @override
  String get helpTerms => 'Condiciones y privacidad';

  @override
  String get helpTermsSub => 'Cómo usamos tu información';

  @override
  String get faqTitle => 'Preguntas';

  @override
  String get faqAll => 'Todas';

  @override
  String get faqCatAccount => 'Cuenta';

  @override
  String get faqCatPayments => 'Pagos';

  @override
  String get faqCatPractice => 'Práctica';

  @override
  String get faqCatLearning => 'Aprendizaje';

  @override
  String get faqCatProgrammes => 'Programas';

  @override
  String get faqCatApp => 'La aplicación';

  @override
  String get faqCatOther => 'Otro';

  @override
  String get faqEnglishOnly =>
      'Estas respuestas aún no están en tu idioma. Se muestran en inglés.';

  @override
  String get faqEmptyTitle => 'Todavía no hay preguntas';

  @override
  String get faqNoMatchTitle => 'No hay coincidencias';

  @override
  String get faqEmptyBody =>
      'Prueba con otras palabras o cuéntanos qué necesitas.';

  @override
  String get faqHelpful => '¿Te ha resultado útil?';

  @override
  String get faqYes => 'Sí';

  @override
  String get faqNo => 'No';

  @override
  String get faqThanks => 'Gracias por decírnoslo.';

  @override
  String get rpWhatWentWrong => '¿Qué ha fallado?';

  @override
  String get rpCatBroken => 'Algo no funciona';

  @override
  String get rpCatPayment => 'Pago';

  @override
  String get rpCatContent => 'Contenido';

  @override
  String get rpCatOther => 'Otro';

  @override
  String get rpTellUsMore => 'Cuéntanos más';

  @override
  String rpCount(int count, int max) {
    return '$count / $max';
  }

  @override
  String get rpAttach => 'Adjuntar una captura de pantalla';

  @override
  String get rpAttached =>
      'Captura adjunta. Solo se envía porque tú la elegiste.';

  @override
  String get rpRemoveScreenshot => 'Quitar la captura';

  @override
  String get rpIncludeContext =>
      'Incluir la versión de la aplicación y la pantalla en la que estaba';

  @override
  String get rpIncludeContextSub =>
      'Además del sistema y el idioma del teléfono. Nunca tu nombre ni tus mensajes.';

  @override
  String get rpPrivacyNote =>
      'Si has iniciado sesión, la oficina ve el informe en tu registro para poder responder. No incluyas contraseñas ni números de tarjeta.';

  @override
  String get rpSend => 'Enviar informe';

  @override
  String get rpErrCategory => 'Elige qué ha fallado.';

  @override
  String get rpErrDetails => 'Cuéntanos un poco qué ha pasado.';

  @override
  String get rpErrTooLong =>
      'Es demasiado largo. No superes los 1000 caracteres.';

  @override
  String get rpErrScreenshot =>
      'No se pudo usar esa captura. Prueba con otra o envía sin ella.';

  @override
  String get rpErrScreenshotsOff =>
      'Aún no se pueden recibir capturas. Quítala y envía el informe.';

  @override
  String get rpErrSend =>
      'No se ha enviado. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get rpSentTitle => 'Gracias, informe enviado';

  @override
  String get rpSentBody =>
      'La oficina lee todos los informes. Si has iniciado sesión, la respuesta llegará a tus notificaciones.';

  @override
  String get rpStatusOpen => 'Recibido';

  @override
  String get rpStatusInProgress => 'En revisión';

  @override
  String get rpStatusResolved => 'Resuelto';

  @override
  String get rpStatusClosed => 'Cerrado';

  @override
  String get rpReplyFromOffice => 'Respuesta de la oficina';

  @override
  String get rpNoReportsTitle => 'Aún no hay informes';

  @override
  String get rpNoReportsBody =>
      'Los problemas que informes con la sesión iniciada aparecen aquí con la respuesta de la oficina.';

  @override
  String centreThisDayOnly(String day) {
    return 'Solo este $day:';
  }

  @override
  String centreAddWeekdaysToCalendar(String weekday) {
    String _temp0 = intl.Intl.selectLogic(weekday, {
      '1': 'Añadir los lunes a mi calendario',
      '2': 'Añadir los martes a mi calendario',
      '3': 'Añadir los miércoles a mi calendario',
      '4': 'Añadir los jueves a mi calendario',
      '5': 'Añadir los viernes a mi calendario',
      '6': 'Añadir los sábados a mi calendario',
      '7': 'Añadir los domingos a mi calendario',
      'other': 'Añadir a mi calendario',
    });
    return '$_temp0';
  }

  @override
  String get centreAddToCalendar => 'Añadir a mi calendario';

  @override
  String get centreCalendarPick => '¿Qué encuentro?';

  @override
  String get centreCalendarPickSub => 'Se añade a tu calendario cada semana.';

  @override
  String centreEveryWeekday(String day, String time) {
    return 'Cada $day · $time';
  }

  @override
  String get centreCalendarFailed => 'No se pudo abrir tu calendario.';

  @override
  String get authNewHere => '¿Nuevo en JCF?';

  @override
  String get authCreateAccount => 'Crear una cuenta';

  @override
  String get signUpTitle => 'Crea tu cuenta';

  @override
  String get signUpSub =>
      'Dinos tu nombre y tu correo. Te enviaremos un código de 6 dígitos para confirmarlo.';

  @override
  String get givenNameLabel => 'Nombre';

  @override
  String get familyNameLabel => 'Apellidos';

  @override
  String get authNameTooShort => 'Escribe al menos 2 letras.';

  @override
  String get authHaveAccount => '¿Ya tienes una cuenta?';

  @override
  String get authSignInInstead => 'Iniciar sesión';

  @override
  String get authTooSoon => 'Espera un minuto antes de pedir otro código.';

  @override
  String get authIncorrectCode =>
      'Ese código no es correcto. Revísalo e inténtalo de nuevo.';

  @override
  String get authCodeExpired => 'Ese código ha caducado. Pide uno nuevo.';

  @override
  String get authNoAccountNote =>
      'Si este correo aún no tiene cuenta, te hemos enviado un correo para crear una.';

  @override
  String get authNetworkError =>
      'No se pudo conectar con JCF. Comprueba tu conexión e inténtalo de nuevo.';
}
