// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get begin => 'Commencer';

  @override
  String get continueAsGuest => 'Continuer en invité';

  @override
  String get signIn => 'Se connecter';

  @override
  String get welcomeHeadline => 'Un chemin de liberté et de conscience';

  @override
  String get welcomeSub =>
      'Enseignements, pratique et service pour\nles chercheurs sincères prêts à se tourner vers l\'intérieur.';

  @override
  String get onboardTitle1 => 'La sagesse pour le voyage';

  @override
  String get onboardBody1 =>
      'Regardez, écoutez et lisez des enseignements qui\nnourrissent la conscience et une vie éveillée.';

  @override
  String get onboardTitle2 => 'Allez plus loin avec InnerSpace';

  @override
  String get onboardBody2 =>
      'Construisez une pratique régulière, suivez vos progrès\net avancez sur un chemin guidé d\'étude intérieure.';

  @override
  String get onboardTitle3 => 'Apprendre, se réunir et servir';

  @override
  String get onboardBody3 =>
      'Rejoignez des programmes, connectez-vous aux centres\net contribuez à faire avancer l\'œuvre.';

  @override
  String get next => 'Suivant';

  @override
  String get skip => 'Passer';

  @override
  String get back => 'Retour';

  @override
  String get continueLabel => 'Continuer';

  @override
  String pageCounter(int current, int total) {
    return '$current sur $total';
  }

  @override
  String get chooseLanguage => 'Choisissez votre langue';

  @override
  String get changeAnytimeSettings =>
      'Vous pourrez la changer à tout moment dans les Réglages.';

  @override
  String get searchLanguages => 'Rechercher une langue';

  @override
  String get moreLanguages => 'Plus de langues';

  @override
  String get fewerLanguages => 'Moins de langues';

  @override
  String get comingSoon => 'Bientôt disponible';

  @override
  String get howToContinue => 'Comment souhaitez-vous\ncontinuer ?';

  @override
  String get pathSubtitle =>
      'Explorez les enseignements publics en invité, ou connectez-vous\npour votre espace membre ou étudiant.';

  @override
  String get memberOrStudent => 'Membre ou étudiant';

  @override
  String get memberCardBody =>
      'Accédez à votre apprentissage, votre pratique et votre activité.';

  @override
  String get guest => 'Invité';

  @override
  String get guestCardBody =>
      'Parcourez les enseignements et programmes publics.';

  @override
  String get otpNote =>
      'Pas de mot de passe. Nous vous enverrons un code unique.';

  @override
  String get brandTagline => 'UNE VIE CONSCIENTE POUR UNE HUMANITÉ MEILLEURE';

  @override
  String get stayConnected => 'Restez connecté';

  @override
  String get stayConnectedSub =>
      'Recevez l\'inspiration quotidienne, des rappels de pratique\net les actualités importantes des programmes.';

  @override
  String get dailyInspiration => 'Inspiration quotidienne';

  @override
  String get practiceReminders => 'Rappels de pratique';

  @override
  String get programmeUpdates => 'Actualités des programmes';

  @override
  String get enableNotifications => 'Activer les notifications';

  @override
  String get notNow => 'Pas maintenant';

  @override
  String get welcomeBack => 'Bon retour';

  @override
  String get signInOptionsSub =>
      'Connectez-vous avec le numéro de téléphone ou l’adresse e-mail enregistrés auprès de la Jan Cosmic Foundation.';

  @override
  String get secureAndPrivate => 'SÉCURISÉ ET PRIVÉ';

  @override
  String get continueWithPhone => 'Continuer avec le téléphone';

  @override
  String get continueWithEmail => 'Continuer avec l\'e-mail';

  @override
  String get noPasswordNeeded => 'Pas de mot de passe requis.';

  @override
  String get phoneNumber => 'Numéro de téléphone';

  @override
  String get emailAddress => 'Adresse e-mail';

  @override
  String get sendCode => 'Envoyer le code';

  @override
  String get codeSentPhone =>
      'Nous avons envoyé un code à 6 chiffres sur votre téléphone.';

  @override
  String get codeSentEmail =>
      'Nous avons envoyé un code à 6 chiffres à votre adresse e-mail.';

  @override
  String get verificationCode => 'Code à 6 chiffres';

  @override
  String get verifySignIn => 'Vérifier et se connecter';

  @override
  String get invalidCode => 'Code invalide ou expiré.';

  @override
  String get startOver => 'Utiliser un autre téléphone ou e-mail';

  @override
  String get genericError => 'Une erreur s\'est produite. Veuillez réessayer.';

  @override
  String get signInWithPhone => 'Connectez-vous avec votre téléphone';

  @override
  String get signInWithEmail => 'Connectez-vous avec votre e-mail';

  @override
  String get oneTimeCodeSub =>
      'Nous vous enverrons un code de vérification à usage unique.';

  @override
  String get useEmailInstead => 'Utiliser l’e-mail';

  @override
  String get usePhoneInstead => 'Utiliser le téléphone';

  @override
  String get phoneMatchNote =>
      'Votre numéro doit correspondre à votre\ndossier JCF approuvé.';

  @override
  String get emailMatchNote =>
      'Votre e-mail doit correspondre à votre\ndossier JCF approuvé.';

  @override
  String get enterVerificationCode => 'Saisissez le code de vérification';

  @override
  String codeSentToMasked(String destination) {
    return 'Nous avons envoyé un code à 6 chiffres à $destination.';
  }

  @override
  String get verifyAndContinue => 'Vérifier et continuer';

  @override
  String resendCodeIn(String time) {
    return 'Renvoyer le code dans $time';
  }

  @override
  String get changePhoneNumber => 'Changer de numéro de téléphone';

  @override
  String get changeEmailAddress => 'Changer d\'adresse e-mail';

  @override
  String get didntReceiveCode => 'Vous n’avez pas reçu le code ?';

  @override
  String get resendHelpSub =>
      'Vérifiez vos messages ou demandez un nouveau code de vérification.';

  @override
  String get resendCode => 'Renvoyer le code';

  @override
  String get contactSupport => 'Contacter l\'assistance';

  @override
  String get recordNotFoundTitle => 'Nous n’avons pas trouvé vos coordonnées';

  @override
  String get recordNotFoundSub =>
      'Le numéro ou l\'e-mail saisi n\'est lié à aucun\ndossier JCF approuvé.';

  @override
  String get tryAnotherDetail => 'Essayer une autre donnée';

  @override
  String get approvalPendingChip => 'Approbation en attente';

  @override
  String get accessReviewTitle => 'Votre accès est en cours d’examen';

  @override
  String get accessReviewSub =>
      'Nous avons trouvé votre dossier, mais votre accès membre ou étudiant n’a pas encore été approuvé.';

  @override
  String get browseWhileWaiting =>
      'Vous pouvez continuer à parcourir les\nenseignements publics en attendant.';

  @override
  String get checkAgain => 'Vérifier à nouveau';

  @override
  String get stillPending => 'Toujours en attente — revenez bientôt.';

  @override
  String get memberStudentContent => 'CONTENU ÉTUDIANT';

  @override
  String get signInToContinue => 'Connectez-vous pour continuer';

  @override
  String get premiumTeachingSub =>
      'Cet enseignement est réservé aux étudiants JCF approuvés.';

  @override
  String get returnToPublicTeachings => 'Retour aux enseignements publics';

  @override
  String get sessionExpiredTitle => 'Votre session a expiré';

  @override
  String get sessionExpiredSub =>
      'Pour votre sécurité, veuillez confirmer à nouveau votre identité pour continuer.';

  @override
  String get signInAgain => 'Se reconnecter';

  @override
  String get signOutQuestion => 'Se déconnecter ?';

  @override
  String get signOutWarning =>
      'Il vous faudra un nouveau code de vérification pour accéder à nouveau à votre compte.';

  @override
  String get signOutConfirm => 'Se déconnecter';

  @override
  String get staySignedIn => 'Rester connecté';

  @override
  String get tabHome => 'Accueil';

  @override
  String get tabLearn => 'Apprendre';

  @override
  String get tabPractice => 'Pratique';

  @override
  String get tabPrograms => 'Programmes';

  @override
  String get tabMore => 'Plus';

  @override
  String get dailyInspirationEyebrow => 'INSPIRATION DU JOUR';

  @override
  String get defaultQuote =>
      '« La liberté commence quand la conscience devient votre façon de vivre. »';

  @override
  String get readReflection => 'Lire la réflexion';

  @override
  String get beginYourJourney => 'Commencez votre parcours';

  @override
  String get seeAll => 'Tout voir';

  @override
  String get watchATeaching => 'Regarder un enseignement';

  @override
  String get watchTeachingSub => 'Des clés pour un avenir plus lumineux';

  @override
  String get tryAPractice => 'Essayer une pratique';

  @override
  String get tryPracticeSub => 'Des outils simples pour le quotidien';

  @override
  String get findAProgramme => 'Trouver un programme';

  @override
  String get findProgrammeSub => 'Approfondissez à votre rythme';

  @override
  String get liveUpcoming => 'En direct et à venir';

  @override
  String get latestPublicTeachings => 'Derniers enseignements publics';

  @override
  String get signInBanner => 'Connectez-vous à votre espace membre ou étudiant';

  @override
  String get signInBannerSub =>
      'Connectez-vous pour les pratiques, les programmes et plus encore.';

  @override
  String greetingMorning(String name) {
    return 'Bonjour, $name';
  }

  @override
  String greetingAfternoon(String name) {
    return 'Bon après-midi, $name';
  }

  @override
  String greetingEvening(String name) {
    return 'Bonsoir, $name';
  }

  @override
  String welcomeBackName(String name) {
    return 'Bon retour,\n$name';
  }

  @override
  String get studentChip => 'Étudiant';

  @override
  String get studentTagline => 'Un esprit plus calme. Un vous plus lumineux.';

  @override
  String get continueLearningEyebrow => 'REPRENDRE L\'APPRENTISSAGE';

  @override
  String get resume => 'Reprendre';

  @override
  String get upcomingEyebrow => 'À VENIR';

  @override
  String get viewDetails => 'Voir les détails';

  @override
  String get announcementEyebrow => 'ANNONCE';

  @override
  String get learnMore => 'En savoir plus';

  @override
  String get myCard => 'Ma carte';

  @override
  String get consultationAction => 'Consultation';

  @override
  String get consultationSub => 'Demander conseil';

  @override
  String get giveAction => 'Donner';

  @override
  String get giveSub => 'Soutenir notre œuvre';

  @override
  String get myGroups => 'Mes groupes';

  @override
  String get myGroupsSub => 'Se connecter et grandir';

  @override
  String get innerspaceJourneyEyebrow => 'PARCOURS INNERSPACE';

  @override
  String get continueLesson => 'Continuer la leçon';

  @override
  String get todaysPractice => 'La pratique du jour';

  @override
  String get startLabel => 'Commencer';

  @override
  String get quickActions => 'Actions rapides';

  @override
  String get quickActionsSub => 'Tout ce qu\'il vous faut, à portée de main.';

  @override
  String get membershipCardTitle => 'Carte de membre';

  @override
  String get membershipCardSub => 'Votre identité Jan Cosmic';

  @override
  String get bookConsultation => 'Réserver une consultation';

  @override
  String get bookConsultationSub => 'Échanger avec nos guides';

  @override
  String get giveTileSub => 'Soutenir un lendemain meilleur';

  @override
  String get myGroupsTileSub => 'Trouver votre communauté';

  @override
  String get guidanceRequest => 'Accompagnement';

  @override
  String get guidanceRequestSub => 'Demander. Explorer. Évoluer.';

  @override
  String get findCentre => 'Trouver un centre';

  @override
  String get findCentreSub =>
      'Localisez un centre Jan Cosmic près de chez vous';

  @override
  String get myRegistrations => 'Mes inscriptions';

  @override
  String get myRegistrationsSub =>
      'Les événements et programmes auxquels vous participez';

  @override
  String get shopTitle => 'Boutique';

  @override
  String get shopSub => 'Des choix conscients pour un monde meilleur';

  @override
  String get downloadsTitle => 'Téléchargements';

  @override
  String get downloadsSub => 'Des ressources pour votre chemin';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get settingsSub => 'Personnalisez votre expérience';

  @override
  String get comingSoonTitle => 'Bientôt disponible';

  @override
  String get comingSoonBody =>
      'Cette partie de l\'application arrive.\nRevenez bientôt.';

  @override
  String get exploreRelated => 'Explorer l\'enseignement lié';

  @override
  String get shareLabel => 'Partager';

  @override
  String get shareInspirationTitle => 'Partager l\'inspiration';

  @override
  String get shareInspirationSub =>
      'Créez et partagez un message qui élève.\nDiffusez la conscience. Inspirez un lendemain meilleur.';

  @override
  String get chooseStyle => 'Choisissez un style';

  @override
  String get differentLooks => 'Des styles différents. Le même message.';

  @override
  String get styleLight => 'Clair';

  @override
  String get styleCosmic => 'Cosmique';

  @override
  String get styleMinimal => 'Minimal';

  @override
  String get continueLearningTitle => 'Reprendre l\'apprentissage';

  @override
  String activeSeriesCount(int count) {
    return '$count séries en cours';
  }

  @override
  String lessonsCompletedCount(int count) {
    return '$count leçons terminées';
  }

  @override
  String get resumeLesson => 'Reprendre la leçon';

  @override
  String lessonXofY(int x, int y) {
    return 'Leçon $x sur $y';
  }

  @override
  String get recentlyViewed => 'Vu récemment';

  @override
  String get filterAll => 'Tout';

  @override
  String get filterVideo => 'Vidéo';

  @override
  String get filterAudio => 'Audio';

  @override
  String get viewedToday => 'Vu aujourd\'hui';

  @override
  String get viewedYesterday => 'Vu hier';

  @override
  String viewedDaysAgo(int days) {
    return 'Vu il y a $days jours';
  }

  @override
  String get markComplete => 'Marquer comme terminé';

  @override
  String get completedLabel => 'Terminé';

  @override
  String get nothingInProgress =>
      'Rien en cours pour l\'instant.\nOuvrez une leçon pour commencer votre chemin.';

  @override
  String get continuePracticeTitle => 'Poursuivre la pratique';

  @override
  String get practiceTagline =>
      'Un vous plus conscient, un monde plus lumineux.';

  @override
  String dayStreak(int days) {
    return 'Série de $days jours';
  }

  @override
  String get keepGoing => 'Continuez !';

  @override
  String practicesCount(int count) {
    return '$count pratiques';
  }

  @override
  String get thisWeekShort => 'cette semaine';

  @override
  String get todaysPracticeEyebrow => 'Pratique du jour';

  @override
  String get guidedAudio => 'Audio guidé';

  @override
  String minutesShort(int min) {
    return '$min min';
  }

  @override
  String get thisWeekTitle => 'Cette semaine';

  @override
  String get yourProgress => 'Vos progrès';

  @override
  String get weeklyGoal => 'Objectif hebdo';

  @override
  String nOfGoalPractices(int done, int goal) {
    return '$done sur $goal pratiques';
  }

  @override
  String get yourPractices => 'Vos pratiques';

  @override
  String get viewPracticeHistory => 'Voir l\'historique des pratiques';

  @override
  String get playAudio => 'Écouter l\'audio';

  @override
  String get markDone => 'Marquer comme faite';

  @override
  String get doneToday => 'Fait pour aujourd\'hui';

  @override
  String get upcomingActivitiesTitle => 'Activités à venir';

  @override
  String get upcomingActivitiesTagline =>
      'Participez, apprenez et grandissez ensemble';

  @override
  String get filterProgrammes => 'Programmes';

  @override
  String get filterLive => 'En direct';

  @override
  String get filterPractice => 'Pratique';

  @override
  String get todaySection => 'Aujourd\'hui';

  @override
  String get tomorrowSection => 'Demain';

  @override
  String get laterSection => 'Plus tard';

  @override
  String get liveSoonBadge => 'Bientôt en direct';

  @override
  String get onlineLabel => 'En ligne';

  @override
  String get audiencePublic => 'Ouvert à tous';

  @override
  String get audienceStudents => 'Étudiants uniquement';

  @override
  String get reminderOnSnack => 'Rappel activé — nous vous préviendrons.';

  @override
  String get reminderOffSnack => 'Rappel supprimé.';

  @override
  String get signInForReminders => 'Connectez-vous pour définir des rappels.';

  @override
  String get noUpcoming => 'Rien de prévu pour l\'instant. Revenez bientôt.';

  @override
  String get announcementsTitle => 'Annonces';

  @override
  String get announcementsTagline =>
      'Restez informé des dernières nouvelles de la communauté JCF.';

  @override
  String get chipGeneral => 'Général';

  @override
  String get chipStudents => 'Étudiants';

  @override
  String get pinnedAnnouncement => 'Annonce épinglée';

  @override
  String get noAnnouncements =>
      'Aucune annonce pour l\'instant. Revenez bientôt.';

  @override
  String get headerTagline => 'La conscience pour un avenir meilleur';

  @override
  String get searchTitle => 'Recherche';

  @override
  String get searchJcfTitle => 'Rechercher JCF';

  @override
  String get searchHint => 'Enseignements, programmes et plus';

  @override
  String get recentSearches => 'Recherches récentes';

  @override
  String get clearLabel => 'Effacer';

  @override
  String get browseByCategory => 'Parcourir par catégorie';

  @override
  String get categoryTeachings => 'Enseignements';

  @override
  String get categoryPractices => 'Pratiques';

  @override
  String get categoryProgrammes => 'Programmes';

  @override
  String get categoryEvents => 'Événements';

  @override
  String get categoryCentres => 'Centres';

  @override
  String get popularSearches => 'Recherches populaires';

  @override
  String resultsFor(int count, String query) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count résultats',
      one: '1 résultat',
    );
    return '$_temp0 pour « $query »';
  }

  @override
  String noResults(String query) {
    return 'Aucun résultat pour « $query ». Essayez un autre mot.';
  }

  @override
  String get allLevelsChip => 'Tous niveaux';

  @override
  String get kindVideo => 'Vidéo';

  @override
  String get kindAudio => 'Audio';

  @override
  String get kindPractice => 'Pratique';

  @override
  String get kindProgramme => 'Programme';

  @override
  String get kindEvent => 'Événement';

  @override
  String get kindCentre => 'Centre';

  @override
  String get kindAnnouncement => 'Annonce';

  @override
  String get alreadyPartOfJcf => 'Membre ou étudiant ?';

  @override
  String get statusLive => 'En direct';

  @override
  String get statusStartingSoon => 'Commence bientôt';

  @override
  String get statusUpcoming => 'À venir';

  @override
  String get joinLive => 'Rejoindre le direct';

  @override
  String get welcomeBackGeneric => 'Bon retour';

  @override
  String get continueYourJourney => 'Continuez votre chemin';

  @override
  String get viewActivity => 'Voir l\'activité';

  @override
  String get continueLearningCta => 'Continuer l\'apprentissage';

  @override
  String get continuePracticeCta => 'Continuer la pratique';

  @override
  String get watchNow => 'Regarder';

  @override
  String get listenNow => 'Écouter';

  @override
  String get readNow => 'Lire';

  @override
  String get startCourse => 'Commencer le cours';

  @override
  String get exploreSeries => 'Explorer la série';

  @override
  String get communitySection => 'Communauté';

  @override
  String get readUpdate => 'Lire l\'actualité';

  @override
  String get quickActionsTitle => 'Actions rapides';

  @override
  String get myLibrary => 'Ma bibliothèque';

  @override
  String get myPrograms => 'Mes programmes';

  @override
  String get savedLabel => 'Enregistrés';

  @override
  String get downloadsLabel => 'Téléchargements';

  @override
  String lessonProgress(int done, int total) {
    return '$done sur $total leçons';
  }

  @override
  String remainingTime(int minutes) {
    return '$minutes min restantes';
  }

  @override
  String get watchReplay => 'Voir le replay';

  @override
  String get noUpcomingEvents => 'Aucun événement à venir';

  @override
  String get offlineShowingSaved => 'Hors ligne — contenu enregistré';

  @override
  String get retryLabel => 'Réessayer';

  @override
  String get sectionUnavailable => 'Cette section n\'a pas pu se charger.';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get profileTitle => 'Profil';

  @override
  String get studentChipLabel => 'Étudiant';

  @override
  String get myProgramEyebrow => 'MON PROGRAMME';

  @override
  String get continueProgram => 'Continuer le programme';

  @override
  String get viewAllPrograms => 'Voir tous les programmes';

  @override
  String get todaysLearning => 'Pratique du jour';

  @override
  String get nextLiveClass => 'Prochain cours en direct';

  @override
  String get viewSchedule => 'Voir le planning';

  @override
  String get yourProgressTitle => 'Votre progression';

  @override
  String get mentorSupport => 'Accompagnement';

  @override
  String get importantUpdates => 'Informations importantes';

  @override
  String get startLesson => 'Commencer la leçon';

  @override
  String get nextLesson => 'Leçon suivante';

  @override
  String get reviewLesson => 'Revoir la leçon';

  @override
  String get beginPractice => 'Commencer la pratique';

  @override
  String get reviewPractice => 'Revoir la pratique';

  @override
  String get completeNow => 'Terminer maintenant';

  @override
  String get allCaughtUp => 'Vous êtes à jour';

  @override
  String get joinClass => 'Rejoindre le cours';

  @override
  String get viewClassSummary => 'Voir le résumé';

  @override
  String get viewUpdate => 'Voir la mise à jour';

  @override
  String get statusMissed => 'Manqué';

  @override
  String get statusCancelled => 'Annulé';

  @override
  String get statusReplay => 'Rediffusion';

  @override
  String get statusNotStarted => 'Non commencé';

  @override
  String get statusInProgress => 'En cours';

  @override
  String get statusCompleted => 'Terminé';

  @override
  String get statusDueSoon => 'Bientôt dû';

  @override
  String get statusOverdue => 'En retard';

  @override
  String get statusExcused => 'Dispensé';

  @override
  String get priorityUrgent => 'Urgent';

  @override
  String get priorityImportant => 'Important';

  @override
  String get messageMentor => 'Écrire au mentor';

  @override
  String get viewMentor => 'Voir le mentor';

  @override
  String get noMentorAssigned =>
      'Aucun mentor attribué - le support du programme peut vous aider.';

  @override
  String get viewProgress => 'Voir la progression';

  @override
  String get milestoneLocked => 'Verrouillé';

  @override
  String get milestoneAchieved => 'Atteint';

  @override
  String get myCourses => 'Mes cours';

  @override
  String get scheduleLabel => 'Planning';

  @override
  String get assignmentsLabel => 'Devoirs';

  @override
  String lessonsCompleted(int done, int total) {
    return '$done sur $total leçons';
  }

  @override
  String practicesCompleted(int done, int total) {
    return '$done sur $total pratiques';
  }

  @override
  String programProgressSemantics(int percent) {
    return 'Progression du programme, $percent pour cent.';
  }

  @override
  String dueLabel(String date) {
    return 'Pour le $date';
  }

  @override
  String get accessExpiredTitle => 'Votre accès a expiré';

  @override
  String get programPausedTitle => 'Ce programme est en pause';

  @override
  String get noProgramEnrolled =>
      'Vous n\'êtes pas encore inscrit à un programme.';

  @override
  String get pauseAndReflect => 'Pause et réflexion';

  @override
  String get markAsReflected => 'Marquer comme médité';

  @override
  String get reflectedLabel => 'Médité';

  @override
  String get undoReflected => 'Annuler';

  @override
  String get saveForLater => 'Enregistrer';

  @override
  String get savedLabel2 => 'Enregistré';

  @override
  String get continueReflecting => 'Continuer la réflexion';

  @override
  String get shareAsImage => 'Partager en image';

  @override
  String get shareLink => 'Partager le lien';

  @override
  String get copyLink => 'Copier le lien';

  @override
  String get linkCopied => 'Lien copié';

  @override
  String get previewCard => 'Aperçu de la carte';

  @override
  String get previousInspiration => 'Précédent';

  @override
  String get nextInspiration => 'Suivant';

  @override
  String get backToHome => 'Retour à l\'accueil';

  @override
  String readingTime(int minutes) {
    return '$minutes min de lecture';
  }

  @override
  String get inspirationUnavailable =>
      'Cette inspiration n\'est plus disponible.';

  @override
  String get exploreLatest => 'Découvrir les dernières inspirations';

  @override
  String get signInToSave =>
      'Connectez-vous pour enregistrer cette inspiration.';

  @override
  String get signInToReflect =>
      'Connectez-vous pour enregistrer votre réflexion.';

  @override
  String get textSize => 'Taille du texte';

  @override
  String get openInBrowser => 'Ouvrir dans le navigateur';

  @override
  String get listenToReflection => 'Écouter cette réflexion';

  @override
  String get createShareCard => 'Créer une carte';

  @override
  String get resetLabel => 'Réinitialiser';

  @override
  String get formatSquare => 'Carré';

  @override
  String get formatStory => 'Story';

  @override
  String get chooseAStyle => 'Choisissez un style';

  @override
  String get textAlignment => 'Alignement du texte';

  @override
  String get alignStart => 'Début';

  @override
  String get alignCenter => 'Centre';

  @override
  String get alignEnd => 'Fin';

  @override
  String get textColor => 'Couleur du texte';

  @override
  String get textLight => 'Clair';

  @override
  String get textDark => 'Foncé';

  @override
  String get sizeSmall => 'Petite';

  @override
  String get sizeMedium => 'Moyenne';

  @override
  String get sizeLarge => 'Grande';

  @override
  String get showLogo => 'Afficher le logo';

  @override
  String get showSource => 'Afficher la source';

  @override
  String get showWebsite => 'Afficher le site';

  @override
  String get saveImage => 'Enregistrer l\'image';

  @override
  String get imageSaved => 'Image enregistrée dans votre galerie';

  @override
  String get unableToGenerate => 'Impossible de générer l\'image.';

  @override
  String get unableToSave => 'Impossible d\'enregistrer l\'image.';

  @override
  String get permissionDenied =>
      'Accès aux photos refusé. Autorisez-le dans les Réglages.';

  @override
  String get sharingNotAllowed =>
      'Cette inspiration ne peut pas être partagée.';

  @override
  String get templateCosmic => 'Cosmique';

  @override
  String get templateDawn => 'Aurore';

  @override
  String get templateStillness => 'Quiétude';

  @override
  String get templateLight => 'Clarté';

  @override
  String get templatePhoto => 'Photo';

  @override
  String shareCardPreviewLabel(String style, String format, String alignment) {
    return 'Aperçu de la carte. Style $style, format $format, texte $alignment.';
  }

  @override
  String get liveNow => 'En direct';

  @override
  String get liveEvent => 'Événement en direct';

  @override
  String get replayTitle => 'Rediffusion';

  @override
  String get statusScheduled => 'Programmé';

  @override
  String get statusEnded => 'Terminé';

  @override
  String get goLive => 'Revenir au direct';

  @override
  String get reconnecting => 'Reconnexion…';

  @override
  String get chatTab => 'Discussion';

  @override
  String get aboutTab => 'À propos';

  @override
  String get joinTheConversation => 'Rejoindre la discussion';

  @override
  String get signInToParticipate => 'Connectez-vous pour participer';

  @override
  String get chatReadOnly => 'Lecture seule';

  @override
  String get chatClosed => 'Discussion fermée';

  @override
  String get viewProfile => 'Voir le profil';

  @override
  String get followLabel => 'Suivre';

  @override
  String get remindMe => 'Me rappeler';

  @override
  String get addToCalendar => 'Ajouter au calendrier';

  @override
  String get replayProcessing => 'Rediffusion en préparation';

  @override
  String get streamWillBeginHere => 'La diffusion commencera ici';

  @override
  String get streamUnavailable =>
      'Cette diffusion est indisponible pour le moment.';

  @override
  String get eventCancelled => 'Cet événement a été annulé.';

  @override
  String get eventRescheduled => 'Cet événement a été reporté.';

  @override
  String get signInToWatch => 'Connectez-vous pour regarder cette session.';

  @override
  String get studentsOnlyEvent =>
      'Cette session est réservée aux étudiants inscrits.';

  @override
  String viewerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spectateurs',
      one: '1 spectateur',
    );
    return '$_temp0';
  }

  @override
  String get reportMessage => 'Signaler le message';

  @override
  String get blockUser => 'Bloquer';

  @override
  String get messageReported => 'Signalé aux modérateurs.';

  @override
  String get userBlocked => 'Vous ne verrez plus ses messages.';

  @override
  String slowModeOn(int seconds) {
    return 'Mode lent activé. Réessayez dans $seconds s.';
  }

  @override
  String get reactAppreciate => 'Gratitude';

  @override
  String get reactThanks => 'Merci';

  @override
  String get reactInsight => 'Éclairant';

  @override
  String get reactLabel => 'Réagir';

  @override
  String get eventLanguage => 'Langue';

  @override
  String get eventSchedule => 'Horaire';

  @override
  String get eventFacilitator => 'Animateur';

  @override
  String get captionsLabel => 'Sous-titres';

  @override
  String startsIn(String time) {
    return 'Commence dans $time';
  }

  @override
  String get playLabel => 'Lecture';

  @override
  String get pauseLabel => 'Pause';

  @override
  String get readMore => 'Lire la suite';

  @override
  String get readLess => 'Réduire';

  @override
  String get activitiesListView => 'Vue liste';

  @override
  String get activitiesCalendarView => 'Vue calendrier';

  @override
  String get activitiesSearchHint => 'Rechercher des activités';

  @override
  String get activitiesFilterButton => 'Filtres';

  @override
  String get activitiesFiltersTitle => 'Filtrer les activités';

  @override
  String get activitiesFilterTypeGroup => 'Type d\'activité';

  @override
  String get activitiesFilterLanguageGroup => 'Langue';

  @override
  String get activitiesFilterFeeGroup => 'Coût';

  @override
  String get activitiesFilterAccessGroup => 'Accès';

  @override
  String get activitiesFilterFeeAny => 'Tous';

  @override
  String get activitiesFilterFeeFree => 'Gratuit';

  @override
  String get activitiesFilterFeePaid => 'Payant';

  @override
  String get activitiesFilterOpenToMe => 'Uniquement ce que je peux rejoindre';

  @override
  String get activitiesFilterApply => 'Afficher les résultats';

  @override
  String get activitiesFilterClearAll => 'Tout effacer';

  @override
  String get activitiesChipAll => 'Tout';

  @override
  String get activitiesChipLive => 'En direct';

  @override
  String get activitiesChipOnline => 'En ligne';

  @override
  String get activitiesChipInPerson => 'Sur place';

  @override
  String get activitiesFeaturedEyebrow => 'À la une';

  @override
  String get activitiesToday => 'Aujourd\'hui';

  @override
  String get activitiesTomorrow => 'Demain';

  @override
  String get activitiesThisWeek => 'Cette semaine';

  @override
  String get activitiesAllDay => 'Toute la journée';

  @override
  String get activitiesFormatOnline => 'En ligne';

  @override
  String get activitiesFormatInPerson => 'Sur place';

  @override
  String get activitiesFormatHybrid => 'Sur place et en ligne';

  @override
  String get activitiesFree => 'Gratuit';

  @override
  String get activitiesRegister => 'S\'inscrire';

  @override
  String get activitiesRegistered => 'Vous êtes inscrit';

  @override
  String get activitiesJoinWaitlist => 'Rejoindre la liste d\'attente';

  @override
  String get activitiesWaitlisted => 'Vous êtes sur la liste d\'attente';

  @override
  String get activitiesRegistrationFull => 'Complet';

  @override
  String get activitiesRegistrationClosed => 'Inscriptions closes';

  @override
  String activitiesRegistrationOpensOn(String date) {
    return 'Ouvre le $date';
  }

  @override
  String get activitiesRegisterExternally => 'S\'inscrire sur le site';

  @override
  String get activitiesCancelRegistration => 'Annuler ma place';

  @override
  String activitiesSeatsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places restantes',
      one: '1 place restante',
    );
    return '$_temp0';
  }

  @override
  String get activitiesCancelled => 'Annulé';

  @override
  String get activitiesRescheduled => 'Reporté';

  @override
  String get activitiesStudentsOnly => 'Réservé aux étudiants';

  @override
  String get activitiesSignInToJoin => 'Connectez-vous pour participer';

  @override
  String get activitiesNothingScheduled => 'Rien de prévu';

  @override
  String get activitiesNothingScheduledBody =>
      'Aucune activité ce jour-là pour l\'instant. Essayez une autre semaine.';

  @override
  String get activitiesNoMatches => 'Aucune activité correspondante';

  @override
  String get activitiesNoMatchesBody =>
      'Essayez un autre filtre ou effacez-les tous.';

  @override
  String get activitiesLoadFailed => 'Impossible de charger le programme';

  @override
  String get activitiesLoadFailedBody =>
      'Vérifiez votre connexion et réessayez.';

  @override
  String get activitiesRetry => 'Réessayer';

  @override
  String activitiesOfflineNotice(String when) {
    return 'Copie enregistrée du $when';
  }

  @override
  String get activitiesRegistrationFailed =>
      'Nous n\'avons pas pu terminer. Veuillez réessayer.';

  @override
  String activitiesRegistrationConfirmed(String title) {
    return 'Vous êtes inscrit à $title';
  }

  @override
  String activitiesWaitlistConfirmed(String title) {
    return 'Vous êtes sur la liste d\'attente pour $title';
  }

  @override
  String get activitiesPlaceReleased => 'Votre place a été libérée';

  @override
  String get activitiesSavedSnack => 'Ajouté à votre liste';

  @override
  String get activitiesUnsavedSnack => 'Retiré de votre liste';

  @override
  String get activitiesPreviousWeek => 'Semaine précédente';

  @override
  String get activitiesNextWeek => 'Semaine suivante';

  @override
  String get activitiesPreviousMonth => 'Mois précédent';

  @override
  String get activitiesNextMonth => 'Mois suivant';

  @override
  String get activitiesClearDay => 'Afficher toutes les dates';

  @override
  String activitiesFilterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filtres ($count)',
      one: 'Filtres (1)',
      zero: 'Filtres',
    );
    return '$_temp0';
  }

  @override
  String get learnHubTitle => 'Poursuivre l\'apprentissage';

  @override
  String get learnResumeLabel => 'Reprendre où vous en étiez';

  @override
  String get learnResumeSection => 'Reprendre où vous en étiez';

  @override
  String get learnStartLesson => 'Commencer la leçon';

  @override
  String get learnContinue => 'Continuer';

  @override
  String get learnNextLesson => 'Leçon suivante';

  @override
  String get learnReviewLesson => 'Revoir la leçon';

  @override
  String get learnJoinLive => 'Rejoindre le direct';

  @override
  String get learnRetryDownload => 'Réessayer le téléchargement';

  @override
  String get learnViewAccess => 'Voir l\'accès';

  @override
  String learnRemaining(int minutes) {
    return '$minutes min restantes';
  }

  @override
  String learnPercentComplete(int percent) {
    return '$percent % terminé';
  }

  @override
  String get learnSummaryLessons => 'Leçons faites';

  @override
  String get learnSummaryStreak => 'Jours de suite';

  @override
  String get learnSummaryDownloads => 'Téléchargées';

  @override
  String get learnSummaryCourses => 'Cours terminés';

  @override
  String get learnActiveCourses => 'Vos cours en cours';

  @override
  String get learnSeeAll => 'Tout voir';

  @override
  String get learnStartCourse => 'Commencer le cours';

  @override
  String get learnReviewCourse => 'Revoir le cours';

  @override
  String get learnViewCourse => 'Voir le cours';

  @override
  String get learnUpNext => 'À suivre';

  @override
  String get learnRecommended => 'Recommandé pour vous';

  @override
  String learnLessonCount(int modules, int lessons) {
    String _temp0 = intl.Intl.pluralLogic(
      modules,
      locale: localeName,
      other: '$modules modules',
      one: '1 module',
    );
    String _temp1 = intl.Intl.pluralLogic(
      lessons,
      locale: localeName,
      other: '$lessons leçons',
      one: '1 leçon',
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
      other: '$lessons leçons',
      one: '1 leçon',
    );
    return '$_temp0';
  }

  @override
  String get learnTypeVideo => 'Vidéo';

  @override
  String get learnTypeAudio => 'Audio';

  @override
  String get learnTypeWritten => 'Écrit';

  @override
  String get learnTypeReflection => 'Réflexion';

  @override
  String get learnTypePractice => 'Pratique';

  @override
  String get learnTypeQuiz => 'Quiz';

  @override
  String get learnTypeLive => 'Session en direct';

  @override
  String get learnTypeResource => 'Ressource';

  @override
  String get learnStatusNotStarted => 'Non commencée';

  @override
  String get learnStatusInProgress => 'En cours';

  @override
  String get learnStatusCompleted => 'Terminée';

  @override
  String get learnStatusLocked => 'Verrouillée';

  @override
  String get learnStatusExpired => 'Accès expiré';

  @override
  String get learnStatusPaused => 'En pause';

  @override
  String get learnDownloadDownloaded => 'Disponible hors ligne';

  @override
  String get learnDownloadDownloading => 'Téléchargement';

  @override
  String get learnDownloadQueued => 'En file d\'attente';

  @override
  String get learnDownloadPaused => 'Téléchargement en pause';

  @override
  String get learnDownloadFailed => 'Échec du téléchargement';

  @override
  String get learnDownloadExpired => 'Téléchargement expiré';

  @override
  String get learnDownloadUpdate => 'Mise à jour requise';

  @override
  String get learnPrerequisiteTitle => 'Terminez d\'abord ceci';

  @override
  String learnPrerequisiteBody(String title) {
    return 'Terminez $title pour déverrouiller cette leçon.';
  }

  @override
  String learnOpenPrerequisite(String title) {
    return 'Ouvrir $title';
  }

  @override
  String get learnEmptyResumeTitle => 'Rien à reprendre pour le moment';

  @override
  String get learnEmptyResumeBody =>
      'Commencez un cours et il vous attendra ici.';

  @override
  String get learnEmptyResumeAction => 'Commencer un cours';

  @override
  String get learnEmptyCoursesTitle => 'Vous n\'avez aucun cours en cours';

  @override
  String get learnEmptyCoursesBody =>
      'Parcourez la bibliothèque ou les programmes.';

  @override
  String get learnEmptyCoursesAction => 'Parcourir';

  @override
  String get learnEmptyUpNextTitle => 'Vous êtes à jour';

  @override
  String get learnEmptyUpNextBody =>
      'Rien en attente. Découvrez nos recommandations.';

  @override
  String get learnErrorTitle => 'Impossible de charger votre apprentissage';

  @override
  String get learnErrorBody => 'Vérifiez votre connexion et réessayez.';

  @override
  String get learnRetry => 'Réessayer';

  @override
  String learnOfflineNotice(String when) {
    return 'Copie enregistrée du $when';
  }

  @override
  String get learnFiltersTitle => 'Filtrer les leçons';

  @override
  String get learnFilterStatus => 'Progression';

  @override
  String get learnFilterType => 'Type de leçon';

  @override
  String get learnFilterDownloaded => 'Téléchargées uniquement';

  @override
  String get learnFilterApply => 'Afficher les résultats';

  @override
  String get learnFilterClear => 'Tout effacer';

  @override
  String get learnFilterAny => 'Tous';

  @override
  String learnFilterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filtres ($count)',
      zero: 'Filtres',
    );
    return '$_temp0';
  }

  @override
  String get learnMyDownloads => 'Mes téléchargements';

  @override
  String get learnHistory => 'Historique d\'apprentissage';

  @override
  String get learnCompletedCourses => 'Cours terminés';

  @override
  String get learnHelp => 'Aide';

  @override
  String learnSemanticCourse(String title, int percent, String lesson) {
    return '$title. $percent pour cent terminé. Leçon en cours : $lesson.';
  }

  @override
  String get splashFoundationName => 'JAN COSMIC FOUNDATION';

  @override
  String get splashTagline => 'Éveiller · Apprendre · Transformer';

  @override
  String get splashPreparing => 'Préparation de votre expérience…';

  @override
  String get splashStillPreparing => 'Toujours en préparation…';

  @override
  String get splashStartupFailed => 'Impossible de démarrer l\'application.';

  @override
  String get splashCheckConnection => 'Vérifiez votre connexion et réessayez.';

  @override
  String get splashTryAgain => 'Réessayer';

  @override
  String get splashContinueOffline => 'Continuer hors ligne';

  @override
  String get splashUpdateRequiredTitle => 'Une nouvelle version est requise';

  @override
  String get splashUpdateRequiredMessage =>
      'Mettez à jour pour continuer. Cette version n\'est plus prise en charge.';

  @override
  String get splashUpdateApp => 'Mettre à jour';

  @override
  String get splashMaintenanceTitle => 'Nous revenons très vite';

  @override
  String get splashMaintenanceMessage =>
      'L\'application est brièvement indisponible pendant une amélioration.';

  @override
  String get splashGenericError => 'Une erreur s\'est produite.';

  @override
  String get splashLogoLabel => 'Logo de la Jan Cosmic Foundation';

  @override
  String get splashLoadingLabel => 'Chargement';

  @override
  String get welcomeEyebrow => 'BIENVENUE';

  @override
  String get welcomeTitle => 'Commencez votre voyage intérieur';

  @override
  String get welcomeDescription =>
      'Découvrez des enseignements intemporels, des pratiques guidées et une communauté dédiée à une vie consciente.';

  @override
  String get welcomeAccountAction => 'Se connecter ou créer un compte';

  @override
  String get welcomeGuestAction => 'Continuer en tant qu\'invité';

  @override
  String get welcomeAgreementPrefix => 'En continuant, vous acceptez les';

  @override
  String get welcomeAgreementJoin => 'et la';

  @override
  String get welcomeTermsOfUse => 'Conditions d\'utilisation';

  @override
  String get welcomePrivacyPolicy => 'Politique de confidentialité';

  @override
  String welcomeLanguageSelector(String language) {
    return 'Langue : $language';
  }

  @override
  String get welcomeChooseLanguage => 'Choisissez une langue';

  @override
  String get welcomeGuestFailure =>
      'Impossible de continuer en tant qu\'invité. Veuillez réessayer.';

  @override
  String get welcomeLanguageFailure => 'Impossible de changer la langue.';

  @override
  String get welcomeRetry => 'Réessayer';

  @override
  String get legalUnavailableTitle => 'Pas encore publié';

  @override
  String get legalUnavailableBody =>
      'Ce document n\'a pas été publié. Revenez plus tard ou contactez la fondation.';

  @override
  String get legalLoadFailed => 'Impossible de charger ce document.';

  @override
  String legalLastUpdated(String date) {
    return 'Mis à jour le $date';
  }

  @override
  String get legalShownInEnglish =>
      'Affiché en anglais ; la traduction n\'est pas encore disponible.';

  @override
  String get onboardingSkip => 'Passer';

  @override
  String get onboardingBack => 'Retour';

  @override
  String get onboardingNext => 'Suivant';

  @override
  String get onboardingGetStarted => 'Commencer';

  @override
  String onboardingPagePosition(int current, int total) {
    return 'Page $current sur $total';
  }

  @override
  String get onboardingCompletionFailed =>
      'Impossible d\'enregistrer votre progression. Veuillez réessayer.';

  @override
  String get onboardingTeachingsEyebrow => 'APPRENDRE · ENSEIGNEMENTS';

  @override
  String get onboardingTeachingsTitle =>
      'Découvrez des enseignements intemporels';

  @override
  String get onboardingTeachingsDescription =>
      'Explorez la sagesse à travers des enseignements vidéo, audio et écrits, pensés pour la vie quotidienne.';

  @override
  String get onboardingInnerSpaceEyebrow => 'PRATIQUE · INNERSPACE';

  @override
  String get onboardingInnerSpaceTitle => 'Allez plus loin en vous';

  @override
  String get onboardingInnerSpaceDescription =>
      'Construisez une pratique personnelle avec la méditation guidée, la réflexion et des outils de conscience intérieure — et voyez votre chemin se dévoiler, niveau après niveau.';

  @override
  String get onboardingCommunityEyebrow => 'SE RELIER & DONNER';

  @override
  String get onboardingCommunityTitle => 'Grandir ensemble. Servir avec sens.';

  @override
  String get onboardingCommunityDescription =>
      'Trouvez un centre, rejoignez des programmes et des groupes, et soutenez l’œuvre par un don — chaque acte de service la fait avancer.';

  @override
  String get languageSelectionTitle => 'Choisissez votre langue';

  @override
  String get languageSelectionDescription =>
      'Vous pourrez la modifier plus tard dans les Réglages.';

  @override
  String get languageSearchHint => 'Rechercher une langue';

  @override
  String get languageSearchClear => 'Effacer le champ de recherche';

  @override
  String get languageContinue => 'Continuer';

  @override
  String get languageNoResultsTitle => 'Aucune langue trouvée';

  @override
  String get languageNoResultsDescription =>
      'Essayez un autre nom ou code de langue.';

  @override
  String get languageClearSearch => 'Effacer la recherche';

  @override
  String get languageSelected => 'Sélectionnée';

  @override
  String get languageDirectionRtl => 'RTL';

  @override
  String get languageDirectionRtlLabel => 'Écriture de droite à gauche';

  @override
  String get languageSaveFailed =>
      'Impossible d\'enregistrer votre langue. Veuillez réessayer.';

  @override
  String get languageRetry => 'Réessayer';

  @override
  String languageResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count langues',
      one: '1 langue',
      zero: 'Aucune langue',
    );
    return '$_temp0';
  }

  @override
  String get languageEnglish => 'Anglais';

  @override
  String get languageFrench => 'Français';

  @override
  String get languageSpanish => 'Espagnol';

  @override
  String get languageGerman => 'Allemand';

  @override
  String get languagePortuguese => 'Portugais';

  @override
  String get languageArabic => 'Arabe';

  @override
  String get languageSwahili => 'Swahili';

  @override
  String get notificationPermissionEyebrow => 'RESTEZ CONNECTÉ';

  @override
  String get notificationPermissionTitle =>
      'Ne manquez rien de ce qui compte pour vous';

  @override
  String get notificationPermissionDescription =>
      'Les notifications sont facultatives. Nous n’enverrons que ce que vous choisissez.';

  @override
  String get notificationBenefitLiveSessions => 'Rappels de sessions en direct';

  @override
  String get notificationBenefitPractice =>
      'Invitations à la pratique quotidienne';

  @override
  String get notificationBenefitUpdates => 'Mises à jour importantes';

  @override
  String get notificationPermissionEnable => 'Activer les notifications';

  @override
  String get notificationPermissionNotNow => 'Pas maintenant';

  @override
  String get notificationPermissionControlMessage =>
      'Vous pouvez modifier ce choix à tout moment dans les Réglages.';

  @override
  String get notificationPermissionRequesting => 'Demande en cours…';

  @override
  String get notificationPermissionEnabled => 'Les notifications sont activées';

  @override
  String get notificationPermissionDeniedTitle =>
      'Les notifications sont désactivées';

  @override
  String get notificationPermissionDeniedMessage =>
      'Vous pouvez les activer à tout moment dans les Réglages. Tout le reste de l\'application fonctionne normalement.';

  @override
  String get notificationPermissionBlockedTitle =>
      'Les notifications sont bloquées';

  @override
  String get notificationPermissionBlockedMessage =>
      'Votre appareil bloque les notifications de cette application. Vous pouvez les autoriser dans les Réglages.';

  @override
  String get notificationPermissionRestrictedMessage =>
      'Les notifications sont restreintes sur cet appareil et ne peuvent pas être activées ici.';

  @override
  String get notificationPermissionUnsupportedMessage =>
      'Cet appareil ne prend pas en charge les notifications. Tout le reste de l\'application fonctionne normalement.';

  @override
  String get notificationPermissionNotReachableMessage =>
      'Autorisation accordée. L\'envoi des notifications n\'est pas encore activé dans cette version de l\'application : vous n\'en recevrez donc pas pour le moment.';

  @override
  String get notificationPermissionRegistrationFailed =>
      'Autorisation accordée, mais cet appareil n\'a pas pu être enregistré : les notifications n\'arriveront pas encore.';

  @override
  String get notificationPermissionRequestFailed =>
      'Nous n\'avons pas pu demander l\'autorisation. Veuillez réessayer.';

  @override
  String get notificationPermissionSaveFailed =>
      'Nous n\'avons pas pu enregistrer votre choix. Veuillez réessayer.';

  @override
  String get notificationPermissionSettingsUnavailable =>
      'Impossible d\'ouvrir les Réglages. Ouvrez les Réglages de votre appareil, trouvez Jan Cosmic Foundation et autorisez-y les notifications.';

  @override
  String get notificationPermissionOpenSettings => 'Ouvrir les Réglages';

  @override
  String get notificationPermissionContinueWithout =>
      'Continuer sans notifications';

  @override
  String get notificationPermissionContinue => 'Continuer';

  @override
  String get notificationPermissionDone => 'Terminé';

  @override
  String get notificationPermissionRetry => 'Réessayer';

  @override
  String get notificationPermissionBellLabel =>
      'Illustration d\'une cloche de notification';

  @override
  String get notificationSettingsTitle => 'Notifications';

  @override
  String get notificationSettingsSub =>
      'Choisissez ce que cette application peut vous envoyer';

  @override
  String get memberChip => 'Membre';

  @override
  String get chipMembers => 'Membres';

  @override
  String get practiceSignedIn => 'Connecté';

  @override
  String get audienceMembers => 'Membres et étudiants';

  @override
  String get membersOnlyEvent =>
      'Cette session est réservée aux membres et étudiants.';

  @override
  String get activitiesMembersOnly => 'Réservé aux membres';

  @override
  String get learnLessonUnavailable =>
      'Cette leçon ne peut pas être ouverte pour le moment.';

  @override
  String get premiumStudentsOnlyTitle => 'Pour les étudiants JCF';

  @override
  String get premiumStudentsOnlyBody =>
      'Votre compte donne accès aux enseignements généraux. Celui-ci fait partie du parcours étudiant — renseignez-vous auprès de votre centre pour vous inscrire.';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String splashYourVersion(String version) {
    return 'Votre version $version';
  }

  @override
  String splashLatestVersion(String version) {
    return 'Dernière $version';
  }

  @override
  String get splashUpdateNote =>
      'Ouvre votre boutique d’applications. Votre progression est conservée.';

  @override
  String get splashMaintenanceBadge => 'Maintenance programmée';

  @override
  String splashMaintenanceExpectedBack(String time) {
    return 'Retour prévu vers $time.';
  }

  @override
  String get splashMaintenanceStaffNote => 'Message de l’équipe JCF.';

  @override
  String get splashMaintenanceOfflineNote =>
      'Hors ligne, vous pouvez utiliser ce qui est enregistré sur ce téléphone.';

  @override
  String get splashOfflineTitle => 'Vous êtes hors ligne';

  @override
  String get splashOfflineMessage =>
      'Impossible de joindre la Jan Cosmic Foundation. Vérifiez votre connexion et réessayez.';

  @override
  String get introBegin => 'Commencer';

  @override
  String get introAlreadyMember => 'Déjà membre ou étudiant ?';

  @override
  String get introSignIn => 'Se connecter';

  @override
  String get notificationBenefitInspirationTitle => 'Inspiration du jour';

  @override
  String get notificationBenefitInspirationBody =>
      'Un court enseignement chaque matin';

  @override
  String get notificationBenefitLiveTitle => 'Sessions en direct';

  @override
  String get notificationBenefitLiveBody =>
      'Un rappel avant les sessions auxquelles vous comptez participer';

  @override
  String get notificationBenefitProgrammesTitle => 'Vos programmes';

  @override
  String get notificationBenefitProgrammesBody =>
      'Inscription, paiement et changements d’horaire';

  @override
  String get accessChoiceTitle => 'Comment souhaitez-vous commencer ?';

  @override
  String get accessChoiceSubtitle =>
      'Les comptes proviennent des registres de la fondation — il n’y a rien à créer ici.';

  @override
  String get accessChoiceMemberTitle => 'Je suis membre ou étudiant';

  @override
  String get accessChoiceMemberBody =>
      'Connectez-vous avec l’adresse e-mail enregistrée par la JCF. Pas de mot de passe — nous envoyons un code.';

  @override
  String get accessChoiceGuestTitle => 'Explorer en tant qu’invité';

  @override
  String get accessChoiceGuestBody =>
      'Parcourez les enseignements, pratiques et programmes publics. Connectez-vous quand vous serez prêt.';

  @override
  String get accessChoiceBecomeMember =>
      'Vous souhaitez devenir membre ? L’adhésion commence dans un centre.';

  @override
  String get accessChoiceFindCentre => 'Trouver un centre près de chez vous';

  @override
  String get accessChoiceGuestFailure =>
      'Impossible de continuer en tant qu’invité. Veuillez réessayer.';

  @override
  String get signInPhoneSub =>
      'Utilisez le numéro enregistré par la JCF. Nous vous enverrons un code à 6 chiffres par SMS.';

  @override
  String get signInEmailSub =>
      'Saisissez votre adresse e-mail. Nous vous enverrons un code à 6 chiffres.';

  @override
  String get phoneLocalFormatHint =>
      'Le format local fonctionne aussi — 024 412 3824.';

  @override
  String get emailInvalidHint =>
      'Saisissez une adresse e-mail complète, comme nom@example.com.';

  @override
  String get phonePrivacyNote =>
      'Votre numéro sert uniquement à vous connecter.';

  @override
  String get emailPrivacyNote =>
      'Votre e-mail sert uniquement à vous connecter.';

  @override
  String get codeExpiryHint =>
      'Les codes expirent après 10 minutes. Vous pouvez aussi coller le code.';

  @override
  String get resendTipTiming =>
      'Un code peut mettre jusqu’à une minute à arriver.';

  @override
  String get resendTipRecord =>
      'Vérifiez que l’adresse e-mail est bien orthographiée.';

  @override
  String get resendTipSpam => 'Regardez aussi dans Spam ou Promotions.';

  @override
  String newCodeOnItsWay(String destination) {
    return 'Un nouveau code est en route vers $destination.';
  }

  @override
  String sendToInstead(String destination) {
    return 'Envoyer plutôt à $destination';
  }

  @override
  String get stillStuck => 'Toujours bloqué ?';

  @override
  String get contactYourCentre => 'Contacter votre centre';

  @override
  String get notFoundBadge => 'Aucune correspondance';

  @override
  String recordNotFoundBody(String identifier) {
    return 'Aucun dossier JCF ne correspond à $identifier. Les comptes proviennent des registres de la fondation.';
  }

  @override
  String get notFoundTip =>
      'Essayez l’adresse e-mail donnée à votre centre lors de votre adhésion. Si vous découvrez la JCF, l’adhésion commence dans un centre.';

  @override
  String get tryDifferentDetail => 'Essayer un autre e-mail';

  @override
  String get findCentreToJoin => 'Trouver un centre pour devenir membre';

  @override
  String get pendingNoteBrowse =>
      'Vous pouvez continuer à parcourir les enseignements publics en attendant.';

  @override
  String get pendingNoteCentre =>
      'Les approbations sont faites par votre centre, généralement en quelques jours.';

  @override
  String get sessionExpiredSafe =>
      'Votre progression et vos téléchargements sont conservés.';

  @override
  String get signOutNote =>
      'Votre progression reste liée à votre compte. Les données personnelles enregistrées sur ce téléphone sont effacées.';

  @override
  String get memberHomeTagline =>
      'Une conscience plus éveillée crée un avenir plus lumineux.';

  @override
  String get memberNoCourse => 'Rien en cours pour le moment';

  @override
  String get browseCourses => 'Parcourir les cours';

  @override
  String get memberNoUpcoming => 'Rien de prévu pour le moment';

  @override
  String get browseActivities => 'Parcourir les activités';

  @override
  String notificationsUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Notifications, $count non lues',
      one: 'Notifications, 1 non lue',
      zero: 'Notifications',
    );
    return '$_temp0';
  }

  @override
  String get guestNotificationsLabel =>
      'Notifications — connectez-vous pour voir les vôtres';

  @override
  String get guestNotificationsTitle =>
      'Connectez-vous pour voir vos notifications';

  @override
  String get welcomeBackLead => 'Bon retour,';

  @override
  String levelLabel(int number) {
    return 'Niveau $number';
  }

  @override
  String continueLessonNumber(int number) {
    return 'Continuer la leçon $number';
  }

  @override
  String get nextStepEyebrow => 'Étape suivante';

  @override
  String lessonNumbered(int number, String title) {
    return 'Leçon $number : $title';
  }

  @override
  String completeToUnlock(String name) {
    return 'Terminez $name pour débloquer';
  }

  @override
  String get moreGroupMe => 'Moi';

  @override
  String get moreGroupConnect => 'Communauté';

  @override
  String get moreGroupGiveShop => 'Donner et boutique';

  @override
  String get consultationsLabel => 'Consultations';

  @override
  String get myActivity => 'Mon activité';

  @override
  String get volunteerLabel => 'Bénévolat';

  @override
  String get testimoniesLabel => 'Témoignages';

  @override
  String get monthlyPartner => 'Partenaire mensuel';

  @override
  String get jcfOrganic => 'JCF Organic';

  @override
  String get closeLabel => 'Fermer';

  @override
  String get saveAction => 'Enregistrer';

  @override
  String get shareCardTitle => 'Carte à partager';

  @override
  String listenWithDuration(String duration) {
    return 'Écouter · $duration';
  }

  @override
  String get listenAction => 'Écouter';

  @override
  String get shareCardStyle => 'Style';

  @override
  String get showLogoAndWebsite => 'Afficher le logo et le site';

  @override
  String get moreOptions => 'Plus d\'options';

  @override
  String get muteLabel => 'Couper le son';

  @override
  String get unmuteLabel => 'Activer le son';

  @override
  String get sendMessage => 'Envoyer le message';

  @override
  String get fullScreenLabel => 'Plein écran';

  @override
  String get exitFullScreenLabel => 'Quitter le plein écran';

  @override
  String get liveChatHint => 'Dites quelque chose de bienveillant…';

  @override
  String get reminderOnLabel => 'Rappel activé';

  @override
  String get setReminderLabel => 'Définir un rappel';

  @override
  String hoursShort(int count) {
    return '$count h';
  }

  @override
  String get shareCardFormatLabel => 'Format';

  @override
  String withFacilitator(String name) {
    return 'avec $name';
  }

  @override
  String get learnSummaryHours => 'Heures d\'étude';

  @override
  String learnPercent(int percent) {
    return '$percent %';
  }

  @override
  String learnHeroBadge(String type, int minutes) {
    return '$type · $minutes min restantes';
  }

  @override
  String learnLessonsOfTotal(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done leçons sur $total',
      one: '$done leçon sur 1',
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
  String get practiceLibrary => 'Bibliothèque de pratiques';

  @override
  String practiceWeekRatio(int done, int goal) {
    return '$done/$goal';
  }

  @override
  String practiceWeekSemantics(int done, int goal) {
    return '$done jours de pratique sur $goal cette semaine';
  }

  @override
  String practiceDayDone(String day) {
    return '$day, pratiqué';
  }

  @override
  String practiceDayOpen(String day) {
    return '$day, pas encore';
  }

  @override
  String practiceMetaLine(int minutes, String detail) {
    return '$minutes min · $detail';
  }

  @override
  String practiceStartNamed(String title) {
    return 'Commencer $title';
  }

  @override
  String get practiceLibraryEmpty =>
      'Aucune pratique pour le moment. Revenez bientôt.';

  @override
  String get practiceErrorTitle => 'Impossible de charger votre pratique';

  @override
  String get markAllRead => 'Tout marquer comme lu';

  @override
  String get announcementsMarkedAllRead =>
      'Toutes les annonces sont marquées comme lues';

  @override
  String get announcementsEveryone => 'Tout le monde';

  @override
  String get announcementsCentre => 'Centre';

  @override
  String get announcementsPinnedFrom => 'Épinglé · de JCF';

  @override
  String get announcementUnread => 'Non lu';

  @override
  String get announcementsErrorTitle => 'Impossible de charger les annonces';

  @override
  String get announcementsFilteredEmpty =>
      'Rien pour ce filtre pour le moment.';

  @override
  String get timeJustNow => 'À l\'instant';

  @override
  String timeMinutesAgo(int count) {
    return 'Il y a $count min';
  }

  @override
  String timeHoursAgo(int count) {
    return 'Il y a $count h';
  }

  @override
  String get timeYesterday => 'Hier';

  @override
  String get searchCancel => 'Annuler';

  @override
  String searchFilterCount(String label, int count) {
    return '$label $count';
  }

  @override
  String searchFilterSemantics(String label, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count résultats',
      one: '1 résultat',
    );
    return '$label, $_temp0';
  }

  @override
  String get searchKindTeaching => 'Enseignement';

  @override
  String get searchPrivate => 'Privé';

  @override
  String searchEyebrow(String kind, String detail) {
    return '$kind · $detail';
  }

  @override
  String searchCategoryHint(String category) {
    return 'Rechercher : $category';
  }

  @override
  String searchResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count résultats',
      one: '1 résultat',
    );
    return '$_temp0';
  }

  @override
  String get searchCategoryEmpty => 'Rien ici pour l\'instant.';

  @override
  String get learnTabForYou => 'Pour vous';

  @override
  String get learnTabTeachings => 'Enseignements';

  @override
  String get learnTabCourses => 'Cours';

  @override
  String get learnTabMusic => 'Musique et chants';

  @override
  String learnContentLanguageButton(String languages) {
    return 'Langues des enseignements : $languages';
  }

  @override
  String get learnSearchTeachings => 'Rechercher des enseignements';

  @override
  String get learnDownloadsSoon =>
      'Les téléchargements arrivent dans une prochaine mise à jour.';

  @override
  String get learnContinueWatching => 'Reprendre la vidéo';

  @override
  String get learnContinueListening => 'Reprendre l\'écoute';

  @override
  String get learnContinueReading => 'Reprendre la lecture';

  @override
  String get learnStartHere => 'Commencer ici';

  @override
  String learnAboutHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Environ $hours heures',
      one: 'Environ 1 heure',
    );
    return '$_temp0';
  }

  @override
  String learnAboutMinutes(int minutes) {
    return 'Environ $minutes min';
  }

  @override
  String get learnFree => 'Gratuit';

  @override
  String get learnNewTeachings => 'Nouveaux enseignements';

  @override
  String get learnGuestTitle => 'Gardez votre progression';

  @override
  String get learnGuestBody =>
      'Connectez-vous pour enregistrer des enseignements et reprendre là où vous en étiez.';

  @override
  String get learnCoursesEmptyTitle => 'Aucun cours pour le moment';

  @override
  String get learnCoursesEmptyBody =>
      'Les cours apparaissent ici dès leur publication.';

  @override
  String learnTeachingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enseignements',
      one: '1 enseignement',
      zero: 'Aucun enseignement',
    );
    return '$_temp0';
  }

  @override
  String get learnSortNewest => 'Plus récents';

  @override
  String get learnSortOldest => 'Plus anciens';

  @override
  String get learnSortShortest => 'Plus courts';

  @override
  String get learnSortLongest => 'Plus longs';

  @override
  String get learnSortTitle => 'Trier par';

  @override
  String learnSortSemantics(String order) {
    return 'Tri : $order';
  }

  @override
  String learnLockedPath(String path) {
    return 'Étudiants · $path';
  }

  @override
  String get learnLanguageTwi => 'Twi';

  @override
  String get learnFilterSheetTitle => 'Filtrer les enseignements';

  @override
  String get learnFilterFormat => 'Format';

  @override
  String get learnFilterTopic => 'Thème';

  @override
  String get learnFilterLanguage => 'Langue';

  @override
  String get learnFilterLength => 'Durée';

  @override
  String get learnLengthShort => 'Moins de 10 min';

  @override
  String get learnLengthMedium => '10 à 30 min';

  @override
  String get learnLengthLong => 'Plus de 30 min';

  @override
  String get learnFilterDownloadedSoon =>
      'Disponible dès que les téléchargements seront là.';

  @override
  String learnShowTeachings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Afficher $count enseignements',
      one: 'Afficher 1 enseignement',
      zero: 'Aucun enseignement ne correspond',
    );
    return '$_temp0';
  }

  @override
  String get learnShowResults => 'Afficher les enseignements';

  @override
  String get learnFiltersEmptyTitle => 'Aucun enseignement ne correspond';

  @override
  String get learnFiltersEmptyBody =>
      'Essayez moins de filtres ou une autre langue.';

  @override
  String get learnResetFilters => 'Réinitialiser les filtres';

  @override
  String get learnLibraryEmptyTitle => 'Aucun enseignement pour le moment';

  @override
  String get learnLibraryEmptyBody =>
      'Les nouveaux enseignements apparaissent ici dès leur publication.';

  @override
  String learnSearchResultsEyebrow(int count) {
    return 'Enseignements · $count';
  }

  @override
  String get learnSearchPrompt => 'Recherchez par titre, thème ou intervenant.';

  @override
  String get learnDownload => 'Télécharger';

  @override
  String get learnDownloadSoonSemantics => 'Télécharger, bientôt disponible';

  @override
  String get learnSavedSnack => 'Enregistré dans votre bibliothèque';

  @override
  String get learnUnsavedSnack => 'Retiré de votre bibliothèque';

  @override
  String get learnSignInToSaveTitle =>
      'Connectez-vous pour enregistrer des enseignements';

  @override
  String learnShareText(String title, String url) {
    return '$title $url';
  }

  @override
  String get learnChapters => 'Chapitres';

  @override
  String learnChapterSemantics(String time, String title) {
    return 'Lire à partir de $time : $title';
  }

  @override
  String learnPlaySemantics(String title) {
    return 'Lire $title';
  }

  @override
  String get learnPlayFailed => 'Impossible d\'ouvrir cet enseignement.';

  @override
  String get learnLoadTeachingFailed =>
      'Impossible de charger cet enseignement.';

  @override
  String get learnLockedPanelTitle => 'Fait partie du parcours étudiant';

  @override
  String learnAboutPath(String path) {
    return 'À propos : $path';
  }

  @override
  String get learnSimilarFree => 'Voir des enseignements gratuits similaires';

  @override
  String learnPrerequisiteUnlock(String prerequisite, String lesson) {
    return 'Terminez $prerequisite pour débloquer $lesson.';
  }

  @override
  String get learnNotNow => 'Pas maintenant';

  @override
  String get learnContentLanguageTitle => 'Langues des enseignements';

  @override
  String learnContentLanguageIntro(String appLanguage) {
    return 'Choisissez les langues dans lesquelles vous souhaitez écouter et lire les enseignements. La langue de l\'application reste $appLanguage.';
  }

  @override
  String get learnFallbackEnglish => 'Revenir à l\'anglais';

  @override
  String get learnFallbackEnglishSub =>
      'Quand un enseignement n\'existe pas encore dans vos langues';

  @override
  String get learnContentLanguageSaved =>
      'Langues des enseignements enregistrées';

  @override
  String get learnContentLanguageNone => 'Choisissez au moins une langue.';

  @override
  String learnMinRead(int minutes) {
    return '$minutes min de lecture';
  }

  @override
  String get learnRetryLoad => 'Réessayer';

  @override
  String get learnSortCourse => 'Ordre du cours';

  @override
  String get playerNowPlaying => 'En cours de lecture';

  @override
  String get playerMinimise => 'Réduire le lecteur';

  @override
  String playerSkipBack(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Reculer de $seconds secondes',
      one: 'Reculer d\'une seconde',
    );
    return '$_temp0';
  }

  @override
  String playerSkipForward(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Avancer de $seconds secondes',
      one: 'Avancer d\'une seconde',
    );
    return '$_temp0';
  }

  @override
  String get playerSpeed => 'Vitesse de lecture';

  @override
  String playerSpeedValue(String speed) {
    return '$speed×';
  }

  @override
  String get playerPosition => 'Position de lecture';

  @override
  String playerPositionValue(String position, String duration) {
    return '$position sur $duration';
  }

  @override
  String get playerSavesPlace => 'Garde votre position · Terminé à 90 %';

  @override
  String get playerChapterNow => 'En cours';

  @override
  String playerChapterSemantics(String time, String title) {
    return '$time, $title, en cours';
  }

  @override
  String get playerNextTeaching => 'Enseignement suivant';

  @override
  String get playerSleepTimer => 'Minuterie de veille';

  @override
  String get playerSleepOff => 'Désactivée';

  @override
  String get playerSleepEndOfTrack => 'Fin de la piste';

  @override
  String playerSleepSet(int minutes) {
    return 'La lecture s\'arrête dans $minutes min';
  }

  @override
  String get playerSleepSetEnd =>
      'La lecture s\'arrête à la fin de cette piste';

  @override
  String get playerQueue => 'File d\'attente';

  @override
  String playerSeriesPosition(int index, int total) {
    return '$index sur $total';
  }

  @override
  String get playerQueueUnavailable =>
      'Cet enseignement s\'ouvre sur sa propre page.';

  @override
  String get playerLoadFailed => 'Impossible de lire cet enseignement.';

  @override
  String playerOpenSemantics(String title) {
    return 'En cours de lecture : $title. Ouvrir le lecteur.';
  }

  @override
  String get playerStop => 'Arrêter et fermer le lecteur';

  @override
  String get learnOpensYouTube => 'Ouvre YouTube';

  @override
  String get learnOpensYouTubeNote =>
      'Cet enseignement se regarde sur YouTube pour l\'instant.';

  @override
  String learnPlayOnYouTubeSemantics(String title) {
    return 'Lire $title sur YouTube';
  }

  @override
  String learnReadSemantics(String title) {
    return 'Lire $title';
  }

  @override
  String get readerTextSize => 'Taille du texte';

  @override
  String get readerTextSmall => 'Petite';

  @override
  String get readerTextDefault => 'Par défaut';

  @override
  String get readerTextLarge => 'Grande';

  @override
  String get readerTextLargest => 'Très grande';

  @override
  String readerAlsoIn(String language) {
    return 'Aussi en $language';
  }

  @override
  String get readerMarkAsRead => 'Marquer comme lu';

  @override
  String get readerMarkedRead => 'Marqué comme lu';

  @override
  String get readerProgress => 'Progression de la lecture';

  @override
  String get readerEmptyBody =>
      'Le texte de cet enseignement n\'est pas encore disponible.';

  @override
  String get continueTitle => 'Reprendre';

  @override
  String get continueWatching => 'Vidéos';

  @override
  String get continueListening => 'Audio';

  @override
  String get continueRemove => 'Retirer de Reprendre';

  @override
  String get continueRemoved => 'Retiré de Reprendre';

  @override
  String get continueEmptyTitle => 'Rien en cours';

  @override
  String get continueEmptyBody =>
      'Les enseignements que vous commencez vous attendront ici.';

  @override
  String get historyTitle => 'Historique';

  @override
  String get historyEntry => 'Historique de visionnage et d\'écoute';

  @override
  String get historyClearAll => 'Tout effacer';

  @override
  String get historyClearTitle => 'Effacer votre historique ?';

  @override
  String get historyClearBody =>
      'Votre progression dans les cours et les leçons terminées sont conservées.';

  @override
  String get historyClearConfirm => 'Effacer l\'historique';

  @override
  String get historyCleared => 'Historique effacé';

  @override
  String historyRemove(String title) {
    return 'Retirer $title de l\'historique';
  }

  @override
  String get historyRemoved => 'Retiré de l\'historique';

  @override
  String get historyToday => 'Aujourd\'hui';

  @override
  String historyWatched(int percent) {
    return 'regardé à $percent %';
  }

  @override
  String historyListened(int percent) {
    return 'écouté à $percent %';
  }

  @override
  String get historyOpened => 'ouvert';

  @override
  String get historyRead => 'lu';

  @override
  String get historyFinished => 'terminé';

  @override
  String get historyEmptyTitle => 'Aucun historique';

  @override
  String get historyEmptyBody =>
      'Les enseignements que vous ouvrez ou écoutez apparaîtront ici.';

  @override
  String get historySignInTitle =>
      'Connectez-vous pour garder votre historique';

  @override
  String get historySignInBody =>
      'Votre historique de visionnage et d\'écoute reste privé à votre compte.';

  @override
  String get historyLoadFailed => 'Impossible de charger votre historique.';

  @override
  String get courseCategoryAwareness => 'Éveil';

  @override
  String get courseCategoryPractice => 'Pratique';

  @override
  String get courseCategoryCommunication => 'Communication';

  @override
  String get courseCategoryOther => 'Autres';

  @override
  String get courseAudienceMembers => 'Membres';

  @override
  String get courseAudienceStudents => 'Étudiants';

  @override
  String get courseAudienceMixed => 'Début gratuit';

  @override
  String courseProgressPercent(int percent) {
    return '$percent % terminé';
  }

  @override
  String get courseCategoryEmpty =>
      'Aucun cours dans cette catégorie pour l\'instant.';

  @override
  String courseEyebrow(String category) {
    return 'Cours · $category';
  }

  @override
  String get courseEyebrowPlain => 'Cours';

  @override
  String courseModulesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modules',
      one: '1 module',
    );
    return '$_temp0';
  }

  @override
  String courseWithFacilitator(String name) {
    return 'avec $name';
  }

  @override
  String courseCountOf(int done, int total) {
    return '$done sur $total';
  }

  @override
  String get courseStart => 'Commencer le cours';

  @override
  String courseContinueLesson(int index) {
    return 'Continuer · Leçon $index';
  }

  @override
  String get courseReview => 'Revoir le cours';

  @override
  String get courseYourProgress => 'Votre progression';

  @override
  String get courseDownloadAll => 'Tout télécharger';

  @override
  String get courseDownloadAllSoon => 'Tout télécharger, bientôt disponible';

  @override
  String courseModuleHeader(int index, String title) {
    return 'Module $index · $title';
  }

  @override
  String courseModuleNumber(int index) {
    return 'Module $index';
  }

  @override
  String courseNumbered(int index, String title) {
    return '$index · $title';
  }

  @override
  String get courseLessonDone => 'Terminé';

  @override
  String courseLessonPercent(int percent) {
    return '$percent %';
  }

  @override
  String courseLessonFinishFirst(String title) {
    return 'Terminez $title pour débloquer';
  }

  @override
  String courseLessonSemantics(int index, String title, String details) {
    return 'Leçon $index, $title. $details';
  }

  @override
  String courseStateInProgressPercent(int percent) {
    return 'En cours, $percent pour cent';
  }

  @override
  String get courseNoLessons => 'Ce cours n\'a pas encore de leçons.';

  @override
  String courseContextPosition(int module, int index, int total) {
    return 'Module $module · Leçon $index sur $total';
  }

  @override
  String courseContextPositionNoModule(int index, int total) {
    return 'Leçon $index sur $total';
  }

  @override
  String get courseBackToCourse => 'Retour au cours';

  @override
  String courseLessonNumber(int index) {
    return 'Leçon $index';
  }

  @override
  String coursePreviousSemantics(String title) {
    return 'Leçon précédente : $title';
  }

  @override
  String courseNextSemantics(String title) {
    return 'Leçon suivante : $title';
  }

  @override
  String get courseResources => 'Ressources';

  @override
  String get courseResourcePdf => 'PDF';

  @override
  String get courseResourceLink => 'Lien';

  @override
  String get courseResourceOpensOutside => 'S\'ouvre hors de l\'application';

  @override
  String get courseResourceOpenFailed =>
      'Nous n\'avons pas pu ouvrir cette ressource.';

  @override
  String courseTimeToGo(String time) {
    return 'Encore environ $time';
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
  String get courseTimeSpent => 'Temps passé';

  @override
  String get courseDayStreak => 'Jours d\'affilée';

  @override
  String get courseModulesDone => 'Modules terminés';

  @override
  String get courseByModule => 'Par module';

  @override
  String courseCertificateNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Terminez les $count leçons pour recevoir votre certificat de cours.',
      one: 'Terminez la leçon pour recevoir votre certificat de cours.',
    );
    return '$_temp0';
  }

  @override
  String get courseCertificateDone =>
      'Vous avez terminé toutes les leçons de ce cours.';

  @override
  String courseRingSemantics(int percent) {
    return '$percent pour cent terminé';
  }

  @override
  String get courseProgressSignInTitle =>
      'Connectez-vous pour voir votre progression';

  @override
  String get courseProgressSignInBody =>
      'Votre progression est enregistrée avec votre compte.';

  @override
  String courseLastActivity(String when) {
    return 'Dernière activité : $when';
  }

  @override
  String get musicTypeChant => 'Chant';

  @override
  String get musicTypeSong => 'Chanson';

  @override
  String get musicTypeInstrumental => 'Instrumental';

  @override
  String get musicTypeSleep => 'Sommeil';

  @override
  String get musicKindChants => 'Chants';

  @override
  String get musicKindSongs => 'Chansons';

  @override
  String get musicKindInstrumental => 'Instrumental';

  @override
  String get musicKindSleep => 'Sommeil';

  @override
  String get musicPlaylistOfWeek => 'Liste de la semaine';

  @override
  String musicPlayPlaylist(String title) {
    return 'Écouter $title';
  }

  @override
  String musicPlayTrack(String title) {
    return 'Écouter $title';
  }

  @override
  String get musicRecentlyPlayed => 'Écoutés récemment';

  @override
  String get musicSearchAction => 'Rechercher de la musique';

  @override
  String get musicSearchHint => 'Rechercher des chants et des chansons';

  @override
  String get musicEmptyTitle => 'Rien pour l\'instant';

  @override
  String get musicEmptyBody =>
      'Les nouveaux titres apparaîtront ici dès que la JCF les ajoutera.';

  @override
  String musicNoResults(String query) {
    return 'Aucun résultat pour « $query »';
  }

  @override
  String get musicNoResultsBody =>
      'Essayez un autre mot ou une recherche plus courte.';

  @override
  String get musicLoadFailed => 'Impossible de charger la musique.';

  @override
  String get musicPlayFailed => 'Impossible de lire ce titre.';

  @override
  String get musicAddToPlaylist => 'Ajouter à une liste';

  @override
  String musicAddTrackToPlaylist(String title) {
    return 'Ajouter $title à une liste';
  }

  @override
  String musicChantCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chants',
      one: '1 chant',
    );
    return '$_temp0';
  }

  @override
  String musicTrackCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titres',
      one: '1 titre',
    );
    return '$_temp0';
  }

  @override
  String musicSizeMb(String size) {
    return '$size Mo';
  }

  @override
  String get musicSignInTitle =>
      'Connectez-vous pour enregistrer et créer des listes';

  @override
  String get musicSignInBody =>
      'Ce que vous enregistrez et vos listes sont conservés avec votre compte.';

  @override
  String get chantRepeat => 'Nombre de répétitions';

  @override
  String get chantRepeatTitle => 'Répéter ce chant';

  @override
  String chantRepeatTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fois',
      one: 'Une seule fois',
    );
    return '$_temp0';
  }

  @override
  String get chantRepeatForever => 'Répéter jusqu\'à l\'arrêt';

  @override
  String chantRepeatProgress(int pass, int total) {
    return 'Répétition $pass sur $total';
  }

  @override
  String chantRepeatForeverProgress(int pass) {
    return 'Répétition $pass · jusqu\'à l\'arrêt';
  }

  @override
  String get chantPrevious => 'Titre précédent';

  @override
  String get chantNext => 'Titre suivant';

  @override
  String get chantWords => 'Paroles';

  @override
  String get chantMeaning => 'Signification';

  @override
  String get chantNoWords => 'Ce titre n\'a pas de paroles.';

  @override
  String get chantNoMeaning => 'Aucune signification n\'a encore été ajoutée.';

  @override
  String get playlistsTitle => 'Listes de lecture';

  @override
  String get playlistsFromJcf => 'De la JCF';

  @override
  String get playlistsYours => 'Les vôtres';

  @override
  String get playlistsEmptyJcf => 'Les listes de la JCF apparaîtront ici.';

  @override
  String get playlistsEmptyMine => 'Vous n\'avez pas encore de liste.';

  @override
  String get playlistsSignInTitle => 'Créez vos propres listes';

  @override
  String get playlistsSignInBody =>
      'Connectez-vous pour réunir chants et enseignements, rien que pour vous.';

  @override
  String get playlistNew => 'Nouvelle liste';

  @override
  String get playlistNameLabel => 'Nom';

  @override
  String get playlistNameHint => 'Par exemple, Avant de dormir';

  @override
  String get playlistNameRequired => 'Donnez un nom à la liste.';

  @override
  String get playlistCreate => 'Créer';

  @override
  String get playlistCancel => 'Annuler';

  @override
  String get playlistCreated => 'Liste créée';

  @override
  String get playlistRename => 'Renommer';

  @override
  String get playlistRenameTitle => 'Renommer la liste';

  @override
  String get playlistRenamed => 'Liste renommée';

  @override
  String get playlistDelete => 'Supprimer la liste';

  @override
  String playlistDeleteTitle(String title) {
    return 'Supprimer « $title » ?';
  }

  @override
  String get playlistDeleteBody =>
      'La liste est retirée de votre compte. Ses chants et enseignements restent dans la bibliothèque.';

  @override
  String get playlistDeleted => 'Liste supprimée';

  @override
  String playlistOptions(String title) {
    return 'Options pour $title';
  }

  @override
  String playlistItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments',
      one: '1 élément',
      zero: 'Vide',
    );
    return '$_temp0';
  }

  @override
  String get playlistCuratedByJcf => 'Sélection de la JCF';

  @override
  String get playlistYours => 'Votre liste';

  @override
  String get playlistPlay => 'Écouter';

  @override
  String get playlistShuffle => 'Aléatoire';

  @override
  String playlistDownloadAll(String size) {
    return 'Tout télécharger · $size';
  }

  @override
  String get playlistEmptyTitle => 'Cette liste est vide';

  @override
  String get playlistEmptyBody =>
      'Ajoutez des chants et des enseignements depuis la bibliothèque ou le lecteur.';

  @override
  String get playlistNothingToPlay =>
      'Rien dans cette liste ne peut encore être lu ici.';

  @override
  String get playlistLoadFailed => 'Impossible de charger cette liste.';

  @override
  String get playlistMoveUp => 'Monter';

  @override
  String get playlistMoveDown => 'Descendre';

  @override
  String get playlistRemoveItem => 'Retirer de la liste';

  @override
  String playlistItemRemoved(String title) {
    return 'Retiré de $title';
  }

  @override
  String playlistAdded(String title) {
    return 'Ajouté à $title';
  }

  @override
  String playlistAlreadyIn(String title) {
    return 'Déjà dans $title';
  }

  @override
  String get savedScreenTitle => 'Enregistrés';

  @override
  String savedAllCount(int count) {
    return 'Tous $count';
  }

  @override
  String get savedKindMusic => 'Musique';

  @override
  String get savedKindInspirations => 'Inspirations';

  @override
  String get savedKindActivities => 'Activités';

  @override
  String get savedKindReplays => 'Rediffusions';

  @override
  String savedEyebrowTeaching(String kind) {
    return 'Enseignement · $kind';
  }

  @override
  String get savedEyebrowPlaylist => 'Liste de lecture';

  @override
  String get savedEyebrowInspiration => 'Inspiration';

  @override
  String get savedEyebrowActivity => 'Activité';

  @override
  String savedOn(String when) {
    return 'Enregistré $when';
  }

  @override
  String savedRemove(String title) {
    return 'Retirer $title des enregistrés';
  }

  @override
  String get savedRemoved => 'Retiré des enregistrés';

  @override
  String get savedUndo => 'Annuler';

  @override
  String get savedEmptyTitle => 'Rien d\'enregistré pour l\'instant';

  @override
  String get savedEmptyKind => 'Rien d\'enregistré ici';

  @override
  String get savedEmptyBody =>
      'Touchez Enregistrer sur un enseignement, un chant ou une inspiration pour le garder ici.';

  @override
  String get savedSignInTitle => 'Connectez-vous pour voir vos enregistrements';

  @override
  String get savedSignInBody =>
      'Les enseignements, chants et inspirations que vous enregistrez sont conservés avec votre compte.';

  @override
  String get savedLoadFailed => 'Impossible de charger vos enregistrements.';

  @override
  String sizeGb(String size) {
    return '$size Go';
  }

  @override
  String get learnDownloaded => 'Téléchargé';

  @override
  String get learnFilterDownloadedNote =>
      'Uniquement ce qui est sur cet appareil ; fonctionne sans internet';

  @override
  String get downloadsManage => 'Gérer';

  @override
  String get downloadsManageTitle => 'Gérer les téléchargements';

  @override
  String get downloadsView => 'Voir';

  @override
  String get downloadsSettingsSub => 'Wi-Fi uniquement, qualité et stockage';

  @override
  String get downloadsSignInTitle => 'Connectez-vous pour télécharger';

  @override
  String get downloadsSignInBody =>
      'Les téléchargements sont liés à votre compte : les enseignements et les chants se lisent sans internet.';

  @override
  String get downloadsEmptyTitle => 'Rien de téléchargé pour l\'instant';

  @override
  String get downloadsEmptyBody =>
      'Téléchargez un enseignement, un cours ou un chant pour l\'avoir sans internet.';

  @override
  String get downloadsBrowse => 'Parcourir les enseignements';

  @override
  String downloadsReady(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments disponibles sans internet · $size',
      one: '1 élément disponible sans internet · $size',
    );
    return '$_temp0';
  }

  @override
  String downloadsInProgressCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count téléchargements en cours',
      one: '1 téléchargement en cours',
    );
    return '$_temp0';
  }

  @override
  String downloadsInProgressHeader(int count) {
    return 'En cours · $count';
  }

  @override
  String downloadsGroupSummary(int count, String size) {
    return '$count · $size';
  }

  @override
  String get downloadsGroupCourses => 'Cours';

  @override
  String get downloadsGroupMusic => 'Musique';

  @override
  String downloadsCourseLessons(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done sur $total leçons',
      one: '$done sur 1 leçon',
    );
    return '$_temp0';
  }

  @override
  String get downloadsUsedByAlarm => 'utilisé par votre réveil';

  @override
  String get downloadsStorage => 'Stockage';

  @override
  String downloadsStorageOf(String used, String limit) {
    return '$used sur $limit autorisés';
  }

  @override
  String get downloadsWifiOnly => 'Télécharger en Wi-Fi uniquement';

  @override
  String get downloadsWifiOnlyNote => 'Préserve vos données mobiles';

  @override
  String get downloadsQuality => 'Qualité vidéo';

  @override
  String get downloadsQualityNote =>
      'S\'applique aux nouveaux téléchargements vidéo. L\'audio n\'a qu\'une qualité.';

  @override
  String get downloadsQualityStandard => 'Standard (économise les données)';

  @override
  String get downloadsQualityHigh => 'Haute';

  @override
  String get downloadsLimit => 'Limite de stockage';

  @override
  String get downloadsLimitNote =>
      'Les téléchargements s\'arrêtent au-delà de cette limite.';

  @override
  String get downloadsRemoveAll => 'Supprimer tous les téléchargements';

  @override
  String get downloadsRemoveAllTitle => 'Supprimer tous les téléchargements ?';

  @override
  String get downloadsRemoveAllBody =>
      'Tout ce qui est téléchargé est supprimé de cet appareil. Vous pourrez le télécharger de nouveau.';

  @override
  String get downloadsRemoveAllConfirm => 'Tout supprimer';

  @override
  String get downloadsRemovedAll =>
      'Tous les téléchargements ont été supprimés';

  @override
  String downloadsExpiryNote(int days) {
    return 'Les téléchargements se lisent sans internet pendant $days jours, puis l\'application vérifie en ligne que vous pouvez les garder.';
  }

  @override
  String downloadQueued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Téléchargement de $count éléments…',
      one: 'Téléchargement…',
    );
    return '$_temp0';
  }

  @override
  String get downloadAlready => 'Déjà téléchargé ou en cours';

  @override
  String get downloadSignIn => 'Connectez-vous pour télécharger';

  @override
  String get downloadUnavailable => 'Ceci ne peut pas être téléchargé';

  @override
  String get downloadOffline =>
      'Vous êtes hors ligne. Connectez-vous pour télécharger.';

  @override
  String get downloadWifiRequired =>
      'Connectez-vous au Wi-Fi ou désactivez « Wi-Fi uniquement ».';

  @override
  String get downloadOverCap =>
      'Pas assez de place sous votre limite de stockage.';

  @override
  String get downloadRemoved => 'Téléchargement supprimé';

  @override
  String downloadRemove(String title) {
    return 'Supprimer $title';
  }

  @override
  String downloadExpiresIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Expire dans $days jours',
      one: 'Expire dans 1 jour',
    );
    return '$_temp0';
  }

  @override
  String get downloadExpiresToday => 'Expire aujourd\'hui';

  @override
  String get downloadExpiredRenew => 'Expiré — connectez-vous pour renouveler';

  @override
  String get downloadExpiredOffline =>
      'Ce téléchargement a expiré. Connectez-vous à internet pour le renouveler.';

  @override
  String get downloadAccessEnded =>
      'Ce contenu ne vous est plus accessible ; il a été supprimé.';

  @override
  String get downloadDownloading => 'Téléchargement…';

  @override
  String downloadPercent(int percent) {
    return '$percent %';
  }

  @override
  String downloadProgressOf(String done, String total) {
    return '$done sur $total';
  }

  @override
  String downloadPausedAt(String progress) {
    return 'En pause · $progress';
  }

  @override
  String get downloadWaiting => 'En attente';

  @override
  String get downloadFailed => 'Échec — connexion perdue';

  @override
  String get downloadRetryShort => 'Réessayer';

  @override
  String downloadRetry(String title) {
    return 'Réessayer $title';
  }

  @override
  String downloadPause(String title) {
    return 'Mettre en pause $title';
  }

  @override
  String downloadResume(String title) {
    return 'Reprendre $title';
  }

  @override
  String downloadCancel(String title) {
    return 'Annuler le téléchargement de $title';
  }

  @override
  String downloadProgressSemantics(String title, int percent) {
    return '$title, $percent % téléchargé';
  }

  @override
  String get alarmTitle => 'Chant du réveil';

  @override
  String get alarmOn => 'Réveil activé';

  @override
  String get alarmOff => 'Désactivé';

  @override
  String alarmIn(int hours, int minutes) {
    return 'dans $hours h $minutes min';
  }

  @override
  String alarmTimeSemantics(String time) {
    return 'Heure du réveil, $time. Modifier';
  }

  @override
  String get alarmRepeatOnce => 'Sonne une fois';

  @override
  String get alarmRepeatDaily => 'Tous les jours';

  @override
  String alarmRepeatDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours par semaine',
      one: '1 jour par semaine',
    );
    return '$_temp0';
  }

  @override
  String get alarmChooseChant => 'Choisir un chant';

  @override
  String get alarmChooseChantNote =>
      'Seuls les chants téléchargés peuvent vous réveiller : le réveil fonctionne ainsi sans internet.';

  @override
  String get alarmNoChants => 'Vous n\'avez pas encore de chant téléchargé.';

  @override
  String get alarmBrowseChants => 'Parcourir les chants';

  @override
  String get alarmNoChantChosen => 'Aucun chant';

  @override
  String get alarmChantNotDownloaded => 'Non téléchargé';

  @override
  String get alarmChoose => 'Choisir';

  @override
  String get alarmChange => 'Modifier';

  @override
  String alarmChantSemantics(String title) {
    return 'Chant du réveil : $title. Modifier';
  }

  @override
  String get alarmDownloadChant => 'Télécharger ce chant';

  @override
  String get alarmRiseGently => 'Réveil en douceur';

  @override
  String get alarmRiseGentlyNote => 'Le volume monte sur 60 secondes';

  @override
  String get alarmSnooze => 'Répétition';

  @override
  String get alarmSnoozeNote => '10 minutes';

  @override
  String get alarmSnoozeAction => 'Répéter dans 10 min';

  @override
  String get alarmIosNote =>
      'Sur iPhone, le réveil est une notification : elle émet un son bref et le chant démarre quand vous l\'ouvrez. Laissez les notifications et le son activés.';

  @override
  String get alarmSave => 'Enregistrer le réveil';

  @override
  String alarmSaved(String time) {
    return 'Réveil réglé à $time';
  }

  @override
  String get alarmTurnedOff => 'Réveil désactivé';

  @override
  String get alarmChooseChantFirst => 'Choisissez d\'abord un chant';

  @override
  String get alarmNeedsDownload =>
      'Téléchargez d\'abord le chant, pour que le réveil fonctionne sans internet.';

  @override
  String get alarmPermissionDenied =>
      'Activez les notifications de JCF pour que le réveil puisse sonner.';

  @override
  String get alarmNotificationTitle => 'C\'est l\'heure du réveil';

  @override
  String alarmNotificationBody(String title) {
    return 'Ouvrez pour écouter $title';
  }

  @override
  String get alarmNotificationBodyPlain =>
      'Ouvrez pour écouter votre chant du réveil';

  @override
  String get alarmChannelName => 'Chant du réveil';

  @override
  String get alarmRinging => 'Votre chant du réveil est en cours';

  @override
  String get chantUseAsWakeUp => 'Utiliser pour le réveil';

  @override
  String get wallpapersTitle => 'Fonds d\'écran et médias';

  @override
  String get wallpapersTab => 'Fonds d\'écran';

  @override
  String get mediaKitTab => 'Kit média';

  @override
  String get wallpapersAll => 'Tous';

  @override
  String get wallpaperCategoryCosmic => 'Cosmique';

  @override
  String get wallpaperCategoryNature => 'Nature';

  @override
  String get wallpaperCategoryLight => 'Lumière';

  @override
  String get wallpaperCategorySymbols => 'Symboles';

  @override
  String get wallpapersLoadFailed =>
      'Les fonds d\'écran ne se sont pas chargés';

  @override
  String get wallpapersEmpty => 'Pas encore de fond d\'écran ici';

  @override
  String get wallpapersEmptyBody =>
      'De nouveaux fonds d\'écran sont ajoutés régulièrement.';

  @override
  String wallpaperOpen(String title) {
    return 'Fond d\'écran $title. Aperçu';
  }

  @override
  String wallpaperPreviewSemantics(String title) {
    return 'Aperçu du fond d\'écran $title';
  }

  @override
  String wallpaperPosition(String category, int index, int total) {
    return '$category · $index sur $total';
  }

  @override
  String get wallpaperSizePhone => 'Téléphone';

  @override
  String get wallpaperSizeTablet => 'Tablette';

  @override
  String get wallpaperSizeDesktop => 'Ordinateur';

  @override
  String get wallpaperSaveToPhotos => 'Enregistrer dans Photos';

  @override
  String get wallpaperSaved => 'Enregistré dans vos photos';

  @override
  String get wallpaperSetFromPhotos =>
      'Définissez-le comme fond d\'écran depuis l\'app Photos de votre téléphone.';

  @override
  String get mediaKitNote =>
      'Kit média : logos, bannières des centres et modèles pour les réseaux sociaux, pour partager les événements JCF — réservé aux membres.';

  @override
  String get mediaKitSignInTitle => 'Connectez-vous pour ouvrir le kit média';

  @override
  String get mediaKitSignInBody =>
      'Le kit média est réservé aux membres de JCF.';

  @override
  String get mediaKitMembersOnly =>
      'Le kit média est réservé aux membres. Adressez-vous à votre centre si vous pensez devoir y avoir accès.';

  @override
  String get mediaKitLoadFailed => 'Le kit média ne s\'est pas chargé';

  @override
  String get mediaKitEmpty => 'Le kit média est encore vide';

  @override
  String get mediaKitLogo => 'Logo';

  @override
  String get mediaKitPhoto => 'Photo';

  @override
  String get mediaKitDocument => 'Document';

  @override
  String mediaKitOpen(String title) {
    return 'Ouvrir $title';
  }

  @override
  String get practiceCategoryAll => 'Tout';

  @override
  String get practiceCategoryMeditation => 'Méditation';

  @override
  String get practiceCategoryBreath => 'Souffle';

  @override
  String get practiceCategoryBody => 'Corps';

  @override
  String get practiceCategorySleep => 'Sommeil';

  @override
  String get practiceLengthAny => 'Toute durée';

  @override
  String get practiceLengthShort => '≤ 10 min';

  @override
  String get practiceLengthMedium => '10–20 min';

  @override
  String get practiceLengthLong => '20 min et +';

  @override
  String get practiceCategoryFilter => 'Catégorie';

  @override
  String get practiceLengthFilter => 'Durée';

  @override
  String get practiceLibraryTitle => 'Pratiques guidées';

  @override
  String get practiceLibraryNoMatch =>
      'Aucune pratique ne correspond à ces filtres.';

  @override
  String get practiceLibraryClearFilters => 'Effacer les filtres';

  @override
  String practiceOpensAtLevel(int number) {
    return 'Ouvert au niveau $number';
  }

  @override
  String get practiceQuickTimer => 'Minuteur';

  @override
  String get practiceQuickLog => 'Noter une pratique';

  @override
  String get practiceQuickReminders => 'Rappels';

  @override
  String get practiceJourneyEyebrow => 'Parcours InnerSpace';

  @override
  String practiceJourneySemantics(String level, int percent) {
    return 'Parcours InnerSpace : $level. $percent % terminé. Ouvre votre parcours.';
  }

  @override
  String get practiceForYou => 'Pour vous';

  @override
  String practiceBeginNamed(String title) {
    return 'Commencer $title';
  }

  @override
  String get practiceBeginPractice => 'Commencer la pratique';

  @override
  String get practiceHowItUnfolds => 'Déroulement';

  @override
  String practiceGuidedBy(String name) {
    return 'Guidé par $name';
  }

  @override
  String get practiceBeforeYouBegin =>
      'Avant de commencer : asseyez-vous bien droit, dans un endroit où vous ne serez pas dérangé. Un casque aide.';

  @override
  String practiceLockedBody(int number) {
    return 'Cette pratique fait partie du niveau $number de votre parcours. Elle s\'ouvre lorsque vous atteignez ce niveau.';
  }

  @override
  String get practiceNoAudioNote =>
      'Cette pratique n\'a pas encore d\'audio guidé. Le minuteur gardera le temps pour vous.';

  @override
  String get practiceDownloadLater =>
      'Le téléchargement des pratiques arrive dans une prochaine mise à jour.';

  @override
  String practiceStepOf(int number, int total) {
    return 'Étape $number sur $total';
  }

  @override
  String get practiceSessionEnd => 'Terminer la séance';

  @override
  String get practiceSessionListen => 'Écoutez et suivez le guide';

  @override
  String get practiceSessionScreenOn => 'L\'écran reste allumé';

  @override
  String get practiceSessionTip =>
      'Astuce : activez « Ne pas déranger » pour une séance au calme.';

  @override
  String get practiceSessionError =>
      'Nous n\'avons pas pu lire cette pratique.';

  @override
  String get practiceEndTitle => 'Terminer cette séance ?';

  @override
  String get practiceEndBody =>
      'Les minutes déjà pratiquées seront enregistrées dans votre suivi.';

  @override
  String get practiceEndKeepGoing => 'Continuer';

  @override
  String get practiceTimerTitle => 'Assise silencieuse';

  @override
  String get practiceTimerDrag => 'Faites glisser pour ajuster';

  @override
  String get practiceTimerLength => 'Durée de la séance';

  @override
  String practiceTimerMinutesValue(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String get practiceIntervalBell => 'Cloche d\'intervalle';

  @override
  String practiceIntervalEvery(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Toutes les $minutes minutes',
      one: 'Toutes les minutes',
    );
    return '$_temp0';
  }

  @override
  String get practiceIntervalOff => 'Désactivée';

  @override
  String get practiceBackgroundSound => 'Son d\'ambiance';

  @override
  String get practiceSoundNone => 'Aucun';

  @override
  String get practiceSoundRain => 'Pluie douce';

  @override
  String get practiceTimerEnd => 'Terminer';

  @override
  String get practiceTimerPaused => 'En pause';

  @override
  String practiceTimerRemaining(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes restantes',
      one: '1 minute restante',
      zero: 'Moins d\'une minute restante',
    );
    return '$_temp0';
  }

  @override
  String practiceTimerAlertBody(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Votre séance de $minutes minutes est terminée.',
      one: 'Votre séance d\'une minute est terminée.',
    );
    return '$_temp0';
  }

  @override
  String get practiceTimerChannel => 'Minuteur de pratique';

  @override
  String get practiceCompleteTitle => 'Pratique terminée';

  @override
  String practiceCompleteSummary(String title, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '1 minute',
    );
    return '$title · $_temp0';
  }

  @override
  String get practiceMoodQuestion => 'Comment vous sentez-vous ?';

  @override
  String get practiceOptional => '(facultatif)';

  @override
  String get practiceMoodRestless => 'Agité';

  @override
  String get practiceMoodTired => 'Fatigué';

  @override
  String get practiceMoodSteady => 'Stable';

  @override
  String get practiceMoodCalm => 'Calme';

  @override
  String get practiceMoodClear => 'Lucide';

  @override
  String get practiceNoteLabel => 'Une note pour vous';

  @override
  String get practiceNoteHint => 'Qu\'avez-vous remarqué ?';

  @override
  String get practiceNotePrivate => 'Vous seul pouvez voir vos notes.';

  @override
  String get practiceSaveToTracker => 'Enregistrer dans mon suivi';

  @override
  String get practiceSavedSnack => 'Enregistré dans votre suivi';

  @override
  String get practiceSaveFailed =>
      'Nous n\'avons pas pu enregistrer. Veuillez réessayer.';

  @override
  String get practiceLogTitle => 'Noter une pratique';

  @override
  String get practiceLogIntro =>
      'Pour une pratique faite en dehors de l\'application.';

  @override
  String get practiceLogWhat => 'Qu\'avez-vous pratiqué ?';

  @override
  String get practiceLogOwn => 'Ma propre pratique';

  @override
  String get practiceLogHowLong => 'Combien de temps ?';

  @override
  String get practiceLogWhen => 'Quand ?';

  @override
  String get practiceLogToday => 'Aujourd\'hui';

  @override
  String get practiceLogYesterday => 'Hier';

  @override
  String practiceLoggedSnack(int days) {
    return 'Pratique notée · série de $days jours';
  }

  @override
  String get practiceGuestCompleteNote =>
      'Connectez-vous pour garder une trace de votre pratique.';

  @override
  String get practiceDone => 'Terminé';

  @override
  String get practiceLoadErrorTitle =>
      'Nous n\'avons pas pu charger cette pratique';

  @override
  String get practiceOpenTracker => 'Voir votre suivi';

  @override
  String get practiceTrackingError =>
      'Nous n\'avons pas pu charger votre pratique';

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
      other: '$count jours',
      one: '1 jour',
    );
    return '$_temp0';
  }

  @override
  String practiceDayMinutesSemantics(String day, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '1 minute',
      zero: 'aucune pratique',
    );
    return '$day, $_temp0';
  }

  @override
  String get practiceKindGuided => 'Guidée';

  @override
  String get practiceKindTimer => 'Minuteur';

  @override
  String get practiceKindLogged => 'Notée';

  @override
  String get practiceTrackerTitle => 'Aujourd\'hui';

  @override
  String get practiceTrackerToday => 'Pratiqué aujourd\'hui';

  @override
  String get practiceTrackerStreak => 'Série actuelle';

  @override
  String get practiceTrackerThisWeek => 'Cette semaine';

  @override
  String get practiceTrackerLoggedToday => 'Noté aujourd\'hui';

  @override
  String get practiceTrackerNothingToday =>
      'Rien de noté aujourd\'hui. Toute pratique compte, même cinq minutes.';

  @override
  String get practiceTrackerLogByHand => 'Noter une pratique à la main';

  @override
  String get practiceTrackerMore => 'Votre pratique';

  @override
  String get practiceGoalTitle => 'Objectif de la semaine';

  @override
  String get practiceGoalIntro =>
      'Combien de jours par semaine souhaitez-vous pratiquer ? Choisissez ce qui vous semble bienveillant, pas strict.';

  @override
  String get practiceGoalPickerLabel => 'Jours par semaine';

  @override
  String practiceGoalDaysAWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours par semaine',
      one: '1 jour par semaine',
    );
    return '$_temp0';
  }

  @override
  String practiceGoalLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Objectif : $count jours par semaine',
      one: 'Objectif : 1 jour par semaine',
    );
    return '$_temp0';
  }

  @override
  String get practiceGoalChange => 'Modifier';

  @override
  String practiceGoalChangeSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Objectif de la semaine, $count jours. Modifier',
      one: 'Objectif de la semaine, 1 jour. Modifier',
    );
    return '$_temp0';
  }

  @override
  String get practiceGoalMet =>
      'Vous avez atteint votre objectif cette semaine. Bravo.';

  @override
  String get practiceGoalSaveFailed =>
      'Nous n\'avons pas pu enregistrer votre objectif. Veuillez réessayer.';

  @override
  String get practiceCalendarTitle => 'Calendrier';

  @override
  String get practiceCalendarPrevious => 'Mois précédent';

  @override
  String get practiceCalendarNext => 'Mois suivant';

  @override
  String get practiceCalendarLess => 'Moins';

  @override
  String get practiceCalendarMore => 'Plus';

  @override
  String get practiceCalendarLegendSemantics =>
      'Plus le jour est foncé, plus il y a de minutes de pratique';

  @override
  String practiceCalendarDayNone(String day) {
    return '$day, aucune pratique';
  }

  @override
  String practiceCalendarMonthSummary(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours de pratique · $time ce mois-ci',
      one: '1 jour de pratique · $time ce mois-ci',
    );
    return '$_temp0';
  }

  @override
  String get practiceCalendarMonthEmpty =>
      'Aucune pratique notée ce mois-ci pour le moment.';

  @override
  String practiceCalendarDaySummary(int count, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pratiques · $time',
      one: '1 pratique · $time',
    );
    return '$_temp0';
  }

  @override
  String get practiceCalendarDayEmpty => 'Aucune pratique ce jour-là.';

  @override
  String get practiceStreakTitle => 'Votre série';

  @override
  String practiceStreakLongestTotal(int longest, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      longest,
      locale: localeName,
      other: '$longest jours',
      one: '1 jour',
    );
    String _temp1 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total jours au total',
      one: '1 jour au total',
    );
    return 'Plus longue série : $_temp0 · $_temp1';
  }

  @override
  String get practiceStreakMilestones => 'Étapes';

  @override
  String practiceMilestoneDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'jours',
      one: 'jour',
    );
    return '$_temp0';
  }

  @override
  String get practiceMilestoneReached => 'Atteinte';

  @override
  String practiceMilestoneToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'encore $count',
      one: 'encore 1',
    );
    return '$_temp0';
  }

  @override
  String practiceMilestoneReachedSemantics(int days) {
    return 'Étape de $days jours, atteinte';
  }

  @override
  String practiceMilestoneReachedOnSemantics(int days, String date) {
    return 'Étape de $days jours, atteinte le $date';
  }

  @override
  String practiceMilestoneToGoSemantics(int days, int left) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: 'encore $left jours',
      one: 'encore 1 jour',
    );
    return 'Étape de $days jours, pas encore atteinte, $_temp0';
  }

  @override
  String get practiceStreakMissTitle => 'Si vous manquez un jour';

  @override
  String get practiceStreakMissBody =>
      'Votre série recommence à un — vos jours au total et vos étapes restent. Toute pratique compte, même cinq minutes.';

  @override
  String get practiceStreakBrokenTitle => 'Un nouveau départ';

  @override
  String practiceStreakBrokenBody(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other:
          'Votre prochaine pratique commence une nouvelle série. Vos $total jours de pratique et vos étapes restent avec vous.',
      one:
          'Votre prochaine pratique commence une nouvelle série. Votre jour de pratique et vos étapes restent avec vous.',
    );
    return '$_temp0';
  }

  @override
  String get practiceStreakFirstTitle => 'Votre premier jour';

  @override
  String get practiceStreakFirstBody =>
      'Votre première pratique lance votre série. Toute pratique compte, même cinq minutes.';

  @override
  String get practiceStatsTitle => 'Statistiques';

  @override
  String get practiceStatsRangeLabel => 'Période';

  @override
  String get practiceStatsWeek => 'Semaine';

  @override
  String get practiceStatsMonth => 'Mois';

  @override
  String get practiceStatsYear => 'Année';

  @override
  String get practiceStatsPractised => 'Pratiqué';

  @override
  String practiceStatsSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Séances',
      one: 'Séance',
    );
    return '$_temp0';
  }

  @override
  String get practiceStatsAverage => 'Séance moyenne';

  @override
  String get practiceStatsPerDay => 'Minutes par jour';

  @override
  String get practiceStatsPerWeek => 'Minutes par semaine';

  @override
  String get practiceStatsPerMonth => 'Minutes par mois';

  @override
  String practiceStatsWeekOf(String date) {
    return 'Semaine du $date';
  }

  @override
  String get practiceStatsMostPractised => 'Les plus pratiquées';

  @override
  String practiceStatsTimes(int count) {
    return '$count×';
  }

  @override
  String practiceStatsTopSemantics(String title, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fois',
      one: 'une fois',
    );
    return '$title, $_temp0';
  }

  @override
  String get practiceStatsWhen => 'Quand vous pratiquez';

  @override
  String practiceStatsTimeSemantics(String part, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séances',
      one: '1 séance',
      zero: 'aucune séance',
    );
    return '$part, $_temp0';
  }

  @override
  String get practiceTimeEarlyMorning => 'Tôt le matin (avant 7 h)';

  @override
  String get practiceTimeMorning => 'Matin';

  @override
  String get practiceTimeAfternoon => 'Après-midi';

  @override
  String get practiceTimeEvening => 'Soir';

  @override
  String get practiceTimeNight => 'Nuit';

  @override
  String get practiceStatsPeakEarlyMorning =>
      'Le plus souvent tôt le matin, avant 7 h.';

  @override
  String get practiceStatsPeakMorning => 'Le plus souvent le matin.';

  @override
  String get practiceStatsPeakAfternoon => 'Le plus souvent l\'après-midi.';

  @override
  String get practiceStatsPeakEvening => 'Le plus souvent le soir.';

  @override
  String get practiceStatsPeakNight => 'Le plus souvent la nuit.';

  @override
  String get practiceStatsEmptyWeek =>
      'Pas encore de pratique cette semaine. Vos chiffres apparaîtront ici.';

  @override
  String get practiceStatsEmptyMonth =>
      'Pas encore de pratique ce mois-ci. Vos chiffres apparaîtront ici.';

  @override
  String get practiceStatsEmptyYear =>
      'Pas encore de pratique cette année. Vos chiffres apparaîtront ici.';

  @override
  String get practiceHistoryTitle => 'Historique de pratique';

  @override
  String get practiceHistoryFilter => 'Filtrer par type';

  @override
  String get practiceHistoryAll => 'Tout';

  @override
  String practiceHistoryMonthSummary(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours · $time',
      one: '1 jour · $time',
    );
    return '$_temp0';
  }

  @override
  String get practiceHistoryEmpty =>
      'Vos séances de pratique apparaîtront ici.';

  @override
  String get practiceHistoryEmptyKind =>
      'Aucune séance de ce type pour le moment.';

  @override
  String get practiceHistoryLoadMore => 'Afficher les séances plus anciennes';

  @override
  String get practiceHistoryEditHint =>
      'Modifier l\'humeur et la note, ou supprimer';

  @override
  String get practiceHistoryDelete => 'Supprimer';

  @override
  String get practiceHistoryDeleteTitle => 'Supprimer cette séance ?';

  @override
  String get practiceHistoryDeleteBody =>
      'Elle sera retirée de votre historique, de votre série et de vos statistiques, avec sa note.';

  @override
  String get practiceHistoryKeep => 'Garder';

  @override
  String get practiceHistoryDeleted => 'Séance supprimée';

  @override
  String get practiceHistoryUndo => 'Annuler';

  @override
  String get practiceHistoryDeleteFailed =>
      'Nous n\'avons pas pu supprimer cette séance. Elle est de retour dans votre historique.';

  @override
  String get practiceRemindersTitle => 'Rappels de pratique';

  @override
  String get practiceRemindersIntro =>
      'Un léger rappel aux heures que vous choisissez. Nous n\'en enverrons pas plus que prévu.';

  @override
  String get practiceRemindersEmpty =>
      'Aucun rappel pour l\'instant. Ajoutez-en un à une heure qui convient à votre journée.';

  @override
  String get practiceRemindersAdd => 'Ajouter un rappel';

  @override
  String practiceRemindersLimit(int count) {
    return 'Vous pouvez définir jusqu\'à $count rappels.';
  }

  @override
  String get practiceRemindersOff =>
      'Les notifications sont désactivées pour cette application. Activez-les pour recevoir les rappels.';

  @override
  String get practiceRemindersTurnOn => 'Les activer';

  @override
  String get practiceRemindersOpenSettings => 'Ouvrir les réglages';

  @override
  String get practiceRemindersEveryDay => 'Tous les jours';

  @override
  String get practiceRemindersWeekdays => 'En semaine';

  @override
  String get practiceRemindersWeekends => 'Le week-end';

  @override
  String get practiceReminderDefaultLabel => 'Rappel de pratique';

  @override
  String practiceReminderSemantics(String time, String label, String days) {
    return '$time, $label, $days';
  }

  @override
  String get practiceReminderEditHint => 'Modifier le rappel';

  @override
  String practiceReminderSwitch(String time) {
    return 'Rappel à $time';
  }

  @override
  String get practiceReminderAddTitle => 'Nouveau rappel';

  @override
  String get practiceReminderEditTitle => 'Modifier le rappel';

  @override
  String practiceReminderTimeSemantics(String time) {
    return 'Heure, $time. Modifier';
  }

  @override
  String get practiceReminderDays => 'Jours';

  @override
  String get practiceReminderPickDay => 'Choisissez au moins un jour.';

  @override
  String get practiceReminderLabel => 'Libellé (facultatif)';

  @override
  String get practiceReminderLabelHint => 'Pratique du matin';

  @override
  String get practiceReminderDelete => 'Supprimer';

  @override
  String get practiceReminderNotificationTitle =>
      'C\'est l\'heure de pratiquer';

  @override
  String get practiceReminderNotificationBody =>
      'Quelques minutes de calme vous attendent.';

  @override
  String get practiceReminderChannel => 'Rappels de pratique';

  @override
  String get journeyTitle => 'Votre parcours';

  @override
  String get journeyIntro =>
      'À votre rythme. Chaque niveau s\'ouvre quand le précédent est terminé.';

  @override
  String journeyLevelOf(int number, int count) {
    return 'Niveau $number sur $count';
  }

  @override
  String journeyOverallPercent(int percent) {
    return '$percent % du cours terminé';
  }

  @override
  String journeyCompletedOn(String date) {
    return 'Terminé · $date';
  }

  @override
  String get journeyCompleted => 'Terminé';

  @override
  String journeyInProgress(int percent) {
    return 'En cours · $percent %';
  }

  @override
  String journeyOpenStatus(int percent) {
    return 'Ouvert · $percent %';
  }

  @override
  String journeyOpensAfter(int number) {
    return 'S\'ouvre après le niveau $number';
  }

  @override
  String get journeyLocked => 'Verrouillé';

  @override
  String get journeySemanticsDone => 'terminé';

  @override
  String journeySemanticsCurrent(int percent) {
    return 'en cours, $percent pour cent';
  }

  @override
  String journeySemanticsOpen(int percent) {
    return 'ouvert, $percent pour cent';
  }

  @override
  String get journeySemanticsLocked => 'verrouillé';

  @override
  String journeySemanticsLockedAfter(int number) {
    return 'verrouillé, s\'ouvre après le niveau $number';
  }

  @override
  String journeyLevelSemantics(int number, String title, String state) {
    return 'Niveau $number, $title, $state';
  }

  @override
  String get journeyMyProgress => 'Ma progression';

  @override
  String get journeyCompletedLevels => 'Niveaux terminés';

  @override
  String get journeyEmptyTitle => 'Votre parcours commence avec un programme';

  @override
  String get journeyEmptyBody =>
      'Quand vous êtes inscrit à un programme, ses niveaux apparaissent ici, avec où vous en êtes et la suite.';

  @override
  String get journeyNoLevelsTitle => 'Pas encore de niveaux';

  @override
  String get journeyNoLevelsBody =>
      'Votre cours n\'est pas encore organisé en niveaux. Ses leçons sont dans Apprendre.';

  @override
  String get journeyOpenHint => 'Ouvre votre parcours';

  @override
  String levelEyebrowCurrent(int number) {
    return 'Niveau $number · en cours';
  }

  @override
  String levelEyebrowDone(int number) {
    return 'Niveau $number · terminé';
  }

  @override
  String levelEyebrowOpen(int number) {
    return 'Niveau $number · ouvert';
  }

  @override
  String get levelToComplete => 'Pour terminer ce niveau';

  @override
  String get levelReqLessons => 'Leçons terminées';

  @override
  String get levelReqPracticeDays => 'Jours de pratique';

  @override
  String get levelReqReflection => 'Réflexion du niveau';

  @override
  String get levelReqDone => 'Fait';

  @override
  String get levelReqToDo => 'À faire';

  @override
  String journeyFraction(int done, int total) {
    return '$done / $total';
  }

  @override
  String levelReqSemantics(String requirement, String value) {
    return '$requirement : $value';
  }

  @override
  String get levelStart => 'Commencer le niveau';

  @override
  String get levelReview => 'Revoir le niveau';

  @override
  String levelSeeAllLessons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Voir les $count leçons',
      one: 'Voir la leçon',
    );
    return '$_temp0';
  }

  @override
  String get levelLessonsTitle => 'Leçons de ce niveau';

  @override
  String get levelPracticesTitle => 'Pratiques de ce niveau';

  @override
  String levelCompletedOn(String date) {
    return 'Terminé le $date';
  }

  @override
  String lockedBadge(int number, int after) {
    return 'Niveau $number · s\'ouvre après le niveau $after';
  }

  @override
  String lockedBadgePlain(int number) {
    return 'Niveau $number · verrouillé';
  }

  @override
  String lockedLessonCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count leçons',
      one: '1 leçon',
    );
    return '$_temp0';
  }

  @override
  String lockedPracticeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pratiques guidées',
      one: '1 pratique guidée',
    );
    return '$_temp0';
  }

  @override
  String get lockedLeftTitle => 'Pour l\'ouvrir';

  @override
  String lockedLessonsLeft(int count, int level) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Encore $count leçons du niveau $level',
      one: 'Encore 1 leçon du niveau $level',
    );
    return '$_temp0';
  }

  @override
  String lockedDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Encore $count jours de pratique',
      one: 'Encore 1 jour de pratique',
    );
    return '$_temp0';
  }

  @override
  String lockedReflection(int level) {
    return 'Réflexion du niveau $level';
  }

  @override
  String lockedFinishFirst(String title) {
    return 'Terminez d\'abord $title';
  }

  @override
  String lockedDoneSemantics(String item) {
    return '$item, fait';
  }

  @override
  String lockedContinue(int number) {
    return 'Continuer le niveau $number';
  }

  @override
  String get lockedNotify => 'Me prévenir quand il s\'ouvre';

  @override
  String get lockedNotifyBody =>
      'Nous vous enverrons une notification quand ce niveau s\'ouvrira.';

  @override
  String get lockedNotifyError => 'Impossible d\'enregistrer. Réessayez.';

  @override
  String get progressTitle => 'Ma progression';

  @override
  String progressEnrolled(String date) {
    return 'Inscrit le $date';
  }

  @override
  String get progressStatusActive => 'Active';

  @override
  String get progressStatusPaused => 'En pause';

  @override
  String get progressStatusCompleted => 'Terminée';

  @override
  String get progressStatusExpired => 'Accès expiré';

  @override
  String get progressStatusSuspended => 'Suspendue';

  @override
  String progressLevelMeta(int count, int percent) {
    return 'sur $count · $percent %';
  }

  @override
  String get progressLessonsDone => 'Leçons terminées';

  @override
  String get progressDaysPractised => 'Jours de pratique';

  @override
  String get progressStreak => 'Jours de suite';

  @override
  String get progressAssignments => 'Devoirs';

  @override
  String get progressYourMentor => 'Votre mentor';

  @override
  String get progressMessage => 'Message';

  @override
  String get progressMessageSoon => 'La messagerie arrive bientôt';

  @override
  String get progressNoCompleted =>
      'Aucun niveau terminé pour le moment. Ils apparaîtront ici au fur et à mesure.';

  @override
  String get progressViewJourney => 'Voir votre parcours';

  @override
  String get progressEmptyTitle => 'Pas encore de programme';

  @override
  String get progressEmptyBody =>
      'Quand vous rejoindrez un programme, vos niveaux, leçons et votre mentor apparaîtront ici.';

  @override
  String get progressSeeAllCompleted => 'Voir tous les niveaux terminés';

  @override
  String get completedBadge => 'Terminé';

  @override
  String completedStarted(String date) {
    return 'Commencé le $date';
  }

  @override
  String completedLessons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'leçons',
      one: 'leçon',
    );
    return '$_temp0';
  }

  @override
  String completedPracticeDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'jours de pratique',
      one: 'jour de pratique',
    );
    return '$_temp0';
  }

  @override
  String completedReflections(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'réflexions',
      one: 'réflexion',
    );
    return '$_temp0';
  }

  @override
  String completedNextTitle(int number) {
    return 'Le niveau $number est le prochain';
  }

  @override
  String completedNextBody(int percent) {
    return '$percent % du chemin parcouru. Continuez : il apparaîtra ici une fois terminé.';
  }

  @override
  String get completedEmpty => 'Aucun niveau terminé';

  @override
  String completedStatsSemantics(int lessons, int days, int reflections) {
    return '$lessons leçons, $days jours de pratique, $reflections réflexions';
  }

  @override
  String get certTitle => 'Certificats';

  @override
  String get certIssuedBadge => 'Délivré';

  @override
  String get certRevokedBadge => 'Révoqué';

  @override
  String get certInProgressBadge => 'En cours';

  @override
  String get certCourseLabel => 'Cours';

  @override
  String certPercentComplete(int percent) {
    return '$percent % terminé';
  }

  @override
  String get certFooter =>
      'Les certificats sont délivrés par la Jan Cosmic Foundation. Chacun peut en vérifier un grâce à son code QR ou à son identifiant.';

  @override
  String get certEmptyTitle => 'Pas encore de certificat';

  @override
  String get certEmptyBody =>
      'Vous recevez un certificat chaque fois que vous terminez un niveau de votre parcours ou toutes les leçons d\'un cours.';

  @override
  String get certVerifyAction => 'Vérifier un certificat';

  @override
  String get certViewCertificate => 'Voir le certificat';

  @override
  String get certSeeAll => 'Vos certificats';

  @override
  String get certDetailTitle => 'Certificat';

  @override
  String get certOfCompletion => 'Certificat de réussite';

  @override
  String get certCertifies => 'Nous certifions que';

  @override
  String get certHasCompleted => 'a terminé';

  @override
  String certOfProgramme(String programme) {
    return 'du programme $programme';
  }

  @override
  String get certIssuedLabel => 'Délivré le';

  @override
  String get certIdLabel => 'Identifiant du certificat';

  @override
  String get certQrSemantics => 'Code QR pour vérifier ce certificat';

  @override
  String certCardSemantics(
    String name,
    String title,
    String date,
    String code,
  ) {
    return 'Certificat de réussite. $name a terminé $title. Délivré le $date. Identifiant $code.';
  }

  @override
  String get certDownloadPdf => 'Télécharger le PDF';

  @override
  String get certShare => 'Partager';

  @override
  String get certRevokedNote =>
      'La Jan Cosmic Foundation a révoqué ce certificat. Il ne peut plus être téléchargé ni partagé.';

  @override
  String get certShareTitle => 'Partager votre certificat';

  @override
  String get certPdfSub => 'A4, prêt à imprimer';

  @override
  String get certSaveImage => 'Enregistrer en image';

  @override
  String get certSaveImageSub => 'Pour vos photos';

  @override
  String get certShareImage => 'Partager l\'image et le lien';

  @override
  String get certShareImageSub => 'WhatsApp, messages et plus';

  @override
  String get certCopyLink => 'Copier le lien de vérification';

  @override
  String get certMoreOptions => 'Plus d\'options';

  @override
  String get certMoreOptionsSub => 'E-mail, LinkedIn et autres';

  @override
  String certShareText(String title, String url) {
    return 'Mon certificat de la Jan Cosmic Foundation : $title. Vérifiez-le ici : $url';
  }

  @override
  String get certPdfPreparing => 'Préparation de votre PDF…';

  @override
  String certPdfDone(String fileName) {
    return '$fileName est prêt';
  }

  @override
  String get certPdfFailed => 'Nous n\'avons pas pu obtenir le PDF. Réessayez.';

  @override
  String get certImageSaved => 'Enregistré dans vos photos';

  @override
  String get certLinkCopied => 'Lien de vérification copié';

  @override
  String get certShareFailed =>
      'Nous n\'avons pas pu partager le certificat. Réessayez.';

  @override
  String get verifyTitle => 'Vérifier un certificat';

  @override
  String get verifyScanHint =>
      'Dirigez votre appareil photo vers le code QR d\'un certificat.';

  @override
  String get verifyCameraSemantics =>
      'Vue de l\'appareil photo pour scanner le code QR d\'un certificat';

  @override
  String get verifyTypeInstead => 'Ou saisissez l\'identifiant';

  @override
  String get verifyCodeHint => 'JCF-C-2026-0418';

  @override
  String get verifyCodeInvalid =>
      'Saisissez un identifiant comme JCF-C-2026-0418.';

  @override
  String get verifyAction => 'Vérifier';

  @override
  String get verifyNotCertificate => 'Ce code QR n\'est pas un certificat JCF.';

  @override
  String get verifyCameraDeniedTitle =>
      'L\'accès à l\'appareil photo est désactivé';

  @override
  String get verifyCameraDeniedBody =>
      'Pour scanner un code QR, autorisez l\'accès à l\'appareil photo dans les Réglages. Vous pouvez aussi saisir l\'identifiant ci-dessous.';

  @override
  String get verifyOpenSettings => 'Ouvrir les réglages';

  @override
  String get verifyCameraUnavailableTitle =>
      'L\'appareil photo n\'est pas disponible';

  @override
  String get verifyCameraUnavailableBody =>
      'Vous pouvez toujours saisir l\'identifiant du certificat ci-dessous.';

  @override
  String get verifyValidBadge => 'Vérifié';

  @override
  String get verifyValidTitle => 'Ce certificat est authentique';

  @override
  String get verifyValidBody => 'Délivré par la Jan Cosmic Foundation.';

  @override
  String get verifyRevokedTitle => 'Ce certificat a été révoqué';

  @override
  String get verifyRevokedBody =>
      'La Jan Cosmic Foundation ne le reconnaît plus.';

  @override
  String get verifyNotFoundTitle => 'Nous n\'avons pas trouvé ce certificat';

  @override
  String verifyNotFoundBody(String code) {
    return 'Vérifiez l\'identifiant $code et réessayez.';
  }

  @override
  String get verifyAwardedTo => 'Décerné à';

  @override
  String get verifyAchievement => 'Réussite';

  @override
  String get verifyPrivacyNote =>
      'Une vérification n\'affiche que le nom, la réussite et la date. Un identifiant qui ne correspond pas n\'affiche jamais les données de personne.';

  @override
  String get verifyScanAnother => 'Scanner un autre code';

  @override
  String get verifyError => 'Nous n\'avons pas pu vérifier ce certificat';

  @override
  String get courseCertificateReady => 'Votre certificat de cours est prêt.';

  @override
  String get courseCertificateRevoked =>
      'Votre certificat pour ce cours a été révoqué.';

  @override
  String get regSignInTitle => 'Connectez-vous pour voir vos inscriptions';

  @override
  String get regSignInBody =>
      'Les programmes auxquels vous vous inscrivez, leurs cartes QR et leurs reçus apparaissent ici.';

  @override
  String get regSignInAction => 'Se connecter';

  @override
  String get regUpcoming => 'À venir';

  @override
  String get regPast => 'Passées';

  @override
  String regUpcomingCount(int count) {
    return 'À venir · $count';
  }

  @override
  String regPastCount(int count) {
    return 'Passées · $count';
  }

  @override
  String get regUpcomingEmptyTitle => 'Rien à venir';

  @override
  String get regUpcomingEmptyBody =>
      'Quand vous vous inscrivez à un programme, il apparaît ici avec ses cartes QR.';

  @override
  String get regBrowsePrograms => 'Voir les programmes';

  @override
  String get regPastEmptyTitle => 'Aucune inscription passée';

  @override
  String get regPastEmptyBody =>
      'Les programmes auxquels vous avez participé ou que vous avez annulés seront conservés ici.';

  @override
  String get regPaymentNotFinished => 'Paiement non terminé';

  @override
  String regAmountHeldUntil(String amount, String time) {
    return '$amount · réservé jusqu’au $time';
  }

  @override
  String regHeldUntil(String time) {
    return 'Vos places sont réservées jusqu’au $time. Terminez le paiement pour les garder.';
  }

  @override
  String get regFinishPaying => 'Terminer le paiement';

  @override
  String get regHoldExpired =>
      'Cette inscription n’a pas été payée à temps et ses places ont été libérées.';

  @override
  String get regExpiredNote =>
      'Cette inscription n’a pas été payée dans les 24 heures : ses places ont été libérées. Inscrivez-vous de nouveau s’il reste des places.';

  @override
  String get regPaidButFull =>
      'Votre paiement a été reçu, mais les places n’étaient plus libres. Votre centre vous contactera pour le remboursement.';

  @override
  String get regNextUp => 'Prochainement';

  @override
  String regNextUpIn(String when) {
    return 'Prochainement · $when';
  }

  @override
  String regStartsIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dans $count jours',
      one: 'demain',
      zero: 'aujourd’hui',
    );
    return '$_temp0';
  }

  @override
  String regStartsInBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dans $count jours',
      one: 'Demain',
      zero: 'Aujourd’hui',
    );
    return '$_temp0';
  }

  @override
  String get regHappeningNow => 'En cours';

  @override
  String get regEnded => 'Terminé';

  @override
  String regPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personnes',
      one: '1 personne',
    );
    return '$_temp0';
  }

  @override
  String get regQrCards => 'Cartes QR';

  @override
  String get regOpenQrCards => 'Ouvrir les cartes QR';

  @override
  String get regDetails => 'Détails';

  @override
  String get regStatusPending => 'Paiement non terminé';

  @override
  String get regStatusConfirmed => 'Confirmée';

  @override
  String get regStatusConfirmedPaid => 'Confirmée · payée';

  @override
  String get regStatusCancelled => 'Annulée';

  @override
  String get regStatusExpired => 'Non payée à temps';

  @override
  String get regStatusAttended => 'Participé';

  @override
  String get regStatusEnded => 'Terminé';

  @override
  String get regDetailTitle => 'Inscription';

  @override
  String regPeopleTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personnes',
      one: '1 personne',
    );
    return '$_temp0';
  }

  @override
  String regQrFor(String name) {
    return 'Code QR d’accueil de $name';
  }

  @override
  String get regAccommodation => 'Hébergement';

  @override
  String regRooms(int count, String tier) {
    return '$count × $tier';
  }

  @override
  String get regRoomsAssignedAtCheckIn =>
      'Vos numéros de chambre sont donnés à l’accueil.';

  @override
  String get regPaymentTitle => 'Paiement';

  @override
  String regLineTimes(String label, int count) {
    return '$label × $count';
  }

  @override
  String get regPaid => 'Payé';

  @override
  String get regTotal => 'Total';

  @override
  String get regPaidWith => 'Payé avec';

  @override
  String get regReceipt => 'Reçu';

  @override
  String get regDirections => 'Itinéraire';

  @override
  String get regDirectionsFailed => 'Impossible d’ouvrir les cartes.';

  @override
  String get regCancelPlace => 'Annuler ma place';

  @override
  String get regKeepPlace => 'Garder ma place';

  @override
  String get regCancelConfirmTitle => 'Annuler votre place ?';

  @override
  String get regCancelConfirmBody =>
      'Vos places seront libérées pour d’autres personnes.';

  @override
  String get regCancelConfirmPaid =>
      'Vos places seront libérées. Les remboursements sont faits par votre centre, pas dans l’application.';

  @override
  String get regCancelled => 'Votre inscription a été annulée.';

  @override
  String get regCancelFailed => 'Impossible d’annuler. Réessayez.';

  @override
  String get regCancelContactCentre =>
      'L’annulation gratuite est terminée. Pour modifier ou annuler, contactez votre centre.';

  @override
  String regFreeCancellationUntil(String date) {
    return 'Annulation gratuite jusqu’au $date. Ensuite, contactez votre centre.';
  }

  @override
  String regCardOf(int index, int count) {
    return '$index sur $count';
  }

  @override
  String get regIdCardEyebrow => 'Carte d’identification du programme';

  @override
  String get regCheckedIn => 'Enregistré';

  @override
  String get regCardsFooter =>
      'Luminosité augmentée pour le scan · Enregistrées pour un usage hors ligne';

  @override
  String get regCardsShowingSaved => 'Hors ligne · vos cartes enregistrées';

  @override
  String get regCardsOfflineNone =>
      'Vous êtes hors ligne et ces cartes ne sont pas encore enregistrées sur ce téléphone. Ouvrez-les une fois avec une connexion pour les garder.';

  @override
  String get regCardsNotYet =>
      'Les cartes QR apparaissent une fois l’inscription confirmée.';

  @override
  String get regPaidOn => 'Payé le';

  @override
  String get regMethod => 'Moyen';

  @override
  String get regRegistration => 'Inscription';

  @override
  String get regTotalPaid => 'Total payé';

  @override
  String get regReceiptFoundation => 'Jan Cosmic Foundation · Accra, Ghana';

  @override
  String get regRefundsByCentre =>
      'Les remboursements et modifications sont gérés par votre centre.';

  @override
  String get regReceiptNone => 'Il n’y a pas de reçu pour cette inscription.';

  @override
  String regReceiptShareText(String number, String program, String amount) {
    return 'Reçu $number · $program · $amount';
  }

  @override
  String regReceiptRegistration(String reference) {
    return 'Inscription $reference';
  }

  @override
  String get regReceiptShareFailed => 'Impossible de partager le reçu.';

  @override
  String get regReceiptPdfFailed => 'Impossible d’obtenir le PDF. Réessayez.';

  @override
  String get regMethodCard => 'Carte';

  @override
  String get regMethodMobileMoney => 'Mobile money';

  @override
  String get regMethodBank => 'Banque';

  @override
  String get regMethodOther => 'Paystack';

  @override
  String regMethodWithDigits(String method, String digits) {
    return '$method ••• $digits';
  }

  @override
  String get regViewMine => 'Voir mon inscription';

  @override
  String get regProgramFull => 'Complet';

  @override
  String get regFullError =>
      'Ce programme est complet. Les places réservées non payées sont libérées après 24 heures : revenez plus tard.';

  @override
  String get regRoomsSoldOutError =>
      'Il ne reste pas assez de chambres de ce type pour votre groupe. Choisissez une autre option.';

  @override
  String regTooManyPeople(int count) {
    return 'Au maximum $count personnes par inscription.';
  }

  @override
  String get progSearchTooltip => 'Rechercher des programmes';

  @override
  String get progFinderTooltip => 'Trouver un programme';

  @override
  String get progTypeRetreat => 'Retraite';

  @override
  String get progTypeCourse => 'Cours';

  @override
  String get progTypeWorkshop => 'Atelier';

  @override
  String get progTypeGathering => 'Rencontre';

  @override
  String get progTypeRetreats => 'Retraites';

  @override
  String get progTypeCourses => 'Cours';

  @override
  String get progTypeWorkshops => 'Ateliers';

  @override
  String get progTypeGatherings => 'Rencontres';

  @override
  String get progAll => 'Tous';

  @override
  String get progOnline => 'En ligne';

  @override
  String get progAudienceEveryone => 'Ouvert à tous';

  @override
  String get progAudienceMembers => 'Membres';

  @override
  String get progAudienceStudents => 'Étudiants';

  @override
  String get progStateOpen => 'Ouvert';

  @override
  String progStatePlacesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places restantes',
      one: '1 place restante',
    );
    return '$_temp0';
  }

  @override
  String progStateOpensOn(String date) {
    return 'Ouverture le $date';
  }

  @override
  String get progStateOpeningSoon => 'Bientôt ouvert';

  @override
  String get progStateClosed => 'Fermé';

  @override
  String get progStateFull => 'Complet';

  @override
  String get progStateRegistered => 'Inscrit';

  @override
  String progHeroOpens(String date) {
    return 'Inscriptions dès le $date';
  }

  @override
  String get progFree => 'Gratuit';

  @override
  String progFromPrice(String price) {
    return 'dès $price';
  }

  @override
  String progMyRegsUpcoming(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count à venir',
      one: '1 à venir',
      zero: 'Aucune inscription pour l’instant',
    );
    return '$_temp0';
  }

  @override
  String get progMyRegsGuest => 'Connectez-vous pour voir les vôtres';

  @override
  String get progOpenForRegistration => 'Inscriptions ouvertes';

  @override
  String get progComingUp => 'À venir';

  @override
  String get progSeeAll => 'Tout voir';

  @override
  String get progEmptyTitle => 'Aucun programme pour l’instant';

  @override
  String get progEmptyBody =>
      'Les nouvelles retraites, cours et ateliers apparaissent ici dès l’ouverture des inscriptions.';

  @override
  String get progFinderWhat => '1 · Que recherchez-vous ?';

  @override
  String get progFinderNotSure => 'Pas encore sûr';

  @override
  String get progFinderWhere => '2 · Où ?';

  @override
  String get progFinderAnywhere => 'Partout';

  @override
  String get progFinderIncludeOnline => 'Inclure les programmes en ligne';

  @override
  String get progFinderWhen => '3 · Quand ?';

  @override
  String get progWhenAny => 'N’importe quand';

  @override
  String get progWhenThisMonth => 'Ce mois-ci';

  @override
  String get progWhenNext3Months => 'Les 3 prochains mois';

  @override
  String get progWhenPickDates => 'Choisir des dates';

  @override
  String progShowPrograms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Afficher $count programmes',
      one: 'Afficher 1 programme',
      zero: 'Aucun programme',
    );
    return '$_temp0';
  }

  @override
  String get progShowResults => 'Afficher les programmes';

  @override
  String progCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count programmes',
      one: '1 programme',
    );
    return '$_temp0';
  }

  @override
  String get progSearchPrompt => 'Recherchez par nom, lieu ou centre.';

  @override
  String get progSearchEmptyBody =>
      'Essayez un lieu, un centre ou un type comme retraite.';

  @override
  String get progFiltersTitle => 'Filtres';

  @override
  String progFiltersOn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filtres, $count actifs',
      one: 'Filtres, 1 actif',
    );
    return '$_temp0';
  }

  @override
  String get progClearAll => 'Tout effacer';

  @override
  String get progFilterType => 'Type';

  @override
  String get progFilterCentre => 'Centre';

  @override
  String get progFilterCost => 'Prix';

  @override
  String get progCostAny => 'Tous';

  @override
  String get progCostPaid => 'Payant';

  @override
  String get progFilterDates => 'Dates';

  @override
  String get progAnyDates => 'Toutes les dates';

  @override
  String get progClearDates => 'Effacer les dates';

  @override
  String get progFilterCanJoin => 'Seulement ceux que je peux rejoindre';

  @override
  String get progFilterCanJoinNote =>
      'Exclut ceux qui sont fermés ou réservés à d’autres groupes';

  @override
  String get progAllTitle => 'Tous les programmes';

  @override
  String get progOnlineTitle => 'Programmes en ligne';

  @override
  String get progListEmptyTitle => 'Aucun résultat';

  @override
  String get progListEmptyBody => 'Essayez moins de filtres ou un autre type.';

  @override
  String get progClearFilters => 'Effacer les filtres';

  @override
  String get progShowMore => 'Afficher plus';

  @override
  String get progFactWhen => 'Quand';

  @override
  String get progFactWhere => 'Où';

  @override
  String get progFactWho => 'Pour qui';

  @override
  String get progFactPlaces => 'Places';

  @override
  String get progWhoEveryone => 'Tout le monde';

  @override
  String get progWhoMembers => 'Membres et étudiants';

  @override
  String get progWhoStudents => 'Étudiants uniquement';

  @override
  String progPlacesOf(int left, int total) {
    return '$left sur $total restantes';
  }

  @override
  String get progPlacesNoLimit => 'Sans limite';

  @override
  String get progDatesToCome => 'Dates à venir';

  @override
  String get progWhatsIncluded => 'Ce qui est inclus';

  @override
  String get progStayTitle => 'Votre hébergement';

  @override
  String progPerPerson(String price) {
    return '$price par personne';
  }

  @override
  String progBedsPerRoom(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lits par chambre',
      one: '1 lit par chambre',
    );
    return '$_temp0';
  }

  @override
  String get progSoldOut => 'Complet';

  @override
  String get progCostsTitle => 'Ce que ça coûte';

  @override
  String get progFrom => 'Dès';

  @override
  String get progPrice => 'Prix';

  @override
  String get progRegister => 'S’inscrire';

  @override
  String get progRegisteredView => 'Inscrit — voir';

  @override
  String get progRegistrationClosed => 'Inscriptions closes';

  @override
  String get progStudentsOnlyButton => 'Pour les étudiants';

  @override
  String get progNotEligibleStudents =>
      'Ce programme est réservé aux étudiants. Renseignez-vous auprès de votre centre sur le parcours étudiant.';

  @override
  String get progMembersOnlyTitle => 'Pour les membres';

  @override
  String get progMembersOnlyBody =>
      'Connectez-vous avec votre adhésion JCF pour voir ce programme et vous inscrire.';

  @override
  String get progLoadError => 'Impossible de charger ce programme.';

  @override
  String get progOnlineNote =>
      'En ligne. Le lien pour rejoindre apparaît ici une fois votre place confirmée.';

  @override
  String get progJoinOnline => 'Rejoindre en ligne';

  @override
  String wizStepOf(int step, int total) {
    return 'Étape $step sur $total';
  }

  @override
  String wizStepSemantics(int step, int total, String title) {
    return 'Étape $step sur $total : $title';
  }

  @override
  String get wizStepDetails => 'Vos informations';

  @override
  String get wizStepPeople => 'Qui participe ?';

  @override
  String get wizStepStay => 'Où logerez-vous ?';

  @override
  String get wizStepReview => 'Vérifier et payer';

  @override
  String get wizStepReviewFree => 'Vérifier et s’inscrire';

  @override
  String get wizShortDetails => 'Infos';

  @override
  String get wizShortPeople => 'Personnes';

  @override
  String get wizShortStay => 'Séjour';

  @override
  String get wizShortReview => 'Vérification';

  @override
  String get wizContinue => 'Continuer';

  @override
  String get wizChooseRooms => 'Choisir les chambres';

  @override
  String get wizReviewButton => 'Vérifier';

  @override
  String get wizContinueToPayment => 'Continuer vers le paiement';

  @override
  String get wizRegisterFree => 'S’inscrire';

  @override
  String get wizFromRecord => 'Depuis votre dossier JCF';

  @override
  String wizOptionalLabel(String label) {
    return '$label (facultatif)';
  }

  @override
  String get wizYes => 'Oui';

  @override
  String get wizNo => 'Non';

  @override
  String get wizErrorRequired => 'Veuillez répondre à cette question.';

  @override
  String get wizErrorEmail => 'Saisissez une adresse e-mail valide.';

  @override
  String get wizErrorPhone => 'Saisissez un numéro de téléphone valide.';

  @override
  String get wizErrorNumber => 'Saisissez un nombre.';

  @override
  String get wizErrorChoice => 'Choisissez l’une des options.';

  @override
  String get wizFixErrors => 'Certaines réponses sont à revoir.';

  @override
  String get wizNoQuestions =>
      'Ce programme n’a pas de questions supplémentaires.';

  @override
  String get wizJustMe => 'Seulement moi';

  @override
  String get wizMeAndOthers => 'Moi et d’autres personnes';

  @override
  String get wizMeAndOthersHint =>
      'Famille ou amis. Vous payez pour tout le monde.';

  @override
  String wizPlacesLeft(int count) {
    return 'Places restantes : $count.';
  }

  @override
  String get wizHeldNote =>
      'Vos places sont réservées pendant 24 heures dès que vous passez au paiement.';

  @override
  String get wizGroupIntro =>
      'Ajoutez les informations de chaque personne. Vous gardez les cartes QR de tous dans l’application.';

  @override
  String wizMaxPeople(int count) {
    return 'Jusqu’à $count personnes par inscription.';
  }

  @override
  String get wizAddPerson => 'Ajouter une personne';

  @override
  String get wizYou => 'Vous';

  @override
  String wizPersonN(int number) {
    return 'Personne $number';
  }

  @override
  String get wizNeedsDetails => 'Informations manquantes';

  @override
  String get wizComplete => 'Complet';

  @override
  String wizEditPerson(String name) {
    return 'Modifier $name';
  }

  @override
  String wizRemovePerson(String name) {
    return 'Retirer $name';
  }

  @override
  String wizPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personnes',
      one: '1 personne',
    );
    return '$_temp0';
  }

  @override
  String get wizOptionsTitle => 'Options';

  @override
  String get wizIncludedForEveryone => 'Inclus pour tous';

  @override
  String get wizOptionsHint => 'Choisissez les options pour chaque personne.';

  @override
  String wizPerPersonPrice(String amount) {
    return '+ $amount par personne';
  }

  @override
  String wizFlatPrice(String amount) {
    return '+ $amount';
  }

  @override
  String wizOptionFor(String option, String name) {
    return '$option pour $name';
  }

  @override
  String get wizMissingNames =>
      'Ajoutez un nom pour chaque personne du groupe.';

  @override
  String get wizSamePrice =>
      'Tout le monde paie le même prix, sauf indication contraire du programme.';

  @override
  String get wizAgeAdult => 'Adulte';

  @override
  String get wizAgeTeen => '13–17 ans';

  @override
  String get wizAgeChild => 'Moins de 13 ans';

  @override
  String get wizSheetAdd => 'Ajouter une personne';

  @override
  String get wizFullName => 'Nom complet';

  @override
  String get wizAgeGroup => 'Tranche d’âge';

  @override
  String get wizRelationship => 'Lien avec vous';

  @override
  String get wizRelationshipHint => 'Par exemple fille ou ami';

  @override
  String get wizPhoneOptional => 'Téléphone (facultatif)';

  @override
  String get wizEmailOptional => 'E-mail (facultatif)';

  @override
  String get wizSameAnswers => 'Mêmes réponses que moi';

  @override
  String get wizSavePerson => 'Enregistrer la personne';

  @override
  String get wizEnterName => 'Saisissez un nom.';

  @override
  String wizRoomsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chambres',
      one: '1 chambre',
    );
    return '$_temp0';
  }

  @override
  String wizRoomsForGroup(String people, String rooms) {
    return '$people → $rooms';
  }

  @override
  String wizRoomsForGroupSemantics(String people, String rooms) {
    return '$people : $rooms nécessaires';
  }

  @override
  String wizRoomsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chambres restantes',
      one: '1 chambre restante',
    );
    return '$_temp0';
  }

  @override
  String get wizAvailable => 'Disponible';

  @override
  String get wizFullyBooked => 'Complet';

  @override
  String get wizNotEnoughRooms => 'Pas assez de chambres pour votre groupe';

  @override
  String get wizPlacementNote =>
      'Les chambres sont comptées pour votre groupe. L’équipe attribue les chambres à l’arrivée, ensemble si possible.';

  @override
  String get wizJoinWaitlist => 'Me prévenir si une chambre se libère';

  @override
  String get wizLeaveWaitlist => 'Quitter la liste d’attente';

  @override
  String get wizOnWaitlist =>
      'Vous êtes sur la liste d’attente. Nous vous préviendrons si une chambre se libère.';

  @override
  String get wizWaitlistNote =>
      'Des chambres se libèrent quand quelqu’un annule ou qu’un paiement n’est pas fait sous 24 heures.';

  @override
  String get wizWaitlistFailed =>
      'Impossible de mettre à jour la liste d’attente. Réessayez.';

  @override
  String get wizChooseRoom => 'Choisissez votre hébergement pour continuer.';

  @override
  String get wizAllSoldOut =>
      'Tous les types de chambre sont complets. Inscrivez-vous sur une liste d’attente : nous vous préviendrons.';

  @override
  String get wizTotal => 'Total';

  @override
  String get wizTotalTapForDetails => 'Total · touchez pour le détail';

  @override
  String get wizShowBreakdown => 'Afficher le détail des coûts';

  @override
  String get wizCostSummary => 'Récapitulatif des coûts';

  @override
  String get wizLive => 'En direct';

  @override
  String wizUnitTimes(String unit, String count) {
    return '$unit × $count';
  }

  @override
  String wizRoomLineMeta(String unit, String people, String rooms) {
    return '$unit × $people · $rooms';
  }

  @override
  String get wizOncePerRegistration => 'Une fois par inscription';

  @override
  String wizCalculatedNote(String currency) {
    return 'Calculé par JCF selon vos choix. Payé en $currency.';
  }

  @override
  String get wizDone => 'Terminé';

  @override
  String get wizQuoteError =>
      'Impossible de mettre à jour le total. Il est vérifié avant le paiement.';

  @override
  String get wizCalculating => 'Calcul…';

  @override
  String get wizReviewProgramme => 'Programme';

  @override
  String get wizReviewStay => 'Chambre et options';

  @override
  String get wizEdit => 'Modifier';

  @override
  String wizEditSection(String section) {
    return 'Modifier : $section';
  }

  @override
  String get wizNoRoom => 'Sans hébergement';

  @override
  String get wizNoOptions => 'Aucune option';

  @override
  String wizAnswersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count réponses',
      one: '1 réponse',
      zero: 'Aucune réponse',
    );
    return '$_temp0';
  }

  @override
  String get wizAgreeGuidelines => 'J’accepte les règles du programme';

  @override
  String get wizAgreePolicy => 'J’accepte la politique d’annulation';

  @override
  String get wizReadGuidelines => 'Lire les règles';

  @override
  String get wizReadPolicy => 'Lire la politique d’annulation';

  @override
  String get wizGuidelinesTitle => 'Règles du programme';

  @override
  String get wizPolicyTitle => 'Politique d’annulation';

  @override
  String wizPolicyDefaultUntil(String date) {
    return 'Vous pouvez annuler dans l’application jusqu’au $date. Ensuite, contactez votre centre pour modifier ou annuler. Les remboursements passent par votre centre.';
  }

  @override
  String get wizPolicyDefault =>
      'Après le paiement, contactez votre centre pour modifier ou annuler. Les remboursements passent par votre centre.';

  @override
  String get wizConsentRequired => 'Cochez les deux cases pour continuer.';

  @override
  String get wizClosedError => 'Les inscriptions à ce programme sont closes.';

  @override
  String get wizNotOpenError => 'Les inscriptions ne sont pas encore ouvertes.';

  @override
  String get wizOptionsError =>
      'Une option choisie n’est plus proposée. Vérifiez les options.';

  @override
  String get wizGenericError =>
      'Inscription impossible. Vérifiez votre connexion et réessayez.';

  @override
  String get wizBackToProgramme => 'Retour au programme';

  @override
  String get progScheduleTitle => 'Programme détaillé';

  @override
  String get progScheduleSeeAll => 'Voir le programme complet';

  @override
  String get progScheduleEmpty => 'Le programme détaillé sera bientôt publié.';

  @override
  String get progScheduleError =>
      'Impossible de charger le programme détaillé.';

  @override
  String progScheduleWith(String name) {
    return 'Avec $name';
  }

  @override
  String progScheduleTimeRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get payMethodTitle => 'Comment souhaitez-vous payer ?';

  @override
  String get payAmountDue => 'Montant à payer';

  @override
  String get payMobileMoney => 'Mobile money';

  @override
  String get payMobileMoneyNetworks =>
      'MTN MoMo, Telecel Cash, AirtelTigo Money';

  @override
  String get payCard => 'Carte';

  @override
  String get payCardBrands => 'Visa, Mastercard, Verve';

  @override
  String get paySecuredByPaystack =>
      'Paiement sécurisé par Paystack. JCF ne voit jamais votre carte ni votre code PIN.';

  @override
  String get payContinueToCheckout => 'Continuer vers le paiement sécurisé';

  @override
  String get payStartFailed =>
      'Impossible d’ouvrir la page de paiement. Vérifiez votre connexion et réessayez.';

  @override
  String get payCheckoutTitle => 'Paiement sécurisé';

  @override
  String get payCheckoutClose => 'Fermer le paiement';

  @override
  String get payCheckoutLoading => 'Chargement de la page de paiement';

  @override
  String get payClose => 'Fermer';

  @override
  String get payProcessingTitle => 'Confirmation de votre paiement';

  @override
  String get payStepApprovedPhone => 'Approuvé sur votre téléphone';

  @override
  String get payStepSubmitted => 'Paiement envoyé';

  @override
  String get payStepChecking => 'Vérification auprès de Paystack';

  @override
  String payStepReservingPlaces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Réservation de vos $count places',
      one: 'Réservation de votre place',
    );
    return '$_temp0';
  }

  @override
  String payStepReservingRooms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Réservation de vos $count chambres',
      one: 'Réservation de votre chambre',
    );
    return '$_temp0';
  }

  @override
  String payStepDoneLabel(String step) {
    return '$step, terminé';
  }

  @override
  String payStepActiveLabel(String step) {
    return '$step, en cours';
  }

  @override
  String payStepWaitingLabel(String step) {
    return '$step, en attente';
  }

  @override
  String get paySafeToClose =>
      'Vous pouvez fermer l’application. Nous confirmerons votre paiement et vous préviendrons.';

  @override
  String get payPendingTitle => 'Votre paiement n’est pas encore confirmé';

  @override
  String get payPendingBody =>
      'Si vous l’avez terminé sur Paystack, rien n’est perdu. Nous le confirmerons automatiquement et vous préviendrons.';

  @override
  String get payCheckAgain => 'Vérifier à nouveau';

  @override
  String get payDone => 'Terminé';

  @override
  String get payReference => 'Référence';

  @override
  String get payAmount => 'Montant';

  @override
  String get paySuccessTitle => 'Paiement reçu';

  @override
  String paySuccessBody(String amount) {
    return 'Nous avons bien reçu $amount. Merci.';
  }

  @override
  String get payReceiptNumber => 'Numéro de reçu';

  @override
  String get payPaystackReference => 'Réf. Paystack';

  @override
  String get payViewReceipt => 'Voir le reçu';

  @override
  String get payFailedTitle => 'Le paiement n’a pas abouti';

  @override
  String get payFailedCard =>
      'Paystack indique que le paiement par carte a été refusé.';

  @override
  String get payFailedMobileMoney =>
      'Paystack indique que la demande mobile money a été refusée ou a expiré.';

  @override
  String get payFailedGeneric => 'Paystack n’a pas pu effectuer le paiement.';

  @override
  String payGatewaySaid(String message) {
    return 'Paystack indique : $message';
  }

  @override
  String get payNoMoneyTaken => 'Aucun montant n’a été prélevé.';

  @override
  String get payMaybeReversed =>
      'Si de l’argent a quitté votre compte ou votre portefeuille, il est normalement restitué sous 24 heures.';

  @override
  String get payTryAgain => 'Réessayer';

  @override
  String get payUseAnotherMethod => 'Utiliser un autre moyen';

  @override
  String get payNotCompletedTitle => 'Paiement non terminé';

  @override
  String get payNotCompletedBody =>
      'Vous avez fermé la page de paiement avant la fin. Rien n’a été confirmé.';

  @override
  String get payExpiredTitle => 'Le délai de paiement est dépassé';

  @override
  String get payPaidIssueTitle => 'Paiement reçu, mais plus de place';

  @override
  String regYoureRegistered(String program) {
    return 'Vous êtes inscrit à $program';
  }

  @override
  String get regBeforeYouGo => 'Avant de partir';

  @override
  String get regAddToCalendar => 'Ajouter au calendrier';

  @override
  String get regCalendarFailed => 'Impossible d’ouvrir votre calendrier.';

  @override
  String get regRegistrationDetails => 'Détails de l’inscription';

  @override
  String get regNotConfirmedYet =>
      'Cette inscription n’est pas encore confirmée.';

  @override
  String get eventsCategoryCentre => 'Centre';

  @override
  String get eventsCategoryOnline => 'En ligne';

  @override
  String get eventsCategoryProgramme => 'Programme';

  @override
  String get eventsCategorySpecialDay => 'Jour particulier';

  @override
  String get eventsCategoryCentreLong => 'Rencontre au centre';

  @override
  String get eventsCategoryOnlineLong => 'Séance en ligne';

  @override
  String get eventsLegendLabel => 'Légende des couleurs';

  @override
  String eventsDayCentre(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rencontres au centre',
      one: '1 rencontre au centre',
    );
    return '$_temp0';
  }

  @override
  String eventsDayOnline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séances en ligne',
      one: '1 séance en ligne',
    );
    return '$_temp0';
  }

  @override
  String eventsDayProgramme(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count programmes',
      one: '1 programme',
    );
    return '$_temp0';
  }

  @override
  String eventsDaySpecial(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours particuliers',
      one: '1 jour particulier',
    );
    return '$_temp0';
  }

  @override
  String eventsDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count événements',
      one: '1 événement',
    );
    return '$_temp0';
  }

  @override
  String get eventsDayNothing => 'Rien de prévu';

  @override
  String get eventsChipMyCentre => 'Mon centre';

  @override
  String get eventsChipProgrammes => 'Programmes';

  @override
  String get eventsChipSpecialDays => 'Jours particuliers';

  @override
  String get eventsNoCentreTitle => 'Aucun centre associé';

  @override
  String get eventsNoCentreBody =>
      'Votre compte n’est pas encore associé à un centre. Votre centre peut vous ajouter ; en attendant, parcourez tous les événements.';

  @override
  String eventsRecurringWeekly(String weekday) {
    return 'Chaque $weekday';
  }

  @override
  String eventsRecurringWeeklyAt(String weekday, String time) {
    return 'Chaque $weekday · $time';
  }

  @override
  String eventsRecurringYearly(String date) {
    return 'Chaque année le $date';
  }

  @override
  String eventsRecurringUntil(String rule, String date) {
    return '$rule, jusqu’au $date';
  }

  @override
  String get eventsSeeSpecialDays => 'Voir tous les jours particuliers';

  @override
  String get eventDetailDirections => 'Itinéraire';

  @override
  String get eventDetailMap => 'Carte';

  @override
  String get eventDetailAlsoOnline => 'aussi diffusé en ligne';

  @override
  String get eventDetailJoinOnline => 'Rejoindre en ligne';

  @override
  String get eventDetailJoinReady => 'Lien de participation disponible';

  @override
  String get eventDetailJoinRegister => 'Inscrivez-vous pour obtenir le lien';

  @override
  String get eventDetailJoinSignIn => 'Connectez-vous pour obtenir le lien';

  @override
  String get eventDetailJoinLater => 'Le lien apparaîtra ici avant le début';

  @override
  String get eventDetailLeader => 'Responsable';

  @override
  String eventDetailMoreAtCentre(String centre) {
    return 'Autres événements à $centre';
  }

  @override
  String get eventDetailRemindMe => 'Me le rappeler';

  @override
  String get eventDetailReminderOn => 'Rappel activé';

  @override
  String get eventDetailNotFound => 'Cet événement n’est pas disponible';

  @override
  String get eventAddToCalendar => 'Ajouter au calendrier';

  @override
  String get eventReminderTitle => 'Me le rappeler';

  @override
  String get eventReminderAtStart => 'Au début';

  @override
  String get eventReminder15 => '15 minutes avant';

  @override
  String get eventReminder1h => '1 heure avant';

  @override
  String get eventReminder1d => '1 jour avant';

  @override
  String eventReminderOnTheDay(String time) {
    return 'Le jour même à $time';
  }

  @override
  String eventReminderDayBefore(String time) {
    return 'La veille à $time';
  }

  @override
  String get eventReminderNote =>
      'Envoyé en notification sur ce téléphone. Vous pouvez en choisir plusieurs.';

  @override
  String get eventReminderSave => 'Enregistrer les rappels';

  @override
  String get eventReminderTurnOff => 'Désactiver les rappels de cet événement';

  @override
  String get eventReminderPast => 'Déjà passé';

  @override
  String eventReminderSavedSnack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rappels enregistrés',
      one: 'Rappel enregistré',
    );
    return '$_temp0';
  }

  @override
  String get eventReminderOffSnack => 'Rappels désactivés';

  @override
  String get eventReminderFull =>
      'Ce téléphone a atteint le nombre maximal de rappels. Désactivez-en d’abord quelques-uns.';

  @override
  String get eventReminderNeedsPermission =>
      'Les rappels sont enregistrés, mais les notifications de JCF sont désactivées.';

  @override
  String get eventReminderOpenSettings => 'Ouvrir les réglages';

  @override
  String get eventReminderChannel => 'Rappels d’événements';

  @override
  String get eventReminderBodyNow => 'Ça commence maintenant';

  @override
  String get eventReminderBody15 => 'Commence dans 15 minutes';

  @override
  String get eventReminderBody1h => 'Commence dans 1 heure';

  @override
  String eventReminderBodyTomorrowAt(String time) {
    return 'Demain à $time';
  }

  @override
  String get eventReminderBodyToday => 'Aujourd’hui';

  @override
  String get eventReminderBodyTomorrow => 'Demain';

  @override
  String get eventCalendarTitle => 'Ajouter à votre calendrier';

  @override
  String get eventCalendarAlert => 'Alerte';

  @override
  String get eventCalendarAlertNone => 'Aucune';

  @override
  String get eventCalendarNote =>
      'Votre téléphone demande l’accès au calendrier la première fois. L’itinéraire et le lien de l’événement sont ajoutés aux notes.';

  @override
  String eventCalendarNotesDirections(String url) {
    return 'Itinéraire : $url';
  }

  @override
  String eventCalendarNotesJoin(String url) {
    return 'Rejoindre en ligne : $url';
  }

  @override
  String centreEventsLeader(String name) {
    return 'Responsable : $name';
  }

  @override
  String get centreEventsEveryWeek => 'Chaque semaine';

  @override
  String get centreEventsComingUp => 'À venir';

  @override
  String get centreEventsOpenToAll => 'Ouvert à tous';

  @override
  String get centreEventsEmpty =>
      'Aucun événement dans ce centre pour l’instant';

  @override
  String get centreEventsEmptyBody =>
      'Dès que le centre prévoit quelque chose, cela apparaît ici.';

  @override
  String get specialDaysTitle => 'Jours particuliers';

  @override
  String specialDaysNextIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Prochain · dans $days jours',
      one: 'Prochain · demain',
      zero: 'Prochain · aujourd’hui',
    );
    return '$_temp0';
  }

  @override
  String get specialDaysFooter =>
      'Les jours particuliers sont fixés par la fondation et figurent dans le calendrier de chacun.';

  @override
  String get specialDaysEmpty => 'Aucun jour particulier à venir';

  @override
  String get specialDaysEmptyBody =>
      'La fondation ajoute ici les célébrations au fil de l’année.';

  @override
  String get specialDaysReminderOnSnack =>
      'Nous vous le rappellerons le jour même.';

  @override
  String get liveQuickAction => 'Direct et rediffusions';

  @override
  String get liveHubTitle => 'Direct';

  @override
  String get liveUpNext => 'À venir';

  @override
  String get liveRecentReplays => 'Rediffusions récentes';

  @override
  String get liveLibraryLink => 'Bibliothèque';

  @override
  String liveStartedAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'a commencé il y a $count min',
      one: 'a commencé il y a 1 min',
      zero: 'vient de commencer',
    );
    return '$_temp0';
  }

  @override
  String get liveNothingOnNow => 'Rien en direct pour le moment';

  @override
  String get liveNothingOnBody =>
      'Les prochains directs sont ci-dessous. Activez un rappel pour n’en manquer aucun.';

  @override
  String get liveNoUpcoming => 'Aucun direct prévu pour l’instant.';

  @override
  String get liveNoReplays =>
      'Les rediffusions apparaissent ici après un direct.';

  @override
  String get liveLoadError =>
      'Chargement impossible. Vérifiez votre connexion et réessayez.';

  @override
  String get liveUpcomingTitle => 'Prochains directs';

  @override
  String get liveFilterAll => 'Tout';

  @override
  String get liveToday => 'Aujourd’hui';

  @override
  String liveDayToday(String date) {
    return 'Aujourd’hui · $date';
  }

  @override
  String liveDayTomorrow(String date) {
    return 'Demain · $date';
  }

  @override
  String get liveAccessEveryone => 'Tout le monde';

  @override
  String get liveAccessMembers => 'Membres';

  @override
  String get liveAccessStudents => 'Étudiants';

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
  String get liveReminderTitle => 'Nous vous le rappellerons';

  @override
  String liveReminderBody(String title, String when, String times) {
    return '$title commence $when. Vous recevrez une notification à $times.';
  }

  @override
  String liveReminderStarts(String title, String when) {
    return '$title commence $when.';
  }

  @override
  String liveReminderWhenToday(String time) {
    return 'aujourd’hui à $time';
  }

  @override
  String liveReminderWhenTomorrow(String time) {
    return 'demain à $time';
  }

  @override
  String liveReminderWhenOn(String date, String time) {
    return 'le $date à $time';
  }

  @override
  String get liveReminderAtStart => 'Au début';

  @override
  String get liveReminder15 => '15 min avant';

  @override
  String get liveReminder1h => '1 heure avant';

  @override
  String get liveReminderAddToCalendar => 'Ajouter aussi à mon calendrier';

  @override
  String get liveReminderTurnOff => 'Désactiver ce rappel';

  @override
  String get liveChatHost => 'Hôte';

  @override
  String liveChatSlowModeBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mode lent activé : un message toutes les $count secondes.',
      one: 'Mode lent activé : un message par seconde.',
    );
    return '$_temp0';
  }

  @override
  String liveChatSendIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Envoyer dans $count secondes',
      one: 'Envoyer dans 1 seconde',
    );
    return '$_temp0';
  }

  @override
  String get liveChatCopy => 'Copier le texte';

  @override
  String get liveChatCopied => 'Message copié';

  @override
  String liveChatHideFrom(String name) {
    return 'Masquer les messages de $name';
  }

  @override
  String get liveGiveSheetLabel => 'Donner pendant la séance';

  @override
  String liveGiveDuring(String title) {
    return 'Don pendant $title';
  }

  @override
  String get liveGiveGeneral => 'Soutenir l’œuvre de la JCF';

  @override
  String liveGiveRaised(String raised, String goal) {
    return '$raised collectés sur $goal';
  }

  @override
  String liveGiveSessionGifts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dons pendant cette séance',
      one: '1 don pendant cette séance',
    );
    return '$_temp0';
  }

  @override
  String get liveGiveOther => 'Autre';

  @override
  String liveGiveOtherLabel(String currency) {
    return 'Montant en $currency';
  }

  @override
  String liveGiveAmountError(String min, String max) {
    return 'Saisissez un montant entre $min et $max.';
  }

  @override
  String get liveGiveEmail => 'E-mail pour votre reçu';

  @override
  String get liveGiveEmailError => 'Saisissez une adresse e-mail valide.';

  @override
  String get liveGiveAnonymous => 'Donner anonymement';

  @override
  String get liveGiveChooseAmount => 'Choisissez un montant';

  @override
  String liveGiveButton(String amount) {
    return 'Donner $amount';
  }

  @override
  String get liveGiveSecure =>
      'Paiement sécurisé avec Paystack. Le direct continue.';

  @override
  String get liveGiveStepRecording => 'Enregistrement de votre don';

  @override
  String get liveGiveClosed =>
      'Les dons sont fermés pour ce direct. Rien n’a été débité.';

  @override
  String get liveGiveBackToStream => 'Retour au direct';

  @override
  String liveGiveTo(String cause) {
    return 'Donner pour $cause';
  }

  @override
  String get liveSessionEnded => 'Séance terminée';

  @override
  String get liveThanksForJoining => 'Merci de vous être joint à nous';

  @override
  String get liveStatWatched => 'Regardé';

  @override
  String get liveStatJoined => 'En direct';

  @override
  String get liveStatGiven => 'Donnés';

  @override
  String get liveReplayPreparing => 'La rediffusion est en préparation';

  @override
  String get liveReplayPreparingBody =>
      'Généralement prête en moins d’une heure';

  @override
  String get liveCheckAgain => 'Vérifier à nouveau';

  @override
  String get liveNoReplayYet => 'Pas encore de rediffusion';

  @override
  String get liveNoReplayYetBody =>
      'Si une rediffusion est publiée, elle apparaîtra dans la bibliothèque.';

  @override
  String get liveReplayLibrary => 'Bibliothèque des rediffusions';

  @override
  String get liveNextLive => 'Prochain direct';

  @override
  String get liveOpensBySelf =>
      'Le direct s’ouvre ici tout seul, inutile d’actualiser.';

  @override
  String get liveWhileYouWait => 'En attendant';

  @override
  String get liveTipHeadphones => 'Un casque vous aide à bien entendre';

  @override
  String get liveTipQuiet => 'Trouvez un endroit calme pour vous asseoir';

  @override
  String get liveTipChat => 'La discussion est déjà ouverte, dites bonjour';

  @override
  String get liveOpenChat => 'Ouvrir la discussion';

  @override
  String get liveReplaysTitle => 'Rediffusions';

  @override
  String get liveLoadMore => 'Afficher plus';

  @override
  String get liveLocked => 'Verrouillé';

  @override
  String get liveWatched => 'Regardé';

  @override
  String get liveResumeReplay => 'Reprendre la rediffusion';

  @override
  String get livePlayReplay => 'Lire la rediffusion';

  @override
  String liveStoppedAt(String time) {
    return 'Arrêté à $time';
  }

  @override
  String get liveReplayNotReady => 'Cette rediffusion n’est pas encore prête.';

  @override
  String get liveOpenStream => 'Ouvrir le direct';

  @override
  String get liveAboutSession => 'À propos de cette séance';

  @override
  String get liveChatReplayToggle => 'Afficher la discussion en direct';

  @override
  String get liveTabChatReplay => 'Discussion';

  @override
  String get liveTabNotes => 'Notes';

  @override
  String get liveNoChapters => 'Cette rediffusion n’a pas de chapitres.';

  @override
  String get liveNoNotes => 'Pas de notes pour cette séance.';

  @override
  String get livePrevChapter => 'Chapitre précédent';

  @override
  String get liveNextChapter => 'Chapitre suivant';

  @override
  String get liveChatReplayOff => 'La discussion est masquée.';

  @override
  String get liveChatReplayEmpty =>
      'Les messages du direct apparaissent ici au fil de la rediffusion.';

  @override
  String get liveRestrictedStudentsBody =>
      'Elle fait partie du parcours étudiant et n’est ouverte qu’aux étudiants inscrits. Sa rediffusion aussi.';

  @override
  String get liveRestrictedMembersBody =>
      'Elle est ouverte aux membres et étudiants de la JCF. Sa rediffusion aussi.';

  @override
  String get liveRestrictedSignInNote =>
      'Déjà membre ou étudiant ? Connectez-vous et elle s’ouvrira pour vous.';

  @override
  String get liveRestrictedOpenNow => 'Ouvert pour vous maintenant';

  @override
  String liveRestrictedOpenNowBody(String title) {
    return '$title est en direct et ouvert pour vous.';
  }

  @override
  String liveRestrictedWatch(String title) {
    return 'Regarder $title';
  }

  @override
  String get liveRestrictedAboutPath => 'À propos du parcours étudiant';

  @override
  String get liveBackToLive => 'Retour au direct';

  @override
  String get qaSessionsTitle => 'Sessions en ligne';

  @override
  String get qaSessionsHubSubtitle =>
      'Questions-réponses, réunions des membres et cercles d’étude';

  @override
  String get qaOpenSessionPage => 'Questions, réponse et présence';

  @override
  String get qaUpcoming => 'À venir';

  @override
  String get qaPast => 'Passées';

  @override
  String get qaFilterAll => 'Toutes';

  @override
  String get qaFilterQa => 'Questions-réponses';

  @override
  String get qaFilterMeetings => 'Réunions';

  @override
  String get qaFilterStudyCircles => 'Cercles d’étude';

  @override
  String get qaTypeQa => 'Questions-réponses en ligne';

  @override
  String get qaTypeMeeting => 'Réunion';

  @override
  String get qaTypeStudyCircle => 'Cercle d’étude';

  @override
  String get qaAudienceEveryone => 'Tout le monde';

  @override
  String get qaAudienceMembers => 'Membres';

  @override
  String get qaAudienceStudents => 'Étudiants';

  @override
  String get qaCancelled => 'Annulée';

  @override
  String get qaLoadError =>
      'Impossible de charger ce contenu. Vérifiez votre connexion et réessayez.';

  @override
  String get qaNoUpcoming => 'Aucune session en ligne à venir';

  @override
  String get qaNoPast => 'Aucune session passée pour l’instant';

  @override
  String get qaQuestionsOpenNow => 'Questions ouvertes';

  @override
  String get qaInTheApp => 'dans l’application';

  @override
  String qaQuestionsSoFar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions pour l’instant',
      one: '1 question pour l’instant',
    );
    return '$_temp0';
  }

  @override
  String get qaAskAQuestion => 'Poser une question';

  @override
  String get qaRsvpGoingBadge => 'J’y serai';

  @override
  String get qaRsvpMaybeBadge => 'Peut-être';

  @override
  String get qaRsvpNotGoingBadge => 'Indisponible';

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
  String get qaSessionTitle => 'Session';

  @override
  String get qaSessionNotFound => 'Cette session n’est pas disponible';

  @override
  String get qaWhereInApp =>
      'JCF Live, dans l’application · aucune autre application nécessaire';

  @override
  String qaWhereOutside(String platform) {
    return 'Sur $platform, en dehors de l’application';
  }

  @override
  String get qaWhereOutsideGeneric => 'En ligne, en dehors de l’application';

  @override
  String qaHostedBy(String name) {
    return 'Animée par $name';
  }

  @override
  String qaHostedByRole(String name, String role) {
    return 'Animée par $name · $role';
  }

  @override
  String get qaJoinNow => 'Rejoindre';

  @override
  String get qaIllAttend => 'J’y participerai';

  @override
  String get qaSignInToTakePart =>
      'Connectez-vous pour répondre et poser des questions';

  @override
  String get qaCalendarFailed => 'Impossible d’ouvrir votre calendrier';

  @override
  String get qaWatchRecording => 'Voir l’enregistrement';

  @override
  String get qaJoinOpenNow => 'Vous pouvez rejoindre la session maintenant.';

  @override
  String qaJoinOpensAt(String time) {
    return 'L’accès ouvre à $time, 15 minutes avant le début.';
  }

  @override
  String get qaRemindersTitle => 'Rappels';

  @override
  String get qaRemindersOn => 'Activés pour cette session';

  @override
  String get qaRemindersOff => 'Désactivés';

  @override
  String get qaAddToCalendar => 'Ajouter à mon calendrier';

  @override
  String get qaQuestionsAreOpen => 'Les questions sont ouvertes';

  @override
  String get qaQuestionsClosed => 'Questions';

  @override
  String qaAskedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count posées',
      one: '1 posée',
    );
    return '$_temp0';
  }

  @override
  String qaMostUpvoted(String question) {
    return 'La plus soutenue : « $question »';
  }

  @override
  String get qaSeeQuestions => 'Voir les questions et voter';

  @override
  String get qaDidYouAttend => 'Avez-vous participé ?';

  @override
  String get qaDidYouAttendBody =>
      'Dites-le-nous pour que cela compte dans votre participation.';

  @override
  String get qaConfirmAttendance => 'Répondre';

  @override
  String get qaRsvpTitle => 'Serez-vous présent ?';

  @override
  String get qaRsvpYes => 'Oui, j’y serai';

  @override
  String get qaRsvpMaybe => 'Peut-être';

  @override
  String get qaRsvpNo => 'Je ne pourrai pas';

  @override
  String get qaRsvpRemind => 'Me le rappeler 15 minutes avant';

  @override
  String get qaRsvpCalendar => 'Ajouter à mon calendrier';

  @override
  String get qaRsvpNote =>
      'Cela aide les organisateurs à s’organiser. Aucune place n’est réservée et vous pouvez changer votre réponse à tout moment.';

  @override
  String get qaSave => 'Enregistrer';

  @override
  String get qaRsvpSaved => 'Votre réponse est enregistrée';

  @override
  String get qaAskTitle => 'Poser une question';

  @override
  String get qaEditTitle => 'Modifier votre question';

  @override
  String get qaClose => 'Fermer';

  @override
  String get qaSignInToAsk => 'Connectez-vous pour poser une question';

  @override
  String get qaYourQuestion => 'Votre question';

  @override
  String get qaYourQuestionHint => 'Que souhaitez-vous demander ?';

  @override
  String qaCharacterCount(int count, int max) {
    return '$count / $max';
  }

  @override
  String get qaTopic => 'Thème';

  @override
  String get qaTopicMeditation => 'Méditation';

  @override
  String get qaTopicDailyLife => 'Vie quotidienne';

  @override
  String get qaTopicPath => 'Le chemin';

  @override
  String get qaTopicOther => 'Autre';

  @override
  String get qaAskAnonymously => 'Poser anonymement';

  @override
  String get qaAskAnonymouslyBody =>
      'Les autres ne verront pas votre nom. Les organisateurs, si.';

  @override
  String get qaReviewNote =>
      'L’équipe relit les questions avant leur publication. Les questions très proches peuvent être regroupées pour que davantage de personnes obtiennent une réponse.';

  @override
  String get qaSendQuestion => 'Envoyer la question';

  @override
  String get qaSaveChanges => 'Enregistrer les modifications';

  @override
  String get qaQuestionEmpty => 'Écrivez d’abord votre question';

  @override
  String get qaQuestionSent => 'Question envoyée. L’équipe la relira bientôt.';

  @override
  String get qaQuestionUpdated => 'Votre question est mise à jour';

  @override
  String get qaQuestionRejected =>
      'Cette question n’a pas pu être envoyée. Elle est peut-être trop longue, ou vous l’avez déjà posée.';

  @override
  String get qaQuestionTooMany =>
      'Merci d’attendre que vos autres questions soient relues.';

  @override
  String get qaQuestionsTitle => 'Questions';

  @override
  String get qaQuestionsTab => 'Questions';

  @override
  String get qaSortTop => 'Populaires';

  @override
  String get qaSortNew => 'Récentes';

  @override
  String qaSortAnswered(int count) {
    return 'Répondues ($count)';
  }

  @override
  String get qaAsk => 'Demander';

  @override
  String get qaNoQuestions => 'Pas encore de questions';

  @override
  String get qaNoQuestionsBody => 'Soyez le premier à demander.';

  @override
  String get qaNoAnswered => 'Aucune question répondue pour l’instant';

  @override
  String get qaAnsweringNow => 'Réponse en cours';

  @override
  String get qaYours => 'La vôtre';

  @override
  String get qaAskerYou => 'Vous';

  @override
  String get qaAskerAnonymous => 'Anonyme';

  @override
  String qaUpvote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Soutenir, $count soutiens',
      one: 'Soutenir, 1 soutien',
    );
    return '$_temp0';
  }

  @override
  String qaRemoveUpvote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Retirer le soutien, $count soutiens',
      one: 'Retirer le soutien, 1 soutien',
    );
    return '$_temp0';
  }

  @override
  String qaUpvoteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count soutiens',
      one: '1 soutien',
    );
    return '$_temp0';
  }

  @override
  String get qaSignInToVote => 'Connectez-vous pour soutenir des questions';

  @override
  String get qaVoteFailed =>
      'Votre soutien n’a pas pu être enregistré. Réessayez.';

  @override
  String get qaStatusInReview => 'En cours de relecture';

  @override
  String get qaStatusInQueue => 'Dans la file';

  @override
  String qaStatusInQueuePosition(int position) {
    return 'Dans la file · n° $position';
  }

  @override
  String get qaStatusAnswered => 'Répondue';

  @override
  String get qaHiddenMerged => 'Regroupée';

  @override
  String get qaHiddenNotReached => 'Non abordée';

  @override
  String get qaHiddenOffTopic => 'Hors sujet';

  @override
  String get qaHiddenOther => 'Non affichée';

  @override
  String get qaHiddenMergedBody =>
      'Une question très proche a été posée, la vôtre a donc été regroupée avec elle.';

  @override
  String get qaHiddenNotReachedBody =>
      'Le temps a manqué pour l’aborder pendant cette session.';

  @override
  String get qaHiddenOffTopicBody =>
      'Elle convient mieux à une autre session ou à une consultation.';

  @override
  String get qaHiddenOtherBody => 'L’équipe a décidé de ne pas l’afficher.';

  @override
  String get qaQuestionTitle => 'Question';

  @override
  String get qaQuestionNotFound => 'Cette question n’est pas disponible';

  @override
  String qaAskedOn(String date) {
    return 'posée le $date';
  }

  @override
  String qaAnsweredAt(String time) {
    return 'Réponse à $time';
  }

  @override
  String get qaInTheRecording => 'Dans l’enregistrement';

  @override
  String get qaWatchTheAnswer => 'Voir la réponse';

  @override
  String get qaWrittenAnswer => 'Réponse écrite';

  @override
  String get qaWhereItWent => 'Son parcours';

  @override
  String get qaStepSent => 'Envoyée';

  @override
  String get qaStepApproved => 'Validée par l’équipe';

  @override
  String get qaStepAnswered => 'Répondue en direct';

  @override
  String get qaMyQuestionsTitle => 'Mes questions';

  @override
  String get qaUpvotedTitle => 'Questions que j’ai soutenues';

  @override
  String get qaSignInToSeeQuestions => 'Connectez-vous pour voir vos questions';

  @override
  String qaTabWaiting(int count) {
    return 'En attente ($count)';
  }

  @override
  String get qaTabAnswered => 'Répondues';

  @override
  String get qaTabNotShown => 'Non affichées';

  @override
  String get qaMyQuestionsEmpty => 'Rien ici';

  @override
  String get qaMyQuestionsEmptyBody =>
      'Les questions que vous envoyez à une session apparaissent ici.';

  @override
  String qaSentAgo(String when) {
    return 'Envoyée · $when';
  }

  @override
  String get qaEdit => 'Modifier';

  @override
  String get qaWithdraw => 'Retirer';

  @override
  String get qaWithdrawTitle => 'Retirer cette question ?';

  @override
  String get qaWithdrawBody =>
      'Elle sera supprimée avant que l’équipe ne la relise.';

  @override
  String get qaKeepIt => 'La garder';

  @override
  String get qaWithdrawn => 'Question retirée';

  @override
  String get qaWatchThatAnswer => 'Voir cette réponse';

  @override
  String get qaUpvotedEmpty => 'Vous n’avez encore soutenu aucune question';

  @override
  String qaWatchAt(String time) {
    return 'Voir · $time';
  }

  @override
  String get qaUpvoteOnceNote =>
      'Vous pouvez soutenir chaque question une fois. Touchez à nouveau la flèche pour retirer votre soutien.';

  @override
  String get qaLiveQuestionsOff =>
      'Les questions ne sont pas ouvertes pour cette session';

  @override
  String get qaLiveQuestionsOffBody =>
      'Vous pouvez toujours participer à la conversation dans le chat.';

  @override
  String qaHostIsAnswering(String name) {
    return '$name répond';
  }

  @override
  String get qaUpNext => 'Ensuite';

  @override
  String get qaAskHint => 'Posez une question…';

  @override
  String qaAskHostHint(String name) {
    return 'Posez une question à $name…';
  }

  @override
  String get qaJoinTitle => 'Rejoindre la réunion';

  @override
  String get qaTheMeeting => 'la réunion';

  @override
  String get qaSessionEnded => 'Cette session est terminée';

  @override
  String get qaOnNow => 'En cours';

  @override
  String qaStartsInMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Commence dans $count minutes',
      one: 'Commence dans 1 minute',
    );
    return '$_temp0';
  }

  @override
  String qaOnPlatform(String platform) {
    return 'sur $platform';
  }

  @override
  String get qaOnline => 'en ligne';

  @override
  String qaJoinOnPlatform(String platform) {
    return 'Rejoindre sur $platform';
  }

  @override
  String qaIfPlatformAsks(String platform) {
    return 'Si $platform vous les demande';
  }

  @override
  String get qaMeetingId => 'ID de réunion';

  @override
  String get qaPasscode => 'Code secret';

  @override
  String get qaCopy => 'Copier';

  @override
  String get qaCopyMeetingId => 'Copier l’ID de réunion';

  @override
  String get qaCopyPasscode => 'Copier le code secret';

  @override
  String get qaCopied => 'Copié';

  @override
  String get qaBeforeYouJoin => 'Avant de rejoindre';

  @override
  String qaChecklistName(String platform) {
    return 'Utilisez votre nom complet sur $platform pour que l’organisateur puisse vous admettre.';
  }

  @override
  String get qaChecklistQuiet =>
      'Trouvez un endroit calme et gardez votre micro coupé jusqu’à ce qu’on vous invite à parler.';

  @override
  String qaChecklistNoApp(String platform) {
    return 'Pas d’application $platform ? Le lien s’ouvre dans votre navigateur.';
  }

  @override
  String get qaDontShare =>
      'Seules les personnes autorisées à participer voient ces informations. Merci de ne pas les partager.';

  @override
  String get qaJoinNeedsSignIn =>
      'Connectez-vous pour rejoindre cette session.';

  @override
  String get qaJoinNeedsRegistration =>
      'Inscrivez-vous à cette session pour obtenir les informations d’accès.';

  @override
  String get qaSeeEvent => 'Voir l’événement';

  @override
  String get qaJoinCancelled => 'Cette session a été annulée.';

  @override
  String get qaJoinNoLink =>
      'Les organisateurs n’ont pas encore ajouté le lien. Revenez plus près du début.';

  @override
  String get qaJoinNotAllowed =>
      'Cette session est réservée à un autre groupe.';

  @override
  String qaCouldNotOpen(String platform) {
    return 'Impossible d’ouvrir $platform';
  }

  @override
  String qaOpenPlatform(String platform) {
    return 'Ouvrir $platform ?';
  }

  @override
  String qaOpenPlatformButton(String platform) {
    return 'Ouvrir $platform';
  }

  @override
  String qaLeavingBody(String platform) {
    return 'La réunion a lieu dans $platform, en dehors de l’application JCF. Revenez ici ensuite et nous vous demanderons de confirmer votre présence.';
  }

  @override
  String get qaPasscodeCopied => 'Code secret copié, prêt à coller';

  @override
  String qaDontAskAgain(String platform) {
    return 'Ne plus me demander pour $platform';
  }

  @override
  String get qaStayInApp => 'Rester dans l’application';

  @override
  String get qaAttendanceExplain =>
      'Votre réponse compte pour votre participation. Si la liste de l’organisateur diffère, c’est elle qui fait foi.';

  @override
  String get qaYesIAttended => 'Oui, j’ai participé';

  @override
  String get qaNoIDidnt => 'Non';

  @override
  String get qaThanksForJoining => 'Merci d’avoir participé';

  @override
  String get qaYouOpenedIt => 'Ouverte à';

  @override
  String get qaBackInApp => 'Retour dans l’application';

  @override
  String get qaAttendanceRecorded =>
      'Votre présence est enregistrée. Si la liste de l’organisateur diffère, c’est elle qui fait foi.';

  @override
  String get qaAttendanceHostList =>
      'L’organisateur a déjà enregistré les présences pour cette session, et sa liste fait foi.';

  @override
  String get qaHowWasIt => 'Comment était-ce ?';

  @override
  String get qaFeedbackHelpful => 'Utile';

  @override
  String get qaFeedbackVeryHelpful => 'Très utile';

  @override
  String get qaFeedbackHard => 'Difficile à suivre';

  @override
  String get qaDone => 'Terminé';

  @override
  String get qaDidntActuallyJoin => 'Je n’ai finalement pas participé';

  @override
  String get qaNotCounted => 'C’est noté';

  @override
  String get qaNotCountedBody =>
      'Cette session ne comptera pas dans votre participation.';

  @override
  String get qaAttendanceFailed => 'Votre réponse n’a pas pu être enregistrée';

  @override
  String get qaRecordingTitle => 'Enregistrement';

  @override
  String get qaRecordingBadge => 'Enregistrement';

  @override
  String get qaRecordingNotReady =>
      'L’enregistrement n’est pas encore disponible';

  @override
  String get qaRecordingOpenFailed => 'Impossible d’ouvrir l’enregistrement';

  @override
  String qaSkipTo(String time) {
    return 'Avancez jusqu’à $time pour la réponse';
  }

  @override
  String get qaPlayRecording => 'Lire l’enregistrement';

  @override
  String qaPlayFrom(String time) {
    return 'Lire à partir de $time';
  }

  @override
  String qaQuestionsAnswered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions répondues',
      one: '1 question répondue',
    );
    return '$_temp0';
  }

  @override
  String qaChaptersHeading(int count) {
    return 'Questions ($count)';
  }

  @override
  String get qaNoChapters =>
      'Aucune question n’a été repérée dans cet enregistrement.';

  @override
  String qaChapterLabel(String time, String question) {
    return '$time : $question';
  }

  @override
  String get qaYourQuestionBadge => 'Votre question';

  @override
  String get qaYouUpvoted => 'Vous l’avez soutenue';

  @override
  String get qaBeforeItStarts => 'Avant le début';

  @override
  String get qaLeadDay => '1 jour avant';

  @override
  String get qaLeadHour => '1 heure avant';

  @override
  String get qaLead15 => '15 minutes avant';

  @override
  String get qaLeadStart => 'Au début';

  @override
  String get qaLeadPassed => 'Ce moment est passé';

  @override
  String get qaRemindersFull =>
      'Vous avez trop de rappels. Désactivez-en quelques-uns et réessayez.';

  @override
  String get qaRemindersPermission =>
      'Les rappels sont enregistrés, mais les notifications sont désactivées pour cette application.';

  @override
  String get qaOpenSettings => 'Ouvrir les réglages';

  @override
  String get qaAboutThisSession => 'À propos de cette session';

  @override
  String get qaRemindersFootnote =>
      'Lorsque votre question reçoit une réponse, vous la trouverez dans Notifications. Vos réglages par défaut pour toutes les sessions sont dans Réglages › Notifications.';

  @override
  String get consultHomeTitle => 'Consultations';

  @override
  String get consultHomeIntro =>
      'Une conversation privée en tête-à-tête, sur place ou en vidéo.';

  @override
  String get consultNextEyebrow => 'Votre prochaine consultation';

  @override
  String get consultView => 'Voir';

  @override
  String get consultBook => 'Réserver une consultation';

  @override
  String get consultMine => 'Mes consultations';

  @override
  String get consultHowItWorks => 'Comment se passent les consultations';

  @override
  String get consultSignInTitle =>
      'Connectez-vous pour réserver une consultation';

  @override
  String get consultSignInBody =>
      'Les consultations sont privées : elles sont liées à votre compte.';

  @override
  String get consultLoadError => 'Impossible de charger vos consultations.';

  @override
  String get consultNotFound => 'Cette consultation n’est pas disponible.';

  @override
  String get consultInfoTitle => 'Comment ça se passe';

  @override
  String get consultInfoIntro =>
      'Une consultation est un moment réservé pour parler de votre pratique, de votre chemin ou de ce qui vous pèse. Elle se déroule sans hâte et en toute confidentialité.';

  @override
  String consultInfoLength(int minutes) {
    return '$minutes minutes';
  }

  @override
  String get consultInfoLengthBody =>
      'Une personne, une conversation. Apportez un carnet si cela vous aide.';

  @override
  String get consultInfoWhere => 'Sur place ou en vidéo';

  @override
  String get consultInfoWhereBody =>
      'Dans un centre JCF, ou en appel vidéo depuis chez vous.';

  @override
  String get consultInfoConfirm => 'Confirmée par le secrétariat';

  @override
  String consultInfoConfirmBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours ouvrés',
      one: '1 jour ouvré',
    );
    return 'Vous demandez un créneau et le secrétariat le confirme, en général sous $_temp0.';
  }

  @override
  String get consultInfoChange => 'Facile à modifier';

  @override
  String consultInfoChangeBody(int hours) {
    return 'Vous pouvez déplacer ou annuler dans l’application jusqu’à $hours heures avant.';
  }

  @override
  String get consultPrivacyNote =>
      'Ce que vous écrivez dans une réservation n’est vu que par vous et l’équipe des consultations. Les notifications n’en parlent jamais.';

  @override
  String get consultBookTitle => 'Réserver';

  @override
  String consultStepOf(int step, int total) {
    return 'Étape $step sur $total';
  }

  @override
  String get consultTypeQuestion => 'Comment souhaitez-vous vous rencontrer ?';

  @override
  String get consultRemote => 'À distance';

  @override
  String get consultRemoteBody =>
      'Un appel vidéo, où que vous soyez. Le lien apparaît dans l’application le jour même.';

  @override
  String get consultRemoteClosed =>
      'Les consultations en vidéo ne sont pas ouvertes pour le moment.';

  @override
  String get consultOnsite => 'Sur place';

  @override
  String get consultOnsiteBody => 'Dans une salle calme d’un centre JCF.';

  @override
  String get consultNoCentres =>
      'Aucun centre ne propose de consultations pour le moment.';

  @override
  String get consultCentre => 'Centre';

  @override
  String get consultCentreHint =>
      'Votre centre habituel est sélectionné. Seuls les centres qui proposent des consultations sont affichés.';

  @override
  String get consultDayQuestion => 'Choisissez un jour';

  @override
  String get consultTimesFree => 'Créneaux libres';

  @override
  String get consultFullOrClosed => 'Complet ou fermé';

  @override
  String consultCentreDays(String centre, String days) {
    return '$centre reçoit en consultation le $days.';
  }

  @override
  String consultRemoteDays(String days) {
    return 'Les consultations vidéo ont lieu le $days.';
  }

  @override
  String get consultTimesLocal =>
      'Les heures sont affichées dans le fuseau horaire de votre téléphone.';

  @override
  String consultContinueDay(String day) {
    return 'Continuer · $day';
  }

  @override
  String get consultPrevMonth => 'Mois précédent';

  @override
  String get consultNextMonth => 'Mois suivant';

  @override
  String consultDayFree(String day) {
    return '$day, créneaux libres';
  }

  @override
  String consultDayFull(String day) {
    return '$day, complet';
  }

  @override
  String consultDayClosed(String day) {
    return '$day, indisponible';
  }

  @override
  String consultDaySelected(String day) {
    return '$day, sélectionné';
  }

  @override
  String get consultTimeQuestion => 'Choisissez une heure';

  @override
  String get consultMorning => 'Matin';

  @override
  String get consultAfternoon => 'Après-midi';

  @override
  String get consultEvening => 'Soir';

  @override
  String consultSlotTaken(String time) {
    return '$time, pris';
  }

  @override
  String get consultSlotsNote =>
      'Quelqu’un d’autre réserve peut-être aussi. Si votre créneau est pris avant l’envoi, nous vous demanderons d’en choisir un autre.';

  @override
  String get consultNoSlots =>
      'Plus aucun créneau ce jour-là. Choisissez un autre jour.';

  @override
  String consultContinueTime(String time) {
    return 'Continuer · $time';
  }

  @override
  String get consultDetailsQuestion => 'Quelques mots';

  @override
  String get consultTopicQuestion => 'De quoi souhaitez-vous parler ?';

  @override
  String get consultTopicPractice => 'Ma pratique';

  @override
  String get consultTopicPersonal => 'Vie personnelle';

  @override
  String get consultTopicHealth => 'Santé et bien-être';

  @override
  String get consultTopicPath => 'Le chemin';

  @override
  String get consultTopicOther => 'Autre chose';

  @override
  String get consultNoteLabel =>
      'Souhaitez-vous que le consultant sache quelque chose avant ?';

  @override
  String get consultOptional => 'Facultatif';

  @override
  String get consultNoteTooLong => 'Ce message est trop long.';

  @override
  String get consultFirstQuestion => 'Est-ce votre première consultation ?';

  @override
  String get consultYes => 'Oui';

  @override
  String get consultNo => 'Non';

  @override
  String get consultContactOn => 'Nous vous contacterons au';

  @override
  String get consultNoPhone => 'Le numéro de votre profil';

  @override
  String get consultChange => 'Modifier';

  @override
  String get consultPhoneLabel => 'Numéro de téléphone';

  @override
  String get consultReview => 'Vérifier';

  @override
  String get consultReviewTitle => 'Vérifiez votre demande';

  @override
  String get consultReviewHow => 'Comment';

  @override
  String get consultReviewWhen => 'Quand';

  @override
  String get consultReviewAbout => 'Sujet';

  @override
  String get consultReviewNote => 'Votre message';

  @override
  String get consultReviewContact => 'Contact';

  @override
  String get consultEdit => 'Modifier';

  @override
  String consultEditLabel(String item) {
    return 'Modifier : $item';
  }

  @override
  String get consultFirstSuffix => 'première consultation';

  @override
  String consultReviewRule(int hours) {
    return 'Vous pouvez déplacer ou annuler dans l’application jusqu’à $hours heures avant. Ensuite, appelez le centre.';
  }

  @override
  String get consultSend => 'Envoyer la demande';

  @override
  String get consultSlotGone =>
      'Ce créneau vient d’être pris. Choisissez-en un autre.';

  @override
  String get consultTooMany =>
      'Vous avez déjà le nombre maximal de consultations réservables en même temps.';

  @override
  String get consultSendError => 'Un problème est survenu. Veuillez réessayer.';

  @override
  String get consultSentTitle => 'Demande envoyée';

  @override
  String consultSentBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours ouvrés',
      one: '1 jour ouvré',
    );
    return 'Le secrétariat confirmera votre créneau, en général sous $_temp0. Nous vous préviendrons dans l’application.';
  }

  @override
  String get consultCalendarLater =>
      'Vous pourrez l’ajouter à votre agenda une fois confirmée.';

  @override
  String get consultViewMine => 'Voir mes consultations';

  @override
  String get consultBackHome => 'Retour à l’accueil';

  @override
  String get consultUpcoming => 'À venir';

  @override
  String get consultPast => 'Passées';

  @override
  String get consultBookAnother => 'En réserver une autre';

  @override
  String get consultNoUpcoming => 'Aucune consultation à venir';

  @override
  String get consultNoPast => 'Aucune consultation passée';

  @override
  String consultInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dans $count jours',
      one: 'Demain',
      zero: 'Aujourd’hui',
    );
    return '$_temp0';
  }

  @override
  String get consultNewTimeSuggested => 'Nouvel horaire proposé';

  @override
  String get consultStatusWaiting => 'En attente de confirmation';

  @override
  String get consultStatusAnswer => 'Votre réponse est attendue';

  @override
  String get consultStatusConfirmed => 'Confirmée';

  @override
  String get consultStatusChange => 'Changement demandé';

  @override
  String get consultStatusCompleted => 'Terminée';

  @override
  String get consultStatusCancelled => 'Annulée';

  @override
  String get consultStatusCancelledByYou => 'Annulée par vous';

  @override
  String get consultStatusReleased => 'Libérée';

  @override
  String get consultVideoCall => 'appel vidéo';

  @override
  String get consultRemoteLine => 'À distance · appel vidéo';

  @override
  String consultOnsiteLine(String centre) {
    return 'Sur place · $centre';
  }

  @override
  String get consultInPerson => 'Sur place';

  @override
  String get consultFollowUpTitle => 'Envie de poursuivre la conversation ?';

  @override
  String get consultFollowUpBody =>
      'Une consultation de suivi garde le même format et le même centre. Vous choisissez seulement l’heure.';

  @override
  String get consultBookFollowUp => 'Réserver un suivi';

  @override
  String get consultDetailTitle => 'Consultation';

  @override
  String get consultDirections => 'Itinéraire';

  @override
  String get consultCentreOffice => 'Secrétariat du centre';

  @override
  String get consultCall => 'Appeler';

  @override
  String get consultPrepare => 'Pour vous préparer';

  @override
  String get consultPrepArrive => 'Arrivez 10 minutes en avance';

  @override
  String get consultPrepBring =>
      'Apportez ce que vous avez écrit sur votre pratique';

  @override
  String get consultAddCalendar => 'Ajouter à l’agenda';

  @override
  String get consultReschedule => 'Déplacer';

  @override
  String get consultCancel => 'Annuler';

  @override
  String get consultCalendarTitle => 'Consultation JCF';

  @override
  String get consultCalendarAdded => 'Ouvert dans votre agenda.';

  @override
  String get consultCalendarFailed => 'Impossible d’ouvrir votre agenda.';

  @override
  String get consultTooLate =>
      'Il est trop tard pour modifier dans l’application. Appelez le centre.';

  @override
  String get consultRemindersLine => 'Rappels la veille et 15 minutes avant.';

  @override
  String consultPendingMove(String when) {
    return 'Vous avez demandé à passer au $when. Votre créneau actuel est conservé jusqu’à la confirmation du secrétariat.';
  }

  @override
  String get consultReleasedNote =>
      'Sans réponse à temps, la demande a été libérée. Vous pouvez réserver à nouveau.';

  @override
  String get consultCancelledByYouNote =>
      'Vous avez annulé cette consultation.';

  @override
  String get consultCancelledByOfficeNote =>
      'Le secrétariat a annulé cette consultation. Vous pouvez réserver à nouveau.';

  @override
  String get consultYourNote => 'Ce que vous avez écrit';

  @override
  String get consultJoin => 'Rejoindre l’appel vidéo';

  @override
  String get consultJoinOpen =>
      'L’appel vidéo est ouvert. Le consultant vous fera entrer.';

  @override
  String get consultLinkOnTheDay => 'Le lien apparaîtra ici 15 minutes avant.';

  @override
  String get consultStatusHeading => 'Statut';

  @override
  String get consultOfficeSuggested =>
      'Le secrétariat propose un nouvel horaire';

  @override
  String consultAccept(String time) {
    return 'Accepter $time';
  }

  @override
  String get consultAccepted => 'Nouvel horaire accepté.';

  @override
  String get consultPickAnother => 'Choisir un autre horaire';

  @override
  String consultAnswerBy(String date) {
    return 'Sans réponse de votre part avant le $date, la demande sera libérée et il faudra réserver à nouveau.';
  }

  @override
  String get consultStepSent => 'Demande envoyée';

  @override
  String get consultStepSuggested => 'Nouvel horaire proposé';

  @override
  String get consultStepConfirmed => 'Confirmée';

  @override
  String get consultStepCompleted => 'Terminée';

  @override
  String get consultStepCancelled => 'Annulée';

  @override
  String get consultStepMoveAsked => 'Nouvel horaire demandé';

  @override
  String consultStepWaitingYou(String when) {
    return '$when · en attente de votre réponse';
  }

  @override
  String get consultStepAfterAccept => 'Après votre accord';

  @override
  String get consultStepAfterOffice => 'Après confirmation du secrétariat';

  @override
  String get consultRescheduleTitle => 'Déplacer';

  @override
  String get consultNow => 'Actuellement';

  @override
  String get consultPickDay => 'Choisissez un nouveau jour';

  @override
  String get consultPickTime => 'Choisissez une heure';

  @override
  String get consultKeptNote =>
      'Votre créneau actuel est conservé jusqu’à ce que le secrétariat confirme le nouveau.';

  @override
  String consultAskFor(String when) {
    return 'Demander le $when';
  }

  @override
  String consultCurrentDay(String day) {
    return '$day, votre jour actuel';
  }

  @override
  String get consultRescheduleSent => 'Nouvel horaire demandé.';

  @override
  String get consultNoDays => 'Aucun jour libre dans les semaines à venir.';

  @override
  String get consultCancelTitle => 'Annuler cette consultation ?';

  @override
  String consultCancelBody(String when) {
    return '$when. Le créneau sera proposé à quelqu’un d’autre.';
  }

  @override
  String get consultCancelWhy => 'Pouvez-vous nous dire pourquoi ?';

  @override
  String get consultReasonCantMake => 'Je ne suis pas disponible à cette heure';

  @override
  String get consultReasonNotNeeded => 'Je n’en ai plus besoin';

  @override
  String get consultReasonOther => 'Autre raison';

  @override
  String get consultRescheduleInstead =>
      'Un autre horaire vous conviendrait-il ?';

  @override
  String get consultRescheduleInsteadAction => 'Déplacer plutôt';

  @override
  String get consultCancelConfirm => 'Annuler la consultation';

  @override
  String get consultKeep => 'La garder';

  @override
  String get consultCancelled => 'Consultation annulée.';

  @override
  String get consultJoinTitle => 'Rejoindre';

  @override
  String get consultStartsIn => 'Votre consultation commence dans';

  @override
  String get consultStarted => 'Votre consultation a commencé';

  @override
  String consultCountdown(String time) {
    return 'Commence dans $time';
  }

  @override
  String get consultBeforeJoin => 'Avant de rejoindre';

  @override
  String get consultJoinTip1 =>
      'Une pièce au calme où personne ne vous entendra';

  @override
  String get consultJoinTip2 => 'Des écouteurs et un téléphone chargé';

  @override
  String consultJoinTip3(String time) {
    return 'Le consultant vous fera entrer à $time';
  }

  @override
  String get consultCantConnect =>
      'Problème de connexion ? Appelez le secrétariat';

  @override
  String get consultJoinNotOpen => 'Le lien s’ouvre 15 minutes avant le début.';

  @override
  String get consultJoinEnded => 'Cette consultation est terminée.';

  @override
  String get consultJoinNoLink =>
      'Le lien n’est pas encore prêt. Appelez le secrétariat.';

  @override
  String get consultJoinError => 'Impossible d’ouvrir l’appel vidéo.';

  @override
  String consultReminderTitle(String where) {
    return 'Consultation · $where';
  }

  @override
  String get guideTitle => 'Accompagnement';

  @override
  String get guideIntro =>
      'Écrivez en privé au maître pour demander un accompagnement ou une prière. La réponse arrivera ici.';

  @override
  String get guideWrite => 'Écrire une demande';

  @override
  String get guideYourRequests => 'Vos demandes';

  @override
  String get guideSeeAll => 'Tout voir';

  @override
  String get guideNewReply => 'Nouvelle réponse';

  @override
  String get guidePrivacy =>
      'Seuls vous et l’équipe d’accompagnement du maître pouvez lire vos demandes.';

  @override
  String get guideSignInTitle => 'Connectez-vous pour écrire une demande';

  @override
  String get guideSignInBody =>
      'Vos demandes sont privées : elles sont liées à votre compte.';

  @override
  String get guideEmpty => 'Aucune demande pour le moment';

  @override
  String get guideLoadError => 'Impossible de charger vos demandes.';

  @override
  String get guideNotFound => 'Cette demande n’est pas disponible.';

  @override
  String get guideToday => 'Aujourd’hui';

  @override
  String guideSentDate(String date) {
    return 'Envoyée le $date';
  }

  @override
  String get guideStatusSent => 'Envoyée';

  @override
  String get guideStatusWithMaster => 'Chez le maître';

  @override
  String get guideStatusAnswered => 'Répondue';

  @override
  String get guideStatusClosed => 'Clôturée';

  @override
  String get guideStatusWithdrawn => 'Retirée';

  @override
  String get guideKindGuidance => 'Accompagnement';

  @override
  String get guideKindPrayer => 'Demande de prière';

  @override
  String get guideNewTitle => 'Nouvelle demande';

  @override
  String guideStepOf(int step, int total) {
    return '$step sur $total';
  }

  @override
  String get guideKindQuestion => 'Que souhaitez-vous demander ?';

  @override
  String get guideKindGuidanceBody =>
      'Une question personnelle ou sur votre pratique, pour laquelle vous aimeriez la parole du maître. Vous recevrez une réponse écrite.';

  @override
  String get guideKindPrayerBody =>
      'Une personne ou une situation que vous aimeriez confier à la prière. Une réponse n’est pas obligatoire.';

  @override
  String get guideTalkInPerson => 'Besoin d’en parler de vive voix ?';

  @override
  String get guideBookInstead => 'Réserver plutôt une consultation';

  @override
  String get guideCategoryQuestion => 'De quoi s’agit-il ?';

  @override
  String get guideCategoryHint =>
      'Cela aide l’équipe à la confier à la bonne personne. Choisissez la catégorie la plus proche.';

  @override
  String get guideTitleLabel => 'Un titre court';

  @override
  String get guideTitleHint => 'Rester serein au travail';

  @override
  String get guideBodyLabel => 'Votre demande';

  @override
  String get guideBodyHint => 'Cher Maître, …';

  @override
  String get guideDraftSaved => 'Brouillon enregistré';

  @override
  String guideCount(String count, String max) {
    return '$count / $max';
  }

  @override
  String get guideTooLong => 'C’est trop long.';

  @override
  String get guideWriteTip =>
      'Écrivez comme vous parleriez. Il n’y a pas de bonne façon de demander.';

  @override
  String get guideReviewTitle => 'Relisez une dernière fois';

  @override
  String get guideReviewPrivacy =>
      'Lue uniquement par le maître et l’équipe d’accompagnement. Elle n’est jamais partagée, et les notifications indiquent seulement qu’une réponse est arrivée.';

  @override
  String get guideSend => 'Envoyer au maître';

  @override
  String get guideSendError => 'Un problème est survenu. Veuillez réessayer.';

  @override
  String get guideTooMany =>
      'Plusieurs de vos demandes sont en attente. Merci d’attendre une réponse d’abord.';

  @override
  String get guideSentTitle => 'Votre demande est en route';

  @override
  String guideReplyTime(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: '1 jour',
    );
    return '$_temp0';
  }

  @override
  String guideSentBody(String time) {
    return 'Les réponses prennent en général jusqu’à $time. Nous vous préviendrons dès qu’il y en aura une.';
  }

  @override
  String get guideReference => 'Référence';

  @override
  String get guideViewMine => 'Voir mes demandes';

  @override
  String get guideMyTitle => 'Mes demandes';

  @override
  String guideOpenCount(int count) {
    return 'En cours ($count)';
  }

  @override
  String get guideAnsweredTab => 'Répondues';

  @override
  String get guideClosedTab => 'Clôturées';

  @override
  String get guideNoOpen => 'Rien en attente';

  @override
  String get guideNoAnswered => 'Aucune demande répondue';

  @override
  String get guideNoClosed => 'Aucune demande clôturée';

  @override
  String get guideRequestTitle => 'Demande';

  @override
  String guideSince(String date) {
    return 'Depuis le $date';
  }

  @override
  String guideUsuallyWithin(String time) {
    return 'En général sous $time';
  }

  @override
  String guideYouWrote(String date) {
    return 'Ce que vous avez écrit · $date';
  }

  @override
  String guideYouAdded(String date) {
    return 'Votre ajout · $date';
  }

  @override
  String get guideReadAll => 'Tout lire';

  @override
  String get guideAddSomething => 'Ajouter quelque chose à cette demande';

  @override
  String get guideAddHint => 'Ce que vous souhaitez ajouter';

  @override
  String get guideAddSend => 'Ajouter';

  @override
  String get guideAdded => 'Ajouté à votre demande.';

  @override
  String get guideWithdraw => 'Retirer la demande';

  @override
  String get guideWithdrawTitle => 'Retirer cette demande ?';

  @override
  String get guideWithdrawBody =>
      'Elle ne sera pas lue. Vous la retrouverez dans Clôturées.';

  @override
  String get guideWithdrawConfirm => 'Retirer';

  @override
  String get guideKeep => 'La garder';

  @override
  String get guideWithdrawn => 'Demande retirée.';

  @override
  String guideReplyHeading(String date) {
    return 'La réponse du maître · $date';
  }

  @override
  String get guideSuggestedTeaching => 'Enseignement suggéré';

  @override
  String get guideHelpfulQuestion => 'Cette réponse vous a-t-elle aidé ?';

  @override
  String get guideHelpfulYes => 'Oui';

  @override
  String get guideHelpfulNo => 'Pas vraiment';

  @override
  String get guideAskFollowUp => 'Poser une question de suivi';

  @override
  String get guideThankClose => 'Merci, clôturer';

  @override
  String get guideClosedDone => 'Demande clôturée.';

  @override
  String guideClosedByYou(String date) {
    return 'Répondue le $date · clôturée par vous';
  }

  @override
  String guideClosedByTeam(String date) {
    return 'Répondue le $date · clôturée';
  }

  @override
  String guideWithdrawnOn(String date) {
    return 'Retirée le $date';
  }

  @override
  String get guideFollowUps => 'Suivis';

  @override
  String guideFollowUpOf(String reference) {
    return 'Suite de $reference';
  }

  @override
  String get guideClosedNote =>
      'Les demandes clôturées restent ici pour que vous puissiez les relire. Les réponses ne sont jamais montrées à personne d’autre.';

  @override
  String guideReplyWeeks(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks semaines',
      two: 'deux semaines',
      one: 'une semaine',
    );
    return '$_temp0';
  }

  @override
  String announcementsAllPinned(int count) {
    return 'Toutes les épinglées ($count)';
  }

  @override
  String get announcementsPinnedTitle => 'Épinglées';

  @override
  String get announcementsPinnedIntro =>
      'Ce que la fondation souhaite garder sous les yeux de tous. Chaque annonce reste épinglée jusqu’à sa date.';

  @override
  String announcementsPinnedUntil(String date) {
    return 'Épinglée jusqu’au $date';
  }

  @override
  String get announcementsPinnedEmpty => 'Rien n’est épinglé pour le moment.';

  @override
  String get announcementPinned => 'Épinglée';

  @override
  String get announcementFromJcf => 'Du bureau de la JCF';

  @override
  String announcementFromOn(String sender, String date) {
    return '$sender · $date';
  }

  @override
  String get announcementShare => 'Partager';

  @override
  String get announcementNotFound => 'Cette annonce n’est plus disponible.';

  @override
  String get inboxMoreOptions => 'Plus d’options';

  @override
  String get inboxMarkAllRead => 'Tout marquer comme lu';

  @override
  String get inboxPreferences => 'Préférences de notification';

  @override
  String get inboxFilterAll => 'Toutes';

  @override
  String inboxFilterUnread(int count) {
    return 'Non lues ($count)';
  }

  @override
  String get inboxFilterReplies => 'Réponses';

  @override
  String get inboxFilterReminders => 'Rappels';

  @override
  String get inboxToday => 'Aujourd’hui';

  @override
  String get inboxThisWeek => 'Cette semaine';

  @override
  String get inboxEarlier => 'Plus tôt';

  @override
  String get inboxUnread => 'Non lue';

  @override
  String inboxMarkedRead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notifications marquées comme lues',
      one: '1 notification marquée comme lue',
    );
    return '$_temp0';
  }

  @override
  String get inboxUndo => 'Annuler';

  @override
  String get inboxEmptyTitle => 'Aucune notification pour l’instant';

  @override
  String get inboxEmptyBody =>
      'Les réponses, rappels, reçus et changements de vos réservations apparaîtront ici.';

  @override
  String get inboxFilteredEmpty => 'Rien ici pour le moment.';

  @override
  String get inboxErrorTitle => 'Impossible de charger vos notifications';

  @override
  String get inboxSignInTitle => 'Connectez-vous pour voir vos notifications';

  @override
  String get inboxSignInBody =>
      'Votre boîte de réception est personnelle : réponses, rappels et reçus de votre compte.';

  @override
  String get inboxSignIn => 'Se connecter';

  @override
  String get notificationDelete => 'Supprimer';

  @override
  String get notificationDeleted => 'Notification supprimée';

  @override
  String get notificationDetailMissing =>
      'Cette notification n’est plus disponible.';

  @override
  String get notificationDetailWhy =>
      'Vous recevez ce type de message parce que vous avez un compte JCF.';

  @override
  String get notificationDetailChangePrefs => 'Modifier dans les préférences';

  @override
  String get prefsPhoneOff =>
      'Les notifications du téléphone sont désactivées pour la JCF.';

  @override
  String get prefsTurnOn => 'Activer';

  @override
  String get prefsAnnouncements => 'Annonces';

  @override
  String get prefsAnnouncementsSub =>
      'Les nouvelles de la fondation et de votre centre';

  @override
  String get prefsReplies => 'Réponses';

  @override
  String get prefsRepliesSub => 'Accompagnement, consultations, vos questions';

  @override
  String get prefsReminders => 'Rappels';

  @override
  String get prefsRemindersSub =>
      'Événements, sessions en direct, temps de pratique';

  @override
  String get prefsInspiration => 'Inspiration du jour';

  @override
  String get prefsInspirationSub => 'Chaque matin';

  @override
  String get prefsGiving => 'Dons';

  @override
  String get prefsGivingSub => 'Nouvelles des causes et objectifs atteints';

  @override
  String get prefsAlsoSendBy => 'Envoyer aussi par';

  @override
  String get prefsSmsBookings => 'SMS pour les réservations';

  @override
  String get prefsEmail => 'E-mail';

  @override
  String get prefsQuietHours => 'Heures calmes';

  @override
  String prefsQuietRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get prefsQuietOff => 'Désactivées';

  @override
  String get prefsQuietSheetBody =>
      'Aucune notification n’arrive pendant cette plage, sauf les codes de connexion.';

  @override
  String get prefsQuietUse => 'Utiliser les heures calmes';

  @override
  String get prefsQuietFrom => 'De';

  @override
  String get prefsQuietUntil => 'À';

  @override
  String get prefsSave => 'Enregistrer';

  @override
  String get prefsAlwaysSent =>
      'Les codes de connexion, les reçus et les changements de vos réservations sont toujours envoyés.';

  @override
  String get prefsSaveFailed =>
      'Impossible d’enregistrer ce changement. Veuillez réessayer.';

  @override
  String get prefsErrorTitle => 'Impossible de charger vos préférences';

  @override
  String get centresTitle => 'Centres';

  @override
  String get centresSearchHint => 'Ville ou centre';

  @override
  String get centresSearchLabel => 'Rechercher un centre';

  @override
  String get centresClearSearch => 'Effacer la recherche';

  @override
  String get centresViewMap => 'Carte';

  @override
  String get centresViewList => 'Liste';

  @override
  String get centresFilters => 'Filtres';

  @override
  String centresFiltersCount(int count) {
    return 'Filtres · $count';
  }

  @override
  String get centresNearMe => 'Près de moi';

  @override
  String get centresSortedByDistance => 'Triés par distance';

  @override
  String get centresSortedByPlace => 'Triés par pays et par ville';

  @override
  String get centresMyCentre => 'Mon centre';

  @override
  String centresKm(String distance) {
    return '$distance km';
  }

  @override
  String centresKmAway(String distance) {
    return 'à $distance km';
  }

  @override
  String centresNext(String title, String when) {
    return 'Prochain : $title, $when';
  }

  @override
  String get centresOpen => 'Ouvrir';

  @override
  String get centresYouAreHere => 'Vous êtes ici';

  @override
  String get centresMapNoPins =>
      'Aucun de ces centres n’a encore de place sur la carte. Essayez la liste.';

  @override
  String get centresEmptyTitle => 'Aucun centre ne correspond';

  @override
  String get centresEmptyBody =>
      'Essayez une autre ville ou effacez les filtres.';

  @override
  String get centresClearFilters => 'Effacer les filtres';

  @override
  String get centresErrorTitle => 'Impossible de charger les centres';

  @override
  String get centresErrorWebsite => 'Trouver un centre sur le site';

  @override
  String get centresSearchCentres => 'Centres';

  @override
  String get centresSearchCities => 'Villes';

  @override
  String get centresSearchRecent => 'Récentes';

  @override
  String centresCityCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count centres',
      one: '1 centre',
    );
    return '$_temp0';
  }

  @override
  String get centresNoneNearTitle => 'Pas de centre près de chez vous ?';

  @override
  String get centresNoneNearBody =>
      'Rejoignez les méditations en ligne, ou dites-nous où vous êtes et nous vous mettrons en relation.';

  @override
  String get centresContactFoundation => 'Contacter la fondation';

  @override
  String get centresLocationPrimerTitle => 'Trouver des centres près de vous';

  @override
  String get centresLocationPrimerBody =>
      'La JCF utilise une seule fois votre position approximative pour trier les centres par distance. Elle n’est pas conservée.';

  @override
  String get centresLocationAllow => 'Utiliser ma position';

  @override
  String get centresNotNow => 'Pas maintenant';

  @override
  String get centresLocationDenied =>
      'La localisation est désactivée pour la JCF. Les centres restent triés par pays et par ville.';

  @override
  String get centresLocationOpenSettings => 'Ouvrir les réglages';

  @override
  String get centresLocationServiceOff =>
      'Les services de localisation sont désactivés sur ce téléphone.';

  @override
  String get centresLocationFailed =>
      'Impossible de trouver votre position. Réessayez dans un instant.';

  @override
  String get centresFiltersTitle => 'Filtres';

  @override
  String get centresClear => 'Effacer';

  @override
  String get centresCountry => 'Pays';

  @override
  String get centresKindLabel => 'Type de lieu';

  @override
  String get centresKindCentre => 'Centre';

  @override
  String get centresKindHomeCircle => 'Cercle à domicile';

  @override
  String get centresKindRetreat => 'Maison de retraite spirituelle';

  @override
  String get centresMeetsOn => 'Se réunit le';

  @override
  String get centresWeekdays => 'En semaine';

  @override
  String get centresSaturday => 'Samedi';

  @override
  String get centresSunday => 'Dimanche';

  @override
  String get centresWheelchair => 'Accès en fauteuil roulant';

  @override
  String get centresChildren => 'Programme pour enfants';

  @override
  String centresShowCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Afficher $count centres',
      one: 'Afficher 1 centre',
      zero: 'Aucun centre',
    );
    return '$_temp0';
  }

  @override
  String get centreNotFound => 'Ce centre n’est pas disponible.';

  @override
  String get centreDirections => 'Itinéraire';

  @override
  String get centreCall => 'Appeler';

  @override
  String get centreFollow => 'Suivre';

  @override
  String get centreFollowing => 'Suivi';

  @override
  String get centreFollowSignIn => 'Connectez-vous pour suivre des centres.';

  @override
  String centreFollowed(String name) {
    return 'Vous suivez $name';
  }

  @override
  String centreUnfollowed(String name) {
    return 'Vous ne suivez plus $name';
  }

  @override
  String get centreNextSitting => 'Prochaine méditation';

  @override
  String centreNextSittingLine(String title, String when) {
    return '$title · $when';
  }

  @override
  String get centreAllTimes => 'Tous les horaires';

  @override
  String get centreFirstVisit => 'Votre première visite';

  @override
  String get centreHomeCircleNote =>
      'Un cercle à domicile se réunit chez un membre. Contactez le centre pour l’adresse.';

  @override
  String get centreEvents => 'Au programme';

  @override
  String centreEventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count événements à venir',
      one: '1 événement à venir',
      zero: 'Aucun événement à venir',
    );
    return '$_temp0';
  }

  @override
  String get centreTimesTitle => 'Horaires';

  @override
  String centreTimesSub(String centre) {
    return '$centre · heure locale';
  }

  @override
  String get centreTimesEmpty => 'Pas encore d’horaires réguliers';

  @override
  String get centreTimesEmptyBody => 'Demandez au centre quand il se réunit.';

  @override
  String get centreOnNow => 'En cours';

  @override
  String get centreToday => 'Aujourd’hui';

  @override
  String get centreTomorrow => 'Demain';

  @override
  String centreNextInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dans $count jours',
      one: 'Dans 1 jour',
    );
    return '$_temp0';
  }

  @override
  String get centreWeekly => 'Chaque semaine';

  @override
  String centreMinutes(int count) {
    return '$count min';
  }

  @override
  String get centreAudienceEveryone => 'Ouvert à tous';

  @override
  String get centreAudienceMembers => 'Membres';

  @override
  String get centreAudienceStudents => 'Étudiants';

  @override
  String get centreContactTitle => 'Contact';

  @override
  String get centrePhone => 'Téléphone';

  @override
  String get centreEmail => 'E-mail';

  @override
  String get centreAddress => 'Adresse';

  @override
  String get centreCopyAddress => 'Copier l’adresse';

  @override
  String get centreAddressCopied => 'Adresse copiée';

  @override
  String get centreGroups => 'Groupes communautaires';

  @override
  String get centreWhatsapp => 'Groupe WhatsApp';

  @override
  String get centreTelegram => 'Telegram';

  @override
  String get centreGroupsNote =>
      'Les groupes sont gérés par le centre. En les rejoignant, vous partagez votre numéro avec le groupe.';

  @override
  String get centreGroupsSignIn =>
      'Connectez-vous pour voir les groupes du centre.';

  @override
  String centreOfficeHours(String days, String opens, String closes) {
    return 'Heures de bureau : $days, $opens – $closes.';
  }

  @override
  String get centreOfficeOutside =>
      'En dehors de ces horaires, veuillez envoyer un e-mail.';

  @override
  String get centreNoContact =>
      'Ce centre n’a pas encore ajouté de coordonnées.';

  @override
  String get centreOpenFailed => 'Impossible de l’ouvrir. Veuillez réessayer.';

  @override
  String centreDirectionsTo(String name) {
    return 'Itinéraire vers $name';
  }

  @override
  String get centreGoogleMaps => 'Google Maps';

  @override
  String get centreAppleMaps => 'Plans';

  @override
  String get centreWaze => 'Waze';

  @override
  String get centreAlwaysUseApp => 'Toujours utiliser cette app';

  @override
  String centreCallTitle(String name) {
    return 'Appeler $name ?';
  }

  @override
  String get centreOfficeClosed => 'Le bureau est fermé pour le moment.';

  @override
  String centreOfficeClosedNext(String when) {
    return 'Le bureau est fermé pour le moment. Il ouvre $when.';
  }

  @override
  String get centreEmailInstead => 'Envoyer plutôt un e-mail';

  @override
  String get centreCallAnyway => 'Appeler quand même';

  @override
  String get centreCancel => 'Annuler';

  @override
  String get centreFollowCardTitle => 'Suivre ce centre';

  @override
  String get centreFollowCardBody =>
      'Recevez ses nouvelles et les changements d’horaires';

  @override
  String get grpTitle => 'Groupes';

  @override
  String get grpMineTitle => 'Mes groupes';

  @override
  String get grpSignInTitle => 'Connectez-vous pour rejoindre un groupe';

  @override
  String get grpSignInBody =>
      'Les groupes sont réservés aux membres et étudiants de la JCF. Connectez-vous pour les voir et demander à les rejoindre.';

  @override
  String get grpLoadError =>
      'Impossible de charger les groupes. Vérifiez votre connexion.';

  @override
  String get grpNotFound => 'Ce groupe n’est plus disponible.';

  @override
  String get grpSearchHint => 'Rechercher des groupes';

  @override
  String get grpKindAll => 'Tous';

  @override
  String get grpKindStudy => 'Étude';

  @override
  String get grpKindService => 'Service';

  @override
  String get grpKindMusic => 'Musique';

  @override
  String get grpKindPrayer => 'Prière';

  @override
  String get grpKindOther => 'Autre';

  @override
  String get grpOnline => 'En ligne';

  @override
  String grpEvery(String day) {
    return 'Chaque $day';
  }

  @override
  String get grpStatusMember => 'Membre';

  @override
  String get grpStatusRequested => 'Demandé';

  @override
  String get grpStatusNotAccepted => 'Pas acceptée cette fois';

  @override
  String get grpStatusFull => 'Complet';

  @override
  String get grpStatusOpen => 'Ouvert aux demandes';

  @override
  String get grpStatusWaiting => 'En attente';

  @override
  String grpPlacesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places restantes',
      one: '1 place restante',
    );
    return '$_temp0';
  }

  @override
  String grpSentOn(String date) {
    return 'Envoyée le $date';
  }

  @override
  String grpMembersOf(int count, int capacity) {
    return '$count sur $capacity';
  }

  @override
  String grpMemberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count membres',
      one: '1 membre',
    );
    return '$_temp0';
  }

  @override
  String grpMineCount(int count) {
    return 'Mes groupes ($count)';
  }

  @override
  String grpRequestsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count demandes en attente',
      one: '1 demande en attente',
    );
    return '$_temp0';
  }

  @override
  String get grpRemoveFilter => 'Touchez deux fois pour retirer ce filtre';

  @override
  String get grpAddFilter => 'Filtrer';

  @override
  String get grpWeekdays => 'En semaine';

  @override
  String get grpWeekends => 'Le week-end';

  @override
  String get grpHasPlaces => 'Places libres';

  @override
  String grpResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count groupes',
      one: '1 groupe',
    );
    return '$_temp0';
  }

  @override
  String get grpEmpty =>
      'Aucun groupe pour l’instant. L’équipe en ajoutera bientôt.';

  @override
  String get grpNoMatch =>
      'Aucun groupe ne correspond. Essayez avec moins de filtres.';

  @override
  String get grpFiltersTitle => 'Filtres';

  @override
  String get grpFilterCentre => 'Centre';

  @override
  String get grpFilterMeets => 'Se réunit';

  @override
  String get grpOnlyWithPlaces => 'Seulement les groupes avec des places';

  @override
  String grpShowCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Afficher $count groupes',
      one: 'Afficher 1 groupe',
    );
    return '$_temp0';
  }

  @override
  String get grpMemberOf => 'Membre de';

  @override
  String get grpRequests => 'Demandes';

  @override
  String grpWaitingSent(String date) {
    return 'En attente · envoyée le $date';
  }

  @override
  String get grpMineEmpty => 'Vous n’êtes encore dans aucun groupe';

  @override
  String get grpMineEmptyBody =>
      'Trouvez-en un qui vous convient et demandez à le rejoindre.';

  @override
  String get grpFindMore => 'Trouver d’autres groupes';

  @override
  String get grpSeeRequest => 'Voir votre demande';

  @override
  String get grpAskToJoin => 'Demander à rejoindre';

  @override
  String get grpWatchOn => 'Nous vous préviendrons quand une place se libère.';

  @override
  String get grpWatchOff => 'Vous ne serez plus prévenu des places libres.';

  @override
  String grpFullOf(int count, int capacity) {
    return 'Complet · $count sur $capacity';
  }

  @override
  String get grpFullTitle => 'Ce groupe est complet pour le moment';

  @override
  String get grpFullBody =>
      'Quand une place se libère, l’équipe peut ajouter des membres. Suivez-le et nous vous préviendrons.';

  @override
  String get grpWatching =>
      'Nous vous préviendrons une fois quand une place se libère.';

  @override
  String get grpStopWatching => 'Ne plus me prévenir';

  @override
  String get grpWatch => 'Prévenez-moi quand une place se libère';

  @override
  String get grpSimilar => 'Groupes similaires avec des places';

  @override
  String get grpMembersLabel => 'Membres';

  @override
  String get grpLedBy => 'Animé par';

  @override
  String get grpLeaderReplies =>
      'Un responsable lit chaque demande et répond en général sous une semaine.';

  @override
  String get grpCalendarFailed => 'Impossible d’ouvrir votre agenda.';

  @override
  String get grpOpenFailed => 'Impossible de l’ouvrir. Veuillez réessayer.';

  @override
  String get grpOptions => 'Options du groupe';

  @override
  String grpMemberSince(String month) {
    return 'Membre depuis $month';
  }

  @override
  String get grpNextMeeting => 'Prochaine rencontre';

  @override
  String get grpNoNextMeeting =>
      'Le responsable communiquera la prochaine date.';

  @override
  String get grpAddToCalendar => 'Ajouter à l’agenda';

  @override
  String grpFromLeader(String date) {
    return 'Du responsable · $date';
  }

  @override
  String get grpFromLeaderPlain => 'Du responsable';

  @override
  String get grpWhatsApp => 'Groupe WhatsApp';

  @override
  String get grpMembersButton => 'Membres';

  @override
  String get grpMembersPrivacy =>
      'Seuls les prénoms et les centres des membres sont visibles entre eux.';

  @override
  String grpJoinTitle(String name) {
    return 'Rejoindre $name ?';
  }

  @override
  String get grpJoinSeesName => 'Le responsable voit votre nom et votre centre';

  @override
  String get grpJoinHearBack =>
      'Vous aurez une réponse dans l’app, en général sous une semaine';

  @override
  String get grpJoinWithdraw =>
      'Vous pouvez la retirer tant qu’elle est en attente';

  @override
  String get grpYourNote => 'Votre message';

  @override
  String get grpAddNote => '+ Ajouter un message au responsable (facultatif)';

  @override
  String get grpEditNote => 'Modifier votre message';

  @override
  String get grpSendRequest => 'Envoyer la demande';

  @override
  String get grpNoteTitle => 'Message au responsable';

  @override
  String get grpDone => 'Terminé';

  @override
  String get grpNoteIntro =>
      'Dites-en un peu sur vous ou sur ce qui vous donne envie de rejoindre le groupe. Restez bref.';

  @override
  String get grpNoteHint => 'Écrivez votre message';

  @override
  String get grpNoteSeenBy =>
      'Visible uniquement par les responsables du groupe';

  @override
  String grpCounter(int count, int max) {
    return '$count / $max';
  }

  @override
  String get grpIdeas => 'Idées';

  @override
  String get grpIdeaNew => 'Je suis nouveau à la JCF.';

  @override
  String get grpIdeaFriend => 'Un ami m’a invité.';

  @override
  String get grpIdeaHelp => 'Je peux aider à animer.';

  @override
  String get grpSeeMine => 'Voir mes groupes';

  @override
  String get grpKeepBrowsing => 'Continuer à parcourir';

  @override
  String get grpSentTitle => 'Demande envoyée';

  @override
  String grpSentBody(String name) {
    return 'Les responsables de $name l’examineront bientôt. Nous vous communiquerons leur réponse ici, dans l’app.';
  }

  @override
  String get grpRequestTitle => 'Votre demande';

  @override
  String get grpWithdrawn => 'Demande retirée.';

  @override
  String get grpWithdraw => 'Retirer la demande';

  @override
  String get grpAskAgain => 'Redemander';

  @override
  String get grpOpenGroup => 'Ouvrir le groupe';

  @override
  String get grpWaitingLeader => 'En attente du responsable';

  @override
  String get grpStepSent => 'Demande envoyée';

  @override
  String get grpStepReviewing => 'Le responsable examine';

  @override
  String get grpStepReviewingWhen => 'En général sous une semaine';

  @override
  String get grpStepIn => 'Vous êtes membre';

  @override
  String get grpStepInWhen => 'Nous vous préviendrons';

  @override
  String get grpDeclinedKind =>
      'Ce n’est pas un jugement sur vous. Les responsables refusent pour des raisons pratiques : niveau, taille ou horaires.';

  @override
  String get grpYouMightLike => 'Vous aimerez peut-être';

  @override
  String get grpNoRequest => 'Vous n’avez pas demandé à rejoindre ce groupe.';

  @override
  String grpLeaveTitle(String name) {
    return 'Quitter $name ?';
  }

  @override
  String get grpLeaveStop =>
      'Vous ne recevrez plus les messages du groupe ni les rappels de rencontre.';

  @override
  String get grpLeavePlace =>
      'Votre place pourra revenir à quelqu’un qui attend.';

  @override
  String get grpLeaveBack =>
      'Pour revenir, il faudra redemander à rejoindre le groupe.';

  @override
  String get grpLeaveWhatsApp =>
      'Le groupe WhatsApp est à part. Quittez-le dans WhatsApp si vous le souhaitez.';

  @override
  String get grpLeave => 'Quitter le groupe';

  @override
  String get grpStay => 'Rester';

  @override
  String grpLeft(String name) {
    return 'Vous avez quitté $name.';
  }

  @override
  String get grpMembersOnly =>
      'Seuls les membres voient qui fait partie de ce groupe.';

  @override
  String grpMemberYou(String name) {
    return '$name (vous)';
  }

  @override
  String get grpErrorFull => 'Ce groupe vient d’être complet.';

  @override
  String get grpErrorAlreadyMember => 'Vous êtes déjà membre de ce groupe.';

  @override
  String get grpErrorAlreadyRequested =>
      'Votre demande est déjà chez le responsable.';

  @override
  String get grpErrorGeneric => 'Un problème est survenu. Veuillez réessayer.';

  @override
  String get volTitle => 'Bénévolat';

  @override
  String get volIntro =>
      'Donnez de votre temps aux centres, à la ferme et aux retraites.';

  @override
  String get volSignInTitle => 'Connectez-vous pour faire du bénévolat';

  @override
  String get volSignInBody =>
      'L’inscription aux créneaux est réservée aux membres et étudiants de la JCF. Nouveau ? Le formulaire bénévole du site est ouvert à tous.';

  @override
  String get volThisYear => 'Cette année';

  @override
  String get volNextShift => 'Prochain créneau';

  @override
  String get volNone => 'Aucun pour l’instant';

  @override
  String volHoursLong(String hours) {
    return '$hours heures';
  }

  @override
  String volHoursShort(String hours) {
    return '$hours h';
  }

  @override
  String get volNeedsHelpSoon => 'Besoin d’aide bientôt';

  @override
  String get volAll => 'Tout';

  @override
  String get volNothingSoon => 'Rien d’urgent pour le moment.';

  @override
  String get volSeeAllRoles => 'Voir toutes les façons d’aider';

  @override
  String get volMyActivities => 'Mes activités';

  @override
  String get volLogHours => 'Saisir des heures';

  @override
  String get volOpportunities => 'Missions';

  @override
  String get volCatRetreat => 'Retraite';

  @override
  String get volCatFarm => 'Ferme';

  @override
  String get volCatCentre => 'Centre';

  @override
  String get volCatOnline => 'En ligne';

  @override
  String get volNoRoles => 'Aucune mission ici pour l’instant.';

  @override
  String get volCheckNeeded => 'Validation requise';

  @override
  String volPeopleNeeded(int count) {
    return '$count recherchés';
  }

  @override
  String volDaysOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dates ouvertes',
      one: '1 date ouverte',
    );
    return '$_temp0';
  }

  @override
  String get volNoDays => 'Aucune date ouverte';

  @override
  String get volChooseDay => 'Choisir une date';

  @override
  String get volNoDaysOpen => 'Aucune date ouverte pour le moment';

  @override
  String get volTransportOffered => 'transport proposé';

  @override
  String get volGoodForAnyone => 'Ouvert à tous, sans expérience';

  @override
  String volGoodForAge(int age) {
    return 'À partir de $age ans, sans expérience';
  }

  @override
  String get volApprovalNote =>
      'Un coordinateur confirme chaque inscription à cette mission avant qu’elle soit validée.';

  @override
  String get volWhichDays => 'Quelles dates vous conviennent ?';

  @override
  String get volChooseOneOrMore => 'Choisissez-en une ou plusieurs.';

  @override
  String get volYoureGoing => 'Vous y allez';

  @override
  String get volYoureWaiting => 'En attente';

  @override
  String get volFull => 'Complet';

  @override
  String get volOpen => 'Ouvert';

  @override
  String volPlaces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places',
      one: '1 place',
    );
    return '$_temp0';
  }

  @override
  String get volNeedTransport => 'J’ai besoin d’un transport';

  @override
  String get volChooseDays => 'Choisissez vos dates';

  @override
  String volSignUpFor(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'M’inscrire pour $count dates',
      one: 'M’inscrire pour 1 date',
    );
    return '$_temp0';
  }

  @override
  String get volThanks => 'Merci';

  @override
  String volThanksName(String name) {
    return 'Merci, $name';
  }

  @override
  String volDownFor(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vous êtes inscrit pour $count dates.',
      one: 'Vous êtes inscrit pour une date.',
    );
    return '$_temp0';
  }

  @override
  String volSeeYouThere(String name) {
    return '$name vous y attendra.';
  }

  @override
  String volWaitingConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Le coordinateur confirmera bientôt vos $count dates ; nous vous préviendrons.',
      one:
          'Le coordinateur confirmera bientôt votre date ; nous vous préviendrons.',
    );
    return '$_temp0';
  }

  @override
  String get volRemindDayBefore => 'Nous vous le rappellerons la veille.';

  @override
  String get volSeeActivities => 'Retrouvez vos créneaux dans Mes activités.';

  @override
  String get volPhoneTime =>
      'Les heures sont affichées dans le fuseau horaire de votre téléphone.';

  @override
  String volAddToCalendar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ajouter les $count à l’agenda',
      one: 'Ajouter à l’agenda',
    );
    return '$_temp0';
  }

  @override
  String get volDone => 'Terminé';

  @override
  String get volCalendarFailed => 'Impossible d’ouvrir votre agenda.';

  @override
  String get volFindMore => 'Trouver d’autres façons d’aider';

  @override
  String get volComingUp => 'À venir';

  @override
  String volComingUpCount(int count) {
    return 'À venir ($count)';
  }

  @override
  String get volDoneTab => 'Passés';

  @override
  String get volNoUpcoming => 'Aucun créneau à venir.';

  @override
  String get volNoPast => 'Aucun créneau passé pour l’instant.';

  @override
  String get volStatusConfirmed => 'Confirmé';

  @override
  String get volStatusWaiting => 'En attente du coordinateur';

  @override
  String get volStatusDeclined => 'Non confirmé';

  @override
  String get volStatusCancelled => 'Annulé';

  @override
  String get volYourShift => 'Votre créneau';

  @override
  String get volCantCome => 'Je ne peux pas venir';

  @override
  String get volCantComeTitle => 'Vous ne pouvez pas venir ?';

  @override
  String get volCantComeBody =>
      'Votre place reviendra à quelqu’un d’autre. Merci de nous prévenir.';

  @override
  String get volKeepMyPlace => 'Garder ma place';

  @override
  String get volFreePlace => 'Libérer ma place';

  @override
  String get volCancelled =>
      'C’est fait. Votre place est libre pour quelqu’un d’autre.';

  @override
  String get volPendingNote =>
      'Le coordinateur n’a pas encore confirmé cette date. Nous vous préviendrons.';

  @override
  String volHoursRecorded(String hours) {
    return '$hours heures enregistrées. Merci.';
  }

  @override
  String get volThisTime => 'Cette fois';

  @override
  String get volBring => 'À apporter';

  @override
  String get volSeatSaved => 'Une place vous est réservée';

  @override
  String get volMap => 'Plan';

  @override
  String get volCall => 'Appeler';

  @override
  String get volWhatDidYouDo => 'Qu’avez-vous fait ?';

  @override
  String get volWhatHint => 'p. ex. Accueil du dimanche';

  @override
  String get volWhatRequired => 'Indiquez ce que vous avez fait.';

  @override
  String get volDate => 'Date';

  @override
  String get volHoursLabel => 'Heures';

  @override
  String get volFewerHours => 'Moins d’heures';

  @override
  String get volMoreHours => 'Plus d’heures';

  @override
  String get volNoteOptional => 'Une courte note (facultatif)';

  @override
  String get volNoteHint =>
      'p. ex. Accueil des nouveaux et installation des chaises';

  @override
  String get volHoursConfirmNote =>
      'Un coordinateur confirmera ces heures. Les créneaux pris dans l’app sont enregistrés automatiquement.';

  @override
  String get volSendForConfirmation => 'Envoyer pour confirmation';

  @override
  String get volHoursSent => 'Envoyé. Elles compteront une fois confirmées.';

  @override
  String get volHoursTitle => 'Heures';

  @override
  String volYourService(int year) {
    return 'Votre service en $year';
  }

  @override
  String get volWaitingForConfirmation => 'En attente de confirmation';

  @override
  String get volNoHours => 'Aucune heure cette année pour l’instant';

  @override
  String get volNoHoursBody =>
      'Les créneaux pris sont enregistrés quand le coordinateur les marque comme faits.';

  @override
  String get volWaitingNotCounted =>
      'Les heures en attente de confirmation ne sont pas encore comptées.';

  @override
  String get volFromShift => 'de votre créneau';

  @override
  String get volLoggedByYou => 'saisi par vous';

  @override
  String get volConfirmed => 'Confirmé';

  @override
  String get volWaiting => 'En attente';

  @override
  String volAcross(String days, String places) {
    return 'sur $days, dans $places';
  }

  @override
  String volDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
    );
    return '$_temp0';
  }

  @override
  String volPlacesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lieux',
      one: '1 lieu',
    );
    return '$_temp0';
  }

  @override
  String get volThankYouQuote =>
      '« Merci pour les tomates, les chaises et l’accueil. Chaque heure compte. »';

  @override
  String get volTeam => 'L’équipe bénévole de la JCF';

  @override
  String get volLoadError => 'Impossible de charger. Vérifiez votre connexion.';

  @override
  String get volNotFound => 'Ce n’est plus disponible.';

  @override
  String get volErrorFull =>
      'L’une de ces dates vient d’être complète. Veuillez choisir à nouveau.';

  @override
  String get volErrorTooYoung =>
      'Cette mission est réservée à des bénévoles plus âgés.';

  @override
  String get volErrorAlready => 'Vous êtes déjà inscrit à l’une de ces dates.';

  @override
  String get volErrorClosed => 'L’une de ces dates n’est plus ouverte.';

  @override
  String get volErrorStarted => 'Ce créneau a déjà commencé.';

  @override
  String get volErrorHours => 'Saisissez entre ½ et 12 heures.';

  @override
  String get volErrorDate => 'Choisissez une date dans les 90 derniers jours.';

  @override
  String get volErrorGeneric => 'Un problème est survenu. Veuillez réessayer.';

  @override
  String get tmTitle => 'Témoignages';

  @override
  String get tmAll => 'Tous';

  @override
  String get tmThemePeace => 'Paix';

  @override
  String get tmThemePractice => 'Pratique';

  @override
  String get tmThemeFamily => 'Famille';

  @override
  String get tmThemeGratitude => 'Gratitude';

  @override
  String get tmThemeOther => 'Autre';

  @override
  String get tmShareYours => 'Partager le vôtre';

  @override
  String get tmMineTitle => 'Mes témoignages';

  @override
  String get tmEmpty => 'Aucun témoignage ici pour l’instant.';

  @override
  String get tmAMember => 'Un membre';

  @override
  String tmSharedOn(String date) {
    return 'partagé le $date';
  }

  @override
  String get tmHealthNote => 'Une expérience personnelle, pas un avis médical.';

  @override
  String get tmLoadError =>
      'Impossible de charger les témoignages. Vérifiez votre connexion.';

  @override
  String get tmNotFound => 'Ce témoignage n’est plus disponible.';

  @override
  String get tmShareTitle => 'Partager un témoignage';

  @override
  String get tmSignInTitle => 'Connectez-vous pour partager un témoignage';

  @override
  String get tmSignInBody =>
      'Tout le monde peut lire les témoignages. Partager le vôtre est réservé aux membres et étudiants de la JCF.';

  @override
  String get tmContinue => 'Continuer';

  @override
  String get tmTitleLabel => 'Un titre';

  @override
  String get tmTitleHint => 'p. ex. La patience est revenue chez nous';

  @override
  String tmTitleTooLong(int max) {
    return 'Le titre doit faire moins de $max caractères.';
  }

  @override
  String get tmBodyLabel => 'Que s’est-il passé ?';

  @override
  String get tmBodyHint => 'Racontez avec vos propres mots';

  @override
  String get tmDraftSaved => 'Brouillon enregistré';

  @override
  String tmCounter(String count, String max) {
    return '$count / $max';
  }

  @override
  String get tmBodyTooShort =>
      'Écrivez un peu plus, au moins une ou deux phrases.';

  @override
  String get tmThemeLabel => 'Thème';

  @override
  String get tmNoPhotosYet =>
      'Les photos ne peuvent pas encore être ajoutées dans l’app. Ce sont vos mots qui comptent.';

  @override
  String get tmBeforeYouSend => 'Avant d’envoyer';

  @override
  String get tmSendForReview => 'Envoyer pour relecture';

  @override
  String get tmEdit => 'Modifier';

  @override
  String get tmShowNameAs => 'Afficher mon nom ainsi';

  @override
  String get tmNameShortHint => 'Prénom, initiale et centre';

  @override
  String get tmNameFullHint => 'Nom complet';

  @override
  String get tmNameNoneHint => 'Aucun nom affiché';

  @override
  String get tmAlsoWebsite => 'Aussi sur le site de la JCF';

  @override
  String get tmAlsoWebsiteHint => 'Et dans les documents imprimés de la JCF';

  @override
  String get tmConsentNote =>
      'En envoyant, vous acceptez que la JCF le publie dans l’app comme indiqué ci-dessus. Un éditeur lit chaque témoignage et peut le raccourcir. Vous verrez toute modification avant la publication, et vous pourrez le retirer à tout moment.';

  @override
  String get tmSentTitle => 'Merci de votre partage';

  @override
  String get tmSentBody =>
      'Un éditeur le lira sous une semaine. Nous vous dirons quand il sera publié, ou si nous souhaitons proposer une modification.';

  @override
  String get tmBackToFeed => 'Retour aux témoignages';

  @override
  String get tmShareAnother => 'En partager un autre';

  @override
  String get tmMineEmpty => 'Vous n’avez pas encore partagé de témoignage.';

  @override
  String get tmToday => 'Aujourd’hui';

  @override
  String tmSentOn(String date) {
    return 'Envoyé le $date';
  }

  @override
  String get tmStatusWaiting => 'En attente de relecture';

  @override
  String get tmStatusInReview => 'En relecture';

  @override
  String get tmStatusAnswer => 'Votre réponse est attendue';

  @override
  String get tmStatusPublished => 'Publié';

  @override
  String get tmStatusDeclined => 'Non publié';

  @override
  String get tmStatusWithdrawn => 'Retiré';

  @override
  String get tmLineSuggested => 'L’éditeur a proposé une version plus courte.';

  @override
  String get tmLineWaiting => 'Un éditeur le lira sous une semaine.';

  @override
  String tmLinePublished(String name) {
    return 'Dans l’app · affiché comme $name';
  }

  @override
  String tmLinePublishedWeb(String name) {
    return 'Dans l’app et sur le site · affiché comme $name';
  }

  @override
  String get tmLineDeclined =>
      'Un éditeur a décidé de ne pas le publier cette fois.';

  @override
  String get tmLineWithdrawn =>
      'Vous l’avez retiré. Il n’est affiché nulle part.';

  @override
  String get tmYourTestimony => 'Votre témoignage';

  @override
  String tmFromEditor(String note) {
    return 'De l’éditeur : « $note »';
  }

  @override
  String get tmSuggested => 'Proposé';

  @override
  String get tmWhatYouWrote => 'Ce que vous avez écrit';

  @override
  String get tmApprovePublish => 'Approuver et publier';

  @override
  String get tmKeepMine => 'Garder ma version';

  @override
  String get tmWithdraw => 'Retirer';

  @override
  String get tmPublishedNow => 'Publié. Merci de votre partage.';

  @override
  String get tmKeptMine =>
      'Votre version est conservée. L’éditeur va la relire.';

  @override
  String get tmWithdrawTitle => 'Retirer ce témoignage ?';

  @override
  String get tmWithdrawBody =>
      'Il ne sera plus affiché dans l’app ni sur le site.';

  @override
  String get tmKeepIt => 'Le garder';

  @override
  String get tmWithdrawn => 'Retiré.';

  @override
  String get tmEditorSaid => 'L’éditeur a écrit';

  @override
  String get tmSeeInApp => 'Le voir dans l’app';

  @override
  String get tmErrorBody => 'Écrivez entre 20 et 2 000 caractères.';

  @override
  String get tmErrorTitle => 'Donnez-lui un titre court.';

  @override
  String get tmErrorClosed => 'Ce témoignage est clos.';

  @override
  String get tmErrorGeneric => 'Un problème est survenu. Veuillez réessayer.';

  @override
  String get gvTitle => 'Donner';

  @override
  String get gvHomeIntro =>
      'Vos dons gardent les centres ouverts, font grandir la ferme et portent l’enseignement jusqu’aux gens.';

  @override
  String get gvGiveNow => 'Donner maintenant';

  @override
  String get gvGiveMonthly => 'Donner chaque mois';

  @override
  String get gvFeatured => 'À la une';

  @override
  String get gvAllCauses => 'Toutes les causes';

  @override
  String get gvSeeAll => 'Tout voir ›';

  @override
  String get gvNeededMost => 'Là où c’est le plus utile';

  @override
  String get gvNeededMostSub => 'La fondation décide';

  @override
  String get gvMyGiving => 'Mes dons';

  @override
  String gvThisYear(String amount) {
    return '$amount cette année';
  }

  @override
  String get gvGuestHint =>
      'Tout le monde peut donner. Connectez-vous pour garder votre historique et vos reçus au même endroit.';

  @override
  String gvRaised(String amount) {
    return '$amount collectés';
  }

  @override
  String gvPercentOf(int percent, String goal) {
    return '$percent % de $goal';
  }

  @override
  String gvRaisedOf(String raised, String goal) {
    return '$raised sur $goal';
  }

  @override
  String get gvGoalReached => 'Objectif atteint · merci';

  @override
  String get gvOngoing => 'En continu';

  @override
  String gvOngoingWith(String impact) {
    return 'En continu · $impact';
  }

  @override
  String get gvCauses => 'Causes';

  @override
  String get gvChooseCause => 'Où doit-il aller ?';

  @override
  String get gvAll => 'Toutes';

  @override
  String get gvNoCauses => 'Aucune cause pour le moment.';

  @override
  String get gvGiveToCause => 'Donner à cette cause';

  @override
  String gvGiversCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count donateurs',
      one: '1 donateur',
      zero: 'Aucun donateur pour l’instant',
    );
    return '$_temp0';
  }

  @override
  String gvOfGoalGivers(String goal, String givers) {
    return 'sur $goal · $givers';
  }

  @override
  String get gvLatestUpdate => 'Dernières nouvelles';

  @override
  String gvLatestUpdateOn(String date) {
    return 'Dernières nouvelles · $date';
  }

  @override
  String gvStepOf(int step, int total) {
    return '$step sur $total';
  }

  @override
  String get gvChooseAmount => 'Choisissez un montant';

  @override
  String gvContinueWith(String amount) {
    return 'Continuer · $amount';
  }

  @override
  String get gvGivingTo => 'Don pour';

  @override
  String get gvChange => 'Modifier';

  @override
  String get gvOneTime => 'Une fois';

  @override
  String get gvMonthly => 'Chaque mois';

  @override
  String get gvOneTimeLower => 'Une fois';

  @override
  String get gvMonthlyCardOnly =>
      'Les dons mensuels nécessitent une carte. Paystack la conserve en sécurité ; la JCF ne la voit jamais. Le mobile money ne peut pas être débité automatiquement.';

  @override
  String get gvAmount => 'Montant';

  @override
  String get gvOther => 'Autre';

  @override
  String gvOtherLabel(String currency) {
    return 'Montant en $currency';
  }

  @override
  String gvAmountError(String min, String max) {
    return 'Saisissez un montant entre $min et $max.';
  }

  @override
  String gvImpactLine(String amount, String impact) {
    return '$amount : $impact.';
  }

  @override
  String get gvDetailsTitle => 'Où devons-nous envoyer votre reçu ?';

  @override
  String get gvYourName => 'Votre nom';

  @override
  String get gvEmail => 'E-mail';

  @override
  String get gvPhoneOptional => 'Téléphone (facultatif, pour un reçu par SMS)';

  @override
  String get gvNameError => 'Saisissez votre nom.';

  @override
  String get gvEmailError => 'Saisissez un e-mail pour le reçu.';

  @override
  String get gvPhoneError => 'Saisissez un numéro valide ou laissez vide.';

  @override
  String get gvAnonymous => 'Donner anonymement';

  @override
  String get gvAnonymousSub =>
      'Votre nom n’apparaîtra dans aucune liste de donateurs';

  @override
  String get gvAreYouMember => 'Vous êtes membre ?';

  @override
  String get gvSignInInstead =>
      'Connectez-vous pour remplir ceci et garder votre historique';

  @override
  String get gvContinue => 'Continuer';

  @override
  String get gvSignIn => 'Se connecter';

  @override
  String get gvReviewTitle => 'Vérifiez votre don';

  @override
  String gvGiveAmount(String amount) {
    return 'Donner $amount';
  }

  @override
  String get gvReceiptTo => 'Reçu envoyé à';

  @override
  String get gvShownAs => 'Affiché comme';

  @override
  String get gvAnonymousName => 'Anonyme';

  @override
  String get gvStepReceipt => 'Préparation de votre reçu';

  @override
  String get gvStepMonthly => 'Mise en place de votre don mensuel';

  @override
  String get gvThankYou => 'Merci';

  @override
  String gvThankYouName(String name) {
    return 'Merci, $name';
  }

  @override
  String gvSuccessBody(String amount, String cause) {
    return 'Vos $amount font désormais partie de $cause. Votre reçu est prêt.';
  }

  @override
  String gvSuccessBodyGeneral(String amount) {
    return 'Vos $amount iront là où c’est le plus utile. Votre reçu est prêt.';
  }

  @override
  String gvReceiptNumberIs(String number) {
    return 'Reçu $number';
  }

  @override
  String gvNowPercent(int percent) {
    return 'Désormais $percent % de l’objectif';
  }

  @override
  String get gvMakeMonthly => 'En faire un don mensuel ?';

  @override
  String gvAmountOnDay(String amount, String day) {
    return '$amount $day de chaque mois';
  }

  @override
  String gvOrdinalDay(int day, String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'one': 'le 1er',
      'other': 'le $day',
    });
    return '$_temp0';
  }

  @override
  String gvDayChip(int day, String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'one': '1er',
      'other': '$day',
    });
    return '$_temp0';
  }

  @override
  String get gvSetUp => 'Mettre en place';

  @override
  String get gvViewReceipt => 'Voir le reçu';

  @override
  String get gvDone => 'Terminé';

  @override
  String get gvMonthlyTitle => 'Partenariat mensuel';

  @override
  String gvPerMonth(String amount) {
    return '$amount / mois';
  }

  @override
  String get gvAddCardStart => 'Ajouter une carte et commencer';

  @override
  String get gvPartnerTitle => 'Vous êtes partenaire mensuel';

  @override
  String gvPartnerBody(String name, String amount, String date) {
    return 'Merci, $name. Vos premiers $amount sont passés, et le prochain don aura lieu le $date.';
  }

  @override
  String gvPartnerBodyNoDate(String name, String amount) {
    return 'Merci, $name. Vos premiers $amount sont passés.';
  }

  @override
  String get gvPartnerNotStartedTitle =>
      'Votre don est passé, mais le don mensuel n’a pas démarré';

  @override
  String gvPartnerNotStartedBody(String amount) {
    return 'Vos $amount sont enregistrés avec leur reçu. Cette carte ne peut pas être débitée automatiquement chaque mois. Vous pouvez réessayer avec une autre carte.';
  }

  @override
  String get gvEachMonth => 'Chaque mois';

  @override
  String get gvCard => 'Carte';

  @override
  String get gvReceipts => 'Reçus';

  @override
  String get gvReceiptsEachMonth => 'Dans Mes dons chaque mois';

  @override
  String get gvManagePartnership => 'Gérer le partenariat';

  @override
  String get gvReceipt => 'Reçu';

  @override
  String get gvShare => 'Partager';

  @override
  String get gvSavePdf => 'Enregistrer le PDF';

  @override
  String get gvShareFailed =>
      'Impossible d’ouvrir le partage. Veuillez réessayer.';

  @override
  String get gvPdfFailed => 'Le PDF n’a pas pu être créé. Veuillez réessayer.';

  @override
  String gvReceiptShareText(
    String number,
    String amount,
    String cause,
    String date,
  ) {
    return 'Reçu Jan Cosmic Foundation $number : $amount pour $cause, $date.';
  }

  @override
  String get gvPaid => 'Payé';

  @override
  String get gvReceiptNo => 'N° de reçu';

  @override
  String get gvDate => 'Date';

  @override
  String get gvCause => 'Cause';

  @override
  String get gvFrom => 'De';

  @override
  String get gvPaidBy => 'Payé par';

  @override
  String get gvPaymentRef => 'Réf. de paiement';

  @override
  String get gvReceiptFoot =>
      'Jan Cosmic Foundation · pour vos archives. Merci pour votre générosité.';

  @override
  String get gvForYourRecords => 'Pour vos archives.';

  @override
  String get gvMethodCash => 'Espèces';

  @override
  String gvMethodAtCentre(String method, String centre) {
    return '$method à $centre';
  }

  @override
  String get gvViaApp => 'Dans l’app';

  @override
  String get gvStatusCompleted => 'Effectué';

  @override
  String get gvStatusRecorded => 'Enregistré';

  @override
  String get gvStatusRefunded => 'Remboursé';

  @override
  String get gvStatusActive => 'Actif';

  @override
  String get gvStatusPaused => 'En pause';

  @override
  String get gvMonthlyPartnership => 'Partenariat mensuel';

  @override
  String get gvLiveGiving => 'Dons en direct';

  @override
  String gvLiveGivingDuring(String title) {
    return 'Don en direct · $title';
  }

  @override
  String gvGroupWithCount(String label, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$label ($count dons)',
    );
    return '$_temp0';
  }

  @override
  String get gvPlansIntro =>
      'Un don régulier chaque mois permet à la fondation de prévoir. Modifiez-le ou arrêtez-le quand vous voulez.';

  @override
  String get gvPlansIntroShort => 'Modifiable ou annulable à tout moment';

  @override
  String gvAlreadyPartner(String amount) {
    return 'Vous donnez déjà $amount chaque mois. Merci.';
  }

  @override
  String get gvOwnAmount => 'Choisir votre montant';

  @override
  String get gvMonthlySignInTitle => 'Connectez-vous pour donner chaque mois';

  @override
  String get gvMonthlySignInBody =>
      'Un partenariat mensuel est lié à votre compte, pour que vous puissiez le modifier, le mettre en pause ou l’arrêter à tout moment.';

  @override
  String get gvEdit => 'Modifier';

  @override
  String get gvGoesTo => 'Pour';

  @override
  String get gvDayOfMonth => 'Jour du mois';

  @override
  String gvFirstTodayThen(String day, String date) {
    return 'Premier don aujourd’hui, puis $day de chaque mois. Prochain : $date.';
  }

  @override
  String get gvCancelAnyTime =>
      'Vous serez averti après chaque don. Annulez à tout moment dans Mes dons.';

  @override
  String get gvNoPartnership => 'Aucun partenariat mensuel';

  @override
  String get gvNoPartnershipBody => 'Commencez-en un quand vous voulez.';

  @override
  String get gvChangedAmount => 'Montant modifié à partir du prochain don.';

  @override
  String get gvChangedCause => 'Cause modifiée.';

  @override
  String get gvChangedDay => 'Jour modifié.';

  @override
  String get gvPaused => 'En pause. Il reprendra tout seul.';

  @override
  String get gvResumed => 'Votre don mensuel a repris.';

  @override
  String get gvCancelled => 'Annulé. Plus aucun don ne sera prélevé.';

  @override
  String gvPausedUntil(String date, String cause) {
    return 'En pause jusqu’au $date · $cause';
  }

  @override
  String gvNextGiftLine(String date, String cause) {
    return 'Prochain don le $date · $cause';
  }

  @override
  String gvPartnerSince(String date, int count, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Partenaire depuis le $date · $count dons · $total',
      one: 'Partenaire depuis le $date · 1 don · $total',
    );
    return '$_temp0';
  }

  @override
  String get gvLastGiftFailed =>
      'Votre dernier don mensuel n’est pas passé. Changez de carte pour continuer.';

  @override
  String get gvChangeAmount => 'Modifier le montant';

  @override
  String get gvFromNextGift => 'À partir du prochain don';

  @override
  String get gvChangeCause => 'Changer de cause';

  @override
  String get gvChangeCardOrDate => 'Changer de carte ou de date';

  @override
  String get gvPause => 'Mettre en pause';

  @override
  String get gvPauseSub => 'Pour 1, 2 ou 3 mois';

  @override
  String get gvResumeNow => 'Reprendre maintenant';

  @override
  String get gvResumeSub => 'Le prochain don aura lieu à votre date habituelle';

  @override
  String get gvCancelMonthly => 'Annuler le don mensuel';

  @override
  String get gvSave => 'Enregistrer';

  @override
  String get gvChangeCard => 'Changer de carte';

  @override
  String get gvChangeCardNote =>
      'La carte se change sur la page de Paystack. La JCF ne la voit jamais.';

  @override
  String get gvPauseTitle => 'Mettre votre don mensuel en pause';

  @override
  String get gvPauseBody =>
      'Aucun don n’est prélevé pendant la pause. Il reprend tout seul.';

  @override
  String gvMonthsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mois',
      one: '1 mois',
    );
    return '$_temp0';
  }

  @override
  String gvPauseFor(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pause de $count mois',
      one: 'Pause d’1 mois',
    );
    return '$_temp0';
  }

  @override
  String get gvCancelTitle => 'Annuler votre don mensuel ?';

  @override
  String get gvCancelBody =>
      'Plus aucun don ne sera prélevé après aujourd’hui. Vos dons passés et vos reçus restent dans Mes dons.';

  @override
  String get gvNeedBreak =>
      'Besoin d’une pause plutôt ? Vous pouvez faire une pause de 1, 2 ou 3 mois et il reprendra tout seul.';

  @override
  String get gvPauseInstead => 'Mettre en pause à la place';

  @override
  String get gvWhyOptional => 'Pouvez-vous nous dire pourquoi ? (facultatif)';

  @override
  String get gvReasonMoney => 'Budget serré';

  @override
  String get gvReasonAnotherWay => 'Je donne autrement';

  @override
  String get gvReasonCard => 'Carte changée';

  @override
  String get gvReasonOther => 'Autre';

  @override
  String get gvCancelConfirm => 'Annuler le don mensuel';

  @override
  String get gvKeepGiving => 'Continuer à donner';

  @override
  String get gvMineSignInTitle => 'Connectez-vous pour voir vos dons';

  @override
  String get gvMineSignInBody =>
      'Chaque don lié à vous est conservé ici avec son reçu : dans l’app, sur le site ou dans un centre.';

  @override
  String gvGivenIn(String year) {
    return 'Donné en $year';
  }

  @override
  String gvGiftsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dons',
      one: '1 don',
      zero: 'Aucun don',
    );
    return '$_temp0';
  }

  @override
  String gvCausesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count causes',
      one: '1 cause',
    );
    return '$_temp0';
  }

  @override
  String gvGiftsToCauses(String gifts, String causes) {
    return '$gifts pour $causes';
  }

  @override
  String gvYearSummaryLink(String year) {
    return 'Récapitulatif $year ›';
  }

  @override
  String gvYearSummaryTitle(String year) {
    return 'Récapitulatif $year';
  }

  @override
  String get gvRecentGifts => 'Dons récents';

  @override
  String get gvAllLink => 'Tout ›';

  @override
  String get gvNoGiftsYet => 'Aucun don pour l’instant';

  @override
  String gvMonthlyNextLine(String amount, String date) {
    return '$amount · prochain le $date';
  }

  @override
  String gvMonthlyPausedLine(String amount, String date) {
    return '$amount · en pause jusqu’au $date';
  }

  @override
  String get gvHistory => 'Historique';

  @override
  String get gvAllCausesFilter => 'Toutes les causes';

  @override
  String get gvNoGiftsFound => 'Aucun don ici';

  @override
  String get gvGift => 'Don';

  @override
  String gvToOnDate(String cause, String date) {
    return 'pour $cause · $date';
  }

  @override
  String get gvRefundedNote =>
      'Ce don a été remboursé par le service financier.';

  @override
  String get gvGiven => 'Donné';

  @override
  String get gvGivenOneTime => 'Dans l’app · une fois';

  @override
  String get gvGivenMonthly => 'Partenariat mensuel · carte';

  @override
  String get gvGivenLive => 'Pendant un direct';

  @override
  String get gvGivenRecorded => 'Enregistré par le bureau';

  @override
  String get gvSomethingWrong =>
      'Un problème avec ce don ? Contactez le service financier.';

  @override
  String gvYearRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get gvTotalGiven => 'Total donné';

  @override
  String gvTotalGivenBy(String name) {
    return 'Total donné par $name';
  }

  @override
  String gvYearGiftsNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dons · chaque numéro de reçu figure sur le PDF.',
      one: '1 don · son numéro de reçu figure sur le PDF.',
    );
    return '$_temp0';
  }

  @override
  String get gvYearNotFinal =>
      'Le récapitulatif de l’année est définitif à partir du 1er janvier. Celui-ci sera mis à jour d’ici là.';

  @override
  String get gvEmailIt => 'Me l’envoyer par e-mail';

  @override
  String gvEmailedTo(String email) {
    return 'Envoyé à $email.';
  }

  @override
  String get gvEmailFailed =>
      'L’e-mail n’a pas pu être envoyé. Veuillez réessayer.';

  @override
  String get gvErrorPaystack =>
      'Paystack est injoignable. Rien n’a été modifié. Veuillez réessayer.';

  @override
  String get gvErrorAlreadyPartner =>
      'Vous avez déjà un partenariat mensuel. Vous pouvez le modifier dans Gérer.';

  @override
  String get gvErrorCauseClosed =>
      'Cette cause ne reçoit plus de dons. Veuillez en choisir une autre.';

  @override
  String get gvErrorGeneric => 'Un problème est survenu. Veuillez réessayer.';

  @override
  String get shEyebrow => 'De la ferme d’Aburi';

  @override
  String get shSearchHint => 'Chercher miel, tisanes, riz…';

  @override
  String shCartLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Panier, $count articles',
      one: 'Panier, 1 article',
      zero: 'Panier vide',
    );
    return '$_temp0';
  }

  @override
  String get shHarvestTitle => 'La récolte de la semaine est arrivée';

  @override
  String get shHarvestSub => 'Préparé à la commande · retrait ou livraison';

  @override
  String get shCategories => 'Catégories';

  @override
  String get shSeeAll => 'Tout voir';

  @override
  String get shPopular => 'Populaire cette semaine';

  @override
  String shAddToCart(String title) {
    return 'Ajouter $title au panier';
  }

  @override
  String shAdded(String title) {
    return '$title est dans votre panier';
  }

  @override
  String get shViewCart => 'Voir le panier';

  @override
  String get shEmptyShop => 'La boutique se remplit. Revenez bientôt.';

  @override
  String get shMyOrdersLink => 'Mes commandes';

  @override
  String shItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articles',
      one: '1 article',
    );
    return '$_temp0';
  }

  @override
  String shPickupOnlySuffix(String items) {
    return '$items · retrait uniquement';
  }

  @override
  String shProductsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count produits',
      one: '1 produit',
    );
    return '$_temp0';
  }

  @override
  String get shFilter => 'Filtrer';

  @override
  String shSortChip(String sort) {
    return 'Tri : $sort';
  }

  @override
  String get shOutOfStock => 'Épuisé';

  @override
  String get shNoProductsMatch => 'Aucun produit ne correspond à ces filtres.';

  @override
  String get shSortPopular => 'Populaires';

  @override
  String get shSortNewest => 'Nouveautés';

  @override
  String get shSortPriceLow => 'Prix croissant';

  @override
  String get shSortPriceHigh => 'Prix décroissant';

  @override
  String get shFilterTitle => 'Filtrer et trier';

  @override
  String get shClearAll => 'Tout effacer';

  @override
  String get shSortBy => 'Trier par';

  @override
  String get shPrice => 'Prix';

  @override
  String shPriceUnder(String amount) {
    return 'Moins de $amount';
  }

  @override
  String shPriceBetween(String low, String high) {
    return '$low–$high';
  }

  @override
  String shPriceOver(String amount) {
    return 'Plus de $amount';
  }

  @override
  String get shInStockOnly => 'En stock uniquement';

  @override
  String get shCanBeDelivered => 'Peut être livré';

  @override
  String get shCanBeDeliveredSub => 'Masque les articles à retirer uniquement';

  @override
  String shShowProducts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Afficher $count produits',
      one: 'Afficher 1 produit',
      zero: 'Aucun produit',
    );
    return '$_temp0';
  }

  @override
  String get shClearSearch => 'Effacer la recherche';

  @override
  String get shRecent => 'Récent';

  @override
  String shResultsFor(int count, String query) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count résultats pour « $query »',
      one: '1 résultat pour « $query »',
      zero: 'Aucun résultat pour « $query »',
    );
    return '$_temp0';
  }

  @override
  String shDeliveryOrPickup(String size) {
    return '$size · livraison ou retrait';
  }

  @override
  String shSizePickupOnly(String size) {
    return '$size · retrait uniquement';
  }

  @override
  String shOutOfStockBack(String note) {
    return 'Épuisé · $note';
  }

  @override
  String get shAskShopNote =>
      'Vous ne trouvez pas quelque chose ? Demandez à la boutique, nous vous dirons quand il revient.';

  @override
  String get shSearchStart => 'Cherchez dans la boutique par nom ou catégorie.';

  @override
  String get shSearchEmpty =>
      'Essayez un autre mot ou parcourez les catégories.';

  @override
  String shPhotoOf(int index, int total) {
    return '$index / $total';
  }

  @override
  String shGalleryCount(int index, int total) {
    return '$index sur $total';
  }

  @override
  String get shCloseGallery => 'Fermer la galerie';

  @override
  String get shOpenGallery => 'Ouvrir les photos';

  @override
  String get shInStock => 'En stock';

  @override
  String shOnlyLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Plus que $count',
      one: 'Plus qu’un',
    );
    return '$_temp0';
  }

  @override
  String get shDeliveryInfo =>
      'Livraison à Accra, Tema et Kumasi, ou retrait dans un centre';

  @override
  String get shPickupOnlyInfo =>
      'Produits frais : retrait dans un centre uniquement, pour qu’ils restent frais';

  @override
  String get shQuantity => 'Quantité';

  @override
  String get shFewer => 'Moins';

  @override
  String get shMore => 'Plus';

  @override
  String shAddToCartPrice(String price) {
    return 'Ajouter au panier · $price';
  }

  @override
  String get shSizeLabel => 'Format';

  @override
  String shPhotoOfProduct(String title) {
    return 'Photo de $title';
  }

  @override
  String get shCart => 'Panier';

  @override
  String get shRemove => 'Retirer';

  @override
  String get shSubtotal => 'Sous-total';

  @override
  String get shDelivery => 'Livraison';

  @override
  String get shNextStep => 'Étape suivante';

  @override
  String shCheckoutPrice(String price) {
    return 'Commander · $price';
  }

  @override
  String shOnlyLeftCart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Plus que $count. Réduisez la quantité pour continuer.',
      one: 'Plus qu’un. Réduisez la quantité pour continuer.',
      zero: 'Épuisé. Retirez-le pour continuer.',
    );
    return '$_temp0';
  }

  @override
  String get shUnavailable =>
      'N’est plus en boutique. Retirez-le pour continuer.';

  @override
  String get shPricesUpdated => 'La boutique a mis à jour les prix.';

  @override
  String get shRepriceFailed =>
      'Impossible de vérifier les prix du jour. Vérifiez votre connexion et réessayez.';

  @override
  String get shTryAgain => 'Réessayer';

  @override
  String shQuantityOf(String title, int count) {
    return 'Quantité de $title : $count';
  }

  @override
  String get shCartEmptyTitle => 'Votre panier est vide';

  @override
  String get shCartEmptyBody =>
      'Miel, tisanes, céréales et produits frais de la ferme d’Aburi vous attendent.';

  @override
  String get shBrowseShop => 'Parcourir la boutique';

  @override
  String get shBuyAgain => 'Acheter à nouveau';

  @override
  String shBoughtIn(String price, String month) {
    return '$price · acheté en $month';
  }

  @override
  String get shCheckout => 'Commande';

  @override
  String shStepOf(int step, int total) {
    return '$step sur $total';
  }

  @override
  String get shHowReach => 'Comment souhaitez-vous la recevoir ?';

  @override
  String get shDeliverToMe => 'Me faire livrer';

  @override
  String shZoneFee(String fee, String name) {
    return '$fee à $name';
  }

  @override
  String shWorkingDays(int min, int max) {
    return '$min à $max jours ouvrés';
  }

  @override
  String get shPickUpAtCentre => 'Retirer dans un centre';

  @override
  String shPickupFreeAt(String places) {
    return 'Gratuit · $places';
  }

  @override
  String get shReadyNextDay => 'Prêt le jour ouvré suivant';

  @override
  String get shFreshNoteNone =>
      'Les produits frais, comme les paniers de légumes et les œufs, sont à retirer uniquement pour rester frais. Votre panier n’en contient pas.';

  @override
  String get shFreshNoteSome =>
      'Votre panier contient des produits frais, à retirer uniquement pour rester frais. Choisissez le retrait, ou retirez-les pour faire livrer le reste.';

  @override
  String get shOutsideCities =>
      'Hors de ces villes ? Choisissez le retrait dans le centre le plus proche.';

  @override
  String get shContinue => 'Continuer';

  @override
  String get shDeliveryAddress => 'Adresse de livraison';

  @override
  String get shName => 'Nom';

  @override
  String get shPhone => 'Téléphone';

  @override
  String get shEmail => 'E-mail pour votre reçu';

  @override
  String get shRegion => 'Région';

  @override
  String get shArea => 'Quartier';

  @override
  String get shHouseStreet => 'Maison et rue';

  @override
  String get shLandmark => 'Point de repère';

  @override
  String get shLandmarkHint => 'aide le livreur à vous trouver';

  @override
  String get shGps => 'GhanaPost GPS';

  @override
  String get shOptional => 'facultatif';

  @override
  String shDeliveryTo(String area) {
    return 'Livraison à $area';
  }

  @override
  String get shSaveNextTime => 'Enregistrer pour la prochaine fois';

  @override
  String get shErrName => 'Saisissez votre nom.';

  @override
  String get shErrPhone => 'Saisissez un numéro où vous joindre.';

  @override
  String get shErrEmail => 'Saisissez un e-mail pour le reçu.';

  @override
  String get shErrRegion => 'Choisissez une région où nous livrons.';

  @override
  String get shErrArea => 'Saisissez votre quartier.';

  @override
  String get shErrStreet => 'Saisissez la maison et la rue.';

  @override
  String get shErrGps =>
      'Saisissez une adresse GhanaPost GPS comme GA-123-4567, ou laissez vide.';

  @override
  String get shPickupCentre => 'Centre de retrait';

  @override
  String get shYourCentre => 'Votre centre';

  @override
  String shReadyDesk(String date, String hours) {
    return 'Prêt le $date · comptoir ouvert $hours';
  }

  @override
  String shPickupNote(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'Nous vous enverrons un code de retrait par SMS quand ce sera prêt. Les commandes sont gardées $days jours au comptoir.',
      one:
          'Nous vous enverrons un code de retrait par SMS quand ce sera prêt. Les commandes sont gardées 1 jour au comptoir.',
    );
    return '$_temp0';
  }

  @override
  String get shYourDetails => 'Vos coordonnées';

  @override
  String get shNoPickupCentres =>
      'Aucun centre n’accepte de retraits pour le moment. Réessayez plus tard.';

  @override
  String get shChooseCentre => 'Choisissez un centre.';

  @override
  String get shReviewOrder => 'Vérifier la commande';

  @override
  String get shTotal => 'Total';

  @override
  String shDeliveryLine(String area) {
    return 'Livraison · $area';
  }

  @override
  String get shPickupLine => 'Retrait';

  @override
  String get shFree => 'Gratuit';

  @override
  String get shChange => 'Modifier';

  @override
  String shArrives(String range) {
    return 'Arrivée $range';
  }

  @override
  String shReadyOn(String date) {
    return 'Prêt le $date';
  }

  @override
  String get shPayWith => 'Payer avec';

  @override
  String get shPaySecure => 'Paiement sécurisé par Paystack.';

  @override
  String shPayAmount(String amount) {
    return 'Payer $amount';
  }

  @override
  String get shErrOutOfStock =>
      'Certains articles ont été épuisés pendant votre commande. Votre panier montre ce qui reste.';

  @override
  String get shErrPriceChanged =>
      'Les prix ont changé. Vérifiez le nouveau total avant de payer.';

  @override
  String get shErrFresh =>
      'Les produits frais sont à retirer uniquement. Choisissez le retrait ou retirez-les du panier.';

  @override
  String get shErrNoZone =>
      'Nous ne livrons pas encore dans cette région. Choisissez plutôt le retrait dans un centre.';

  @override
  String get shErrGeneric => 'Un problème est survenu. Veuillez réessayer.';

  @override
  String get shStepFarm => 'Envoi de votre commande à la ferme';

  @override
  String get shOrderPlaced => 'Commande passée';

  @override
  String shThanksName(String name) {
    return 'Merci, $name. La ferme prépare votre commande.';
  }

  @override
  String get shThanks => 'Merci. La ferme prépare votre commande.';

  @override
  String get shOrderLabel => 'Commande';

  @override
  String get shArrivesLabel => 'Arrivée';

  @override
  String get shReadyLabel => 'Prêt';

  @override
  String get shToLabel => 'À';

  @override
  String get shAtLabel => 'Où';

  @override
  String get shPaidLabel => 'Payé';

  @override
  String get shTextWhenOut =>
      'Nous vous enverrons un SMS quand elle partira en livraison.';

  @override
  String get shTextWhenReady =>
      'Nous vous enverrons votre code de retrait quand elle sera prête.';

  @override
  String get shTrackOrder => 'Suivre la commande';

  @override
  String get shKeepShopping => 'Continuer mes achats';

  @override
  String get shViewOrder => 'Voir la commande';

  @override
  String shHeldUntil(String time) {
    return 'Vos articles sont réservés jusqu’à $time, puis retournent en rayon. Votre panier et vos coordonnées de livraison sont enregistrés.';
  }

  @override
  String shHeldMinutes(int minutes) {
    return 'Vos articles sont réservés $minutes minutes, puis retournent en rayon. Votre panier et vos coordonnées de livraison sont enregistrés.';
  }

  @override
  String get shHoldExpired =>
      'Le délai de réservation est écoulé et vos articles sont retournés en rayon. Revenez à votre panier pour recommencer.';

  @override
  String get shSoldOutAfterPay =>
      'Votre paiement est arrivé, mais un article venait d’être épuisé. La boutique vous remboursera intégralement par le même moyen de paiement.';

  @override
  String get shMyOrders => 'Mes commandes';

  @override
  String get shOnTheWay => 'En cours';

  @override
  String get shEarlier => 'Plus anciennes';

  @override
  String shOrderMeta(String date, String items, String how) {
    return '$date · $items · $how';
  }

  @override
  String get shHowDelivery => 'livraison';

  @override
  String get shHowPickup => 'retrait';

  @override
  String get shSoldOutMeta => 'épuisé après paiement';

  @override
  String get shStatusPending => 'En attente de paiement';

  @override
  String get shStatusPaid => 'Payée';

  @override
  String get shStatusPacked => 'Préparée';

  @override
  String get shStatusReady => 'Prête à retirer';

  @override
  String get shStatusOut => 'En livraison';

  @override
  String get shStatusDelivered => 'Livrée';

  @override
  String get shStatusCollected => 'Retirée';

  @override
  String get shStatusExpired => 'Non payée';

  @override
  String get shStatusCancelled => 'Annulée';

  @override
  String get shStatusRefundDue => 'Remboursement en cours';

  @override
  String get shStatusRefunded => 'Remboursée';

  @override
  String get shNoOrdersTitle => 'Aucune commande';

  @override
  String get shNoOrdersBody =>
      'Quand vous achèterez chez JCF Organic, vos commandes, codes de retrait et reçus seront ici.';

  @override
  String get shVisitShop => 'Visiter la boutique';

  @override
  String get shNoOrdersNote =>
      'Commandé sur le site ? Connectez-vous avec le même e-mail ou téléphone et elles apparaîtront ici.';

  @override
  String get shPickupCode => 'Code de retrait';

  @override
  String shShowCode(String date) {
    return 'Montrez-le au comptoir de la boutique. À retirer avant le $date.';
  }

  @override
  String get shAwaitingCode =>
      'Votre code de retrait s’affichera ici quand la commande sera prête.';

  @override
  String get shDirections => 'Itinéraire';

  @override
  String shPaidVia(String method) {
    return 'Payé · $method';
  }

  @override
  String get shReceipt => 'Reçu';

  @override
  String get shGetHelp => 'Obtenir de l’aide';

  @override
  String get shSomeoneElse =>
      'Quelqu’un d’autre vient la chercher ? Il lui suffit du code et de votre nom.';

  @override
  String get shCancelOrder => 'Annuler la commande';

  @override
  String get shCancelTitle => 'Annuler cette commande ?';

  @override
  String get shCancelBody =>
      'Elle peut être annulée tant que la ferme ne l’a pas préparée. Une commande payée est remboursée intégralement par le même moyen de paiement.';

  @override
  String get shCancelKeep => 'Garder la commande';

  @override
  String get shCancelled => 'Commande annulée.';

  @override
  String get shCancelTooLate =>
      'La ferme a déjà préparé cette commande : elle ne peut plus être annulée ici. Utilisez Obtenir de l’aide.';

  @override
  String get shRefundNote =>
      'La boutique rembourse intégralement cette commande par le même moyen de paiement.';

  @override
  String shRefundedOn(String date) {
    return 'Remboursée le $date.';
  }

  @override
  String get shDeliverTo => 'Livrer à';

  @override
  String get shOrderNotFound =>
      'Commande introuvable sur cet appareil. Connectez-vous avec l’e-mail de la commande pour la voir.';

  @override
  String get shTrackTitle => 'Suivi de commande';

  @override
  String get shArrivingToday => 'Arrive aujourd’hui';

  @override
  String shArrivingRange(String range) {
    return 'Arrivée $range';
  }

  @override
  String shToAddress(String address) {
    return 'À $address';
  }

  @override
  String shAtCentre(String centre) {
    return 'Au $centre';
  }

  @override
  String shRiderOnWay(String name) {
    return '$name est en route';
  }

  @override
  String shRiderCalls(String name) {
    return '$name appellera avant d’arriver';
  }

  @override
  String get shCallRider => 'Appeler le livreur';

  @override
  String get shStepPlaced => 'Commande passée';

  @override
  String get shStepPaid => 'Paiement confirmé';

  @override
  String get shStepPacked => 'Préparée à la ferme';

  @override
  String get shStepOut => 'En livraison';

  @override
  String get shStepDelivered => 'Livrée';

  @override
  String get shStepReady => 'Prête à retirer';

  @override
  String get shStepCollected => 'Retirée';

  @override
  String get shStepNext => 'À venir';

  @override
  String get shNoLiveMap =>
      'L’équipe indique chaque étape au fur et à mesure. Il n’y a pas de carte en direct ; le livreur appelle avant d’arriver.';

  @override
  String get shStepDone => 'Fait';

  @override
  String get shStepNow => 'En cours';

  @override
  String get shReceiptKind => 'JCF Organic · reçu de vente';

  @override
  String get shReceiptNo => 'Reçu n°';

  @override
  String get shPaidBy => 'Payé par';

  @override
  String get shPaymentRef => 'Réf. de paiement';

  @override
  String shOrderOn(String reference, String date) {
    return '$reference · $date';
  }

  @override
  String get shShare => 'Partager';

  @override
  String get shSavePdf => 'Enregistrer le PDF';

  @override
  String get shReceiptFoot =>
      'Un achat chez JCF Organic. Ce n’est pas un don : il ne compte pas dans Mes dons.';

  @override
  String shReceiptShareText(
    String number,
    String amount,
    String reference,
    String date,
  ) {
    return 'Reçu de vente JCF Organic $number : $amount pour la commande $reference, $date.';
  }

  @override
  String get shShareFailed =>
      'Impossible d’ouvrir le partage. Veuillez réessayer.';

  @override
  String get shPdfFailed => 'Impossible d’obtenir le PDF. Veuillez réessayer.';

  @override
  String get shReceiptNotReady =>
      'Le reçu est disponible une fois le paiement confirmé.';

  @override
  String get shLoadError => 'Impossible de charger la boutique';

  @override
  String shDateRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get pfClose => 'Fermer';

  @override
  String get pfEdit => 'Modifier';

  @override
  String pfChangePhotoFor(String name) {
    return 'Photo de profil de $name. Changer la photo';
  }

  @override
  String pfStudentLevel(int level) {
    return 'Étudiant · Niveau $level';
  }

  @override
  String pfStudentLevelLong(int level) {
    return 'Étudiant, niveau $level';
  }

  @override
  String get pfPersonalInfo => 'Informations personnelles';

  @override
  String get pfPersonalInfoSub => 'Nom, date de naissance, profession';

  @override
  String get pfContactInfo => 'Coordonnées';

  @override
  String get pfPreferredCentre => 'Centre préféré';

  @override
  String get pfStatusTitle => 'Adhésion et statut d’étudiant';

  @override
  String get pfNoStatus => 'Défini par le bureau';

  @override
  String get pfActivitySub => 'Inscriptions, commandes, dons et plus';

  @override
  String get pfChangesTitle => 'Modifications du profil';

  @override
  String get pfChangesSub => 'Les modifications envoyées au bureau';

  @override
  String pfPendingNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modifications attendent le bureau. Touchez pour les voir.',
      one: '1 modification attend le bureau. Touchez pour la voir.',
    );
    return '$_temp0';
  }

  @override
  String get pfCardWorksOffline => 'Fonctionne hors ligne';

  @override
  String pfCardRowSub(String number) {
    return '$number · fonctionne hors ligne';
  }

  @override
  String get pfPhotoTitle => 'Photo de profil';

  @override
  String get pfPhotoNote =>
      'Votre photo figure sur votre carte de membre, le bureau la vérifie donc d’abord. Regardez l’objectif, sans chapeau ni lunettes de soleil, sans filtre.';

  @override
  String get pfPhotosUnavailable =>
      'Les photos de profil ne sont pas encore ouvertes. Votre carte affiche vos initiales en attendant.';

  @override
  String get pfTakePhoto => 'Prendre une photo';

  @override
  String get pfChoosePhoto => 'Choisir parmi vos photos';

  @override
  String get pfRemovePhoto => 'Supprimer la photo';

  @override
  String get pfCancel => 'Annuler';

  @override
  String get pfRemovePhotoTitle => 'Supprimer votre photo ?';

  @override
  String get pfRemovePhotoBody =>
      'Elle disparaît tout de suite de votre profil et de votre carte. Votre carte affichera vos initiales.';

  @override
  String get pfPhotoRemoved => 'Photo supprimée';

  @override
  String get pfPhotoAdded => 'Nouvelle photo ajoutée à vos modifications';

  @override
  String get pfReviewChanges => 'Vérifier les modifications';

  @override
  String pfReviewChangesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vérifier $count modifications',
      one: 'Vérifier 1 modification',
    );
    return '$_temp0';
  }

  @override
  String pfOptionalLabel(String label) {
    return '$label (facultatif)';
  }

  @override
  String get pfFieldWaiting =>
      'Une modification attend la vérification du bureau';

  @override
  String get pfOfficeChecks =>
      'Le bureau vérifie les modifications avant qu’elles apparaissent, en général sous 2 jours ouvrés.';

  @override
  String get pfOfficeOnlyNote =>
      'Les noms des parents, la religion et la façon dont vous avez connu JCF sont gérés par le bureau. Demandez à votre centre de les modifier.';

  @override
  String get pfPhoto => 'Photo de profil';

  @override
  String get pfNewPhotoInChanges => 'Nouvelle photo dans vos modifications';

  @override
  String get pfPhotoOptional => 'Facultative · vérifiée par le bureau';

  @override
  String get pfChange => 'Changer';

  @override
  String get pfGender => 'Genre';

  @override
  String get pfFemale => 'Femme';

  @override
  String get pfMale => 'Homme';

  @override
  String get pfDateOfBirth => 'Date de naissance';

  @override
  String get pfFullName => 'Nom complet';

  @override
  String get pfProfession => 'Profession';

  @override
  String get pfResidence => 'Lieu de résidence';

  @override
  String get pfHometown => 'Ville d’origine';

  @override
  String get pfCountry => 'Pays';

  @override
  String get pfPhone => 'Téléphone';

  @override
  String get pfOtherPhone => 'Autre téléphone';

  @override
  String get pfEmail => 'E-mail';

  @override
  String get pfPhoneNote =>
      'Votre centre peut vous joindre à ce numéro. Vous vous connectez avec votre e-mail.';

  @override
  String get pfSignInWithThis => 'vous vous connectez avec';

  @override
  String get pfVerified => 'Vérifié';

  @override
  String pfEmailConfirmedNote(String email) {
    return 'Nouvel e-mail $email confirmé. Il change une fois approuvé par le bureau.';
  }

  @override
  String get pfEmailCodeNote =>
      'Pour le changer, nous enverrons d’abord un code au nouvel e-mail.';

  @override
  String get pfChangeEmail => 'Changer l’e-mail de connexion';

  @override
  String get pfLeaderContact => 'Le responsable du centre peut me contacter';

  @override
  String get pfLeaderContactSub =>
      'Téléphone et e-mail visibles par le responsable de votre centre';

  @override
  String get pfErrInvalidEmail =>
      'Saisissez une adresse e-mail comme nom@exemple.com.';

  @override
  String get pfEmailConfirmed =>
      'E-mail confirmé. Vérifiez vos modifications pour l’envoyer.';

  @override
  String get pfEmailChangeIntro =>
      'Vous vous connectez avec votre e-mail. Nous enverrons un code à la nouvelle adresse pour vérifier qu’elle est à vous ; le bureau approuve ensuite la modification.';

  @override
  String get pfEmailChangeIntroNow =>
      'Vous vous connectez avec votre e-mail. Nous enverrons un code à la nouvelle adresse pour vérifier qu’elle est à vous ; il change dès que vous saisissez le code.';

  @override
  String pfEmailChanged(String email) {
    return 'Vous vous connectez désormais avec $email. Vos autres appareils ont été déconnectés.';
  }

  @override
  String get pfNewEmail => 'Nouvel e-mail';

  @override
  String pfCodeSentTo(String destination) {
    return 'Nous avons envoyé un code à 6 chiffres à $destination. Il expire dans 10 minutes.';
  }

  @override
  String get pfCode => 'Code';

  @override
  String get pfSendCode => 'Envoyer le code';

  @override
  String get pfConfirmCode => 'Confirmer le code';

  @override
  String get pfUseAnotherEmail => 'Utiliser un autre e-mail';

  @override
  String get pfSearchCentres => 'Rechercher un centre';

  @override
  String get pfNoCentresFound =>
      'Aucun centre ne correspond à cette recherche.';

  @override
  String get pfNoCentre => 'Pas encore de centre';

  @override
  String get pfFollowOnline => 'Je suis en ligne';

  @override
  String get pfCentreMoveNote =>
      'Vous changez de centre ? Le bureau vous présentera au nouveau responsable une fois la demande approuvée.';

  @override
  String get pfCurrent => 'Actuel';

  @override
  String get pfSent => 'Envoyé au bureau';

  @override
  String pfSendChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Envoyer $count modifications',
      one: 'Envoyer 1 modification',
    );
    return '$_temp0';
  }

  @override
  String get pfNoChangesTitle => 'Rien à envoyer pour l’instant';

  @override
  String get pfNoChangesBody =>
      'Modifiez d’abord vos informations, puis revenez ici pour les envoyer au bureau.';

  @override
  String get pfBackToProfile => 'Retour à mon profil';

  @override
  String get pfReviewIntro =>
      'Elles partent ensemble au bureau. Rien ne change avant leur approbation.';

  @override
  String get pfNoteForOffice => 'Note pour le bureau';

  @override
  String get pfUndo => 'Annuler';

  @override
  String pfUndoField(String field) {
    return 'Annuler la modification de $field';
  }

  @override
  String pfWasValue(String value) {
    return 'Avant : $value';
  }

  @override
  String get pfInitialsOnly => 'Initiales seulement';

  @override
  String get pfNewPhoto => 'Nouvelle photo';

  @override
  String get pfNotGiven => 'Non renseigné';

  @override
  String get pfNoRequestsTitle => 'Aucune modification envoyée';

  @override
  String get pfNoRequestsBody =>
      'Quand vous modifiez vos informations, vous pouvez suivre ici la vérification du bureau.';

  @override
  String get pfEarlier => 'Plus tôt';

  @override
  String get pfWithdrawTitle => 'Retirer cette demande ?';

  @override
  String get pfWithdrawBody =>
      'Les modifications en attente ne seront pas vérifiées. Votre profil garde ses informations actuelles.';

  @override
  String get pfKeepIt => 'La garder';

  @override
  String get pfWithdraw => 'Retirer';

  @override
  String get pfWithdrawn => 'Demande retirée';

  @override
  String pfSentOn(String date) {
    return 'Envoyé le $date · vérifié en général sous 2 jours ouvrés';
  }

  @override
  String get pfShowsCurrentUntil =>
      'Votre profil affiche vos informations actuelles d’ici là.';

  @override
  String pfSentOnPlain(String date) {
    return 'Envoyé le $date';
  }

  @override
  String pfBeforeAfter(String before, String after) {
    return '$before → $after';
  }

  @override
  String pfNotApprovedField(String field) {
    return '$field non approuvé :';
  }

  @override
  String get pfNoReasonGiven => 'Demandez la raison à votre centre.';

  @override
  String get pfSendNewPhoto => 'Envoyer une nouvelle photo';

  @override
  String pfYourNote(String note) {
    return 'Votre note : « $note »';
  }

  @override
  String get pfWithdrawRequest => 'Retirer cette demande';

  @override
  String get pfWaiting => 'En attente';

  @override
  String get pfApproved => 'Approuvé';

  @override
  String get pfNotApproved => 'Non approuvé';

  @override
  String get pfWithdrawnBadge => 'Retiré';

  @override
  String get pfActive => 'Actif';

  @override
  String get pfInactive => 'Inactif';

  @override
  String pfOnRecordSince(String date) {
    return 'enregistré depuis $date';
  }

  @override
  String get pfMemberOpens1 =>
      'Enseignements et rediffusions réservés aux membres';

  @override
  String get pfMemberOpens2 =>
      'Questions-réponses en direct et programmes des membres';

  @override
  String get pfMemberOpens3 => 'Groupes du centre et bénévolat';

  @override
  String pfLevel(int level) {
    return 'Niveau $level';
  }

  @override
  String pfLevelProgress(String title, int done, int total) {
    return '$title · $done leçons sur $total';
  }

  @override
  String pfStudentOpens1(int level) {
    return 'Leçons et pratiques du niveau $level';
  }

  @override
  String get pfStudentOpens1Plain => 'Les leçons et pratiques de votre niveau';

  @override
  String get pfStudentOpens2 =>
      'Séances avec les enseignants réservées aux étudiants';

  @override
  String get pfNoStatusBody =>
      'Vous n’êtes pas encore enregistré comme membre ou étudiant. C’est le bureau qui le définit.';

  @override
  String get pfStatusSetByOffice =>
      'Le statut est défini par le bureau. Une erreur, selon vous ?';

  @override
  String get pfContactYourCentre => 'Contactez votre centre';

  @override
  String get pfWhatItOpens => 'Ce que cela ouvre dans l’application';

  @override
  String pfCardOfflineNote(String date) {
    return 'Vous êtes hors ligne. Voici la carte enregistrée sur votre téléphone, mise à jour le $date.';
  }

  @override
  String get pfShowQr => 'Afficher mon code QR';

  @override
  String get pfQrStopped =>
      'Le code de votre carte ne fonctionne pas pour le moment. Contactez votre centre pour en obtenir un nouveau.';

  @override
  String get pfCardInactive =>
      'Votre adhésion n’est pas active, la carte n’a donc pas de code. Contactez votre centre en cas d’erreur.';

  @override
  String get pfStatus => 'Statut';

  @override
  String get pfLastUpdated => 'Dernière mise à jour';

  @override
  String get pfOffline => 'Hors ligne';

  @override
  String get pfSavedOnPhone => 'Enregistrée sur ce téléphone';

  @override
  String get pfCardValidNote =>
      'La carte n’est valable que dans l’application. Si votre statut change, elle se met à jour à votre prochaine connexion.';

  @override
  String get pfNumberOnItsWay => 'Numéro en cours d’attribution';

  @override
  String pfQrLabel(String name) {
    return 'Code QR de membre de $name';
  }

  @override
  String get pfNewCodeTitle => 'Obtenir un nouveau code ?';

  @override
  String get pfNewCodeBody =>
      'Votre ancien code QR cesse de fonctionner tout de suite, y compris toute copie qui en aurait été faite.';

  @override
  String get pfGetNewCode => 'Obtenir un nouveau code';

  @override
  String get pfNewCodeDone => 'Nouveau code prêt. L’ancien ne fonctionne plus.';

  @override
  String get pfQrTitle => 'Code QR de membre';

  @override
  String get pfQrUnavailable => 'Pas de code QR pour le moment';

  @override
  String get pfFullScreen => 'Afficher en plein écran';

  @override
  String get pfUseItFor => 'À utiliser pour';

  @override
  String get pfUse1 => 'Vous enregistrer à votre centre';

  @override
  String get pfUse2 => 'Entrer aux programmes des membres';

  @override
  String get pfUse3 => 'Retirer vos commandes de la boutique';

  @override
  String get pfDontPost =>
      'Ne le publiez pas en ligne. Si vous pensez que quelqu’un l’a copié, obtenez un nouveau code.';

  @override
  String get pfBrightnessRaised => 'Luminosité augmentée';

  @override
  String get pfFoundationName => 'Jan Cosmic Foundation';

  @override
  String get pfWorksOfflineHold =>
      'Fonctionne hors ligne · tenez le téléphone immobile devant le scanner';

  @override
  String get pfKindRegistrations => 'Inscriptions';

  @override
  String get pfKindEvents => 'Événements';

  @override
  String get pfKindOrders => 'Commandes';

  @override
  String get pfKindGiving => 'Dons';

  @override
  String get pfKindDownloads => 'Téléchargements';

  @override
  String get pfKindLearning => 'Apprentissage';

  @override
  String get pfKindPractice => 'Pratique';

  @override
  String get pfKindVolunteering => 'Bénévolat';

  @override
  String pfActRegistered(String title) {
    return 'Inscrit à $title';
  }

  @override
  String pfActSignedUp(String title) {
    return 'Inscrit à $title';
  }

  @override
  String get pfActOrder => 'Commande passée à la boutique';

  @override
  String pfActGift(String title) {
    return 'Don pour $title';
  }

  @override
  String get pfActGiftGeneral => 'Don à JCF';

  @override
  String pfActDownloaded(String title) {
    return '$title téléchargé';
  }

  @override
  String pfActLevelDone(String title) {
    return '$title terminé';
  }

  @override
  String pfActLessonDone(String title) {
    return '$title terminé';
  }

  @override
  String get pfActPracticeSession => 'Séance de pratique';

  @override
  String get pfMediaVideo => 'Vidéo';

  @override
  String get pfMediaAudio => 'Audio';

  @override
  String pfSizeMb(int size) {
    return '$size Mo';
  }

  @override
  String pfMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String pfHoursLogged(String hours) {
    return '$hours heures enregistrées';
  }

  @override
  String get pfStatusConfirmed => 'Confirmé';

  @override
  String get pfStatusPending => 'En attente de paiement';

  @override
  String get pfStatusCancelled => 'Annulé';

  @override
  String get pfStatusWaitlisted => 'Sur liste d’attente';

  @override
  String pfTodayDate(String date) {
    return 'Aujourd’hui · $date';
  }

  @override
  String get pfYesterday => 'Hier';

  @override
  String get pfAll => 'Tout';

  @override
  String get pfActivityEmptyTitle => 'Rien pour l’instant';

  @override
  String get pfActivityEmptyBody =>
      'Vos inscriptions, commandes, dons, leçons et pratiques apparaîtront ici.';

  @override
  String get pfShowOlder => 'Afficher les plus anciens';

  @override
  String get pfActivity => 'Activité';

  @override
  String get pfActivityGoneTitle => 'Cette entrée n’est pas disponible';

  @override
  String get pfActivityGoneBody =>
      'Elle a peut-être été retirée de votre activité.';

  @override
  String get pfRemoveActivityTitle => 'Retirer de votre activité ?';

  @override
  String get pfRemoveActivityBody =>
      'Elle disparaît seulement de cette liste. Vos progrès et votre série la comptent toujours.';

  @override
  String get pfRemove => 'Retirer';

  @override
  String get pfRemovedFromActivity => 'Retiré de votre activité';

  @override
  String get pfWhen => 'Quand';

  @override
  String get pfLength => 'Durée';

  @override
  String get pfRecorded => 'Enregistré';

  @override
  String get pfRecordedInApp => 'Dans l’application';

  @override
  String get pfReference => 'Référence';

  @override
  String get pfAmount => 'Montant';

  @override
  String get pfHours => 'Heures';

  @override
  String get pfStarts => 'Début';

  @override
  String get pfThisWeek => 'Cette semaine';

  @override
  String pfSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séances',
      one: '1 séance',
    );
    return '$_temp0';
  }

  @override
  String get pfInARow => 'D’affilée';

  @override
  String pfDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
    );
    return '$_temp0';
  }

  @override
  String get pfOpenOriginal => 'Ouvrir la fiche complète';

  @override
  String get pfRemoveFromActivity => 'Retirer de mon activité';

  @override
  String get pfLoadError => 'Impossible de charger';

  @override
  String get pfLoadErrorBody => 'Vérifiez votre connexion et réessayez.';

  @override
  String get pfTryAgain => 'Réessayer';

  @override
  String get pfSignInTitle => 'Connectez-vous pour voir votre profil';

  @override
  String get pfSignInBody =>
      'Vos informations, votre carte de membre et votre activité sont liées à votre compte.';

  @override
  String get pfErrFieldPending =>
      'Cette information a déjà une modification en attente du bureau.';

  @override
  String get pfErrEmailInUse =>
      'Cet e-mail figure déjà sur une autre fiche. Demandez de l’aide à votre centre.';

  @override
  String get pfErrEmailNotVerified =>
      'Confirmez d’abord le nouvel e-mail avec son code.';

  @override
  String get pfErrInvalidCode => 'Ce code est incorrect ou a expiré.';

  @override
  String get pfErrTooManyAttempts => 'Trop d’essais. Demandez un nouveau code.';

  @override
  String pfErrInvalidValue(String field) {
    return 'Vérifiez le champ $field et réessayez.';
  }

  @override
  String get pfErrNothingChanged => 'Rien n’a changé.';

  @override
  String get pfErrPhoto =>
      'Cette photo n’a pas pu être utilisée. Essayez-en une autre.';

  @override
  String get pfErrNotPending => 'Le bureau a déjà vérifié cette demande.';

  @override
  String get pfErrGeneric => 'Un problème est survenu. Réessayez.';

  @override
  String get stateLoading => 'Chargement';

  @override
  String get stateStillLoading => 'Chargement en cours…';

  @override
  String get stateErrorTitle => 'Impossible de charger cette page';

  @override
  String get stateErrorBody => 'Vérifiez votre connexion et réessayez.';

  @override
  String get stateTryAgain => 'Réessayer';

  @override
  String get stateRetry => 'Réessayer';

  @override
  String get stateReportProblem => 'Signaler un problème';

  @override
  String get stateOfflineSaved =>
      'Hors ligne. Affichage d’une copie enregistrée.';

  @override
  String stateOfflineSavedAgo(String when) {
    return 'Hors ligne. Affichage d’une copie enregistrée. Dernière mise à jour : $when.';
  }

  @override
  String get stateNotDownloaded => 'Non téléchargé';

  @override
  String get stateNeedsConnection => 'Une connexion est nécessaire';

  @override
  String get stateNeedsConnectionBody =>
      'Ce contenu n’est pas enregistré sur ce téléphone. Connectez-vous pour l’ouvrir, ou téléchargez-le la prochaine fois.';

  @override
  String stateNeedsConnectionBodyNamed(String title) {
    return '$title n’est pas enregistré sur ce téléphone. Connectez-vous pour l’ouvrir, ou téléchargez-le la prochaine fois.';
  }

  @override
  String get stateOpenDownloads => 'Ouvrir mes téléchargements';

  @override
  String get stateNotAvailable => 'Non disponible';

  @override
  String get stateAccessDeniedTitle =>
      'Ce contenu n’est pas ouvert à votre compte';

  @override
  String get stateAccessDeniedBody =>
      'Votre accès a pris fin ou a été modifié par votre centre. Si c’est inattendu, il peut vous aider.';

  @override
  String get stateContactCentre => 'Contacter votre centre';

  @override
  String get stateGoBack => 'Retour';

  @override
  String get stateMembersEyebrow => 'Membres';

  @override
  String get stateStudentsEyebrow => 'Étudiants';

  @override
  String get stateMemberOnlyTitle => 'Réservé aux membres de la JCF';

  @override
  String get stateMemberOnlyBody =>
      'Ce contenu est réservé aux membres d’un centre JCF. Connectez-vous avec l’e-mail enregistré par votre centre.';

  @override
  String get stateFindCentre => 'Trouver un centre pour devenir membre';

  @override
  String get stateStudentOnlyTitle => 'Fait partie du parcours étudiant';

  @override
  String get stateStudentOnlyBody =>
      'Votre compte donne accès aux enseignements généraux. Ce contenu fait partie du parcours étudiant : renseignez-vous auprès de votre centre pour vous inscrire.';

  @override
  String stateStudentOnlyBodyNamed(String program) {
    return 'Votre compte donne accès aux enseignements généraux. Ce contenu fait partie du programme $program : renseignez-vous auprès de votre centre pour vous inscrire.';
  }

  @override
  String get stateAboutStudentPath => 'À propos du parcours étudiant';

  @override
  String get stateBackToPublic => 'Retour aux enseignements publics';

  @override
  String get statePaymentPending => 'Paiement en attente';

  @override
  String get statePaymentPendingTitle =>
      'Nous n’avons pas encore confirmé votre paiement';

  @override
  String get statePaymentPendingBody =>
      'Si vous l’avez effectué sur Paystack, rien n’est perdu : nous le confirmons automatiquement en quelques minutes.';

  @override
  String get stateReference => 'Référence';

  @override
  String get stateAmount => 'Montant';

  @override
  String get statePaidCheckNow => 'J’ai payé, vérifier maintenant';

  @override
  String get stateOpenPaystackAgain => 'Rouvrir Paystack';

  @override
  String get stateConfirmingPayment => 'Confirmation de votre paiement';

  @override
  String get stateKeepAppOpen =>
      'Veuillez garder l’application ouverte. Cela prend généralement quelques secondes.';

  @override
  String get stateScanQrTitle => 'Scanner un code QR';

  @override
  String get stateScanQrBody =>
      'Pour vous enregistrer à un programme ou vérifier un certificat, l’application a besoin de votre appareil photo. Il n’est utilisé que pendant le scan.';

  @override
  String get stateAllowCamera => 'Autoriser l’appareil photo';

  @override
  String get stateEnterCodeInstead => 'Saisir le code à la place';

  @override
  String get stateCameraOffTitle => 'L’accès à l’appareil photo est désactivé';

  @override
  String get stateCameraOffBody =>
      'Vous avez refusé l’accès à l’appareil photo, l’application ne peut donc plus le demander. Activez-le dans Réglages pour prendre une photo de profil ou scanner des codes.';

  @override
  String get stateCameraStep1 => 'Ouvrez Réglages, puis Jan Cosmic Foundation';

  @override
  String get stateCameraStep2 => 'Activez Appareil photo';

  @override
  String get stateOpenSettings => 'Ouvrir les réglages';

  @override
  String get stateChoosePhotosInstead => 'Choisir dans les photos';

  @override
  String get stateSaveToPhotosTitle => 'Enregistrer dans vos photos ?';

  @override
  String get stateSaveToPhotosBody =>
      'L’application a besoin d’une autorisation pour l’ajouter à votre photothèque. Elle ne lit jamais vos photos existantes.';

  @override
  String get stateAllowAndSave => 'Autoriser et enregistrer';

  @override
  String get stateShareInstead => 'Partager à la place';

  @override
  String get stateShare => 'Partager';

  @override
  String get stateShareWhatsApp => 'WhatsApp';

  @override
  String get stateCopyLink => 'Copier le lien';

  @override
  String get stateLinkCopied => 'Lien copié';

  @override
  String get stateShareCard => 'Carte à partager';

  @override
  String get stateSave => 'Enregistrer';

  @override
  String get stateMoreOptions => 'Plus d’options';

  @override
  String get stateKeep => 'Conserver';

  @override
  String get stGroupLanguage => 'Langue';

  @override
  String get stGroupNotifications => 'Notifications';

  @override
  String get stGroupMedia => 'Médias';

  @override
  String get stGroupPrivacyAbout => 'Confidentialité et à propos';

  @override
  String get stAppLanguage => 'Langue de l’application';

  @override
  String get stContentLanguages => 'Langues des contenus';

  @override
  String get stNotifications => 'Notifications';

  @override
  String get stPracticeReminders => 'Rappels de pratique';

  @override
  String get stOff => 'Désactivé';

  @override
  String stRemindersOn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count activés',
      one: '1 activé',
    );
    return '$_temp0';
  }

  @override
  String get stQuality => 'Qualité des téléchargements';

  @override
  String get stOfflineDownloads => 'Téléchargements hors ligne';

  @override
  String get stWifiOnly => 'Wi-Fi uniquement';

  @override
  String get stAnyNetwork => 'Wi-Fi et données mobiles';

  @override
  String get stStorage => 'Stockage';

  @override
  String get stDeleteDownloads => 'Supprimer les contenus téléchargés';

  @override
  String get stDataPrivacy => 'Données et confidentialité';

  @override
  String get stTerms => 'Conditions d’utilisation';

  @override
  String get stPrivacyPolicy => 'Politique de confidentialité';

  @override
  String get stAbout => 'À propos de la JCF';

  @override
  String get stContactSupport => 'Contact et assistance';

  @override
  String get stHelp => 'Aide et assistance';

  @override
  String get stAppVersion => 'Version de l’application';

  @override
  String get stSignOut => 'Se déconnecter';

  @override
  String get stSaveFailed =>
      'L’enregistrement a échoué. Vérifiez votre connexion et réessayez.';

  @override
  String get stDone => 'Terminé';

  @override
  String get stWhatOthersSee => 'Ce que voient les autres';

  @override
  String get stNameInGroups => 'Afficher mon nom dans les listes de groupes';

  @override
  String get stNameInGroupsSub =>
      'Les autres membres de vos groupes voient votre prénom';

  @override
  String get stNameOnTestimonies => 'Afficher mon nom sur les témoignages';

  @override
  String get stNameOnTestimoniesSub =>
      'Sinon, les nouveaux témoignages commencent avec « Un membre »';

  @override
  String get stHelpingImprove => 'Nous aider à progresser';

  @override
  String get stUsageStats => 'Statistiques d’utilisation';

  @override
  String get stUsageStatsSub =>
      'Les écrans utilisés, jamais ce que vous écrivez';

  @override
  String get stCrashReports => 'Rapports de plantage';

  @override
  String get stCrashReportsSub =>
      'Envoyés quand l’application se ferme de façon inattendue';

  @override
  String get stNoAnalyticsNote =>
      'L’application ne collecte pas encore de statistiques d’utilisation ni de rapports de plantage. Votre choix est conservé sur ce téléphone et sera respecté quand ils seront ajoutés.';

  @override
  String get stYourData => 'Vos données';

  @override
  String get stGetCopy => 'Obtenir une copie de mes données';

  @override
  String get stGetCopySub => 'Envoyée par e-mail sous 30 jours';

  @override
  String stExportPending(String date) {
    return 'Demandée · envoi par e-mail d’ici le $date';
  }

  @override
  String stExportSent(String date) {
    return 'Envoyée le $date. Vous pouvez la redemander à tout moment';
  }

  @override
  String get stExportConfirmTitle => 'Demander une copie de vos données ?';

  @override
  String get stExportConfirmBody =>
      'Le bureau prépare un résumé de ce que nous conservons à votre sujet et l’envoie à votre adresse de connexion sous 30 jours.';

  @override
  String get stExportConfirm => 'Demander mes données';

  @override
  String get stExportRequested =>
      'Demande envoyée. Nous vous enverrons vos données sous 30 jours.';

  @override
  String get stDeleteAccount => 'Supprimer mon compte';

  @override
  String get stDeleteAccountSub =>
      'Les dons et commandes sont conservés comme la loi l’exige';

  @override
  String get stDeletionRequested => 'Suppression du compte demandée';

  @override
  String stDeletionPendingSub(String date) {
    return 'Effectuée d’ici le $date. Touchez pour annuler la demande';
  }

  @override
  String get stDeletionInProgressSub => 'Le bureau s’en occupe';

  @override
  String get stCancelDeletionTitle => 'Annuler la demande de suppression ?';

  @override
  String get stCancelDeletionBody =>
      'Votre compte reste tel quel. Vous pourrez redemander à tout moment.';

  @override
  String get stCancelDeletion => 'Annuler la demande';

  @override
  String get stKeepRequest => 'Garder la demande';

  @override
  String get stDeletionCancelled =>
      'Demande annulée. Votre compte est conservé.';

  @override
  String get stDeletionNotCancellable =>
      'Le bureau a déjà commencé. Contactez l’assistance pour l’arrêter.';

  @override
  String get stPrivacyGuestNote =>
      'Connectez-vous pour choisir ce que voient les autres, demander une copie de vos données ou supprimer votre compte.';

  @override
  String get stReadPrivacyPolicy => 'Lire la politique de confidentialité';

  @override
  String get stDeleteAccountTitle => 'Supprimer votre compte';

  @override
  String get stDeleteWhat30Days =>
      'Le bureau traite votre demande sous 30 jours. Vous pouvez l’annuler tant qu’elle est en attente.';

  @override
  String get stDeleteWhatSignedOut =>
      'Ensuite, vous êtes déconnecté sur tous vos téléphones et ne pouvez plus vous connecter à l’application.';

  @override
  String get stDeleteWhatRemoved =>
      'Votre profil dans l’application, votre photo, votre progression et vos éléments enregistrés sont supprimés.';

  @override
  String get stDeleteKept =>
      'Les dons et commandes sont conservés comme la loi l’exige.';

  @override
  String get stDeleteReason => 'Pourquoi partez-vous ? (facultatif)';

  @override
  String get stDeleteUnderstood =>
      'Je comprends que c’est irréversible une fois traité par le bureau';

  @override
  String get stRequestDeletion => 'Demander la suppression du compte';

  @override
  String get stDeleteConfirmTitle => 'Supprimer votre compte ?';

  @override
  String get stDeleteConfirmBody =>
      'Le bureau supprimera votre compte sous 30 jours. Les dons et commandes sont conservés comme la loi l’exige.';

  @override
  String get stDeleteConfirm => 'Supprimer mon compte';

  @override
  String get stKeepAccount => 'Garder mon compte';

  @override
  String get stDeletionSentTitle => 'Demande envoyée';

  @override
  String stDeletionSentBody(String date) {
    return 'Le bureau la traitera d’ici le $date. D’ici là, vous pouvez l’annuler dans Données et confidentialité.';
  }

  @override
  String get stFoundationName => 'Jan Cosmic Foundation';

  @override
  String get stAboutBody =>
      'Une fondation spirituelle au Ghana qui enseigne la méditation et le travail intérieur dans ses centres, ses retraites et désormais cette application, pour toute personne souhaitant pratiquer.';

  @override
  String get stCentres => 'Centres';

  @override
  String get stTeachings => 'Enseignements';

  @override
  String get stLanguages => 'Langues';

  @override
  String get stOurStory => 'Notre histoire';

  @override
  String get stOurCentres => 'Nos centres';

  @override
  String get stWebsite => 'Site web';

  @override
  String get stFollowUs => 'Suivez-nous';

  @override
  String get stCommonQuestions => 'Questions fréquentes';

  @override
  String get stTalkToUs => 'Nous contacter';

  @override
  String get stWhatsAppOffice => 'Écrire au bureau sur WhatsApp';

  @override
  String stWhatsAppSub(String number) {
    return '$number · réponse en général sous une heure';
  }

  @override
  String get stEmailSupport => 'Écrire à l’assistance';

  @override
  String stEmailSub(String email) {
    return '$email · sous 2 jours ouvrés';
  }

  @override
  String get stCallOffice => 'Appeler le bureau';

  @override
  String stCallSub(String number) {
    return '$number · aux heures d’ouverture';
  }

  @override
  String get stContactYourCentre => 'Contacter votre centre';

  @override
  String get stNoChannels =>
      'Le bureau n’a pas encore ajouté ses coordonnées. Utilisez Signaler un problème ou trouvez un centre près de chez vous.';

  @override
  String stOfficeHours(String days, String opens, String closes) {
    return 'Le bureau répond du $days, de $opens à $closes.';
  }

  @override
  String get stAskTeacherNote =>
      'Pour être guidé dans votre pratique, adressez-vous plutôt à un enseignant.';

  @override
  String get stAskTeacher => 'Demander à un enseignant';

  @override
  String stVersionLabel(String version) {
    return 'Version $version';
  }

  @override
  String stVersionBuildLabel(String version, String build) {
    return 'Version $version ($build)';
  }

  @override
  String get stWhatsNew => 'Nouveautés de la 1.0';

  @override
  String get stWhatsNewBody =>
      'Enseignements, pratique et sessions en direct dans une seule application, avec les dons, la boutique et votre carte de membre.';

  @override
  String get stCopyDetails => 'Copier les détails pour l’assistance';

  @override
  String get stDetailsCopied => 'Détails copiés';

  @override
  String get stLicences => 'Licences open source';

  @override
  String get stCopiedDetailsNote =>
      'Détails copiés : version de l’application, système du téléphone et sa version, et langue. Aucune donnée personnelle.';

  @override
  String get stDeleteAllTitle => 'Supprimer tous les téléchargements ?';

  @override
  String stDeleteAllSummary(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments · $size seront libérés.',
      one: '1 élément · $size seront libérés.',
    );
    return '$_temp0';
  }

  @override
  String get stDeleteAllStays =>
      'Votre progression, vos notes et vos certificats sont conservés.';

  @override
  String get stDeleteAllAgain =>
      'Vous pourrez les télécharger à nouveau en ligne.';

  @override
  String get stKeepLevelLessons => 'Garder les leçons de mon niveau actuel';

  @override
  String stDeleteItems(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Supprimer $count éléments · $size',
      one: 'Supprimer 1 élément · $size',
    );
    return '$_temp0';
  }

  @override
  String get stDownloadsDeleted => 'Téléchargements supprimés';

  @override
  String stSignOutClears(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Les données personnelles enregistrées sur ce téléphone sont effacées, dont $count téléchargements ($size) et votre carte de membre enregistrée.',
      one:
          'Les données personnelles enregistrées sur ce téléphone sont effacées, dont 1 téléchargement ($size) et votre carte de membre enregistrée.',
    );
    return '$_temp0';
  }

  @override
  String get stSignOutClearsCard =>
      'Les données personnelles enregistrées sur ce téléphone sont effacées, dont votre carte de membre enregistrée.';

  @override
  String get stSignOutReminders =>
      'Les rappels de pratique sur ce téléphone sont désactivés.';

  @override
  String get helpTitle => 'Aide et assistance';

  @override
  String get helpSearchHint => 'Comment pouvons-nous vous aider ?';

  @override
  String get helpFaq => 'Questions fréquentes';

  @override
  String get helpFaqSub => 'Comptes, paiements, pratique';

  @override
  String get helpContactFoundation => 'Contacter la fondation';

  @override
  String get helpContactFoundationSub => 'WhatsApp, e-mail ou téléphone';

  @override
  String get helpReportSub => 'Dites-nous ce qui ne va pas';

  @override
  String get helpMyReports => 'Vos signalements';

  @override
  String get helpMyReportsSub => 'Problèmes signalés et réponses';

  @override
  String get helpTerms => 'Conditions et confidentialité';

  @override
  String get helpTermsSub => 'Comment nous utilisons vos informations';

  @override
  String get faqTitle => 'Questions';

  @override
  String get faqAll => 'Toutes';

  @override
  String get faqCatAccount => 'Compte';

  @override
  String get faqCatPayments => 'Paiements';

  @override
  String get faqCatPractice => 'Pratique';

  @override
  String get faqCatLearning => 'Apprentissage';

  @override
  String get faqCatProgrammes => 'Programmes';

  @override
  String get faqCatApp => 'L’application';

  @override
  String get faqCatOther => 'Autre';

  @override
  String get faqEnglishOnly =>
      'Ces réponses ne sont pas encore dans votre langue. Affichage en anglais.';

  @override
  String get faqEmptyTitle => 'Aucune question pour l’instant';

  @override
  String get faqNoMatchTitle => 'Aucun résultat';

  @override
  String get faqEmptyBody =>
      'Essayez d’autres mots, ou dites-nous ce dont vous avez besoin.';

  @override
  String get faqHelpful => 'Cette réponse vous a-t-elle aidé ?';

  @override
  String get faqYes => 'Oui';

  @override
  String get faqNo => 'Non';

  @override
  String get faqThanks => 'Merci pour votre retour.';

  @override
  String get rpWhatWentWrong => 'Qu’est-ce qui ne va pas ?';

  @override
  String get rpCatBroken => 'Quelque chose ne marche pas';

  @override
  String get rpCatPayment => 'Paiement';

  @override
  String get rpCatContent => 'Contenu';

  @override
  String get rpCatOther => 'Autre';

  @override
  String get rpTellUsMore => 'Dites-nous en plus';

  @override
  String rpCount(int count, int max) {
    return '$count / $max';
  }

  @override
  String get rpAttach => 'Joindre une capture d’écran';

  @override
  String get rpAttached =>
      'Capture d’écran jointe. Elle n’est envoyée que parce que vous l’avez choisie.';

  @override
  String get rpRemoveScreenshot => 'Retirer la capture d’écran';

  @override
  String get rpIncludeContext =>
      'Inclure la version de l’application et l’écran où j’étais';

  @override
  String get rpIncludeContextSub =>
      'Ainsi que le système et la langue du téléphone. Jamais votre nom ni vos messages.';

  @override
  String get rpPrivacyNote =>
      'Si vous êtes connecté, le bureau voit le signalement sur votre fiche pour pouvoir répondre. N’indiquez ni mot de passe ni numéro de carte.';

  @override
  String get rpSend => 'Envoyer le signalement';

  @override
  String get rpErrCategory => 'Choisissez ce qui ne va pas.';

  @override
  String get rpErrDetails => 'Décrivez brièvement ce qui s’est passé.';

  @override
  String get rpErrTooLong =>
      'C’est trop long. Restez sous les 1 000 caractères.';

  @override
  String get rpErrScreenshot =>
      'Cette capture n’a pas pu être utilisée. Essayez-en une autre ou envoyez sans.';

  @override
  String get rpErrScreenshotsOff =>
      'Les captures ne peuvent pas encore être reçues. Retirez-la et envoyez le signalement.';

  @override
  String get rpErrSend =>
      'L’envoi a échoué. Vérifiez votre connexion et réessayez.';

  @override
  String get rpSentTitle => 'Merci, signalement envoyé';

  @override
  String get rpSentBody =>
      'Le bureau lit chaque signalement. Si vous êtes connecté, la réponse arrive dans vos notifications.';

  @override
  String get rpStatusOpen => 'Reçu';

  @override
  String get rpStatusInProgress => 'En cours d’examen';

  @override
  String get rpStatusResolved => 'Résolu';

  @override
  String get rpStatusClosed => 'Clos';

  @override
  String get rpReplyFromOffice => 'Réponse du bureau';

  @override
  String get rpNoReportsTitle => 'Aucun signalement';

  @override
  String get rpNoReportsBody =>
      'Les problèmes signalés en étant connecté s’affichent ici avec la réponse du bureau.';

  @override
  String centreThisDayOnly(String day) {
    return 'Ce $day seulement :';
  }

  @override
  String centreAddWeekdaysToCalendar(String weekday) {
    String _temp0 = intl.Intl.selectLogic(weekday, {
      '1': 'Ajouter les lundis à mon agenda',
      '2': 'Ajouter les mardis à mon agenda',
      '3': 'Ajouter les mercredis à mon agenda',
      '4': 'Ajouter les jeudis à mon agenda',
      '5': 'Ajouter les vendredis à mon agenda',
      '6': 'Ajouter les samedis à mon agenda',
      '7': 'Ajouter les dimanches à mon agenda',
      'other': 'Ajouter à mon agenda',
    });
    return '$_temp0';
  }

  @override
  String get centreAddToCalendar => 'Ajouter à mon agenda';

  @override
  String get centreCalendarPick => 'Quelle rencontre ?';

  @override
  String get centreCalendarPickSub =>
      'Elle est ajoutée à votre agenda chaque semaine.';

  @override
  String centreEveryWeekday(String day, String time) {
    return 'Chaque $day · $time';
  }

  @override
  String get centreCalendarFailed => 'Impossible d’ouvrir votre agenda.';

  @override
  String get authNewHere => 'Nouveau chez JCF ?';

  @override
  String get authCreateAccount => 'Créer un compte';

  @override
  String get signUpTitle => 'Créez votre compte';

  @override
  String get signUpSub =>
      'Indiquez votre nom et votre e-mail. Nous enverrons un code à 6 chiffres pour confirmer votre e-mail.';

  @override
  String get givenNameLabel => 'Prénom';

  @override
  String get familyNameLabel => 'Nom';

  @override
  String get authNameTooShort => 'Saisissez au moins 2 lettres.';

  @override
  String get authHaveAccount => 'Vous avez déjà un compte ?';

  @override
  String get authSignInInstead => 'Se connecter';

  @override
  String get authTooSoon =>
      'Veuillez patienter une minute avant de demander un autre code.';

  @override
  String get authIncorrectCode =>
      'Ce code n’est pas correct. Vérifiez-le et réessayez.';

  @override
  String get authCodeExpired => 'Ce code a expiré. Demandez-en un nouveau.';

  @override
  String get authNoAccountNote =>
      'Si cet e-mail n’a pas encore de compte, nous vous avons envoyé par e-mail comment en créer un.';

  @override
  String get authNetworkError =>
      'Impossible de joindre JCF. Vérifiez votre connexion et réessayez.';
}
