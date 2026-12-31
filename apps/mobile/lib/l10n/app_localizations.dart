import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('pt'),
  ];

  /// No description provided for @begin.
  ///
  /// In en, this message translates to:
  /// **'Begin'**
  String get begin;

  /// No description provided for @continueAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Continue as Guest'**
  String get continueAsGuest;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @welcomeHeadline.
  ///
  /// In en, this message translates to:
  /// **'A Path of Freedom and Awareness'**
  String get welcomeHeadline;

  /// No description provided for @welcomeSub.
  ///
  /// In en, this message translates to:
  /// **'Teachings, practice and service for\nsincere seekers ready to turn inward.'**
  String get welcomeSub;

  /// No description provided for @onboardTitle1.
  ///
  /// In en, this message translates to:
  /// **'Wisdom for the journey'**
  String get onboardTitle1;

  /// No description provided for @onboardBody1.
  ///
  /// In en, this message translates to:
  /// **'Watch, listen and read teachings that\nsupport awareness and conscious living.'**
  String get onboardBody1;

  /// No description provided for @onboardTitle2.
  ///
  /// In en, this message translates to:
  /// **'Go deeper with InnerSpace'**
  String get onboardTitle2;

  /// No description provided for @onboardBody2.
  ///
  /// In en, this message translates to:
  /// **'Build a steady practice, follow your progress\nand move through a guided path of inner study.'**
  String get onboardBody2;

  /// No description provided for @onboardTitle3.
  ///
  /// In en, this message translates to:
  /// **'Learn, gather and serve'**
  String get onboardTitle3;

  /// No description provided for @onboardBody3.
  ///
  /// In en, this message translates to:
  /// **'Join programmes, connect with centres\nand help carry the work forward.'**
  String get onboardBody3;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @pageCounter.
  ///
  /// In en, this message translates to:
  /// **'{current} of {total}'**
  String pageCounter(int current, int total);

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get chooseLanguage;

  /// No description provided for @changeAnytimeSettings.
  ///
  /// In en, this message translates to:
  /// **'You can change this anytime in Settings.'**
  String get changeAnytimeSettings;

  /// No description provided for @searchLanguages.
  ///
  /// In en, this message translates to:
  /// **'Search languages'**
  String get searchLanguages;

  /// No description provided for @moreLanguages.
  ///
  /// In en, this message translates to:
  /// **'More languages'**
  String get moreLanguages;

  /// No description provided for @fewerLanguages.
  ///
  /// In en, this message translates to:
  /// **'Fewer languages'**
  String get fewerLanguages;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @howToContinue.
  ///
  /// In en, this message translates to:
  /// **'How would you like\nto continue?'**
  String get howToContinue;

  /// No description provided for @pathSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Explore public teachings as a guest, or sign in\nfor your member or student experience.'**
  String get pathSubtitle;

  /// No description provided for @memberOrStudent.
  ///
  /// In en, this message translates to:
  /// **'Member or Student'**
  String get memberOrStudent;

  /// No description provided for @memberCardBody.
  ///
  /// In en, this message translates to:
  /// **'Access your learning, practice and activity.'**
  String get memberCardBody;

  /// No description provided for @guest.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get guest;

  /// No description provided for @guestCardBody.
  ///
  /// In en, this message translates to:
  /// **'Browse public teachings and programmes.'**
  String get guestCardBody;

  /// No description provided for @otpNote.
  ///
  /// In en, this message translates to:
  /// **'No password needed. We\'ll send a one-time code.'**
  String get otpNote;

  /// No description provided for @brandTagline.
  ///
  /// In en, this message translates to:
  /// **'CONSCIOUS LIVING FOR A BRIGHTER HUMANITY'**
  String get brandTagline;

  /// No description provided for @stayConnected.
  ///
  /// In en, this message translates to:
  /// **'Stay connected'**
  String get stayConnected;

  /// No description provided for @stayConnectedSub.
  ///
  /// In en, this message translates to:
  /// **'Receive daily inspiration, practice reminders\nand important programme updates.'**
  String get stayConnectedSub;

  /// No description provided for @dailyInspiration.
  ///
  /// In en, this message translates to:
  /// **'Daily inspiration'**
  String get dailyInspiration;

  /// No description provided for @practiceReminders.
  ///
  /// In en, this message translates to:
  /// **'Practice reminders'**
  String get practiceReminders;

  /// No description provided for @programmeUpdates.
  ///
  /// In en, this message translates to:
  /// **'Programme updates'**
  String get programmeUpdates;

  /// No description provided for @enableNotifications.
  ///
  /// In en, this message translates to:
  /// **'Enable Notifications'**
  String get enableNotifications;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not Now'**
  String get notNow;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get welcomeBack;

  /// No description provided for @signInOptionsSub.
  ///
  /// In en, this message translates to:
  /// **'Sign in using the phone number or email address registered with Jan Cosmic Foundation.'**
  String get signInOptionsSub;

  /// No description provided for @secureAndPrivate.
  ///
  /// In en, this message translates to:
  /// **'SECURE AND PRIVATE'**
  String get secureAndPrivate;

  /// No description provided for @continueWithPhone.
  ///
  /// In en, this message translates to:
  /// **'Continue with Phone'**
  String get continueWithPhone;

  /// No description provided for @continueWithEmail.
  ///
  /// In en, this message translates to:
  /// **'Continue with Email'**
  String get continueWithEmail;

  /// No description provided for @noPasswordNeeded.
  ///
  /// In en, this message translates to:
  /// **'No password needed.'**
  String get noPasswordNeeded;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneNumber;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailAddress;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCode;

  /// No description provided for @codeSentPhone.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit code to your phone.'**
  String get codeSentPhone;

  /// No description provided for @codeSentEmail.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit code to your email.'**
  String get codeSentEmail;

  /// No description provided for @verificationCode.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get verificationCode;

  /// No description provided for @verifySignIn.
  ///
  /// In en, this message translates to:
  /// **'Verify & sign in'**
  String get verifySignIn;

  /// No description provided for @invalidCode.
  ///
  /// In en, this message translates to:
  /// **'Invalid or expired code.'**
  String get invalidCode;

  /// No description provided for @startOver.
  ///
  /// In en, this message translates to:
  /// **'Use a different phone or email'**
  String get startOver;

  /// No description provided for @genericError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get genericError;

  /// No description provided for @signInWithPhone.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your phone'**
  String get signInWithPhone;

  /// No description provided for @signInWithEmail.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your email'**
  String get signInWithEmail;

  /// No description provided for @oneTimeCodeSub.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send a one-time verification code.'**
  String get oneTimeCodeSub;

  /// No description provided for @useEmailInstead.
  ///
  /// In en, this message translates to:
  /// **'Use email instead'**
  String get useEmailInstead;

  /// No description provided for @usePhoneInstead.
  ///
  /// In en, this message translates to:
  /// **'Use phone instead'**
  String get usePhoneInstead;

  /// No description provided for @phoneMatchNote.
  ///
  /// In en, this message translates to:
  /// **'Your number must match your approved\nJCF record.'**
  String get phoneMatchNote;

  /// No description provided for @emailMatchNote.
  ///
  /// In en, this message translates to:
  /// **'Your email must match your approved\nJCF record.'**
  String get emailMatchNote;

  /// No description provided for @enterVerificationCode.
  ///
  /// In en, this message translates to:
  /// **'Enter verification code'**
  String get enterVerificationCode;

  /// No description provided for @codeSentToMasked.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit code to {destination}.'**
  String codeSentToMasked(String destination);

  /// No description provided for @verifyAndContinue.
  ///
  /// In en, this message translates to:
  /// **'Verify and Continue'**
  String get verifyAndContinue;

  /// No description provided for @resendCodeIn.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {time}'**
  String resendCodeIn(String time);

  /// No description provided for @changePhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Change phone number'**
  String get changePhoneNumber;

  /// No description provided for @changeEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'Change email address'**
  String get changeEmailAddress;

  /// No description provided for @didntReceiveCode.
  ///
  /// In en, this message translates to:
  /// **'Didn’t get the code?'**
  String get didntReceiveCode;

  /// No description provided for @resendHelpSub.
  ///
  /// In en, this message translates to:
  /// **'Check your messages or request a new verification code.'**
  String get resendHelpSub;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend Code'**
  String get resendCode;

  /// No description provided for @contactSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact Support'**
  String get contactSupport;

  /// No description provided for @recordNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t find your details'**
  String get recordNotFoundTitle;

  /// No description provided for @recordNotFoundSub.
  ///
  /// In en, this message translates to:
  /// **'The phone number or email you entered is not\nlinked to an approved JCF record.'**
  String get recordNotFoundSub;

  /// No description provided for @tryAnotherDetail.
  ///
  /// In en, this message translates to:
  /// **'Try Another Detail'**
  String get tryAnotherDetail;

  /// No description provided for @approvalPendingChip.
  ///
  /// In en, this message translates to:
  /// **'Approval pending'**
  String get approvalPendingChip;

  /// No description provided for @accessReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Your access is being reviewed'**
  String get accessReviewTitle;

  /// No description provided for @accessReviewSub.
  ///
  /// In en, this message translates to:
  /// **'We found your record, but your member or student access hasn’t been approved yet.'**
  String get accessReviewSub;

  /// No description provided for @browseWhileWaiting.
  ///
  /// In en, this message translates to:
  /// **'You can continue browsing\npublic teachings while you wait.'**
  String get browseWhileWaiting;

  /// No description provided for @checkAgain.
  ///
  /// In en, this message translates to:
  /// **'Check Again'**
  String get checkAgain;

  /// No description provided for @stillPending.
  ///
  /// In en, this message translates to:
  /// **'Still pending — please check back soon.'**
  String get stillPending;

  /// No description provided for @memberStudentContent.
  ///
  /// In en, this message translates to:
  /// **'STUDENT CONTENT'**
  String get memberStudentContent;

  /// No description provided for @signInToContinue.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue'**
  String get signInToContinue;

  /// No description provided for @premiumTeachingSub.
  ///
  /// In en, this message translates to:
  /// **'This teaching is available to approved JCF students.'**
  String get premiumTeachingSub;

  /// No description provided for @returnToPublicTeachings.
  ///
  /// In en, this message translates to:
  /// **'Return to Public Teachings'**
  String get returnToPublicTeachings;

  /// No description provided for @sessionExpiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired'**
  String get sessionExpiredTitle;

  /// No description provided for @sessionExpiredSub.
  ///
  /// In en, this message translates to:
  /// **'For your security, please verify your identity again to continue.'**
  String get sessionExpiredSub;

  /// No description provided for @signInAgain.
  ///
  /// In en, this message translates to:
  /// **'Sign In Again'**
  String get signInAgain;

  /// No description provided for @signOutQuestion.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutQuestion;

  /// No description provided for @signOutWarning.
  ///
  /// In en, this message translates to:
  /// **'You’ll need a new verification code to access your account again.'**
  String get signOutWarning;

  /// No description provided for @signOutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOutConfirm;

  /// No description provided for @staySignedIn.
  ///
  /// In en, this message translates to:
  /// **'Stay Signed In'**
  String get staySignedIn;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabLearn.
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get tabLearn;

  /// No description provided for @tabPractice.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get tabPractice;

  /// No description provided for @tabPrograms.
  ///
  /// In en, this message translates to:
  /// **'Programs'**
  String get tabPrograms;

  /// No description provided for @tabMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get tabMore;

  /// No description provided for @dailyInspirationEyebrow.
  ///
  /// In en, this message translates to:
  /// **'DAILY INSPIRATION'**
  String get dailyInspirationEyebrow;

  /// No description provided for @defaultQuote.
  ///
  /// In en, this message translates to:
  /// **'“Freedom begins when awareness becomes your way of living.”'**
  String get defaultQuote;

  /// No description provided for @readReflection.
  ///
  /// In en, this message translates to:
  /// **'Read Reflection'**
  String get readReflection;

  /// No description provided for @beginYourJourney.
  ///
  /// In en, this message translates to:
  /// **'Begin your journey'**
  String get beginYourJourney;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See All'**
  String get seeAll;

  /// No description provided for @watchATeaching.
  ///
  /// In en, this message translates to:
  /// **'Watch a teaching'**
  String get watchATeaching;

  /// No description provided for @watchTeachingSub.
  ///
  /// In en, this message translates to:
  /// **'Insights for a brighter tomorrow'**
  String get watchTeachingSub;

  /// No description provided for @tryAPractice.
  ///
  /// In en, this message translates to:
  /// **'Try a practice'**
  String get tryAPractice;

  /// No description provided for @tryPracticeSub.
  ///
  /// In en, this message translates to:
  /// **'Simple tools for everyday life'**
  String get tryPracticeSub;

  /// No description provided for @findAProgramme.
  ///
  /// In en, this message translates to:
  /// **'Find a programme'**
  String get findAProgramme;

  /// No description provided for @findProgrammeSub.
  ///
  /// In en, this message translates to:
  /// **'Go deeper at your own pace'**
  String get findProgrammeSub;

  /// No description provided for @liveUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Live & upcoming'**
  String get liveUpcoming;

  /// No description provided for @latestPublicTeachings.
  ///
  /// In en, this message translates to:
  /// **'Latest public teachings'**
  String get latestPublicTeachings;

  /// No description provided for @signInBanner.
  ///
  /// In en, this message translates to:
  /// **'Sign in for your member or student experience'**
  String get signInBanner;

  /// No description provided for @signInBannerSub.
  ///
  /// In en, this message translates to:
  /// **'Sign in for practices, programmes and more.'**
  String get signInBannerSub;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning, {name}'**
  String greetingMorning(String name);

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon, {name}'**
  String greetingAfternoon(String name);

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening, {name}'**
  String greetingEvening(String name);

  /// No description provided for @welcomeBackName.
  ///
  /// In en, this message translates to:
  /// **'Welcome back,\n{name}'**
  String welcomeBackName(String name);

  /// No description provided for @studentChip.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get studentChip;

  /// No description provided for @studentTagline.
  ///
  /// In en, this message translates to:
  /// **'A calmer mind. A brighter you.'**
  String get studentTagline;

  /// No description provided for @continueLearningEyebrow.
  ///
  /// In en, this message translates to:
  /// **'CONTINUE LEARNING'**
  String get continueLearningEyebrow;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @upcomingEyebrow.
  ///
  /// In en, this message translates to:
  /// **'UPCOMING'**
  String get upcomingEyebrow;

  /// No description provided for @viewDetails.
  ///
  /// In en, this message translates to:
  /// **'View Details'**
  String get viewDetails;

  /// No description provided for @announcementEyebrow.
  ///
  /// In en, this message translates to:
  /// **'ANNOUNCEMENT'**
  String get announcementEyebrow;

  /// No description provided for @learnMore.
  ///
  /// In en, this message translates to:
  /// **'Learn More'**
  String get learnMore;

  /// No description provided for @myCard.
  ///
  /// In en, this message translates to:
  /// **'My Card'**
  String get myCard;

  /// No description provided for @consultationAction.
  ///
  /// In en, this message translates to:
  /// **'Consultation'**
  String get consultationAction;

  /// No description provided for @consultationSub.
  ///
  /// In en, this message translates to:
  /// **'Seek guidance'**
  String get consultationSub;

  /// No description provided for @giveAction.
  ///
  /// In en, this message translates to:
  /// **'Give'**
  String get giveAction;

  /// No description provided for @giveSub.
  ///
  /// In en, this message translates to:
  /// **'Support our work'**
  String get giveSub;

  /// No description provided for @myGroups.
  ///
  /// In en, this message translates to:
  /// **'My groups'**
  String get myGroups;

  /// No description provided for @myGroupsSub.
  ///
  /// In en, this message translates to:
  /// **'Connect & grow'**
  String get myGroupsSub;

  /// No description provided for @innerspaceJourneyEyebrow.
  ///
  /// In en, this message translates to:
  /// **'INNERSPACE JOURNEY'**
  String get innerspaceJourneyEyebrow;

  /// No description provided for @continueLesson.
  ///
  /// In en, this message translates to:
  /// **'Continue Lesson'**
  String get continueLesson;

  /// No description provided for @todaysPractice.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Practice'**
  String get todaysPractice;

  /// No description provided for @startLabel.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get startLabel;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// No description provided for @quickActionsSub.
  ///
  /// In en, this message translates to:
  /// **'Everything you need, close at hand.'**
  String get quickActionsSub;

  /// No description provided for @membershipCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Membership card'**
  String get membershipCardTitle;

  /// No description provided for @membershipCardSub.
  ///
  /// In en, this message translates to:
  /// **'Your Jan Cosmic identity'**
  String get membershipCardSub;

  /// No description provided for @bookConsultation.
  ///
  /// In en, this message translates to:
  /// **'Book Consultation'**
  String get bookConsultation;

  /// No description provided for @bookConsultationSub.
  ///
  /// In en, this message translates to:
  /// **'Connect with our guides'**
  String get bookConsultationSub;

  /// No description provided for @giveTileSub.
  ///
  /// In en, this message translates to:
  /// **'Support a brighter tomorrow'**
  String get giveTileSub;

  /// No description provided for @myGroupsTileSub.
  ///
  /// In en, this message translates to:
  /// **'Find your community'**
  String get myGroupsTileSub;

  /// No description provided for @guidanceRequest.
  ///
  /// In en, this message translates to:
  /// **'Guidance'**
  String get guidanceRequest;

  /// No description provided for @guidanceRequestSub.
  ///
  /// In en, this message translates to:
  /// **'Ask. Explore. Evolve.'**
  String get guidanceRequestSub;

  /// No description provided for @findCentre.
  ///
  /// In en, this message translates to:
  /// **'Find a centre'**
  String get findCentre;

  /// No description provided for @findCentreSub.
  ///
  /// In en, this message translates to:
  /// **'Locate a Jan Cosmic Centre near you'**
  String get findCentreSub;

  /// No description provided for @myRegistrations.
  ///
  /// In en, this message translates to:
  /// **'My registrations'**
  String get myRegistrations;

  /// No description provided for @myRegistrationsSub.
  ///
  /// In en, this message translates to:
  /// **'Events and programs you\'re part of'**
  String get myRegistrationsSub;

  /// No description provided for @shopTitle.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get shopTitle;

  /// No description provided for @shopSub.
  ///
  /// In en, this message translates to:
  /// **'Conscious choices for a better world'**
  String get shopSub;

  /// No description provided for @downloadsTitle.
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get downloadsTitle;

  /// No description provided for @downloadsSub.
  ///
  /// In en, this message translates to:
  /// **'Resources for your journey'**
  String get downloadsSub;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsSub.
  ///
  /// In en, this message translates to:
  /// **'Personalize your experience'**
  String get settingsSub;

  /// No description provided for @comingSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoonTitle;

  /// No description provided for @comingSoonBody.
  ///
  /// In en, this message translates to:
  /// **'This part of the app is on its way.\nCheck back shortly.'**
  String get comingSoonBody;

  /// No description provided for @exploreRelated.
  ///
  /// In en, this message translates to:
  /// **'Explore Related Teaching'**
  String get exploreRelated;

  /// No description provided for @shareLabel.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareLabel;

  /// No description provided for @shareInspirationTitle.
  ///
  /// In en, this message translates to:
  /// **'Share Inspiration'**
  String get shareInspirationTitle;

  /// No description provided for @shareInspirationSub.
  ///
  /// In en, this message translates to:
  /// **'Create and share a message that uplifts.\nSpread awareness. Inspire a better tomorrow.'**
  String get shareInspirationSub;

  /// No description provided for @chooseStyle.
  ///
  /// In en, this message translates to:
  /// **'Choose a style'**
  String get chooseStyle;

  /// No description provided for @differentLooks.
  ///
  /// In en, this message translates to:
  /// **'Different looks. Same message.'**
  String get differentLooks;

  /// No description provided for @styleLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get styleLight;

  /// No description provided for @styleCosmic.
  ///
  /// In en, this message translates to:
  /// **'Cosmic'**
  String get styleCosmic;

  /// No description provided for @styleMinimal.
  ///
  /// In en, this message translates to:
  /// **'Minimal'**
  String get styleMinimal;

  /// No description provided for @continueLearningTitle.
  ///
  /// In en, this message translates to:
  /// **'Continue Learning'**
  String get continueLearningTitle;

  /// No description provided for @activeSeriesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} active series'**
  String activeSeriesCount(int count);

  /// No description provided for @lessonsCompletedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} lessons completed'**
  String lessonsCompletedCount(int count);

  /// No description provided for @resumeLesson.
  ///
  /// In en, this message translates to:
  /// **'Resume Lesson'**
  String get resumeLesson;

  /// No description provided for @lessonXofY.
  ///
  /// In en, this message translates to:
  /// **'Lesson {x} of {y}'**
  String lessonXofY(int x, int y);

  /// No description provided for @recentlyViewed.
  ///
  /// In en, this message translates to:
  /// **'Recently Viewed'**
  String get recentlyViewed;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get filterVideo;

  /// No description provided for @filterAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get filterAudio;

  /// No description provided for @viewedToday.
  ///
  /// In en, this message translates to:
  /// **'Viewed today'**
  String get viewedToday;

  /// No description provided for @viewedYesterday.
  ///
  /// In en, this message translates to:
  /// **'Viewed yesterday'**
  String get viewedYesterday;

  /// No description provided for @viewedDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'Viewed {days} days ago'**
  String viewedDaysAgo(int days);

  /// No description provided for @markComplete.
  ///
  /// In en, this message translates to:
  /// **'Mark as complete'**
  String get markComplete;

  /// No description provided for @completedLabel.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completedLabel;

  /// No description provided for @nothingInProgress.
  ///
  /// In en, this message translates to:
  /// **'Nothing in progress yet.\nOpen a lesson to begin your journey.'**
  String get nothingInProgress;

  /// No description provided for @continuePracticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Continue Practice'**
  String get continuePracticeTitle;

  /// No description provided for @practiceTagline.
  ///
  /// In en, this message translates to:
  /// **'A more conscious you, a brighter world.'**
  String get practiceTagline;

  /// No description provided for @dayStreak.
  ///
  /// In en, this message translates to:
  /// **'{days}-day streak'**
  String dayStreak(int days);

  /// No description provided for @keepGoing.
  ///
  /// In en, this message translates to:
  /// **'Keep going!'**
  String get keepGoing;

  /// No description provided for @practicesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} practices'**
  String practicesCount(int count);

  /// No description provided for @thisWeekShort.
  ///
  /// In en, this message translates to:
  /// **'this week'**
  String get thisWeekShort;

  /// Eyebrow on the dark card; upper-cased in code
  ///
  /// In en, this message translates to:
  /// **'Today\'s practice'**
  String get todaysPracticeEyebrow;

  /// No description provided for @guidedAudio.
  ///
  /// In en, this message translates to:
  /// **'Guided audio'**
  String get guidedAudio;

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'{min} min'**
  String minutesShort(int min);

  /// No description provided for @thisWeekTitle.
  ///
  /// In en, this message translates to:
  /// **'This Week'**
  String get thisWeekTitle;

  /// No description provided for @yourProgress.
  ///
  /// In en, this message translates to:
  /// **'Your Progress'**
  String get yourProgress;

  /// No description provided for @weeklyGoal.
  ///
  /// In en, this message translates to:
  /// **'Weekly Goal'**
  String get weeklyGoal;

  /// No description provided for @nOfGoalPractices.
  ///
  /// In en, this message translates to:
  /// **'{done} of {goal} practices'**
  String nOfGoalPractices(int done, int goal);

  /// No description provided for @yourPractices.
  ///
  /// In en, this message translates to:
  /// **'Your Practices'**
  String get yourPractices;

  /// No description provided for @viewPracticeHistory.
  ///
  /// In en, this message translates to:
  /// **'View Practice History'**
  String get viewPracticeHistory;

  /// No description provided for @playAudio.
  ///
  /// In en, this message translates to:
  /// **'Play audio'**
  String get playAudio;

  /// No description provided for @markDone.
  ///
  /// In en, this message translates to:
  /// **'Mark as done'**
  String get markDone;

  /// No description provided for @doneToday.
  ///
  /// In en, this message translates to:
  /// **'Done for today'**
  String get doneToday;

  /// No description provided for @upcomingActivitiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Upcoming activities'**
  String get upcomingActivitiesTitle;

  /// No description provided for @upcomingActivitiesTagline.
  ///
  /// In en, this message translates to:
  /// **'Join, learn and grow together'**
  String get upcomingActivitiesTagline;

  /// No description provided for @filterProgrammes.
  ///
  /// In en, this message translates to:
  /// **'Programmes'**
  String get filterProgrammes;

  /// No description provided for @filterLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get filterLive;

  /// No description provided for @filterPractice.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get filterPractice;

  /// No description provided for @todaySection.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todaySection;

  /// No description provided for @tomorrowSection.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrowSection;

  /// No description provided for @laterSection.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get laterSection;

  /// No description provided for @liveSoonBadge.
  ///
  /// In en, this message translates to:
  /// **'Live Soon'**
  String get liveSoonBadge;

  /// No description provided for @onlineLabel.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get onlineLabel;

  /// No description provided for @audiencePublic.
  ///
  /// In en, this message translates to:
  /// **'All are welcome'**
  String get audiencePublic;

  /// No description provided for @audienceStudents.
  ///
  /// In en, this message translates to:
  /// **'Students only'**
  String get audienceStudents;

  /// No description provided for @reminderOnSnack.
  ///
  /// In en, this message translates to:
  /// **'Reminder set — we\'ll notify you.'**
  String get reminderOnSnack;

  /// No description provided for @reminderOffSnack.
  ///
  /// In en, this message translates to:
  /// **'Reminder removed.'**
  String get reminderOffSnack;

  /// No description provided for @signInForReminders.
  ///
  /// In en, this message translates to:
  /// **'Sign in to set reminders.'**
  String get signInForReminders;

  /// No description provided for @noUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Nothing scheduled yet. Check back soon.'**
  String get noUpcoming;

  /// No description provided for @announcementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Announcements'**
  String get announcementsTitle;

  /// No description provided for @announcementsTagline.
  ///
  /// In en, this message translates to:
  /// **'Stay updated with the latest from the JCF community.'**
  String get announcementsTagline;

  /// No description provided for @chipGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get chipGeneral;

  /// No description provided for @chipStudents.
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get chipStudents;

  /// No description provided for @pinnedAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'Pinned Announcement'**
  String get pinnedAnnouncement;

  /// No description provided for @noAnnouncements.
  ///
  /// In en, this message translates to:
  /// **'No announcements yet. Check back soon.'**
  String get noAnnouncements;

  /// No description provided for @headerTagline.
  ///
  /// In en, this message translates to:
  /// **'Awareness for a Better Tomorrow'**
  String get headerTagline;

  /// No description provided for @searchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchTitle;

  /// No description provided for @searchJcfTitle.
  ///
  /// In en, this message translates to:
  /// **'Search JCF'**
  String get searchJcfTitle;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search teachings, programmes and more'**
  String get searchHint;

  /// No description provided for @recentSearches.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get recentSearches;

  /// No description provided for @clearLabel.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearLabel;

  /// No description provided for @browseByCategory.
  ///
  /// In en, this message translates to:
  /// **'Browse by category'**
  String get browseByCategory;

  /// No description provided for @categoryTeachings.
  ///
  /// In en, this message translates to:
  /// **'Teachings'**
  String get categoryTeachings;

  /// No description provided for @categoryPractices.
  ///
  /// In en, this message translates to:
  /// **'Practices'**
  String get categoryPractices;

  /// No description provided for @categoryProgrammes.
  ///
  /// In en, this message translates to:
  /// **'Programmes'**
  String get categoryProgrammes;

  /// No description provided for @categoryEvents.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get categoryEvents;

  /// No description provided for @categoryCentres.
  ///
  /// In en, this message translates to:
  /// **'Centres'**
  String get categoryCentres;

  /// No description provided for @popularSearches.
  ///
  /// In en, this message translates to:
  /// **'Popular searches'**
  String get popularSearches;

  /// No description provided for @resultsFor.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 result} other{{count} results}} for “{query}”'**
  String resultsFor(int count, String query);

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No results for “{query}”. Try another word.'**
  String noResults(String query);

  /// No description provided for @allLevelsChip.
  ///
  /// In en, this message translates to:
  /// **'All Levels'**
  String get allLevelsChip;

  /// No description provided for @kindVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get kindVideo;

  /// No description provided for @kindAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get kindAudio;

  /// No description provided for @kindPractice.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get kindPractice;

  /// No description provided for @kindProgramme.
  ///
  /// In en, this message translates to:
  /// **'Programme'**
  String get kindProgramme;

  /// No description provided for @kindEvent.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get kindEvent;

  /// No description provided for @kindCentre.
  ///
  /// In en, this message translates to:
  /// **'Centre'**
  String get kindCentre;

  /// No description provided for @kindAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'Announcement'**
  String get kindAnnouncement;

  /// No description provided for @alreadyPartOfJcf.
  ///
  /// In en, this message translates to:
  /// **'Member or student?'**
  String get alreadyPartOfJcf;

  /// No description provided for @statusLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get statusLive;

  /// No description provided for @statusStartingSoon.
  ///
  /// In en, this message translates to:
  /// **'Starting soon'**
  String get statusStartingSoon;

  /// No description provided for @statusUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get statusUpcoming;

  /// No description provided for @joinLive.
  ///
  /// In en, this message translates to:
  /// **'Join Live'**
  String get joinLive;

  /// No description provided for @welcomeBackGeneric.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get welcomeBackGeneric;

  /// No description provided for @continueYourJourney.
  ///
  /// In en, this message translates to:
  /// **'Continue Your Journey'**
  String get continueYourJourney;

  /// No description provided for @viewActivity.
  ///
  /// In en, this message translates to:
  /// **'View Activity'**
  String get viewActivity;

  /// No description provided for @continueLearningCta.
  ///
  /// In en, this message translates to:
  /// **'Continue Learning'**
  String get continueLearningCta;

  /// No description provided for @continuePracticeCta.
  ///
  /// In en, this message translates to:
  /// **'Continue Practice'**
  String get continuePracticeCta;

  /// No description provided for @watchNow.
  ///
  /// In en, this message translates to:
  /// **'Watch Now'**
  String get watchNow;

  /// No description provided for @listenNow.
  ///
  /// In en, this message translates to:
  /// **'Listen Now'**
  String get listenNow;

  /// No description provided for @readNow.
  ///
  /// In en, this message translates to:
  /// **'Read Now'**
  String get readNow;

  /// No description provided for @startCourse.
  ///
  /// In en, this message translates to:
  /// **'Start Course'**
  String get startCourse;

  /// No description provided for @exploreSeries.
  ///
  /// In en, this message translates to:
  /// **'Explore Series'**
  String get exploreSeries;

  /// No description provided for @communitySection.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get communitySection;

  /// No description provided for @readUpdate.
  ///
  /// In en, this message translates to:
  /// **'Read Update'**
  String get readUpdate;

  /// No description provided for @quickActionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActionsTitle;

  /// No description provided for @myLibrary.
  ///
  /// In en, this message translates to:
  /// **'My Library'**
  String get myLibrary;

  /// No description provided for @myPrograms.
  ///
  /// In en, this message translates to:
  /// **'My Programs'**
  String get myPrograms;

  /// No description provided for @savedLabel.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get savedLabel;

  /// No description provided for @downloadsLabel.
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get downloadsLabel;

  /// No description provided for @lessonProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} lessons'**
  String lessonProgress(int done, int total);

  /// No description provided for @remainingTime.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min left'**
  String remainingTime(int minutes);

  /// No description provided for @watchReplay.
  ///
  /// In en, this message translates to:
  /// **'Watch Replay'**
  String get watchReplay;

  /// No description provided for @noUpcomingEvents.
  ///
  /// In en, this message translates to:
  /// **'No upcoming events'**
  String get noUpcomingEvents;

  /// No description provided for @offlineShowingSaved.
  ///
  /// In en, this message translates to:
  /// **'Offline — showing saved content'**
  String get offlineShowingSaved;

  /// No description provided for @retryLabel.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryLabel;

  /// No description provided for @sectionUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This section couldn\'t load.'**
  String get sectionUnavailable;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @studentChipLabel.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get studentChipLabel;

  /// No description provided for @myProgramEyebrow.
  ///
  /// In en, this message translates to:
  /// **'MY PROGRAM'**
  String get myProgramEyebrow;

  /// No description provided for @continueProgram.
  ///
  /// In en, this message translates to:
  /// **'Continue Program'**
  String get continueProgram;

  /// No description provided for @viewAllPrograms.
  ///
  /// In en, this message translates to:
  /// **'View All Programs'**
  String get viewAllPrograms;

  /// No description provided for @todaysLearning.
  ///
  /// In en, this message translates to:
  /// **'Today\'s practice'**
  String get todaysLearning;

  /// No description provided for @nextLiveClass.
  ///
  /// In en, this message translates to:
  /// **'Next Live Class'**
  String get nextLiveClass;

  /// No description provided for @viewSchedule.
  ///
  /// In en, this message translates to:
  /// **'View Schedule'**
  String get viewSchedule;

  /// No description provided for @yourProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Progress'**
  String get yourProgressTitle;

  /// No description provided for @mentorSupport.
  ///
  /// In en, this message translates to:
  /// **'Mentor Support'**
  String get mentorSupport;

  /// No description provided for @importantUpdates.
  ///
  /// In en, this message translates to:
  /// **'Important Updates'**
  String get importantUpdates;

  /// No description provided for @startLesson.
  ///
  /// In en, this message translates to:
  /// **'Start Lesson'**
  String get startLesson;

  /// No description provided for @nextLesson.
  ///
  /// In en, this message translates to:
  /// **'Next Lesson'**
  String get nextLesson;

  /// No description provided for @reviewLesson.
  ///
  /// In en, this message translates to:
  /// **'Review Lesson'**
  String get reviewLesson;

  /// No description provided for @beginPractice.
  ///
  /// In en, this message translates to:
  /// **'Begin Practice'**
  String get beginPractice;

  /// No description provided for @reviewPractice.
  ///
  /// In en, this message translates to:
  /// **'Review Practice'**
  String get reviewPractice;

  /// No description provided for @completeNow.
  ///
  /// In en, this message translates to:
  /// **'Complete Now'**
  String get completeNow;

  /// No description provided for @allCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up'**
  String get allCaughtUp;

  /// No description provided for @joinClass.
  ///
  /// In en, this message translates to:
  /// **'Join Class'**
  String get joinClass;

  /// No description provided for @viewClassSummary.
  ///
  /// In en, this message translates to:
  /// **'View Class Summary'**
  String get viewClassSummary;

  /// No description provided for @viewUpdate.
  ///
  /// In en, this message translates to:
  /// **'View Update'**
  String get viewUpdate;

  /// No description provided for @statusMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get statusMissed;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @statusReplay.
  ///
  /// In en, this message translates to:
  /// **'Replay'**
  String get statusReplay;

  /// No description provided for @statusNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get statusNotStarted;

  /// No description provided for @statusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get statusInProgress;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusDueSoon.
  ///
  /// In en, this message translates to:
  /// **'Due soon'**
  String get statusDueSoon;

  /// No description provided for @statusOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get statusOverdue;

  /// No description provided for @statusExcused.
  ///
  /// In en, this message translates to:
  /// **'Excused'**
  String get statusExcused;

  /// No description provided for @priorityUrgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get priorityUrgent;

  /// No description provided for @priorityImportant.
  ///
  /// In en, this message translates to:
  /// **'Important'**
  String get priorityImportant;

  /// No description provided for @messageMentor.
  ///
  /// In en, this message translates to:
  /// **'Message Mentor'**
  String get messageMentor;

  /// No description provided for @viewMentor.
  ///
  /// In en, this message translates to:
  /// **'View Mentor'**
  String get viewMentor;

  /// No description provided for @noMentorAssigned.
  ///
  /// In en, this message translates to:
  /// **'No mentor assigned yet - programme support can help.'**
  String get noMentorAssigned;

  /// No description provided for @viewProgress.
  ///
  /// In en, this message translates to:
  /// **'View Progress'**
  String get viewProgress;

  /// No description provided for @milestoneLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get milestoneLocked;

  /// No description provided for @milestoneAchieved.
  ///
  /// In en, this message translates to:
  /// **'Achieved'**
  String get milestoneAchieved;

  /// No description provided for @myCourses.
  ///
  /// In en, this message translates to:
  /// **'My Courses'**
  String get myCourses;

  /// No description provided for @scheduleLabel.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get scheduleLabel;

  /// No description provided for @assignmentsLabel.
  ///
  /// In en, this message translates to:
  /// **'Assignments'**
  String get assignmentsLabel;

  /// No description provided for @lessonsCompleted.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} lessons'**
  String lessonsCompleted(int done, int total);

  /// No description provided for @practicesCompleted.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} practices'**
  String practicesCompleted(int done, int total);

  /// No description provided for @programProgressSemantics.
  ///
  /// In en, this message translates to:
  /// **'Program progress, {percent} percent complete.'**
  String programProgressSemantics(int percent);

  /// No description provided for @dueLabel.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String dueLabel(String date);

  /// No description provided for @accessExpiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Your access has expired'**
  String get accessExpiredTitle;

  /// No description provided for @programPausedTitle.
  ///
  /// In en, this message translates to:
  /// **'This programme is paused'**
  String get programPausedTitle;

  /// No description provided for @noProgramEnrolled.
  ///
  /// In en, this message translates to:
  /// **'You are not enrolled in a programme yet.'**
  String get noProgramEnrolled;

  /// No description provided for @pauseAndReflect.
  ///
  /// In en, this message translates to:
  /// **'Pause and reflect'**
  String get pauseAndReflect;

  /// No description provided for @markAsReflected.
  ///
  /// In en, this message translates to:
  /// **'Mark as reflected'**
  String get markAsReflected;

  /// No description provided for @reflectedLabel.
  ///
  /// In en, this message translates to:
  /// **'Reflected'**
  String get reflectedLabel;

  /// No description provided for @undoReflected.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undoReflected;

  /// No description provided for @saveForLater.
  ///
  /// In en, this message translates to:
  /// **'Save for Later'**
  String get saveForLater;

  /// No description provided for @savedLabel2.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get savedLabel2;

  /// No description provided for @continueReflecting.
  ///
  /// In en, this message translates to:
  /// **'Continue reflecting'**
  String get continueReflecting;

  /// No description provided for @shareAsImage.
  ///
  /// In en, this message translates to:
  /// **'Share as Image'**
  String get shareAsImage;

  /// No description provided for @shareLink.
  ///
  /// In en, this message translates to:
  /// **'Share Link'**
  String get shareLink;

  /// No description provided for @copyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy Link'**
  String get copyLink;

  /// No description provided for @linkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get linkCopied;

  /// No description provided for @previewCard.
  ///
  /// In en, this message translates to:
  /// **'Preview Card'**
  String get previewCard;

  /// No description provided for @previousInspiration.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previousInspiration;

  /// No description provided for @nextInspiration.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextInspiration;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get backToHome;

  /// No description provided for @readingTime.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min read'**
  String readingTime(int minutes);

  /// No description provided for @inspirationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This inspiration is no longer available.'**
  String get inspirationUnavailable;

  /// No description provided for @exploreLatest.
  ///
  /// In en, this message translates to:
  /// **'Explore Latest Inspirations'**
  String get exploreLatest;

  /// No description provided for @signInToSave.
  ///
  /// In en, this message translates to:
  /// **'Sign in to save this inspiration.'**
  String get signInToSave;

  /// No description provided for @signInToReflect.
  ///
  /// In en, this message translates to:
  /// **'Sign in to record your reflection.'**
  String get signInToReflect;

  /// No description provided for @textSize.
  ///
  /// In en, this message translates to:
  /// **'Text Size'**
  String get textSize;

  /// No description provided for @openInBrowser.
  ///
  /// In en, this message translates to:
  /// **'Open in Browser'**
  String get openInBrowser;

  /// No description provided for @listenToReflection.
  ///
  /// In en, this message translates to:
  /// **'Listen to this reflection'**
  String get listenToReflection;

  /// No description provided for @createShareCard.
  ///
  /// In en, this message translates to:
  /// **'Create Share Card'**
  String get createShareCard;

  /// No description provided for @resetLabel.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get resetLabel;

  /// No description provided for @formatSquare.
  ///
  /// In en, this message translates to:
  /// **'Square'**
  String get formatSquare;

  /// No description provided for @formatStory.
  ///
  /// In en, this message translates to:
  /// **'Story'**
  String get formatStory;

  /// No description provided for @chooseAStyle.
  ///
  /// In en, this message translates to:
  /// **'Choose a Style'**
  String get chooseAStyle;

  /// No description provided for @textAlignment.
  ///
  /// In en, this message translates to:
  /// **'Text Alignment'**
  String get textAlignment;

  /// No description provided for @alignStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get alignStart;

  /// No description provided for @alignCenter.
  ///
  /// In en, this message translates to:
  /// **'Center'**
  String get alignCenter;

  /// No description provided for @alignEnd.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get alignEnd;

  /// No description provided for @textColor.
  ///
  /// In en, this message translates to:
  /// **'Text Color'**
  String get textColor;

  /// No description provided for @textLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get textLight;

  /// No description provided for @textDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get textDark;

  /// No description provided for @sizeSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get sizeSmall;

  /// No description provided for @sizeMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get sizeMedium;

  /// No description provided for @sizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get sizeLarge;

  /// No description provided for @showLogo.
  ///
  /// In en, this message translates to:
  /// **'Show Logo'**
  String get showLogo;

  /// No description provided for @showSource.
  ///
  /// In en, this message translates to:
  /// **'Show Source'**
  String get showSource;

  /// No description provided for @showWebsite.
  ///
  /// In en, this message translates to:
  /// **'Show Website'**
  String get showWebsite;

  /// No description provided for @saveImage.
  ///
  /// In en, this message translates to:
  /// **'Save image'**
  String get saveImage;

  /// No description provided for @imageSaved.
  ///
  /// In en, this message translates to:
  /// **'Image saved to your gallery'**
  String get imageSaved;

  /// No description provided for @unableToGenerate.
  ///
  /// In en, this message translates to:
  /// **'Unable to generate the image.'**
  String get unableToGenerate;

  /// No description provided for @unableToSave.
  ///
  /// In en, this message translates to:
  /// **'Unable to save the image.'**
  String get unableToSave;

  /// No description provided for @permissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Photo permission denied. Allow access in Settings to save.'**
  String get permissionDenied;

  /// No description provided for @sharingNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'This inspiration cannot be shared.'**
  String get sharingNotAllowed;

  /// No description provided for @templateCosmic.
  ///
  /// In en, this message translates to:
  /// **'Cosmic'**
  String get templateCosmic;

  /// No description provided for @templateDawn.
  ///
  /// In en, this message translates to:
  /// **'Dawn'**
  String get templateDawn;

  /// No description provided for @templateStillness.
  ///
  /// In en, this message translates to:
  /// **'Stillness'**
  String get templateStillness;

  /// No description provided for @templateLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get templateLight;

  /// No description provided for @templatePhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get templatePhoto;

  /// No description provided for @shareCardPreviewLabel.
  ///
  /// In en, this message translates to:
  /// **'Share card preview. {style} style, {format} format, {alignment} text.'**
  String shareCardPreviewLabel(String style, String format, String alignment);

  /// No description provided for @liveNow.
  ///
  /// In en, this message translates to:
  /// **'Live Now'**
  String get liveNow;

  /// No description provided for @liveEvent.
  ///
  /// In en, this message translates to:
  /// **'Live Event'**
  String get liveEvent;

  /// No description provided for @replayTitle.
  ///
  /// In en, this message translates to:
  /// **'Replay'**
  String get replayTitle;

  /// No description provided for @statusScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get statusScheduled;

  /// No description provided for @statusEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get statusEnded;

  /// No description provided for @goLive.
  ///
  /// In en, this message translates to:
  /// **'Go Live'**
  String get goLive;

  /// No description provided for @reconnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting…'**
  String get reconnecting;

  /// No description provided for @chatTab.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chatTab;

  /// No description provided for @aboutTab.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTab;

  /// No description provided for @joinTheConversation.
  ///
  /// In en, this message translates to:
  /// **'Join the conversation'**
  String get joinTheConversation;

  /// No description provided for @signInToParticipate.
  ///
  /// In en, this message translates to:
  /// **'Sign in to participate'**
  String get signInToParticipate;

  /// No description provided for @chatReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Chat is read-only'**
  String get chatReadOnly;

  /// No description provided for @chatClosed.
  ///
  /// In en, this message translates to:
  /// **'Chat is closed'**
  String get chatClosed;

  /// No description provided for @viewProfile.
  ///
  /// In en, this message translates to:
  /// **'View Profile'**
  String get viewProfile;

  /// No description provided for @followLabel.
  ///
  /// In en, this message translates to:
  /// **'Follow'**
  String get followLabel;

  /// No description provided for @remindMe.
  ///
  /// In en, this message translates to:
  /// **'Remind Me'**
  String get remindMe;

  /// No description provided for @addToCalendar.
  ///
  /// In en, this message translates to:
  /// **'Add to Calendar'**
  String get addToCalendar;

  /// No description provided for @replayProcessing.
  ///
  /// In en, this message translates to:
  /// **'Replay Processing'**
  String get replayProcessing;

  /// No description provided for @streamWillBeginHere.
  ///
  /// In en, this message translates to:
  /// **'The stream will begin here'**
  String get streamWillBeginHere;

  /// No description provided for @streamUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This stream is unavailable right now.'**
  String get streamUnavailable;

  /// No description provided for @eventCancelled.
  ///
  /// In en, this message translates to:
  /// **'This event was cancelled.'**
  String get eventCancelled;

  /// No description provided for @eventRescheduled.
  ///
  /// In en, this message translates to:
  /// **'This event was rescheduled.'**
  String get eventRescheduled;

  /// No description provided for @signInToWatch.
  ///
  /// In en, this message translates to:
  /// **'Sign in to watch this session.'**
  String get signInToWatch;

  /// No description provided for @studentsOnlyEvent.
  ///
  /// In en, this message translates to:
  /// **'This session is for enrolled students.'**
  String get studentsOnlyEvent;

  /// No description provided for @viewerCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 watching} other{{count} watching}}'**
  String viewerCount(int count);

  /// No description provided for @reportMessage.
  ///
  /// In en, this message translates to:
  /// **'Report message'**
  String get reportMessage;

  /// No description provided for @blockUser.
  ///
  /// In en, this message translates to:
  /// **'Block user'**
  String get blockUser;

  /// No description provided for @messageReported.
  ///
  /// In en, this message translates to:
  /// **'Reported to the moderators.'**
  String get messageReported;

  /// No description provided for @userBlocked.
  ///
  /// In en, this message translates to:
  /// **'You will not see their messages.'**
  String get userBlocked;

  /// No description provided for @slowModeOn.
  ///
  /// In en, this message translates to:
  /// **'Slow mode is on. Try again in {seconds}s.'**
  String slowModeOn(int seconds);

  /// No description provided for @reactAppreciate.
  ///
  /// In en, this message translates to:
  /// **'Appreciate'**
  String get reactAppreciate;

  /// No description provided for @reactThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you'**
  String get reactThanks;

  /// No description provided for @reactInsight.
  ///
  /// In en, this message translates to:
  /// **'Insightful'**
  String get reactInsight;

  /// No description provided for @reactLabel.
  ///
  /// In en, this message translates to:
  /// **'React'**
  String get reactLabel;

  /// No description provided for @eventLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get eventLanguage;

  /// No description provided for @eventSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get eventSchedule;

  /// No description provided for @eventFacilitator.
  ///
  /// In en, this message translates to:
  /// **'Facilitator'**
  String get eventFacilitator;

  /// No description provided for @captionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Captions'**
  String get captionsLabel;

  /// No description provided for @startsIn.
  ///
  /// In en, this message translates to:
  /// **'Starts in {time}'**
  String startsIn(String time);

  /// No description provided for @playLabel.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get playLabel;

  /// No description provided for @pauseLabel.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pauseLabel;

  /// No description provided for @readMore.
  ///
  /// In en, this message translates to:
  /// **'Read more'**
  String get readMore;

  /// No description provided for @readLess.
  ///
  /// In en, this message translates to:
  /// **'Read less'**
  String get readLess;

  /// No description provided for @activitiesListView.
  ///
  /// In en, this message translates to:
  /// **'List view'**
  String get activitiesListView;

  /// No description provided for @activitiesCalendarView.
  ///
  /// In en, this message translates to:
  /// **'Calendar view'**
  String get activitiesCalendarView;

  /// No description provided for @activitiesSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search activities'**
  String get activitiesSearchHint;

  /// No description provided for @activitiesFilterButton.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get activitiesFilterButton;

  /// No description provided for @activitiesFiltersTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter activities'**
  String get activitiesFiltersTitle;

  /// No description provided for @activitiesFilterTypeGroup.
  ///
  /// In en, this message translates to:
  /// **'Activity type'**
  String get activitiesFilterTypeGroup;

  /// No description provided for @activitiesFilterLanguageGroup.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get activitiesFilterLanguageGroup;

  /// No description provided for @activitiesFilterFeeGroup.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get activitiesFilterFeeGroup;

  /// No description provided for @activitiesFilterAccessGroup.
  ///
  /// In en, this message translates to:
  /// **'Access'**
  String get activitiesFilterAccessGroup;

  /// No description provided for @activitiesFilterFeeAny.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get activitiesFilterFeeAny;

  /// No description provided for @activitiesFilterFeeFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get activitiesFilterFeeFree;

  /// No description provided for @activitiesFilterFeePaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get activitiesFilterFeePaid;

  /// No description provided for @activitiesFilterOpenToMe.
  ///
  /// In en, this message translates to:
  /// **'Only what I can join'**
  String get activitiesFilterOpenToMe;

  /// No description provided for @activitiesFilterApply.
  ///
  /// In en, this message translates to:
  /// **'Show results'**
  String get activitiesFilterApply;

  /// No description provided for @activitiesFilterClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get activitiesFilterClearAll;

  /// No description provided for @activitiesChipAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get activitiesChipAll;

  /// No description provided for @activitiesChipLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get activitiesChipLive;

  /// No description provided for @activitiesChipOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get activitiesChipOnline;

  /// No description provided for @activitiesChipInPerson.
  ///
  /// In en, this message translates to:
  /// **'In person'**
  String get activitiesChipInPerson;

  /// No description provided for @activitiesFeaturedEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Featured'**
  String get activitiesFeaturedEyebrow;

  /// No description provided for @activitiesToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get activitiesToday;

  /// No description provided for @activitiesTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get activitiesTomorrow;

  /// No description provided for @activitiesThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get activitiesThisWeek;

  /// No description provided for @activitiesAllDay.
  ///
  /// In en, this message translates to:
  /// **'All day'**
  String get activitiesAllDay;

  /// No description provided for @activitiesFormatOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get activitiesFormatOnline;

  /// No description provided for @activitiesFormatInPerson.
  ///
  /// In en, this message translates to:
  /// **'In person'**
  String get activitiesFormatInPerson;

  /// No description provided for @activitiesFormatHybrid.
  ///
  /// In en, this message translates to:
  /// **'In person & online'**
  String get activitiesFormatHybrid;

  /// No description provided for @activitiesFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get activitiesFree;

  /// No description provided for @activitiesRegister.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get activitiesRegister;

  /// No description provided for @activitiesRegistered.
  ///
  /// In en, this message translates to:
  /// **'You\'re registered'**
  String get activitiesRegistered;

  /// No description provided for @activitiesJoinWaitlist.
  ///
  /// In en, this message translates to:
  /// **'Join waitlist'**
  String get activitiesJoinWaitlist;

  /// No description provided for @activitiesWaitlisted.
  ///
  /// In en, this message translates to:
  /// **'You\'re on the waitlist'**
  String get activitiesWaitlisted;

  /// No description provided for @activitiesRegistrationFull.
  ///
  /// In en, this message translates to:
  /// **'Fully booked'**
  String get activitiesRegistrationFull;

  /// No description provided for @activitiesRegistrationClosed.
  ///
  /// In en, this message translates to:
  /// **'Registration closed'**
  String get activitiesRegistrationClosed;

  /// No description provided for @activitiesRegistrationOpensOn.
  ///
  /// In en, this message translates to:
  /// **'Opens {date}'**
  String activitiesRegistrationOpensOn(String date);

  /// No description provided for @activitiesRegisterExternally.
  ///
  /// In en, this message translates to:
  /// **'Register on the website'**
  String get activitiesRegisterExternally;

  /// No description provided for @activitiesCancelRegistration.
  ///
  /// In en, this message translates to:
  /// **'Cancel my place'**
  String get activitiesCancelRegistration;

  /// No description provided for @activitiesSeatsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 place left} other{{count} places left}}'**
  String activitiesSeatsLeft(int count);

  /// No description provided for @activitiesCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get activitiesCancelled;

  /// No description provided for @activitiesRescheduled.
  ///
  /// In en, this message translates to:
  /// **'Rescheduled'**
  String get activitiesRescheduled;

  /// No description provided for @activitiesStudentsOnly.
  ///
  /// In en, this message translates to:
  /// **'Students only'**
  String get activitiesStudentsOnly;

  /// No description provided for @activitiesSignInToJoin.
  ///
  /// In en, this message translates to:
  /// **'Sign in to join'**
  String get activitiesSignInToJoin;

  /// No description provided for @activitiesNothingScheduled.
  ///
  /// In en, this message translates to:
  /// **'Nothing scheduled'**
  String get activitiesNothingScheduled;

  /// No description provided for @activitiesNothingScheduledBody.
  ///
  /// In en, this message translates to:
  /// **'There are no activities on this day yet. Try another week.'**
  String get activitiesNothingScheduledBody;

  /// No description provided for @activitiesNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No activities match'**
  String get activitiesNoMatches;

  /// No description provided for @activitiesNoMatchesBody.
  ///
  /// In en, this message translates to:
  /// **'Try a different filter or clear them all.'**
  String get activitiesNoMatchesBody;

  /// No description provided for @activitiesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load the schedule'**
  String get activitiesLoadFailed;

  /// No description provided for @activitiesLoadFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get activitiesLoadFailedBody;

  /// No description provided for @activitiesRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get activitiesRetry;

  /// No description provided for @activitiesOfflineNotice.
  ///
  /// In en, this message translates to:
  /// **'Showing a saved copy from {when}'**
  String activitiesOfflineNotice(String when);

  /// No description provided for @activitiesRegistrationFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t complete that. Please try again.'**
  String get activitiesRegistrationFailed;

  /// No description provided for @activitiesRegistrationConfirmed.
  ///
  /// In en, this message translates to:
  /// **'You\'re registered for {title}'**
  String activitiesRegistrationConfirmed(String title);

  /// No description provided for @activitiesWaitlistConfirmed.
  ///
  /// In en, this message translates to:
  /// **'You\'re on the waitlist for {title}'**
  String activitiesWaitlistConfirmed(String title);

  /// No description provided for @activitiesPlaceReleased.
  ///
  /// In en, this message translates to:
  /// **'Your place has been released'**
  String get activitiesPlaceReleased;

  /// No description provided for @activitiesSavedSnack.
  ///
  /// In en, this message translates to:
  /// **'Saved to your list'**
  String get activitiesSavedSnack;

  /// No description provided for @activitiesUnsavedSnack.
  ///
  /// In en, this message translates to:
  /// **'Removed from your list'**
  String get activitiesUnsavedSnack;

  /// No description provided for @activitiesPreviousWeek.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get activitiesPreviousWeek;

  /// No description provided for @activitiesNextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get activitiesNextWeek;

  /// No description provided for @activitiesPreviousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get activitiesPreviousMonth;

  /// No description provided for @activitiesNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get activitiesNextMonth;

  /// No description provided for @activitiesClearDay.
  ///
  /// In en, this message translates to:
  /// **'Show all dates'**
  String get activitiesClearDay;

  /// No description provided for @activitiesFilterCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Filters} =1{Filters (1)} other{Filters ({count})}}'**
  String activitiesFilterCount(int count);

  /// No description provided for @learnHubTitle.
  ///
  /// In en, this message translates to:
  /// **'Continue learning'**
  String get learnHubTitle;

  /// Eyebrow on the resume card; upper-cased in code
  ///
  /// In en, this message translates to:
  /// **'Resume where you left off'**
  String get learnResumeLabel;

  /// No description provided for @learnResumeSection.
  ///
  /// In en, this message translates to:
  /// **'Resume where you left off'**
  String get learnResumeSection;

  /// No description provided for @learnStartLesson.
  ///
  /// In en, this message translates to:
  /// **'Start Lesson'**
  String get learnStartLesson;

  /// No description provided for @learnContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get learnContinue;

  /// No description provided for @learnNextLesson.
  ///
  /// In en, this message translates to:
  /// **'Next Lesson'**
  String get learnNextLesson;

  /// No description provided for @learnReviewLesson.
  ///
  /// In en, this message translates to:
  /// **'Review Lesson'**
  String get learnReviewLesson;

  /// No description provided for @learnJoinLive.
  ///
  /// In en, this message translates to:
  /// **'Join Live'**
  String get learnJoinLive;

  /// No description provided for @learnRetryDownload.
  ///
  /// In en, this message translates to:
  /// **'Retry Download'**
  String get learnRetryDownload;

  /// No description provided for @learnViewAccess.
  ///
  /// In en, this message translates to:
  /// **'View Access'**
  String get learnViewAccess;

  /// No description provided for @learnRemaining.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min left'**
  String learnRemaining(int minutes);

  /// No description provided for @learnPercentComplete.
  ///
  /// In en, this message translates to:
  /// **'{percent}% complete'**
  String learnPercentComplete(int percent);

  /// No description provided for @learnSummaryLessons.
  ///
  /// In en, this message translates to:
  /// **'Lessons done'**
  String get learnSummaryLessons;

  /// No description provided for @learnSummaryStreak.
  ///
  /// In en, this message translates to:
  /// **'Day streak'**
  String get learnSummaryStreak;

  /// No description provided for @learnSummaryDownloads.
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get learnSummaryDownloads;

  /// No description provided for @learnSummaryCourses.
  ///
  /// In en, this message translates to:
  /// **'Courses done'**
  String get learnSummaryCourses;

  /// No description provided for @learnActiveCourses.
  ///
  /// In en, this message translates to:
  /// **'Your active courses'**
  String get learnActiveCourses;

  /// No description provided for @learnSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See All'**
  String get learnSeeAll;

  /// No description provided for @learnStartCourse.
  ///
  /// In en, this message translates to:
  /// **'Start Course'**
  String get learnStartCourse;

  /// No description provided for @learnReviewCourse.
  ///
  /// In en, this message translates to:
  /// **'Review Course'**
  String get learnReviewCourse;

  /// No description provided for @learnViewCourse.
  ///
  /// In en, this message translates to:
  /// **'View Course'**
  String get learnViewCourse;

  /// No description provided for @learnUpNext.
  ///
  /// In en, this message translates to:
  /// **'Up next'**
  String get learnUpNext;

  /// No description provided for @learnRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended for you'**
  String get learnRecommended;

  /// No description provided for @learnLessonCount.
  ///
  /// In en, this message translates to:
  /// **'{modules,plural,=0{{lessons,plural,=1{1 lesson}other{{lessons} lessons}}}other{{modules,plural,=1{1 module}other{{modules} modules}}}}'**
  String learnLessonCount(int modules, int lessons);

  /// No description provided for @learnLessonsOnly.
  ///
  /// In en, this message translates to:
  /// **'{lessons,plural,=1{1 lesson}other{{lessons} lessons}}'**
  String learnLessonsOnly(int lessons);

  /// No description provided for @learnTypeVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get learnTypeVideo;

  /// No description provided for @learnTypeAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get learnTypeAudio;

  /// No description provided for @learnTypeWritten.
  ///
  /// In en, this message translates to:
  /// **'Written'**
  String get learnTypeWritten;

  /// No description provided for @learnTypeReflection.
  ///
  /// In en, this message translates to:
  /// **'Reflection'**
  String get learnTypeReflection;

  /// No description provided for @learnTypePractice.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get learnTypePractice;

  /// No description provided for @learnTypeQuiz.
  ///
  /// In en, this message translates to:
  /// **'Quiz'**
  String get learnTypeQuiz;

  /// No description provided for @learnTypeLive.
  ///
  /// In en, this message translates to:
  /// **'Live session'**
  String get learnTypeLive;

  /// No description provided for @learnTypeResource.
  ///
  /// In en, this message translates to:
  /// **'Resource'**
  String get learnTypeResource;

  /// No description provided for @learnStatusNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get learnStatusNotStarted;

  /// No description provided for @learnStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get learnStatusInProgress;

  /// No description provided for @learnStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get learnStatusCompleted;

  /// No description provided for @learnStatusLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get learnStatusLocked;

  /// No description provided for @learnStatusExpired.
  ///
  /// In en, this message translates to:
  /// **'Access expired'**
  String get learnStatusExpired;

  /// No description provided for @learnStatusPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get learnStatusPaused;

  /// No description provided for @learnDownloadDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Available offline'**
  String get learnDownloadDownloaded;

  /// No description provided for @learnDownloadDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading'**
  String get learnDownloadDownloading;

  /// No description provided for @learnDownloadQueued.
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get learnDownloadQueued;

  /// No description provided for @learnDownloadPaused.
  ///
  /// In en, this message translates to:
  /// **'Download paused'**
  String get learnDownloadPaused;

  /// No description provided for @learnDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed'**
  String get learnDownloadFailed;

  /// No description provided for @learnDownloadExpired.
  ///
  /// In en, this message translates to:
  /// **'Download expired'**
  String get learnDownloadExpired;

  /// No description provided for @learnDownloadUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update required'**
  String get learnDownloadUpdate;

  /// No description provided for @learnPrerequisiteTitle.
  ///
  /// In en, this message translates to:
  /// **'Finish this first'**
  String get learnPrerequisiteTitle;

  /// No description provided for @learnPrerequisiteBody.
  ///
  /// In en, this message translates to:
  /// **'Complete {title} to unlock this lesson.'**
  String learnPrerequisiteBody(String title);

  /// No description provided for @learnOpenPrerequisite.
  ///
  /// In en, this message translates to:
  /// **'Open {title}'**
  String learnOpenPrerequisite(String title);

  /// No description provided for @learnEmptyResumeTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to resume yet'**
  String get learnEmptyResumeTitle;

  /// No description provided for @learnEmptyResumeBody.
  ///
  /// In en, this message translates to:
  /// **'Start a course and it will wait for you here.'**
  String get learnEmptyResumeBody;

  /// No description provided for @learnEmptyResumeAction.
  ///
  /// In en, this message translates to:
  /// **'Start a Course'**
  String get learnEmptyResumeAction;

  /// No description provided for @learnEmptyCoursesTitle.
  ///
  /// In en, this message translates to:
  /// **'You have no active courses'**
  String get learnEmptyCoursesTitle;

  /// No description provided for @learnEmptyCoursesBody.
  ///
  /// In en, this message translates to:
  /// **'Browse the library or look through the programmes.'**
  String get learnEmptyCoursesBody;

  /// No description provided for @learnEmptyCoursesAction.
  ///
  /// In en, this message translates to:
  /// **'Browse Learning'**
  String get learnEmptyCoursesAction;

  /// No description provided for @learnEmptyUpNextTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up'**
  String get learnEmptyUpNextTitle;

  /// No description provided for @learnEmptyUpNextBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing is waiting. Explore what we recommend next.'**
  String get learnEmptyUpNextBody;

  /// No description provided for @learnErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your learning'**
  String get learnErrorTitle;

  /// No description provided for @learnErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get learnErrorBody;

  /// No description provided for @learnRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get learnRetry;

  /// No description provided for @learnOfflineNotice.
  ///
  /// In en, this message translates to:
  /// **'Showing a saved copy from {when}'**
  String learnOfflineNotice(String when);

  /// No description provided for @learnFiltersTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter lessons'**
  String get learnFiltersTitle;

  /// No description provided for @learnFilterStatus.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get learnFilterStatus;

  /// No description provided for @learnFilterType.
  ///
  /// In en, this message translates to:
  /// **'Lesson type'**
  String get learnFilterType;

  /// No description provided for @learnFilterDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Downloaded only'**
  String get learnFilterDownloaded;

  /// No description provided for @learnFilterApply.
  ///
  /// In en, this message translates to:
  /// **'Show results'**
  String get learnFilterApply;

  /// No description provided for @learnFilterClear.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get learnFilterClear;

  /// No description provided for @learnFilterAny.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get learnFilterAny;

  /// No description provided for @learnFilterCount.
  ///
  /// In en, this message translates to:
  /// **'{count,plural,=0{Filters}other{Filters ({count})}}'**
  String learnFilterCount(int count);

  /// No description provided for @learnMyDownloads.
  ///
  /// In en, this message translates to:
  /// **'My Downloads'**
  String get learnMyDownloads;

  /// No description provided for @learnHistory.
  ///
  /// In en, this message translates to:
  /// **'Learning History'**
  String get learnHistory;

  /// No description provided for @learnCompletedCourses.
  ///
  /// In en, this message translates to:
  /// **'Completed Courses'**
  String get learnCompletedCourses;

  /// No description provided for @learnHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get learnHelp;

  /// No description provided for @learnSemanticCourse.
  ///
  /// In en, this message translates to:
  /// **'{title}. {percent} percent complete. Current lesson: {lesson}.'**
  String learnSemanticCourse(String title, int percent, String lesson);

  /// No description provided for @splashFoundationName.
  ///
  /// In en, this message translates to:
  /// **'JAN COSMIC FOUNDATION'**
  String get splashFoundationName;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Awaken · Learn · Transform'**
  String get splashTagline;

  /// No description provided for @splashPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing your experience…'**
  String get splashPreparing;

  /// No description provided for @splashStillPreparing.
  ///
  /// In en, this message translates to:
  /// **'Still preparing…'**
  String get splashStillPreparing;

  /// No description provided for @splashStartupFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t start the app.'**
  String get splashStartupFailed;

  /// No description provided for @splashCheckConnection.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get splashCheckConnection;

  /// No description provided for @splashTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get splashTryAgain;

  /// No description provided for @splashContinueOffline.
  ///
  /// In en, this message translates to:
  /// **'Continue Offline'**
  String get splashContinueOffline;

  /// No description provided for @splashUpdateRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'A new version is required'**
  String get splashUpdateRequiredTitle;

  /// No description provided for @splashUpdateRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Update to keep using the app. This version is no longer supported.'**
  String get splashUpdateRequiredMessage;

  /// No description provided for @splashUpdateApp.
  ///
  /// In en, this message translates to:
  /// **'Update App'**
  String get splashUpdateApp;

  /// No description provided for @splashMaintenanceTitle.
  ///
  /// In en, this message translates to:
  /// **'We’ll be back shortly'**
  String get splashMaintenanceTitle;

  /// No description provided for @splashMaintenanceMessage.
  ///
  /// In en, this message translates to:
  /// **'The app is briefly unavailable while we make an improvement.'**
  String get splashMaintenanceMessage;

  /// No description provided for @splashGenericError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get splashGenericError;

  /// No description provided for @splashLogoLabel.
  ///
  /// In en, this message translates to:
  /// **'Jan Cosmic Foundation logo'**
  String get splashLogoLabel;

  /// No description provided for @splashLoadingLabel.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get splashLoadingLabel;

  /// No description provided for @welcomeEyebrow.
  ///
  /// In en, this message translates to:
  /// **'WELCOME'**
  String get welcomeEyebrow;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Begin your journey within'**
  String get welcomeTitle;

  /// No description provided for @welcomeDescription.
  ///
  /// In en, this message translates to:
  /// **'Explore timeless teachings, guided practices, and a community devoted to conscious living.'**
  String get welcomeDescription;

  /// No description provided for @welcomeAccountAction.
  ///
  /// In en, this message translates to:
  /// **'Sign in or create account'**
  String get welcomeAccountAction;

  /// No description provided for @welcomeGuestAction.
  ///
  /// In en, this message translates to:
  /// **'Continue as guest'**
  String get welcomeGuestAction;

  /// No description provided for @welcomeAgreementPrefix.
  ///
  /// In en, this message translates to:
  /// **'By continuing, you agree to the'**
  String get welcomeAgreementPrefix;

  /// No description provided for @welcomeAgreementJoin.
  ///
  /// In en, this message translates to:
  /// **'and'**
  String get welcomeAgreementJoin;

  /// No description provided for @welcomeTermsOfUse.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get welcomeTermsOfUse;

  /// No description provided for @welcomePrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get welcomePrivacyPolicy;

  /// No description provided for @welcomeLanguageSelector.
  ///
  /// In en, this message translates to:
  /// **'Language: {language}'**
  String welcomeLanguageSelector(String language);

  /// No description provided for @welcomeChooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose a language'**
  String get welcomeChooseLanguage;

  /// No description provided for @welcomeGuestFailure.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t continue as a guest. Please try again.'**
  String get welcomeGuestFailure;

  /// No description provided for @welcomeLanguageFailure.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t change the language.'**
  String get welcomeLanguageFailure;

  /// No description provided for @welcomeRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get welcomeRetry;

  /// No description provided for @legalUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Not published yet'**
  String get legalUnavailableTitle;

  /// No description provided for @legalUnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'This document has not been published. Please check back, or contact the foundation.'**
  String get legalUnavailableBody;

  /// No description provided for @legalLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load this document.'**
  String get legalLoadFailed;

  /// No description provided for @legalLastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated {date}'**
  String legalLastUpdated(String date);

  /// No description provided for @legalShownInEnglish.
  ///
  /// In en, this message translates to:
  /// **'Shown in English; a translation is not yet available.'**
  String get legalShownInEnglish;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @onboardingBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get onboardingBack;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingGetStarted;

  /// No description provided for @onboardingPagePosition.
  ///
  /// In en, this message translates to:
  /// **'Page {current} of {total}'**
  String onboardingPagePosition(int current, int total);

  /// No description provided for @onboardingCompletionFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t save your progress. Please try again.'**
  String get onboardingCompletionFailed;

  /// No description provided for @onboardingTeachingsEyebrow.
  ///
  /// In en, this message translates to:
  /// **'LEARN · TEACHINGS'**
  String get onboardingTeachingsEyebrow;

  /// No description provided for @onboardingTeachingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Discover timeless teachings'**
  String get onboardingTeachingsTitle;

  /// No description provided for @onboardingTeachingsDescription.
  ///
  /// In en, this message translates to:
  /// **'Explore wisdom through video, audio, and written teachings designed for everyday life.'**
  String get onboardingTeachingsDescription;

  /// No description provided for @onboardingInnerSpaceEyebrow.
  ///
  /// In en, this message translates to:
  /// **'PRACTICE · INNERSPACE'**
  String get onboardingInnerSpaceEyebrow;

  /// No description provided for @onboardingInnerSpaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Go deeper within'**
  String get onboardingInnerSpaceTitle;

  /// No description provided for @onboardingInnerSpaceDescription.
  ///
  /// In en, this message translates to:
  /// **'Build a personal practice with guided meditation, reflection, and tools for inner awareness — and watch your journey unfold, level by level.'**
  String get onboardingInnerSpaceDescription;

  /// No description provided for @onboardingCommunityEyebrow.
  ///
  /// In en, this message translates to:
  /// **'CONNECT & GIVE'**
  String get onboardingCommunityEyebrow;

  /// No description provided for @onboardingCommunityTitle.
  ///
  /// In en, this message translates to:
  /// **'Grow together. Serve with purpose.'**
  String get onboardingCommunityTitle;

  /// No description provided for @onboardingCommunityDescription.
  ///
  /// In en, this message translates to:
  /// **'Find a centre, join programmes and groups, and support the work with a gift — every act of service carries it forward.'**
  String get onboardingCommunityDescription;

  /// No description provided for @languageSelectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get languageSelectionTitle;

  /// No description provided for @languageSelectionDescription.
  ///
  /// In en, this message translates to:
  /// **'You can change this later in Settings.'**
  String get languageSelectionDescription;

  /// No description provided for @languageSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search languages'**
  String get languageSearchHint;

  /// No description provided for @languageSearchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear search field'**
  String get languageSearchClear;

  /// No description provided for @languageContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get languageContinue;

  /// No description provided for @languageNoResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'No languages found'**
  String get languageNoResultsTitle;

  /// No description provided for @languageNoResultsDescription.
  ///
  /// In en, this message translates to:
  /// **'Try a different language name or code.'**
  String get languageNoResultsDescription;

  /// No description provided for @languageClearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get languageClearSearch;

  /// No description provided for @languageSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get languageSelected;

  /// No description provided for @languageDirectionRtl.
  ///
  /// In en, this message translates to:
  /// **'RTL'**
  String get languageDirectionRtl;

  /// No description provided for @languageDirectionRtlLabel.
  ///
  /// In en, this message translates to:
  /// **'Right-to-left script'**
  String get languageDirectionRtlLabel;

  /// No description provided for @languageSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t save your language. Please try again.'**
  String get languageSaveFailed;

  /// No description provided for @languageRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get languageRetry;

  /// No description provided for @languageResultCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No languages} =1{1 language} other{{count} languages}}'**
  String languageResultCount(int count);

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageFrench.
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get languageFrench;

  /// No description provided for @languageSpanish.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get languageSpanish;

  /// No description provided for @languageGerman.
  ///
  /// In en, this message translates to:
  /// **'German'**
  String get languageGerman;

  /// No description provided for @languagePortuguese.
  ///
  /// In en, this message translates to:
  /// **'Portuguese'**
  String get languagePortuguese;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get languageArabic;

  /// No description provided for @languageSwahili.
  ///
  /// In en, this message translates to:
  /// **'Swahili'**
  String get languageSwahili;

  /// No description provided for @notificationPermissionEyebrow.
  ///
  /// In en, this message translates to:
  /// **'STAY CONNECTED'**
  String get notificationPermissionEyebrow;

  /// No description provided for @notificationPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Never miss what matters to you'**
  String get notificationPermissionTitle;

  /// No description provided for @notificationPermissionDescription.
  ///
  /// In en, this message translates to:
  /// **'Notifications are optional. We’ll only send what you choose.'**
  String get notificationPermissionDescription;

  /// No description provided for @notificationBenefitLiveSessions.
  ///
  /// In en, this message translates to:
  /// **'Live session reminders'**
  String get notificationBenefitLiveSessions;

  /// No description provided for @notificationBenefitPractice.
  ///
  /// In en, this message translates to:
  /// **'Daily practice prompts'**
  String get notificationBenefitPractice;

  /// No description provided for @notificationBenefitUpdates.
  ///
  /// In en, this message translates to:
  /// **'Important updates'**
  String get notificationBenefitUpdates;

  /// No description provided for @notificationPermissionEnable.
  ///
  /// In en, this message translates to:
  /// **'Enable notifications'**
  String get notificationPermissionEnable;

  /// No description provided for @notificationPermissionNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notificationPermissionNotNow;

  /// No description provided for @notificationPermissionControlMessage.
  ///
  /// In en, this message translates to:
  /// **'You can change this anytime in Settings.'**
  String get notificationPermissionControlMessage;

  /// No description provided for @notificationPermissionRequesting.
  ///
  /// In en, this message translates to:
  /// **'Asking your device…'**
  String get notificationPermissionRequesting;

  /// No description provided for @notificationPermissionEnabled.
  ///
  /// In en, this message translates to:
  /// **'Notifications are enabled'**
  String get notificationPermissionEnabled;

  /// No description provided for @notificationPermissionDeniedTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off'**
  String get notificationPermissionDeniedTitle;

  /// No description provided for @notificationPermissionDeniedMessage.
  ///
  /// In en, this message translates to:
  /// **'You can turn them on anytime in Settings. Everything else in the app works as usual.'**
  String get notificationPermissionDeniedMessage;

  /// No description provided for @notificationPermissionBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications are blocked'**
  String get notificationPermissionBlockedTitle;

  /// No description provided for @notificationPermissionBlockedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your device is blocking notifications for this app. You can allow them in Settings.'**
  String get notificationPermissionBlockedMessage;

  /// No description provided for @notificationPermissionRestrictedMessage.
  ///
  /// In en, this message translates to:
  /// **'Notifications are restricted on this device and can\'t be turned on from here.'**
  String get notificationPermissionRestrictedMessage;

  /// No description provided for @notificationPermissionUnsupportedMessage.
  ///
  /// In en, this message translates to:
  /// **'This device doesn\'t support notifications. Everything else in the app works as usual.'**
  String get notificationPermissionUnsupportedMessage;

  /// No description provided for @notificationPermissionNotReachableMessage.
  ///
  /// In en, this message translates to:
  /// **'Permission granted. Sending notifications isn\'t switched on in this version of the app yet, so none will arrive for now.'**
  String get notificationPermissionNotReachableMessage;

  /// No description provided for @notificationPermissionRegistrationFailed.
  ///
  /// In en, this message translates to:
  /// **'Permission granted, but this device couldn\'t be registered, so notifications won\'t arrive yet.'**
  String get notificationPermissionRegistrationFailed;

  /// No description provided for @notificationPermissionRequestFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t ask for permission. Please try again.'**
  String get notificationPermissionRequestFailed;

  /// No description provided for @notificationPermissionSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t save your choice. Please try again.'**
  String get notificationPermissionSaveFailed;

  /// No description provided for @notificationPermissionSettingsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t open Settings. Open your device Settings, find Jan Cosmic Foundation, and allow notifications there.'**
  String get notificationPermissionSettingsUnavailable;

  /// No description provided for @notificationPermissionOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get notificationPermissionOpenSettings;

  /// No description provided for @notificationPermissionContinueWithout.
  ///
  /// In en, this message translates to:
  /// **'Continue without notifications'**
  String get notificationPermissionContinueWithout;

  /// No description provided for @notificationPermissionContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get notificationPermissionContinue;

  /// No description provided for @notificationPermissionDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get notificationPermissionDone;

  /// No description provided for @notificationPermissionRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get notificationPermissionRetry;

  /// No description provided for @notificationPermissionBellLabel.
  ///
  /// In en, this message translates to:
  /// **'Illustration of a notification bell'**
  String get notificationPermissionBellLabel;

  /// No description provided for @notificationSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationSettingsTitle;

  /// No description provided for @notificationSettingsSub.
  ///
  /// In en, this message translates to:
  /// **'Choose what this app may send you'**
  String get notificationSettingsSub;

  /// No description provided for @memberChip.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get memberChip;

  /// No description provided for @chipMembers.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get chipMembers;

  /// Badge on a practice open to anyone signed in, not only programme members.
  ///
  /// In en, this message translates to:
  /// **'Signed in'**
  String get practiceSignedIn;

  /// No description provided for @audienceMembers.
  ///
  /// In en, this message translates to:
  /// **'Members & students'**
  String get audienceMembers;

  /// No description provided for @membersOnlyEvent.
  ///
  /// In en, this message translates to:
  /// **'This session is for members and students.'**
  String get membersOnlyEvent;

  /// No description provided for @activitiesMembersOnly.
  ///
  /// In en, this message translates to:
  /// **'Members only'**
  String get activitiesMembersOnly;

  /// No description provided for @learnLessonUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This lesson can\'t be opened right now.'**
  String get learnLessonUnavailable;

  /// No description provided for @premiumStudentsOnlyTitle.
  ///
  /// In en, this message translates to:
  /// **'For JCF students'**
  String get premiumStudentsOnlyTitle;

  /// Premium gate body for a signed-in member who is not a student; they cannot unlock it by signing in again.
  ///
  /// In en, this message translates to:
  /// **'Your account opens general teachings. This one is part of the student path — ask your centre about enrolling.'**
  String get premiumStudentsOnlyBody;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @splashYourVersion.
  ///
  /// In en, this message translates to:
  /// **'Your version {version}'**
  String splashYourVersion(String version);

  /// No description provided for @splashLatestVersion.
  ///
  /// In en, this message translates to:
  /// **'Latest {version}'**
  String splashLatestVersion(String version);

  /// No description provided for @splashUpdateNote.
  ///
  /// In en, this message translates to:
  /// **'Opens your app store. Your progress is kept.'**
  String get splashUpdateNote;

  /// No description provided for @splashMaintenanceBadge.
  ///
  /// In en, this message translates to:
  /// **'Scheduled maintenance'**
  String get splashMaintenanceBadge;

  /// No description provided for @splashMaintenanceExpectedBack.
  ///
  /// In en, this message translates to:
  /// **'Expected back by {time}.'**
  String splashMaintenanceExpectedBack(String time);

  /// No description provided for @splashMaintenanceStaffNote.
  ///
  /// In en, this message translates to:
  /// **'Message from the JCF team.'**
  String get splashMaintenanceStaffNote;

  /// No description provided for @splashMaintenanceOfflineNote.
  ///
  /// In en, this message translates to:
  /// **'Offline, you can use what is saved on this phone.'**
  String get splashMaintenanceOfflineNote;

  /// No description provided for @splashOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'You’re offline'**
  String get splashOfflineTitle;

  /// No description provided for @splashOfflineMessage.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t reach Jan Cosmic Foundation. Check your connection and try again.'**
  String get splashOfflineMessage;

  /// No description provided for @introBegin.
  ///
  /// In en, this message translates to:
  /// **'Begin'**
  String get introBegin;

  /// No description provided for @introAlreadyMember.
  ///
  /// In en, this message translates to:
  /// **'Already a member or student?'**
  String get introAlreadyMember;

  /// No description provided for @introSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get introSignIn;

  /// No description provided for @notificationBenefitInspirationTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily inspiration'**
  String get notificationBenefitInspirationTitle;

  /// No description provided for @notificationBenefitInspirationBody.
  ///
  /// In en, this message translates to:
  /// **'One short teaching each morning'**
  String get notificationBenefitInspirationBody;

  /// No description provided for @notificationBenefitLiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Live sessions'**
  String get notificationBenefitLiveTitle;

  /// No description provided for @notificationBenefitLiveBody.
  ///
  /// In en, this message translates to:
  /// **'A reminder before sessions you plan to join'**
  String get notificationBenefitLiveBody;

  /// No description provided for @notificationBenefitProgrammesTitle.
  ///
  /// In en, this message translates to:
  /// **'Your programmes'**
  String get notificationBenefitProgrammesTitle;

  /// No description provided for @notificationBenefitProgrammesBody.
  ///
  /// In en, this message translates to:
  /// **'Registration, payment and schedule changes'**
  String get notificationBenefitProgrammesBody;

  /// No description provided for @accessChoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'How would you like to begin?'**
  String get accessChoiceTitle;

  /// No description provided for @accessChoiceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Accounts come from the foundation’s own records — there’s nothing to create here.'**
  String get accessChoiceSubtitle;

  /// No description provided for @accessChoiceMemberTitle.
  ///
  /// In en, this message translates to:
  /// **'I’m a member or student'**
  String get accessChoiceMemberTitle;

  /// No description provided for @accessChoiceMemberBody.
  ///
  /// In en, this message translates to:
  /// **'Sign in with the email address JCF has on record. No password — we send a code.'**
  String get accessChoiceMemberBody;

  /// No description provided for @accessChoiceGuestTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore as a guest'**
  String get accessChoiceGuestTitle;

  /// No description provided for @accessChoiceGuestBody.
  ///
  /// In en, this message translates to:
  /// **'Browse public teachings, practices and programmes. Sign in whenever you’re ready.'**
  String get accessChoiceGuestBody;

  /// No description provided for @accessChoiceBecomeMember.
  ///
  /// In en, this message translates to:
  /// **'Want to become a member? Membership starts at a centre.'**
  String get accessChoiceBecomeMember;

  /// No description provided for @accessChoiceFindCentre.
  ///
  /// In en, this message translates to:
  /// **'Find a centre near you'**
  String get accessChoiceFindCentre;

  /// No description provided for @accessChoiceGuestFailure.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t continue as a guest. Please try again.'**
  String get accessChoiceGuestFailure;

  /// No description provided for @signInPhoneSub.
  ///
  /// In en, this message translates to:
  /// **'Use the number JCF has on record. We’ll text you a 6-digit code.'**
  String get signInPhoneSub;

  /// No description provided for @signInEmailSub.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address. We’ll send you a 6-digit code.'**
  String get signInEmailSub;

  /// No description provided for @phoneLocalFormatHint.
  ///
  /// In en, this message translates to:
  /// **'Local format works too — 024 412 3824.'**
  String get phoneLocalFormatHint;

  /// No description provided for @emailInvalidHint.
  ///
  /// In en, this message translates to:
  /// **'Enter a full email address, like name@example.com.'**
  String get emailInvalidHint;

  /// No description provided for @phonePrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Your number is only used to sign you in.'**
  String get phonePrivacyNote;

  /// No description provided for @emailPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Your email is only used to sign you in.'**
  String get emailPrivacyNote;

  /// No description provided for @codeExpiryHint.
  ///
  /// In en, this message translates to:
  /// **'Codes expire after 10 minutes. Paste works too.'**
  String get codeExpiryHint;

  /// No description provided for @resendTipTiming.
  ///
  /// In en, this message translates to:
  /// **'Codes can take up to a minute to arrive.'**
  String get resendTipTiming;

  /// No description provided for @resendTipRecord.
  ///
  /// In en, this message translates to:
  /// **'Check that the email address is spelled correctly.'**
  String get resendTipRecord;

  /// No description provided for @resendTipSpam.
  ///
  /// In en, this message translates to:
  /// **'Look in Spam or Promotions too.'**
  String get resendTipSpam;

  /// No description provided for @newCodeOnItsWay.
  ///
  /// In en, this message translates to:
  /// **'A new code is on its way to {destination}.'**
  String newCodeOnItsWay(String destination);

  /// No description provided for @sendToInstead.
  ///
  /// In en, this message translates to:
  /// **'Send to {destination} instead'**
  String sendToInstead(String destination);

  /// No description provided for @stillStuck.
  ///
  /// In en, this message translates to:
  /// **'Still stuck?'**
  String get stillStuck;

  /// No description provided for @contactYourCentre.
  ///
  /// In en, this message translates to:
  /// **'Contact your centre'**
  String get contactYourCentre;

  /// No description provided for @notFoundBadge.
  ///
  /// In en, this message translates to:
  /// **'No match found'**
  String get notFoundBadge;

  /// No description provided for @recordNotFoundBody.
  ///
  /// In en, this message translates to:
  /// **'No JCF record matches {identifier}. Accounts come from the foundation’s own records.'**
  String recordNotFoundBody(String identifier);

  /// No description provided for @notFoundTip.
  ///
  /// In en, this message translates to:
  /// **'Try the email address you gave your centre when you joined. If you’re new to JCF, membership starts at a centre.'**
  String get notFoundTip;

  /// No description provided for @tryDifferentDetail.
  ///
  /// In en, this message translates to:
  /// **'Try a different email'**
  String get tryDifferentDetail;

  /// No description provided for @findCentreToJoin.
  ///
  /// In en, this message translates to:
  /// **'Find a centre to become a member'**
  String get findCentreToJoin;

  /// No description provided for @pendingNoteBrowse.
  ///
  /// In en, this message translates to:
  /// **'You can keep browsing public teachings while you wait.'**
  String get pendingNoteBrowse;

  /// No description provided for @pendingNoteCentre.
  ///
  /// In en, this message translates to:
  /// **'Approvals are made by your centre, usually within a few days.'**
  String get pendingNoteCentre;

  /// No description provided for @sessionExpiredSafe.
  ///
  /// In en, this message translates to:
  /// **'Your progress and downloads are safe.'**
  String get sessionExpiredSafe;

  /// No description provided for @signOutNote.
  ///
  /// In en, this message translates to:
  /// **'Your progress stays with your account. Personal data saved on this phone is cleared.'**
  String get signOutNote;

  /// No description provided for @memberHomeTagline.
  ///
  /// In en, this message translates to:
  /// **'A more conscious you creates a brighter tomorrow.'**
  String get memberHomeTagline;

  /// No description provided for @memberNoCourse.
  ///
  /// In en, this message translates to:
  /// **'Nothing in progress yet'**
  String get memberNoCourse;

  /// No description provided for @browseCourses.
  ///
  /// In en, this message translates to:
  /// **'Browse courses'**
  String get browseCourses;

  /// No description provided for @memberNoUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Nothing scheduled yet'**
  String get memberNoUpcoming;

  /// No description provided for @browseActivities.
  ///
  /// In en, this message translates to:
  /// **'Browse activities'**
  String get browseActivities;

  /// Spoken label of the home bell.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Notifications} =1{Notifications, 1 unread} other{Notifications, {count} unread}}'**
  String notificationsUnread(int count);

  /// No description provided for @guestNotificationsLabel.
  ///
  /// In en, this message translates to:
  /// **'Notifications — sign in to see yours'**
  String get guestNotificationsLabel;

  /// No description provided for @guestNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to see your notifications'**
  String get guestNotificationsTitle;

  /// Shown above the student name on the student home.
  ///
  /// In en, this message translates to:
  /// **'Welcome back,'**
  String get welcomeBackLead;

  /// A programme level (a module of the course).
  ///
  /// In en, this message translates to:
  /// **'Level {number}'**
  String levelLabel(int number);

  /// No description provided for @continueLessonNumber.
  ///
  /// In en, this message translates to:
  /// **'Continue Lesson {number}'**
  String continueLessonNumber(int number);

  /// No description provided for @nextStepEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Next step'**
  String get nextStepEyebrow;

  /// No description provided for @lessonNumbered.
  ///
  /// In en, this message translates to:
  /// **'Lesson {number}: {title}'**
  String lessonNumbered(int number, String title);

  /// name is a level ("Level 2") or a lesson title.
  ///
  /// In en, this message translates to:
  /// **'Complete {name} to unlock'**
  String completeToUnlock(String name);

  /// Group heading on the More screen; upper-cased in code.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get moreGroupMe;

  /// No description provided for @moreGroupConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get moreGroupConnect;

  /// No description provided for @moreGroupGiveShop.
  ///
  /// In en, this message translates to:
  /// **'Give & shop'**
  String get moreGroupGiveShop;

  /// No description provided for @consultationsLabel.
  ///
  /// In en, this message translates to:
  /// **'Consultations'**
  String get consultationsLabel;

  /// No description provided for @myActivity.
  ///
  /// In en, this message translates to:
  /// **'My activity'**
  String get myActivity;

  /// No description provided for @volunteerLabel.
  ///
  /// In en, this message translates to:
  /// **'Volunteer'**
  String get volunteerLabel;

  /// No description provided for @testimoniesLabel.
  ///
  /// In en, this message translates to:
  /// **'Testimonies'**
  String get testimoniesLabel;

  /// No description provided for @monthlyPartner.
  ///
  /// In en, this message translates to:
  /// **'Monthly partner'**
  String get monthlyPartner;

  /// No description provided for @jcfOrganic.
  ///
  /// In en, this message translates to:
  /// **'JCF Organic'**
  String get jcfOrganic;

  /// No description provided for @closeLabel.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeLabel;

  /// No description provided for @saveAction.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveAction;

  /// Title of the share-card composer and the button that opens it
  ///
  /// In en, this message translates to:
  /// **'Share card'**
  String get shareCardTitle;

  /// Bottom-bar button that plays the inspiration audio; duration like 2:40
  ///
  /// In en, this message translates to:
  /// **'Listen · {duration}'**
  String listenWithDuration(String duration);

  /// No description provided for @listenAction.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get listenAction;

  /// No description provided for @shareCardStyle.
  ///
  /// In en, this message translates to:
  /// **'Style'**
  String get shareCardStyle;

  /// No description provided for @showLogoAndWebsite.
  ///
  /// In en, this message translates to:
  /// **'Show logo & website'**
  String get showLogoAndWebsite;

  /// No description provided for @moreOptions.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get moreOptions;

  /// No description provided for @muteLabel.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get muteLabel;

  /// No description provided for @unmuteLabel.
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get unmuteLabel;

  /// No description provided for @sendMessage.
  ///
  /// In en, this message translates to:
  /// **'Send message'**
  String get sendMessage;

  /// No description provided for @fullScreenLabel.
  ///
  /// In en, this message translates to:
  /// **'Full screen'**
  String get fullScreenLabel;

  /// No description provided for @exitFullScreenLabel.
  ///
  /// In en, this message translates to:
  /// **'Exit full screen'**
  String get exitFullScreenLabel;

  /// Placeholder in the live chat input
  ///
  /// In en, this message translates to:
  /// **'Say something kind…'**
  String get liveChatHint;

  /// No description provided for @reminderOnLabel.
  ///
  /// In en, this message translates to:
  /// **'Reminder on'**
  String get reminderOnLabel;

  /// No description provided for @setReminderLabel.
  ///
  /// In en, this message translates to:
  /// **'Set reminder'**
  String get setReminderLabel;

  /// A duration in whole hours
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hr} other{{count} hr}}'**
  String hoursShort(int count);

  /// No description provided for @shareCardFormatLabel.
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get shareCardFormatLabel;

  /// Live player subtitle: who leads the session
  ///
  /// In en, this message translates to:
  /// **'with {name}'**
  String withFacilitator(String name);

  /// Stat label under the hours of study
  ///
  /// In en, this message translates to:
  /// **'Hours learned'**
  String get learnSummaryHours;

  /// No description provided for @learnPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String learnPercent(int percent);

  /// Badge on the resume image, e.g. 'Video · 12 min left'
  ///
  /// In en, this message translates to:
  /// **'{type} · {minutes} min left'**
  String learnHeroBadge(String type, int minutes);

  /// No description provided for @learnLessonsOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{total, plural, =1{{done} of 1 lesson} other{{done} of {total} lessons}}'**
  String learnLessonsOfTotal(int done, int total);

  /// Up-next row meta, e.g. 'Audio · 14 min · Not started'
  ///
  /// In en, this message translates to:
  /// **'{type} · {minutes} min · {status}'**
  String learnUpNextMeta(String type, int minutes, String status);

  /// No description provided for @learnUpNextMetaNoDuration.
  ///
  /// In en, this message translates to:
  /// **'{type} · {status}'**
  String learnUpNextMetaNoDuration(String type, String status);

  /// No description provided for @practiceLibrary.
  ///
  /// In en, this message translates to:
  /// **'Practice library'**
  String get practiceLibrary;

  /// Ring centre, e.g. '5/7'
  ///
  /// In en, this message translates to:
  /// **'{done}/{goal}'**
  String practiceWeekRatio(int done, int goal);

  /// No description provided for @practiceWeekSemantics.
  ///
  /// In en, this message translates to:
  /// **'{done} of {goal} days practised this week'**
  String practiceWeekSemantics(int done, int goal);

  /// No description provided for @practiceDayDone.
  ///
  /// In en, this message translates to:
  /// **'{day}, practised'**
  String practiceDayDone(String day);

  /// No description provided for @practiceDayOpen.
  ///
  /// In en, this message translates to:
  /// **'{day}, not yet'**
  String practiceDayOpen(String day);

  /// Practice row meta, e.g. '25 min · Students'
  ///
  /// In en, this message translates to:
  /// **'{minutes} min · {detail}'**
  String practiceMetaLine(int minutes, String detail);

  /// No description provided for @practiceStartNamed.
  ///
  /// In en, this message translates to:
  /// **'Start {title}'**
  String practiceStartNamed(String title);

  /// No description provided for @practiceLibraryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No practices yet. Check back soon.'**
  String get practiceLibraryEmpty;

  /// No description provided for @practiceErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your practice'**
  String get practiceErrorTitle;

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get markAllRead;

  /// No description provided for @announcementsMarkedAllRead.
  ///
  /// In en, this message translates to:
  /// **'All announcements marked as read'**
  String get announcementsMarkedAllRead;

  /// No description provided for @announcementsEveryone.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get announcementsEveryone;

  /// No description provided for @announcementsCentre.
  ///
  /// In en, this message translates to:
  /// **'Centre'**
  String get announcementsCentre;

  /// Eyebrow on the pinned card; upper-cased in code
  ///
  /// In en, this message translates to:
  /// **'Pinned · from JCF'**
  String get announcementsPinnedFrom;

  /// No description provided for @announcementUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get announcementUnread;

  /// No description provided for @announcementsErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load announcements'**
  String get announcementsErrorTitle;

  /// No description provided for @announcementsFilteredEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here for this filter yet.'**
  String get announcementsFilteredEmpty;

  /// No description provided for @timeJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get timeJustNow;

  /// No description provided for @timeMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String timeMinutesAgo(int count);

  /// No description provided for @timeHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} h ago'**
  String timeHoursAgo(int count);

  /// No description provided for @timeYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get timeYesterday;

  /// No description provided for @searchCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get searchCancel;

  /// Filter chip with its result count, e.g. 'Teachings 12'
  ///
  /// In en, this message translates to:
  /// **'{label} {count}'**
  String searchFilterCount(String label, int count);

  /// No description provided for @searchFilterSemantics.
  ///
  /// In en, this message translates to:
  /// **'{label}, {count, plural, =1{1 result} other{{count} results}}'**
  String searchFilterSemantics(String label, int count);

  /// No description provided for @searchKindTeaching.
  ///
  /// In en, this message translates to:
  /// **'Teaching'**
  String get searchKindTeaching;

  /// No description provided for @searchPrivate.
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get searchPrivate;

  /// Result eyebrow, e.g. 'Teaching · Video'; upper-cased in code
  ///
  /// In en, this message translates to:
  /// **'{kind} · {detail}'**
  String searchEyebrow(String kind, String detail);

  /// No description provided for @searchCategoryHint.
  ///
  /// In en, this message translates to:
  /// **'Search {category}'**
  String searchCategoryHint(String category);

  /// No description provided for @searchResultsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 result} other{{count} results}}'**
  String searchResultsCount(int count);

  /// No description provided for @searchCategoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet.'**
  String get searchCategoryEmpty;

  /// Learn home tab
  ///
  /// In en, this message translates to:
  /// **'For you'**
  String get learnTabForYou;

  /// Learn home tab
  ///
  /// In en, this message translates to:
  /// **'Teachings'**
  String get learnTabTeachings;

  /// Learn home tab
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get learnTabCourses;

  /// Learn home tab
  ///
  /// In en, this message translates to:
  /// **'Music & chants'**
  String get learnTabMusic;

  /// Spoken label of the language chip on Learn home
  ///
  /// In en, this message translates to:
  /// **'Teaching languages: {languages}'**
  String learnContentLanguageButton(String languages);

  /// No description provided for @learnSearchTeachings.
  ///
  /// In en, this message translates to:
  /// **'Search teachings'**
  String get learnSearchTeachings;

  /// No description provided for @learnDownloadsSoon.
  ///
  /// In en, this message translates to:
  /// **'Downloads are coming in a later update.'**
  String get learnDownloadsSoon;

  /// Eyebrow; upper-cased in code
  ///
  /// In en, this message translates to:
  /// **'Continue watching'**
  String get learnContinueWatching;

  /// Eyebrow; upper-cased in code
  ///
  /// In en, this message translates to:
  /// **'Continue listening'**
  String get learnContinueListening;

  /// Eyebrow; upper-cased in code
  ///
  /// In en, this message translates to:
  /// **'Continue reading'**
  String get learnContinueReading;

  /// Eyebrow; upper-cased in code
  ///
  /// In en, this message translates to:
  /// **'Start here'**
  String get learnStartHere;

  /// No description provided for @learnAboutHours.
  ///
  /// In en, this message translates to:
  /// **'{hours, plural, =1{About 1 hour} other{About {hours} hours}}'**
  String learnAboutHours(int hours);

  /// No description provided for @learnAboutMinutes.
  ///
  /// In en, this message translates to:
  /// **'About {minutes} min'**
  String learnAboutMinutes(int minutes);

  /// Badge on teachings open to everyone
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get learnFree;

  /// No description provided for @learnNewTeachings.
  ///
  /// In en, this message translates to:
  /// **'New teachings'**
  String get learnNewTeachings;

  /// No description provided for @learnGuestTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep your place'**
  String get learnGuestTitle;

  /// No description provided for @learnGuestBody.
  ///
  /// In en, this message translates to:
  /// **'Sign in to save teachings and pick up where you left off.'**
  String get learnGuestBody;

  /// No description provided for @learnCoursesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No courses yet'**
  String get learnCoursesEmptyTitle;

  /// No description provided for @learnCoursesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Courses appear here as they are published.'**
  String get learnCoursesEmptyBody;

  /// No description provided for @learnTeachingCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No teachings} =1{1 teaching} other{{count} teachings}}'**
  String learnTeachingCount(int count);

  /// No description provided for @learnSortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get learnSortNewest;

  /// No description provided for @learnSortOldest.
  ///
  /// In en, this message translates to:
  /// **'Oldest'**
  String get learnSortOldest;

  /// No description provided for @learnSortShortest.
  ///
  /// In en, this message translates to:
  /// **'Shortest'**
  String get learnSortShortest;

  /// No description provided for @learnSortLongest.
  ///
  /// In en, this message translates to:
  /// **'Longest'**
  String get learnSortLongest;

  /// No description provided for @learnSortTitle.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get learnSortTitle;

  /// No description provided for @learnSortSemantics.
  ///
  /// In en, this message translates to:
  /// **'Sort: {order}'**
  String learnSortSemantics(String order);

  /// Lock line on a teaching that opens on the student path; path is a server value such as "InnerSpace path"
  ///
  /// In en, this message translates to:
  /// **'Students · {path}'**
  String learnLockedPath(String path);

  /// Language name
  ///
  /// In en, this message translates to:
  /// **'Twi'**
  String get learnLanguageTwi;

  /// No description provided for @learnFilterSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter teachings'**
  String get learnFilterSheetTitle;

  /// No description provided for @learnFilterFormat.
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get learnFilterFormat;

  /// No description provided for @learnFilterTopic.
  ///
  /// In en, this message translates to:
  /// **'Topic'**
  String get learnFilterTopic;

  /// No description provided for @learnFilterLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get learnFilterLanguage;

  /// No description provided for @learnFilterLength.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get learnFilterLength;

  /// No description provided for @learnLengthShort.
  ///
  /// In en, this message translates to:
  /// **'Under 10 min'**
  String get learnLengthShort;

  /// No description provided for @learnLengthMedium.
  ///
  /// In en, this message translates to:
  /// **'10–30 min'**
  String get learnLengthMedium;

  /// No description provided for @learnLengthLong.
  ///
  /// In en, this message translates to:
  /// **'Over 30 min'**
  String get learnLengthLong;

  /// No description provided for @learnFilterDownloadedSoon.
  ///
  /// In en, this message translates to:
  /// **'Available once downloads arrive.'**
  String get learnFilterDownloadedSoon;

  /// No description provided for @learnShowTeachings.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No teachings match} =1{Show 1 teaching} other{Show {count} teachings}}'**
  String learnShowTeachings(int count);

  /// Filter sheet button while the count loads
  ///
  /// In en, this message translates to:
  /// **'Show teachings'**
  String get learnShowResults;

  /// No description provided for @learnFiltersEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No teachings match'**
  String get learnFiltersEmptyTitle;

  /// No description provided for @learnFiltersEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Try fewer filters or another language.'**
  String get learnFiltersEmptyBody;

  /// No description provided for @learnResetFilters.
  ///
  /// In en, this message translates to:
  /// **'Reset filters'**
  String get learnResetFilters;

  /// No description provided for @learnLibraryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No teachings yet'**
  String get learnLibraryEmptyTitle;

  /// No description provided for @learnLibraryEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'New teachings appear here as they are published.'**
  String get learnLibraryEmptyBody;

  /// Eyebrow; upper-cased in code
  ///
  /// In en, this message translates to:
  /// **'Teachings · {count}'**
  String learnSearchResultsEyebrow(int count);

  /// No description provided for @learnSearchPrompt.
  ///
  /// In en, this message translates to:
  /// **'Search titles, topics and speakers.'**
  String get learnSearchPrompt;

  /// No description provided for @learnDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get learnDownload;

  /// No description provided for @learnDownloadSoonSemantics.
  ///
  /// In en, this message translates to:
  /// **'Download, coming soon'**
  String get learnDownloadSoonSemantics;

  /// No description provided for @learnSavedSnack.
  ///
  /// In en, this message translates to:
  /// **'Saved to your library'**
  String get learnSavedSnack;

  /// No description provided for @learnUnsavedSnack.
  ///
  /// In en, this message translates to:
  /// **'Removed from your library'**
  String get learnUnsavedSnack;

  /// No description provided for @learnSignInToSaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to save teachings'**
  String get learnSignInToSaveTitle;

  /// Text shared with a teaching link
  ///
  /// In en, this message translates to:
  /// **'{title} {url}'**
  String learnShareText(String title, String url);

  /// Eyebrow; upper-cased in code
  ///
  /// In en, this message translates to:
  /// **'Chapters'**
  String get learnChapters;

  /// No description provided for @learnChapterSemantics.
  ///
  /// In en, this message translates to:
  /// **'Play from {time}: {title}'**
  String learnChapterSemantics(String time, String title);

  /// No description provided for @learnPlaySemantics.
  ///
  /// In en, this message translates to:
  /// **'Play {title}'**
  String learnPlaySemantics(String title);

  /// No description provided for @learnPlayFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t open this teaching.'**
  String get learnPlayFailed;

  /// No description provided for @learnLoadTeachingFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load this teaching.'**
  String get learnLoadTeachingFailed;

  /// No description provided for @learnLockedPanelTitle.
  ///
  /// In en, this message translates to:
  /// **'Part of the student path'**
  String get learnLockedPanelTitle;

  /// Button; path is a server value such as "InnerSpace path"
  ///
  /// In en, this message translates to:
  /// **'About the {path}'**
  String learnAboutPath(String path);

  /// No description provided for @learnSimilarFree.
  ///
  /// In en, this message translates to:
  /// **'See similar free teachings'**
  String get learnSimilarFree;

  /// No description provided for @learnPrerequisiteUnlock.
  ///
  /// In en, this message translates to:
  /// **'Complete {prerequisite} to unlock {lesson}.'**
  String learnPrerequisiteUnlock(String prerequisite, String lesson);

  /// No description provided for @learnNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get learnNotNow;

  /// No description provided for @learnContentLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Teaching languages'**
  String get learnContentLanguageTitle;

  /// No description provided for @learnContentLanguageIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose the languages you\'d like to hear and read teachings in. The app\'s own language stays {appLanguage}.'**
  String learnContentLanguageIntro(String appLanguage);

  /// No description provided for @learnFallbackEnglish.
  ///
  /// In en, this message translates to:
  /// **'Fall back to English'**
  String get learnFallbackEnglish;

  /// No description provided for @learnFallbackEnglishSub.
  ///
  /// In en, this message translates to:
  /// **'When a teaching isn\'t in your languages yet'**
  String get learnFallbackEnglishSub;

  /// No description provided for @learnContentLanguageSaved.
  ///
  /// In en, this message translates to:
  /// **'Teaching languages saved'**
  String get learnContentLanguageSaved;

  /// No description provided for @learnContentLanguageNone.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one language.'**
  String get learnContentLanguageNone;

  /// No description provided for @learnMinRead.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min read'**
  String learnMinRead(int minutes);

  /// No description provided for @learnRetryLoad.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get learnRetryLoad;

  /// No description provided for @learnSortCourse.
  ///
  /// In en, this message translates to:
  /// **'Course order'**
  String get learnSortCourse;

  /// No description provided for @playerNowPlaying.
  ///
  /// In en, this message translates to:
  /// **'Now playing'**
  String get playerNowPlaying;

  /// No description provided for @playerMinimise.
  ///
  /// In en, this message translates to:
  /// **'Minimise player'**
  String get playerMinimise;

  /// Skip-back button on the players
  ///
  /// In en, this message translates to:
  /// **'{seconds, plural, =1{Back 1 second} other{Back {seconds} seconds}}'**
  String playerSkipBack(int seconds);

  /// Skip-forward button on the players
  ///
  /// In en, this message translates to:
  /// **'{seconds, plural, =1{Forward 1 second} other{Forward {seconds} seconds}}'**
  String playerSkipForward(int seconds);

  /// No description provided for @playerSpeed.
  ///
  /// In en, this message translates to:
  /// **'Playback speed'**
  String get playerSpeed;

  /// A playback speed, e.g. 1.25×; the number is already formatted for the locale
  ///
  /// In en, this message translates to:
  /// **'{speed}×'**
  String playerSpeedValue(String speed);

  /// No description provided for @playerPosition.
  ///
  /// In en, this message translates to:
  /// **'Playback position'**
  String get playerPosition;

  /// Spoken value of the scrubber, e.g. 8:12 of 24:36
  ///
  /// In en, this message translates to:
  /// **'{position} of {duration}'**
  String playerPositionValue(String position, String duration);

  /// No description provided for @playerSavesPlace.
  ///
  /// In en, this message translates to:
  /// **'Saves your place · Completes at 90%'**
  String get playerSavesPlace;

  /// No description provided for @playerChapterNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get playerChapterNow;

  /// Spoken label of the chapter that is playing
  ///
  /// In en, this message translates to:
  /// **'{time}, {title}, playing now'**
  String playerChapterSemantics(String time, String title);

  /// No description provided for @playerNextTeaching.
  ///
  /// In en, this message translates to:
  /// **'Next teaching'**
  String get playerNextTeaching;

  /// No description provided for @playerSleepTimer.
  ///
  /// In en, this message translates to:
  /// **'Sleep timer'**
  String get playerSleepTimer;

  /// No description provided for @playerSleepOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get playerSleepOff;

  /// No description provided for @playerSleepEndOfTrack.
  ///
  /// In en, this message translates to:
  /// **'End of track'**
  String get playerSleepEndOfTrack;

  /// Shown after choosing a sleep timer
  ///
  /// In en, this message translates to:
  /// **'Playback stops in {minutes} min'**
  String playerSleepSet(int minutes);

  /// No description provided for @playerSleepSetEnd.
  ///
  /// In en, this message translates to:
  /// **'Playback stops at the end of this track'**
  String get playerSleepSetEnd;

  /// No description provided for @playerQueue.
  ///
  /// In en, this message translates to:
  /// **'Queue'**
  String get playerQueue;

  /// Where a lesson sits in its course, e.g. 3 of 6
  ///
  /// In en, this message translates to:
  /// **'{index} of {total}'**
  String playerSeriesPosition(int index, int total);

  /// No description provided for @playerQueueUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This teaching opens on its own page.'**
  String get playerQueueUnavailable;

  /// No description provided for @playerLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t play this teaching.'**
  String get playerLoadFailed;

  /// Spoken label of the mini player
  ///
  /// In en, this message translates to:
  /// **'Now playing: {title}. Open player.'**
  String playerOpenSemantics(String title);

  /// No description provided for @playerStop.
  ///
  /// In en, this message translates to:
  /// **'Stop and close the player'**
  String get playerStop;

  /// No description provided for @learnOpensYouTube.
  ///
  /// In en, this message translates to:
  /// **'Opens YouTube'**
  String get learnOpensYouTube;

  /// No description provided for @learnOpensYouTubeNote.
  ///
  /// In en, this message translates to:
  /// **'This teaching plays on YouTube for now.'**
  String get learnOpensYouTubeNote;

  /// Hero play button of a YouTube-only teaching
  ///
  /// In en, this message translates to:
  /// **'Play {title} on YouTube'**
  String learnPlayOnYouTubeSemantics(String title);

  /// Hero button of a written teaching
  ///
  /// In en, this message translates to:
  /// **'Read {title}'**
  String learnReadSemantics(String title);

  /// No description provided for @readerTextSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get readerTextSize;

  /// No description provided for @readerTextSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get readerTextSmall;

  /// No description provided for @readerTextDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get readerTextDefault;

  /// No description provided for @readerTextLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get readerTextLarge;

  /// No description provided for @readerTextLargest.
  ///
  /// In en, this message translates to:
  /// **'Largest'**
  String get readerTextLargest;

  /// Link to the same teaching in another language
  ///
  /// In en, this message translates to:
  /// **'Also in {language}'**
  String readerAlsoIn(String language);

  /// No description provided for @readerMarkAsRead.
  ///
  /// In en, this message translates to:
  /// **'Mark as read'**
  String get readerMarkAsRead;

  /// No description provided for @readerMarkedRead.
  ///
  /// In en, this message translates to:
  /// **'Marked as read'**
  String get readerMarkedRead;

  /// No description provided for @readerProgress.
  ///
  /// In en, this message translates to:
  /// **'Reading progress'**
  String get readerProgress;

  /// No description provided for @readerEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'The text of this teaching isn\'t available yet.'**
  String get readerEmptyBody;

  /// No description provided for @continueTitle.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueTitle;

  /// No description provided for @continueWatching.
  ///
  /// In en, this message translates to:
  /// **'Watching'**
  String get continueWatching;

  /// No description provided for @continueListening.
  ///
  /// In en, this message translates to:
  /// **'Listening'**
  String get continueListening;

  /// No description provided for @continueRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from Continue'**
  String get continueRemove;

  /// No description provided for @continueRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed from Continue'**
  String get continueRemoved;

  /// No description provided for @continueEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing in progress'**
  String get continueEmptyTitle;

  /// No description provided for @continueEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Teachings you start will wait for you here.'**
  String get continueEmptyBody;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTitle;

  /// No description provided for @historyEntry.
  ///
  /// In en, this message translates to:
  /// **'Viewing and listening history'**
  String get historyEntry;

  /// No description provided for @historyClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get historyClearAll;

  /// No description provided for @historyClearTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear your history?'**
  String get historyClearTitle;

  /// No description provided for @historyClearBody.
  ///
  /// In en, this message translates to:
  /// **'Your course progress and finished lessons are kept.'**
  String get historyClearBody;

  /// No description provided for @historyClearConfirm.
  ///
  /// In en, this message translates to:
  /// **'Clear history'**
  String get historyClearConfirm;

  /// No description provided for @historyCleared.
  ///
  /// In en, this message translates to:
  /// **'History cleared'**
  String get historyCleared;

  /// Remove button on a history row
  ///
  /// In en, this message translates to:
  /// **'Remove {title} from history'**
  String historyRemove(String title);

  /// No description provided for @historyRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed from history'**
  String get historyRemoved;

  /// No description provided for @historyToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get historyToday;

  /// History row progress for a video, after the format
  ///
  /// In en, this message translates to:
  /// **'watched {percent}%'**
  String historyWatched(int percent);

  /// History row progress for audio, after the format
  ///
  /// In en, this message translates to:
  /// **'listened {percent}%'**
  String historyListened(int percent);

  /// No description provided for @historyOpened.
  ///
  /// In en, this message translates to:
  /// **'opened'**
  String get historyOpened;

  /// No description provided for @historyRead.
  ///
  /// In en, this message translates to:
  /// **'read'**
  String get historyRead;

  /// No description provided for @historyFinished.
  ///
  /// In en, this message translates to:
  /// **'finished'**
  String get historyFinished;

  /// No description provided for @historyEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No history yet'**
  String get historyEmptyTitle;

  /// No description provided for @historyEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Teachings you open or play will appear here.'**
  String get historyEmptyBody;

  /// No description provided for @historySignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to keep your history'**
  String get historySignInTitle;

  /// No description provided for @historySignInBody.
  ///
  /// In en, this message translates to:
  /// **'Your viewing and listening history is private to your account.'**
  String get historySignInBody;

  /// No description provided for @historyLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your history.'**
  String get historyLoadFailed;

  /// Course category chip and eyebrow
  ///
  /// In en, this message translates to:
  /// **'Awareness'**
  String get courseCategoryAwareness;

  /// Course category chip and eyebrow
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get courseCategoryPractice;

  /// Course category chip and eyebrow
  ///
  /// In en, this message translates to:
  /// **'Communication'**
  String get courseCategoryCommunication;

  /// Course category chip and eyebrow
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get courseCategoryOther;

  /// Course card badge: for signed-in members
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get courseAudienceMembers;

  /// Course card badge: students only
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get courseAudienceStudents;

  /// Course card badge: some lessons free, some for students
  ///
  /// In en, this message translates to:
  /// **'Free to start'**
  String get courseAudienceMixed;

  /// Course card progress, read by screen readers
  ///
  /// In en, this message translates to:
  /// **'{percent}% complete'**
  String courseProgressPercent(int percent);

  /// No description provided for @courseCategoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No courses in this category yet.'**
  String get courseCategoryEmpty;

  /// Eyebrow on the course page; upper-cased in code
  ///
  /// In en, this message translates to:
  /// **'Course · {category}'**
  String courseEyebrow(String category);

  /// Eyebrow on the course page when the course has no category; upper-cased in code
  ///
  /// In en, this message translates to:
  /// **'Course'**
  String get courseEyebrowPlain;

  /// No description provided for @courseModulesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 module} other{{count} modules}}'**
  String courseModulesCount(int count);

  /// Who leads the course, after the counts
  ///
  /// In en, this message translates to:
  /// **'with {name}'**
  String courseWithFacilitator(String name);

  /// Progress count, e.g. lessons or modules done
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String courseCountOf(int done, int total);

  /// Primary action on a course not yet started
  ///
  /// In en, this message translates to:
  /// **'Start course'**
  String get courseStart;

  /// Primary action on a course in progress
  ///
  /// In en, this message translates to:
  /// **'Continue · Lesson {index}'**
  String courseContinueLesson(int index);

  /// Primary action on a finished course
  ///
  /// In en, this message translates to:
  /// **'Review course'**
  String get courseReview;

  /// Course progress screen title and its button
  ///
  /// In en, this message translates to:
  /// **'Your progress'**
  String get courseYourProgress;

  /// No description provided for @courseDownloadAll.
  ///
  /// In en, this message translates to:
  /// **'Download all'**
  String get courseDownloadAll;

  /// Screen reader label of the disabled download-all button
  ///
  /// In en, this message translates to:
  /// **'Download all, coming soon'**
  String get courseDownloadAllSoon;

  /// Module heading on the course page; upper-cased in code
  ///
  /// In en, this message translates to:
  /// **'Module {index} · {title}'**
  String courseModuleHeader(int index, String title);

  /// Module heading when the module has no title; upper-cased in code
  ///
  /// In en, this message translates to:
  /// **'Module {index}'**
  String courseModuleNumber(int index);

  /// A numbered lesson or module title
  ///
  /// In en, this message translates to:
  /// **'{index} · {title}'**
  String courseNumbered(int index, String title);

  /// Lesson state on the course page
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get courseLessonDone;

  /// How far into a lesson in progress
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String courseLessonPercent(int percent);

  /// A lesson waiting on another
  ///
  /// In en, this message translates to:
  /// **'Finish {title} to unlock'**
  String courseLessonFinishFirst(String title);

  /// Screen reader label of a lesson row; details are its format, length and state
  ///
  /// In en, this message translates to:
  /// **'Lesson {index}, {title}. {details}'**
  String courseLessonSemantics(int index, String title, String details);

  /// Screen reader state of a lesson in progress
  ///
  /// In en, this message translates to:
  /// **'In progress, {percent} percent'**
  String courseStateInProgressPercent(int percent);

  /// No description provided for @courseNoLessons.
  ///
  /// In en, this message translates to:
  /// **'This course has no lessons yet.'**
  String get courseNoLessons;

  /// Where a lesson sits in its course
  ///
  /// In en, this message translates to:
  /// **'Module {module} · Lesson {index} of {total}'**
  String courseContextPosition(int module, int index, int total);

  /// Where a lesson sits in a course without modules
  ///
  /// In en, this message translates to:
  /// **'Lesson {index} of {total}'**
  String courseContextPositionNoModule(int index, int total);

  /// No description provided for @courseBackToCourse.
  ///
  /// In en, this message translates to:
  /// **'Back to course'**
  String get courseBackToCourse;

  /// Previous / next lesson buttons
  ///
  /// In en, this message translates to:
  /// **'Lesson {index}'**
  String courseLessonNumber(int index);

  /// No description provided for @coursePreviousSemantics.
  ///
  /// In en, this message translates to:
  /// **'Previous lesson: {title}'**
  String coursePreviousSemantics(String title);

  /// No description provided for @courseNextSemantics.
  ///
  /// In en, this message translates to:
  /// **'Next lesson: {title}'**
  String courseNextSemantics(String title);

  /// Eyebrow; upper-cased in code
  ///
  /// In en, this message translates to:
  /// **'Resources'**
  String get courseResources;

  /// Resource kind
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get courseResourcePdf;

  /// Resource kind
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get courseResourceLink;

  /// No description provided for @courseResourceOpensOutside.
  ///
  /// In en, this message translates to:
  /// **'Opens outside the app'**
  String get courseResourceOpensOutside;

  /// No description provided for @courseResourceOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t open this resource.'**
  String get courseResourceOpenFailed;

  /// No description provided for @courseTimeToGo.
  ///
  /// In en, this message translates to:
  /// **'About {time} to go'**
  String courseTimeToGo(String time);

  /// A length of time
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String courseHoursMinutes(int hours, int minutes);

  /// A length of time in whole hours
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String courseHours(int hours);

  /// Progress stat label
  ///
  /// In en, this message translates to:
  /// **'Time spent'**
  String get courseTimeSpent;

  /// Progress stat label
  ///
  /// In en, this message translates to:
  /// **'Day streak'**
  String get courseDayStreak;

  /// Progress stat label
  ///
  /// In en, this message translates to:
  /// **'Modules done'**
  String get courseModulesDone;

  /// Eyebrow; upper-cased in code
  ///
  /// In en, this message translates to:
  /// **'By module'**
  String get courseByModule;

  /// Course progress card before the course is finished: what earns the course certificate (D-168).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Finish the lesson to receive your course certificate.} other{Finish all {count} lessons to receive your course certificate.}}'**
  String courseCertificateNote(int count);

  /// Course progress card when every lesson is done but the certificate is not issued yet (enrolment course waiting on its levels, D-191).
  ///
  /// In en, this message translates to:
  /// **'You\'ve finished every lesson in this course.'**
  String get courseCertificateDone;

  /// No description provided for @courseRingSemantics.
  ///
  /// In en, this message translates to:
  /// **'{percent} percent complete'**
  String courseRingSemantics(int percent);

  /// No description provided for @courseProgressSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to see your progress'**
  String get courseProgressSignInTitle;

  /// No description provided for @courseProgressSignInBody.
  ///
  /// In en, this message translates to:
  /// **'Your course progress is kept with your account.'**
  String get courseProgressSignInBody;

  /// No description provided for @courseLastActivity.
  ///
  /// In en, this message translates to:
  /// **'Last activity: {when}'**
  String courseLastActivity(String when);

  /// One track's kind, a chant
  ///
  /// In en, this message translates to:
  /// **'Chant'**
  String get musicTypeChant;

  /// One track's kind, a song
  ///
  /// In en, this message translates to:
  /// **'Song'**
  String get musicTypeSong;

  /// One track's kind, music without words
  ///
  /// In en, this message translates to:
  /// **'Instrumental'**
  String get musicTypeInstrumental;

  /// One track's kind, audio for falling asleep
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get musicTypeSleep;

  /// Music library filter chip
  ///
  /// In en, this message translates to:
  /// **'Chants'**
  String get musicKindChants;

  /// Music library filter chip
  ///
  /// In en, this message translates to:
  /// **'Songs'**
  String get musicKindSongs;

  /// Music library filter chip
  ///
  /// In en, this message translates to:
  /// **'Instrumental'**
  String get musicKindInstrumental;

  /// Music library filter chip
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get musicKindSleep;

  /// Eyebrow over the featured playlist; upper-cased in code
  ///
  /// In en, this message translates to:
  /// **'Playlist of the week'**
  String get musicPlaylistOfWeek;

  /// Spoken label of a playlist's play button
  ///
  /// In en, this message translates to:
  /// **'Play {title}'**
  String musicPlayPlaylist(String title);

  /// Spoken label of a track row
  ///
  /// In en, this message translates to:
  /// **'Play {title}'**
  String musicPlayTrack(String title);

  /// Section title
  ///
  /// In en, this message translates to:
  /// **'Recently played'**
  String get musicRecentlyPlayed;

  /// Tooltip of the search button
  ///
  /// In en, this message translates to:
  /// **'Search music'**
  String get musicSearchAction;

  /// Search field hint
  ///
  /// In en, this message translates to:
  /// **'Search chants and songs'**
  String get musicSearchHint;

  /// No description provided for @musicEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get musicEmptyTitle;

  /// No description provided for @musicEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'New tracks appear here as JCF adds them.'**
  String get musicEmptyBody;

  /// No description provided for @musicNoResults.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches “{query}”'**
  String musicNoResults(String query);

  /// No description provided for @musicNoResultsBody.
  ///
  /// In en, this message translates to:
  /// **'Try another word or a shorter search.'**
  String get musicNoResultsBody;

  /// No description provided for @musicLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load the music.'**
  String get musicLoadFailed;

  /// No description provided for @musicPlayFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t play this track.'**
  String get musicPlayFailed;

  /// No description provided for @musicAddToPlaylist.
  ///
  /// In en, this message translates to:
  /// **'Add to playlist'**
  String get musicAddToPlaylist;

  /// Tooltip of a track row's add button
  ///
  /// In en, this message translates to:
  /// **'Add {title} to a playlist'**
  String musicAddTrackToPlaylist(String title);

  /// No description provided for @musicChantCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 chant} other{{count} chants}}'**
  String musicChantCount(int count);

  /// No description provided for @musicTrackCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 track} other{{count} tracks}}'**
  String musicTrackCount(int count);

  /// A file size in megabytes; size is already formatted
  ///
  /// In en, this message translates to:
  /// **'{size} MB'**
  String musicSizeMb(String size);

  /// No description provided for @musicSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to save and make playlists'**
  String get musicSignInTitle;

  /// No description provided for @musicSignInBody.
  ///
  /// In en, this message translates to:
  /// **'What you save and the playlists you make are kept with your account.'**
  String get musicSignInBody;

  /// Spoken label of the repeat control
  ///
  /// In en, this message translates to:
  /// **'Repeat count'**
  String get chantRepeat;

  /// Title of the repeat sheet
  ///
  /// In en, this message translates to:
  /// **'Repeat this chant'**
  String get chantRepeatTitle;

  /// A repeat-count choice
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Play once} other{{count} times}}'**
  String chantRepeatTimes(int count);

  /// The endless repeat choice
  ///
  /// In en, this message translates to:
  /// **'Repeat until I stop'**
  String get chantRepeatForever;

  /// Under the scrubber, e.g. Repeat 2 of 3
  ///
  /// In en, this message translates to:
  /// **'Repeat {pass} of {total}'**
  String chantRepeatProgress(int pass, int total);

  /// Under the scrubber when repeating endlessly
  ///
  /// In en, this message translates to:
  /// **'Repeat {pass} · until you stop'**
  String chantRepeatForeverProgress(int pass);

  /// No description provided for @chantPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous track'**
  String get chantPrevious;

  /// No description provided for @chantNext.
  ///
  /// In en, this message translates to:
  /// **'Next track'**
  String get chantNext;

  /// Tab with the words of a chant
  ///
  /// In en, this message translates to:
  /// **'Words'**
  String get chantWords;

  /// Tab with what the words mean
  ///
  /// In en, this message translates to:
  /// **'Meaning'**
  String get chantMeaning;

  /// No description provided for @chantNoWords.
  ///
  /// In en, this message translates to:
  /// **'There are no words for this track.'**
  String get chantNoWords;

  /// No description provided for @chantNoMeaning.
  ///
  /// In en, this message translates to:
  /// **'No meaning has been added yet.'**
  String get chantNoMeaning;

  /// No description provided for @playlistsTitle.
  ///
  /// In en, this message translates to:
  /// **'Playlists'**
  String get playlistsTitle;

  /// Eyebrow; upper-cased in code
  ///
  /// In en, this message translates to:
  /// **'From JCF'**
  String get playlistsFromJcf;

  /// Eyebrow over the member's playlists; upper-cased in code
  ///
  /// In en, this message translates to:
  /// **'Yours'**
  String get playlistsYours;

  /// No description provided for @playlistsEmptyJcf.
  ///
  /// In en, this message translates to:
  /// **'JCF playlists will appear here.'**
  String get playlistsEmptyJcf;

  /// No description provided for @playlistsEmptyMine.
  ///
  /// In en, this message translates to:
  /// **'You have no playlists yet.'**
  String get playlistsEmptyMine;

  /// No description provided for @playlistsSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Make your own playlists'**
  String get playlistsSignInTitle;

  /// No description provided for @playlistsSignInBody.
  ///
  /// In en, this message translates to:
  /// **'Sign in to keep chants and teachings together, just for you.'**
  String get playlistsSignInBody;

  /// No description provided for @playlistNew.
  ///
  /// In en, this message translates to:
  /// **'New playlist'**
  String get playlistNew;

  /// Playlist name field label
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get playlistNameLabel;

  /// No description provided for @playlistNameHint.
  ///
  /// In en, this message translates to:
  /// **'For example, Before sleep'**
  String get playlistNameHint;

  /// No description provided for @playlistNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Give the playlist a name.'**
  String get playlistNameRequired;

  /// No description provided for @playlistCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get playlistCreate;

  /// No description provided for @playlistCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get playlistCancel;

  /// No description provided for @playlistCreated.
  ///
  /// In en, this message translates to:
  /// **'Playlist created'**
  String get playlistCreated;

  /// No description provided for @playlistRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get playlistRename;

  /// No description provided for @playlistRenameTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename playlist'**
  String get playlistRenameTitle;

  /// No description provided for @playlistRenamed.
  ///
  /// In en, this message translates to:
  /// **'Playlist renamed'**
  String get playlistRenamed;

  /// No description provided for @playlistDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete playlist'**
  String get playlistDelete;

  /// No description provided for @playlistDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete “{title}”?'**
  String playlistDeleteTitle(String title);

  /// No description provided for @playlistDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'The playlist is removed from your account. Its chants and teachings stay in the library.'**
  String get playlistDeleteBody;

  /// No description provided for @playlistDeleted.
  ///
  /// In en, this message translates to:
  /// **'Playlist deleted'**
  String get playlistDeleted;

  /// Tooltip of a more-options button
  ///
  /// In en, this message translates to:
  /// **'Options for {title}'**
  String playlistOptions(String title);

  /// No description provided for @playlistItemCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Empty} =1{1 item} other{{count} items}}'**
  String playlistItemCount(int count);

  /// No description provided for @playlistCuratedByJcf.
  ///
  /// In en, this message translates to:
  /// **'Curated by JCF'**
  String get playlistCuratedByJcf;

  /// No description provided for @playlistYours.
  ///
  /// In en, this message translates to:
  /// **'Your playlist'**
  String get playlistYours;

  /// No description provided for @playlistPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get playlistPlay;

  /// No description provided for @playlistShuffle.
  ///
  /// In en, this message translates to:
  /// **'Shuffle'**
  String get playlistShuffle;

  /// size is already formatted, e.g. 41 MB
  ///
  /// In en, this message translates to:
  /// **'Download all · {size}'**
  String playlistDownloadAll(String size);

  /// No description provided for @playlistEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'This playlist is empty'**
  String get playlistEmptyTitle;

  /// No description provided for @playlistEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add chants and teachings from the library or the player.'**
  String get playlistEmptyBody;

  /// No description provided for @playlistNothingToPlay.
  ///
  /// In en, this message translates to:
  /// **'Nothing in this playlist can play here yet.'**
  String get playlistNothingToPlay;

  /// No description provided for @playlistLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load this playlist.'**
  String get playlistLoadFailed;

  /// No description provided for @playlistMoveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get playlistMoveUp;

  /// No description provided for @playlistMoveDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get playlistMoveDown;

  /// No description provided for @playlistRemoveItem.
  ///
  /// In en, this message translates to:
  /// **'Remove from playlist'**
  String get playlistRemoveItem;

  /// No description provided for @playlistItemRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed from {title}'**
  String playlistItemRemoved(String title);

  /// No description provided for @playlistAdded.
  ///
  /// In en, this message translates to:
  /// **'Added to {title}'**
  String playlistAdded(String title);

  /// No description provided for @playlistAlreadyIn.
  ///
  /// In en, this message translates to:
  /// **'Already in {title}'**
  String playlistAlreadyIn(String title);

  /// The Saved screen title and its entry points
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get savedScreenTitle;

  /// The All chip with how many are saved
  ///
  /// In en, this message translates to:
  /// **'All {count}'**
  String savedAllCount(int count);

  /// Saved filter chip for chants and songs
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get savedKindMusic;

  /// Saved filter chip
  ///
  /// In en, this message translates to:
  /// **'Inspirations'**
  String get savedKindInspirations;

  /// Saved filter chip
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get savedKindActivities;

  /// Saved filter chip for live replays
  ///
  /// In en, this message translates to:
  /// **'Replays'**
  String get savedKindReplays;

  /// Row eyebrow, e.g. Teaching · Video; upper-cased in code
  ///
  /// In en, this message translates to:
  /// **'Teaching · {kind}'**
  String savedEyebrowTeaching(String kind);

  /// Row eyebrow; upper-cased in code
  ///
  /// In en, this message translates to:
  /// **'Playlist'**
  String get savedEyebrowPlaylist;

  /// Row eyebrow; upper-cased in code
  ///
  /// In en, this message translates to:
  /// **'Inspiration'**
  String get savedEyebrowInspiration;

  /// Row eyebrow; upper-cased in code
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get savedEyebrowActivity;

  /// when is a relative time, e.g. Saved Mon
  ///
  /// In en, this message translates to:
  /// **'Saved {when}'**
  String savedOn(String when);

  /// Tooltip of a row's unsave button
  ///
  /// In en, this message translates to:
  /// **'Remove {title} from saved'**
  String savedRemove(String title);

  /// No description provided for @savedRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed from saved'**
  String get savedRemoved;

  /// No description provided for @savedUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get savedUndo;

  /// No description provided for @savedEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing saved yet'**
  String get savedEmptyTitle;

  /// No description provided for @savedEmptyKind.
  ///
  /// In en, this message translates to:
  /// **'Nothing saved here'**
  String get savedEmptyKind;

  /// No description provided for @savedEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Tap Save on a teaching, chant or inspiration to keep it here.'**
  String get savedEmptyBody;

  /// No description provided for @savedSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to see what you saved'**
  String get savedSignInTitle;

  /// No description provided for @savedSignInBody.
  ///
  /// In en, this message translates to:
  /// **'Teachings, chants and inspirations you save are kept with your account.'**
  String get savedSignInBody;

  /// No description provided for @savedLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load what you saved.'**
  String get savedLoadFailed;

  /// A size in gigabytes; size is already formatted
  ///
  /// In en, this message translates to:
  /// **'{size} GB'**
  String sizeGb(String size);

  /// Button label once a teaching or chant is on the device
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get learnDownloaded;

  /// No description provided for @learnFilterDownloadedNote.
  ///
  /// In en, this message translates to:
  /// **'Only what is on this device; works without internet'**
  String get learnFilterDownloadedNote;

  /// Short action that opens Manage downloads
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get downloadsManage;

  /// Screen title, design 5.21
  ///
  /// In en, this message translates to:
  /// **'Manage downloads'**
  String get downloadsManageTitle;

  /// Snack action that opens Downloads
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get downloadsView;

  /// No description provided for @downloadsSettingsSub.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi only, quality and storage'**
  String get downloadsSettingsSub;

  /// No description provided for @downloadsSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to download'**
  String get downloadsSignInTitle;

  /// No description provided for @downloadsSignInBody.
  ///
  /// In en, this message translates to:
  /// **'Downloads are kept with your account, so teachings and chants play without internet.'**
  String get downloadsSignInBody;

  /// No description provided for @downloadsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing downloaded yet'**
  String get downloadsEmptyTitle;

  /// No description provided for @downloadsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Download a teaching, a course or a chant to keep it for times without internet.'**
  String get downloadsEmptyBody;

  /// No description provided for @downloadsBrowse.
  ///
  /// In en, this message translates to:
  /// **'Browse teachings'**
  String get downloadsBrowse;

  /// Downloads banner; size is already formatted
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item ready without internet · {size}} other{{count} items ready without internet · {size}}}'**
  String downloadsReady(int count, String size);

  /// No description provided for @downloadsInProgressCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 download in progress} other{{count} downloads in progress}}'**
  String downloadsInProgressCount(int count);

  /// Eyebrow, upper-cased in code
  ///
  /// In en, this message translates to:
  /// **'In progress · {count}'**
  String downloadsInProgressHeader(int count);

  /// Beside a group eyebrow: item count and formatted size
  ///
  /// In en, this message translates to:
  /// **'{count} · {size}'**
  String downloadsGroupSummary(int count, String size);

  /// No description provided for @downloadsGroupCourses.
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get downloadsGroupCourses;

  /// No description provided for @downloadsGroupMusic.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get downloadsGroupMusic;

  /// Downloaded lessons of a course
  ///
  /// In en, this message translates to:
  /// **'{total, plural, =1{{done} of 1 lesson} other{{done} of {total} lessons}}'**
  String downloadsCourseLessons(int done, int total);

  /// Part of a joined meta line, hence lower case
  ///
  /// In en, this message translates to:
  /// **'used by your alarm'**
  String get downloadsUsedByAlarm;

  /// No description provided for @downloadsStorage.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get downloadsStorage;

  /// Sizes are already formatted
  ///
  /// In en, this message translates to:
  /// **'{used} of {limit} limit'**
  String downloadsStorageOf(String used, String limit);

  /// No description provided for @downloadsWifiOnly.
  ///
  /// In en, this message translates to:
  /// **'Download on Wi-Fi only'**
  String get downloadsWifiOnly;

  /// No description provided for @downloadsWifiOnlyNote.
  ///
  /// In en, this message translates to:
  /// **'Saves your mobile data'**
  String get downloadsWifiOnlyNote;

  /// No description provided for @downloadsQuality.
  ///
  /// In en, this message translates to:
  /// **'Video quality'**
  String get downloadsQuality;

  /// No description provided for @downloadsQualityNote.
  ///
  /// In en, this message translates to:
  /// **'Applies to new video downloads. Audio has one quality.'**
  String get downloadsQualityNote;

  /// No description provided for @downloadsQualityStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard (saves data)'**
  String get downloadsQualityStandard;

  /// No description provided for @downloadsQualityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get downloadsQualityHigh;

  /// No description provided for @downloadsLimit.
  ///
  /// In en, this message translates to:
  /// **'Storage limit'**
  String get downloadsLimit;

  /// No description provided for @downloadsLimitNote.
  ///
  /// In en, this message translates to:
  /// **'Downloads stop when they would go over this.'**
  String get downloadsLimitNote;

  /// No description provided for @downloadsRemoveAll.
  ///
  /// In en, this message translates to:
  /// **'Remove all downloads'**
  String get downloadsRemoveAll;

  /// No description provided for @downloadsRemoveAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove all downloads?'**
  String get downloadsRemoveAllTitle;

  /// No description provided for @downloadsRemoveAllBody.
  ///
  /// In en, this message translates to:
  /// **'Everything downloaded is removed from this device. You can download it again later.'**
  String get downloadsRemoveAllBody;

  /// No description provided for @downloadsRemoveAllConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove all'**
  String get downloadsRemoveAllConfirm;

  /// No description provided for @downloadsRemovedAll.
  ///
  /// In en, this message translates to:
  /// **'All downloads removed'**
  String get downloadsRemovedAll;

  /// D-123; days is the expiry period
  ///
  /// In en, this message translates to:
  /// **'Downloads play without internet for {days} days, then the app checks online that you can still keep them.'**
  String downloadsExpiryNote(int days);

  /// No description provided for @downloadQueued.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Downloading…} other{Downloading {count} items…}}'**
  String downloadQueued(int count);

  /// No description provided for @downloadAlready.
  ///
  /// In en, this message translates to:
  /// **'Already downloaded or on its way'**
  String get downloadAlready;

  /// No description provided for @downloadSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to download'**
  String get downloadSignIn;

  /// No description provided for @downloadUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This can\'t be downloaded'**
  String get downloadUnavailable;

  /// No description provided for @downloadOffline.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Connect to download.'**
  String get downloadOffline;

  /// No description provided for @downloadWifiRequired.
  ///
  /// In en, this message translates to:
  /// **'Connect to Wi-Fi, or turn off Wi-Fi only.'**
  String get downloadWifiRequired;

  /// No description provided for @downloadOverCap.
  ///
  /// In en, this message translates to:
  /// **'Not enough room under your storage limit.'**
  String get downloadOverCap;

  /// No description provided for @downloadRemoved.
  ///
  /// In en, this message translates to:
  /// **'Download removed'**
  String get downloadRemoved;

  /// Delete button tooltip
  ///
  /// In en, this message translates to:
  /// **'Remove {title}'**
  String downloadRemove(String title);

  /// D-123
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Expires in 1 day} other{Expires in {days} days}}'**
  String downloadExpiresIn(int days);

  /// No description provided for @downloadExpiresToday.
  ///
  /// In en, this message translates to:
  /// **'Expires today'**
  String get downloadExpiresToday;

  /// No description provided for @downloadExpiredRenew.
  ///
  /// In en, this message translates to:
  /// **'Expired — connect to renew'**
  String get downloadExpiredRenew;

  /// No description provided for @downloadExpiredOffline.
  ///
  /// In en, this message translates to:
  /// **'This download has expired. Connect to the internet to renew it.'**
  String get downloadExpiredOffline;

  /// No description provided for @downloadAccessEnded.
  ///
  /// In en, this message translates to:
  /// **'This is no longer available to you, so it was removed.'**
  String get downloadAccessEnded;

  /// No description provided for @downloadDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading…'**
  String get downloadDownloading;

  /// Download progress
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String downloadPercent(int percent);

  /// Sizes are already formatted, e.g. 38 MB of 59 MB
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String downloadProgressOf(String done, String total);

  /// progress is already formatted
  ///
  /// In en, this message translates to:
  /// **'Paused · {progress}'**
  String downloadPausedAt(String progress);

  /// No description provided for @downloadWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting to start'**
  String get downloadWaiting;

  /// No description provided for @downloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed — connection lost'**
  String get downloadFailed;

  /// No description provided for @downloadRetryShort.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get downloadRetryShort;

  /// No description provided for @downloadRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry {title}'**
  String downloadRetry(String title);

  /// No description provided for @downloadPause.
  ///
  /// In en, this message translates to:
  /// **'Pause download of {title}'**
  String downloadPause(String title);

  /// No description provided for @downloadResume.
  ///
  /// In en, this message translates to:
  /// **'Resume download of {title}'**
  String downloadResume(String title);

  /// No description provided for @downloadCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel download of {title}'**
  String downloadCancel(String title);

  /// Screen reader, announced as it changes
  ///
  /// In en, this message translates to:
  /// **'{title}, {percent}% downloaded'**
  String downloadProgressSemantics(String title, int percent);

  /// Design 5.19
  ///
  /// In en, this message translates to:
  /// **'Wake-up chant'**
  String get alarmTitle;

  /// No description provided for @alarmOn.
  ///
  /// In en, this message translates to:
  /// **'Alarm on'**
  String get alarmOn;

  /// No description provided for @alarmOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get alarmOff;

  /// Time until the alarm rings
  ///
  /// In en, this message translates to:
  /// **'in {hours} h {minutes} min'**
  String alarmIn(int hours, int minutes);

  /// No description provided for @alarmTimeSemantics.
  ///
  /// In en, this message translates to:
  /// **'Alarm time, {time}. Change'**
  String alarmTimeSemantics(String time);

  /// No description provided for @alarmRepeatOnce.
  ///
  /// In en, this message translates to:
  /// **'Rings once'**
  String get alarmRepeatOnce;

  /// No description provided for @alarmRepeatDaily.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get alarmRepeatDaily;

  /// No description provided for @alarmRepeatDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day a week} other{{count} days a week}}'**
  String alarmRepeatDays(int count);

  /// No description provided for @alarmChooseChant.
  ///
  /// In en, this message translates to:
  /// **'Choose a chant'**
  String get alarmChooseChant;

  /// No description provided for @alarmChooseChantNote.
  ///
  /// In en, this message translates to:
  /// **'Only downloaded chants can wake you, so the alarm works without internet.'**
  String get alarmChooseChantNote;

  /// No description provided for @alarmNoChants.
  ///
  /// In en, this message translates to:
  /// **'You have no downloaded chants yet.'**
  String get alarmNoChants;

  /// No description provided for @alarmBrowseChants.
  ///
  /// In en, this message translates to:
  /// **'Browse chants'**
  String get alarmBrowseChants;

  /// No description provided for @alarmNoChantChosen.
  ///
  /// In en, this message translates to:
  /// **'No chant yet'**
  String get alarmNoChantChosen;

  /// No description provided for @alarmChantNotDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Not downloaded'**
  String get alarmChantNotDownloaded;

  /// No description provided for @alarmChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get alarmChoose;

  /// No description provided for @alarmChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get alarmChange;

  /// No description provided for @alarmChantSemantics.
  ///
  /// In en, this message translates to:
  /// **'Wake-up chant: {title}. Change'**
  String alarmChantSemantics(String title);

  /// No description provided for @alarmDownloadChant.
  ///
  /// In en, this message translates to:
  /// **'Download this chant'**
  String get alarmDownloadChant;

  /// No description provided for @alarmRiseGently.
  ///
  /// In en, this message translates to:
  /// **'Rise gently'**
  String get alarmRiseGently;

  /// No description provided for @alarmRiseGentlyNote.
  ///
  /// In en, this message translates to:
  /// **'Volume builds over 60 seconds'**
  String get alarmRiseGentlyNote;

  /// No description provided for @alarmSnooze.
  ///
  /// In en, this message translates to:
  /// **'Snooze'**
  String get alarmSnooze;

  /// No description provided for @alarmSnoozeNote.
  ///
  /// In en, this message translates to:
  /// **'10 minutes'**
  String get alarmSnoozeNote;

  /// Notification and snack action
  ///
  /// In en, this message translates to:
  /// **'Snooze 10 min'**
  String get alarmSnoozeAction;

  /// D-09, D-156: the honest iOS limitation
  ///
  /// In en, this message translates to:
  /// **'On iPhone the alarm is a notification: it plays a short sound, and the chant starts when you open it. Keep notifications and sound on.'**
  String get alarmIosNote;

  /// No description provided for @alarmSave.
  ///
  /// In en, this message translates to:
  /// **'Save alarm'**
  String get alarmSave;

  /// No description provided for @alarmSaved.
  ///
  /// In en, this message translates to:
  /// **'Alarm set for {time}'**
  String alarmSaved(String time);

  /// No description provided for @alarmTurnedOff.
  ///
  /// In en, this message translates to:
  /// **'Alarm turned off'**
  String get alarmTurnedOff;

  /// No description provided for @alarmChooseChantFirst.
  ///
  /// In en, this message translates to:
  /// **'Choose a chant first'**
  String get alarmChooseChantFirst;

  /// No description provided for @alarmNeedsDownload.
  ///
  /// In en, this message translates to:
  /// **'Download the chant first, so the alarm works without internet.'**
  String get alarmNeedsDownload;

  /// No description provided for @alarmPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Turn on notifications for JCF so the alarm can ring.'**
  String get alarmPermissionDenied;

  /// No description provided for @alarmNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Time to wake'**
  String get alarmNotificationTitle;

  /// title is the chant
  ///
  /// In en, this message translates to:
  /// **'Open to play {title}'**
  String alarmNotificationBody(String title);

  /// No description provided for @alarmNotificationBodyPlain.
  ///
  /// In en, this message translates to:
  /// **'Open to play your wake-up chant'**
  String get alarmNotificationBodyPlain;

  /// Android notification channel name
  ///
  /// In en, this message translates to:
  /// **'Wake-up chant'**
  String get alarmChannelName;

  /// No description provided for @alarmRinging.
  ///
  /// In en, this message translates to:
  /// **'Your wake-up chant is playing'**
  String get alarmRinging;

  /// No description provided for @chantUseAsWakeUp.
  ///
  /// In en, this message translates to:
  /// **'Use as wake-up chant'**
  String get chantUseAsWakeUp;

  /// Design 5.25
  ///
  /// In en, this message translates to:
  /// **'Wallpapers & media'**
  String get wallpapersTitle;

  /// No description provided for @wallpapersTab.
  ///
  /// In en, this message translates to:
  /// **'Wallpapers'**
  String get wallpapersTab;

  /// No description provided for @mediaKitTab.
  ///
  /// In en, this message translates to:
  /// **'Media kit'**
  String get mediaKitTab;

  /// No description provided for @wallpapersAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get wallpapersAll;

  /// No description provided for @wallpaperCategoryCosmic.
  ///
  /// In en, this message translates to:
  /// **'Cosmic'**
  String get wallpaperCategoryCosmic;

  /// No description provided for @wallpaperCategoryNature.
  ///
  /// In en, this message translates to:
  /// **'Nature'**
  String get wallpaperCategoryNature;

  /// No description provided for @wallpaperCategoryLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get wallpaperCategoryLight;

  /// No description provided for @wallpaperCategorySymbols.
  ///
  /// In en, this message translates to:
  /// **'Symbols'**
  String get wallpaperCategorySymbols;

  /// No description provided for @wallpapersLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Wallpapers didn\'t load'**
  String get wallpapersLoadFailed;

  /// No description provided for @wallpapersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No wallpapers here yet'**
  String get wallpapersEmpty;

  /// No description provided for @wallpapersEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'New wallpapers are added from time to time.'**
  String get wallpapersEmptyBody;

  /// No description provided for @wallpaperOpen.
  ///
  /// In en, this message translates to:
  /// **'{title} wallpaper. Preview'**
  String wallpaperOpen(String title);

  /// No description provided for @wallpaperPreviewSemantics.
  ///
  /// In en, this message translates to:
  /// **'{title} wallpaper preview'**
  String wallpaperPreviewSemantics(String title);

  /// Badge on the preview, e.g. Cosmic · 1 of 12
  ///
  /// In en, this message translates to:
  /// **'{category} · {index} of {total}'**
  String wallpaperPosition(String category, int index, int total);

  /// No description provided for @wallpaperSizePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get wallpaperSizePhone;

  /// No description provided for @wallpaperSizeTablet.
  ///
  /// In en, this message translates to:
  /// **'Tablet'**
  String get wallpaperSizeTablet;

  /// No description provided for @wallpaperSizeDesktop.
  ///
  /// In en, this message translates to:
  /// **'Desktop'**
  String get wallpaperSizeDesktop;

  /// No description provided for @wallpaperSaveToPhotos.
  ///
  /// In en, this message translates to:
  /// **'Save to photos'**
  String get wallpaperSaveToPhotos;

  /// No description provided for @wallpaperSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved to your photos'**
  String get wallpaperSaved;

  /// The app cannot set a wallpaper itself
  ///
  /// In en, this message translates to:
  /// **'Set it as your wallpaper from your phone\'s Photos app.'**
  String get wallpaperSetFromPhotos;

  /// No description provided for @mediaKitNote.
  ///
  /// In en, this message translates to:
  /// **'Media kit: logos, centre banners and social templates for sharing JCF events — for members.'**
  String get mediaKitNote;

  /// No description provided for @mediaKitSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to open the media kit'**
  String get mediaKitSignInTitle;

  /// No description provided for @mediaKitSignInBody.
  ///
  /// In en, this message translates to:
  /// **'The media kit is for JCF members.'**
  String get mediaKitSignInBody;

  /// No description provided for @mediaKitMembersOnly.
  ///
  /// In en, this message translates to:
  /// **'The media kit is for members. Ask your centre if you think you should have access.'**
  String get mediaKitMembersOnly;

  /// No description provided for @mediaKitLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'The media kit didn\'t load'**
  String get mediaKitLoadFailed;

  /// No description provided for @mediaKitEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing in the media kit yet'**
  String get mediaKitEmpty;

  /// No description provided for @mediaKitLogo.
  ///
  /// In en, this message translates to:
  /// **'Logo'**
  String get mediaKitLogo;

  /// No description provided for @mediaKitPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get mediaKitPhoto;

  /// No description provided for @mediaKitDocument.
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get mediaKitDocument;

  /// No description provided for @mediaKitOpen.
  ///
  /// In en, this message translates to:
  /// **'Open {title}'**
  String mediaKitOpen(String title);

  /// Library chip: no category filter.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get practiceCategoryAll;

  /// Practice category (D-162).
  ///
  /// In en, this message translates to:
  /// **'Meditation'**
  String get practiceCategoryMeditation;

  /// Practice category (D-162).
  ///
  /// In en, this message translates to:
  /// **'Breath'**
  String get practiceCategoryBreath;

  /// Practice category (D-162).
  ///
  /// In en, this message translates to:
  /// **'Body'**
  String get practiceCategoryBody;

  /// Practice category (D-162).
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get practiceCategorySleep;

  /// Library length filter: no limit.
  ///
  /// In en, this message translates to:
  /// **'Any length'**
  String get practiceLengthAny;

  /// Library length filter: up to 10 minutes.
  ///
  /// In en, this message translates to:
  /// **'≤ 10 min'**
  String get practiceLengthShort;

  /// Library length filter: 11 to 20 minutes.
  ///
  /// In en, this message translates to:
  /// **'10–20 min'**
  String get practiceLengthMedium;

  /// Library length filter: over 20 minutes.
  ///
  /// In en, this message translates to:
  /// **'20+ min'**
  String get practiceLengthLong;

  /// Semantics label of the category chips.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get practiceCategoryFilter;

  /// Semantics label of the length filter.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get practiceLengthFilter;

  /// Title of the practice library (design 6.2).
  ///
  /// In en, this message translates to:
  /// **'Guided practices'**
  String get practiceLibraryTitle;

  /// No description provided for @practiceLibraryNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No practices match these filters.'**
  String get practiceLibraryNoMatch;

  /// No description provided for @practiceLibraryClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get practiceLibraryClearFilters;

  /// Badge of a practice locked until a later journey level (D-167).
  ///
  /// In en, this message translates to:
  /// **'Opens at Level {number}'**
  String practiceOpensAtLevel(int number);

  /// Practice home quick tile (design 6.1).
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get practiceQuickTimer;

  /// Practice home quick tile (design 6.1).
  ///
  /// In en, this message translates to:
  /// **'Log practice'**
  String get practiceQuickLog;

  /// Practice home quick tile (design 6.1).
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get practiceQuickReminders;

  /// Eyebrow of the journey card; upper-cased in code.
  ///
  /// In en, this message translates to:
  /// **'InnerSpace journey'**
  String get practiceJourneyEyebrow;

  /// Screen-reader label of the journey card.
  ///
  /// In en, this message translates to:
  /// **'InnerSpace journey: {level}. {percent}% complete. Opens your journey.'**
  String practiceJourneySemantics(String level, int percent);

  /// Practice home section heading (design 6.1).
  ///
  /// In en, this message translates to:
  /// **'For you'**
  String get practiceForYou;

  /// Screen-reader label of today's practice Begin button.
  ///
  /// In en, this message translates to:
  /// **'Begin {title}'**
  String practiceBeginNamed(String title);

  /// Primary button of the practice detail (design 6.3).
  ///
  /// In en, this message translates to:
  /// **'Begin practice'**
  String get practiceBeginPractice;

  /// Eyebrow above the practice steps; upper-cased in code.
  ///
  /// In en, this message translates to:
  /// **'How it unfolds'**
  String get practiceHowItUnfolds;

  /// No description provided for @practiceGuidedBy.
  ///
  /// In en, this message translates to:
  /// **'Guided by {name}'**
  String practiceGuidedBy(String name);

  /// No description provided for @practiceBeforeYouBegin.
  ///
  /// In en, this message translates to:
  /// **'Before you begin: sit upright, somewhere you won\'t be disturbed. Headphones help.'**
  String get practiceBeforeYouBegin;

  /// Locked practice note (D-167).
  ///
  /// In en, this message translates to:
  /// **'This practice belongs to Level {number} of your journey. It opens when you reach that level.'**
  String practiceLockedBody(int number);

  /// No description provided for @practiceNoAudioNote.
  ///
  /// In en, this message translates to:
  /// **'This practice has no guided audio yet. The timer will keep time for you.'**
  String get practiceNoAudioNote;

  /// No description provided for @practiceDownloadLater.
  ///
  /// In en, this message translates to:
  /// **'Downloads for practices are coming in a later update.'**
  String get practiceDownloadLater;

  /// No description provided for @practiceStepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {number} of {total}'**
  String practiceStepOf(int number, int total);

  /// No description provided for @practiceSessionEnd.
  ///
  /// In en, this message translates to:
  /// **'End session'**
  String get practiceSessionEnd;

  /// Session caption when the practice has no timed steps.
  ///
  /// In en, this message translates to:
  /// **'Listen and follow the guide'**
  String get practiceSessionListen;

  /// No description provided for @practiceSessionScreenOn.
  ///
  /// In en, this message translates to:
  /// **'Screen stays on'**
  String get practiceSessionScreenOn;

  /// D-165: a tip only; the app does not silence notifications itself.
  ///
  /// In en, this message translates to:
  /// **'Tip: turn on Do Not Disturb for a quiet session.'**
  String get practiceSessionTip;

  /// No description provided for @practiceSessionError.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t play this practice.'**
  String get practiceSessionError;

  /// No description provided for @practiceEndTitle.
  ///
  /// In en, this message translates to:
  /// **'End this session?'**
  String get practiceEndTitle;

  /// No description provided for @practiceEndBody.
  ///
  /// In en, this message translates to:
  /// **'The minutes you\'ve practised so far will be saved to your tracker.'**
  String get practiceEndBody;

  /// No description provided for @practiceEndKeepGoing.
  ///
  /// In en, this message translates to:
  /// **'Keep going'**
  String get practiceEndKeepGoing;

  /// Practice timer title (design 6.5).
  ///
  /// In en, this message translates to:
  /// **'Silent sitting'**
  String get practiceTimerTitle;

  /// No description provided for @practiceTimerDrag.
  ///
  /// In en, this message translates to:
  /// **'Drag to adjust'**
  String get practiceTimerDrag;

  /// Screen-reader label of the timer dial.
  ///
  /// In en, this message translates to:
  /// **'Session length'**
  String get practiceTimerLength;

  /// No description provided for @practiceTimerMinutesValue.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{1 minute} other{{minutes} minutes}}'**
  String practiceTimerMinutesValue(int minutes);

  /// No description provided for @practiceIntervalBell.
  ///
  /// In en, this message translates to:
  /// **'Interval bell'**
  String get practiceIntervalBell;

  /// No description provided for @practiceIntervalEvery.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{Every minute} other{Every {minutes} minutes}}'**
  String practiceIntervalEvery(int minutes);

  /// Interval bell switched off.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get practiceIntervalOff;

  /// No description provided for @practiceBackgroundSound.
  ///
  /// In en, this message translates to:
  /// **'Background sound'**
  String get practiceBackgroundSound;

  /// No background sound.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get practiceSoundNone;

  /// Background sound.
  ///
  /// In en, this message translates to:
  /// **'Gentle rain'**
  String get practiceSoundRain;

  /// Button that ends a running timer.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get practiceTimerEnd;

  /// No description provided for @practiceTimerPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get practiceTimerPaused;

  /// Screen-reader label of the running timer, in whole minutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =0{Less than a minute left} =1{1 minute left} other{{minutes} minutes left}}'**
  String practiceTimerRemaining(int minutes);

  /// Notification body when the timer ends in the background.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{Your 1-minute sitting has ended.} other{Your {minutes}-minute sitting has ended.}}'**
  String practiceTimerAlertBody(int minutes);

  /// Android notification channel name.
  ///
  /// In en, this message translates to:
  /// **'Practice timer'**
  String get practiceTimerChannel;

  /// No description provided for @practiceCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Practice complete'**
  String get practiceCompleteTitle;

  /// No description provided for @practiceCompleteSummary.
  ///
  /// In en, this message translates to:
  /// **'{title} · {minutes, plural, =1{1 minute} other{{minutes} minutes}}'**
  String practiceCompleteSummary(String title, int minutes);

  /// No description provided for @practiceMoodQuestion.
  ///
  /// In en, this message translates to:
  /// **'How do you feel?'**
  String get practiceMoodQuestion;

  /// No description provided for @practiceOptional.
  ///
  /// In en, this message translates to:
  /// **'(optional)'**
  String get practiceOptional;

  /// Mood (D-163).
  ///
  /// In en, this message translates to:
  /// **'Restless'**
  String get practiceMoodRestless;

  /// Mood (D-163).
  ///
  /// In en, this message translates to:
  /// **'Tired'**
  String get practiceMoodTired;

  /// Mood (D-163).
  ///
  /// In en, this message translates to:
  /// **'Steady'**
  String get practiceMoodSteady;

  /// Mood (D-163).
  ///
  /// In en, this message translates to:
  /// **'Calm'**
  String get practiceMoodCalm;

  /// Mood (D-163): clear-minded.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get practiceMoodClear;

  /// No description provided for @practiceNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'A note for yourself'**
  String get practiceNoteLabel;

  /// No description provided for @practiceNoteHint.
  ///
  /// In en, this message translates to:
  /// **'What did you notice?'**
  String get practiceNoteHint;

  /// D-163: notes are private.
  ///
  /// In en, this message translates to:
  /// **'Only you can see your notes.'**
  String get practiceNotePrivate;

  /// No description provided for @practiceSaveToTracker.
  ///
  /// In en, this message translates to:
  /// **'Save to my tracker'**
  String get practiceSaveToTracker;

  /// No description provided for @practiceSavedSnack.
  ///
  /// In en, this message translates to:
  /// **'Saved to your tracker'**
  String get practiceSavedSnack;

  /// No description provided for @practiceSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t save that. Please try again.'**
  String get practiceSaveFailed;

  /// Manual log screen title (design 6.6).
  ///
  /// In en, this message translates to:
  /// **'Log a practice'**
  String get practiceLogTitle;

  /// No description provided for @practiceLogIntro.
  ///
  /// In en, this message translates to:
  /// **'For a practice you did away from the app.'**
  String get practiceLogIntro;

  /// No description provided for @practiceLogWhat.
  ///
  /// In en, this message translates to:
  /// **'What did you practise?'**
  String get practiceLogWhat;

  /// Manual log without a library practice.
  ///
  /// In en, this message translates to:
  /// **'My own practice'**
  String get practiceLogOwn;

  /// No description provided for @practiceLogHowLong.
  ///
  /// In en, this message translates to:
  /// **'How long?'**
  String get practiceLogHowLong;

  /// No description provided for @practiceLogWhen.
  ///
  /// In en, this message translates to:
  /// **'When?'**
  String get practiceLogWhen;

  /// No description provided for @practiceLogToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get practiceLogToday;

  /// No description provided for @practiceLogYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get practiceLogYesterday;

  /// No description provided for @practiceLoggedSnack.
  ///
  /// In en, this message translates to:
  /// **'Practice logged · {days}-day streak'**
  String practiceLoggedSnack(int days);

  /// No description provided for @practiceGuestCompleteNote.
  ///
  /// In en, this message translates to:
  /// **'Sign in to keep a record of your practice.'**
  String get practiceGuestCompleteNote;

  /// No description provided for @practiceDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get practiceDone;

  /// No description provided for @practiceLoadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load this practice'**
  String get practiceLoadErrorTitle;

  /// Practice home week card: opens the daily tracker (6.7).
  ///
  /// In en, this message translates to:
  /// **'See your tracker'**
  String get practiceOpenTracker;

  /// Error title on the tracking pages.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your practice'**
  String get practiceTrackingError;

  /// Whole hours of practice, e.g. "9 h".
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String practiceDurationHours(int hours);

  /// Hours and minutes, e.g. "1 h 15 min".
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String practiceDurationHoursMinutes(int hours, int minutes);

  /// A number of days, e.g. the streak "8 days".
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String practiceDaysCount(int count);

  /// Screen reader label of a day or chart bar, e.g. "3 December, 25 minutes".
  ///
  /// In en, this message translates to:
  /// **'{day}, {minutes, plural, =0{no practice} =1{1 minute} other{{minutes} minutes}}'**
  String practiceDayMinutesSemantics(String day, int minutes);

  /// Session kind: a guided practice.
  ///
  /// In en, this message translates to:
  /// **'Guided'**
  String get practiceKindGuided;

  /// Session kind: a timer sitting.
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get practiceKindTimer;

  /// Session kind: logged by hand.
  ///
  /// In en, this message translates to:
  /// **'Logged'**
  String get practiceKindLogged;

  /// Daily tracker title (6.7).
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get practiceTrackerTitle;

  /// Tracker stat label.
  ///
  /// In en, this message translates to:
  /// **'Practised today'**
  String get practiceTrackerToday;

  /// Tracker stat label.
  ///
  /// In en, this message translates to:
  /// **'Current streak'**
  String get practiceTrackerStreak;

  /// Tracker week card title.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get practiceTrackerThisWeek;

  /// Eyebrow above today's sessions (upper-cased in code).
  ///
  /// In en, this message translates to:
  /// **'Logged today'**
  String get practiceTrackerLoggedToday;

  /// Tracker empty state.
  ///
  /// In en, this message translates to:
  /// **'Nothing logged yet today. Any practice counts, even five minutes.'**
  String get practiceTrackerNothingToday;

  /// Tracker button: opens the hand log.
  ///
  /// In en, this message translates to:
  /// **'Log a practice by hand'**
  String get practiceTrackerLogByHand;

  /// Eyebrow above links to calendar, streak, statistics, history, reminders.
  ///
  /// In en, this message translates to:
  /// **'Your practice'**
  String get practiceTrackerMore;

  /// Weekly goal sheet title (D-164).
  ///
  /// In en, this message translates to:
  /// **'Weekly goal'**
  String get practiceGoalTitle;

  /// Weekly goal sheet intro.
  ///
  /// In en, this message translates to:
  /// **'How many days a week would you like to practise? Choose what feels kind, not strict.'**
  String get practiceGoalIntro;

  /// Screen reader label of the goal picker.
  ///
  /// In en, this message translates to:
  /// **'Days a week'**
  String get practiceGoalPickerLabel;

  /// A goal choice, e.g. "5 days a week".
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day a week} other{{count} days a week}}'**
  String practiceGoalDaysAWeek(int count);

  /// Tracker line with the current goal.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Goal: 1 day a week} other{Goal: {count} days a week}}'**
  String practiceGoalLine(int count);

  /// Link to change the weekly goal.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get practiceGoalChange;

  /// Screen reader label of the goal row.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Weekly goal, 1 day a week. Change} other{Weekly goal, {count} days a week. Change}}'**
  String practiceGoalChangeSemantics(int count);

  /// Tracker note when the weekly goal is met.
  ///
  /// In en, this message translates to:
  /// **'You have met your goal this week. Well done.'**
  String get practiceGoalMet;

  /// Goal sheet error.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t save your goal. Please try again.'**
  String get practiceGoalSaveFailed;

  /// Practice calendar title (6.8).
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get practiceCalendarTitle;

  /// Calendar navigation.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get practiceCalendarPrevious;

  /// Calendar navigation.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get practiceCalendarNext;

  /// Heatmap legend start.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get practiceCalendarLess;

  /// Heatmap legend end.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get practiceCalendarMore;

  /// Screen reader label of the heatmap legend.
  ///
  /// In en, this message translates to:
  /// **'Darker days mean more minutes of practice'**
  String get practiceCalendarLegendSemantics;

  /// Screen reader label of a calendar day without practice.
  ///
  /// In en, this message translates to:
  /// **'{day}, no practice'**
  String practiceCalendarDayNone(String day);

  /// Calendar month summary, e.g. "12 days of practice · 4 h 10 min this month".
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day of practice · {time} this month} other{{days} days of practice · {time} this month}}'**
  String practiceCalendarMonthSummary(int days, String time);

  /// Calendar month without practice.
  ///
  /// In en, this message translates to:
  /// **'No practice logged this month yet.'**
  String get practiceCalendarMonthEmpty;

  /// Day sheet summary, e.g. "2 practices · 40 min".
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 practice · {time}} other{{count} practices · {time}}}'**
  String practiceCalendarDaySummary(int count, String time);

  /// Day sheet without sessions.
  ///
  /// In en, this message translates to:
  /// **'No practice on this day.'**
  String get practiceCalendarDayEmpty;

  /// Streak details title (6.9).
  ///
  /// In en, this message translates to:
  /// **'Your streak'**
  String get practiceStreakTitle;

  /// Under the streak hero.
  ///
  /// In en, this message translates to:
  /// **'Longest streak: {longest, plural, =1{1 day} other{{longest} days}} · {total, plural, =1{1 day in total} other{{total} days in total}}'**
  String practiceStreakLongestTotal(int longest, int total);

  /// Eyebrow (upper-cased in code).
  ///
  /// In en, this message translates to:
  /// **'Milestones'**
  String get practiceStreakMilestones;

  /// Under a milestone number.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{day} other{days}}'**
  String practiceMilestoneDays(int count);

  /// A milestone reached.
  ///
  /// In en, this message translates to:
  /// **'Reached'**
  String get practiceMilestoneReached;

  /// Days left to a milestone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 to go} other{{count} to go}}'**
  String practiceMilestoneToGo(int count);

  /// Screen reader label.
  ///
  /// In en, this message translates to:
  /// **'{days}-day milestone, reached'**
  String practiceMilestoneReachedSemantics(int days);

  /// Screen reader label.
  ///
  /// In en, this message translates to:
  /// **'{days}-day milestone, reached on {date}'**
  String practiceMilestoneReachedOnSemantics(int days, String date);

  /// Screen reader label.
  ///
  /// In en, this message translates to:
  /// **'{days}-day milestone, not reached yet, {left, plural, =1{1 day to go} other{{left} days to go}}'**
  String practiceMilestoneToGoSemantics(int days, int left);

  /// Streak info card title.
  ///
  /// In en, this message translates to:
  /// **'If you miss a day'**
  String get practiceStreakMissTitle;

  /// Streak info card body.
  ///
  /// In en, this message translates to:
  /// **'Your streak starts again from one — your total days and milestones stay. Any practice counts, even five minutes.'**
  String get practiceStreakMissBody;

  /// Gentle title when the streak has lapsed.
  ///
  /// In en, this message translates to:
  /// **'A fresh start'**
  String get practiceStreakBrokenTitle;

  /// Gentle body when the streak has lapsed; never scolds.
  ///
  /// In en, this message translates to:
  /// **'{total, plural, =1{Your next practice starts a new streak. Your 1 day of practice and your milestones stay with you.} other{Your next practice starts a new streak. Your {total} days of practice and your milestones stay with you.}}'**
  String practiceStreakBrokenBody(int total);

  /// Streak note before any practice.
  ///
  /// In en, this message translates to:
  /// **'Your first day'**
  String get practiceStreakFirstTitle;

  /// Streak note before any practice.
  ///
  /// In en, this message translates to:
  /// **'Your first practice starts your streak. Any practice counts, even five minutes.'**
  String get practiceStreakFirstBody;

  /// Statistics title (6.10).
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get practiceStatsTitle;

  /// Screen reader label of the range control.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get practiceStatsRangeLabel;

  /// Range segment.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get practiceStatsWeek;

  /// Range segment.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get practiceStatsMonth;

  /// Range segment.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get practiceStatsYear;

  /// Stat label: total time.
  ///
  /// In en, this message translates to:
  /// **'Practised'**
  String get practiceStatsPractised;

  /// Stat label under the session count.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Session} other{Sessions}}'**
  String practiceStatsSessions(int count);

  /// Stat label.
  ///
  /// In en, this message translates to:
  /// **'Average session'**
  String get practiceStatsAverage;

  /// Chart title, week range.
  ///
  /// In en, this message translates to:
  /// **'Minutes per day'**
  String get practiceStatsPerDay;

  /// Chart title, month range.
  ///
  /// In en, this message translates to:
  /// **'Minutes per week'**
  String get practiceStatsPerWeek;

  /// Chart title, year range.
  ///
  /// In en, this message translates to:
  /// **'Minutes per month'**
  String get practiceStatsPerMonth;

  /// Screen reader name of a week bar.
  ///
  /// In en, this message translates to:
  /// **'Week of {date}'**
  String practiceStatsWeekOf(String date);

  /// Card title.
  ///
  /// In en, this message translates to:
  /// **'Most practised'**
  String get practiceStatsMostPractised;

  /// How many times, e.g. "14×".
  ///
  /// In en, this message translates to:
  /// **'{count}×'**
  String practiceStatsTimes(int count);

  /// Screen reader label of a most-practised row.
  ///
  /// In en, this message translates to:
  /// **'{title}, {count, plural, =1{once} other{{count} times}}'**
  String practiceStatsTopSemantics(String title, int count);

  /// Time-of-day card title.
  ///
  /// In en, this message translates to:
  /// **'When you practise'**
  String get practiceStatsWhen;

  /// Screen reader label of a time-of-day row.
  ///
  /// In en, this message translates to:
  /// **'{part}, {count, plural, =0{no sessions} =1{1 session} other{{count} sessions}}'**
  String practiceStatsTimeSemantics(String part, int count);

  /// Time of day bucket, 4–7 AM.
  ///
  /// In en, this message translates to:
  /// **'Early morning (before 7 AM)'**
  String get practiceTimeEarlyMorning;

  /// Time of day bucket, 7 AM–noon.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get practiceTimeMorning;

  /// Time of day bucket, noon–5 PM.
  ///
  /// In en, this message translates to:
  /// **'Afternoon'**
  String get practiceTimeAfternoon;

  /// Time of day bucket, 5–9 PM.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get practiceTimeEvening;

  /// Time of day bucket, 9 PM–4 AM.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get practiceTimeNight;

  /// Time-of-day sentence.
  ///
  /// In en, this message translates to:
  /// **'Most often in the early morning, before 7 AM.'**
  String get practiceStatsPeakEarlyMorning;

  /// Time-of-day sentence.
  ///
  /// In en, this message translates to:
  /// **'Most often in the morning.'**
  String get practiceStatsPeakMorning;

  /// Time-of-day sentence.
  ///
  /// In en, this message translates to:
  /// **'Most often in the afternoon.'**
  String get practiceStatsPeakAfternoon;

  /// Time-of-day sentence.
  ///
  /// In en, this message translates to:
  /// **'Most often in the evening.'**
  String get practiceStatsPeakEvening;

  /// Time-of-day sentence.
  ///
  /// In en, this message translates to:
  /// **'Most often at night.'**
  String get practiceStatsPeakNight;

  /// Stats empty state.
  ///
  /// In en, this message translates to:
  /// **'No practice this week yet. Your numbers will appear here.'**
  String get practiceStatsEmptyWeek;

  /// Stats empty state.
  ///
  /// In en, this message translates to:
  /// **'No practice this month yet. Your numbers will appear here.'**
  String get practiceStatsEmptyMonth;

  /// Stats empty state.
  ///
  /// In en, this message translates to:
  /// **'No practice this year yet. Your numbers will appear here.'**
  String get practiceStatsEmptyYear;

  /// History title (6.17).
  ///
  /// In en, this message translates to:
  /// **'Practice history'**
  String get practiceHistoryTitle;

  /// Screen reader label of the kind chips.
  ///
  /// In en, this message translates to:
  /// **'Filter by kind'**
  String get practiceHistoryFilter;

  /// Kind chip: every kind.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get practiceHistoryAll;

  /// Month heading totals, e.g. "3 days · 1 h 15 min".
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day · {time}} other{{days} days · {time}}}'**
  String practiceHistoryMonthSummary(int days, String time);

  /// History empty state.
  ///
  /// In en, this message translates to:
  /// **'Your practice sessions will appear here.'**
  String get practiceHistoryEmpty;

  /// History empty state for a filter.
  ///
  /// In en, this message translates to:
  /// **'No sessions of this kind yet.'**
  String get practiceHistoryEmptyKind;

  /// History paging button.
  ///
  /// In en, this message translates to:
  /// **'Show older sessions'**
  String get practiceHistoryLoadMore;

  /// Screen reader hint of a history row.
  ///
  /// In en, this message translates to:
  /// **'Edit mood and note, or delete'**
  String get practiceHistoryEditHint;

  /// Delete a session.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get practiceHistoryDelete;

  /// Delete confirm title.
  ///
  /// In en, this message translates to:
  /// **'Delete this session?'**
  String get practiceHistoryDeleteTitle;

  /// Delete confirm body.
  ///
  /// In en, this message translates to:
  /// **'It will be removed from your history, streak and statistics, with its note.'**
  String get practiceHistoryDeleteBody;

  /// Delete confirm: cancel.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get practiceHistoryKeep;

  /// Snack bar after a delete.
  ///
  /// In en, this message translates to:
  /// **'Session deleted'**
  String get practiceHistoryDeleted;

  /// Snack bar action: bring the session back.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get practiceHistoryUndo;

  /// Delete failed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t delete that session. It\'s back in your history.'**
  String get practiceHistoryDeleteFailed;

  /// Reminders title (6.16).
  ///
  /// In en, this message translates to:
  /// **'Practice reminders'**
  String get practiceRemindersTitle;

  /// Reminders intro.
  ///
  /// In en, this message translates to:
  /// **'A gentle nudge at the times you choose. We won\'t send more than you set.'**
  String get practiceRemindersIntro;

  /// Reminders empty state.
  ///
  /// In en, this message translates to:
  /// **'No reminders yet. Add one for a time that suits your day.'**
  String get practiceRemindersEmpty;

  /// Reminders button.
  ///
  /// In en, this message translates to:
  /// **'Add a reminder'**
  String get practiceRemindersAdd;

  /// Shown when the reminder limit is reached.
  ///
  /// In en, this message translates to:
  /// **'You can set up to {count} reminders.'**
  String practiceRemindersLimit(int count);

  /// Banner when notifications are off.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for this app. Turn them on to receive reminders.'**
  String get practiceRemindersOff;

  /// Banner action: ask for notification permission.
  ///
  /// In en, this message translates to:
  /// **'Turn them on'**
  String get practiceRemindersTurnOn;

  /// Banner action when only Settings can help.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get practiceRemindersOpenSettings;

  /// Reminder days.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get practiceRemindersEveryDay;

  /// Reminder days: Monday to Friday.
  ///
  /// In en, this message translates to:
  /// **'Weekdays'**
  String get practiceRemindersWeekdays;

  /// Reminder days: Saturday and Sunday.
  ///
  /// In en, this message translates to:
  /// **'Weekends'**
  String get practiceRemindersWeekends;

  /// A reminder without a label.
  ///
  /// In en, this message translates to:
  /// **'Practice reminder'**
  String get practiceReminderDefaultLabel;

  /// Screen reader label of a reminder card.
  ///
  /// In en, this message translates to:
  /// **'{time}, {label}, {days}'**
  String practiceReminderSemantics(String time, String label, String days);

  /// Screen reader hint of a reminder card.
  ///
  /// In en, this message translates to:
  /// **'Edit reminder'**
  String get practiceReminderEditHint;

  /// Screen reader label of a reminder switch.
  ///
  /// In en, this message translates to:
  /// **'Reminder at {time}'**
  String practiceReminderSwitch(String time);

  /// Reminder sheet title.
  ///
  /// In en, this message translates to:
  /// **'New reminder'**
  String get practiceReminderAddTitle;

  /// Reminder sheet title.
  ///
  /// In en, this message translates to:
  /// **'Edit reminder'**
  String get practiceReminderEditTitle;

  /// Screen reader label of the time button.
  ///
  /// In en, this message translates to:
  /// **'Time, {time}. Change'**
  String practiceReminderTimeSemantics(String time);

  /// Reminder sheet: days heading.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get practiceReminderDays;

  /// Reminder sheet: no day chosen.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one day.'**
  String get practiceReminderPickDay;

  /// Reminder sheet: label field.
  ///
  /// In en, this message translates to:
  /// **'Label (optional)'**
  String get practiceReminderLabel;

  /// Reminder label example.
  ///
  /// In en, this message translates to:
  /// **'Morning practice'**
  String get practiceReminderLabelHint;

  /// Delete a reminder.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get practiceReminderDelete;

  /// Reminder notification title when it has no label.
  ///
  /// In en, this message translates to:
  /// **'Time to practise'**
  String get practiceReminderNotificationTitle;

  /// Reminder notification body.
  ///
  /// In en, this message translates to:
  /// **'A few quiet minutes are waiting for you.'**
  String get practiceReminderNotificationBody;

  /// Android notification channel name.
  ///
  /// In en, this message translates to:
  /// **'Practice reminders'**
  String get practiceReminderChannel;

  /// Title of the journey map (design 6.11).
  ///
  /// In en, this message translates to:
  /// **'Your journey'**
  String get journeyTitle;

  /// Line under the journey title.
  ///
  /// In en, this message translates to:
  /// **'Self-paced. Each level opens when the one before it is complete.'**
  String get journeyIntro;

  /// Where the student is, e.g. "Level 2 of 5".
  ///
  /// In en, this message translates to:
  /// **'Level {number} of {count}'**
  String journeyLevelOf(int number, int count);

  /// Share of the whole course done.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of the course done'**
  String journeyOverallPercent(int percent);

  /// Status of a completed level on the map.
  ///
  /// In en, this message translates to:
  /// **'Completed · {date}'**
  String journeyCompletedOn(String date);

  /// Status of a completed level with no date.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get journeyCompleted;

  /// Status of the current level on the map.
  ///
  /// In en, this message translates to:
  /// **'In progress · {percent}%'**
  String journeyInProgress(int percent);

  /// Status of a level open ahead of the current one.
  ///
  /// In en, this message translates to:
  /// **'Open · {percent}%'**
  String journeyOpenStatus(int percent);

  /// Status of a locked level.
  ///
  /// In en, this message translates to:
  /// **'Opens after Level {number}'**
  String journeyOpensAfter(int number);

  /// Status of a locked level with no level before it.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get journeyLocked;

  /// Screen-reader state of a completed level.
  ///
  /// In en, this message translates to:
  /// **'completed'**
  String get journeySemanticsDone;

  /// Screen-reader state of the current level.
  ///
  /// In en, this message translates to:
  /// **'current, {percent} percent'**
  String journeySemanticsCurrent(int percent);

  /// Screen-reader state of an open level.
  ///
  /// In en, this message translates to:
  /// **'open, {percent} percent'**
  String journeySemanticsOpen(int percent);

  /// Screen-reader state of a locked level.
  ///
  /// In en, this message translates to:
  /// **'locked'**
  String get journeySemanticsLocked;

  /// Screen-reader state of a locked level.
  ///
  /// In en, this message translates to:
  /// **'locked, opens after Level {number}'**
  String journeySemanticsLockedAfter(int number);

  /// Screen-reader label of a level, e.g. "Level 2, Awareness & Balance, current, 68 percent".
  ///
  /// In en, this message translates to:
  /// **'Level {number}, {title}, {state}'**
  String journeyLevelSemantics(int number, String title, String state);

  /// Button to the student progress page.
  ///
  /// In en, this message translates to:
  /// **'My progress'**
  String get journeyMyProgress;

  /// Button and title of the completed levels page (6.18).
  ///
  /// In en, this message translates to:
  /// **'Completed levels'**
  String get journeyCompletedLevels;

  /// Journey empty state: no enrolment.
  ///
  /// In en, this message translates to:
  /// **'Your journey starts with a programme'**
  String get journeyEmptyTitle;

  /// Journey empty state body.
  ///
  /// In en, this message translates to:
  /// **'When you are enrolled on a programme, its levels appear here, with where you are and what comes next.'**
  String get journeyEmptyBody;

  /// Journey empty state: the course has no levels.
  ///
  /// In en, this message translates to:
  /// **'No levels yet'**
  String get journeyNoLevelsTitle;

  /// Journey empty state body when the course has no levels.
  ///
  /// In en, this message translates to:
  /// **'Your course has not been set out in levels yet. Its lessons are in Learn.'**
  String get journeyNoLevelsBody;

  /// Screen-reader hint on the student home level, which opens the journey.
  ///
  /// In en, this message translates to:
  /// **'Opens your journey'**
  String get journeyOpenHint;

  /// Eyebrow of a level page, e.g. "Level 2 · current".
  ///
  /// In en, this message translates to:
  /// **'Level {number} · current'**
  String levelEyebrowCurrent(int number);

  /// Eyebrow of a completed level page.
  ///
  /// In en, this message translates to:
  /// **'Level {number} · completed'**
  String levelEyebrowDone(int number);

  /// Eyebrow of an open level page.
  ///
  /// In en, this message translates to:
  /// **'Level {number} · open'**
  String levelEyebrowOpen(int number);

  /// Heading of the requirements checklist (6.12).
  ///
  /// In en, this message translates to:
  /// **'To complete this level'**
  String get levelToComplete;

  /// Requirement: lessons.
  ///
  /// In en, this message translates to:
  /// **'Lessons completed'**
  String get levelReqLessons;

  /// Requirement: days of practice.
  ///
  /// In en, this message translates to:
  /// **'Days of practice'**
  String get levelReqPracticeDays;

  /// Requirement: the level reflection.
  ///
  /// In en, this message translates to:
  /// **'Level reflection'**
  String get levelReqReflection;

  /// A requirement that is met.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get levelReqDone;

  /// A requirement still to do.
  ///
  /// In en, this message translates to:
  /// **'To do'**
  String get levelReqToDo;

  /// A count against a target, e.g. "8 / 12".
  ///
  /// In en, this message translates to:
  /// **'{done} / {total}'**
  String journeyFraction(int done, int total);

  /// Screen-reader label of a requirement, e.g. "Days of practice: 14 / 20".
  ///
  /// In en, this message translates to:
  /// **'{requirement}: {value}'**
  String levelReqSemantics(String requirement, String value);

  /// Primary action on a level not started.
  ///
  /// In en, this message translates to:
  /// **'Start level'**
  String get levelStart;

  /// Primary action on a completed level.
  ///
  /// In en, this message translates to:
  /// **'Review level'**
  String get levelReview;

  /// Opens the lessons in a level (6.13).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{See the lesson} other{See all {count} lessons}}'**
  String levelSeeAllLessons(int count);

  /// Heading of the lessons on a level page.
  ///
  /// In en, this message translates to:
  /// **'Lessons in this level'**
  String get levelLessonsTitle;

  /// Heading of the practices linked to a level.
  ///
  /// In en, this message translates to:
  /// **'Practices for this level'**
  String get levelPracticesTitle;

  /// When a level was completed.
  ///
  /// In en, this message translates to:
  /// **'Completed {date}'**
  String levelCompletedOn(String date);

  /// Badge of a locked level (6.14).
  ///
  /// In en, this message translates to:
  /// **'Level {number} · opens after Level {after}'**
  String lockedBadge(int number, int after);

  /// Badge of a locked level with no level before it.
  ///
  /// In en, this message translates to:
  /// **'Level {number} · locked'**
  String lockedBadgePlain(int number);

  /// How many lessons a locked level holds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 lesson} other{{count} lessons}}'**
  String lockedLessonCount(int count);

  /// How many guided practices a locked level holds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 guided practice} other{{count} guided practices}}'**
  String lockedPracticeCount(int count);

  /// Heading of what is left before a locked level opens.
  ///
  /// In en, this message translates to:
  /// **'Left to open it'**
  String get lockedLeftTitle;

  /// Lessons left in the level before.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more lesson in Level {level}} other{{count} more lessons in Level {level}}}'**
  String lockedLessonsLeft(int count, int level);

  /// Practice days left in the level before.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more day of practice} other{{count} more days of practice}}'**
  String lockedDaysLeft(int count);

  /// The level before's reflection.
  ///
  /// In en, this message translates to:
  /// **'Level {level} reflection'**
  String lockedReflection(int level);

  /// The lesson that opens a locked level.
  ///
  /// In en, this message translates to:
  /// **'Finish {title} first'**
  String lockedFinishFirst(String title);

  /// Screen-reader label of a finished item in the list.
  ///
  /// In en, this message translates to:
  /// **'{item}, done'**
  String lockedDoneSemantics(String item);

  /// Button to the level before a locked one.
  ///
  /// In en, this message translates to:
  /// **'Continue Level {number}'**
  String lockedContinue(int number);

  /// Toggle on a locked level (D-171).
  ///
  /// In en, this message translates to:
  /// **'Notify me when it opens'**
  String get lockedNotify;

  /// Under the notify toggle.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send you a notification when this level opens.'**
  String get lockedNotifyBody;

  /// The notify toggle could not be saved.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save that. Try again.'**
  String get lockedNotifyError;

  /// Title of the student progress page (6.15).
  ///
  /// In en, this message translates to:
  /// **'My progress'**
  String get progressTitle;

  /// When the student enrolled.
  ///
  /// In en, this message translates to:
  /// **'Enrolled {date}'**
  String progressEnrolled(String date);

  /// Enrolment status.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get progressStatusActive;

  /// Enrolment status.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get progressStatusPaused;

  /// Enrolment status.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get progressStatusCompleted;

  /// Enrolment status.
  ///
  /// In en, this message translates to:
  /// **'Access expired'**
  String get progressStatusExpired;

  /// Enrolment status.
  ///
  /// In en, this message translates to:
  /// **'Suspended'**
  String get progressStatusSuspended;

  /// Under "Level 2": "of 5 · 68%".
  ///
  /// In en, this message translates to:
  /// **'of {count} · {percent}%'**
  String progressLevelMeta(int count, int percent);

  /// Stat label.
  ///
  /// In en, this message translates to:
  /// **'Lessons done'**
  String get progressLessonsDone;

  /// Stat label.
  ///
  /// In en, this message translates to:
  /// **'Days practised'**
  String get progressDaysPractised;

  /// Stat label.
  ///
  /// In en, this message translates to:
  /// **'Day streak'**
  String get progressStreak;

  /// Stat label.
  ///
  /// In en, this message translates to:
  /// **'Assignments'**
  String get progressAssignments;

  /// Above the mentor name.
  ///
  /// In en, this message translates to:
  /// **'Your mentor'**
  String get progressYourMentor;

  /// Message the mentor (not built yet).
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get progressMessage;

  /// Why Message is disabled (D-189).
  ///
  /// In en, this message translates to:
  /// **'Messaging is coming soon'**
  String get progressMessageSoon;

  /// No completed levels yet.
  ///
  /// In en, this message translates to:
  /// **'No completed levels yet. They appear here as you finish them.'**
  String get progressNoCompleted;

  /// Button to the journey map.
  ///
  /// In en, this message translates to:
  /// **'View your journey'**
  String get progressViewJourney;

  /// Progress page with no enrolment.
  ///
  /// In en, this message translates to:
  /// **'No programme yet'**
  String get progressEmptyTitle;

  /// Progress page with no enrolment.
  ///
  /// In en, this message translates to:
  /// **'When you join a programme, your levels, lessons and mentor appear here.'**
  String get progressEmptyBody;

  /// Opens the completed levels page.
  ///
  /// In en, this message translates to:
  /// **'See all completed levels'**
  String get progressSeeAllCompleted;

  /// Badge on a completed level card.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completedBadge;

  /// When a level was started.
  ///
  /// In en, this message translates to:
  /// **'Started {date}'**
  String completedStarted(String date);

  /// Label under a lesson count.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{lesson} other{lessons}}'**
  String completedLessons(int count);

  /// Label under a practice-day count.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{practice day} other{practice days}}'**
  String completedPracticeDays(int count);

  /// Label under a reflection count.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{reflection} other{reflections}}'**
  String completedReflections(int count);

  /// The level after the completed ones.
  ///
  /// In en, this message translates to:
  /// **'Level {number} is next'**
  String completedNextTitle(int number);

  /// Under "Level 2 is next".
  ///
  /// In en, this message translates to:
  /// **'{percent}% of the way there. Keep going — it appears here when you finish.'**
  String completedNextBody(int percent);

  /// No completed levels.
  ///
  /// In en, this message translates to:
  /// **'No completed levels yet'**
  String get completedEmpty;

  /// Screen-reader summary of a completed level card.
  ///
  /// In en, this message translates to:
  /// **'{lessons} lessons, {days} practice days, {reflections} reflections'**
  String completedStatsSemantics(int lessons, int days, int reflections);

  /// Certificates page title (6.19) and the More / progress shortcut.
  ///
  /// In en, this message translates to:
  /// **'Certificates'**
  String get certTitle;

  /// Badge on a valid certificate in the list.
  ///
  /// In en, this message translates to:
  /// **'Issued'**
  String get certIssuedBadge;

  /// Badge on a certificate staff have revoked.
  ///
  /// In en, this message translates to:
  /// **'Revoked'**
  String get certRevokedBadge;

  /// Badge on the level the student is working on, under their certificates.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get certInProgressBadge;

  /// Meta line of a course certificate, before the date: "Course · 28 Oct 2026".
  ///
  /// In en, this message translates to:
  /// **'Course'**
  String get certCourseLabel;

  /// Progress of the level being worked on, e.g. "68% complete".
  ///
  /// In en, this message translates to:
  /// **'{percent}% complete'**
  String certPercentComplete(int percent);

  /// Note under the certificates list.
  ///
  /// In en, this message translates to:
  /// **'Certificates are issued by Jan Cosmic Foundation. Anyone can check one with its QR code or ID.'**
  String get certFooter;

  /// Certificates empty state title.
  ///
  /// In en, this message translates to:
  /// **'No certificates yet'**
  String get certEmptyTitle;

  /// Certificates empty state: how to earn one.
  ///
  /// In en, this message translates to:
  /// **'You earn a certificate each time you complete a level of your journey or finish every lesson in a course.'**
  String get certEmptyBody;

  /// Opens the QR scanner to check any certificate (6.22).
  ///
  /// In en, this message translates to:
  /// **'Verify a certificate'**
  String get certVerifyAction;

  /// Button on a completed level or finished course: opens its certificate.
  ///
  /// In en, this message translates to:
  /// **'View certificate'**
  String get certViewCertificate;

  /// Student progress button: opens the certificates list.
  ///
  /// In en, this message translates to:
  /// **'Your certificates'**
  String get certSeeAll;

  /// Certificate page title (6.20).
  ///
  /// In en, this message translates to:
  /// **'Certificate'**
  String get certDetailTitle;

  /// Eyebrow on the certificate card (upper-cased in code).
  ///
  /// In en, this message translates to:
  /// **'Certificate of completion'**
  String get certOfCompletion;

  /// Certificate card line above the holder's name.
  ///
  /// In en, this message translates to:
  /// **'This certifies that'**
  String get certCertifies;

  /// Certificate card line between the name and the achievement.
  ///
  /// In en, this message translates to:
  /// **'has completed'**
  String get certHasCompleted;

  /// Certificate card line under the achievement, e.g. "of the InnerSpace Programme".
  ///
  /// In en, this message translates to:
  /// **'of the {programme}'**
  String certOfProgramme(String programme);

  /// Label above the issue date on a certificate.
  ///
  /// In en, this message translates to:
  /// **'Issued'**
  String get certIssuedLabel;

  /// Label above the certificate ID (JCF-C-YYYY-NNNN).
  ///
  /// In en, this message translates to:
  /// **'Certificate ID'**
  String get certIdLabel;

  /// Screen reader label of the QR code.
  ///
  /// In en, this message translates to:
  /// **'QR code to verify this certificate'**
  String get certQrSemantics;

  /// Screen reader summary of the certificate card.
  ///
  /// In en, this message translates to:
  /// **'Certificate of completion. {name} has completed {title}. Issued {date}. Certificate ID {code}.'**
  String certCardSemantics(String name, String title, String date, String code);

  /// Primary action on a certificate: gets the A4 PDF.
  ///
  /// In en, this message translates to:
  /// **'Download PDF'**
  String get certDownloadPdf;

  /// Opens the share sheet for a certificate (6.21).
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get certShare;

  /// Note on a revoked certificate.
  ///
  /// In en, this message translates to:
  /// **'Jan Cosmic Foundation has revoked this certificate. It can no longer be downloaded or shared.'**
  String get certRevokedNote;

  /// Share sheet title (6.21).
  ///
  /// In en, this message translates to:
  /// **'Share your certificate'**
  String get certShareTitle;

  /// Under "Download PDF" in the share sheet.
  ///
  /// In en, this message translates to:
  /// **'A4, ready to print'**
  String get certPdfSub;

  /// Share sheet: saves the certificate card to Photos.
  ///
  /// In en, this message translates to:
  /// **'Save as image'**
  String get certSaveImage;

  /// Under "Save as image".
  ///
  /// In en, this message translates to:
  /// **'For your photos'**
  String get certSaveImageSub;

  /// Share sheet: sends the card image with the verification link to any app (WhatsApp and others).
  ///
  /// In en, this message translates to:
  /// **'Share image and link'**
  String get certShareImage;

  /// Under "Share image and link".
  ///
  /// In en, this message translates to:
  /// **'WhatsApp, messages and more'**
  String get certShareImageSub;

  /// Share sheet: copies the public verification link.
  ///
  /// In en, this message translates to:
  /// **'Copy verification link'**
  String get certCopyLink;

  /// Share sheet: the system share sheet with the link.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get certMoreOptions;

  /// Under "More options".
  ///
  /// In en, this message translates to:
  /// **'Email, LinkedIn and others'**
  String get certMoreOptionsSub;

  /// Text shared with the image or link.
  ///
  /// In en, this message translates to:
  /// **'My certificate from Jan Cosmic Foundation: {title}. Check it here: {url}'**
  String certShareText(String title, String url);

  /// While the PDF downloads.
  ///
  /// In en, this message translates to:
  /// **'Getting your PDF…'**
  String get certPdfPreparing;

  /// After the PDF was handed to the share sheet (saved, printed or sent).
  ///
  /// In en, this message translates to:
  /// **'{fileName} is ready'**
  String certPdfDone(String fileName);

  /// The PDF download failed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t get the PDF. Try again.'**
  String get certPdfFailed;

  /// After the certificate image was saved.
  ///
  /// In en, this message translates to:
  /// **'Saved to your photos'**
  String get certImageSaved;

  /// After the link was copied.
  ///
  /// In en, this message translates to:
  /// **'Verification link copied'**
  String get certLinkCopied;

  /// Sharing the image failed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t share the certificate. Try again.'**
  String get certShareFailed;

  /// Scanner and result page title (6.22).
  ///
  /// In en, this message translates to:
  /// **'Verify certificate'**
  String get verifyTitle;

  /// Under the camera preview.
  ///
  /// In en, this message translates to:
  /// **'Point your camera at the QR code on a certificate.'**
  String get verifyScanHint;

  /// Screen reader label of the camera preview.
  ///
  /// In en, this message translates to:
  /// **'Camera view for scanning a certificate QR code'**
  String get verifyCameraSemantics;

  /// Heading above the manual entry field.
  ///
  /// In en, this message translates to:
  /// **'Or type the ID'**
  String get verifyTypeInstead;

  /// Example certificate ID in the field (keep the format).
  ///
  /// In en, this message translates to:
  /// **'JCF-C-2026-0418'**
  String get verifyCodeHint;

  /// Manual entry error: not a certificate ID.
  ///
  /// In en, this message translates to:
  /// **'Enter an ID like JCF-C-2026-0418.'**
  String get verifyCodeInvalid;

  /// Checks the typed ID.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verifyAction;

  /// A scanned QR code with no certificate ID in it.
  ///
  /// In en, this message translates to:
  /// **'This QR code isn\'t a JCF certificate.'**
  String get verifyNotCertificate;

  /// Scanner: camera permission refused.
  ///
  /// In en, this message translates to:
  /// **'Camera access is off'**
  String get verifyCameraDeniedTitle;

  /// Scanner: camera permission refused, what to do.
  ///
  /// In en, this message translates to:
  /// **'To scan a QR code, allow camera access in Settings. You can also type the ID below.'**
  String get verifyCameraDeniedBody;

  /// Scanner: opens the app settings to allow the camera.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get verifyOpenSettings;

  /// Scanner: no camera or it failed to start.
  ///
  /// In en, this message translates to:
  /// **'The camera isn\'t available'**
  String get verifyCameraUnavailableTitle;

  /// Scanner: camera unavailable, fallback.
  ///
  /// In en, this message translates to:
  /// **'You can still type the certificate ID below.'**
  String get verifyCameraUnavailableBody;

  /// Result badge: a valid certificate.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verifyValidBadge;

  /// Result title: valid.
  ///
  /// In en, this message translates to:
  /// **'This certificate is genuine'**
  String get verifyValidTitle;

  /// Result line: valid.
  ///
  /// In en, this message translates to:
  /// **'Issued by Jan Cosmic Foundation.'**
  String get verifyValidBody;

  /// Result title: revoked.
  ///
  /// In en, this message translates to:
  /// **'This certificate has been revoked'**
  String get verifyRevokedTitle;

  /// Result line: revoked.
  ///
  /// In en, this message translates to:
  /// **'Jan Cosmic Foundation no longer stands behind it.'**
  String get verifyRevokedBody;

  /// Result title: unknown ID.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find this certificate'**
  String get verifyNotFoundTitle;

  /// Result line: unknown ID.
  ///
  /// In en, this message translates to:
  /// **'Check the ID {code} and try again.'**
  String verifyNotFoundBody(String code);

  /// Result row label: the holder.
  ///
  /// In en, this message translates to:
  /// **'Awarded to'**
  String get verifyAwardedTo;

  /// Result row label: the title.
  ///
  /// In en, this message translates to:
  /// **'Achievement'**
  String get verifyAchievement;

  /// Note under the verification result.
  ///
  /// In en, this message translates to:
  /// **'A check shows only the name, the achievement and the date. An ID that doesn\'t match never shows anyone\'s details.'**
  String get verifyPrivacyNote;

  /// Result: back to the scanner.
  ///
  /// In en, this message translates to:
  /// **'Scan another code'**
  String get verifyScanAnother;

  /// Result: the check failed (network).
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t check this certificate'**
  String get verifyError;

  /// Course progress card when the course certificate is issued.
  ///
  /// In en, this message translates to:
  /// **'Your course certificate is ready.'**
  String get courseCertificateReady;

  /// Course progress card when the course certificate was revoked.
  ///
  /// In en, this message translates to:
  /// **'Your certificate for this course has been revoked.'**
  String get courseCertificateRevoked;

  /// My registrations (7.25) for a guest: heading.
  ///
  /// In en, this message translates to:
  /// **'Sign in to see your registrations'**
  String get regSignInTitle;

  /// My registrations for a guest: body.
  ///
  /// In en, this message translates to:
  /// **'Programmes you register for, their QR cards and receipts appear here.'**
  String get regSignInBody;

  /// My registrations for a guest: button to sign in.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get regSignInAction;

  /// Segment on My registrations (7.26) before the count is known.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get regUpcoming;

  /// Segment on My registrations (7.27) before the count is known.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get regPast;

  /// Segment with the number of upcoming registrations, "Upcoming · 2".
  ///
  /// In en, this message translates to:
  /// **'Upcoming · {count}'**
  String regUpcomingCount(int count);

  /// Segment with the number of past registrations, "Past · 5".
  ///
  /// In en, this message translates to:
  /// **'Past · {count}'**
  String regPastCount(int count);

  /// Upcoming tab with nothing in it: heading.
  ///
  /// In en, this message translates to:
  /// **'Nothing coming up'**
  String get regUpcomingEmptyTitle;

  /// Upcoming tab with nothing in it: body.
  ///
  /// In en, this message translates to:
  /// **'When you register for a programme, it appears here with its QR cards.'**
  String get regUpcomingEmptyBody;

  /// Button from the empty Upcoming tab to the programmes list.
  ///
  /// In en, this message translates to:
  /// **'Browse programmes'**
  String get regBrowsePrograms;

  /// Past tab with nothing in it: heading.
  ///
  /// In en, this message translates to:
  /// **'No past registrations'**
  String get regPastEmptyTitle;

  /// Past tab with nothing in it: body.
  ///
  /// In en, this message translates to:
  /// **'Programmes you have attended or cancelled will be kept here.'**
  String get regPastEmptyBody;

  /// Heading of an unpaid registration (7.25), and its status badge text elsewhere.
  ///
  /// In en, this message translates to:
  /// **'Payment not finished'**
  String get regPaymentNotFinished;

  /// Unpaid registration: the amount and when its places are released (D-15). E.g. "GHS 600.00 · held until 6 Dec 2026, 10:42 AM".
  ///
  /// In en, this message translates to:
  /// **'{amount} · held until {time}'**
  String regAmountHeldUntil(String amount, String time);

  /// Unpaid registration detail: when its places are released (D-15).
  ///
  /// In en, this message translates to:
  /// **'Your places are held until {time}. Finish paying to keep them.'**
  String regHeldUntil(String time);

  /// Button on an unpaid registration that opens the payment.
  ///
  /// In en, this message translates to:
  /// **'Finish paying'**
  String get regFinishPaying;

  /// Snack: the unpaid registration was released before paying (D-15).
  ///
  /// In en, this message translates to:
  /// **'This registration was not paid in time and its places were released.'**
  String get regHoldExpired;

  /// Detail of an expired (unpaid) registration.
  ///
  /// In en, this message translates to:
  /// **'This registration wasn’t paid within 24 hours, so its places were released. Register again if places are still free.'**
  String get regExpiredNote;

  /// After paying, the places were gone (paid after the hold expired, D-207).
  ///
  /// In en, this message translates to:
  /// **'Your payment was received, but the places were no longer free. Your centre will contact you about a refund.'**
  String get regPaidButFull;

  /// Eyebrow over the next confirmed programme when it has no date.
  ///
  /// In en, this message translates to:
  /// **'Next up'**
  String get regNextUp;

  /// Eyebrow over the next confirmed programme, "Next up · in 3 days". {when} is regStartsIn.
  ///
  /// In en, this message translates to:
  /// **'Next up · {when}'**
  String regNextUpIn(String when);

  /// How soon a programme starts, lower case, used inside regNextUpIn.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{today} =1{tomorrow} other{in {count} days}}'**
  String regStartsIn(int count);

  /// Badge on a registration: how soon the programme starts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Today} =1{Tomorrow} other{In {count} days}}'**
  String regStartsInBadge(int count);

  /// Badge: the programme has started and not ended.
  ///
  /// In en, this message translates to:
  /// **'Happening now'**
  String get regHappeningNow;

  /// Badge: the programme is over.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get regEnded;

  /// Number of people in a registration.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person} other{{count} people}}'**
  String regPeople(int count);

  /// Button and title: the QR programme ID cards (7.23).
  ///
  /// In en, this message translates to:
  /// **'QR cards'**
  String get regQrCards;

  /// Button opening the QR cards.
  ///
  /// In en, this message translates to:
  /// **'Open QR cards'**
  String get regOpenQrCards;

  /// Button opening a registration’s detail.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get regDetails;

  /// Status badge: unpaid registration.
  ///
  /// In en, this message translates to:
  /// **'Payment not finished'**
  String get regStatusPending;

  /// Status badge: confirmed (free) registration.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get regStatusConfirmed;

  /// Status badge: confirmed and paid.
  ///
  /// In en, this message translates to:
  /// **'Confirmed · paid'**
  String get regStatusConfirmedPaid;

  /// Status badge: cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get regStatusCancelled;

  /// Status badge: unpaid and released after 24 hours.
  ///
  /// In en, this message translates to:
  /// **'Not paid in time'**
  String get regStatusExpired;

  /// Status badge on a past registration someone was checked in for.
  ///
  /// In en, this message translates to:
  /// **'Attended'**
  String get regStatusAttended;

  /// Status badge on a past confirmed registration without a check-in.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get regStatusEnded;

  /// Registration detail (7.28) title while loading.
  ///
  /// In en, this message translates to:
  /// **'Registration'**
  String get regDetailTitle;

  /// Section heading on the detail: the people in the registration.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person} other{{count} people}}'**
  String regPeopleTitle(int count);

  /// Spoken label of a person’s QR code, and the button that opens it.
  ///
  /// In en, this message translates to:
  /// **'Check-in QR code for {name}'**
  String regQrFor(String name);

  /// Section heading: accommodation.
  ///
  /// In en, this message translates to:
  /// **'Accommodation'**
  String get regAccommodation;

  /// Rooms reserved, "2 × Twin room".
  ///
  /// In en, this message translates to:
  /// **'{count} × {tier}'**
  String regRooms(int count, String tier);

  /// Under the rooms: actual rooms are given at check-in (D-200).
  ///
  /// In en, this message translates to:
  /// **'Your room numbers are given at check-in.'**
  String get regRoomsAssignedAtCheckIn;

  /// Section heading: amounts and payment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get regPaymentTitle;

  /// A price line for several people, "Programme fee × 3".
  ///
  /// In en, this message translates to:
  /// **'{label} × {count}'**
  String regLineTimes(String label, int count);

  /// Row label: amount paid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get regPaid;

  /// Row label: total to pay (unpaid or free).
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get regTotal;

  /// Row label: how it was paid.
  ///
  /// In en, this message translates to:
  /// **'Paid with'**
  String get regPaidWith;

  /// Receipt: row label, link and screen title (7.24).
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get regReceipt;

  /// Button opening maps with directions to the venue.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get regDirections;

  /// Snack when no maps app could open.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open maps.'**
  String get regDirectionsFailed;

  /// Button: cancel the registration.
  ///
  /// In en, this message translates to:
  /// **'Cancel my place'**
  String get regCancelPlace;

  /// Dialog button: do not cancel.
  ///
  /// In en, this message translates to:
  /// **'Keep my place'**
  String get regKeepPlace;

  /// Cancel dialog title.
  ///
  /// In en, this message translates to:
  /// **'Cancel your place?'**
  String get regCancelConfirmTitle;

  /// Cancel dialog body for an unpaid or free registration.
  ///
  /// In en, this message translates to:
  /// **'Your places will be released for someone else.'**
  String get regCancelConfirmBody;

  /// Cancel dialog body for a paid registration (D-12: refunds by the centre).
  ///
  /// In en, this message translates to:
  /// **'Your places will be released. Refunds are made by your centre, not in the app.'**
  String get regCancelConfirmPaid;

  /// Snack after cancelling.
  ///
  /// In en, this message translates to:
  /// **'Your registration was cancelled.'**
  String get regCancelled;

  /// Snack when cancelling failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t cancel. Try again.'**
  String get regCancelFailed;

  /// After the free cancellation date (D-12).
  ///
  /// In en, this message translates to:
  /// **'Free cancellation has ended. To change or cancel, contact your centre.'**
  String get regCancelContactCentre;

  /// Under Cancel: until when cancelling is free.
  ///
  /// In en, this message translates to:
  /// **'Free cancellation until {date}. After that, contact your centre.'**
  String regFreeCancellationUntil(String date);

  /// QR cards counter, "2 of 3".
  ///
  /// In en, this message translates to:
  /// **'{index} of {count}'**
  String regCardOf(int index, int count);

  /// Eyebrow on a QR card.
  ///
  /// In en, this message translates to:
  /// **'Programme ID card'**
  String get regIdCardEyebrow;

  /// Badge on a card: this person was checked in.
  ///
  /// In en, this message translates to:
  /// **'Checked in'**
  String get regCheckedIn;

  /// Footer of the QR cards.
  ///
  /// In en, this message translates to:
  /// **'Screen brightness raised for scanning · Saved for offline use'**
  String get regCardsFooter;

  /// Footer of the QR cards when they come from the device (offline).
  ///
  /// In en, this message translates to:
  /// **'Offline · showing your saved cards'**
  String get regCardsShowingSaved;

  /// QR cards with no network and nothing saved.
  ///
  /// In en, this message translates to:
  /// **'You’re offline and these cards aren’t saved on this phone yet. Open them once with a connection to keep them.'**
  String get regCardsOfflineNone;

  /// QR cards of an unconfirmed registration.
  ///
  /// In en, this message translates to:
  /// **'QR cards appear once the registration is confirmed.'**
  String get regCardsNotYet;

  /// Receipt row: when it was paid.
  ///
  /// In en, this message translates to:
  /// **'Paid on'**
  String get regPaidOn;

  /// Receipt row: payment method.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get regMethod;

  /// Receipt row: the registration reference.
  ///
  /// In en, this message translates to:
  /// **'Registration'**
  String get regRegistration;

  /// Receipt total.
  ///
  /// In en, this message translates to:
  /// **'Total paid'**
  String get regTotalPaid;

  /// Receipt footer: who issued it.
  ///
  /// In en, this message translates to:
  /// **'Jan Cosmic Foundation · Accra, Ghana'**
  String get regReceiptFoundation;

  /// Receipt footer (D-12).
  ///
  /// In en, this message translates to:
  /// **'Refunds and changes are handled by your centre.'**
  String get regRefundsByCentre;

  /// Receipt screen for a registration without a payment.
  ///
  /// In en, this message translates to:
  /// **'There is no receipt for this registration.'**
  String get regReceiptNone;

  /// Shared receipt text, "Receipt R-2026-01873 · Harmattan Silent Retreat · GHS 4,110.00".
  ///
  /// In en, this message translates to:
  /// **'Receipt {number} · {program} · {amount}'**
  String regReceiptShareText(String number, String program, String amount);

  /// Shared receipt text: the registration reference.
  ///
  /// In en, this message translates to:
  /// **'Registration {reference}'**
  String regReceiptRegistration(String reference);

  /// Snack when sharing the receipt failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t share the receipt.'**
  String get regReceiptShareFailed;

  /// Snack when the receipt PDF could not be downloaded.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t get the PDF. Try again.'**
  String get regReceiptPdfFailed;

  /// Payment method: card.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get regMethodCard;

  /// Payment method: mobile money.
  ///
  /// In en, this message translates to:
  /// **'Mobile money'**
  String get regMethodMobileMoney;

  /// Payment method: bank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get regMethodBank;

  /// Payment method: anything else through Paystack.
  ///
  /// In en, this message translates to:
  /// **'Paystack'**
  String get regMethodOther;

  /// Payment method with the last digits, "Mobile money ••• 0824".
  ///
  /// In en, this message translates to:
  /// **'{method} ••• {digits}'**
  String regMethodWithDigits(String method, String digits);

  /// Button to the member’s own registration (programme page, after registering).
  ///
  /// In en, this message translates to:
  /// **'View my registration'**
  String get regViewMine;

  /// Register button when the programme has no seats left.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get regProgramFull;

  /// Register sheet: the server refused because the programme is full (holds count, D-15).
  ///
  /// In en, this message translates to:
  /// **'This programme is full. Places held for unpaid registrations are released after 24 hours, so check again later.'**
  String get regFullError;

  /// Register sheet: not enough rooms of that type for the group.
  ///
  /// In en, this message translates to:
  /// **'Not enough rooms of that type are left for your group. Choose another option.'**
  String get regRoomsSoldOutError;

  /// Register sheet: more people than one registration allows (D-198).
  ///
  /// In en, this message translates to:
  /// **'At most {count} people per registration.'**
  String regTooManyPeople(int count);

  /// Programs home: search button; also the search field hint (7.3).
  ///
  /// In en, this message translates to:
  /// **'Search programmes'**
  String get progSearchTooltip;

  /// Programs home: opens the programme finder (7.2).
  ///
  /// In en, this message translates to:
  /// **'Find a programme'**
  String get progFinderTooltip;

  /// Programme type badge.
  ///
  /// In en, this message translates to:
  /// **'Retreat'**
  String get progTypeRetreat;

  /// Programme type badge.
  ///
  /// In en, this message translates to:
  /// **'Course'**
  String get progTypeCourse;

  /// Programme type badge.
  ///
  /// In en, this message translates to:
  /// **'Workshop'**
  String get progTypeWorkshop;

  /// Programme type badge.
  ///
  /// In en, this message translates to:
  /// **'Gathering'**
  String get progTypeGathering;

  /// Type chip and list title (plural).
  ///
  /// In en, this message translates to:
  /// **'Retreats'**
  String get progTypeRetreats;

  /// Type chip and list title (plural).
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get progTypeCourses;

  /// Type chip and list title (plural).
  ///
  /// In en, this message translates to:
  /// **'Workshops'**
  String get progTypeWorkshops;

  /// Type chip and list title (plural).
  ///
  /// In en, this message translates to:
  /// **'Gatherings'**
  String get progTypeGatherings;

  /// Type chip: every programme.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get progAll;

  /// Online programme: chip, badge and place.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get progOnline;

  /// Audience badge: public programme.
  ///
  /// In en, this message translates to:
  /// **'Open to everyone'**
  String get progAudienceEveryone;

  /// Audience badge: members and students.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get progAudienceMembers;

  /// Audience badge: students only.
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get progAudienceStudents;

  /// State badge: registration is open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get progStateOpen;

  /// State badge: open with few places left.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 place left} other{{count} places left}}'**
  String progStatePlacesLeft(int count);

  /// State badge and button: registration opens on a day.
  ///
  /// In en, this message translates to:
  /// **'Opens {date}'**
  String progStateOpensOn(String date);

  /// State badge: registration opens later.
  ///
  /// In en, this message translates to:
  /// **'Opening soon'**
  String get progStateOpeningSoon;

  /// State badge: registration has closed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get progStateClosed;

  /// State badge: no places left.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get progStateFull;

  /// State badge: the reader has a registration.
  ///
  /// In en, this message translates to:
  /// **'Registered'**
  String get progStateRegistered;

  /// Programs home hero badge.
  ///
  /// In en, this message translates to:
  /// **'Registration opens {date}'**
  String progHeroOpens(String date);

  /// Price: free programme.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get progFree;

  /// Price with several choices: the lowest.
  ///
  /// In en, this message translates to:
  /// **'from {price}'**
  String progFromPrice(String price);

  /// Programs home: My registrations strip.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing booked yet} =1{1 upcoming} other{{count} upcoming}}'**
  String progMyRegsUpcoming(int count);

  /// Programs home: My registrations strip when signed out.
  ///
  /// In en, this message translates to:
  /// **'Sign in to see yours'**
  String get progMyRegsGuest;

  /// Programs home section.
  ///
  /// In en, this message translates to:
  /// **'Open for registration'**
  String get progOpenForRegistration;

  /// Programs home section: other upcoming programmes.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get progComingUp;

  /// Programs home: section link.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get progSeeAll;

  /// Programs home: nothing published.
  ///
  /// In en, this message translates to:
  /// **'No programmes yet'**
  String get progEmptyTitle;

  /// Programs home: nothing published.
  ///
  /// In en, this message translates to:
  /// **'New retreats, courses and workshops appear here when registration opens.'**
  String get progEmptyBody;

  /// Finder (7.2): first question.
  ///
  /// In en, this message translates to:
  /// **'1 · What are you looking for?'**
  String get progFinderWhat;

  /// Finder: any type.
  ///
  /// In en, this message translates to:
  /// **'Not sure yet'**
  String get progFinderNotSure;

  /// Finder: second question.
  ///
  /// In en, this message translates to:
  /// **'2 · Where?'**
  String get progFinderWhere;

  /// Finder: any place.
  ///
  /// In en, this message translates to:
  /// **'Anywhere'**
  String get progFinderAnywhere;

  /// Finder: tick box.
  ///
  /// In en, this message translates to:
  /// **'Include online programmes'**
  String get progFinderIncludeOnline;

  /// Finder: third question.
  ///
  /// In en, this message translates to:
  /// **'3 · When?'**
  String get progFinderWhen;

  /// Finder: any time.
  ///
  /// In en, this message translates to:
  /// **'Any time'**
  String get progWhenAny;

  /// Finder: this month.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get progWhenThisMonth;

  /// Finder: next three months.
  ///
  /// In en, this message translates to:
  /// **'Next 3 months'**
  String get progWhenNext3Months;

  /// Finder: choose a date range.
  ///
  /// In en, this message translates to:
  /// **'Pick dates'**
  String get progWhenPickDates;

  /// Finder and filter sheet button with the server count.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No programmes} =1{Show 1 programme} other{Show {count} programmes}}'**
  String progShowPrograms(int count);

  /// Finder and filter sheet button while counting.
  ///
  /// In en, this message translates to:
  /// **'Show programmes'**
  String get progShowResults;

  /// Search results and list: how many.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 programme} other{{count} programmes}}'**
  String progCount(int count);

  /// Search (7.3) before typing.
  ///
  /// In en, this message translates to:
  /// **'Search by name, place or centre.'**
  String get progSearchPrompt;

  /// Search: nothing found.
  ///
  /// In en, this message translates to:
  /// **'Try a place, a centre or a type such as retreat.'**
  String get progSearchEmptyBody;

  /// Filter sheet (7.4) title and filter button.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get progFiltersTitle;

  /// Filter button label when filters are on.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Filters, 1 on} other{Filters, {count} on}}'**
  String progFiltersOn(int count);

  /// Filter sheet: reset.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get progClearAll;

  /// Filter sheet group.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get progFilterType;

  /// Filter sheet group.
  ///
  /// In en, this message translates to:
  /// **'Centre'**
  String get progFilterCentre;

  /// Filter sheet group.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get progFilterCost;

  /// Filter: any cost.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get progCostAny;

  /// Filter: paid programmes.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get progCostPaid;

  /// Filter sheet group.
  ///
  /// In en, this message translates to:
  /// **'Dates'**
  String get progFilterDates;

  /// Filter sheet: no date range.
  ///
  /// In en, this message translates to:
  /// **'Any dates'**
  String get progAnyDates;

  /// Filter sheet: remove the date range.
  ///
  /// In en, this message translates to:
  /// **'Clear dates'**
  String get progClearDates;

  /// Filter sheet switch.
  ///
  /// In en, this message translates to:
  /// **'Only programmes I can join'**
  String get progFilterCanJoin;

  /// Filter sheet switch note.
  ///
  /// In en, this message translates to:
  /// **'Leaves out closed ones and those for other groups'**
  String get progFilterCanJoinNote;

  /// List (7.5) title with no type.
  ///
  /// In en, this message translates to:
  /// **'All programmes'**
  String get progAllTitle;

  /// List title: online only.
  ///
  /// In en, this message translates to:
  /// **'Online programmes'**
  String get progOnlineTitle;

  /// List: nothing matches.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches'**
  String get progListEmptyTitle;

  /// List: nothing matches.
  ///
  /// In en, this message translates to:
  /// **'Try fewer filters or another type.'**
  String get progListEmptyBody;

  /// List empty state action.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get progClearFilters;

  /// List: load the next page.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get progShowMore;

  /// Detail fact label.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get progFactWhen;

  /// Detail fact label.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get progFactWhere;

  /// Detail fact label.
  ///
  /// In en, this message translates to:
  /// **'Who'**
  String get progFactWho;

  /// Detail fact label.
  ///
  /// In en, this message translates to:
  /// **'Places'**
  String get progFactPlaces;

  /// Detail: who it is for.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get progWhoEveryone;

  /// Detail: who it is for.
  ///
  /// In en, this message translates to:
  /// **'Members and students'**
  String get progWhoMembers;

  /// Detail: who it is for.
  ///
  /// In en, this message translates to:
  /// **'Students only'**
  String get progWhoStudents;

  /// Detail: places left of the capacity.
  ///
  /// In en, this message translates to:
  /// **'{left} of {total} left'**
  String progPlacesOf(int left, int total);

  /// Detail: no capacity.
  ///
  /// In en, this message translates to:
  /// **'No limit'**
  String get progPlacesNoLimit;

  /// Programme without dates.
  ///
  /// In en, this message translates to:
  /// **'Dates to come'**
  String get progDatesToCome;

  /// Detail section.
  ///
  /// In en, this message translates to:
  /// **'What’s included'**
  String get progWhatsIncluded;

  /// Detail section: accommodation preview.
  ///
  /// In en, this message translates to:
  /// **'Where you’ll stay'**
  String get progStayTitle;

  /// Detail: price per person.
  ///
  /// In en, this message translates to:
  /// **'{price} per person'**
  String progPerPerson(String price);

  /// Detail: room size.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 bed per room} other{{count} beds per room}}'**
  String progBedsPerRoom(int count);

  /// Detail: accommodation with no rooms left.
  ///
  /// In en, this message translates to:
  /// **'Sold out'**
  String get progSoldOut;

  /// Detail section: fees.
  ///
  /// In en, this message translates to:
  /// **'What it costs'**
  String get progCostsTitle;

  /// Detail bottom bar label above the price.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get progFrom;

  /// Detail bottom bar label above a single price.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get progPrice;

  /// Detail: register button.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get progRegister;

  /// Detail: the reader already has a registration.
  ///
  /// In en, this message translates to:
  /// **'Registered — view'**
  String get progRegisteredView;

  /// Detail: registration closed.
  ///
  /// In en, this message translates to:
  /// **'Registration closed'**
  String get progRegistrationClosed;

  /// Detail: disabled button for a member on a students programme.
  ///
  /// In en, this message translates to:
  /// **'For students'**
  String get progStudentsOnlyButton;

  /// Detail note for a member on a students-only programme.
  ///
  /// In en, this message translates to:
  /// **'This programme is for students. Ask your centre about the student path.'**
  String get progNotEligibleStudents;

  /// Detail for a guest on a gated programme.
  ///
  /// In en, this message translates to:
  /// **'For members'**
  String get progMembersOnlyTitle;

  /// Detail for a guest on a gated programme.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your JCF membership to see this programme and register.'**
  String get progMembersOnlyBody;

  /// Detail failed to load.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load this programme.'**
  String get progLoadError;

  /// Detail: online programme before a confirmed place.
  ///
  /// In en, this message translates to:
  /// **'Held online. The joining link appears here once your place is confirmed.'**
  String get progOnlineNote;

  /// Detail: open the joining link.
  ///
  /// In en, this message translates to:
  /// **'Join online'**
  String get progJoinOnline;

  /// Wizard header: which step.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String wizStepOf(int step, int total);

  /// Wizard header, read by screen readers.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}: {title}'**
  String wizStepSemantics(int step, int total, String title);

  /// Step 1 title (7.8).
  ///
  /// In en, this message translates to:
  /// **'Your details'**
  String get wizStepDetails;

  /// Step 2 title (7.9).
  ///
  /// In en, this message translates to:
  /// **'Who’s attending?'**
  String get wizStepPeople;

  /// Step 3 title (7.13).
  ///
  /// In en, this message translates to:
  /// **'Where will you stay?'**
  String get wizStepStay;

  /// Step 4 title for a paid programme (7.16).
  ///
  /// In en, this message translates to:
  /// **'Review and pay'**
  String get wizStepReview;

  /// Step 4 title for a free programme.
  ///
  /// In en, this message translates to:
  /// **'Review and register'**
  String get wizStepReviewFree;

  /// Progress label of step 1.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get wizShortDetails;

  /// Progress label of step 2.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get wizShortPeople;

  /// Progress label of step 3.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get wizShortStay;

  /// Progress label of step 4.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get wizShortReview;

  /// Wizard: next step.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get wizContinue;

  /// People step button when rooms come next.
  ///
  /// In en, this message translates to:
  /// **'Choose rooms'**
  String get wizChooseRooms;

  /// Button to the review step.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get wizReviewButton;

  /// Review: create the registration and pay.
  ///
  /// In en, this message translates to:
  /// **'Continue to payment'**
  String get wizContinueToPayment;

  /// Review: register for a free programme.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get wizRegisterFree;

  /// Step 1: the booker card, filled from their record.
  ///
  /// In en, this message translates to:
  /// **'From your JCF record'**
  String get wizFromRecord;

  /// A question that need not be answered.
  ///
  /// In en, this message translates to:
  /// **'{label} (optional)'**
  String wizOptionalLabel(String label);

  /// Yes/no question.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get wizYes;

  /// Yes/no question.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get wizNo;

  /// Validation: required.
  ///
  /// In en, this message translates to:
  /// **'Please answer this question.'**
  String get wizErrorRequired;

  /// Validation: email.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get wizErrorEmail;

  /// Validation: phone.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number.'**
  String get wizErrorPhone;

  /// Validation: number.
  ///
  /// In en, this message translates to:
  /// **'Enter a number.'**
  String get wizErrorNumber;

  /// Validation: choice.
  ///
  /// In en, this message translates to:
  /// **'Choose one of the options.'**
  String get wizErrorChoice;

  /// Wizard: the step has errors.
  ///
  /// In en, this message translates to:
  /// **'Some answers need another look.'**
  String get wizFixErrors;

  /// Step 1 when the form has no questions.
  ///
  /// In en, this message translates to:
  /// **'This programme has no extra questions.'**
  String get wizNoQuestions;

  /// People step choice.
  ///
  /// In en, this message translates to:
  /// **'Just me'**
  String get wizJustMe;

  /// People step choice.
  ///
  /// In en, this message translates to:
  /// **'Me and others'**
  String get wizMeAndOthers;

  /// Under "Me and others".
  ///
  /// In en, this message translates to:
  /// **'Family or friends. You pay for everyone.'**
  String get wizMeAndOthersHint;

  /// People step: places left.
  ///
  /// In en, this message translates to:
  /// **'Places left: {count}.'**
  String wizPlacesLeft(int count);

  /// People step and review: the 24-hour hold (D-15).
  ///
  /// In en, this message translates to:
  /// **'Your places are held for 24 hours once you continue to payment.'**
  String get wizHeldNote;

  /// Group list intro (7.10, D-199).
  ///
  /// In en, this message translates to:
  /// **'Add each person’s details. You keep everyone’s QR cards in the app.'**
  String get wizGroupIntro;

  /// Group limit (D-198).
  ///
  /// In en, this message translates to:
  /// **'Up to {count} people per registration.'**
  String wizMaxPeople(int count);

  /// Group list button.
  ///
  /// In en, this message translates to:
  /// **'Add another person'**
  String get wizAddPerson;

  /// The booker in the group list.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get wizYou;

  /// A participant without a name yet.
  ///
  /// In en, this message translates to:
  /// **'Person {number}'**
  String wizPersonN(int number);

  /// Group list badge.
  ///
  /// In en, this message translates to:
  /// **'Needs details'**
  String get wizNeedsDetails;

  /// Group list badge.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get wizComplete;

  /// Group list: edit a participant.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String wizEditPerson(String name);

  /// Group list: remove a participant.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String wizRemovePerson(String name);

  /// A number of people.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person} other{{count} people}}'**
  String wizPeopleCount(int count);

  /// Add-ons section (7.12).
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get wizOptionsTitle;

  /// Add-ons: what everyone gets.
  ///
  /// In en, this message translates to:
  /// **'Included for everyone'**
  String get wizIncludedForEveryone;

  /// Add-ons: chosen per participant (D-204).
  ///
  /// In en, this message translates to:
  /// **'Choose add-ons for each person.'**
  String get wizOptionsHint;

  /// Add-on price per person.
  ///
  /// In en, this message translates to:
  /// **'+ {amount} per person'**
  String wizPerPersonPrice(String amount);

  /// Add-on price once.
  ///
  /// In en, this message translates to:
  /// **'+ {amount}'**
  String wizFlatPrice(String amount);

  /// Screen reader label of an add-on chip.
  ///
  /// In en, this message translates to:
  /// **'{option} for {name}'**
  String wizOptionFor(String option, String name);

  /// People step: someone has no name.
  ///
  /// In en, this message translates to:
  /// **'Add a name for everyone in your group.'**
  String get wizMissingNames;

  /// People step note (D-13).
  ///
  /// In en, this message translates to:
  /// **'Everyone pays the same price unless the programme says otherwise.'**
  String get wizSamePrice;

  /// Age group.
  ///
  /// In en, this message translates to:
  /// **'Adult'**
  String get wizAgeAdult;

  /// Age group.
  ///
  /// In en, this message translates to:
  /// **'13–17'**
  String get wizAgeTeen;

  /// Age group.
  ///
  /// In en, this message translates to:
  /// **'Under 13'**
  String get wizAgeChild;

  /// Participant sheet title (new).
  ///
  /// In en, this message translates to:
  /// **'Add a person'**
  String get wizSheetAdd;

  /// Participant sheet field.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get wizFullName;

  /// Participant sheet field.
  ///
  /// In en, this message translates to:
  /// **'Age group'**
  String get wizAgeGroup;

  /// Participant sheet field.
  ///
  /// In en, this message translates to:
  /// **'Relationship to you'**
  String get wizRelationship;

  /// Participant sheet hint.
  ///
  /// In en, this message translates to:
  /// **'For example daughter or friend'**
  String get wizRelationshipHint;

  /// Participant sheet field.
  ///
  /// In en, this message translates to:
  /// **'Phone (optional)'**
  String get wizPhoneOptional;

  /// Participant sheet field (D-199).
  ///
  /// In en, this message translates to:
  /// **'Email (optional)'**
  String get wizEmailOptional;

  /// Participant sheet: copy the booker’s answers.
  ///
  /// In en, this message translates to:
  /// **'Same answers as me'**
  String get wizSameAnswers;

  /// Participant sheet button.
  ///
  /// In en, this message translates to:
  /// **'Save person'**
  String get wizSavePerson;

  /// Participant sheet: name missing.
  ///
  /// In en, this message translates to:
  /// **'Enter a name.'**
  String get wizEnterName;

  /// A number of rooms.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 room} other{{count} rooms}}'**
  String wizRoomsCount(int count);

  /// Room card: "3 people → 2 rooms".
  ///
  /// In en, this message translates to:
  /// **'{people} → {rooms}'**
  String wizRoomsForGroup(String people, String rooms);

  /// Screen reader version of the rooms line.
  ///
  /// In en, this message translates to:
  /// **'{people} need {rooms}'**
  String wizRoomsForGroupSemantics(String people, String rooms);

  /// Room availability.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 room left} other{{count} rooms left}}'**
  String wizRoomsLeft(int count);

  /// Room with no limit.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get wizAvailable;

  /// Sold-out room type.
  ///
  /// In en, this message translates to:
  /// **'Fully booked'**
  String get wizFullyBooked;

  /// Room type too small for the group.
  ///
  /// In en, this message translates to:
  /// **'Not enough rooms left for your group'**
  String get wizNotEnoughRooms;

  /// Stay step note (D-200).
  ///
  /// In en, this message translates to:
  /// **'Rooms are counted for your group. Staff assign the actual rooms at check-in, together where possible.'**
  String get wizPlacementNote;

  /// Sold-out room: join the waitlist (7.14).
  ///
  /// In en, this message translates to:
  /// **'Notify me if one frees up'**
  String get wizJoinWaitlist;

  /// Sold-out room: leave the waitlist.
  ///
  /// In en, this message translates to:
  /// **'Leave the waitlist'**
  String get wizLeaveWaitlist;

  /// Sold-out room: on the waitlist.
  ///
  /// In en, this message translates to:
  /// **'You’re on the waitlist. We’ll let you know if a room frees up.'**
  String get wizOnWaitlist;

  /// Sold-out room explanation (D-15).
  ///
  /// In en, this message translates to:
  /// **'Rooms are released when someone cancels or a payment isn’t completed within 24 hours.'**
  String get wizWaitlistNote;

  /// Waitlist call failed.
  ///
  /// In en, this message translates to:
  /// **'Could not update the waitlist. Try again.'**
  String get wizWaitlistFailed;

  /// Stay step: nothing chosen.
  ///
  /// In en, this message translates to:
  /// **'Choose where you’ll stay to continue.'**
  String get wizChooseRoom;

  /// Stay step: no room type has space.
  ///
  /// In en, this message translates to:
  /// **'Every room type is fully booked. Join a waitlist and we’ll tell you when a room frees up.'**
  String get wizAllSoldOut;

  /// Cost bar and summary.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get wizTotal;

  /// Cost bar label.
  ///
  /// In en, this message translates to:
  /// **'Total · tap for details'**
  String get wizTotalTapForDetails;

  /// Cost bar: screen reader hint.
  ///
  /// In en, this message translates to:
  /// **'Show cost breakdown'**
  String get wizShowBreakdown;

  /// Cost sheet title.
  ///
  /// In en, this message translates to:
  /// **'Cost summary'**
  String get wizCostSummary;

  /// Cost sheet badge: updates as you choose.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get wizLive;

  /// Cost line: "GHS 500 × 3 people".
  ///
  /// In en, this message translates to:
  /// **'{unit} × {count}'**
  String wizUnitTimes(String unit, String count);

  /// Room cost line.
  ///
  /// In en, this message translates to:
  /// **'{unit} × {people} · {rooms}'**
  String wizRoomLineMeta(String unit, String people, String rooms);

  /// Flat cost line.
  ///
  /// In en, this message translates to:
  /// **'Once per registration'**
  String get wizOncePerRegistration;

  /// Cost sheet footnote.
  ///
  /// In en, this message translates to:
  /// **'Calculated by JCF from your choices. Paid in {currency}.'**
  String wizCalculatedNote(String currency);

  /// Close the cost sheet.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get wizDone;

  /// Quote call failed.
  ///
  /// In en, this message translates to:
  /// **'Could not update the total. It is checked again before you pay.'**
  String get wizQuoteError;

  /// Cost bar while the first quote loads.
  ///
  /// In en, this message translates to:
  /// **'Calculating…'**
  String get wizCalculating;

  /// Review section.
  ///
  /// In en, this message translates to:
  /// **'Programme'**
  String get wizReviewProgramme;

  /// Review section.
  ///
  /// In en, this message translates to:
  /// **'Room and options'**
  String get wizReviewStay;

  /// Review: edit link.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get wizEdit;

  /// Review: edit link for screen readers.
  ///
  /// In en, this message translates to:
  /// **'Edit {section}'**
  String wizEditSection(String section);

  /// Review: no room chosen.
  ///
  /// In en, this message translates to:
  /// **'No accommodation'**
  String get wizNoRoom;

  /// Review: no add-ons.
  ///
  /// In en, this message translates to:
  /// **'No options'**
  String get wizNoOptions;

  /// Review: answers given.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No answers} =1{1 answer} other{{count} answers}}'**
  String wizAnswersCount(int count);

  /// Review consent (D-225).
  ///
  /// In en, this message translates to:
  /// **'I agree to the programme guidelines'**
  String get wizAgreeGuidelines;

  /// Review consent (D-225).
  ///
  /// In en, this message translates to:
  /// **'I agree to the cancellation policy'**
  String get wizAgreePolicy;

  /// Review: open the guidelines.
  ///
  /// In en, this message translates to:
  /// **'Read the guidelines'**
  String get wizReadGuidelines;

  /// Review: open the policy.
  ///
  /// In en, this message translates to:
  /// **'Read the cancellation policy'**
  String get wizReadPolicy;

  /// Guidelines sheet title.
  ///
  /// In en, this message translates to:
  /// **'Programme guidelines'**
  String get wizGuidelinesTitle;

  /// Policy sheet title.
  ///
  /// In en, this message translates to:
  /// **'Cancellation policy'**
  String get wizPolicyTitle;

  /// Standard policy with a free-cancellation date (D-209).
  ///
  /// In en, this message translates to:
  /// **'You can cancel in the app until {date}. After that, contact your centre to change or cancel. Refunds are arranged by your centre.'**
  String wizPolicyDefaultUntil(String date);

  /// Standard policy without a date (D-12).
  ///
  /// In en, this message translates to:
  /// **'After paying, contact your centre to change or cancel. Refunds are arranged by your centre.'**
  String get wizPolicyDefault;

  /// Review: consent missing.
  ///
  /// In en, this message translates to:
  /// **'Tick both boxes to continue.'**
  String get wizConsentRequired;

  /// Server: closed.
  ///
  /// In en, this message translates to:
  /// **'Registration for this programme has closed.'**
  String get wizClosedError;

  /// Server: not open.
  ///
  /// In en, this message translates to:
  /// **'Registration has not opened yet.'**
  String get wizNotOpenError;

  /// Server: invalid options.
  ///
  /// In en, this message translates to:
  /// **'An option you chose is no longer offered. Check the options.'**
  String get wizOptionsError;

  /// Register failed.
  ///
  /// In en, this message translates to:
  /// **'Could not register. Check your connection and try again.'**
  String get wizGenericError;

  /// Closed: leave the wizard.
  ///
  /// In en, this message translates to:
  /// **'Back to the programme'**
  String get wizBackToProgramme;

  /// Schedule screen and detail section (7.7).
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get progScheduleTitle;

  /// Detail: open the schedule.
  ///
  /// In en, this message translates to:
  /// **'See the full schedule'**
  String get progScheduleSeeAll;

  /// Schedule screen: no sessions.
  ///
  /// In en, this message translates to:
  /// **'The schedule will be shared soon.'**
  String get progScheduleEmpty;

  /// Schedule load failed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the schedule.'**
  String get progScheduleError;

  /// Schedule: who leads a session.
  ///
  /// In en, this message translates to:
  /// **'With {name}'**
  String progScheduleWith(String name);

  /// Schedule: start and end time.
  ///
  /// In en, this message translates to:
  /// **'{start} – {end}'**
  String progScheduleTimeRange(String start, String end);

  /// Payment method (7.17): the page title.
  ///
  /// In en, this message translates to:
  /// **'How would you like to pay?'**
  String get payMethodTitle;

  /// Payment method (7.17): label above the amount to pay.
  ///
  /// In en, this message translates to:
  /// **'Amount due'**
  String get payAmountDue;

  /// Payment method option: mobile money.
  ///
  /// In en, this message translates to:
  /// **'Mobile money'**
  String get payMobileMoney;

  /// The mobile-money networks Paystack takes in Ghana. Brand names: keep them as they are.
  ///
  /// In en, this message translates to:
  /// **'MTN MoMo, Telecel Cash, AirtelTigo Money'**
  String get payMobileMoneyNetworks;

  /// Payment method option: a bank card.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get payCard;

  /// Card brands. Brand names: keep them as they are.
  ///
  /// In en, this message translates to:
  /// **'Visa, Mastercard, Verve'**
  String get payCardBrands;

  /// Payment method: the lock note under the methods.
  ///
  /// In en, this message translates to:
  /// **'Paid securely through Paystack. JCF never sees your card or PIN.'**
  String get paySecuredByPaystack;

  /// Payment method: the button that opens Paystack.
  ///
  /// In en, this message translates to:
  /// **'Continue to secure checkout'**
  String get payContinueToCheckout;

  /// Payment method: the checkout could not be started.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t open the checkout. Check your connection and try again.'**
  String get payStartFailed;

  /// Checkout (7.18): the bar above Paystack's page.
  ///
  /// In en, this message translates to:
  /// **'Secure checkout'**
  String get payCheckoutTitle;

  /// Checkout: the close button (spoken label). Closing never counts as paying.
  ///
  /// In en, this message translates to:
  /// **'Close checkout'**
  String get payCheckoutClose;

  /// Checkout: spoken label of the loading bar.
  ///
  /// In en, this message translates to:
  /// **'Loading the checkout'**
  String get payCheckoutLoading;

  /// A close button (spoken label).
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get payClose;

  /// Processing (7.19): the title while the server confirms.
  ///
  /// In en, this message translates to:
  /// **'Confirming your payment'**
  String get payProcessingTitle;

  /// Processing step 1 for mobile money.
  ///
  /// In en, this message translates to:
  /// **'Approved on your phone'**
  String get payStepApprovedPhone;

  /// Processing step 1 for a card.
  ///
  /// In en, this message translates to:
  /// **'Payment submitted'**
  String get payStepSubmitted;

  /// Processing step 2.
  ///
  /// In en, this message translates to:
  /// **'Checking with Paystack'**
  String get payStepChecking;

  /// Processing step 3 for a programme without rooms.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Reserving your place} other{Reserving your {count} places}}'**
  String payStepReservingPlaces(int count);

  /// Processing step 3 for a programme with accommodation.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Reserving your room} other{Reserving your {count} rooms}}'**
  String payStepReservingRooms(int count);

  /// Processing: spoken state of a finished step.
  ///
  /// In en, this message translates to:
  /// **'{step}, done'**
  String payStepDoneLabel(String step);

  /// Processing: spoken state of the current step.
  ///
  /// In en, this message translates to:
  /// **'{step}, in progress'**
  String payStepActiveLabel(String step);

  /// Processing: spoken state of a step not started.
  ///
  /// In en, this message translates to:
  /// **'{step}, waiting'**
  String payStepWaitingLabel(String step);

  /// Processing: the server (and Paystack webhook) confirms without the app.
  ///
  /// In en, this message translates to:
  /// **'You can close the app. We’ll confirm your payment and let you know.'**
  String get paySafeToClose;

  /// Processing ran out of time without an answer.
  ///
  /// In en, this message translates to:
  /// **'We haven’t confirmed your payment yet'**
  String get payPendingTitle;

  /// Pending payment: reassurance.
  ///
  /// In en, this message translates to:
  /// **'If you completed it on Paystack, nothing is lost. We’ll confirm it automatically and notify you.'**
  String get payPendingBody;

  /// Pending payment: ask the server again.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get payCheckAgain;

  /// Leave the payment screens.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get payDone;

  /// A payment row: what was paid for (registration reference).
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get payReference;

  /// A payment row: the amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get payAmount;

  /// Payment successful (7.20): the title.
  ///
  /// In en, this message translates to:
  /// **'Payment received'**
  String get paySuccessTitle;

  /// Payment successful: the amount, e.g. "GHS 4,110.00".
  ///
  /// In en, this message translates to:
  /// **'We’ve received {amount}. Thank you.'**
  String paySuccessBody(String amount);

  /// Payment successful: the receipt number row.
  ///
  /// In en, this message translates to:
  /// **'Receipt number'**
  String get payReceiptNumber;

  /// Payment successful: Paystack's own reference, masked.
  ///
  /// In en, this message translates to:
  /// **'Paystack ref.'**
  String get payPaystackReference;

  /// Payment successful: open the receipt.
  ///
  /// In en, this message translates to:
  /// **'View receipt'**
  String get payViewReceipt;

  /// Payment failed (7.21): the title.
  ///
  /// In en, this message translates to:
  /// **'Payment didn’t go through'**
  String get payFailedTitle;

  /// Payment failed, card.
  ///
  /// In en, this message translates to:
  /// **'Paystack reports that the card payment was declined.'**
  String get payFailedCard;

  /// Payment failed, mobile money.
  ///
  /// In en, this message translates to:
  /// **'Paystack reports that the mobile money request was declined or timed out.'**
  String get payFailedMobileMoney;

  /// Payment failed, other method.
  ///
  /// In en, this message translates to:
  /// **'Paystack couldn’t complete the payment.'**
  String get payFailedGeneric;

  /// Payment failed: the bank's or network's own words, as Paystack gave them (not translated).
  ///
  /// In en, this message translates to:
  /// **'Paystack says: {message}'**
  String payGatewaySaid(String message);

  /// Payment failed: shown only when the server says nothing was charged.
  ///
  /// In en, this message translates to:
  /// **'No money was taken.'**
  String get payNoMoneyTaken;

  /// Payment failed: neutral note when the server cannot say whether money was taken.
  ///
  /// In en, this message translates to:
  /// **'If money left your account or wallet, it’s normally returned within 24 hours.'**
  String get payMaybeReversed;

  /// Payment failed: retry with the same method.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get payTryAgain;

  /// Payment failed: choose a different method.
  ///
  /// In en, this message translates to:
  /// **'Use another method'**
  String get payUseAnotherMethod;

  /// The checkout was closed before paying.
  ///
  /// In en, this message translates to:
  /// **'Payment not completed'**
  String get payNotCompletedTitle;

  /// Payment not completed: explanation.
  ///
  /// In en, this message translates to:
  /// **'You closed the checkout before the payment finished. Nothing has been confirmed.'**
  String get payNotCompletedBody;

  /// Payment: the hold expired or the registration was cancelled.
  ///
  /// In en, this message translates to:
  /// **'Time to pay has run out'**
  String get payExpiredTitle;

  /// Payment arrived after the places had gone (D-207).
  ///
  /// In en, this message translates to:
  /// **'Payment received, but no place left'**
  String get payPaidIssueTitle;

  /// Confirmation (7.22): the title, with the programme title.
  ///
  /// In en, this message translates to:
  /// **'You’re registered for {program}'**
  String regYoureRegistered(String program);

  /// Confirmation and registration: the programme's practical notes.
  ///
  /// In en, this message translates to:
  /// **'Before you go'**
  String get regBeforeYouGo;

  /// Confirmation: opens the phone's calendar with the programme.
  ///
  /// In en, this message translates to:
  /// **'Add to calendar'**
  String get regAddToCalendar;

  /// Confirmation: the calendar could not be opened.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open your calendar.'**
  String get regCalendarFailed;

  /// Confirmation: open the full registration (7.28).
  ///
  /// In en, this message translates to:
  /// **'Registration details'**
  String get regRegistrationDetails;

  /// Confirmation opened for a registration that is not confirmed.
  ///
  /// In en, this message translates to:
  /// **'This registration isn’t confirmed yet.'**
  String get regNotConfirmedYet;

  /// Calendar legend: centre gathering category (short).
  ///
  /// In en, this message translates to:
  /// **'Centre'**
  String get eventsCategoryCentre;

  /// Calendar legend: online session category (short).
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get eventsCategoryOnline;

  /// Calendar legend: programme category.
  ///
  /// In en, this message translates to:
  /// **'Programme'**
  String get eventsCategoryProgramme;

  /// Calendar legend: special day / observance category.
  ///
  /// In en, this message translates to:
  /// **'Special day'**
  String get eventsCategorySpecialDay;

  /// Event detail badge: a centre gathering.
  ///
  /// In en, this message translates to:
  /// **'Centre gathering'**
  String get eventsCategoryCentreLong;

  /// Event detail badge: an online session.
  ///
  /// In en, this message translates to:
  /// **'Online session'**
  String get eventsCategoryOnlineLong;

  /// Screen reader label for the calendar colour key.
  ///
  /// In en, this message translates to:
  /// **'Colour key'**
  String get eventsLegendLabel;

  /// Calendar day spoken label: number of centre gatherings.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 centre gathering} other{{count} centre gatherings}}'**
  String eventsDayCentre(int count);

  /// Calendar day spoken label: number of online sessions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 online session} other{{count} online sessions}}'**
  String eventsDayOnline(int count);

  /// Calendar day spoken label: number of programmes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 programme} other{{count} programmes}}'**
  String eventsDayProgramme(int count);

  /// Calendar day spoken label: number of special days.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 special day} other{{count} special days}}'**
  String eventsDaySpecial(int count);

  /// Calendar day spoken label when categories are unknown.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 event} other{{count} events}}'**
  String eventsDayCount(int count);

  /// Calendar day spoken label: nothing on that day.
  ///
  /// In en, this message translates to:
  /// **'Nothing on'**
  String get eventsDayNothing;

  /// Events list chip: events at the reader’s own centre.
  ///
  /// In en, this message translates to:
  /// **'My centre'**
  String get eventsChipMyCentre;

  /// Events list chip: programme dates.
  ///
  /// In en, this message translates to:
  /// **'Programmes'**
  String get eventsChipProgrammes;

  /// Events list chip: special days and observances.
  ///
  /// In en, this message translates to:
  /// **'Special days'**
  String get eventsChipSpecialDays;

  /// Empty state when My centre is chosen and the reader has no centre.
  ///
  /// In en, this message translates to:
  /// **'No centre linked yet'**
  String get eventsNoCentreTitle;

  /// Empty state body when the reader has no centre.
  ///
  /// In en, this message translates to:
  /// **'Your account isn’t linked to a centre yet. Your centre can add you; meanwhile, browse all events.'**
  String get eventsNoCentreBody;

  /// Weekly recurrence without a time, e.g. "Every Sunday".
  ///
  /// In en, this message translates to:
  /// **'Every {weekday}'**
  String eventsRecurringWeekly(String weekday);

  /// Weekly recurrence with a time, e.g. "Every Sunday · 8:00 AM".
  ///
  /// In en, this message translates to:
  /// **'Every {weekday} · {time}'**
  String eventsRecurringWeeklyAt(String weekday, String time);

  /// Yearly recurrence, e.g. "Every year on 24 December".
  ///
  /// In en, this message translates to:
  /// **'Every year on {date}'**
  String eventsRecurringYearly(String date);

  /// A recurrence rule with its last date.
  ///
  /// In en, this message translates to:
  /// **'{rule}, until {date}'**
  String eventsRecurringUntil(String rule, String date);

  /// Link to the observances and special days page.
  ///
  /// In en, this message translates to:
  /// **'See all special days'**
  String get eventsSeeSpecialDays;

  /// Screen reader label of the Map button: open directions.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get eventDetailDirections;

  /// Event detail: the Map link beside the venue.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get eventDetailMap;

  /// Event detail venue line for a hybrid event.
  ///
  /// In en, this message translates to:
  /// **'also streamed online'**
  String get eventDetailAlsoOnline;

  /// Event detail button: open the joining link.
  ///
  /// In en, this message translates to:
  /// **'Join online'**
  String get eventDetailJoinOnline;

  /// Event detail online row: the joining link is available.
  ///
  /// In en, this message translates to:
  /// **'Joining link ready'**
  String get eventDetailJoinReady;

  /// Event detail online row: register to get the link.
  ///
  /// In en, this message translates to:
  /// **'Register to get the joining link'**
  String get eventDetailJoinRegister;

  /// Event detail online row: sign in to get the link.
  ///
  /// In en, this message translates to:
  /// **'Sign in to get the joining link'**
  String get eventDetailJoinSignIn;

  /// Event detail online row: the link is not available yet.
  ///
  /// In en, this message translates to:
  /// **'The joining link will appear here before it starts'**
  String get eventDetailJoinLater;

  /// Event detail: role under the centre leader’s name.
  ///
  /// In en, this message translates to:
  /// **'Leader'**
  String get eventDetailLeader;

  /// Event detail link to the centre’s events.
  ///
  /// In en, this message translates to:
  /// **'More events at {centre}'**
  String eventDetailMoreAtCentre(String centre);

  /// Event detail button: set a reminder.
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get eventDetailRemindMe;

  /// Event detail button when reminders are set.
  ///
  /// In en, this message translates to:
  /// **'Reminder on'**
  String get eventDetailReminderOn;

  /// Event detail: the event could not be loaded.
  ///
  /// In en, this message translates to:
  /// **'This event isn’t available'**
  String get eventDetailNotFound;

  /// Button: add the event to the phone’s calendar.
  ///
  /// In en, this message translates to:
  /// **'Add to calendar'**
  String get eventAddToCalendar;

  /// Reminder sheet title.
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get eventReminderTitle;

  /// Reminder lead time: when it starts.
  ///
  /// In en, this message translates to:
  /// **'When it starts'**
  String get eventReminderAtStart;

  /// Reminder lead time: 15 minutes before.
  ///
  /// In en, this message translates to:
  /// **'15 minutes before'**
  String get eventReminder15;

  /// Reminder lead time: 1 hour before.
  ///
  /// In en, this message translates to:
  /// **'1 hour before'**
  String get eventReminder1h;

  /// Reminder lead time: 1 day before.
  ///
  /// In en, this message translates to:
  /// **'1 day before'**
  String get eventReminder1d;

  /// All-day reminder lead time: on the day at a time.
  ///
  /// In en, this message translates to:
  /// **'On the day at {time}'**
  String eventReminderOnTheDay(String time);

  /// All-day reminder lead time: the day before at a time.
  ///
  /// In en, this message translates to:
  /// **'The day before at {time}'**
  String eventReminderDayBefore(String time);

  /// Reminder sheet explanation.
  ///
  /// In en, this message translates to:
  /// **'Sent as a notification to this phone. You can choose more than one.'**
  String get eventReminderNote;

  /// Reminder sheet primary button.
  ///
  /// In en, this message translates to:
  /// **'Save reminders'**
  String get eventReminderSave;

  /// Reminder sheet: remove every reminder for this event.
  ///
  /// In en, this message translates to:
  /// **'Turn off reminders for this event'**
  String get eventReminderTurnOff;

  /// Reminder lead time that has already passed.
  ///
  /// In en, this message translates to:
  /// **'Already passed'**
  String get eventReminderPast;

  /// Snack bar after saving reminders.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Reminder set} other{{count} reminders set}}'**
  String eventReminderSavedSnack(int count);

  /// Snack bar after turning reminders off.
  ///
  /// In en, this message translates to:
  /// **'Reminders turned off'**
  String get eventReminderOffSnack;

  /// Error when every event reminder slot is taken.
  ///
  /// In en, this message translates to:
  /// **'This phone holds the most event reminders it can. Turn some off first.'**
  String get eventReminderFull;

  /// Reminders saved but notifications are off.
  ///
  /// In en, this message translates to:
  /// **'Reminders are saved, but notifications are off for JCF.'**
  String get eventReminderNeedsPermission;

  /// Snack bar action: open the system settings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get eventReminderOpenSettings;

  /// Android notification channel name for event reminders.
  ///
  /// In en, this message translates to:
  /// **'Event reminders'**
  String get eventReminderChannel;

  /// Event reminder notification body at the start.
  ///
  /// In en, this message translates to:
  /// **'Starting now'**
  String get eventReminderBodyNow;

  /// Event reminder notification body 15 minutes before.
  ///
  /// In en, this message translates to:
  /// **'Starts in 15 minutes'**
  String get eventReminderBody15;

  /// Event reminder notification body 1 hour before.
  ///
  /// In en, this message translates to:
  /// **'Starts in 1 hour'**
  String get eventReminderBody1h;

  /// Event reminder notification body the day before.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow at {time}'**
  String eventReminderBodyTomorrowAt(String time);

  /// Special day reminder body on the day.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get eventReminderBodyToday;

  /// Special day reminder body the day before.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get eventReminderBodyTomorrow;

  /// Add to calendar sheet title.
  ///
  /// In en, this message translates to:
  /// **'Add to your calendar'**
  String get eventCalendarTitle;

  /// Add to calendar sheet: alert row label.
  ///
  /// In en, this message translates to:
  /// **'Alert'**
  String get eventCalendarAlert;

  /// Add to calendar alert option: none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get eventCalendarAlertNone;

  /// Add to calendar sheet explanation.
  ///
  /// In en, this message translates to:
  /// **'Your phone asks for calendar access the first time. Directions and the event link are added to the notes.'**
  String get eventCalendarNote;

  /// Calendar entry notes: the directions link.
  ///
  /// In en, this message translates to:
  /// **'Directions: {url}'**
  String eventCalendarNotesDirections(String url);

  /// Calendar entry notes: the joining link.
  ///
  /// In en, this message translates to:
  /// **'Join online: {url}'**
  String eventCalendarNotesJoin(String url);

  /// Centre events header: the centre leader.
  ///
  /// In en, this message translates to:
  /// **'Leader: {name}'**
  String centreEventsLeader(String name);

  /// Centre events section: weekly gatherings.
  ///
  /// In en, this message translates to:
  /// **'Every week'**
  String get centreEventsEveryWeek;

  /// Centre events section: one-off events.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get centreEventsComingUp;

  /// Centre events row: open to everyone.
  ///
  /// In en, this message translates to:
  /// **'Open to everyone'**
  String get centreEventsOpenToAll;

  /// Centre events empty state title.
  ///
  /// In en, this message translates to:
  /// **'No events at this centre yet'**
  String get centreEventsEmpty;

  /// Centre events empty state body.
  ///
  /// In en, this message translates to:
  /// **'When the centre schedules something, it appears here.'**
  String get centreEventsEmptyBody;

  /// Observances and special days page title.
  ///
  /// In en, this message translates to:
  /// **'Special days'**
  String get specialDaysTitle;

  /// Special days hero eyebrow: how far away the next one is.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Next · today} =1{Next · tomorrow} other{Next · in {days} days}}'**
  String specialDaysNextIn(int days);

  /// Special days page footer note.
  ///
  /// In en, this message translates to:
  /// **'Special days are set by the foundation and appear in everyone’s calendar.'**
  String get specialDaysFooter;

  /// Special days empty state title.
  ///
  /// In en, this message translates to:
  /// **'No special days coming up'**
  String get specialDaysEmpty;

  /// Special days empty state body.
  ///
  /// In en, this message translates to:
  /// **'The foundation adds observances here as the year goes on.'**
  String get specialDaysEmptyBody;

  /// Snack bar after setting a special day reminder.
  ///
  /// In en, this message translates to:
  /// **'We’ll remind you on the day.'**
  String get specialDaysReminderOnSnack;

  /// More screen tile: the Live hub
  ///
  /// In en, this message translates to:
  /// **'Live & replays'**
  String get liveQuickAction;

  /// Live hub title (9.1)
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get liveHubTitle;

  /// Live hub section: upcoming streams
  ///
  /// In en, this message translates to:
  /// **'Up next'**
  String get liveUpNext;

  /// Live hub section: replays
  ///
  /// In en, this message translates to:
  /// **'Recent replays'**
  String get liveRecentReplays;

  /// Link to the replay library
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get liveLibraryLink;

  /// Live hero: how long the stream has run
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{started just now} =1{started 1 min ago} other{started {count} min ago}}'**
  String liveStartedAgo(int count);

  /// Live hub when nothing is on air
  ///
  /// In en, this message translates to:
  /// **'Nothing is live right now'**
  String get liveNothingOnNow;

  /// Live hub when nothing is on air
  ///
  /// In en, this message translates to:
  /// **'Upcoming streams are below. Turn on a reminder so you don’t miss one.'**
  String get liveNothingOnBody;

  /// No upcoming streams
  ///
  /// In en, this message translates to:
  /// **'No streams scheduled yet.'**
  String get liveNoUpcoming;

  /// No replays
  ///
  /// In en, this message translates to:
  /// **'Replays appear here after a stream.'**
  String get liveNoReplays;

  /// Live screens failed to load
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load this. Check your connection and try again.'**
  String get liveLoadError;

  /// Upcoming streams title (9.5)
  ///
  /// In en, this message translates to:
  /// **'Upcoming streams'**
  String get liveUpcomingTitle;

  /// Filter chip: everything
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get liveFilterAll;

  /// Date tile: today
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get liveToday;

  /// Day header: today plus the date
  ///
  /// In en, this message translates to:
  /// **'Today · {date}'**
  String liveDayToday(String date);

  /// Day header: tomorrow plus the date
  ///
  /// In en, this message translates to:
  /// **'Tomorrow · {date}'**
  String liveDayTomorrow(String date);

  /// Access badge: public stream
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get liveAccessEveryone;

  /// Access badge: members and students
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get liveAccessMembers;

  /// Access badge: students only
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get liveAccessStudents;

  /// A length in minutes
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 min} other{{count} min}}'**
  String liveMinutes(int count);

  /// A length in hours and minutes
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String liveHoursMinutes(int hours, int minutes);

  /// Stream reminder confirmation title (9.6)
  ///
  /// In en, this message translates to:
  /// **'We’ll remind you'**
  String get liveReminderTitle;

  /// Stream reminder confirmation
  ///
  /// In en, this message translates to:
  /// **'{title} starts {when}. You’ll get a notification at {times}.'**
  String liveReminderBody(String title, String when, String times);

  /// Stream reminder when every lead time has passed
  ///
  /// In en, this message translates to:
  /// **'{title} starts {when}.'**
  String liveReminderStarts(String title, String when);

  /// When a stream starts: today
  ///
  /// In en, this message translates to:
  /// **'today at {time}'**
  String liveReminderWhenToday(String time);

  /// When a stream starts: tomorrow
  ///
  /// In en, this message translates to:
  /// **'tomorrow at {time}'**
  String liveReminderWhenTomorrow(String time);

  /// When a stream starts: another day
  ///
  /// In en, this message translates to:
  /// **'on {date} at {time}'**
  String liveReminderWhenOn(String date, String time);

  /// Reminder lead chip
  ///
  /// In en, this message translates to:
  /// **'At start'**
  String get liveReminderAtStart;

  /// Reminder lead chip
  ///
  /// In en, this message translates to:
  /// **'15 min before'**
  String get liveReminder15;

  /// Reminder lead chip
  ///
  /// In en, this message translates to:
  /// **'1 hour before'**
  String get liveReminder1h;

  /// Reminder sheet: calendar offer
  ///
  /// In en, this message translates to:
  /// **'Also add to my calendar'**
  String get liveReminderAddToCalendar;

  /// Reminder sheet: remove the reminder
  ///
  /// In en, this message translates to:
  /// **'Turn off this reminder'**
  String get liveReminderTurnOff;

  /// Badge on the pinned host message
  ///
  /// In en, this message translates to:
  /// **'Host'**
  String get liveChatHost;

  /// Chat slow mode announcement
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Slow mode is on: one message every second.} other{Slow mode is on: one message every {count} seconds.}}'**
  String liveChatSlowModeBanner(int count);

  /// Send button label while slow mode waits
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Send in 1 second} other{Send in {count} seconds}}'**
  String liveChatSendIn(int count);

  /// Chat message menu: copy
  ///
  /// In en, this message translates to:
  /// **'Copy text'**
  String get liveChatCopy;

  /// Snack after copying a message
  ///
  /// In en, this message translates to:
  /// **'Message copied'**
  String get liveChatCopied;

  /// Chat message menu: block a person
  ///
  /// In en, this message translates to:
  /// **'Hide messages from {name}'**
  String liveChatHideFrom(String name);

  /// Give sheet name for screen readers
  ///
  /// In en, this message translates to:
  /// **'Give during the session'**
  String get liveGiveSheetLabel;

  /// Give sheet: which stream
  ///
  /// In en, this message translates to:
  /// **'Giving during {title}'**
  String liveGiveDuring(String title);

  /// Give sheet when the stream has no cause
  ///
  /// In en, this message translates to:
  /// **'Support JCF’s work'**
  String get liveGiveGeneral;

  /// Cause progress
  ///
  /// In en, this message translates to:
  /// **'{raised} of {goal} raised'**
  String liveGiveRaised(String raised, String goal);

  /// Gifts during the stream
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 gift during this session} other{{count} gifts during this session}}'**
  String liveGiveSessionGifts(int count);

  /// Give sheet: own amount
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get liveGiveOther;

  /// Own amount field label
  ///
  /// In en, this message translates to:
  /// **'Amount in {currency}'**
  String liveGiveOtherLabel(String currency);

  /// Own amount out of range
  ///
  /// In en, this message translates to:
  /// **'Enter an amount from {min} to {max}.'**
  String liveGiveAmountError(String min, String max);

  /// Guest receipt email field
  ///
  /// In en, this message translates to:
  /// **'Email for your receipt'**
  String get liveGiveEmail;

  /// Invalid receipt email
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email.'**
  String get liveGiveEmailError;

  /// Give sheet switch
  ///
  /// In en, this message translates to:
  /// **'Give anonymously'**
  String get liveGiveAnonymous;

  /// Give button with no valid amount
  ///
  /// In en, this message translates to:
  /// **'Choose an amount'**
  String get liveGiveChooseAmount;

  /// Give button
  ///
  /// In en, this message translates to:
  /// **'Give {amount}'**
  String liveGiveButton(String amount);

  /// Give sheet footnote
  ///
  /// In en, this message translates to:
  /// **'Paid securely with Paystack. The stream keeps playing.'**
  String get liveGiveSecure;

  /// Checkout processing: last step
  ///
  /// In en, this message translates to:
  /// **'Recording your gift'**
  String get liveGiveStepRecording;

  /// Giving closed before payment
  ///
  /// In en, this message translates to:
  /// **'Giving has closed for this stream. Nothing was charged.'**
  String get liveGiveClosed;

  /// Checkout success: back to the player
  ///
  /// In en, this message translates to:
  /// **'Back to the stream'**
  String get liveGiveBackToStream;

  /// Stream ended: give to the cause
  ///
  /// In en, this message translates to:
  /// **'Give to {cause}'**
  String liveGiveTo(String cause);

  /// Stage badge when the stream ended
  ///
  /// In en, this message translates to:
  /// **'Session ended'**
  String get liveSessionEnded;

  /// Stage message when the stream ended
  ///
  /// In en, this message translates to:
  /// **'Thank you for joining'**
  String get liveThanksForJoining;

  /// Ended stat label
  ///
  /// In en, this message translates to:
  /// **'You watched'**
  String get liveStatWatched;

  /// Ended stat label
  ///
  /// In en, this message translates to:
  /// **'Joined live'**
  String get liveStatJoined;

  /// Ended stat label
  ///
  /// In en, this message translates to:
  /// **'Given'**
  String get liveStatGiven;

  /// Replay processing card
  ///
  /// In en, this message translates to:
  /// **'Replay is being prepared'**
  String get liveReplayPreparing;

  /// Replay processing card
  ///
  /// In en, this message translates to:
  /// **'Usually ready within an hour'**
  String get liveReplayPreparingBody;

  /// Refresh the stream state
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get liveCheckAgain;

  /// Ended without a replay
  ///
  /// In en, this message translates to:
  /// **'No replay yet'**
  String get liveNoReplayYet;

  /// Ended without a replay
  ///
  /// In en, this message translates to:
  /// **'If a replay is published, it appears in the replay library.'**
  String get liveNoReplayYetBody;

  /// Link to the replay library
  ///
  /// In en, this message translates to:
  /// **'Replay library'**
  String get liveReplayLibrary;

  /// Ended: next stream heading
  ///
  /// In en, this message translates to:
  /// **'Next live'**
  String get liveNextLive;

  /// Waiting room
  ///
  /// In en, this message translates to:
  /// **'The stream opens here by itself — no need to refresh.'**
  String get liveOpensBySelf;

  /// Waiting room heading
  ///
  /// In en, this message translates to:
  /// **'While you wait'**
  String get liveWhileYouWait;

  /// Waiting room tip
  ///
  /// In en, this message translates to:
  /// **'Headphones help you hear clearly'**
  String get liveTipHeadphones;

  /// Waiting room tip
  ///
  /// In en, this message translates to:
  /// **'Find a quiet place to sit'**
  String get liveTipQuiet;

  /// Waiting room tip
  ///
  /// In en, this message translates to:
  /// **'Chat is already open — say hello'**
  String get liveTipChat;

  /// Waiting room: open the chat tab
  ///
  /// In en, this message translates to:
  /// **'Open chat'**
  String get liveOpenChat;

  /// Replay library title (9.10)
  ///
  /// In en, this message translates to:
  /// **'Replays'**
  String get liveReplaysTitle;

  /// Load the next page
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get liveLoadMore;

  /// Screen reader: replay not open to this reader
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get liveLocked;

  /// Replay watched to the end
  ///
  /// In en, this message translates to:
  /// **'Watched'**
  String get liveWatched;

  /// Replay detail play button
  ///
  /// In en, this message translates to:
  /// **'Resume replay'**
  String get liveResumeReplay;

  /// Replay detail play button
  ///
  /// In en, this message translates to:
  /// **'Play replay'**
  String get livePlayReplay;

  /// Where the reader stopped
  ///
  /// In en, this message translates to:
  /// **'You stopped at {time}'**
  String liveStoppedAt(String time);

  /// Replay not available
  ///
  /// In en, this message translates to:
  /// **'This replay isn’t ready yet.'**
  String get liveReplayNotReady;

  /// Open the live player
  ///
  /// In en, this message translates to:
  /// **'Open the stream'**
  String get liveOpenStream;

  /// Replay detail section
  ///
  /// In en, this message translates to:
  /// **'About this session'**
  String get liveAboutSession;

  /// Replay player switch
  ///
  /// In en, this message translates to:
  /// **'Show chat as it happened'**
  String get liveChatReplayToggle;

  /// Replay player tab
  ///
  /// In en, this message translates to:
  /// **'Chat replay'**
  String get liveTabChatReplay;

  /// Replay player tab
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get liveTabNotes;

  /// Replay without chapters
  ///
  /// In en, this message translates to:
  /// **'This replay has no chapters.'**
  String get liveNoChapters;

  /// Replay without notes
  ///
  /// In en, this message translates to:
  /// **'No notes for this session.'**
  String get liveNoNotes;

  /// Replay player footer
  ///
  /// In en, this message translates to:
  /// **'Previous chapter'**
  String get livePrevChapter;

  /// Replay player footer
  ///
  /// In en, this message translates to:
  /// **'Next chapter'**
  String get liveNextChapter;

  /// Chat replay switched off
  ///
  /// In en, this message translates to:
  /// **'Chat replay is off.'**
  String get liveChatReplayOff;

  /// Chat replay before any message
  ///
  /// In en, this message translates to:
  /// **'Messages from the live chat appear here as the replay reaches them.'**
  String get liveChatReplayEmpty;

  /// Restricted stream: students only
  ///
  /// In en, this message translates to:
  /// **'It’s part of the student path, so it’s open to enrolled students only. Its replay will be too.'**
  String get liveRestrictedStudentsBody;

  /// Restricted stream: members
  ///
  /// In en, this message translates to:
  /// **'It’s open to JCF members and students. Its replay will be too.'**
  String get liveRestrictedMembersBody;

  /// Restricted stream: guest
  ///
  /// In en, this message translates to:
  /// **'Already a member or student? Sign in and it opens for you.'**
  String get liveRestrictedSignInNote;

  /// Restricted stream: another stream
  ///
  /// In en, this message translates to:
  /// **'Open to you right now'**
  String get liveRestrictedOpenNow;

  /// Restricted stream: another stream
  ///
  /// In en, this message translates to:
  /// **'{title} is live and open to you.'**
  String liveRestrictedOpenNowBody(String title);

  /// Restricted stream: watch the other one
  ///
  /// In en, this message translates to:
  /// **'Watch {title}'**
  String liveRestrictedWatch(String title);

  /// Restricted stream: student path
  ///
  /// In en, this message translates to:
  /// **'About the student path'**
  String get liveRestrictedAboutPath;

  /// Back to the Live hub
  ///
  /// In en, this message translates to:
  /// **'Back to Live'**
  String get liveBackToLive;

  /// Online sessions list title (10.1) and entry points
  ///
  /// In en, this message translates to:
  /// **'Online sessions'**
  String get qaSessionsTitle;

  /// Live hub row under Online sessions
  ///
  /// In en, this message translates to:
  /// **'Q&As, members’ meetings and study circles'**
  String get qaSessionsHubSubtitle;

  /// Event detail button opening the online session page
  ///
  /// In en, this message translates to:
  /// **'Questions, RSVP and attendance'**
  String get qaOpenSessionPage;

  /// Sessions list segment
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get qaUpcoming;

  /// Sessions list segment
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get qaPast;

  /// Sessions filter chip
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get qaFilterAll;

  /// Sessions filter chip: Q&A sessions
  ///
  /// In en, this message translates to:
  /// **'Q&A'**
  String get qaFilterQa;

  /// Sessions filter chip
  ///
  /// In en, this message translates to:
  /// **'Meetings'**
  String get qaFilterMeetings;

  /// Sessions filter chip
  ///
  /// In en, this message translates to:
  /// **'Study circles'**
  String get qaFilterStudyCircles;

  /// Session type badge
  ///
  /// In en, this message translates to:
  /// **'Online Q&A'**
  String get qaTypeQa;

  /// Session type badge
  ///
  /// In en, this message translates to:
  /// **'Meeting'**
  String get qaTypeMeeting;

  /// Session type badge
  ///
  /// In en, this message translates to:
  /// **'Study circle'**
  String get qaTypeStudyCircle;

  /// Audience badge: public
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get qaAudienceEveryone;

  /// Audience badge: members
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get qaAudienceMembers;

  /// Audience badge: students
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get qaAudienceStudents;

  /// Badge on a cancelled session
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get qaCancelled;

  /// Load error on Q&A screens
  ///
  /// In en, this message translates to:
  /// **'We couldn’t load this. Check your connection and try again.'**
  String get qaLoadError;

  /// Empty upcoming sessions
  ///
  /// In en, this message translates to:
  /// **'No online sessions coming up'**
  String get qaNoUpcoming;

  /// Empty past sessions
  ///
  /// In en, this message translates to:
  /// **'No past sessions yet'**
  String get qaNoPast;

  /// Hero eyebrow on the sessions list
  ///
  /// In en, this message translates to:
  /// **'Questions open now'**
  String get qaQuestionsOpenNow;

  /// Hero meta: where a JCF Live session happens
  ///
  /// In en, this message translates to:
  /// **'in the app'**
  String get qaInTheApp;

  /// Hero meta: questions asked
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 question so far} other{{count} questions so far}}'**
  String qaQuestionsSoFar(int count);

  /// Button opening the ask screen
  ///
  /// In en, this message translates to:
  /// **'Ask a question'**
  String get qaAskAQuestion;

  /// RSVP badge: going
  ///
  /// In en, this message translates to:
  /// **'Going'**
  String get qaRsvpGoingBadge;

  /// RSVP badge: maybe
  ///
  /// In en, this message translates to:
  /// **'Maybe'**
  String get qaRsvpMaybeBadge;

  /// RSVP badge: not going
  ///
  /// In en, this message translates to:
  /// **'Can’t make it'**
  String get qaRsvpNotGoingBadge;

  /// Session length in minutes
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 min} other{{count} min}}'**
  String qaMinutes(int count);

  /// Session length in hours
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hr} other{{count} hr}}'**
  String qaHours(int count);

  /// Session detail fallback title
  ///
  /// In en, this message translates to:
  /// **'Session'**
  String get qaSessionTitle;

  /// Session not found
  ///
  /// In en, this message translates to:
  /// **'This session isn’t available'**
  String get qaSessionNotFound;

  /// Where an in-app session happens
  ///
  /// In en, this message translates to:
  /// **'JCF Live, inside the app · no extra app needed'**
  String get qaWhereInApp;

  /// Where an outside meeting happens
  ///
  /// In en, this message translates to:
  /// **'On {platform}, outside the app'**
  String qaWhereOutside(String platform);

  /// Where an outside meeting happens, platform unknown
  ///
  /// In en, this message translates to:
  /// **'Online, outside the app'**
  String get qaWhereOutsideGeneric;

  /// Session host
  ///
  /// In en, this message translates to:
  /// **'Hosted by {name}'**
  String qaHostedBy(String name);

  /// Session host with role
  ///
  /// In en, this message translates to:
  /// **'Hosted by {name} · {role}'**
  String qaHostedByRole(String name, String role);

  /// Detail footer button inside the join window
  ///
  /// In en, this message translates to:
  /// **'Join now'**
  String get qaJoinNow;

  /// Detail footer RSVP button
  ///
  /// In en, this message translates to:
  /// **'I’ll attend'**
  String get qaIllAttend;

  /// Guest tapped RSVP or ask
  ///
  /// In en, this message translates to:
  /// **'Sign in to RSVP and ask questions'**
  String get qaSignInToTakePart;

  /// Add to calendar failed
  ///
  /// In en, this message translates to:
  /// **'Your calendar couldn’t be opened'**
  String get qaCalendarFailed;

  /// Detail row to the recording
  ///
  /// In en, this message translates to:
  /// **'Watch the recording'**
  String get qaWatchRecording;

  /// Detail note inside the join window
  ///
  /// In en, this message translates to:
  /// **'Joining is open now.'**
  String get qaJoinOpenNow;

  /// When the join window opens
  ///
  /// In en, this message translates to:
  /// **'Joining opens at {time}, 15 minutes before the start.'**
  String qaJoinOpensAt(String time);

  /// Reminders row and screen title (10.14)
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get qaRemindersTitle;

  /// Reminders row subtitle
  ///
  /// In en, this message translates to:
  /// **'On for this session'**
  String get qaRemindersOn;

  /// Reminders row subtitle
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get qaRemindersOff;

  /// Add to calendar row
  ///
  /// In en, this message translates to:
  /// **'Add to my calendar'**
  String get qaAddToCalendar;

  /// Questions card title
  ///
  /// In en, this message translates to:
  /// **'Questions are open'**
  String get qaQuestionsAreOpen;

  /// Questions card title when closed
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get qaQuestionsClosed;

  /// How many questions were asked
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 asked} other{{count} asked}}'**
  String qaAskedCount(int count);

  /// Most upvoted question
  ///
  /// In en, this message translates to:
  /// **'Most upvoted: “{question}”'**
  String qaMostUpvoted(String question);

  /// Link to the queue
  ///
  /// In en, this message translates to:
  /// **'See questions and upvote'**
  String get qaSeeQuestions;

  /// Attendance question (10.12)
  ///
  /// In en, this message translates to:
  /// **'Did you attend?'**
  String get qaDidYouAttend;

  /// Attendance prompt body
  ///
  /// In en, this message translates to:
  /// **'Let us know so it counts toward your participation.'**
  String get qaDidYouAttendBody;

  /// Attendance prompt button
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get qaConfirmAttendance;

  /// RSVP sheet title (10.3)
  ///
  /// In en, this message translates to:
  /// **'Will you attend?'**
  String get qaRsvpTitle;

  /// RSVP option
  ///
  /// In en, this message translates to:
  /// **'Yes, I’ll be there'**
  String get qaRsvpYes;

  /// RSVP option
  ///
  /// In en, this message translates to:
  /// **'Maybe'**
  String get qaRsvpMaybe;

  /// RSVP option
  ///
  /// In en, this message translates to:
  /// **'I can’t make it'**
  String get qaRsvpNo;

  /// RSVP sheet reminder switch
  ///
  /// In en, this message translates to:
  /// **'Remind me 15 minutes before'**
  String get qaRsvpRemind;

  /// RSVP sheet calendar switch
  ///
  /// In en, this message translates to:
  /// **'Add to my calendar'**
  String get qaRsvpCalendar;

  /// RSVP sheet note
  ///
  /// In en, this message translates to:
  /// **'This helps the hosts plan. No seat is held, and you can change your answer at any time.'**
  String get qaRsvpNote;

  /// Save button
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get qaSave;

  /// RSVP saved snackbar
  ///
  /// In en, this message translates to:
  /// **'Your answer is saved'**
  String get qaRsvpSaved;

  /// Ask screen title (10.4)
  ///
  /// In en, this message translates to:
  /// **'Ask a question'**
  String get qaAskTitle;

  /// Ask screen title when editing
  ///
  /// In en, this message translates to:
  /// **'Edit your question'**
  String get qaEditTitle;

  /// Close button tooltip
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get qaClose;

  /// Guest on the ask screen
  ///
  /// In en, this message translates to:
  /// **'Sign in to ask a question'**
  String get qaSignInToAsk;

  /// Question field label
  ///
  /// In en, this message translates to:
  /// **'Your question'**
  String get qaYourQuestion;

  /// Question field hint
  ///
  /// In en, this message translates to:
  /// **'What would you like to ask?'**
  String get qaYourQuestionHint;

  /// Characters used of the limit
  ///
  /// In en, this message translates to:
  /// **'{count} / {max}'**
  String qaCharacterCount(int count, int max);

  /// Topic chips label
  ///
  /// In en, this message translates to:
  /// **'Topic'**
  String get qaTopic;

  /// Question topic
  ///
  /// In en, this message translates to:
  /// **'Meditation'**
  String get qaTopicMeditation;

  /// Question topic
  ///
  /// In en, this message translates to:
  /// **'Daily life'**
  String get qaTopicDailyLife;

  /// Question topic
  ///
  /// In en, this message translates to:
  /// **'The path'**
  String get qaTopicPath;

  /// Question topic
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get qaTopicOther;

  /// Anonymous switch (D-20)
  ///
  /// In en, this message translates to:
  /// **'Ask anonymously'**
  String get qaAskAnonymously;

  /// Anonymous switch explanation (D-20)
  ///
  /// In en, this message translates to:
  /// **'Other people won’t see your name. The hosts can.'**
  String get qaAskAnonymouslyBody;

  /// Ask screen footnote
  ///
  /// In en, this message translates to:
  /// **'The team reviews questions before they appear. Very similar questions may be merged so that more people get an answer.'**
  String get qaReviewNote;

  /// Send button
  ///
  /// In en, this message translates to:
  /// **'Send question'**
  String get qaSendQuestion;

  /// Save edited question
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get qaSaveChanges;

  /// Empty question error
  ///
  /// In en, this message translates to:
  /// **'Write your question first'**
  String get qaQuestionEmpty;

  /// Question sent snackbar
  ///
  /// In en, this message translates to:
  /// **'Question sent. The team will review it soon.'**
  String get qaQuestionSent;

  /// Question edited snackbar
  ///
  /// In en, this message translates to:
  /// **'Your question is updated'**
  String get qaQuestionUpdated;

  /// Question refused by the server
  ///
  /// In en, this message translates to:
  /// **'This question couldn’t be sent. It may be too long, or you already asked it.'**
  String get qaQuestionRejected;

  /// Too many questions waiting
  ///
  /// In en, this message translates to:
  /// **'Please wait until your other questions have been reviewed.'**
  String get qaQuestionTooMany;

  /// Questions queue title (10.5)
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get qaQuestionsTitle;

  /// Live player Questions tab (10.9)
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get qaQuestionsTab;

  /// Queue sort
  ///
  /// In en, this message translates to:
  /// **'Top'**
  String get qaSortTop;

  /// Queue sort
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get qaSortNew;

  /// Queue sort with count
  ///
  /// In en, this message translates to:
  /// **'Answered ({count})'**
  String qaSortAnswered(int count);

  /// Floating ask button
  ///
  /// In en, this message translates to:
  /// **'Ask'**
  String get qaAsk;

  /// Empty queue
  ///
  /// In en, this message translates to:
  /// **'No questions yet'**
  String get qaNoQuestions;

  /// Empty queue body
  ///
  /// In en, this message translates to:
  /// **'Be the first to ask.'**
  String get qaNoQuestionsBody;

  /// Empty answered tab
  ///
  /// In en, this message translates to:
  /// **'No questions answered yet'**
  String get qaNoAnswered;

  /// Answering-now badge
  ///
  /// In en, this message translates to:
  /// **'Answering now'**
  String get qaAnsweringNow;

  /// Badge on the reader’s own question
  ///
  /// In en, this message translates to:
  /// **'Yours'**
  String get qaYours;

  /// Asker when it is the reader
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get qaAskerYou;

  /// Asker who chose anonymity (D-20)
  ///
  /// In en, this message translates to:
  /// **'Anonymous'**
  String get qaAskerAnonymous;

  /// Upvote button accessibility label
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Upvote, 1 upvote} other{Upvote, {count} upvotes}}'**
  String qaUpvote(int count);

  /// Upvote button accessibility label when upvoted
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Remove upvote, 1 upvote} other{Remove upvote, {count} upvotes}}'**
  String qaRemoveUpvote(int count);

  /// Upvote count
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 upvote} other{{count} upvotes}}'**
  String qaUpvoteCount(int count);

  /// Guest tapped upvote
  ///
  /// In en, this message translates to:
  /// **'Sign in to upvote questions'**
  String get qaSignInToVote;

  /// Upvote failed
  ///
  /// In en, this message translates to:
  /// **'Your upvote couldn’t be saved. Please try again.'**
  String get qaVoteFailed;

  /// Question status
  ///
  /// In en, this message translates to:
  /// **'In review'**
  String get qaStatusInReview;

  /// Question status
  ///
  /// In en, this message translates to:
  /// **'In the queue'**
  String get qaStatusInQueue;

  /// Question status with queue position
  ///
  /// In en, this message translates to:
  /// **'In the queue · #{position}'**
  String qaStatusInQueuePosition(int position);

  /// Question status
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get qaStatusAnswered;

  /// Hidden reason badge
  ///
  /// In en, this message translates to:
  /// **'Merged'**
  String get qaHiddenMerged;

  /// Hidden reason badge
  ///
  /// In en, this message translates to:
  /// **'Not reached'**
  String get qaHiddenNotReached;

  /// Hidden reason badge
  ///
  /// In en, this message translates to:
  /// **'Not for this session'**
  String get qaHiddenOffTopic;

  /// Hidden reason badge
  ///
  /// In en, this message translates to:
  /// **'Not shown'**
  String get qaHiddenOther;

  /// Why a merged question is not shown
  ///
  /// In en, this message translates to:
  /// **'A very similar question was asked, so yours was merged with it.'**
  String get qaHiddenMergedBody;

  /// Why a not-reached question is not shown
  ///
  /// In en, this message translates to:
  /// **'There wasn’t time to reach it in this session.'**
  String get qaHiddenNotReachedBody;

  /// Why an off-topic question is not shown
  ///
  /// In en, this message translates to:
  /// **'It’s better suited to another session or to a consultation.'**
  String get qaHiddenOffTopicBody;

  /// Why a hidden question is not shown
  ///
  /// In en, this message translates to:
  /// **'The team decided not to show it.'**
  String get qaHiddenOtherBody;

  /// Question detail title (10.6)
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get qaQuestionTitle;

  /// Question not found
  ///
  /// In en, this message translates to:
  /// **'This question isn’t available'**
  String get qaQuestionNotFound;

  /// When a question was asked
  ///
  /// In en, this message translates to:
  /// **'asked {date}'**
  String qaAskedOn(String date);

  /// Where the answer is in the recording
  ///
  /// In en, this message translates to:
  /// **'Answered at {time}'**
  String qaAnsweredAt(String time);

  /// Answer card subtitle
  ///
  /// In en, this message translates to:
  /// **'In the recording'**
  String get qaInTheRecording;

  /// Button to the answer in the recording
  ///
  /// In en, this message translates to:
  /// **'Watch the answer'**
  String get qaWatchTheAnswer;

  /// Written answer heading
  ///
  /// In en, this message translates to:
  /// **'Written answer'**
  String get qaWrittenAnswer;

  /// Question timeline heading
  ///
  /// In en, this message translates to:
  /// **'Where it went'**
  String get qaWhereItWent;

  /// Question timeline step
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get qaStepSent;

  /// Question timeline step
  ///
  /// In en, this message translates to:
  /// **'Approved by the team'**
  String get qaStepApproved;

  /// Question timeline step
  ///
  /// In en, this message translates to:
  /// **'Answered live'**
  String get qaStepAnswered;

  /// My questions title (10.8)
  ///
  /// In en, this message translates to:
  /// **'My questions'**
  String get qaMyQuestionsTitle;

  /// Upvoted questions title (10.7)
  ///
  /// In en, this message translates to:
  /// **'Questions I upvoted'**
  String get qaUpvotedTitle;

  /// Guest on my/upvoted questions
  ///
  /// In en, this message translates to:
  /// **'Sign in to see your questions'**
  String get qaSignInToSeeQuestions;

  /// My questions tab with count
  ///
  /// In en, this message translates to:
  /// **'Waiting ({count})'**
  String qaTabWaiting(int count);

  /// My questions tab
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get qaTabAnswered;

  /// My questions tab
  ///
  /// In en, this message translates to:
  /// **'Not shown'**
  String get qaTabNotShown;

  /// My questions empty tab
  ///
  /// In en, this message translates to:
  /// **'Nothing here'**
  String get qaMyQuestionsEmpty;

  /// My questions empty body
  ///
  /// In en, this message translates to:
  /// **'Questions you send to a session appear here.'**
  String get qaMyQuestionsEmptyBody;

  /// When a question was sent; when is a relative time
  ///
  /// In en, this message translates to:
  /// **'Sent {when}'**
  String qaSentAgo(String when);

  /// Edit question
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get qaEdit;

  /// Withdraw question
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get qaWithdraw;

  /// Withdraw dialog title
  ///
  /// In en, this message translates to:
  /// **'Withdraw this question?'**
  String get qaWithdrawTitle;

  /// Withdraw dialog body
  ///
  /// In en, this message translates to:
  /// **'It will be removed before the team reviews it.'**
  String get qaWithdrawBody;

  /// Withdraw dialog cancel
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get qaKeepIt;

  /// Withdrawn snackbar
  ///
  /// In en, this message translates to:
  /// **'Question withdrawn'**
  String get qaWithdrawn;

  /// Link to the merged question’s answer
  ///
  /// In en, this message translates to:
  /// **'Watch that answer'**
  String get qaWatchThatAnswer;

  /// Upvoted empty
  ///
  /// In en, this message translates to:
  /// **'You haven’t upvoted any questions yet'**
  String get qaUpvotedEmpty;

  /// Watch an answer at a time
  ///
  /// In en, this message translates to:
  /// **'Watch · {time}'**
  String qaWatchAt(String time);

  /// Upvoted footnote
  ///
  /// In en, this message translates to:
  /// **'You can upvote each question once. Tap the arrow again to take your upvote back.'**
  String get qaUpvoteOnceNote;

  /// Live Questions tab when disabled
  ///
  /// In en, this message translates to:
  /// **'Questions aren’t open for this session'**
  String get qaLiveQuestionsOff;

  /// Live Questions tab disabled body
  ///
  /// In en, this message translates to:
  /// **'You can still join the conversation in Chat.'**
  String get qaLiveQuestionsOffBody;

  /// Live Questions: host answering now
  ///
  /// In en, this message translates to:
  /// **'{name} is answering'**
  String qaHostIsAnswering(String name);

  /// Live Questions heading
  ///
  /// In en, this message translates to:
  /// **'Up next'**
  String get qaUpNext;

  /// Live question input hint
  ///
  /// In en, this message translates to:
  /// **'Ask a question…'**
  String get qaAskHint;

  /// Live question input hint with host
  ///
  /// In en, this message translates to:
  /// **'Ask {name} a question…'**
  String qaAskHostHint(String name);

  /// Join screen fallback title (10.10)
  ///
  /// In en, this message translates to:
  /// **'Join the meeting'**
  String get qaJoinTitle;

  /// Platform name when unknown
  ///
  /// In en, this message translates to:
  /// **'the meeting'**
  String get qaTheMeeting;

  /// Session ended
  ///
  /// In en, this message translates to:
  /// **'This session has ended'**
  String get qaSessionEnded;

  /// Session running now
  ///
  /// In en, this message translates to:
  /// **'On now'**
  String get qaOnNow;

  /// Countdown before a meeting
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Starting in 1 minute} other{Starting in {count} minutes}}'**
  String qaStartsInMinutes(int count);

  /// Where a meeting happens
  ///
  /// In en, this message translates to:
  /// **'on {platform}'**
  String qaOnPlatform(String platform);

  /// Where a session happens, generic
  ///
  /// In en, this message translates to:
  /// **'online'**
  String get qaOnline;

  /// Join button
  ///
  /// In en, this message translates to:
  /// **'Join on {platform}'**
  String qaJoinOnPlatform(String platform);

  /// Meeting ID and passcode heading
  ///
  /// In en, this message translates to:
  /// **'If {platform} asks for them'**
  String qaIfPlatformAsks(String platform);

  /// Meeting ID label
  ///
  /// In en, this message translates to:
  /// **'Meeting ID'**
  String get qaMeetingId;

  /// Passcode label
  ///
  /// In en, this message translates to:
  /// **'Passcode'**
  String get qaPasscode;

  /// Copy button
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get qaCopy;

  /// Copy meeting ID accessibility label
  ///
  /// In en, this message translates to:
  /// **'Copy meeting ID'**
  String get qaCopyMeetingId;

  /// Copy passcode accessibility label
  ///
  /// In en, this message translates to:
  /// **'Copy passcode'**
  String get qaCopyPasscode;

  /// Copied snackbar
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get qaCopied;

  /// Pre-join checklist heading
  ///
  /// In en, this message translates to:
  /// **'Before you join'**
  String get qaBeforeYouJoin;

  /// Pre-join checklist item
  ///
  /// In en, this message translates to:
  /// **'Use your full name on {platform} so the host can let you in.'**
  String qaChecklistName(String platform);

  /// Pre-join checklist item
  ///
  /// In en, this message translates to:
  /// **'Find a quiet place and keep your microphone muted until you’re asked to speak.'**
  String get qaChecklistQuiet;

  /// Pre-join checklist item
  ///
  /// In en, this message translates to:
  /// **'No {platform} app? The link opens in your browser.'**
  String qaChecklistNoApp(String platform);

  /// Meeting details privacy note
  ///
  /// In en, this message translates to:
  /// **'Only people who may attend see these details. Please don’t share them.'**
  String get qaDontShare;

  /// Join refused: sign in
  ///
  /// In en, this message translates to:
  /// **'Sign in to join this session.'**
  String get qaJoinNeedsSignIn;

  /// Join refused: registration needed
  ///
  /// In en, this message translates to:
  /// **'Register for this session to get the joining details.'**
  String get qaJoinNeedsRegistration;

  /// Button to the event page
  ///
  /// In en, this message translates to:
  /// **'See the event'**
  String get qaSeeEvent;

  /// Join refused: cancelled
  ///
  /// In en, this message translates to:
  /// **'This session was cancelled.'**
  String get qaJoinCancelled;

  /// Join refused: no link
  ///
  /// In en, this message translates to:
  /// **'The hosts haven’t added the joining link yet. Check back closer to the start.'**
  String get qaJoinNoLink;

  /// Join refused: not allowed
  ///
  /// In en, this message translates to:
  /// **'This session is for a different group.'**
  String get qaJoinNotAllowed;

  /// Opening the meeting failed
  ///
  /// In en, this message translates to:
  /// **'{platform} couldn’t be opened'**
  String qaCouldNotOpen(String platform);

  /// Leaving interstitial title (10.11)
  ///
  /// In en, this message translates to:
  /// **'Open {platform}?'**
  String qaOpenPlatform(String platform);

  /// Leaving interstitial continue
  ///
  /// In en, this message translates to:
  /// **'Open {platform}'**
  String qaOpenPlatformButton(String platform);

  /// Leaving interstitial body
  ///
  /// In en, this message translates to:
  /// **'The meeting happens in {platform}, outside the JCF app. Come back here afterwards and we’ll ask you to confirm that you attended.'**
  String qaLeavingBody(String platform);

  /// Leaving interstitial copied note
  ///
  /// In en, this message translates to:
  /// **'Passcode copied, ready to paste'**
  String get qaPasscodeCopied;

  /// Leaving interstitial checkbox
  ///
  /// In en, this message translates to:
  /// **'Don’t ask me again for {platform}'**
  String qaDontAskAgain(String platform);

  /// Leaving interstitial cancel
  ///
  /// In en, this message translates to:
  /// **'Stay in the app'**
  String get qaStayInApp;

  /// Attendance explanation (D-19)
  ///
  /// In en, this message translates to:
  /// **'Your answer counts toward your participation. If the host’s list differs, theirs is used.'**
  String get qaAttendanceExplain;

  /// Attendance yes
  ///
  /// In en, this message translates to:
  /// **'Yes, I attended'**
  String get qaYesIAttended;

  /// Attendance no
  ///
  /// In en, this message translates to:
  /// **'No, I didn’t'**
  String get qaNoIDidnt;

  /// Attendance confirmed title
  ///
  /// In en, this message translates to:
  /// **'Thanks for joining'**
  String get qaThanksForJoining;

  /// Attendance stat: opened at
  ///
  /// In en, this message translates to:
  /// **'You opened it'**
  String get qaYouOpenedIt;

  /// Attendance stat: returned at
  ///
  /// In en, this message translates to:
  /// **'Back in the app'**
  String get qaBackInApp;

  /// Attendance recorded note
  ///
  /// In en, this message translates to:
  /// **'Your attendance is recorded. If the host’s list differs, theirs is used.'**
  String get qaAttendanceRecorded;

  /// Host list wins note (D-19)
  ///
  /// In en, this message translates to:
  /// **'The host has already recorded attendance for this session, and their list is used.'**
  String get qaAttendanceHostList;

  /// Feedback heading
  ///
  /// In en, this message translates to:
  /// **'How was it?'**
  String get qaHowWasIt;

  /// Feedback chip
  ///
  /// In en, this message translates to:
  /// **'Helpful'**
  String get qaFeedbackHelpful;

  /// Feedback chip
  ///
  /// In en, this message translates to:
  /// **'Very helpful'**
  String get qaFeedbackVeryHelpful;

  /// Feedback chip
  ///
  /// In en, this message translates to:
  /// **'Hard to follow'**
  String get qaFeedbackHard;

  /// Done button
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get qaDone;

  /// Undo attendance
  ///
  /// In en, this message translates to:
  /// **'I didn’t actually join'**
  String get qaDidntActuallyJoin;

  /// Not attended title
  ///
  /// In en, this message translates to:
  /// **'Noted'**
  String get qaNotCounted;

  /// Not attended body
  ///
  /// In en, this message translates to:
  /// **'This session won’t count toward your participation.'**
  String get qaNotCountedBody;

  /// Attendance save failed
  ///
  /// In en, this message translates to:
  /// **'Your answer couldn’t be saved'**
  String get qaAttendanceFailed;

  /// Recording screen title (10.13)
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get qaRecordingTitle;

  /// Recording badge
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get qaRecordingBadge;

  /// Recording not ready
  ///
  /// In en, this message translates to:
  /// **'The recording isn’t available yet'**
  String get qaRecordingNotReady;

  /// Opening the recording failed
  ///
  /// In en, this message translates to:
  /// **'The recording couldn’t be opened'**
  String get qaRecordingOpenFailed;

  /// Hint when an outside player cannot seek
  ///
  /// In en, this message translates to:
  /// **'Skip to {time} for the answer'**
  String qaSkipTo(String time);

  /// Play button accessibility label
  ///
  /// In en, this message translates to:
  /// **'Play the recording'**
  String get qaPlayRecording;

  /// Play from a time
  ///
  /// In en, this message translates to:
  /// **'Play from {time}'**
  String qaPlayFrom(String time);

  /// Recording meta
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 question answered} other{{count} questions answered}}'**
  String qaQuestionsAnswered(int count);

  /// Recording chapters heading
  ///
  /// In en, this message translates to:
  /// **'Questions ({count})'**
  String qaChaptersHeading(int count);

  /// No chapters
  ///
  /// In en, this message translates to:
  /// **'No questions were marked in this recording.'**
  String get qaNoChapters;

  /// Chapter accessibility label
  ///
  /// In en, this message translates to:
  /// **'{time}: {question}'**
  String qaChapterLabel(String time, String question);

  /// Chapter badge: own question
  ///
  /// In en, this message translates to:
  /// **'Your question'**
  String get qaYourQuestionBadge;

  /// Chapter badge: upvoted
  ///
  /// In en, this message translates to:
  /// **'You upvoted this'**
  String get qaYouUpvoted;

  /// Reminders heading
  ///
  /// In en, this message translates to:
  /// **'Before it starts'**
  String get qaBeforeItStarts;

  /// Reminder lead
  ///
  /// In en, this message translates to:
  /// **'1 day before'**
  String get qaLeadDay;

  /// Reminder lead
  ///
  /// In en, this message translates to:
  /// **'1 hour before'**
  String get qaLeadHour;

  /// Reminder lead
  ///
  /// In en, this message translates to:
  /// **'15 minutes before'**
  String get qaLead15;

  /// Reminder lead
  ///
  /// In en, this message translates to:
  /// **'When it starts'**
  String get qaLeadStart;

  /// Reminder lead already gone
  ///
  /// In en, this message translates to:
  /// **'This time has passed'**
  String get qaLeadPassed;

  /// Reminder slots full
  ///
  /// In en, this message translates to:
  /// **'You have too many reminders. Turn some off and try again.'**
  String get qaRemindersFull;

  /// Notifications permission needed
  ///
  /// In en, this message translates to:
  /// **'Reminders are saved, but notifications are off for this app.'**
  String get qaRemindersPermission;

  /// Open system settings
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get qaOpenSettings;

  /// Reminders heading
  ///
  /// In en, this message translates to:
  /// **'About this session'**
  String get qaAboutThisSession;

  /// Reminders footnote
  ///
  /// In en, this message translates to:
  /// **'When your question is answered, you’ll find it in Notifications. Your defaults for all sessions are in Settings › Notifications.'**
  String get qaRemindersFootnote;

  /// Consultations home title (11.1)
  ///
  /// In en, this message translates to:
  /// **'Consultations'**
  String get consultHomeTitle;

  /// Consultations home intro
  ///
  /// In en, this message translates to:
  /// **'A private one-to-one conversation, in person or by video.'**
  String get consultHomeIntro;

  /// Eyebrow above the next consultation card
  ///
  /// In en, this message translates to:
  /// **'Your next consultation'**
  String get consultNextEyebrow;

  /// Link on the next consultation card
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get consultView;

  /// Primary button
  ///
  /// In en, this message translates to:
  /// **'Book a consultation'**
  String get consultBook;

  /// Row and title of my consultations (11.9)
  ///
  /// In en, this message translates to:
  /// **'My consultations'**
  String get consultMine;

  /// Row opening 11.2
  ///
  /// In en, this message translates to:
  /// **'How consultations work'**
  String get consultHowItWorks;

  /// Guest gate title
  ///
  /// In en, this message translates to:
  /// **'Sign in to book a consultation'**
  String get consultSignInTitle;

  /// Guest gate body
  ///
  /// In en, this message translates to:
  /// **'Consultations are private, so they are kept with your account.'**
  String get consultSignInBody;

  /// Load error
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load your consultations.'**
  String get consultLoadError;

  /// Detail not found (also another member’s)
  ///
  /// In en, this message translates to:
  /// **'This consultation isn’t available.'**
  String get consultNotFound;

  /// Information screen title (11.2)
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get consultInfoTitle;

  /// Information intro
  ///
  /// In en, this message translates to:
  /// **'A consultation is time set aside to talk about your practice, your path or something you’re carrying. It is unhurried and confidential.'**
  String get consultInfoIntro;

  /// Length heading
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes'**
  String consultInfoLength(int minutes);

  /// Length body
  ///
  /// In en, this message translates to:
  /// **'One person, one conversation. Bring a notebook if it helps.'**
  String get consultInfoLengthBody;

  /// Where heading
  ///
  /// In en, this message translates to:
  /// **'In person or by video'**
  String get consultInfoWhere;

  /// Where body
  ///
  /// In en, this message translates to:
  /// **'At a JCF centre, or by video call from home.'**
  String get consultInfoWhereBody;

  /// Confirm heading
  ///
  /// In en, this message translates to:
  /// **'Confirmed by the office'**
  String get consultInfoConfirm;

  /// Confirm body; days from the server (D-270)
  ///
  /// In en, this message translates to:
  /// **'You ask for a time and the office confirms it, usually within {days, plural, =1{1 working day} other{{days} working days}}.'**
  String consultInfoConfirmBody(int days);

  /// Change heading
  ///
  /// In en, this message translates to:
  /// **'Easy to change'**
  String get consultInfoChange;

  /// Change body (D-23)
  ///
  /// In en, this message translates to:
  /// **'You can reschedule or cancel in the app up to {hours} hours before.'**
  String consultInfoChangeBody(int hours);

  /// Privacy note
  ///
  /// In en, this message translates to:
  /// **'What you write in a booking is seen only by you and the consultation team. Notifications never mention it.'**
  String get consultPrivacyNote;

  /// Booking wizard title
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get consultBookTitle;

  /// Wizard progress
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String consultStepOf(int step, int total);

  /// 11.3 question
  ///
  /// In en, this message translates to:
  /// **'How would you like to meet?'**
  String get consultTypeQuestion;

  /// Mode: video
  ///
  /// In en, this message translates to:
  /// **'Remote'**
  String get consultRemote;

  /// Mode body: video
  ///
  /// In en, this message translates to:
  /// **'A video call from wherever you are. The link appears in the app on the day.'**
  String get consultRemoteBody;

  /// No remote hours
  ///
  /// In en, this message translates to:
  /// **'Video consultations aren’t open at the moment.'**
  String get consultRemoteClosed;

  /// Mode: in person
  ///
  /// In en, this message translates to:
  /// **'Onsite'**
  String get consultOnsite;

  /// Mode body: in person
  ///
  /// In en, this message translates to:
  /// **'In a quiet room at a JCF centre.'**
  String get consultOnsiteBody;

  /// No onsite hours
  ///
  /// In en, this message translates to:
  /// **'No centre is taking consultations at the moment.'**
  String get consultNoCentres;

  /// Centre heading
  ///
  /// In en, this message translates to:
  /// **'Centre'**
  String get consultCentre;

  /// Centre hint
  ///
  /// In en, this message translates to:
  /// **'Your preferred centre is selected. Only centres that hold consultations are listed.'**
  String get consultCentreHint;

  /// 11.4 question
  ///
  /// In en, this message translates to:
  /// **'Choose a day'**
  String get consultDayQuestion;

  /// Calendar legend
  ///
  /// In en, this message translates to:
  /// **'Times free'**
  String get consultTimesFree;

  /// Calendar legend
  ///
  /// In en, this message translates to:
  /// **'Full or closed'**
  String get consultFullOrClosed;

  /// Days a centre holds consultations; days is a list of weekday names
  ///
  /// In en, this message translates to:
  /// **'{centre} takes consultations on {days}.'**
  String consultCentreDays(String centre, String days);

  /// Days of video consultations
  ///
  /// In en, this message translates to:
  /// **'Video consultations are on {days}.'**
  String consultRemoteDays(String days);

  /// Time zone note (D-270)
  ///
  /// In en, this message translates to:
  /// **'Times are shown in your phone’s time zone.'**
  String get consultTimesLocal;

  /// Continue with the day
  ///
  /// In en, this message translates to:
  /// **'Continue · {day}'**
  String consultContinueDay(String day);

  /// Calendar button
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get consultPrevMonth;

  /// Calendar button
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get consultNextMonth;

  /// Day cell label
  ///
  /// In en, this message translates to:
  /// **'{day}, times free'**
  String consultDayFree(String day);

  /// Day cell label
  ///
  /// In en, this message translates to:
  /// **'{day}, full'**
  String consultDayFull(String day);

  /// Day cell label
  ///
  /// In en, this message translates to:
  /// **'{day}, unavailable'**
  String consultDayClosed(String day);

  /// Day cell label
  ///
  /// In en, this message translates to:
  /// **'{day}, selected'**
  String consultDaySelected(String day);

  /// 11.5 question
  ///
  /// In en, this message translates to:
  /// **'Choose a time'**
  String get consultTimeQuestion;

  /// Slot group
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get consultMorning;

  /// Slot group
  ///
  /// In en, this message translates to:
  /// **'Afternoon'**
  String get consultAfternoon;

  /// Slot group
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get consultEvening;

  /// Taken slot label
  ///
  /// In en, this message translates to:
  /// **'{time}, taken'**
  String consultSlotTaken(String time);

  /// Slot race note (D-258)
  ///
  /// In en, this message translates to:
  /// **'Somebody else may be booking too. If your time goes before you send, we’ll ask you to pick another.'**
  String get consultSlotsNote;

  /// Day full
  ///
  /// In en, this message translates to:
  /// **'No times left on this day. Pick another day.'**
  String get consultNoSlots;

  /// Continue with the time
  ///
  /// In en, this message translates to:
  /// **'Continue · {time}'**
  String consultContinueTime(String time);

  /// 11.6 heading
  ///
  /// In en, this message translates to:
  /// **'A little about it'**
  String get consultDetailsQuestion;

  /// Topic question
  ///
  /// In en, this message translates to:
  /// **'What would you like to talk about?'**
  String get consultTopicQuestion;

  /// Topic
  ///
  /// In en, this message translates to:
  /// **'My practice'**
  String get consultTopicPractice;

  /// Topic
  ///
  /// In en, this message translates to:
  /// **'Personal life'**
  String get consultTopicPersonal;

  /// Topic
  ///
  /// In en, this message translates to:
  /// **'Health & wellbeing'**
  String get consultTopicHealth;

  /// Topic
  ///
  /// In en, this message translates to:
  /// **'The path'**
  String get consultTopicPath;

  /// Topic
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get consultTopicOther;

  /// Note field label (D-24 neutral wording)
  ///
  /// In en, this message translates to:
  /// **'Anything you’d like the consultant to know first?'**
  String get consultNoteLabel;

  /// Optional marker
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get consultOptional;

  /// Note over 1000 characters
  ///
  /// In en, this message translates to:
  /// **'This note is too long.'**
  String get consultNoteTooLong;

  /// First-time question
  ///
  /// In en, this message translates to:
  /// **'Is this your first consultation?'**
  String get consultFirstQuestion;

  /// Answer
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get consultYes;

  /// Answer
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get consultNo;

  /// Contact line, followed by the masked phone
  ///
  /// In en, this message translates to:
  /// **'We’ll contact you on'**
  String get consultContactOn;

  /// No phone on file
  ///
  /// In en, this message translates to:
  /// **'Your profile phone'**
  String get consultNoPhone;

  /// Change phone
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get consultChange;

  /// Phone field
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get consultPhoneLabel;

  /// Go to review
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get consultReview;

  /// 11.7 title
  ///
  /// In en, this message translates to:
  /// **'Check your request'**
  String get consultReviewTitle;

  /// Review row
  ///
  /// In en, this message translates to:
  /// **'How'**
  String get consultReviewHow;

  /// Review row
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get consultReviewWhen;

  /// Review row
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get consultReviewAbout;

  /// Review row
  ///
  /// In en, this message translates to:
  /// **'Your note'**
  String get consultReviewNote;

  /// Review row
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get consultReviewContact;

  /// Edit button
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get consultEdit;

  /// Spoken label of an Edit button
  ///
  /// In en, this message translates to:
  /// **'Edit {item}'**
  String consultEditLabel(String item);

  /// Review: first time
  ///
  /// In en, this message translates to:
  /// **'first consultation'**
  String get consultFirstSuffix;

  /// Review rule (D-23)
  ///
  /// In en, this message translates to:
  /// **'You can reschedule or cancel in the app up to {hours} hours before. After that, please call the centre.'**
  String consultReviewRule(int hours);

  /// Send button
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get consultSend;

  /// Slot taken on send
  ///
  /// In en, this message translates to:
  /// **'That time was just taken. Please pick another.'**
  String get consultSlotGone;

  /// Too many open (D-260)
  ///
  /// In en, this message translates to:
  /// **'You already have the most consultations you can book at once.'**
  String get consultTooMany;

  /// Generic action error
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get consultSendError;

  /// 11.8 title
  ///
  /// In en, this message translates to:
  /// **'Request sent'**
  String get consultSentTitle;

  /// Request sent body (no SMS yet, D-263)
  ///
  /// In en, this message translates to:
  /// **'The office will confirm your time, usually within {days, plural, =1{1 working day} other{{days} working days}}. We’ll let you know in the app.'**
  String consultSentBody(int days);

  /// Calendar after confirmation
  ///
  /// In en, this message translates to:
  /// **'You can add it to your calendar once it’s confirmed.'**
  String get consultCalendarLater;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'View my consultations'**
  String get consultViewMine;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get consultBackHome;

  /// Segment
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get consultUpcoming;

  /// Segment
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get consultPast;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Book another'**
  String get consultBookAnother;

  /// Empty list
  ///
  /// In en, this message translates to:
  /// **'No upcoming consultations'**
  String get consultNoUpcoming;

  /// Empty list
  ///
  /// In en, this message translates to:
  /// **'No past consultations'**
  String get consultNoPast;

  /// Days until a consultation
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Today} =1{Tomorrow} other{In {count} days}}'**
  String consultInDays(int count);

  /// List hint
  ///
  /// In en, this message translates to:
  /// **'New time suggested'**
  String get consultNewTimeSuggested;

  /// Status
  ///
  /// In en, this message translates to:
  /// **'Waiting for confirmation'**
  String get consultStatusWaiting;

  /// Status
  ///
  /// In en, this message translates to:
  /// **'Your answer needed'**
  String get consultStatusAnswer;

  /// Status
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get consultStatusConfirmed;

  /// Status
  ///
  /// In en, this message translates to:
  /// **'Change requested'**
  String get consultStatusChange;

  /// Status
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get consultStatusCompleted;

  /// Status
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get consultStatusCancelled;

  /// Status
  ///
  /// In en, this message translates to:
  /// **'Cancelled by you'**
  String get consultStatusCancelledByYou;

  /// Status: unanswered request released (D-259)
  ///
  /// In en, this message translates to:
  /// **'Released'**
  String get consultStatusReleased;

  /// Where, for video
  ///
  /// In en, this message translates to:
  /// **'video call'**
  String get consultVideoCall;

  /// List line
  ///
  /// In en, this message translates to:
  /// **'Remote · video call'**
  String get consultRemoteLine;

  /// List line
  ///
  /// In en, this message translates to:
  /// **'Onsite · {centre}'**
  String consultOnsiteLine(String centre);

  /// Fallback place
  ///
  /// In en, this message translates to:
  /// **'In person'**
  String get consultInPerson;

  /// 11.11 card
  ///
  /// In en, this message translates to:
  /// **'Want to continue the conversation?'**
  String get consultFollowUpTitle;

  /// 11.11 card body
  ///
  /// In en, this message translates to:
  /// **'A follow-up keeps the same type and centre. You only pick a time.'**
  String get consultFollowUpBody;

  /// 11.11 button
  ///
  /// In en, this message translates to:
  /// **'Book a follow-up'**
  String get consultBookFollowUp;

  /// Detail title
  ///
  /// In en, this message translates to:
  /// **'Consultation'**
  String get consultDetailTitle;

  /// Directions
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get consultDirections;

  /// Office row
  ///
  /// In en, this message translates to:
  /// **'Centre office'**
  String get consultCentreOffice;

  /// Call button
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get consultCall;

  /// Heading
  ///
  /// In en, this message translates to:
  /// **'To prepare'**
  String get consultPrepare;

  /// Tip
  ///
  /// In en, this message translates to:
  /// **'Arrive 10 minutes early'**
  String get consultPrepArrive;

  /// Tip
  ///
  /// In en, this message translates to:
  /// **'Bring anything you’ve written about your practice'**
  String get consultPrepBring;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Add to calendar'**
  String get consultAddCalendar;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Reschedule'**
  String get consultReschedule;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get consultCancel;

  /// Calendar entry title; never the topic
  ///
  /// In en, this message translates to:
  /// **'JCF consultation'**
  String get consultCalendarTitle;

  /// Snackbar
  ///
  /// In en, this message translates to:
  /// **'Opened in your calendar.'**
  String get consultCalendarAdded;

  /// Snackbar
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open your calendar.'**
  String get consultCalendarFailed;

  /// Inside the 24 hours (D-23)
  ///
  /// In en, this message translates to:
  /// **'It’s too late to change this in the app. Please call the centre.'**
  String get consultTooLate;

  /// Automatic reminders (D-262)
  ///
  /// In en, this message translates to:
  /// **'Reminders a day before and 15 minutes before.'**
  String get consultRemindersLine;

  /// Pending move
  ///
  /// In en, this message translates to:
  /// **'You asked to move to {when}. Your current time is kept until the office confirms.'**
  String consultPendingMove(String when);

  /// Released note (D-259)
  ///
  /// In en, this message translates to:
  /// **'Nobody answered in time, so the request was released. You’re welcome to book again.'**
  String get consultReleasedNote;

  /// Cancelled note
  ///
  /// In en, this message translates to:
  /// **'You cancelled this consultation.'**
  String get consultCancelledByYouNote;

  /// Cancelled by office note
  ///
  /// In en, this message translates to:
  /// **'The office cancelled this consultation. You’re welcome to book again.'**
  String get consultCancelledByOfficeNote;

  /// Heading; consultant notes are never shown
  ///
  /// In en, this message translates to:
  /// **'What you wrote'**
  String get consultYourNote;

  /// Join button
  ///
  /// In en, this message translates to:
  /// **'Join video call'**
  String get consultJoin;

  /// Join window open
  ///
  /// In en, this message translates to:
  /// **'The video call is open. The consultant will let you in.'**
  String get consultJoinOpen;

  /// Join not open (D-261)
  ///
  /// In en, this message translates to:
  /// **'The link appears here 15 minutes before.'**
  String get consultLinkOnTheDay;

  /// Heading
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get consultStatusHeading;

  /// Proposal card title (11.12)
  ///
  /// In en, this message translates to:
  /// **'The office suggested a new time'**
  String get consultOfficeSuggested;

  /// Accept proposal
  ///
  /// In en, this message translates to:
  /// **'Accept {time}'**
  String consultAccept(String time);

  /// Snackbar
  ///
  /// In en, this message translates to:
  /// **'New time accepted.'**
  String get consultAccepted;

  /// Proposal alternative
  ///
  /// In en, this message translates to:
  /// **'Pick another time'**
  String get consultPickAnother;

  /// Answer-by note
  ///
  /// In en, this message translates to:
  /// **'If you don’t answer by {date}, the request is released and you’ll be asked to book again.'**
  String consultAnswerBy(String date);

  /// Step
  ///
  /// In en, this message translates to:
  /// **'Request sent'**
  String get consultStepSent;

  /// Step
  ///
  /// In en, this message translates to:
  /// **'New time suggested'**
  String get consultStepSuggested;

  /// Step
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get consultStepConfirmed;

  /// Step
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get consultStepCompleted;

  /// Step
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get consultStepCancelled;

  /// Step
  ///
  /// In en, this message translates to:
  /// **'New time asked for'**
  String get consultStepMoveAsked;

  /// Step detail
  ///
  /// In en, this message translates to:
  /// **'{when} · waiting for you'**
  String consultStepWaitingYou(String when);

  /// Step detail
  ///
  /// In en, this message translates to:
  /// **'After you accept'**
  String get consultStepAfterAccept;

  /// Step detail
  ///
  /// In en, this message translates to:
  /// **'After the office confirms'**
  String get consultStepAfterOffice;

  /// 11.13 title
  ///
  /// In en, this message translates to:
  /// **'Reschedule'**
  String get consultRescheduleTitle;

  /// Current time eyebrow
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get consultNow;

  /// Heading
  ///
  /// In en, this message translates to:
  /// **'Pick a new day'**
  String get consultPickDay;

  /// Heading and disabled button
  ///
  /// In en, this message translates to:
  /// **'Pick a time'**
  String get consultPickTime;

  /// Reschedule note
  ///
  /// In en, this message translates to:
  /// **'Your current time is kept until the office confirms the new one.'**
  String get consultKeptNote;

  /// Reschedule button
  ///
  /// In en, this message translates to:
  /// **'Ask for {when}'**
  String consultAskFor(String when);

  /// Day chip label
  ///
  /// In en, this message translates to:
  /// **'{day}, your current day'**
  String consultCurrentDay(String day);

  /// Snackbar
  ///
  /// In en, this message translates to:
  /// **'New time asked for.'**
  String get consultRescheduleSent;

  /// No free days
  ///
  /// In en, this message translates to:
  /// **'No free days in the coming weeks.'**
  String get consultNoDays;

  /// 11.14 title
  ///
  /// In en, this message translates to:
  /// **'Cancel this consultation?'**
  String get consultCancelTitle;

  /// Cancel body
  ///
  /// In en, this message translates to:
  /// **'{when}. The time will be offered to someone else.'**
  String consultCancelBody(String when);

  /// Reason question
  ///
  /// In en, this message translates to:
  /// **'Would you tell us why?'**
  String get consultCancelWhy;

  /// Reason
  ///
  /// In en, this message translates to:
  /// **'I can’t make that time'**
  String get consultReasonCantMake;

  /// Reason
  ///
  /// In en, this message translates to:
  /// **'I no longer need it'**
  String get consultReasonNotNeeded;

  /// Reason
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get consultReasonOther;

  /// Reschedule suggestion
  ///
  /// In en, this message translates to:
  /// **'Would a different time suit you?'**
  String get consultRescheduleInstead;

  /// Reschedule suggestion action
  ///
  /// In en, this message translates to:
  /// **'Reschedule instead'**
  String get consultRescheduleInsteadAction;

  /// Cancel button
  ///
  /// In en, this message translates to:
  /// **'Cancel consultation'**
  String get consultCancelConfirm;

  /// Keep button
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get consultKeep;

  /// Snackbar
  ///
  /// In en, this message translates to:
  /// **'Consultation cancelled.'**
  String get consultCancelled;

  /// 11.15 title
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get consultJoinTitle;

  /// Above the countdown
  ///
  /// In en, this message translates to:
  /// **'Your consultation starts in'**
  String get consultStartsIn;

  /// After the start
  ///
  /// In en, this message translates to:
  /// **'Your consultation has started'**
  String get consultStarted;

  /// Spoken countdown
  ///
  /// In en, this message translates to:
  /// **'Starts in {time}'**
  String consultCountdown(String time);

  /// Heading
  ///
  /// In en, this message translates to:
  /// **'Before you join'**
  String get consultBeforeJoin;

  /// Tip
  ///
  /// In en, this message translates to:
  /// **'A private room where you won’t be overheard'**
  String get consultJoinTip1;

  /// Tip
  ///
  /// In en, this message translates to:
  /// **'Headphones, and your phone charged'**
  String get consultJoinTip2;

  /// Tip
  ///
  /// In en, this message translates to:
  /// **'The consultant will let you in at {time}'**
  String consultJoinTip3(String time);

  /// Phone fallback
  ///
  /// In en, this message translates to:
  /// **'Can’t connect? Call the office'**
  String get consultCantConnect;

  /// Join refused: not open
  ///
  /// In en, this message translates to:
  /// **'The link opens 15 minutes before the start.'**
  String get consultJoinNotOpen;

  /// Join refused: ended
  ///
  /// In en, this message translates to:
  /// **'This consultation has ended.'**
  String get consultJoinEnded;

  /// Join refused: no link
  ///
  /// In en, this message translates to:
  /// **'The link isn’t ready yet. Please call the office.'**
  String get consultJoinNoLink;

  /// Join error
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open the video call.'**
  String get consultJoinError;

  /// Reminder notification title: when and where, never the topic
  ///
  /// In en, this message translates to:
  /// **'Consultation · {where}'**
  String consultReminderTitle(String where);

  /// Guidance home title (12.1)
  ///
  /// In en, this message translates to:
  /// **'Guidance'**
  String get guideTitle;

  /// Guidance home intro
  ///
  /// In en, this message translates to:
  /// **'Write privately to the master for guidance or prayer. The reply comes back here.'**
  String get guideIntro;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Write a request'**
  String get guideWrite;

  /// Heading
  ///
  /// In en, this message translates to:
  /// **'Your requests'**
  String get guideYourRequests;

  /// Link
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get guideSeeAll;

  /// Unread reply badge
  ///
  /// In en, this message translates to:
  /// **'New reply'**
  String get guideNewReply;

  /// Privacy note (D-33)
  ///
  /// In en, this message translates to:
  /// **'Only you and the master’s guidance team can read your requests.'**
  String get guidePrivacy;

  /// Guest gate title (D-32)
  ///
  /// In en, this message translates to:
  /// **'Sign in to write a request'**
  String get guideSignInTitle;

  /// Guest gate body
  ///
  /// In en, this message translates to:
  /// **'Your requests are private, so they are kept with your account.'**
  String get guideSignInBody;

  /// Empty
  ///
  /// In en, this message translates to:
  /// **'No requests yet'**
  String get guideEmpty;

  /// Load error
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load your requests.'**
  String get guideLoadError;

  /// Not found (also another member’s)
  ///
  /// In en, this message translates to:
  /// **'This request isn’t available.'**
  String get guideNotFound;

  /// Date word
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get guideToday;

  /// List date
  ///
  /// In en, this message translates to:
  /// **'Sent {date}'**
  String guideSentDate(String date);

  /// Status
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get guideStatusSent;

  /// Status
  ///
  /// In en, this message translates to:
  /// **'With the master'**
  String get guideStatusWithMaster;

  /// Status
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get guideStatusAnswered;

  /// Status
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get guideStatusClosed;

  /// Status
  ///
  /// In en, this message translates to:
  /// **'Withdrawn'**
  String get guideStatusWithdrawn;

  /// Kind
  ///
  /// In en, this message translates to:
  /// **'Guidance'**
  String get guideKindGuidance;

  /// Kind
  ///
  /// In en, this message translates to:
  /// **'Prayer request'**
  String get guideKindPrayer;

  /// Wizard title
  ///
  /// In en, this message translates to:
  /// **'New request'**
  String get guideNewTitle;

  /// Wizard progress
  ///
  /// In en, this message translates to:
  /// **'{step} of {total}'**
  String guideStepOf(int step, int total);

  /// 12.2 question
  ///
  /// In en, this message translates to:
  /// **'What would you like to ask for?'**
  String get guideKindQuestion;

  /// Kind body
  ///
  /// In en, this message translates to:
  /// **'Something on your mind or in your practice that you’d like the master’s word on. You’ll get a written reply.'**
  String get guideKindGuidanceBody;

  /// Kind body
  ///
  /// In en, this message translates to:
  /// **'Someone or something you’d like held in prayer. A reply is optional.'**
  String get guideKindPrayerBody;

  /// Consultation suggestion
  ///
  /// In en, this message translates to:
  /// **'Need to talk in person?'**
  String get guideTalkInPerson;

  /// Consultation link
  ///
  /// In en, this message translates to:
  /// **'Book a consultation instead'**
  String get guideBookInstead;

  /// 12.3 question
  ///
  /// In en, this message translates to:
  /// **'What is it about?'**
  String get guideCategoryQuestion;

  /// Category hint
  ///
  /// In en, this message translates to:
  /// **'This helps the team bring it to the right reader. Choose the closest one.'**
  String get guideCategoryHint;

  /// Title field
  ///
  /// In en, this message translates to:
  /// **'A short title'**
  String get guideTitleLabel;

  /// Title example
  ///
  /// In en, this message translates to:
  /// **'Keeping steady at work'**
  String get guideTitleHint;

  /// Body field
  ///
  /// In en, this message translates to:
  /// **'Your request'**
  String get guideBodyLabel;

  /// Body hint
  ///
  /// In en, this message translates to:
  /// **'Dear Master, …'**
  String get guideBodyHint;

  /// Draft indicator (D-268)
  ///
  /// In en, this message translates to:
  /// **'Draft saved'**
  String get guideDraftSaved;

  /// Character counter; numbers are formatted
  ///
  /// In en, this message translates to:
  /// **'{count} / {max}'**
  String guideCount(String count, String max);

  /// Over the limit
  ///
  /// In en, this message translates to:
  /// **'This is too long.'**
  String get guideTooLong;

  /// Write tip
  ///
  /// In en, this message translates to:
  /// **'Write as you would speak. There’s no right way to ask.'**
  String get guideWriteTip;

  /// 12.6 title
  ///
  /// In en, this message translates to:
  /// **'Read it once more'**
  String get guideReviewTitle;

  /// Review privacy
  ///
  /// In en, this message translates to:
  /// **'Read only by the master and the guidance team. It is never shared, and notifications only say that a reply has arrived.'**
  String get guideReviewPrivacy;

  /// Send button
  ///
  /// In en, this message translates to:
  /// **'Send to the master'**
  String get guideSend;

  /// Action error
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get guideSendError;

  /// Too many open
  ///
  /// In en, this message translates to:
  /// **'You have several requests waiting. Please wait for a reply first.'**
  String get guideTooMany;

  /// 12.7 title
  ///
  /// In en, this message translates to:
  /// **'Your request is on its way'**
  String get guideSentTitle;

  /// Promised reply time in days (D-34)
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day} other{{days} days}}'**
  String guideReplyTime(int days);

  /// Sent body
  ///
  /// In en, this message translates to:
  /// **'Replies usually take up to {time}. We’ll let you know as soon as there is one.'**
  String guideSentBody(String time);

  /// Reference label
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get guideReference;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'View my requests'**
  String get guideViewMine;

  /// 12.8 title
  ///
  /// In en, this message translates to:
  /// **'My requests'**
  String get guideMyTitle;

  /// Tab
  ///
  /// In en, this message translates to:
  /// **'Open ({count})'**
  String guideOpenCount(int count);

  /// Tab
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get guideAnsweredTab;

  /// Tab
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get guideClosedTab;

  /// Empty tab
  ///
  /// In en, this message translates to:
  /// **'Nothing waiting'**
  String get guideNoOpen;

  /// Empty tab
  ///
  /// In en, this message translates to:
  /// **'No answered requests'**
  String get guideNoAnswered;

  /// Empty tab
  ///
  /// In en, this message translates to:
  /// **'No closed requests'**
  String get guideNoClosed;

  /// 12.9 title
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get guideRequestTitle;

  /// Step detail
  ///
  /// In en, this message translates to:
  /// **'Since {date}'**
  String guideSince(String date);

  /// Step detail
  ///
  /// In en, this message translates to:
  /// **'Usually within {time}'**
  String guideUsuallyWithin(String time);

  /// Letter heading
  ///
  /// In en, this message translates to:
  /// **'What you wrote · {date}'**
  String guideYouWrote(String date);

  /// Addition heading
  ///
  /// In en, this message translates to:
  /// **'You added · {date}'**
  String guideYouAdded(String date);

  /// Expand letter
  ///
  /// In en, this message translates to:
  /// **'Read all'**
  String get guideReadAll;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Add something to this request'**
  String get guideAddSomething;

  /// Field
  ///
  /// In en, this message translates to:
  /// **'Anything you’d like to add'**
  String get guideAddHint;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get guideAddSend;

  /// Snackbar
  ///
  /// In en, this message translates to:
  /// **'Added to your request.'**
  String get guideAdded;

  /// Button (D-38)
  ///
  /// In en, this message translates to:
  /// **'Withdraw request'**
  String get guideWithdraw;

  /// Dialog title
  ///
  /// In en, this message translates to:
  /// **'Withdraw this request?'**
  String get guideWithdrawTitle;

  /// Dialog body
  ///
  /// In en, this message translates to:
  /// **'It won’t be read. You can still see it under Closed.'**
  String get guideWithdrawBody;

  /// Dialog confirm
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get guideWithdrawConfirm;

  /// Dialog cancel
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get guideKeep;

  /// Snackbar
  ///
  /// In en, this message translates to:
  /// **'Request withdrawn.'**
  String get guideWithdrawn;

  /// Reply heading (D-35)
  ///
  /// In en, this message translates to:
  /// **'The master’s reply · {date}'**
  String guideReplyHeading(String date);

  /// Heading
  ///
  /// In en, this message translates to:
  /// **'Suggested teaching'**
  String get guideSuggestedTeaching;

  /// Helpful question
  ///
  /// In en, this message translates to:
  /// **'Was this reply helpful to you?'**
  String get guideHelpfulQuestion;

  /// Answer
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get guideHelpfulYes;

  /// Answer
  ///
  /// In en, this message translates to:
  /// **'Not really'**
  String get guideHelpfulNo;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Ask a follow-up'**
  String get guideAskFollowUp;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Thank you, close'**
  String get guideThankClose;

  /// Snackbar
  ///
  /// In en, this message translates to:
  /// **'Request closed.'**
  String get guideClosedDone;

  /// Closed line
  ///
  /// In en, this message translates to:
  /// **'Answered {date} · closed by you'**
  String guideClosedByYou(String date);

  /// Closed line
  ///
  /// In en, this message translates to:
  /// **'Answered {date} · closed'**
  String guideClosedByTeam(String date);

  /// Withdrawn line
  ///
  /// In en, this message translates to:
  /// **'Withdrawn {date}'**
  String guideWithdrawnOn(String date);

  /// Heading
  ///
  /// In en, this message translates to:
  /// **'Follow-ups'**
  String get guideFollowUps;

  /// Link back
  ///
  /// In en, this message translates to:
  /// **'Follow-up to {reference}'**
  String guideFollowUpOf(String reference);

  /// Closed note
  ///
  /// In en, this message translates to:
  /// **'Closed requests stay here for you to reread. Replies are never shown to anyone else.'**
  String get guideClosedNote;

  /// Promised reply time in whole weeks (D-34)
  ///
  /// In en, this message translates to:
  /// **'{weeks, plural, =1{one week} =2{two weeks} other{{weeks} weeks}}'**
  String guideReplyWeeks(int weeks);

  /// Link under the pinned card to the pinned list (13.1).
  ///
  /// In en, this message translates to:
  /// **'All pinned ({count})'**
  String announcementsAllPinned(int count);

  /// Title of the pinned announcements page (13.5).
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get announcementsPinnedTitle;

  /// Intro on the pinned page (13.5).
  ///
  /// In en, this message translates to:
  /// **'The things the foundation wants everyone to keep in view. Each stays pinned until its date passes.'**
  String get announcementsPinnedIntro;

  /// Badge on a pinned card: when the pin ends.
  ///
  /// In en, this message translates to:
  /// **'Pinned until {date}'**
  String announcementsPinnedUntil(String date);

  /// Empty pinned page.
  ///
  /// In en, this message translates to:
  /// **'Nothing is pinned right now.'**
  String get announcementsPinnedEmpty;

  /// Badge: the announcement is pinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get announcementPinned;

  /// Sender line when the announcement has no centre.
  ///
  /// In en, this message translates to:
  /// **'From the JCF office'**
  String get announcementFromJcf;

  /// Meta line on the announcement page: sender and date.
  ///
  /// In en, this message translates to:
  /// **'{sender} · {date}'**
  String announcementFromOn(String sender, String date);

  /// Share button on the announcement page.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get announcementShare;

  /// Announcement could not be opened.
  ///
  /// In en, this message translates to:
  /// **'This announcement is no longer available.'**
  String get announcementNotFound;

  /// Inbox overflow menu button.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get inboxMoreOptions;

  /// Inbox menu: mark everything read (13.6).
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get inboxMarkAllRead;

  /// Inbox menu: open notification preferences.
  ///
  /// In en, this message translates to:
  /// **'Notification preferences'**
  String get inboxPreferences;

  /// Inbox chip: all notifications.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get inboxFilterAll;

  /// Inbox chip with the unread count.
  ///
  /// In en, this message translates to:
  /// **'Unread ({count})'**
  String inboxFilterUnread(int count);

  /// Inbox chip: replies (guidance, consultations, questions).
  ///
  /// In en, this message translates to:
  /// **'Replies'**
  String get inboxFilterReplies;

  /// Inbox chip: reminders and bookings.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get inboxFilterReminders;

  /// Inbox day group.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get inboxToday;

  /// Inbox day group.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get inboxThisWeek;

  /// Inbox day group.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get inboxEarlier;

  /// Spoken before an unread notification.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get inboxUnread;

  /// Snackbar after mark all read (13.6).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 notification marked as read} other{{count} notifications marked as read}}'**
  String inboxMarkedRead(int count);

  /// Snackbar action that undoes mark all read.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get inboxUndo;

  /// Empty inbox title.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get inboxEmptyTitle;

  /// Empty inbox body.
  ///
  /// In en, this message translates to:
  /// **'Replies, reminders, receipts and changes to your bookings will appear here.'**
  String get inboxEmptyBody;

  /// Empty inbox for the chosen chip.
  ///
  /// In en, this message translates to:
  /// **'Nothing here right now.'**
  String get inboxFilteredEmpty;

  /// Inbox failed to load.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t load your notifications'**
  String get inboxErrorTitle;

  /// Guest opening the inbox.
  ///
  /// In en, this message translates to:
  /// **'Sign in to see your notifications'**
  String get inboxSignInTitle;

  /// Guest opening the inbox.
  ///
  /// In en, this message translates to:
  /// **'Your inbox is personal: replies, reminders and receipts for your account.'**
  String get inboxSignInBody;

  /// Button: sign in.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get inboxSignIn;

  /// Delete button on a notification.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get notificationDelete;

  /// Snackbar after deleting.
  ///
  /// In en, this message translates to:
  /// **'Notification deleted'**
  String get notificationDeleted;

  /// Notification could not be opened.
  ///
  /// In en, this message translates to:
  /// **'This notification is no longer available.'**
  String get notificationDetailMissing;

  /// Why the person got this message.
  ///
  /// In en, this message translates to:
  /// **'You get messages like this because you have a JCF account.'**
  String get notificationDetailWhy;

  /// Link to preferences.
  ///
  /// In en, this message translates to:
  /// **'Change in preferences'**
  String get notificationDetailChangePrefs;

  /// Banner: OS notifications are off.
  ///
  /// In en, this message translates to:
  /// **'Phone notifications are off for JCF.'**
  String get prefsPhoneOff;

  /// Banner action.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get prefsTurnOn;

  /// Preference topic.
  ///
  /// In en, this message translates to:
  /// **'Announcements'**
  String get prefsAnnouncements;

  /// Preference topic description.
  ///
  /// In en, this message translates to:
  /// **'News from the foundation and your centre'**
  String get prefsAnnouncementsSub;

  /// Preference topic.
  ///
  /// In en, this message translates to:
  /// **'Replies'**
  String get prefsReplies;

  /// Preference topic description.
  ///
  /// In en, this message translates to:
  /// **'Guidance, consultations, your questions'**
  String get prefsRepliesSub;

  /// Preference topic.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get prefsReminders;

  /// Preference topic description.
  ///
  /// In en, this message translates to:
  /// **'Events, live sessions, practice time'**
  String get prefsRemindersSub;

  /// Preference topic.
  ///
  /// In en, this message translates to:
  /// **'Daily inspiration'**
  String get prefsInspiration;

  /// Preference topic description.
  ///
  /// In en, this message translates to:
  /// **'Each morning'**
  String get prefsInspirationSub;

  /// Preference topic.
  ///
  /// In en, this message translates to:
  /// **'Giving'**
  String get prefsGiving;

  /// Preference topic description.
  ///
  /// In en, this message translates to:
  /// **'Cause updates and goals reached'**
  String get prefsGivingSub;

  /// Section: extra channels.
  ///
  /// In en, this message translates to:
  /// **'Also send by'**
  String get prefsAlsoSendBy;

  /// Channel chip.
  ///
  /// In en, this message translates to:
  /// **'SMS for bookings'**
  String get prefsSmsBookings;

  /// Channel chip.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get prefsEmail;

  /// Quiet hours row and sheet title.
  ///
  /// In en, this message translates to:
  /// **'Quiet hours'**
  String get prefsQuietHours;

  /// Quiet hours window.
  ///
  /// In en, this message translates to:
  /// **'{start} – {end}'**
  String prefsQuietRange(String start, String end);

  /// Quiet hours are off.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get prefsQuietOff;

  /// Quiet hours explanation.
  ///
  /// In en, this message translates to:
  /// **'No phone notifications arrive in this window, apart from sign-in codes.'**
  String get prefsQuietSheetBody;

  /// Quiet hours switch.
  ///
  /// In en, this message translates to:
  /// **'Use quiet hours'**
  String get prefsQuietUse;

  /// Quiet hours start.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get prefsQuietFrom;

  /// Quiet hours end.
  ///
  /// In en, this message translates to:
  /// **'Until'**
  String get prefsQuietUntil;

  /// Save button.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get prefsSave;

  /// Note on messages that cannot be turned off (D-42).
  ///
  /// In en, this message translates to:
  /// **'Sign-in codes, receipts and changes to your bookings are always sent.'**
  String get prefsAlwaysSent;

  /// A preference did not save.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t save that change. Please try again.'**
  String get prefsSaveFailed;

  /// Preferences failed to load.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t load your preferences'**
  String get prefsErrorTitle;

  /// Centre finder title.
  ///
  /// In en, this message translates to:
  /// **'Centres'**
  String get centresTitle;

  /// Search field hint.
  ///
  /// In en, this message translates to:
  /// **'City or centre'**
  String get centresSearchHint;

  /// Search field label for screen readers.
  ///
  /// In en, this message translates to:
  /// **'Search centres'**
  String get centresSearchLabel;

  /// Clear the search field.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get centresClearSearch;

  /// Map view chip.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get centresViewMap;

  /// List view chip.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get centresViewList;

  /// Filters chip.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get centresFilters;

  /// Filters chip with the number in use.
  ///
  /// In en, this message translates to:
  /// **'Filters · {count}'**
  String centresFiltersCount(int count);

  /// Button: sort by my location.
  ///
  /// In en, this message translates to:
  /// **'Near me'**
  String get centresNearMe;

  /// Sort note.
  ///
  /// In en, this message translates to:
  /// **'Sorted by distance from you'**
  String get centresSortedByDistance;

  /// Sort note without location.
  ///
  /// In en, this message translates to:
  /// **'Sorted by country and city'**
  String get centresSortedByPlace;

  /// Badge on the person’s own centre.
  ///
  /// In en, this message translates to:
  /// **'My centre'**
  String get centresMyCentre;

  /// Distance.
  ///
  /// In en, this message translates to:
  /// **'{distance} km'**
  String centresKm(String distance);

  /// Distance on the map card.
  ///
  /// In en, this message translates to:
  /// **'{distance} km away'**
  String centresKmAway(String distance);

  /// Next gathering on the map card.
  ///
  /// In en, this message translates to:
  /// **'Next: {title}, {when}'**
  String centresNext(String title, String when);

  /// Open a centre from the map card.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get centresOpen;

  /// Map marker for the person.
  ///
  /// In en, this message translates to:
  /// **'You are here'**
  String get centresYouAreHere;

  /// Map with no centres to place.
  ///
  /// In en, this message translates to:
  /// **'None of these centres has a place on the map yet. Try the list.'**
  String get centresMapNoPins;

  /// No centres match.
  ///
  /// In en, this message translates to:
  /// **'No centres match'**
  String get centresEmptyTitle;

  /// No centres match.
  ///
  /// In en, this message translates to:
  /// **'Try another city, or clear the filters.'**
  String get centresEmptyBody;

  /// Clear the filters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get centresClearFilters;

  /// Finder failed to load.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t load the centres'**
  String get centresErrorTitle;

  /// Fallback to the website (D-95).
  ///
  /// In en, this message translates to:
  /// **'Find a centre on the website'**
  String get centresErrorWebsite;

  /// Search section.
  ///
  /// In en, this message translates to:
  /// **'Centres'**
  String get centresSearchCentres;

  /// Search section.
  ///
  /// In en, this message translates to:
  /// **'Cities'**
  String get centresSearchCities;

  /// Search section.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get centresSearchRecent;

  /// Number of centres in a city.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 centre} other{{count} centres}}'**
  String centresCityCount(int count);

  /// No centre nearby card.
  ///
  /// In en, this message translates to:
  /// **'No centre near you?'**
  String get centresNoneNearTitle;

  /// No centre nearby card.
  ///
  /// In en, this message translates to:
  /// **'Join the online sittings, or tell us where you are and we’ll put you in touch.'**
  String get centresNoneNearBody;

  /// Link to the foundation.
  ///
  /// In en, this message translates to:
  /// **'Contact the foundation'**
  String get centresContactFoundation;

  /// Location primer title.
  ///
  /// In en, this message translates to:
  /// **'Find centres near you'**
  String get centresLocationPrimerTitle;

  /// Location primer body (D-272).
  ///
  /// In en, this message translates to:
  /// **'JCF uses your approximate location once to sort centres by distance. It isn’t stored.'**
  String get centresLocationPrimerBody;

  /// Location primer: continue.
  ///
  /// In en, this message translates to:
  /// **'Use my location'**
  String get centresLocationAllow;

  /// Location primer: decline.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get centresNotNow;

  /// Location refused.
  ///
  /// In en, this message translates to:
  /// **'Location is off for JCF. Centres stay sorted by country and city.'**
  String get centresLocationDenied;

  /// Open phone settings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get centresLocationOpenSettings;

  /// Location services off.
  ///
  /// In en, this message translates to:
  /// **'Location services are off on this phone.'**
  String get centresLocationServiceOff;

  /// Location lookup failed.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t find your location. Try again in a moment.'**
  String get centresLocationFailed;

  /// Filters sheet title (14.4).
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get centresFiltersTitle;

  /// Clear all filters.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get centresClear;

  /// Filter group.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get centresCountry;

  /// Filter group.
  ///
  /// In en, this message translates to:
  /// **'Kind of place'**
  String get centresKindLabel;

  /// Kind of place.
  ///
  /// In en, this message translates to:
  /// **'Centre'**
  String get centresKindCentre;

  /// Kind of place.
  ///
  /// In en, this message translates to:
  /// **'Home circle'**
  String get centresKindHomeCircle;

  /// Kind of place.
  ///
  /// In en, this message translates to:
  /// **'Retreat house'**
  String get centresKindRetreat;

  /// Filter group.
  ///
  /// In en, this message translates to:
  /// **'Meets on'**
  String get centresMeetsOn;

  /// Meeting days.
  ///
  /// In en, this message translates to:
  /// **'Weekdays'**
  String get centresWeekdays;

  /// Meeting days.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get centresSaturday;

  /// Meeting days.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get centresSunday;

  /// Accessibility fact.
  ///
  /// In en, this message translates to:
  /// **'Wheelchair access'**
  String get centresWheelchair;

  /// Centre fact.
  ///
  /// In en, this message translates to:
  /// **'Children’s programme'**
  String get centresChildren;

  /// Apply filters with the result count.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No centres} =1{Show 1 centre} other{Show {count} centres}}'**
  String centresShowCount(int count);

  /// Centre could not be opened.
  ///
  /// In en, this message translates to:
  /// **'This centre isn’t available.'**
  String get centreNotFound;

  /// Action: directions.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get centreDirections;

  /// Action: call.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get centreCall;

  /// Action: follow the centre.
  ///
  /// In en, this message translates to:
  /// **'Follow'**
  String get centreFollow;

  /// The centre is followed.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get centreFollowing;

  /// Guest tried to follow.
  ///
  /// In en, this message translates to:
  /// **'Sign in to follow centres.'**
  String get centreFollowSignIn;

  /// Snackbar after following.
  ///
  /// In en, this message translates to:
  /// **'You follow {name}'**
  String centreFollowed(String name);

  /// Snackbar after unfollowing.
  ///
  /// In en, this message translates to:
  /// **'You no longer follow {name}'**
  String centreUnfollowed(String name);

  /// Eyebrow: next gathering.
  ///
  /// In en, this message translates to:
  /// **'Next sitting'**
  String get centreNextSitting;

  /// Next gathering with its time.
  ///
  /// In en, this message translates to:
  /// **'{title} · {when}'**
  String centreNextSittingLine(String title, String when);

  /// Link to service times.
  ///
  /// In en, this message translates to:
  /// **'All service times'**
  String get centreAllTimes;

  /// First-visit note title.
  ///
  /// In en, this message translates to:
  /// **'Your first visit'**
  String get centreFirstVisit;

  /// Home circles hide the address (D-45).
  ///
  /// In en, this message translates to:
  /// **'A home circle meets at a member’s home. Contact the centre for the address.'**
  String get centreHomeCircleNote;

  /// Row: the centre’s events.
  ///
  /// In en, this message translates to:
  /// **'What’s on'**
  String get centreEvents;

  /// Upcoming events count.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No upcoming events} =1{1 upcoming event} other{{count} upcoming events}}'**
  String centreEventsCount(int count);

  /// Service times title (14.6).
  ///
  /// In en, this message translates to:
  /// **'Service times'**
  String get centreTimesTitle;

  /// Service times subtitle.
  ///
  /// In en, this message translates to:
  /// **'{centre} · local time'**
  String centreTimesSub(String centre);

  /// No service times.
  ///
  /// In en, this message translates to:
  /// **'No regular times yet'**
  String get centreTimesEmpty;

  /// No service times.
  ///
  /// In en, this message translates to:
  /// **'Ask the centre when it meets.'**
  String get centreTimesEmptyBody;

  /// Service time badge.
  ///
  /// In en, this message translates to:
  /// **'On now'**
  String get centreOnNow;

  /// Service time badge.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get centreToday;

  /// Service time badge.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get centreTomorrow;

  /// Service time badge.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Next in 1 day} other{Next in {count} days}}'**
  String centreNextInDays(int count);

  /// Service time badge.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get centreWeekly;

  /// Duration.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String centreMinutes(int count);

  /// Who may come.
  ///
  /// In en, this message translates to:
  /// **'Everyone welcome'**
  String get centreAudienceEveryone;

  /// Who may come.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get centreAudienceMembers;

  /// Who may come.
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get centreAudienceStudents;

  /// Contact page title (14.7).
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get centreContactTitle;

  /// Contact row label.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get centrePhone;

  /// Contact row label and action.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get centreEmail;

  /// Contact row label.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get centreAddress;

  /// Copy the address.
  ///
  /// In en, this message translates to:
  /// **'Copy address'**
  String get centreCopyAddress;

  /// Snackbar after copying.
  ///
  /// In en, this message translates to:
  /// **'Address copied'**
  String get centreAddressCopied;

  /// Section: community groups.
  ///
  /// In en, this message translates to:
  /// **'Community groups'**
  String get centreGroups;

  /// Group link.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp group'**
  String get centreWhatsapp;

  /// Group link.
  ///
  /// In en, this message translates to:
  /// **'Telegram'**
  String get centreTelegram;

  /// Privacy note on group links.
  ///
  /// In en, this message translates to:
  /// **'Group links are run by the centre. Joining shares your phone number with the group.'**
  String get centreGroupsNote;

  /// Guests cannot see group links (D-48).
  ///
  /// In en, this message translates to:
  /// **'Sign in to see the centre’s community groups.'**
  String get centreGroupsSignIn;

  /// Office hours.
  ///
  /// In en, this message translates to:
  /// **'Office hours: {days}, {opens} – {closes}.'**
  String centreOfficeHours(String days, String opens, String closes);

  /// Office hours note.
  ///
  /// In en, this message translates to:
  /// **'Outside these times, please send an email.'**
  String get centreOfficeOutside;

  /// Centre has no contact details.
  ///
  /// In en, this message translates to:
  /// **'This centre hasn’t added contact details yet.'**
  String get centreNoContact;

  /// An external app could not open.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open that. Please try again.'**
  String get centreOpenFailed;

  /// Directions sheet title (14.8).
  ///
  /// In en, this message translates to:
  /// **'Directions to {name}'**
  String centreDirectionsTo(String name);

  /// Map app.
  ///
  /// In en, this message translates to:
  /// **'Google Maps'**
  String get centreGoogleMaps;

  /// Map app.
  ///
  /// In en, this message translates to:
  /// **'Apple Maps'**
  String get centreAppleMaps;

  /// Map app.
  ///
  /// In en, this message translates to:
  /// **'Waze'**
  String get centreWaze;

  /// Remember the chosen map app.
  ///
  /// In en, this message translates to:
  /// **'Always use this app'**
  String get centreAlwaysUseApp;

  /// Call sheet title (14.9).
  ///
  /// In en, this message translates to:
  /// **'Call {name}?'**
  String centreCallTitle(String name);

  /// Office closed now.
  ///
  /// In en, this message translates to:
  /// **'The office is closed now.'**
  String get centreOfficeClosed;

  /// Office closed, with when it opens.
  ///
  /// In en, this message translates to:
  /// **'The office is closed now. It opens {when}.'**
  String centreOfficeClosedNext(String when);

  /// Call sheet: email instead.
  ///
  /// In en, this message translates to:
  /// **'Send an email instead'**
  String get centreEmailInstead;

  /// Call sheet: call anyway.
  ///
  /// In en, this message translates to:
  /// **'Call anyway'**
  String get centreCallAnyway;

  /// Cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get centreCancel;

  /// Follow card (14.10).
  ///
  /// In en, this message translates to:
  /// **'Follow this centre'**
  String get centreFollowCardTitle;

  /// Follow card (14.10).
  ///
  /// In en, this message translates to:
  /// **'Get its news and changes to times'**
  String get centreFollowCardBody;

  /// Groups directory title (15.1).
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get grpTitle;

  /// My groups page title (15.8).
  ///
  /// In en, this message translates to:
  /// **'My groups'**
  String get grpMineTitle;

  /// Guest page: groups need an account.
  ///
  /// In en, this message translates to:
  /// **'Sign in to join a group'**
  String get grpSignInTitle;

  /// Guest page body for groups.
  ///
  /// In en, this message translates to:
  /// **'Groups are for JCF members and students. Sign in to see them and ask to join.'**
  String get grpSignInBody;

  /// Groups could not load.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load groups. Check your connection.'**
  String get grpLoadError;

  /// Group no longer available.
  ///
  /// In en, this message translates to:
  /// **'This group is no longer available.'**
  String get grpNotFound;

  /// Search field hint and search button label (15.2).
  ///
  /// In en, this message translates to:
  /// **'Search groups'**
  String get grpSearchHint;

  /// Type chip: all groups.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get grpKindAll;

  /// Group type.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get grpKindStudy;

  /// Group type.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get grpKindService;

  /// Group type.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get grpKindMusic;

  /// Group type.
  ///
  /// In en, this message translates to:
  /// **'Prayer'**
  String get grpKindPrayer;

  /// Group type.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get grpKindOther;

  /// Where a group meets: online.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get grpOnline;

  /// Weekly rhythm, e.g. "Every Wednesday".
  ///
  /// In en, this message translates to:
  /// **'Every {day}'**
  String grpEvery(String day);

  /// Card badge: you are a member.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get grpStatusMember;

  /// Card badge: request sent.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get grpStatusRequested;

  /// Badge: declined request.
  ///
  /// In en, this message translates to:
  /// **'Not accepted this time'**
  String get grpStatusNotAccepted;

  /// Card badge: group full.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get grpStatusFull;

  /// Card badge: open to request.
  ///
  /// In en, this message translates to:
  /// **'Open to request'**
  String get grpStatusOpen;

  /// Badge: request waiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get grpStatusWaiting;

  /// Places left in a group.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 place left} other{{count} places left}}'**
  String grpPlacesLeft(int count);

  /// When a request was sent.
  ///
  /// In en, this message translates to:
  /// **'Sent {date}'**
  String grpSentOn(String date);

  /// Members of capacity, e.g. "16 of 20".
  ///
  /// In en, this message translates to:
  /// **'{count} of {capacity}'**
  String grpMembersOf(int count, int capacity);

  /// Number of members.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 member} other{{count} members}}'**
  String grpMemberCount(int count);

  /// Directory card: my groups count (15.1).
  ///
  /// In en, this message translates to:
  /// **'My groups ({count})'**
  String grpMineCount(int count);

  /// Directory card: waiting requests.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 request waiting} other{{count} requests waiting}}'**
  String grpRequestsWaiting(int count);

  /// Accessibility hint on an active filter chip.
  ///
  /// In en, this message translates to:
  /// **'Double tap to remove this filter'**
  String get grpRemoveFilter;

  /// Chip opening the filter sheet (15.2).
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get grpAddFilter;

  /// Filter: meets on weekdays.
  ///
  /// In en, this message translates to:
  /// **'Weekdays'**
  String get grpWeekdays;

  /// Filter: meets on weekends.
  ///
  /// In en, this message translates to:
  /// **'Weekends'**
  String get grpWeekends;

  /// Active filter chip: has places.
  ///
  /// In en, this message translates to:
  /// **'Has places'**
  String get grpHasPlaces;

  /// Number of groups shown.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 group} other{{count} groups}}'**
  String grpResultCount(int count);

  /// No groups exist yet.
  ///
  /// In en, this message translates to:
  /// **'No groups yet. Staff will add them soon.'**
  String get grpEmpty;

  /// No group matches the filters.
  ///
  /// In en, this message translates to:
  /// **'No groups match. Try fewer filters.'**
  String get grpNoMatch;

  /// Filter sheet title.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get grpFiltersTitle;

  /// Filter sheet section.
  ///
  /// In en, this message translates to:
  /// **'Centre'**
  String get grpFilterCentre;

  /// Filter sheet section.
  ///
  /// In en, this message translates to:
  /// **'Meets on'**
  String get grpFilterMeets;

  /// Filter switch.
  ///
  /// In en, this message translates to:
  /// **'Only groups with places'**
  String get grpOnlyWithPlaces;

  /// Filter sheet button.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Show 1 group} other{Show {count} groups}}'**
  String grpShowCount(int count);

  /// My groups section (15.8).
  ///
  /// In en, this message translates to:
  /// **'Member of'**
  String get grpMemberOf;

  /// My groups section: requests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get grpRequests;

  /// Request badge with date.
  ///
  /// In en, this message translates to:
  /// **'Waiting · sent {date}'**
  String grpWaitingSent(String date);

  /// My groups empty.
  ///
  /// In en, this message translates to:
  /// **'You’re not in a group yet'**
  String get grpMineEmpty;

  /// My groups empty body.
  ///
  /// In en, this message translates to:
  /// **'Find one that suits you and ask to join.'**
  String get grpMineEmptyBody;

  /// Button to the directory.
  ///
  /// In en, this message translates to:
  /// **'Find more groups'**
  String get grpFindMore;

  /// Detail button: open your request.
  ///
  /// In en, this message translates to:
  /// **'See your request'**
  String get grpSeeRequest;

  /// Detail button (15.3).
  ///
  /// In en, this message translates to:
  /// **'Ask to join'**
  String get grpAskToJoin;

  /// Snackbar: follow on.
  ///
  /// In en, this message translates to:
  /// **'We’ll tell you when a place opens.'**
  String get grpWatchOn;

  /// Snackbar: follow off.
  ///
  /// In en, this message translates to:
  /// **'You won’t be told about places.'**
  String get grpWatchOff;

  /// Full badge with counts (15.10).
  ///
  /// In en, this message translates to:
  /// **'Full · {count} of {capacity}'**
  String grpFullOf(int count, int capacity);

  /// Full group card title.
  ///
  /// In en, this message translates to:
  /// **'This group is full right now'**
  String get grpFullTitle;

  /// Full group card body.
  ///
  /// In en, this message translates to:
  /// **'When a place opens, staff may add more members. Follow it and we’ll tell you.'**
  String get grpFullBody;

  /// Note: following a full group.
  ///
  /// In en, this message translates to:
  /// **'We’ll tell you once when a place opens.'**
  String get grpWatching;

  /// Stop following a full group.
  ///
  /// In en, this message translates to:
  /// **'Stop telling me'**
  String get grpStopWatching;

  /// Follow a full group (15.10).
  ///
  /// In en, this message translates to:
  /// **'Tell me when a place opens'**
  String get grpWatch;

  /// Section: similar groups (15.10).
  ///
  /// In en, this message translates to:
  /// **'Similar groups with places'**
  String get grpSimilar;

  /// Stat label (15.3).
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get grpMembersLabel;

  /// Stat label (15.3).
  ///
  /// In en, this message translates to:
  /// **'Led by'**
  String get grpLedBy;

  /// Detail note (15.3).
  ///
  /// In en, this message translates to:
  /// **'A leader reads each request and usually replies within a week.'**
  String get grpLeaderReplies;

  /// Calendar could not open.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open your calendar.'**
  String get grpCalendarFailed;

  /// Link could not open.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open that. Please try again.'**
  String get grpOpenFailed;

  /// Group options button (15.9).
  ///
  /// In en, this message translates to:
  /// **'Group options'**
  String get grpOptions;

  /// Member since a month.
  ///
  /// In en, this message translates to:
  /// **'Member since {month}'**
  String grpMemberSince(String month);

  /// Card eyebrow (15.9).
  ///
  /// In en, this message translates to:
  /// **'Next meeting'**
  String get grpNextMeeting;

  /// No meeting time set.
  ///
  /// In en, this message translates to:
  /// **'The leader will share the next date.'**
  String get grpNoNextMeeting;

  /// Button (15.9).
  ///
  /// In en, this message translates to:
  /// **'Add to calendar'**
  String get grpAddToCalendar;

  /// Leader note eyebrow with date.
  ///
  /// In en, this message translates to:
  /// **'From the leader · {date}'**
  String grpFromLeader(String date);

  /// Leader note label without date.
  ///
  /// In en, this message translates to:
  /// **'From the leader'**
  String get grpFromLeaderPlain;

  /// Button: the group chat.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp group'**
  String get grpWhatsApp;

  /// Button and page: members list.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get grpMembersButton;

  /// Privacy line (D-52).
  ///
  /// In en, this message translates to:
  /// **'Only the members’ first names and centres are shown to each other.'**
  String get grpMembersPrivacy;

  /// Join sheet title (15.4).
  ///
  /// In en, this message translates to:
  /// **'Join {name}?'**
  String grpJoinTitle(String name);

  /// Join sheet line.
  ///
  /// In en, this message translates to:
  /// **'The leader sees your name and centre'**
  String get grpJoinSeesName;

  /// Join sheet line.
  ///
  /// In en, this message translates to:
  /// **'You’ll hear back in the app, usually within a week'**
  String get grpJoinHearBack;

  /// Join sheet line.
  ///
  /// In en, this message translates to:
  /// **'You can withdraw while it’s waiting'**
  String get grpJoinWithdraw;

  /// Label for the note to the leader.
  ///
  /// In en, this message translates to:
  /// **'Your note'**
  String get grpYourNote;

  /// Join sheet: add a note.
  ///
  /// In en, this message translates to:
  /// **'+ Add a note to the leader (optional)'**
  String get grpAddNote;

  /// Join sheet: edit the note.
  ///
  /// In en, this message translates to:
  /// **'Edit your note'**
  String get grpEditNote;

  /// Join sheet button.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get grpSendRequest;

  /// Note page title (15.5).
  ///
  /// In en, this message translates to:
  /// **'Note to the leader'**
  String get grpNoteTitle;

  /// Done button.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get grpDone;

  /// Note page intro.
  ///
  /// In en, this message translates to:
  /// **'Say a little about yourself or why you’d like to join. Keep it short.'**
  String get grpNoteIntro;

  /// Note field hint.
  ///
  /// In en, this message translates to:
  /// **'Write your note'**
  String get grpNoteHint;

  /// Note privacy line.
  ///
  /// In en, this message translates to:
  /// **'Seen only by the group’s leaders'**
  String get grpNoteSeenBy;

  /// Character counter.
  ///
  /// In en, this message translates to:
  /// **'{count} / {max}'**
  String grpCounter(int count, int max);

  /// Label before idea chips.
  ///
  /// In en, this message translates to:
  /// **'Ideas'**
  String get grpIdeas;

  /// Idea chip text added to the note.
  ///
  /// In en, this message translates to:
  /// **'I’m new to JCF.'**
  String get grpIdeaNew;

  /// Idea chip text added to the note.
  ///
  /// In en, this message translates to:
  /// **'A friend invited me.'**
  String get grpIdeaFriend;

  /// Idea chip text added to the note.
  ///
  /// In en, this message translates to:
  /// **'I can help lead.'**
  String get grpIdeaHelp;

  /// Sent page button (15.6).
  ///
  /// In en, this message translates to:
  /// **'See my groups'**
  String get grpSeeMine;

  /// Sent page button.
  ///
  /// In en, this message translates to:
  /// **'Keep browsing'**
  String get grpKeepBrowsing;

  /// Sent page title.
  ///
  /// In en, this message translates to:
  /// **'Request sent'**
  String get grpSentTitle;

  /// Sent page body.
  ///
  /// In en, this message translates to:
  /// **'The leaders of {name} will look at it soon. We’ll let you know their answer here in the app.'**
  String grpSentBody(String name);

  /// Request page title (15.7).
  ///
  /// In en, this message translates to:
  /// **'Your request'**
  String get grpRequestTitle;

  /// Snackbar after withdrawing.
  ///
  /// In en, this message translates to:
  /// **'Request withdrawn.'**
  String get grpWithdrawn;

  /// Withdraw request button.
  ///
  /// In en, this message translates to:
  /// **'Withdraw request'**
  String get grpWithdraw;

  /// Declined page button (15.11).
  ///
  /// In en, this message translates to:
  /// **'Ask again'**
  String get grpAskAgain;

  /// Button to the group page.
  ///
  /// In en, this message translates to:
  /// **'Open the group'**
  String get grpOpenGroup;

  /// Badge: request waiting (15.7).
  ///
  /// In en, this message translates to:
  /// **'Waiting for the leader'**
  String get grpWaitingLeader;

  /// Request step.
  ///
  /// In en, this message translates to:
  /// **'Request sent'**
  String get grpStepSent;

  /// Request step.
  ///
  /// In en, this message translates to:
  /// **'Leader is reviewing'**
  String get grpStepReviewing;

  /// Request step detail.
  ///
  /// In en, this message translates to:
  /// **'Usually within a week'**
  String get grpStepReviewingWhen;

  /// Request step: accepted.
  ///
  /// In en, this message translates to:
  /// **'You’re in'**
  String get grpStepIn;

  /// Request step detail.
  ///
  /// In en, this message translates to:
  /// **'We’ll notify you'**
  String get grpStepInWhen;

  /// Declined reassurance (15.11).
  ///
  /// In en, this message translates to:
  /// **'This isn’t a judgement of you. Leaders decline for practical reasons such as level, size or timing.'**
  String get grpDeclinedKind;

  /// Section on the declined page.
  ///
  /// In en, this message translates to:
  /// **'You might like'**
  String get grpYouMightLike;

  /// No request exists.
  ///
  /// In en, this message translates to:
  /// **'You haven’t asked to join this group.'**
  String get grpNoRequest;

  /// Leave sheet title (15.12).
  ///
  /// In en, this message translates to:
  /// **'Leave {name}?'**
  String grpLeaveTitle(String name);

  /// Leave sheet line.
  ///
  /// In en, this message translates to:
  /// **'You’ll stop getting the group’s messages and meeting reminders.'**
  String get grpLeaveStop;

  /// Leave sheet line.
  ///
  /// In en, this message translates to:
  /// **'Your place may go to someone who is waiting.'**
  String get grpLeavePlace;

  /// Leave sheet line.
  ///
  /// In en, this message translates to:
  /// **'To come back, you’d ask to join again.'**
  String get grpLeaveBack;

  /// Leave sheet note.
  ///
  /// In en, this message translates to:
  /// **'The WhatsApp group is separate. Leave it in WhatsApp if you want to.'**
  String get grpLeaveWhatsApp;

  /// Leave button.
  ///
  /// In en, this message translates to:
  /// **'Leave group'**
  String get grpLeave;

  /// Keep membership.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get grpStay;

  /// Snackbar after leaving.
  ///
  /// In en, this message translates to:
  /// **'You left {name}.'**
  String grpLeft(String name);

  /// Members list for non-members.
  ///
  /// In en, this message translates to:
  /// **'Only members can see who’s in this group.'**
  String get grpMembersOnly;

  /// Your own row in the members list.
  ///
  /// In en, this message translates to:
  /// **'{name} (you)'**
  String grpMemberYou(String name);

  /// Refusal: full.
  ///
  /// In en, this message translates to:
  /// **'This group has just filled up.'**
  String get grpErrorFull;

  /// Refusal: already a member.
  ///
  /// In en, this message translates to:
  /// **'You’re already a member of this group.'**
  String get grpErrorAlreadyMember;

  /// Refusal: already requested.
  ///
  /// In en, this message translates to:
  /// **'Your request is already with the leader.'**
  String get grpErrorAlreadyRequested;

  /// Generic failure.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get grpErrorGeneric;

  /// Volunteering home title (16.1).
  ///
  /// In en, this message translates to:
  /// **'Volunteering'**
  String get volTitle;

  /// Home intro (16.1).
  ///
  /// In en, this message translates to:
  /// **'Give your time to the centres, the farm and the retreats.'**
  String get volIntro;

  /// Guest page: volunteering needs an account.
  ///
  /// In en, this message translates to:
  /// **'Sign in to volunteer'**
  String get volSignInTitle;

  /// Guest page body (D-55).
  ///
  /// In en, this message translates to:
  /// **'Signing up for shifts is for JCF members and students. New to JCF? The website’s volunteer form is open to everyone.'**
  String get volSignInBody;

  /// Hero stat label.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get volThisYear;

  /// Hero stat label.
  ///
  /// In en, this message translates to:
  /// **'Next shift'**
  String get volNextShift;

  /// No next shift.
  ///
  /// In en, this message translates to:
  /// **'None yet'**
  String get volNone;

  /// Total hours, e.g. "38 hours".
  ///
  /// In en, this message translates to:
  /// **'{hours} hours'**
  String volHoursLong(String hours);

  /// Hours, short, e.g. "2.5 h".
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String volHoursShort(String hours);

  /// Home section.
  ///
  /// In en, this message translates to:
  /// **'Needs help soon'**
  String get volNeedsHelpSoon;

  /// Link and chip: all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get volAll;

  /// No roles needing help soon.
  ///
  /// In en, this message translates to:
  /// **'Nothing urgent right now.'**
  String get volNothingSoon;

  /// Button to all roles.
  ///
  /// In en, this message translates to:
  /// **'See all ways to help'**
  String get volSeeAllRoles;

  /// Button and page title (16.6).
  ///
  /// In en, this message translates to:
  /// **'My activities'**
  String get volMyActivities;

  /// Button and page title (16.8).
  ///
  /// In en, this message translates to:
  /// **'Log hours'**
  String get volLogHours;

  /// Opportunities page title (16.2).
  ///
  /// In en, this message translates to:
  /// **'Opportunities'**
  String get volOpportunities;

  /// Category.
  ///
  /// In en, this message translates to:
  /// **'Retreat'**
  String get volCatRetreat;

  /// Category.
  ///
  /// In en, this message translates to:
  /// **'Farm'**
  String get volCatFarm;

  /// Category.
  ///
  /// In en, this message translates to:
  /// **'Centre'**
  String get volCatCentre;

  /// Category.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get volCatOnline;

  /// No roles listed.
  ///
  /// In en, this message translates to:
  /// **'No roles here yet.'**
  String get volNoRoles;

  /// Badge: role needs a coordinator’s approval.
  ///
  /// In en, this message translates to:
  /// **'Check needed'**
  String get volCheckNeeded;

  /// Badge: people needed.
  ///
  /// In en, this message translates to:
  /// **'{count} needed'**
  String volPeopleNeeded(int count);

  /// Badge: open days.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day open} other{{count} days open}}'**
  String volDaysOpen(int count);

  /// Badge: no open days.
  ///
  /// In en, this message translates to:
  /// **'No days open'**
  String get volNoDays;

  /// Detail button (16.3).
  ///
  /// In en, this message translates to:
  /// **'Choose a day'**
  String get volChooseDay;

  /// No open shifts.
  ///
  /// In en, this message translates to:
  /// **'No days open right now'**
  String get volNoDaysOpen;

  /// Detail: transport offered.
  ///
  /// In en, this message translates to:
  /// **'transport offered'**
  String get volTransportOffered;

  /// Detail: who it suits.
  ///
  /// In en, this message translates to:
  /// **'Good for anyone, no experience needed'**
  String get volGoodForAnyone;

  /// Detail: minimum age (D-60).
  ///
  /// In en, this message translates to:
  /// **'For ages {age} and up, no experience needed'**
  String volGoodForAge(int age);

  /// Note: role needs approval (D-57).
  ///
  /// In en, this message translates to:
  /// **'A coordinator confirms each sign-up for this role before it counts.'**
  String get volApprovalNote;

  /// Sign-up title (16.4).
  ///
  /// In en, this message translates to:
  /// **'Which days can you come?'**
  String get volWhichDays;

  /// Sign-up hint.
  ///
  /// In en, this message translates to:
  /// **'Choose one or more.'**
  String get volChooseOneOrMore;

  /// Shift: already signed up.
  ///
  /// In en, this message translates to:
  /// **'You’re going'**
  String get volYoureGoing;

  /// Shift: sign-up waiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get volYoureWaiting;

  /// Shift full.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get volFull;

  /// Shift with no limit.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get volOpen;

  /// Places left on a shift.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 place} other{{count} places}}'**
  String volPlaces(int count);

  /// Transport switch (16.4).
  ///
  /// In en, this message translates to:
  /// **'I need transport'**
  String get volNeedTransport;

  /// Sign-up button with nothing chosen.
  ///
  /// In en, this message translates to:
  /// **'Choose your days'**
  String get volChooseDays;

  /// Sign-up button.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Sign up for 1 day} other{Sign up for {count} days}}'**
  String volSignUpFor(int count);

  /// Confirmation title (16.5).
  ///
  /// In en, this message translates to:
  /// **'Thank you'**
  String get volThanks;

  /// Confirmation title with first name.
  ///
  /// In en, this message translates to:
  /// **'Thank you, {name}'**
  String volThanksName(String name);

  /// Confirmation body: confirmed days.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You’re down for one day.} other{You’re down for {count} days.}}'**
  String volDownFor(int count);

  /// Confirmation body: coordinator.
  ///
  /// In en, this message translates to:
  /// **'{name} will see you there.'**
  String volSeeYouThere(String name);

  /// Confirmation body: waiting sign-ups.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The coordinator will confirm your day soon; we’ll let you know.} other{The coordinator will confirm your {count} days soon; we’ll let you know.}}'**
  String volWaitingConfirm(int count);

  /// Reminder note (D-287).
  ///
  /// In en, this message translates to:
  /// **'We’ll remind you the day before.'**
  String get volRemindDayBefore;

  /// Confirmation without rows.
  ///
  /// In en, this message translates to:
  /// **'See your shifts in My activities.'**
  String get volSeeActivities;

  /// Time zone note (D-270).
  ///
  /// In en, this message translates to:
  /// **'Times are shown in your phone’s time zone.'**
  String get volPhoneTime;

  /// Add shifts to calendar.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Add to calendar} other{Add all {count} to calendar}}'**
  String volAddToCalendar(int count);

  /// Done button.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get volDone;

  /// Calendar could not open.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open your calendar.'**
  String get volCalendarFailed;

  /// My activities button.
  ///
  /// In en, this message translates to:
  /// **'Find more ways to help'**
  String get volFindMore;

  /// Tab: coming up.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get volComingUp;

  /// Tab with count.
  ///
  /// In en, this message translates to:
  /// **'Coming up ({count})'**
  String volComingUpCount(int count);

  /// Tab: past shifts.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get volDoneTab;

  /// No upcoming shifts.
  ///
  /// In en, this message translates to:
  /// **'No shifts coming up.'**
  String get volNoUpcoming;

  /// No past shifts.
  ///
  /// In en, this message translates to:
  /// **'No past shifts yet.'**
  String get volNoPast;

  /// Sign-up status.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get volStatusConfirmed;

  /// Sign-up status.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the coordinator'**
  String get volStatusWaiting;

  /// Sign-up status.
  ///
  /// In en, this message translates to:
  /// **'Not confirmed'**
  String get volStatusDeclined;

  /// Sign-up status.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get volStatusCancelled;

  /// Shift page title (16.7).
  ///
  /// In en, this message translates to:
  /// **'Your shift'**
  String get volYourShift;

  /// Cancel button (16.7).
  ///
  /// In en, this message translates to:
  /// **'I can’t come'**
  String get volCantCome;

  /// Cancel dialog title.
  ///
  /// In en, this message translates to:
  /// **'Can’t come?'**
  String get volCantComeTitle;

  /// Cancel dialog body.
  ///
  /// In en, this message translates to:
  /// **'Your place will go to someone else. Thank you for letting us know.'**
  String get volCantComeBody;

  /// Cancel dialog: keep.
  ///
  /// In en, this message translates to:
  /// **'Keep my place'**
  String get volKeepMyPlace;

  /// Cancel dialog: confirm.
  ///
  /// In en, this message translates to:
  /// **'Free my place'**
  String get volFreePlace;

  /// Snackbar after cancelling.
  ///
  /// In en, this message translates to:
  /// **'Done. Your place is free for someone else.'**
  String get volCancelled;

  /// Shift waiting for approval.
  ///
  /// In en, this message translates to:
  /// **'The coordinator hasn’t confirmed this day yet. We’ll let you know.'**
  String get volPendingNote;

  /// Hours recorded for a shift.
  ///
  /// In en, this message translates to:
  /// **'{hours} hours recorded. Thank you.'**
  String volHoursRecorded(String hours);

  /// Shift note eyebrow.
  ///
  /// In en, this message translates to:
  /// **'This time'**
  String get volThisTime;

  /// What to bring eyebrow.
  ///
  /// In en, this message translates to:
  /// **'Bring'**
  String get volBring;

  /// Transport row detail.
  ///
  /// In en, this message translates to:
  /// **'A seat is kept for you'**
  String get volSeatSaved;

  /// Map link.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get volMap;

  /// Call link.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get volCall;

  /// Log hours field (16.8).
  ///
  /// In en, this message translates to:
  /// **'What did you do?'**
  String get volWhatDidYouDo;

  /// Log hours field hint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Sunday welcome team'**
  String get volWhatHint;

  /// Log hours field required.
  ///
  /// In en, this message translates to:
  /// **'Say what you did.'**
  String get volWhatRequired;

  /// Date label.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get volDate;

  /// Hours label.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get volHoursLabel;

  /// Stepper: fewer hours.
  ///
  /// In en, this message translates to:
  /// **'Fewer hours'**
  String get volFewerHours;

  /// Stepper: more hours.
  ///
  /// In en, this message translates to:
  /// **'More hours'**
  String get volMoreHours;

  /// Note field label.
  ///
  /// In en, this message translates to:
  /// **'A short note (optional)'**
  String get volNoteOptional;

  /// Note field hint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Welcomed newcomers and set up chairs'**
  String get volNoteHint;

  /// Log hours note.
  ///
  /// In en, this message translates to:
  /// **'A coordinator will confirm these hours. Shifts you signed up for in the app are recorded automatically.'**
  String get volHoursConfirmNote;

  /// Log hours button.
  ///
  /// In en, this message translates to:
  /// **'Send for confirmation'**
  String get volSendForConfirmation;

  /// Snackbar after logging.
  ///
  /// In en, this message translates to:
  /// **'Sent. They’ll count once confirmed.'**
  String get volHoursSent;

  /// Hours page title (16.9).
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get volHoursTitle;

  /// Summary label with year.
  ///
  /// In en, this message translates to:
  /// **'Your service in {year}'**
  String volYourService(int year);

  /// History section.
  ///
  /// In en, this message translates to:
  /// **'Waiting for confirmation'**
  String get volWaitingForConfirmation;

  /// No hours yet.
  ///
  /// In en, this message translates to:
  /// **'No hours this year yet'**
  String get volNoHours;

  /// No hours body.
  ///
  /// In en, this message translates to:
  /// **'Shifts you sign up for are recorded when the coordinator marks them done.'**
  String get volNoHoursBody;

  /// History footer.
  ///
  /// In en, this message translates to:
  /// **'Hours waiting for confirmation aren’t counted in totals yet.'**
  String get volWaitingNotCounted;

  /// Hours source.
  ///
  /// In en, this message translates to:
  /// **'from your shift'**
  String get volFromShift;

  /// Hours source.
  ///
  /// In en, this message translates to:
  /// **'logged by you'**
  String get volLoggedByYou;

  /// Hours badge.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get volConfirmed;

  /// Hours badge.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get volWaiting;

  /// Summary line (16.10).
  ///
  /// In en, this message translates to:
  /// **'across {days}, at {places}'**
  String volAcross(String days, String places);

  /// Days served.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String volDaysCount(int count);

  /// Places served.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 place} other{{count} places}}'**
  String volPlacesCount(int count);

  /// Summary thank-you (16.10).
  ///
  /// In en, this message translates to:
  /// **'“Thank you for the tomatoes, the chairs and the welcome. Every hour is felt.”'**
  String get volThankYouQuote;

  /// Summary signature.
  ///
  /// In en, this message translates to:
  /// **'The JCF volunteer team'**
  String get volTeam;

  /// Could not load.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load this. Check your connection.'**
  String get volLoadError;

  /// Not found.
  ///
  /// In en, this message translates to:
  /// **'This is no longer available.'**
  String get volNotFound;

  /// Refusal: full.
  ///
  /// In en, this message translates to:
  /// **'One of those days has just filled up. Please choose again.'**
  String get volErrorFull;

  /// Refusal: minimum age.
  ///
  /// In en, this message translates to:
  /// **'This role is for older volunteers.'**
  String get volErrorTooYoung;

  /// Refusal: already signed up.
  ///
  /// In en, this message translates to:
  /// **'You’re already down for one of those days.'**
  String get volErrorAlready;

  /// Refusal: closed.
  ///
  /// In en, this message translates to:
  /// **'One of those days is no longer open.'**
  String get volErrorClosed;

  /// Refusal: started.
  ///
  /// In en, this message translates to:
  /// **'This shift has already started.'**
  String get volErrorStarted;

  /// Refusal: hours.
  ///
  /// In en, this message translates to:
  /// **'Enter between ½ and 12 hours.'**
  String get volErrorHours;

  /// Refusal: date.
  ///
  /// In en, this message translates to:
  /// **'Choose a day in the last 90 days.'**
  String get volErrorDate;

  /// Generic failure.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get volErrorGeneric;

  /// Testimonies feed title (17.1).
  ///
  /// In en, this message translates to:
  /// **'Testimonies'**
  String get tmTitle;

  /// Theme chip: all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get tmAll;

  /// Theme.
  ///
  /// In en, this message translates to:
  /// **'Peace'**
  String get tmThemePeace;

  /// Theme.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get tmThemePractice;

  /// Theme.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get tmThemeFamily;

  /// Theme.
  ///
  /// In en, this message translates to:
  /// **'Gratitude'**
  String get tmThemeGratitude;

  /// Theme.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get tmThemeOther;

  /// Feed button (17.1).
  ///
  /// In en, this message translates to:
  /// **'Share yours'**
  String get tmShareYours;

  /// My testimonies title (17.6).
  ///
  /// In en, this message translates to:
  /// **'My testimonies'**
  String get tmMineTitle;

  /// Feed empty.
  ///
  /// In en, this message translates to:
  /// **'No testimonies here yet.'**
  String get tmEmpty;

  /// Name shown for an anonymous testimony.
  ///
  /// In en, this message translates to:
  /// **'A member'**
  String get tmAMember;

  /// Detail meta: shared date.
  ///
  /// In en, this message translates to:
  /// **'shared {date}'**
  String tmSharedOn(String date);

  /// Standard note on health stories (D-62).
  ///
  /// In en, this message translates to:
  /// **'A personal experience, not medical advice.'**
  String get tmHealthNote;

  /// Could not load.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load testimonies. Check your connection.'**
  String get tmLoadError;

  /// Not available.
  ///
  /// In en, this message translates to:
  /// **'This testimony is no longer available.'**
  String get tmNotFound;

  /// Submit page title (17.3).
  ///
  /// In en, this message translates to:
  /// **'Share a testimony'**
  String get tmShareTitle;

  /// Guest: sharing needs an account (D-64).
  ///
  /// In en, this message translates to:
  /// **'Sign in to share a testimony'**
  String get tmSignInTitle;

  /// Guest body.
  ///
  /// In en, this message translates to:
  /// **'Anyone can read testimonies. Sharing your own is for JCF members and students.'**
  String get tmSignInBody;

  /// Submit button: to review.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get tmContinue;

  /// Title field.
  ///
  /// In en, this message translates to:
  /// **'A title'**
  String get tmTitleLabel;

  /// Title hint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Patience came back to our home'**
  String get tmTitleHint;

  /// Title too long.
  ///
  /// In en, this message translates to:
  /// **'Keep the title under {max} characters.'**
  String tmTitleTooLong(int max);

  /// Body field.
  ///
  /// In en, this message translates to:
  /// **'What happened?'**
  String get tmBodyLabel;

  /// Body hint.
  ///
  /// In en, this message translates to:
  /// **'Tell it in your own words'**
  String get tmBodyHint;

  /// Draft indicator.
  ///
  /// In en, this message translates to:
  /// **'Draft saved'**
  String get tmDraftSaved;

  /// Character counter.
  ///
  /// In en, this message translates to:
  /// **'{count} / {max}'**
  String tmCounter(String count, String max);

  /// Body too short.
  ///
  /// In en, this message translates to:
  /// **'Write a little more, at least a sentence or two.'**
  String get tmBodyTooShort;

  /// Theme section.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get tmThemeLabel;

  /// Photos not taken yet (D-283).
  ///
  /// In en, this message translates to:
  /// **'Photos can’t be added in the app yet. Your words are what matter.'**
  String get tmNoPhotosYet;

  /// Review page title (17.4).
  ///
  /// In en, this message translates to:
  /// **'Before you send'**
  String get tmBeforeYouSend;

  /// Review button.
  ///
  /// In en, this message translates to:
  /// **'Send for review'**
  String get tmSendForReview;

  /// Edit link.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get tmEdit;

  /// Name choice section.
  ///
  /// In en, this message translates to:
  /// **'Show my name as'**
  String get tmShowNameAs;

  /// Name option.
  ///
  /// In en, this message translates to:
  /// **'First name, initial and centre'**
  String get tmNameShortHint;

  /// Name option.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get tmNameFullHint;

  /// Name option.
  ///
  /// In en, this message translates to:
  /// **'No name shown'**
  String get tmNameNoneHint;

  /// Website consent switch.
  ///
  /// In en, this message translates to:
  /// **'Also on the JCF website'**
  String get tmAlsoWebsite;

  /// Website consent detail.
  ///
  /// In en, this message translates to:
  /// **'And in JCF’s printed materials'**
  String get tmAlsoWebsiteHint;

  /// Consent note (D-284).
  ///
  /// In en, this message translates to:
  /// **'By sending, you agree that JCF may publish this in the app as shown above. An editor reads every testimony first and may shorten it. You’ll see any changes before it goes live, and you can withdraw it at any time.'**
  String get tmConsentNote;

  /// Confirmation (17.5).
  ///
  /// In en, this message translates to:
  /// **'Thank you for sharing'**
  String get tmSentTitle;

  /// Confirmation body.
  ///
  /// In en, this message translates to:
  /// **'An editor will read it within a week. We’ll tell you when it’s published, or if we’d like to suggest a change.'**
  String get tmSentBody;

  /// Confirmation link.
  ///
  /// In en, this message translates to:
  /// **'Back to testimonies'**
  String get tmBackToFeed;

  /// My list button.
  ///
  /// In en, this message translates to:
  /// **'Share another'**
  String get tmShareAnother;

  /// My list empty.
  ///
  /// In en, this message translates to:
  /// **'You haven’t shared a testimony yet.'**
  String get tmMineEmpty;

  /// Today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get tmToday;

  /// Sent date.
  ///
  /// In en, this message translates to:
  /// **'Sent {date}'**
  String tmSentOn(String date);

  /// Status.
  ///
  /// In en, this message translates to:
  /// **'Waiting for review'**
  String get tmStatusWaiting;

  /// Status.
  ///
  /// In en, this message translates to:
  /// **'Being reviewed'**
  String get tmStatusInReview;

  /// Status: writer must answer.
  ///
  /// In en, this message translates to:
  /// **'Your answer needed'**
  String get tmStatusAnswer;

  /// Status.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get tmStatusPublished;

  /// Status.
  ///
  /// In en, this message translates to:
  /// **'Not published'**
  String get tmStatusDeclined;

  /// Status.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn'**
  String get tmStatusWithdrawn;

  /// Status line.
  ///
  /// In en, this message translates to:
  /// **'The editor suggested a shorter version.'**
  String get tmLineSuggested;

  /// Status line.
  ///
  /// In en, this message translates to:
  /// **'An editor will read it within a week.'**
  String get tmLineWaiting;

  /// Status line: published.
  ///
  /// In en, this message translates to:
  /// **'In the app · shown as {name}'**
  String tmLinePublished(String name);

  /// Status line: published with website.
  ///
  /// In en, this message translates to:
  /// **'In the app and on the website · shown as {name}'**
  String tmLinePublishedWeb(String name);

  /// Status line: declined without reason.
  ///
  /// In en, this message translates to:
  /// **'An editor decided not to publish it this time.'**
  String get tmLineDeclined;

  /// Status line.
  ///
  /// In en, this message translates to:
  /// **'You withdrew it. It isn’t shown anywhere.'**
  String get tmLineWithdrawn;

  /// My testimony page title (17.7).
  ///
  /// In en, this message translates to:
  /// **'Your testimony'**
  String get tmYourTestimony;

  /// Editor note.
  ///
  /// In en, this message translates to:
  /// **'From the editor: “{note}”'**
  String tmFromEditor(String note);

  /// Tab: suggested version.
  ///
  /// In en, this message translates to:
  /// **'Suggested'**
  String get tmSuggested;

  /// Tab: original.
  ///
  /// In en, this message translates to:
  /// **'What you wrote'**
  String get tmWhatYouWrote;

  /// Approve the edit.
  ///
  /// In en, this message translates to:
  /// **'Approve and publish'**
  String get tmApprovePublish;

  /// Keep the original.
  ///
  /// In en, this message translates to:
  /// **'Keep my version'**
  String get tmKeepMine;

  /// Withdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get tmWithdraw;

  /// Snackbar after approving.
  ///
  /// In en, this message translates to:
  /// **'Published. Thank you for sharing.'**
  String get tmPublishedNow;

  /// Snackbar after keeping original.
  ///
  /// In en, this message translates to:
  /// **'Kept your version. The editor will look again.'**
  String get tmKeptMine;

  /// Withdraw dialog title.
  ///
  /// In en, this message translates to:
  /// **'Withdraw this testimony?'**
  String get tmWithdrawTitle;

  /// Withdraw dialog body.
  ///
  /// In en, this message translates to:
  /// **'It will no longer be shown in the app or on the website.'**
  String get tmWithdrawBody;

  /// Withdraw dialog: keep.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get tmKeepIt;

  /// Snackbar after withdrawing.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn.'**
  String get tmWithdrawn;

  /// Decline reason label.
  ///
  /// In en, this message translates to:
  /// **'The editor said'**
  String get tmEditorSaid;

  /// Link to the published page.
  ///
  /// In en, this message translates to:
  /// **'See it in the app'**
  String get tmSeeInApp;

  /// Refusal: body.
  ///
  /// In en, this message translates to:
  /// **'Write between 20 and 2,000 characters.'**
  String get tmErrorBody;

  /// Refusal: title.
  ///
  /// In en, this message translates to:
  /// **'Give it a short title.'**
  String get tmErrorTitle;

  /// Refusal: closed.
  ///
  /// In en, this message translates to:
  /// **'This testimony is closed.'**
  String get tmErrorClosed;

  /// Generic failure.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get tmErrorGeneric;

  /// Give screen title (18.1) (design 18).
  ///
  /// In en, this message translates to:
  /// **'Give'**
  String get gvTitle;

  /// Give home intro (18.1) (design 18).
  ///
  /// In en, this message translates to:
  /// **'Your gifts keep the centres open, the farm growing and the teaching reaching people.'**
  String get gvHomeIntro;

  /// Button: give once (18.1) (design 18).
  ///
  /// In en, this message translates to:
  /// **'Give now'**
  String get gvGiveNow;

  /// Button: give monthly (18.1) (design 18).
  ///
  /// In en, this message translates to:
  /// **'Give monthly'**
  String get gvGiveMonthly;

  /// Section label (18.1) (design 18).
  ///
  /// In en, this message translates to:
  /// **'Featured'**
  String get gvFeatured;

  /// Section label (18.1) (design 18).
  ///
  /// In en, this message translates to:
  /// **'All causes'**
  String get gvAllCauses;

  /// Link to all causes (design 18).
  ///
  /// In en, this message translates to:
  /// **'See all ›'**
  String get gvSeeAll;

  /// General giving option (design 18).
  ///
  /// In en, this message translates to:
  /// **'Where it’s needed most'**
  String get gvNeededMost;

  /// General giving explanation (design 18).
  ///
  /// In en, this message translates to:
  /// **'The foundation decides'**
  String get gvNeededMostSub;

  /// My giving title (18.17) (design 18).
  ///
  /// In en, this message translates to:
  /// **'My giving'**
  String get gvMyGiving;

  /// Year total on Give home (design 18).
  ///
  /// In en, this message translates to:
  /// **'{amount} this year'**
  String gvThisYear(String amount);

  /// Guest note on Give home (design 18).
  ///
  /// In en, this message translates to:
  /// **'Anyone can give. Sign in to keep your giving history and receipts in one place.'**
  String get gvGuestHint;

  /// Amount raised (design 18).
  ///
  /// In en, this message translates to:
  /// **'{amount} raised'**
  String gvRaised(String amount);

  /// Progress of goal (design 18).
  ///
  /// In en, this message translates to:
  /// **'{percent}% of {goal}'**
  String gvPercentOf(int percent, String goal);

  /// Raised of goal (design 18).
  ///
  /// In en, this message translates to:
  /// **'{raised} of {goal}'**
  String gvRaisedOf(String raised, String goal);

  /// Goal reached line (design 18).
  ///
  /// In en, this message translates to:
  /// **'Goal reached · thank you'**
  String get gvGoalReached;

  /// Ongoing cause line (design 18).
  ///
  /// In en, this message translates to:
  /// **'Ongoing'**
  String get gvOngoing;

  /// Ongoing cause with impact (design 18).
  ///
  /// In en, this message translates to:
  /// **'Ongoing · {impact}'**
  String gvOngoingWith(String impact);

  /// Causes directory title (18.2) (design 18).
  ///
  /// In en, this message translates to:
  /// **'Causes'**
  String get gvCauses;

  /// Pick a cause title (design 18).
  ///
  /// In en, this message translates to:
  /// **'Where should it go?'**
  String get gvChooseCause;

  /// Filter chip: all (design 18).
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get gvAll;

  /// No causes (design 18).
  ///
  /// In en, this message translates to:
  /// **'No causes right now.'**
  String get gvNoCauses;

  /// Button on cause detail (18.3) (design 18).
  ///
  /// In en, this message translates to:
  /// **'Give to this cause'**
  String get gvGiveToCause;

  /// Givers count (design 18).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No givers yet} =1{1 giver} other{{count} givers}}'**
  String gvGiversCount(int count);

  /// Goal and givers (design 18).
  ///
  /// In en, this message translates to:
  /// **'of {goal} · {givers}'**
  String gvOfGoalGivers(String goal, String givers);

  /// Cause update label (design 18).
  ///
  /// In en, this message translates to:
  /// **'Latest update'**
  String get gvLatestUpdate;

  /// Cause update label with date (design 18).
  ///
  /// In en, this message translates to:
  /// **'Latest update · {date}'**
  String gvLatestUpdateOn(String date);

  /// Step counter (design 18).
  ///
  /// In en, this message translates to:
  /// **'{step} of {total}'**
  String gvStepOf(int step, int total);

  /// Button before an amount (design 18).
  ///
  /// In en, this message translates to:
  /// **'Choose an amount'**
  String get gvChooseAmount;

  /// Continue with amount (design 18).
  ///
  /// In en, this message translates to:
  /// **'Continue · {amount}'**
  String gvContinueWith(String amount);

  /// Label above cause (design 18).
  ///
  /// In en, this message translates to:
  /// **'Giving to'**
  String get gvGivingTo;

  /// Change link (design 18).
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get gvChange;

  /// Segment: one time (design 18).
  ///
  /// In en, this message translates to:
  /// **'One time'**
  String get gvOneTime;

  /// Segment: monthly (design 18).
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get gvMonthly;

  /// Summary: one time (design 18).
  ///
  /// In en, this message translates to:
  /// **'One time'**
  String get gvOneTimeLower;

  /// Card-only note (D-66) (design 18).
  ///
  /// In en, this message translates to:
  /// **'Monthly gifts need a card. Paystack keeps it safely; JCF never sees it. Mobile money can’t be charged automatically.'**
  String get gvMonthlyCardOnly;

  /// Amount label (design 18).
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get gvAmount;

  /// Other amount chip (design 18).
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get gvOther;

  /// Other amount field (design 18).
  ///
  /// In en, this message translates to:
  /// **'Amount in {currency}'**
  String gvOtherLabel(String currency);

  /// Amount range error (design 18).
  ///
  /// In en, this message translates to:
  /// **'Enter an amount from {min} to {max}.'**
  String gvAmountError(String min, String max);

  /// Impact of amount (design 18).
  ///
  /// In en, this message translates to:
  /// **'{amount} {impact}.'**
  String gvImpactLine(String amount, String impact);

  /// Guest details heading (18.5) (design 18).
  ///
  /// In en, this message translates to:
  /// **'Where should we send your receipt?'**
  String get gvDetailsTitle;

  /// Name field (design 18).
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get gvYourName;

  /// Email field (design 18).
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get gvEmail;

  /// Phone field (design 18).
  ///
  /// In en, this message translates to:
  /// **'Phone (optional, for an SMS receipt)'**
  String get gvPhoneOptional;

  /// Name error (design 18).
  ///
  /// In en, this message translates to:
  /// **'Enter your name.'**
  String get gvNameError;

  /// Email error (design 18).
  ///
  /// In en, this message translates to:
  /// **'Enter an email for the receipt.'**
  String get gvEmailError;

  /// Phone error (design 18).
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number, or leave it empty.'**
  String get gvPhoneError;

  /// Anonymous switch (design 18).
  ///
  /// In en, this message translates to:
  /// **'Give anonymously'**
  String get gvAnonymous;

  /// Anonymous explanation (design 18).
  ///
  /// In en, this message translates to:
  /// **'Your name won’t appear in any list of givers'**
  String get gvAnonymousSub;

  /// Sign-in prompt (design 18).
  ///
  /// In en, this message translates to:
  /// **'Are you a member?'**
  String get gvAreYouMember;

  /// Sign-in link on guest details (design 18).
  ///
  /// In en, this message translates to:
  /// **'Sign in to fill this in and keep your history'**
  String get gvSignInInstead;

  /// Continue button (design 18).
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get gvContinue;

  /// Sign in button (design 18).
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get gvSignIn;

  /// Review page title (18.6) (design 18).
  ///
  /// In en, this message translates to:
  /// **'Review your gift'**
  String get gvReviewTitle;

  /// Pay button (18.6) (design 18).
  ///
  /// In en, this message translates to:
  /// **'Give {amount}'**
  String gvGiveAmount(String amount);

  /// Review row (design 18).
  ///
  /// In en, this message translates to:
  /// **'Receipt to'**
  String get gvReceiptTo;

  /// Review row (design 18).
  ///
  /// In en, this message translates to:
  /// **'Shown as'**
  String get gvShownAs;

  /// Anonymous giver name (design 18).
  ///
  /// In en, this message translates to:
  /// **'Anonymous'**
  String get gvAnonymousName;

  /// Processing last step (18.8) (design 18).
  ///
  /// In en, this message translates to:
  /// **'Preparing your receipt'**
  String get gvStepReceipt;

  /// Processing last step, monthly (design 18).
  ///
  /// In en, this message translates to:
  /// **'Starting your monthly gift'**
  String get gvStepMonthly;

  /// Success title without name (18.9) (design 18).
  ///
  /// In en, this message translates to:
  /// **'Thank you'**
  String get gvThankYou;

  /// Success title (18.9) (design 18).
  ///
  /// In en, this message translates to:
  /// **'Thank you, {name}'**
  String gvThankYouName(String name);

  /// Success body (18.9) (design 18).
  ///
  /// In en, this message translates to:
  /// **'Your {amount} is now part of {cause}. Your receipt is ready.'**
  String gvSuccessBody(String amount, String cause);

  /// Success body, general (design 18).
  ///
  /// In en, this message translates to:
  /// **'Your {amount} will go where it’s needed most. Your receipt is ready.'**
  String gvSuccessBodyGeneral(String amount);

  /// Receipt number line (design 18).
  ///
  /// In en, this message translates to:
  /// **'Receipt {number}'**
  String gvReceiptNumberIs(String number);

  /// Progress after gift (design 18).
  ///
  /// In en, this message translates to:
  /// **'Now {percent}% of the goal'**
  String gvNowPercent(int percent);

  /// Monthly offer (18.9) (design 18).
  ///
  /// In en, this message translates to:
  /// **'Make it monthly?'**
  String get gvMakeMonthly;

  /// Amount on day each month (design 18).
  ///
  /// In en, this message translates to:
  /// **'{amount} on {day} of each month'**
  String gvAmountOnDay(String amount, String day);

  /// Day of month phrase; kind is one, st, nd, rd or th (design 18).
  ///
  /// In en, this message translates to:
  /// **'{kind, select, one{the 1st} st{the {day}st} nd{the {day}nd} rd{the {day}rd} other{the {day}th}}'**
  String gvOrdinalDay(int day, String kind);

  /// Day chip; kind is one, st, nd, rd or th (design 18).
  ///
  /// In en, this message translates to:
  /// **'{kind, select, one{1st} st{{day}st} nd{{day}nd} rd{{day}rd} other{{day}th}}'**
  String gvDayChip(int day, String kind);

  /// Set up button (design 18).
  ///
  /// In en, this message translates to:
  /// **'Set up'**
  String get gvSetUp;

  /// View receipt button (design 18).
  ///
  /// In en, this message translates to:
  /// **'View receipt'**
  String get gvViewReceipt;

  /// Done button (design 18).
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get gvDone;

  /// Monthly partnership title (design 18).
  ///
  /// In en, this message translates to:
  /// **'Monthly partnership'**
  String get gvMonthlyTitle;

  /// Amount per month (design 18).
  ///
  /// In en, this message translates to:
  /// **'{amount} / month'**
  String gvPerMonth(String amount);

  /// Monthly start button (18.13) (design 18).
  ///
  /// In en, this message translates to:
  /// **'Add card and start'**
  String get gvAddCardStart;

  /// Monthly confirmation title (18.14) (design 18).
  ///
  /// In en, this message translates to:
  /// **'You’re a monthly partner'**
  String get gvPartnerTitle;

  /// Monthly confirmation body (design 18).
  ///
  /// In en, this message translates to:
  /// **'Thank you, {name}. Your first {amount} has gone through, and the next will be on {date}.'**
  String gvPartnerBody(String name, String amount, String date);

  /// Monthly confirmation body without date (design 18).
  ///
  /// In en, this message translates to:
  /// **'Thank you, {name}. Your first {amount} has gone through.'**
  String gvPartnerBodyNoDate(String name, String amount);

  /// Monthly could not start (design 18).
  ///
  /// In en, this message translates to:
  /// **'Your gift went through, but monthly giving didn’t start'**
  String get gvPartnerNotStartedTitle;

  /// Monthly could not start body (design 18).
  ///
  /// In en, this message translates to:
  /// **'Your {amount} is recorded with its receipt. This card can’t be charged automatically each month. You can try again with another card.'**
  String gvPartnerNotStartedBody(String amount);

  /// Confirmation row (design 18).
  ///
  /// In en, this message translates to:
  /// **'Each month'**
  String get gvEachMonth;

  /// Confirmation row (design 18).
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get gvCard;

  /// Confirmation row (design 18).
  ///
  /// In en, this message translates to:
  /// **'Receipts'**
  String get gvReceipts;

  /// Confirmation value (design 18).
  ///
  /// In en, this message translates to:
  /// **'In My giving each month'**
  String get gvReceiptsEachMonth;

  /// Manage button (design 18).
  ///
  /// In en, this message translates to:
  /// **'Manage partnership'**
  String get gvManagePartnership;

  /// Receipt title (18.11) (design 18).
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get gvReceipt;

  /// Share button (design 18).
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get gvShare;

  /// Save PDF button (design 18).
  ///
  /// In en, this message translates to:
  /// **'Save PDF'**
  String get gvSavePdf;

  /// Share failed (design 18).
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open sharing. Please try again.'**
  String get gvShareFailed;

  /// PDF failed (design 18).
  ///
  /// In en, this message translates to:
  /// **'The PDF couldn’t be made. Please try again.'**
  String get gvPdfFailed;

  /// Receipt shared as text (design 18).
  ///
  /// In en, this message translates to:
  /// **'Jan Cosmic Foundation receipt {number}: {amount} to {cause}, {date}.'**
  String gvReceiptShareText(
    String number,
    String amount,
    String cause,
    String date,
  );

  /// Paid badge (design 18).
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get gvPaid;

  /// Receipt row (design 18).
  ///
  /// In en, this message translates to:
  /// **'Receipt no.'**
  String get gvReceiptNo;

  /// Receipt row (design 18).
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get gvDate;

  /// Receipt row (design 18).
  ///
  /// In en, this message translates to:
  /// **'Cause'**
  String get gvCause;

  /// Receipt row (design 18).
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get gvFrom;

  /// Receipt row (design 18).
  ///
  /// In en, this message translates to:
  /// **'Paid by'**
  String get gvPaidBy;

  /// Receipt row (design 18).
  ///
  /// In en, this message translates to:
  /// **'Payment ref.'**
  String get gvPaymentRef;

  /// Receipt footer (D-68) (design 18).
  ///
  /// In en, this message translates to:
  /// **'Jan Cosmic Foundation · for your records. Thank you for your generosity.'**
  String get gvReceiptFoot;

  /// Summary footer (D-68) (design 18).
  ///
  /// In en, this message translates to:
  /// **'For your records.'**
  String get gvForYourRecords;

  /// Office method (design 18).
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get gvMethodCash;

  /// Method at centre (design 18).
  ///
  /// In en, this message translates to:
  /// **'{method} at {centre}'**
  String gvMethodAtCentre(String method, String centre);

  /// Given in the app (design 18).
  ///
  /// In en, this message translates to:
  /// **'In the app'**
  String get gvViaApp;

  /// Gift status (design 18).
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get gvStatusCompleted;

  /// Gift status (D-69) (design 18).
  ///
  /// In en, this message translates to:
  /// **'Recorded'**
  String get gvStatusRecorded;

  /// Gift status (D-71) (design 18).
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get gvStatusRefunded;

  /// Monthly status (design 18).
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get gvStatusActive;

  /// Monthly status (design 18).
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get gvStatusPaused;

  /// Monthly gifts label (design 18).
  ///
  /// In en, this message translates to:
  /// **'Monthly partnership'**
  String get gvMonthlyPartnership;

  /// Live gifts label (design 18).
  ///
  /// In en, this message translates to:
  /// **'Live giving'**
  String get gvLiveGiving;

  /// Live gift title (design 18).
  ///
  /// In en, this message translates to:
  /// **'Live giving · {title}'**
  String gvLiveGivingDuring(String title);

  /// Cause total with count (design 18).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{label} ({count} gifts)}}'**
  String gvGroupWithCount(String label, int count);

  /// Plans intro (18.12) (design 18).
  ///
  /// In en, this message translates to:
  /// **'A steady gift each month lets the foundation plan ahead. Change or stop it whenever you like.'**
  String get gvPlansIntro;

  /// Monthly offer subtitle (design 18).
  ///
  /// In en, this message translates to:
  /// **'Change or stop it whenever you like'**
  String get gvPlansIntroShort;

  /// Already a partner note (design 18).
  ///
  /// In en, this message translates to:
  /// **'You already give {amount} each month. Thank you.'**
  String gvAlreadyPartner(String amount);

  /// Own amount link (design 18).
  ///
  /// In en, this message translates to:
  /// **'Choose your own amount'**
  String get gvOwnAmount;

  /// Monthly sign-in gate (design 18).
  ///
  /// In en, this message translates to:
  /// **'Sign in to give monthly'**
  String get gvMonthlySignInTitle;

  /// Monthly sign-in gate body (design 18).
  ///
  /// In en, this message translates to:
  /// **'A monthly partnership belongs to your account, so you can change, pause or stop it at any time.'**
  String get gvMonthlySignInBody;

  /// Edit link (design 18).
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get gvEdit;

  /// Setup row (design 18).
  ///
  /// In en, this message translates to:
  /// **'Goes to'**
  String get gvGoesTo;

  /// Day picker label (design 18).
  ///
  /// In en, this message translates to:
  /// **'Day of the month'**
  String get gvDayOfMonth;

  /// First and next charge (18.13) (design 18).
  ///
  /// In en, this message translates to:
  /// **'First gift today, then on {day} of each month. Next: {date}.'**
  String gvFirstTodayThen(String day, String date);

  /// Setup footer (design 18).
  ///
  /// In en, this message translates to:
  /// **'You’ll be told after each gift. Cancel any time in My giving.'**
  String get gvCancelAnyTime;

  /// No partnership (design 18).
  ///
  /// In en, this message translates to:
  /// **'No monthly partnership'**
  String get gvNoPartnership;

  /// No partnership body (design 18).
  ///
  /// In en, this message translates to:
  /// **'Start one whenever you like.'**
  String get gvNoPartnershipBody;

  /// Snack (design 18).
  ///
  /// In en, this message translates to:
  /// **'Amount changed from the next gift.'**
  String get gvChangedAmount;

  /// Snack (design 18).
  ///
  /// In en, this message translates to:
  /// **'Cause changed.'**
  String get gvChangedCause;

  /// Snack (design 18).
  ///
  /// In en, this message translates to:
  /// **'Day changed.'**
  String get gvChangedDay;

  /// Snack (design 18).
  ///
  /// In en, this message translates to:
  /// **'Paused. It restarts by itself.'**
  String get gvPaused;

  /// Snack (design 18).
  ///
  /// In en, this message translates to:
  /// **'Your monthly gift is back on.'**
  String get gvResumed;

  /// Snack (design 18).
  ///
  /// In en, this message translates to:
  /// **'Cancelled. No more gifts will be taken.'**
  String get gvCancelled;

  /// Paused line (design 18).
  ///
  /// In en, this message translates to:
  /// **'Paused until {date} · {cause}'**
  String gvPausedUntil(String date, String cause);

  /// Next gift line (design 18).
  ///
  /// In en, this message translates to:
  /// **'Next gift {date} · {cause}'**
  String gvNextGiftLine(String date, String cause);

  /// Partner since (design 18).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Partner since {date} · 1 gift · {total}} other{Partner since {date} · {count} gifts · {total}}}'**
  String gvPartnerSince(String date, int count, String total);

  /// Failed charge note (design 18).
  ///
  /// In en, this message translates to:
  /// **'Your last monthly gift didn’t go through. Change the card to keep giving.'**
  String get gvLastGiftFailed;

  /// Manage action (design 18).
  ///
  /// In en, this message translates to:
  /// **'Change amount'**
  String get gvChangeAmount;

  /// Manage action sub (design 18).
  ///
  /// In en, this message translates to:
  /// **'From the next gift'**
  String get gvFromNextGift;

  /// Manage action (design 18).
  ///
  /// In en, this message translates to:
  /// **'Change cause'**
  String get gvChangeCause;

  /// Manage action (design 18).
  ///
  /// In en, this message translates to:
  /// **'Change card or date'**
  String get gvChangeCardOrDate;

  /// Manage action (design 18).
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get gvPause;

  /// Manage action sub (design 18).
  ///
  /// In en, this message translates to:
  /// **'For 1, 2 or 3 months'**
  String get gvPauseSub;

  /// Manage action (design 18).
  ///
  /// In en, this message translates to:
  /// **'Restart now'**
  String get gvResumeNow;

  /// Manage action sub (design 18).
  ///
  /// In en, this message translates to:
  /// **'The next gift is on your usual day'**
  String get gvResumeSub;

  /// Cancel button (18.15) (design 18).
  ///
  /// In en, this message translates to:
  /// **'Cancel monthly giving'**
  String get gvCancelMonthly;

  /// Save button (design 18).
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get gvSave;

  /// Change card button (design 18).
  ///
  /// In en, this message translates to:
  /// **'Change card'**
  String get gvChangeCard;

  /// Change card note (design 18).
  ///
  /// In en, this message translates to:
  /// **'The card is changed on Paystack’s own page. JCF never sees it.'**
  String get gvChangeCardNote;

  /// Pause sheet title (design 18).
  ///
  /// In en, this message translates to:
  /// **'Pause your monthly gift'**
  String get gvPauseTitle;

  /// Pause sheet body (design 18).
  ///
  /// In en, this message translates to:
  /// **'No gifts are taken while it’s paused. It restarts by itself.'**
  String get gvPauseBody;

  /// Months chip (design 18).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month} other{{count} months}}'**
  String gvMonthsCount(int count);

  /// Pause confirm (design 18).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Pause for 1 month} other{Pause for {count} months}}'**
  String gvPauseFor(int count);

  /// Cancel sheet title (18.16) (design 18).
  ///
  /// In en, this message translates to:
  /// **'Cancel your monthly gift?'**
  String get gvCancelTitle;

  /// Cancel sheet body (design 18).
  ///
  /// In en, this message translates to:
  /// **'No more gifts will be taken after today. Your past gifts and receipts stay in My giving.'**
  String get gvCancelBody;

  /// Pause offer (design 18).
  ///
  /// In en, this message translates to:
  /// **'Need a break instead? You can pause for 1, 2 or 3 months and it restarts by itself.'**
  String get gvNeedBreak;

  /// Pause instead link (design 18).
  ///
  /// In en, this message translates to:
  /// **'Pause instead'**
  String get gvPauseInstead;

  /// Reason label (design 18).
  ///
  /// In en, this message translates to:
  /// **'Would you tell us why? (optional)'**
  String get gvWhyOptional;

  /// Reason (design 18).
  ///
  /// In en, this message translates to:
  /// **'Money is tight'**
  String get gvReasonMoney;

  /// Reason (design 18).
  ///
  /// In en, this message translates to:
  /// **'Giving another way'**
  String get gvReasonAnotherWay;

  /// Reason (design 18).
  ///
  /// In en, this message translates to:
  /// **'Card changed'**
  String get gvReasonCard;

  /// Reason (design 18).
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get gvReasonOther;

  /// Cancel confirm (design 18).
  ///
  /// In en, this message translates to:
  /// **'Cancel monthly gift'**
  String get gvCancelConfirm;

  /// Keep giving (design 18).
  ///
  /// In en, this message translates to:
  /// **'Keep giving'**
  String get gvKeepGiving;

  /// My giving gate (design 18).
  ///
  /// In en, this message translates to:
  /// **'Sign in to see your giving'**
  String get gvMineSignInTitle;

  /// My giving gate body (design 18).
  ///
  /// In en, this message translates to:
  /// **'Every gift linked to you is kept here with its receipt: in the app, on the website or given at a centre.'**
  String get gvMineSignInBody;

  /// Year total label (design 18).
  ///
  /// In en, this message translates to:
  /// **'Given in {year}'**
  String gvGivenIn(String year);

  /// Gift count (design 18).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No gifts} =1{1 gift} other{{count} gifts}}'**
  String gvGiftsCount(int count);

  /// Cause count (design 18).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 cause} other{{count} causes}}'**
  String gvCausesCount(int count);

  /// Gifts to causes (design 18).
  ///
  /// In en, this message translates to:
  /// **'{gifts} to {causes}'**
  String gvGiftsToCauses(String gifts, String causes);

  /// Year summary link (design 18).
  ///
  /// In en, this message translates to:
  /// **'{year} summary ›'**
  String gvYearSummaryLink(String year);

  /// Year summary title (18.20) (design 18).
  ///
  /// In en, this message translates to:
  /// **'{year} summary'**
  String gvYearSummaryTitle(String year);

  /// Section label (design 18).
  ///
  /// In en, this message translates to:
  /// **'Recent gifts'**
  String get gvRecentGifts;

  /// All link (design 18).
  ///
  /// In en, this message translates to:
  /// **'All ›'**
  String get gvAllLink;

  /// No gifts yet (design 18).
  ///
  /// In en, this message translates to:
  /// **'No gifts yet'**
  String get gvNoGiftsYet;

  /// Monthly next line (design 18).
  ///
  /// In en, this message translates to:
  /// **'{amount} · next on {date}'**
  String gvMonthlyNextLine(String amount, String date);

  /// Monthly paused line (design 18).
  ///
  /// In en, this message translates to:
  /// **'{amount} · paused until {date}'**
  String gvMonthlyPausedLine(String amount, String date);

  /// History title (18.18) (design 18).
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get gvHistory;

  /// Cause filter: all (design 18).
  ///
  /// In en, this message translates to:
  /// **'All causes'**
  String get gvAllCausesFilter;

  /// Empty history (design 18).
  ///
  /// In en, this message translates to:
  /// **'No gifts here'**
  String get gvNoGiftsFound;

  /// Gift detail title (18.19) (design 18).
  ///
  /// In en, this message translates to:
  /// **'Gift'**
  String get gvGift;

  /// Gift subtitle (design 18).
  ///
  /// In en, this message translates to:
  /// **'to {cause} · {date}'**
  String gvToOnDate(String cause, String date);

  /// Refund note (D-71) (design 18).
  ///
  /// In en, this message translates to:
  /// **'This gift was refunded by the finance office.'**
  String get gvRefundedNote;

  /// Gift row (design 18).
  ///
  /// In en, this message translates to:
  /// **'Given'**
  String get gvGiven;

  /// Gift row value (design 18).
  ///
  /// In en, this message translates to:
  /// **'In the app · one time'**
  String get gvGivenOneTime;

  /// Gift row value (design 18).
  ///
  /// In en, this message translates to:
  /// **'Monthly partnership · card'**
  String get gvGivenMonthly;

  /// Gift row value (design 18).
  ///
  /// In en, this message translates to:
  /// **'During a live stream'**
  String get gvGivenLive;

  /// Gift row value (D-69) (design 18).
  ///
  /// In en, this message translates to:
  /// **'Recorded by the office'**
  String get gvGivenRecorded;

  /// Finance office note (design 18).
  ///
  /// In en, this message translates to:
  /// **'Something wrong with this gift? Contact the finance office.'**
  String get gvSomethingWrong;

  /// Year range (design 18).
  ///
  /// In en, this message translates to:
  /// **'{start} – {end}'**
  String gvYearRange(String start, String end);

  /// Year total label (design 18).
  ///
  /// In en, this message translates to:
  /// **'Total given'**
  String get gvTotalGiven;

  /// Year total label with name (design 18).
  ///
  /// In en, this message translates to:
  /// **'Total given by {name}'**
  String gvTotalGivenBy(String name);

  /// Year gifts note (design 18).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 gift · its receipt number is listed on the PDF.} other{{count} gifts · every receipt number is listed on the PDF.}}'**
  String gvYearGiftsNote(int count);

  /// Year not final note (design 18).
  ///
  /// In en, this message translates to:
  /// **'The year’s summary is final from 1 January. This one will update until then.'**
  String get gvYearNotFinal;

  /// Email summary button (design 18).
  ///
  /// In en, this message translates to:
  /// **'Email it to me'**
  String get gvEmailIt;

  /// Emailed snack (design 18).
  ///
  /// In en, this message translates to:
  /// **'Sent to {email}.'**
  String gvEmailedTo(String email);

  /// Email failed (design 18).
  ///
  /// In en, this message translates to:
  /// **'The email couldn’t be sent. Please try again.'**
  String get gvEmailFailed;

  /// Paystack unreachable (design 18).
  ///
  /// In en, this message translates to:
  /// **'Paystack couldn’t be reached. Nothing was changed. Please try again.'**
  String get gvErrorPaystack;

  /// Already a partner (design 18).
  ///
  /// In en, this message translates to:
  /// **'You already have a monthly partnership. You can change it in Manage.'**
  String get gvErrorAlreadyPartner;

  /// Cause closed (design 18).
  ///
  /// In en, this message translates to:
  /// **'This cause is no longer taking gifts. Please choose another.'**
  String get gvErrorCauseClosed;

  /// Generic error (design 18).
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get gvErrorGeneric;

  /// JCF Organic shop (design 19): shEyebrow.
  ///
  /// In en, this message translates to:
  /// **'From the Aburi farm'**
  String get shEyebrow;

  /// JCF Organic shop (design 19): shSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search honey, teas, rice…'**
  String get shSearchHint;

  /// JCF Organic shop (design 19): shCartLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Cart, empty} =1{Cart, 1 item} other{Cart, {count} items}}'**
  String shCartLabel(int count);

  /// JCF Organic shop (design 19): shHarvestTitle.
  ///
  /// In en, this message translates to:
  /// **'This week’s harvest is in'**
  String get shHarvestTitle;

  /// JCF Organic shop (design 19): shHarvestSub.
  ///
  /// In en, this message translates to:
  /// **'Packed to order · pickup or delivery'**
  String get shHarvestSub;

  /// JCF Organic shop (design 19): shCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get shCategories;

  /// JCF Organic shop (design 19): shSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get shSeeAll;

  /// JCF Organic shop (design 19): shPopular.
  ///
  /// In en, this message translates to:
  /// **'Popular this week'**
  String get shPopular;

  /// JCF Organic shop (design 19): shAddToCart.
  ///
  /// In en, this message translates to:
  /// **'Add {title} to cart'**
  String shAddToCart(String title);

  /// JCF Organic shop (design 19): shAdded.
  ///
  /// In en, this message translates to:
  /// **'{title} is in your cart'**
  String shAdded(String title);

  /// JCF Organic shop (design 19): shViewCart.
  ///
  /// In en, this message translates to:
  /// **'View cart'**
  String get shViewCart;

  /// JCF Organic shop (design 19): shEmptyShop.
  ///
  /// In en, this message translates to:
  /// **'The shop is being stocked. Please check back soon.'**
  String get shEmptyShop;

  /// JCF Organic shop (design 19): shMyOrdersLink.
  ///
  /// In en, this message translates to:
  /// **'My orders'**
  String get shMyOrdersLink;

  /// JCF Organic shop (design 19): shItemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String shItemsCount(int count);

  /// JCF Organic shop (design 19): shPickupOnlySuffix.
  ///
  /// In en, this message translates to:
  /// **'{items} · pickup only'**
  String shPickupOnlySuffix(String items);

  /// JCF Organic shop (design 19): shProductsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 product} other{{count} products}}'**
  String shProductsCount(int count);

  /// JCF Organic shop (design 19): shFilter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get shFilter;

  /// JCF Organic shop (design 19): shSortChip.
  ///
  /// In en, this message translates to:
  /// **'Sort: {sort}'**
  String shSortChip(String sort);

  /// JCF Organic shop (design 19): shOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get shOutOfStock;

  /// JCF Organic shop (design 19): shNoProductsMatch.
  ///
  /// In en, this message translates to:
  /// **'No products match these filters.'**
  String get shNoProductsMatch;

  /// JCF Organic shop (design 19): shSortPopular.
  ///
  /// In en, this message translates to:
  /// **'Popular'**
  String get shSortPopular;

  /// JCF Organic shop (design 19): shSortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get shSortNewest;

  /// JCF Organic shop (design 19): shSortPriceLow.
  ///
  /// In en, this message translates to:
  /// **'Price: low to high'**
  String get shSortPriceLow;

  /// JCF Organic shop (design 19): shSortPriceHigh.
  ///
  /// In en, this message translates to:
  /// **'Price: high to low'**
  String get shSortPriceHigh;

  /// JCF Organic shop (design 19): shFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter & sort'**
  String get shFilterTitle;

  /// JCF Organic shop (design 19): shClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get shClearAll;

  /// JCF Organic shop (design 19): shSortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get shSortBy;

  /// JCF Organic shop (design 19): shPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get shPrice;

  /// JCF Organic shop (design 19): shPriceUnder.
  ///
  /// In en, this message translates to:
  /// **'Under {amount}'**
  String shPriceUnder(String amount);

  /// JCF Organic shop (design 19): shPriceBetween.
  ///
  /// In en, this message translates to:
  /// **'{low}–{high}'**
  String shPriceBetween(String low, String high);

  /// JCF Organic shop (design 19): shPriceOver.
  ///
  /// In en, this message translates to:
  /// **'Over {amount}'**
  String shPriceOver(String amount);

  /// JCF Organic shop (design 19): shInStockOnly.
  ///
  /// In en, this message translates to:
  /// **'In stock only'**
  String get shInStockOnly;

  /// JCF Organic shop (design 19): shCanBeDelivered.
  ///
  /// In en, this message translates to:
  /// **'Can be delivered'**
  String get shCanBeDelivered;

  /// JCF Organic shop (design 19): shCanBeDeliveredSub.
  ///
  /// In en, this message translates to:
  /// **'Hides pickup-only items'**
  String get shCanBeDeliveredSub;

  /// JCF Organic shop (design 19): shShowProducts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No products match} =1{Show 1 product} other{Show {count} products}}'**
  String shShowProducts(int count);

  /// JCF Organic shop (design 19): shClearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get shClearSearch;

  /// JCF Organic shop (design 19): shRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get shRecent;

  /// JCF Organic shop (design 19): shResultsFor.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No results for “{query}”} =1{1 result for “{query}”} other{{count} results for “{query}”}}'**
  String shResultsFor(int count, String query);

  /// JCF Organic shop (design 19): shDeliveryOrPickup.
  ///
  /// In en, this message translates to:
  /// **'{size} · delivery or pickup'**
  String shDeliveryOrPickup(String size);

  /// JCF Organic shop (design 19): shSizePickupOnly.
  ///
  /// In en, this message translates to:
  /// **'{size} · pickup only'**
  String shSizePickupOnly(String size);

  /// JCF Organic shop (design 19): shOutOfStockBack.
  ///
  /// In en, this message translates to:
  /// **'Out of stock · {note}'**
  String shOutOfStockBack(String note);

  /// JCF Organic shop (design 19): shAskShopNote.
  ///
  /// In en, this message translates to:
  /// **'Can’t find something? Ask the shop and we’ll tell you when it’s back.'**
  String get shAskShopNote;

  /// JCF Organic shop (design 19): shSearchStart.
  ///
  /// In en, this message translates to:
  /// **'Search the shop by name or category.'**
  String get shSearchStart;

  /// JCF Organic shop (design 19): shSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'Try another word, or browse the categories.'**
  String get shSearchEmpty;

  /// JCF Organic shop (design 19): shPhotoOf.
  ///
  /// In en, this message translates to:
  /// **'{index} / {total}'**
  String shPhotoOf(int index, int total);

  /// JCF Organic shop (design 19): shGalleryCount.
  ///
  /// In en, this message translates to:
  /// **'{index} of {total}'**
  String shGalleryCount(int index, int total);

  /// JCF Organic shop (design 19): shCloseGallery.
  ///
  /// In en, this message translates to:
  /// **'Close gallery'**
  String get shCloseGallery;

  /// JCF Organic shop (design 19): shOpenGallery.
  ///
  /// In en, this message translates to:
  /// **'Open photos'**
  String get shOpenGallery;

  /// JCF Organic shop (design 19): shInStock.
  ///
  /// In en, this message translates to:
  /// **'In stock'**
  String get shInStock;

  /// JCF Organic shop (design 19): shOnlyLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Only 1 left} other{Only {count} left}}'**
  String shOnlyLeft(int count);

  /// JCF Organic shop (design 19): shDeliveryInfo.
  ///
  /// In en, this message translates to:
  /// **'Delivery in Accra, Tema and Kumasi, or pickup at a centre'**
  String get shDeliveryInfo;

  /// JCF Organic shop (design 19): shPickupOnlyInfo.
  ///
  /// In en, this message translates to:
  /// **'Fresh produce: pickup at a centre only, so it stays fresh'**
  String get shPickupOnlyInfo;

  /// JCF Organic shop (design 19): shQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get shQuantity;

  /// JCF Organic shop (design 19): shFewer.
  ///
  /// In en, this message translates to:
  /// **'Fewer'**
  String get shFewer;

  /// JCF Organic shop (design 19): shMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get shMore;

  /// JCF Organic shop (design 19): shAddToCartPrice.
  ///
  /// In en, this message translates to:
  /// **'Add to cart · {price}'**
  String shAddToCartPrice(String price);

  /// JCF Organic shop (design 19): shSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get shSizeLabel;

  /// JCF Organic shop (design 19): shPhotoOfProduct.
  ///
  /// In en, this message translates to:
  /// **'Photo of {title}'**
  String shPhotoOfProduct(String title);

  /// JCF Organic shop (design 19): shCart.
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get shCart;

  /// JCF Organic shop (design 19): shRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get shRemove;

  /// JCF Organic shop (design 19): shSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get shSubtotal;

  /// JCF Organic shop (design 19): shDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get shDelivery;

  /// JCF Organic shop (design 19): shNextStep.
  ///
  /// In en, this message translates to:
  /// **'Next step'**
  String get shNextStep;

  /// JCF Organic shop (design 19): shCheckoutPrice.
  ///
  /// In en, this message translates to:
  /// **'Checkout · {price}'**
  String shCheckoutPrice(String price);

  /// JCF Organic shop (design 19): shOnlyLeftCart.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Sold out. Remove it to continue.} =1{Only 1 left. Lower the quantity to continue.} other{Only {count} left. Lower the quantity to continue.}}'**
  String shOnlyLeftCart(int count);

  /// JCF Organic shop (design 19): shUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No longer in the shop. Remove it to continue.'**
  String get shUnavailable;

  /// JCF Organic shop (design 19): shPricesUpdated.
  ///
  /// In en, this message translates to:
  /// **'Prices were updated by the shop.'**
  String get shPricesUpdated;

  /// JCF Organic shop (design 19): shRepriceFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t check today’s prices. Check your connection and try again.'**
  String get shRepriceFailed;

  /// JCF Organic shop (design 19): shTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get shTryAgain;

  /// JCF Organic shop (design 19): shQuantityOf.
  ///
  /// In en, this message translates to:
  /// **'Quantity of {title}: {count}'**
  String shQuantityOf(String title, int count);

  /// JCF Organic shop (design 19): shCartEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your cart is empty'**
  String get shCartEmptyTitle;

  /// JCF Organic shop (design 19): shCartEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Honey, teas, grains and fresh produce from the Aburi farm are waiting.'**
  String get shCartEmptyBody;

  /// JCF Organic shop (design 19): shBrowseShop.
  ///
  /// In en, this message translates to:
  /// **'Browse the shop'**
  String get shBrowseShop;

  /// JCF Organic shop (design 19): shBuyAgain.
  ///
  /// In en, this message translates to:
  /// **'Buy again'**
  String get shBuyAgain;

  /// JCF Organic shop (design 19): shBoughtIn.
  ///
  /// In en, this message translates to:
  /// **'{price} · you bought this in {month}'**
  String shBoughtIn(String price, String month);

  /// JCF Organic shop (design 19): shCheckout.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get shCheckout;

  /// JCF Organic shop (design 19): shStepOf.
  ///
  /// In en, this message translates to:
  /// **'{step} of {total}'**
  String shStepOf(int step, int total);

  /// JCF Organic shop (design 19): shHowReach.
  ///
  /// In en, this message translates to:
  /// **'How should it reach you?'**
  String get shHowReach;

  /// JCF Organic shop (design 19): shDeliverToMe.
  ///
  /// In en, this message translates to:
  /// **'Deliver to me'**
  String get shDeliverToMe;

  /// JCF Organic shop (design 19): shZoneFee.
  ///
  /// In en, this message translates to:
  /// **'{fee} in {name}'**
  String shZoneFee(String fee, String name);

  /// JCF Organic shop (design 19): shWorkingDays.
  ///
  /// In en, this message translates to:
  /// **'{min}–{max} working days'**
  String shWorkingDays(int min, int max);

  /// JCF Organic shop (design 19): shPickUpAtCentre.
  ///
  /// In en, this message translates to:
  /// **'Pick up at a centre'**
  String get shPickUpAtCentre;

  /// JCF Organic shop (design 19): shPickupFreeAt.
  ///
  /// In en, this message translates to:
  /// **'Free · {places}'**
  String shPickupFreeAt(String places);

  /// JCF Organic shop (design 19): shReadyNextDay.
  ///
  /// In en, this message translates to:
  /// **'Ready the next working day'**
  String get shReadyNextDay;

  /// JCF Organic shop (design 19): shFreshNoteNone.
  ///
  /// In en, this message translates to:
  /// **'Fresh produce, like vegetable baskets and eggs, is pickup only so it stays fresh. Your cart has none.'**
  String get shFreshNoteNone;

  /// JCF Organic shop (design 19): shFreshNoteSome.
  ///
  /// In en, this message translates to:
  /// **'Your cart has fresh produce, which is pickup only so it stays fresh. Choose pickup, or remove it to have the rest delivered.'**
  String get shFreshNoteSome;

  /// JCF Organic shop (design 19): shOutsideCities.
  ///
  /// In en, this message translates to:
  /// **'Outside these cities? Choose pickup at your nearest centre.'**
  String get shOutsideCities;

  /// JCF Organic shop (design 19): shContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get shContinue;

  /// JCF Organic shop (design 19): shDeliveryAddress.
  ///
  /// In en, this message translates to:
  /// **'Delivery address'**
  String get shDeliveryAddress;

  /// JCF Organic shop (design 19): shName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get shName;

  /// JCF Organic shop (design 19): shPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get shPhone;

  /// JCF Organic shop (design 19): shEmail.
  ///
  /// In en, this message translates to:
  /// **'Email for your receipt'**
  String get shEmail;

  /// JCF Organic shop (design 19): shRegion.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get shRegion;

  /// JCF Organic shop (design 19): shArea.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get shArea;

  /// JCF Organic shop (design 19): shHouseStreet.
  ///
  /// In en, this message translates to:
  /// **'House and street'**
  String get shHouseStreet;

  /// JCF Organic shop (design 19): shLandmark.
  ///
  /// In en, this message translates to:
  /// **'Landmark'**
  String get shLandmark;

  /// JCF Organic shop (design 19): shLandmarkHint.
  ///
  /// In en, this message translates to:
  /// **'helps the rider find you'**
  String get shLandmarkHint;

  /// JCF Organic shop (design 19): shGps.
  ///
  /// In en, this message translates to:
  /// **'GhanaPost GPS'**
  String get shGps;

  /// JCF Organic shop (design 19): shOptional.
  ///
  /// In en, this message translates to:
  /// **'optional'**
  String get shOptional;

  /// JCF Organic shop (design 19): shDeliveryTo.
  ///
  /// In en, this message translates to:
  /// **'Delivery to {area}'**
  String shDeliveryTo(String area);

  /// JCF Organic shop (design 19): shSaveNextTime.
  ///
  /// In en, this message translates to:
  /// **'Save for next time'**
  String get shSaveNextTime;

  /// JCF Organic shop (design 19): shErrName.
  ///
  /// In en, this message translates to:
  /// **'Enter your name.'**
  String get shErrName;

  /// JCF Organic shop (design 19): shErrPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a phone number we can call.'**
  String get shErrPhone;

  /// JCF Organic shop (design 19): shErrEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter an email for the receipt.'**
  String get shErrEmail;

  /// JCF Organic shop (design 19): shErrRegion.
  ///
  /// In en, this message translates to:
  /// **'Choose a region we deliver to.'**
  String get shErrRegion;

  /// JCF Organic shop (design 19): shErrArea.
  ///
  /// In en, this message translates to:
  /// **'Enter your area.'**
  String get shErrArea;

  /// JCF Organic shop (design 19): shErrStreet.
  ///
  /// In en, this message translates to:
  /// **'Enter the house and street.'**
  String get shErrStreet;

  /// JCF Organic shop (design 19): shErrGps.
  ///
  /// In en, this message translates to:
  /// **'Enter a GhanaPost GPS address like GA-123-4567, or leave it empty.'**
  String get shErrGps;

  /// JCF Organic shop (design 19): shPickupCentre.
  ///
  /// In en, this message translates to:
  /// **'Pickup centre'**
  String get shPickupCentre;

  /// JCF Organic shop (design 19): shYourCentre.
  ///
  /// In en, this message translates to:
  /// **'Your centre'**
  String get shYourCentre;

  /// JCF Organic shop (design 19): shReadyDesk.
  ///
  /// In en, this message translates to:
  /// **'Ready {date} · desk open {hours}'**
  String shReadyDesk(String date, String hours);

  /// JCF Organic shop (design 19): shPickupNote.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{We’ll text you a pickup code when it’s ready. Orders are held for 1 day at the shop desk.} other{We’ll text you a pickup code when it’s ready. Orders are held for {days} days at the shop desk.}}'**
  String shPickupNote(int days);

  /// JCF Organic shop (design 19): shYourDetails.
  ///
  /// In en, this message translates to:
  /// **'Your details'**
  String get shYourDetails;

  /// JCF Organic shop (design 19): shNoPickupCentres.
  ///
  /// In en, this message translates to:
  /// **'No centre is taking pickups right now. Please try again later.'**
  String get shNoPickupCentres;

  /// JCF Organic shop (design 19): shChooseCentre.
  ///
  /// In en, this message translates to:
  /// **'Choose a centre.'**
  String get shChooseCentre;

  /// JCF Organic shop (design 19): shReviewOrder.
  ///
  /// In en, this message translates to:
  /// **'Review order'**
  String get shReviewOrder;

  /// JCF Organic shop (design 19): shTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get shTotal;

  /// JCF Organic shop (design 19): shDeliveryLine.
  ///
  /// In en, this message translates to:
  /// **'Delivery · {area}'**
  String shDeliveryLine(String area);

  /// JCF Organic shop (design 19): shPickupLine.
  ///
  /// In en, this message translates to:
  /// **'Pickup'**
  String get shPickupLine;

  /// JCF Organic shop (design 19): shFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get shFree;

  /// JCF Organic shop (design 19): shChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get shChange;

  /// JCF Organic shop (design 19): shArrives.
  ///
  /// In en, this message translates to:
  /// **'Arrives {range}'**
  String shArrives(String range);

  /// JCF Organic shop (design 19): shReadyOn.
  ///
  /// In en, this message translates to:
  /// **'Ready {date}'**
  String shReadyOn(String date);

  /// JCF Organic shop (design 19): shPayWith.
  ///
  /// In en, this message translates to:
  /// **'Pay with'**
  String get shPayWith;

  /// JCF Organic shop (design 19): shPaySecure.
  ///
  /// In en, this message translates to:
  /// **'Paid securely through Paystack.'**
  String get shPaySecure;

  /// JCF Organic shop (design 19): shPayAmount.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount}'**
  String shPayAmount(String amount);

  /// JCF Organic shop (design 19): shErrOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Some items sold out while you were checking out. Your cart shows what’s left.'**
  String get shErrOutOfStock;

  /// JCF Organic shop (design 19): shErrPriceChanged.
  ///
  /// In en, this message translates to:
  /// **'Prices changed. Check the new total before paying.'**
  String get shErrPriceChanged;

  /// JCF Organic shop (design 19): shErrFresh.
  ///
  /// In en, this message translates to:
  /// **'Fresh produce is pickup only. Choose pickup, or remove it from your cart.'**
  String get shErrFresh;

  /// JCF Organic shop (design 19): shErrNoZone.
  ///
  /// In en, this message translates to:
  /// **'We don’t deliver to that region yet. Choose pickup at a centre instead.'**
  String get shErrNoZone;

  /// JCF Organic shop (design 19): shErrGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get shErrGeneric;

  /// JCF Organic shop (design 19): shStepFarm.
  ///
  /// In en, this message translates to:
  /// **'Sending your order to the farm'**
  String get shStepFarm;

  /// JCF Organic shop (design 19): shOrderPlaced.
  ///
  /// In en, this message translates to:
  /// **'Order placed'**
  String get shOrderPlaced;

  /// JCF Organic shop (design 19): shThanksName.
  ///
  /// In en, this message translates to:
  /// **'Thank you, {name}. The farm is packing your order now.'**
  String shThanksName(String name);

  /// JCF Organic shop (design 19): shThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you. The farm is packing your order now.'**
  String get shThanks;

  /// JCF Organic shop (design 19): shOrderLabel.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get shOrderLabel;

  /// JCF Organic shop (design 19): shArrivesLabel.
  ///
  /// In en, this message translates to:
  /// **'Arrives'**
  String get shArrivesLabel;

  /// JCF Organic shop (design 19): shReadyLabel.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get shReadyLabel;

  /// JCF Organic shop (design 19): shToLabel.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get shToLabel;

  /// JCF Organic shop (design 19): shAtLabel.
  ///
  /// In en, this message translates to:
  /// **'At'**
  String get shAtLabel;

  /// JCF Organic shop (design 19): shPaidLabel.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get shPaidLabel;

  /// JCF Organic shop (design 19): shTextWhenOut.
  ///
  /// In en, this message translates to:
  /// **'We’ll text you when it’s out for delivery.'**
  String get shTextWhenOut;

  /// JCF Organic shop (design 19): shTextWhenReady.
  ///
  /// In en, this message translates to:
  /// **'We’ll send your pickup code when it’s ready.'**
  String get shTextWhenReady;

  /// JCF Organic shop (design 19): shTrackOrder.
  ///
  /// In en, this message translates to:
  /// **'Track order'**
  String get shTrackOrder;

  /// JCF Organic shop (design 19): shKeepShopping.
  ///
  /// In en, this message translates to:
  /// **'Keep shopping'**
  String get shKeepShopping;

  /// JCF Organic shop (design 19): shViewOrder.
  ///
  /// In en, this message translates to:
  /// **'View order'**
  String get shViewOrder;

  /// JCF Organic shop (design 19): shHeldUntil.
  ///
  /// In en, this message translates to:
  /// **'Your items are held until {time}, then go back on the shelf. Your cart and delivery details are saved.'**
  String shHeldUntil(String time);

  /// JCF Organic shop (design 19): shHeldMinutes.
  ///
  /// In en, this message translates to:
  /// **'Your items are held for {minutes} minutes, then go back on the shelf. Your cart and delivery details are saved.'**
  String shHeldMinutes(int minutes);

  /// JCF Organic shop (design 19): shHoldExpired.
  ///
  /// In en, this message translates to:
  /// **'The time your items were held for ran out and they went back on the shelf. Go back to your cart to start again.'**
  String get shHoldExpired;

  /// JCF Organic shop (design 19): shSoldOutAfterPay.
  ///
  /// In en, this message translates to:
  /// **'Your payment arrived, but an item sold out just before. The shop will refund the full amount to how you paid.'**
  String get shSoldOutAfterPay;

  /// JCF Organic shop (design 19): shMyOrders.
  ///
  /// In en, this message translates to:
  /// **'My orders'**
  String get shMyOrders;

  /// JCF Organic shop (design 19): shOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'On the way'**
  String get shOnTheWay;

  /// JCF Organic shop (design 19): shEarlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get shEarlier;

  /// JCF Organic shop (design 19): shOrderMeta.
  ///
  /// In en, this message translates to:
  /// **'{date} · {items} · {how}'**
  String shOrderMeta(String date, String items, String how);

  /// JCF Organic shop (design 19): shHowDelivery.
  ///
  /// In en, this message translates to:
  /// **'delivery'**
  String get shHowDelivery;

  /// JCF Organic shop (design 19): shHowPickup.
  ///
  /// In en, this message translates to:
  /// **'pickup'**
  String get shHowPickup;

  /// JCF Organic shop (design 19): shSoldOutMeta.
  ///
  /// In en, this message translates to:
  /// **'sold out after payment'**
  String get shSoldOutMeta;

  /// JCF Organic shop (design 19): shStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for payment'**
  String get shStatusPending;

  /// JCF Organic shop (design 19): shStatusPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get shStatusPaid;

  /// JCF Organic shop (design 19): shStatusPacked.
  ///
  /// In en, this message translates to:
  /// **'Packed'**
  String get shStatusPacked;

  /// JCF Organic shop (design 19): shStatusReady.
  ///
  /// In en, this message translates to:
  /// **'Ready for pickup'**
  String get shStatusReady;

  /// JCF Organic shop (design 19): shStatusOut.
  ///
  /// In en, this message translates to:
  /// **'Out for delivery'**
  String get shStatusOut;

  /// JCF Organic shop (design 19): shStatusDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get shStatusDelivered;

  /// JCF Organic shop (design 19): shStatusCollected.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get shStatusCollected;

  /// JCF Organic shop (design 19): shStatusExpired.
  ///
  /// In en, this message translates to:
  /// **'Not paid'**
  String get shStatusExpired;

  /// JCF Organic shop (design 19): shStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get shStatusCancelled;

  /// JCF Organic shop (design 19): shStatusRefundDue.
  ///
  /// In en, this message translates to:
  /// **'Refund on its way'**
  String get shStatusRefundDue;

  /// JCF Organic shop (design 19): shStatusRefunded.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get shStatusRefunded;

  /// JCF Organic shop (design 19): shNoOrdersTitle.
  ///
  /// In en, this message translates to:
  /// **'No orders yet'**
  String get shNoOrdersTitle;

  /// JCF Organic shop (design 19): shNoOrdersBody.
  ///
  /// In en, this message translates to:
  /// **'When you buy from JCF Organic, your orders, pickup codes and receipts will be here.'**
  String get shNoOrdersBody;

  /// JCF Organic shop (design 19): shVisitShop.
  ///
  /// In en, this message translates to:
  /// **'Visit the shop'**
  String get shVisitShop;

  /// JCF Organic shop (design 19): shNoOrdersNote.
  ///
  /// In en, this message translates to:
  /// **'Ordered on the website? Sign in with the same email or phone and they’ll appear here.'**
  String get shNoOrdersNote;

  /// JCF Organic shop (design 19): shPickupCode.
  ///
  /// In en, this message translates to:
  /// **'Pickup code'**
  String get shPickupCode;

  /// JCF Organic shop (design 19): shShowCode.
  ///
  /// In en, this message translates to:
  /// **'Show this at the shop desk. Collect by {date}.'**
  String shShowCode(String date);

  /// JCF Organic shop (design 19): shAwaitingCode.
  ///
  /// In en, this message translates to:
  /// **'Your pickup code will show here when the order is ready.'**
  String get shAwaitingCode;

  /// JCF Organic shop (design 19): shDirections.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get shDirections;

  /// JCF Organic shop (design 19): shPaidVia.
  ///
  /// In en, this message translates to:
  /// **'Paid · {method}'**
  String shPaidVia(String method);

  /// JCF Organic shop (design 19): shReceipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get shReceipt;

  /// JCF Organic shop (design 19): shGetHelp.
  ///
  /// In en, this message translates to:
  /// **'Get help'**
  String get shGetHelp;

  /// JCF Organic shop (design 19): shSomeoneElse.
  ///
  /// In en, this message translates to:
  /// **'Someone else collecting? They just need the code and your name.'**
  String get shSomeoneElse;

  /// JCF Organic shop (design 19): shCancelOrder.
  ///
  /// In en, this message translates to:
  /// **'Cancel order'**
  String get shCancelOrder;

  /// JCF Organic shop (design 19): shCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this order?'**
  String get shCancelTitle;

  /// JCF Organic shop (design 19): shCancelBody.
  ///
  /// In en, this message translates to:
  /// **'It can be cancelled until the farm packs it. A paid order is refunded in full to how you paid.'**
  String get shCancelBody;

  /// JCF Organic shop (design 19): shCancelKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep order'**
  String get shCancelKeep;

  /// JCF Organic shop (design 19): shCancelled.
  ///
  /// In en, this message translates to:
  /// **'Order cancelled.'**
  String get shCancelled;

  /// JCF Organic shop (design 19): shCancelTooLate.
  ///
  /// In en, this message translates to:
  /// **'The farm has already packed this order, so it can’t be cancelled here. Use Get help.'**
  String get shCancelTooLate;

  /// JCF Organic shop (design 19): shRefundNote.
  ///
  /// In en, this message translates to:
  /// **'The shop is refunding this order in full to how you paid.'**
  String get shRefundNote;

  /// JCF Organic shop (design 19): shRefundedOn.
  ///
  /// In en, this message translates to:
  /// **'Refunded on {date}.'**
  String shRefundedOn(String date);

  /// JCF Organic shop (design 19): shDeliverTo.
  ///
  /// In en, this message translates to:
  /// **'Deliver to'**
  String get shDeliverTo;

  /// JCF Organic shop (design 19): shOrderNotFound.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t find this order on this device. Sign in with the email you ordered with to see it.'**
  String get shOrderNotFound;

  /// JCF Organic shop (design 19): shTrackTitle.
  ///
  /// In en, this message translates to:
  /// **'Track order'**
  String get shTrackTitle;

  /// JCF Organic shop (design 19): shArrivingToday.
  ///
  /// In en, this message translates to:
  /// **'Arriving today'**
  String get shArrivingToday;

  /// JCF Organic shop (design 19): shArrivingRange.
  ///
  /// In en, this message translates to:
  /// **'Arriving {range}'**
  String shArrivingRange(String range);

  /// JCF Organic shop (design 19): shToAddress.
  ///
  /// In en, this message translates to:
  /// **'To {address}'**
  String shToAddress(String address);

  /// JCF Organic shop (design 19): shAtCentre.
  ///
  /// In en, this message translates to:
  /// **'At {centre}'**
  String shAtCentre(String centre);

  /// JCF Organic shop (design 19): shRiderOnWay.
  ///
  /// In en, this message translates to:
  /// **'{name} is on the way'**
  String shRiderOnWay(String name);

  /// JCF Organic shop (design 19): shRiderCalls.
  ///
  /// In en, this message translates to:
  /// **'{name} will call before arriving'**
  String shRiderCalls(String name);

  /// JCF Organic shop (design 19): shCallRider.
  ///
  /// In en, this message translates to:
  /// **'Call the rider'**
  String get shCallRider;

  /// JCF Organic shop (design 19): shStepPlaced.
  ///
  /// In en, this message translates to:
  /// **'Order placed'**
  String get shStepPlaced;

  /// JCF Organic shop (design 19): shStepPaid.
  ///
  /// In en, this message translates to:
  /// **'Payment confirmed'**
  String get shStepPaid;

  /// JCF Organic shop (design 19): shStepPacked.
  ///
  /// In en, this message translates to:
  /// **'Packed at the farm'**
  String get shStepPacked;

  /// JCF Organic shop (design 19): shStepOut.
  ///
  /// In en, this message translates to:
  /// **'Out for delivery'**
  String get shStepOut;

  /// JCF Organic shop (design 19): shStepDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get shStepDelivered;

  /// JCF Organic shop (design 19): shStepReady.
  ///
  /// In en, this message translates to:
  /// **'Ready for pickup'**
  String get shStepReady;

  /// JCF Organic shop (design 19): shStepCollected.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get shStepCollected;

  /// JCF Organic shop (design 19): shStepNext.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get shStepNext;

  /// JCF Organic shop (design 19): shNoLiveMap.
  ///
  /// In en, this message translates to:
  /// **'Staff mark each step as it happens. There’s no live map; the rider calls before arriving.'**
  String get shNoLiveMap;

  /// JCF Organic shop (design 19): shStepDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get shStepDone;

  /// JCF Organic shop (design 19): shStepNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get shStepNow;

  /// JCF Organic shop (design 19): shReceiptKind.
  ///
  /// In en, this message translates to:
  /// **'JCF Organic · sales receipt'**
  String get shReceiptKind;

  /// JCF Organic shop (design 19): shReceiptNo.
  ///
  /// In en, this message translates to:
  /// **'Receipt no.'**
  String get shReceiptNo;

  /// JCF Organic shop (design 19): shPaidBy.
  ///
  /// In en, this message translates to:
  /// **'Paid by'**
  String get shPaidBy;

  /// JCF Organic shop (design 19): shPaymentRef.
  ///
  /// In en, this message translates to:
  /// **'Payment ref.'**
  String get shPaymentRef;

  /// JCF Organic shop (design 19): shOrderOn.
  ///
  /// In en, this message translates to:
  /// **'{reference} · {date}'**
  String shOrderOn(String reference, String date);

  /// JCF Organic shop (design 19): shShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shShare;

  /// JCF Organic shop (design 19): shSavePdf.
  ///
  /// In en, this message translates to:
  /// **'Save PDF'**
  String get shSavePdf;

  /// JCF Organic shop (design 19): shReceiptFoot.
  ///
  /// In en, this message translates to:
  /// **'A purchase from JCF Organic. It isn’t a donation, so it doesn’t count toward My giving.'**
  String get shReceiptFoot;

  /// JCF Organic shop (design 19): shReceiptShareText.
  ///
  /// In en, this message translates to:
  /// **'JCF Organic sales receipt {number}: {amount} for order {reference}, {date}.'**
  String shReceiptShareText(
    String number,
    String amount,
    String reference,
    String date,
  );

  /// JCF Organic shop (design 19): shShareFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open sharing. Please try again.'**
  String get shShareFailed;

  /// JCF Organic shop (design 19): shPdfFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t get the PDF. Please try again.'**
  String get shPdfFailed;

  /// JCF Organic shop (design 19): shReceiptNotReady.
  ///
  /// In en, this message translates to:
  /// **'The receipt is ready once the payment is confirmed.'**
  String get shReceiptNotReady;

  /// JCF Organic shop (design 19): shLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load the shop'**
  String get shLoadError;

  /// JCF Organic shop (design 19): shDateRange.
  ///
  /// In en, this message translates to:
  /// **'{from} – {to}'**
  String shDateRange(String from, String to);

  /// Profile & membership (design 20): pfClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get pfClose;

  /// Profile & membership (design 20): pfEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get pfEdit;

  /// Profile & membership (design 20): pfChangePhotoFor.
  ///
  /// In en, this message translates to:
  /// **'Profile photo of {name}. Change photo'**
  String pfChangePhotoFor(String name);

  /// Profile & membership (design 20): pfStudentLevel.
  ///
  /// In en, this message translates to:
  /// **'Student · Level {level}'**
  String pfStudentLevel(int level);

  /// Profile & membership (design 20): pfStudentLevelLong.
  ///
  /// In en, this message translates to:
  /// **'Student, Level {level}'**
  String pfStudentLevelLong(int level);

  /// Profile & membership (design 20): pfPersonalInfo.
  ///
  /// In en, this message translates to:
  /// **'Personal information'**
  String get pfPersonalInfo;

  /// Profile & membership (design 20): pfPersonalInfoSub.
  ///
  /// In en, this message translates to:
  /// **'Name, date of birth, profession'**
  String get pfPersonalInfoSub;

  /// Profile & membership (design 20): pfContactInfo.
  ///
  /// In en, this message translates to:
  /// **'Contact information'**
  String get pfContactInfo;

  /// Profile & membership (design 20): pfPreferredCentre.
  ///
  /// In en, this message translates to:
  /// **'Preferred centre'**
  String get pfPreferredCentre;

  /// Profile & membership (design 20): pfStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Membership & student status'**
  String get pfStatusTitle;

  /// Profile & membership (design 20): pfNoStatus.
  ///
  /// In en, this message translates to:
  /// **'Set by the office'**
  String get pfNoStatus;

  /// Profile & membership (design 20): pfActivitySub.
  ///
  /// In en, this message translates to:
  /// **'Registrations, orders, giving and more'**
  String get pfActivitySub;

  /// Profile & membership (design 20): pfChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile changes'**
  String get pfChangesTitle;

  /// Profile & membership (design 20): pfChangesSub.
  ///
  /// In en, this message translates to:
  /// **'Changes you sent to the office'**
  String get pfChangesSub;

  /// Profile & membership (design 20): pfPendingNote.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change is waiting for the office. Tap to see it.} other{{count} changes are waiting for the office. Tap to see them.}}'**
  String pfPendingNote(int count);

  /// Profile & membership (design 20): pfCardWorksOffline.
  ///
  /// In en, this message translates to:
  /// **'Works offline'**
  String get pfCardWorksOffline;

  /// Profile & membership (design 20): pfCardRowSub.
  ///
  /// In en, this message translates to:
  /// **'{number} · works offline'**
  String pfCardRowSub(String number);

  /// Profile & membership (design 20): pfPhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile photo'**
  String get pfPhotoTitle;

  /// Profile & membership (design 20): pfPhotoNote.
  ///
  /// In en, this message translates to:
  /// **'Your photo goes on your membership card, so the office checks it first. Face the camera, no hat or sunglasses, no filters.'**
  String get pfPhotoNote;

  /// Profile & membership (design 20): pfPhotosUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Profile photos aren’t open yet. Your card shows your initials until they are.'**
  String get pfPhotosUnavailable;

  /// Profile & membership (design 20): pfTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get pfTakePhoto;

  /// Profile & membership (design 20): pfChoosePhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose from your photos'**
  String get pfChoosePhoto;

  /// Profile & membership (design 20): pfRemovePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get pfRemovePhoto;

  /// Profile & membership (design 20): pfCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get pfCancel;

  /// Profile & membership (design 20): pfRemovePhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove your photo?'**
  String get pfRemovePhotoTitle;

  /// Profile & membership (design 20): pfRemovePhotoBody.
  ///
  /// In en, this message translates to:
  /// **'It comes off your profile and card straight away. Your card will show your initials.'**
  String get pfRemovePhotoBody;

  /// Profile & membership (design 20): pfPhotoRemoved.
  ///
  /// In en, this message translates to:
  /// **'Photo removed'**
  String get pfPhotoRemoved;

  /// Profile & membership (design 20): pfPhotoAdded.
  ///
  /// In en, this message translates to:
  /// **'New photo added to your changes'**
  String get pfPhotoAdded;

  /// Profile & membership (design 20): pfReviewChanges.
  ///
  /// In en, this message translates to:
  /// **'Review changes'**
  String get pfReviewChanges;

  /// Profile & membership (design 20): pfReviewChangesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Review 1 change} other{Review {count} changes}}'**
  String pfReviewChangesCount(int count);

  /// Profile & membership (design 20): pfOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'{label} (optional)'**
  String pfOptionalLabel(String label);

  /// Profile & membership (design 20): pfFieldWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the office to check a change'**
  String get pfFieldWaiting;

  /// Profile & membership (design 20): pfOfficeChecks.
  ///
  /// In en, this message translates to:
  /// **'The office checks changes before they show, usually within 2 working days.'**
  String get pfOfficeChecks;

  /// Profile & membership (design 20): pfOfficeOnlyNote.
  ///
  /// In en, this message translates to:
  /// **'Parents’ names, religion and how you heard about JCF are kept by the office. Ask your centre to change them.'**
  String get pfOfficeOnlyNote;

  /// Profile & membership (design 20): pfPhoto.
  ///
  /// In en, this message translates to:
  /// **'Profile photo'**
  String get pfPhoto;

  /// Profile & membership (design 20): pfNewPhotoInChanges.
  ///
  /// In en, this message translates to:
  /// **'New photo in your changes'**
  String get pfNewPhotoInChanges;

  /// Profile & membership (design 20): pfPhotoOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional · checked by the office'**
  String get pfPhotoOptional;

  /// Profile & membership (design 20): pfChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get pfChange;

  /// Profile & membership (design 20): pfGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get pfGender;

  /// Profile & membership (design 20): pfFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get pfFemale;

  /// Profile & membership (design 20): pfMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get pfMale;

  /// Profile & membership (design 20): pfDateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get pfDateOfBirth;

  /// Profile & membership (design 20): pfFullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get pfFullName;

  /// Profile & membership (design 20): pfProfession.
  ///
  /// In en, this message translates to:
  /// **'Profession'**
  String get pfProfession;

  /// Profile & membership (design 20): pfResidence.
  ///
  /// In en, this message translates to:
  /// **'Where you live'**
  String get pfResidence;

  /// Profile & membership (design 20): pfHometown.
  ///
  /// In en, this message translates to:
  /// **'Hometown'**
  String get pfHometown;

  /// Profile & membership (design 20): pfCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get pfCountry;

  /// Profile & membership (design 20): pfPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get pfPhone;

  /// Profile & membership (design 20): pfOtherPhone.
  ///
  /// In en, this message translates to:
  /// **'Other phone'**
  String get pfOtherPhone;

  /// Profile & membership (design 20): pfEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get pfEmail;

  /// Profile & membership (design 20): pfPhoneNote.
  ///
  /// In en, this message translates to:
  /// **'Your centre can reach you on this number. You sign in with your email.'**
  String get pfPhoneNote;

  /// Profile & membership (design 20): pfSignInWithThis.
  ///
  /// In en, this message translates to:
  /// **'you sign in with this'**
  String get pfSignInWithThis;

  /// Profile & membership (design 20): pfVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get pfVerified;

  /// Profile & membership (design 20): pfEmailConfirmedNote.
  ///
  /// In en, this message translates to:
  /// **'New email {email} confirmed. It changes once the office approves.'**
  String pfEmailConfirmedNote(String email);

  /// Profile & membership (design 20): pfEmailCodeNote.
  ///
  /// In en, this message translates to:
  /// **'To change it we’ll send a code to the new email first.'**
  String get pfEmailCodeNote;

  /// Profile & membership (design 20): pfChangeEmail.
  ///
  /// In en, this message translates to:
  /// **'Change sign-in email'**
  String get pfChangeEmail;

  /// Profile & membership (design 20): pfLeaderContact.
  ///
  /// In en, this message translates to:
  /// **'Centre leader can contact me'**
  String get pfLeaderContact;

  /// Profile & membership (design 20): pfLeaderContactSub.
  ///
  /// In en, this message translates to:
  /// **'Phone and email shown to your centre leader'**
  String get pfLeaderContactSub;

  /// Profile & membership (design 20): pfErrInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter an email address like name@example.com.'**
  String get pfErrInvalidEmail;

  /// Profile & membership (design 20): pfEmailConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Email confirmed. Review your changes to send it.'**
  String get pfEmailConfirmed;

  /// Profile & membership (design 20): pfEmailChangeIntro.
  ///
  /// In en, this message translates to:
  /// **'You sign in with your email. We’ll send a code to the new address to check it’s yours; the office then approves the change.'**
  String get pfEmailChangeIntro;

  /// Profile & membership (design 20): the email-change screen's introduction (the change is immediate, D-370).
  ///
  /// In en, this message translates to:
  /// **'You sign in with your email. We’ll send a code to the new address to check it’s yours; it changes as soon as you enter the code.'**
  String get pfEmailChangeIntroNow;

  /// Profile & membership (design 20): after the new email's code is confirmed.
  ///
  /// In en, this message translates to:
  /// **'You now sign in with {email}. Your other devices were signed out.'**
  String pfEmailChanged(String email);

  /// Profile & membership (design 20): pfNewEmail.
  ///
  /// In en, this message translates to:
  /// **'New email'**
  String get pfNewEmail;

  /// Profile & membership (design 20): pfCodeSentTo.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit code to {destination}. It expires in 10 minutes.'**
  String pfCodeSentTo(String destination);

  /// Profile & membership (design 20): pfCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get pfCode;

  /// Profile & membership (design 20): pfSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get pfSendCode;

  /// Profile & membership (design 20): pfConfirmCode.
  ///
  /// In en, this message translates to:
  /// **'Confirm code'**
  String get pfConfirmCode;

  /// Profile & membership (design 20): pfUseAnotherEmail.
  ///
  /// In en, this message translates to:
  /// **'Use another email'**
  String get pfUseAnotherEmail;

  /// Profile & membership (design 20): pfSearchCentres.
  ///
  /// In en, this message translates to:
  /// **'Search centres'**
  String get pfSearchCentres;

  /// Profile & membership (design 20): pfNoCentresFound.
  ///
  /// In en, this message translates to:
  /// **'No centre matches that search.'**
  String get pfNoCentresFound;

  /// Profile & membership (design 20): pfNoCentre.
  ///
  /// In en, this message translates to:
  /// **'No centre yet'**
  String get pfNoCentre;

  /// Profile & membership (design 20): pfFollowOnline.
  ///
  /// In en, this message translates to:
  /// **'I follow online'**
  String get pfFollowOnline;

  /// Profile & membership (design 20): pfCentreMoveNote.
  ///
  /// In en, this message translates to:
  /// **'Moving centres? The office will introduce you to the new centre leader once it’s approved.'**
  String get pfCentreMoveNote;

  /// Profile & membership (design 20): pfCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get pfCurrent;

  /// Profile & membership (design 20): pfSent.
  ///
  /// In en, this message translates to:
  /// **'Sent to the office'**
  String get pfSent;

  /// Profile & membership (design 20): pfSendChanges.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Send 1 change} other{Send {count} changes}}'**
  String pfSendChanges(int count);

  /// Profile & membership (design 20): pfNoChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to send yet'**
  String get pfNoChangesTitle;

  /// Profile & membership (design 20): pfNoChangesBody.
  ///
  /// In en, this message translates to:
  /// **'Change your details first, then come back here to send them to the office.'**
  String get pfNoChangesBody;

  /// Profile & membership (design 20): pfBackToProfile.
  ///
  /// In en, this message translates to:
  /// **'Back to my profile'**
  String get pfBackToProfile;

  /// Profile & membership (design 20): pfReviewIntro.
  ///
  /// In en, this message translates to:
  /// **'These go to the office together. Nothing changes until they’re approved.'**
  String get pfReviewIntro;

  /// Profile & membership (design 20): pfNoteForOffice.
  ///
  /// In en, this message translates to:
  /// **'Note for the office'**
  String get pfNoteForOffice;

  /// Profile & membership (design 20): pfUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get pfUndo;

  /// Profile & membership (design 20): pfUndoField.
  ///
  /// In en, this message translates to:
  /// **'Undo the change to {field}'**
  String pfUndoField(String field);

  /// Profile & membership (design 20): pfWasValue.
  ///
  /// In en, this message translates to:
  /// **'Was: {value}'**
  String pfWasValue(String value);

  /// Profile & membership (design 20): pfInitialsOnly.
  ///
  /// In en, this message translates to:
  /// **'Initials only'**
  String get pfInitialsOnly;

  /// Profile & membership (design 20): pfNewPhoto.
  ///
  /// In en, this message translates to:
  /// **'New photo'**
  String get pfNewPhoto;

  /// Profile & membership (design 20): pfNotGiven.
  ///
  /// In en, this message translates to:
  /// **'Not given'**
  String get pfNotGiven;

  /// Profile & membership (design 20): pfNoRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'No changes sent'**
  String get pfNoRequestsTitle;

  /// Profile & membership (design 20): pfNoRequestsBody.
  ///
  /// In en, this message translates to:
  /// **'When you change your details, you can follow the office’s check here.'**
  String get pfNoRequestsBody;

  /// Profile & membership (design 20): pfEarlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get pfEarlier;

  /// Profile & membership (design 20): pfWithdrawTitle.
  ///
  /// In en, this message translates to:
  /// **'Withdraw this request?'**
  String get pfWithdrawTitle;

  /// Profile & membership (design 20): pfWithdrawBody.
  ///
  /// In en, this message translates to:
  /// **'Changes still waiting won’t be checked. Your profile keeps its current details.'**
  String get pfWithdrawBody;

  /// Profile & membership (design 20): pfKeepIt.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get pfKeepIt;

  /// Profile & membership (design 20): pfWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get pfWithdraw;

  /// Profile & membership (design 20): pfWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Request withdrawn'**
  String get pfWithdrawn;

  /// Profile & membership (design 20): pfSentOn.
  ///
  /// In en, this message translates to:
  /// **'Sent {date} · usually checked within 2 working days'**
  String pfSentOn(String date);

  /// Profile & membership (design 20): pfShowsCurrentUntil.
  ///
  /// In en, this message translates to:
  /// **'Your profile shows your current details until then.'**
  String get pfShowsCurrentUntil;

  /// Profile & membership (design 20): pfSentOnPlain.
  ///
  /// In en, this message translates to:
  /// **'Sent {date}'**
  String pfSentOnPlain(String date);

  /// Profile & membership (design 20): pfBeforeAfter.
  ///
  /// In en, this message translates to:
  /// **'{before} → {after}'**
  String pfBeforeAfter(String before, String after);

  /// Profile & membership (design 20): pfNotApprovedField.
  ///
  /// In en, this message translates to:
  /// **'{field} not approved:'**
  String pfNotApprovedField(String field);

  /// Profile & membership (design 20): pfNoReasonGiven.
  ///
  /// In en, this message translates to:
  /// **'Ask your centre for the reason.'**
  String get pfNoReasonGiven;

  /// Profile & membership (design 20): pfSendNewPhoto.
  ///
  /// In en, this message translates to:
  /// **'Send a new photo'**
  String get pfSendNewPhoto;

  /// Profile & membership (design 20): pfYourNote.
  ///
  /// In en, this message translates to:
  /// **'Your note: “{note}”'**
  String pfYourNote(String note);

  /// Profile & membership (design 20): pfWithdrawRequest.
  ///
  /// In en, this message translates to:
  /// **'Withdraw this request'**
  String get pfWithdrawRequest;

  /// Profile & membership (design 20): pfWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get pfWaiting;

  /// Profile & membership (design 20): pfApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get pfApproved;

  /// Profile & membership (design 20): pfNotApproved.
  ///
  /// In en, this message translates to:
  /// **'Not approved'**
  String get pfNotApproved;

  /// Profile & membership (design 20): pfWithdrawnBadge.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn'**
  String get pfWithdrawnBadge;

  /// Profile & membership (design 20): pfActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get pfActive;

  /// Profile & membership (design 20): pfInactive.
  ///
  /// In en, this message translates to:
  /// **'Not active'**
  String get pfInactive;

  /// Profile & membership (design 20): pfOnRecordSince.
  ///
  /// In en, this message translates to:
  /// **'on record since {date}'**
  String pfOnRecordSince(String date);

  /// Profile & membership (design 20): pfMemberOpens1.
  ///
  /// In en, this message translates to:
  /// **'Members-only teachings and replays'**
  String get pfMemberOpens1;

  /// Profile & membership (design 20): pfMemberOpens2.
  ///
  /// In en, this message translates to:
  /// **'Live Q&A and member programmes'**
  String get pfMemberOpens2;

  /// Profile & membership (design 20): pfMemberOpens3.
  ///
  /// In en, this message translates to:
  /// **'Centre groups and volunteering'**
  String get pfMemberOpens3;

  /// Profile & membership (design 20): pfLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String pfLevel(int level);

  /// Profile & membership (design 20): pfLevelProgress.
  ///
  /// In en, this message translates to:
  /// **'{title} · {done} of {total} lessons'**
  String pfLevelProgress(String title, int done, int total);

  /// Profile & membership (design 20): pfStudentOpens1.
  ///
  /// In en, this message translates to:
  /// **'Level {level} lessons and practices'**
  String pfStudentOpens1(int level);

  /// Profile & membership (design 20): pfStudentOpens1Plain.
  ///
  /// In en, this message translates to:
  /// **'Your level’s lessons and practices'**
  String get pfStudentOpens1Plain;

  /// Profile & membership (design 20): pfStudentOpens2.
  ///
  /// In en, this message translates to:
  /// **'Student-only sessions with teachers'**
  String get pfStudentOpens2;

  /// Profile & membership (design 20): pfNoStatusBody.
  ///
  /// In en, this message translates to:
  /// **'You’re not recorded as a member or student yet. The office sets this.'**
  String get pfNoStatusBody;

  /// Profile & membership (design 20): pfStatusSetByOffice.
  ///
  /// In en, this message translates to:
  /// **'Status is set by the office. Think something’s wrong?'**
  String get pfStatusSetByOffice;

  /// Profile & membership (design 20): pfContactYourCentre.
  ///
  /// In en, this message translates to:
  /// **'Contact your centre'**
  String get pfContactYourCentre;

  /// Profile & membership (design 20): pfWhatItOpens.
  ///
  /// In en, this message translates to:
  /// **'What it opens in the app'**
  String get pfWhatItOpens;

  /// Profile & membership (design 20): pfCardOfflineNote.
  ///
  /// In en, this message translates to:
  /// **'You’re offline. This is the card saved on your phone, last updated {date}.'**
  String pfCardOfflineNote(String date);

  /// Profile & membership (design 20): pfShowQr.
  ///
  /// In en, this message translates to:
  /// **'Show my QR code'**
  String get pfShowQr;

  /// Profile & membership (design 20): pfQrStopped.
  ///
  /// In en, this message translates to:
  /// **'Your card’s code isn’t working right now. Contact your centre for a new one.'**
  String get pfQrStopped;

  /// Profile & membership (design 20): pfCardInactive.
  ///
  /// In en, this message translates to:
  /// **'Your membership isn’t active, so the card has no code. Contact your centre if this is wrong.'**
  String get pfCardInactive;

  /// Profile & membership (design 20): pfStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get pfStatus;

  /// Profile & membership (design 20): pfLastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated'**
  String get pfLastUpdated;

  /// Profile & membership (design 20): pfOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get pfOffline;

  /// Profile & membership (design 20): pfSavedOnPhone.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone'**
  String get pfSavedOnPhone;

  /// Profile & membership (design 20): pfCardValidNote.
  ///
  /// In en, this message translates to:
  /// **'The card is only valid in the app. If your status changes, it updates the next time you’re online.'**
  String get pfCardValidNote;

  /// Profile & membership (design 20): pfNumberOnItsWay.
  ///
  /// In en, this message translates to:
  /// **'Number on its way'**
  String get pfNumberOnItsWay;

  /// Profile & membership (design 20): pfQrLabel.
  ///
  /// In en, this message translates to:
  /// **'Membership QR code for {name}'**
  String pfQrLabel(String name);

  /// Profile & membership (design 20): pfNewCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Get a new code?'**
  String get pfNewCodeTitle;

  /// Profile & membership (design 20): pfNewCodeBody.
  ///
  /// In en, this message translates to:
  /// **'Your old QR code stops working straight away, including any copy someone made of it.'**
  String get pfNewCodeBody;

  /// Profile & membership (design 20): pfGetNewCode.
  ///
  /// In en, this message translates to:
  /// **'Get a new code'**
  String get pfGetNewCode;

  /// Profile & membership (design 20): pfNewCodeDone.
  ///
  /// In en, this message translates to:
  /// **'New code ready. The old one no longer works.'**
  String get pfNewCodeDone;

  /// Profile & membership (design 20): pfQrTitle.
  ///
  /// In en, this message translates to:
  /// **'Membership QR code'**
  String get pfQrTitle;

  /// Profile & membership (design 20): pfQrUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No QR code right now'**
  String get pfQrUnavailable;

  /// Profile & membership (design 20): pfFullScreen.
  ///
  /// In en, this message translates to:
  /// **'Show full screen'**
  String get pfFullScreen;

  /// Profile & membership (design 20): pfUseItFor.
  ///
  /// In en, this message translates to:
  /// **'Use it for'**
  String get pfUseItFor;

  /// Profile & membership (design 20): pfUse1.
  ///
  /// In en, this message translates to:
  /// **'Checking in at your centre'**
  String get pfUse1;

  /// Profile & membership (design 20): pfUse2.
  ///
  /// In en, this message translates to:
  /// **'Entry to member programmes'**
  String get pfUse2;

  /// Profile & membership (design 20): pfUse3.
  ///
  /// In en, this message translates to:
  /// **'Collecting shop orders'**
  String get pfUse3;

  /// Profile & membership (design 20): pfDontPost.
  ///
  /// In en, this message translates to:
  /// **'Don’t post it online. If you think someone has copied it, get a new code.'**
  String get pfDontPost;

  /// Profile & membership (design 20): pfBrightnessRaised.
  ///
  /// In en, this message translates to:
  /// **'Brightness raised'**
  String get pfBrightnessRaised;

  /// Profile & membership (design 20): pfFoundationName.
  ///
  /// In en, this message translates to:
  /// **'Jan Cosmic Foundation'**
  String get pfFoundationName;

  /// Profile & membership (design 20): pfWorksOfflineHold.
  ///
  /// In en, this message translates to:
  /// **'Works offline · hold steady for the scanner'**
  String get pfWorksOfflineHold;

  /// Profile & membership (design 20): pfKindRegistrations.
  ///
  /// In en, this message translates to:
  /// **'Registrations'**
  String get pfKindRegistrations;

  /// Profile & membership (design 20): pfKindEvents.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get pfKindEvents;

  /// Profile & membership (design 20): pfKindOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get pfKindOrders;

  /// Profile & membership (design 20): pfKindGiving.
  ///
  /// In en, this message translates to:
  /// **'Giving'**
  String get pfKindGiving;

  /// Profile & membership (design 20): pfKindDownloads.
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get pfKindDownloads;

  /// Profile & membership (design 20): pfKindLearning.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get pfKindLearning;

  /// Profile & membership (design 20): pfKindPractice.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get pfKindPractice;

  /// Profile & membership (design 20): pfKindVolunteering.
  ///
  /// In en, this message translates to:
  /// **'Volunteering'**
  String get pfKindVolunteering;

  /// Profile & membership (design 20): pfActRegistered.
  ///
  /// In en, this message translates to:
  /// **'Registered for {title}'**
  String pfActRegistered(String title);

  /// Profile & membership (design 20): pfActSignedUp.
  ///
  /// In en, this message translates to:
  /// **'Signed up for {title}'**
  String pfActSignedUp(String title);

  /// Profile & membership (design 20): pfActOrder.
  ///
  /// In en, this message translates to:
  /// **'Shop order placed'**
  String get pfActOrder;

  /// Profile & membership (design 20): pfActGift.
  ///
  /// In en, this message translates to:
  /// **'Gift to {title}'**
  String pfActGift(String title);

  /// Profile & membership (design 20): pfActGiftGeneral.
  ///
  /// In en, this message translates to:
  /// **'Gift to JCF'**
  String get pfActGiftGeneral;

  /// Profile & membership (design 20): pfActDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Downloaded {title}'**
  String pfActDownloaded(String title);

  /// Profile & membership (design 20): pfActLevelDone.
  ///
  /// In en, this message translates to:
  /// **'Completed {title}'**
  String pfActLevelDone(String title);

  /// Profile & membership (design 20): pfActLessonDone.
  ///
  /// In en, this message translates to:
  /// **'Finished {title}'**
  String pfActLessonDone(String title);

  /// Profile & membership (design 20): pfActPracticeSession.
  ///
  /// In en, this message translates to:
  /// **'Practice session'**
  String get pfActPracticeSession;

  /// Profile & membership (design 20): pfMediaVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get pfMediaVideo;

  /// Profile & membership (design 20): pfMediaAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get pfMediaAudio;

  /// Profile & membership (design 20): pfSizeMb.
  ///
  /// In en, this message translates to:
  /// **'{size} MB'**
  String pfSizeMb(int size);

  /// Profile & membership (design 20): pfMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute} other{{count} minutes}}'**
  String pfMinutes(int count);

  /// Profile & membership (design 20): pfHoursLogged.
  ///
  /// In en, this message translates to:
  /// **'{hours} hours logged'**
  String pfHoursLogged(String hours);

  /// Profile & membership (design 20): pfStatusConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get pfStatusConfirmed;

  /// Profile & membership (design 20): pfStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for payment'**
  String get pfStatusPending;

  /// Profile & membership (design 20): pfStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get pfStatusCancelled;

  /// Profile & membership (design 20): pfStatusWaitlisted.
  ///
  /// In en, this message translates to:
  /// **'On the waiting list'**
  String get pfStatusWaitlisted;

  /// Profile & membership (design 20): pfTodayDate.
  ///
  /// In en, this message translates to:
  /// **'Today · {date}'**
  String pfTodayDate(String date);

  /// Profile & membership (design 20): pfYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get pfYesterday;

  /// Profile & membership (design 20): pfAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get pfAll;

  /// Profile & membership (design 20): pfActivityEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get pfActivityEmptyTitle;

  /// Profile & membership (design 20): pfActivityEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Registrations, orders, gifts, lessons and practice you do will show here.'**
  String get pfActivityEmptyBody;

  /// Profile & membership (design 20): pfShowOlder.
  ///
  /// In en, this message translates to:
  /// **'Show older'**
  String get pfShowOlder;

  /// Profile & membership (design 20): pfActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get pfActivity;

  /// Profile & membership (design 20): pfActivityGoneTitle.
  ///
  /// In en, this message translates to:
  /// **'This entry isn’t available'**
  String get pfActivityGoneTitle;

  /// Profile & membership (design 20): pfActivityGoneBody.
  ///
  /// In en, this message translates to:
  /// **'It may have been removed from your activity.'**
  String get pfActivityGoneBody;

  /// Profile & membership (design 20): pfRemoveActivityTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove from your activity?'**
  String get pfRemoveActivityTitle;

  /// Profile & membership (design 20): pfRemoveActivityBody.
  ///
  /// In en, this message translates to:
  /// **'It disappears from this list only. Your progress and streak still count it.'**
  String get pfRemoveActivityBody;

  /// Profile & membership (design 20): pfRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get pfRemove;

  /// Profile & membership (design 20): pfRemovedFromActivity.
  ///
  /// In en, this message translates to:
  /// **'Removed from your activity'**
  String get pfRemovedFromActivity;

  /// Profile & membership (design 20): pfWhen.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get pfWhen;

  /// Profile & membership (design 20): pfLength.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get pfLength;

  /// Profile & membership (design 20): pfRecorded.
  ///
  /// In en, this message translates to:
  /// **'Recorded'**
  String get pfRecorded;

  /// Profile & membership (design 20): pfRecordedInApp.
  ///
  /// In en, this message translates to:
  /// **'In the app'**
  String get pfRecordedInApp;

  /// Profile & membership (design 20): pfReference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get pfReference;

  /// Profile & membership (design 20): pfAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get pfAmount;

  /// Profile & membership (design 20): pfHours.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get pfHours;

  /// Profile & membership (design 20): pfStarts.
  ///
  /// In en, this message translates to:
  /// **'Starts'**
  String get pfStarts;

  /// Profile & membership (design 20): pfThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get pfThisWeek;

  /// Profile & membership (design 20): pfSessions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 session} other{{count} sessions}}'**
  String pfSessions(int count);

  /// Profile & membership (design 20): pfInARow.
  ///
  /// In en, this message translates to:
  /// **'In a row'**
  String get pfInARow;

  /// Profile & membership (design 20): pfDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String pfDays(int count);

  /// Profile & membership (design 20): pfOpenOriginal.
  ///
  /// In en, this message translates to:
  /// **'Open the full record'**
  String get pfOpenOriginal;

  /// Profile & membership (design 20): pfRemoveFromActivity.
  ///
  /// In en, this message translates to:
  /// **'Remove from my activity'**
  String get pfRemoveFromActivity;

  /// Profile & membership (design 20): pfLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load this'**
  String get pfLoadError;

  /// Profile & membership (design 20): pfLoadErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get pfLoadErrorBody;

  /// Profile & membership (design 20): pfTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get pfTryAgain;

  /// Profile & membership (design 20): pfSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to see your profile'**
  String get pfSignInTitle;

  /// Profile & membership (design 20): pfSignInBody.
  ///
  /// In en, this message translates to:
  /// **'Your details, membership card and activity are kept with your account.'**
  String get pfSignInBody;

  /// Profile & membership (design 20): pfErrFieldPending.
  ///
  /// In en, this message translates to:
  /// **'That detail already has a change waiting for the office.'**
  String get pfErrFieldPending;

  /// Profile & membership (design 20): pfErrEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'That email is already on another record. Ask your centre to help.'**
  String get pfErrEmailInUse;

  /// Profile & membership (design 20): pfErrEmailNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Confirm the new email with its code first.'**
  String get pfErrEmailNotVerified;

  /// Profile & membership (design 20): pfErrInvalidCode.
  ///
  /// In en, this message translates to:
  /// **'That code isn’t right or has expired.'**
  String get pfErrInvalidCode;

  /// Profile & membership (design 20): pfErrTooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Ask for a new code.'**
  String get pfErrTooManyAttempts;

  /// Profile & membership (design 20): pfErrInvalidValue.
  ///
  /// In en, this message translates to:
  /// **'Check {field} and try again.'**
  String pfErrInvalidValue(String field);

  /// Profile & membership (design 20): pfErrNothingChanged.
  ///
  /// In en, this message translates to:
  /// **'Nothing has changed.'**
  String get pfErrNothingChanged;

  /// Profile & membership (design 20): pfErrPhoto.
  ///
  /// In en, this message translates to:
  /// **'That photo couldn’t be used. Try another one.'**
  String get pfErrPhoto;

  /// Profile & membership (design 20): pfErrNotPending.
  ///
  /// In en, this message translates to:
  /// **'The office has already checked this request.'**
  String get pfErrNotPending;

  /// Profile & membership (design 20): pfErrGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get pfErrGeneric;

  /// Settings & system states (design 21–22): stateLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get stateLoading;

  /// Settings & system states (design 21–22): stateStillLoading.
  ///
  /// In en, this message translates to:
  /// **'Still loading…'**
  String get stateStillLoading;

  /// Settings & system states (design 21–22): stateErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t load this'**
  String get stateErrorTitle;

  /// Settings & system states (design 21–22): stateErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get stateErrorBody;

  /// Settings & system states (design 21–22): stateTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get stateTryAgain;

  /// Settings & system states (design 21–22): stateRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get stateRetry;

  /// Settings & system states (design 21–22): stateReportProblem.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get stateReportProblem;

  /// Settings & system states (design 21–22): stateOfflineSaved.
  ///
  /// In en, this message translates to:
  /// **'Offline. Showing a saved copy.'**
  String get stateOfflineSaved;

  /// Settings & system states (design 21–22): stateOfflineSavedAgo.
  ///
  /// In en, this message translates to:
  /// **'Offline. Showing a saved copy. Last updated: {when}.'**
  String stateOfflineSavedAgo(String when);

  /// Settings & system states (design 21–22): stateNotDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Not downloaded'**
  String get stateNotDownloaded;

  /// Settings & system states (design 21–22): stateNeedsConnection.
  ///
  /// In en, this message translates to:
  /// **'This needs a connection'**
  String get stateNeedsConnection;

  /// Settings & system states (design 21–22): stateNeedsConnectionBody.
  ///
  /// In en, this message translates to:
  /// **'This isn’t saved on this phone. Connect to open it, or download it next time.'**
  String get stateNeedsConnectionBody;

  /// Settings & system states (design 21–22): stateNeedsConnectionBodyNamed.
  ///
  /// In en, this message translates to:
  /// **'{title} isn’t saved on this phone. Connect to open it, or download it next time.'**
  String stateNeedsConnectionBodyNamed(String title);

  /// Settings & system states (design 21–22): stateOpenDownloads.
  ///
  /// In en, this message translates to:
  /// **'Open my downloads'**
  String get stateOpenDownloads;

  /// Settings & system states (design 21–22): stateNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get stateNotAvailable;

  /// Settings & system states (design 21–22): stateAccessDeniedTitle.
  ///
  /// In en, this message translates to:
  /// **'This isn’t open to your account'**
  String get stateAccessDeniedTitle;

  /// Settings & system states (design 21–22): stateAccessDeniedBody.
  ///
  /// In en, this message translates to:
  /// **'Your access has ended or was changed by your centre. If that’s unexpected, they can help.'**
  String get stateAccessDeniedBody;

  /// Settings & system states (design 21–22): stateContactCentre.
  ///
  /// In en, this message translates to:
  /// **'Contact your centre'**
  String get stateContactCentre;

  /// Settings & system states (design 21–22): stateGoBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get stateGoBack;

  /// Settings & system states (design 21–22): stateMembersEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get stateMembersEyebrow;

  /// Settings & system states (design 21–22): stateStudentsEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get stateStudentsEyebrow;

  /// Settings & system states (design 21–22): stateMemberOnlyTitle.
  ///
  /// In en, this message translates to:
  /// **'For JCF members'**
  String get stateMemberOnlyTitle;

  /// Settings & system states (design 21–22): stateMemberOnlyBody.
  ///
  /// In en, this message translates to:
  /// **'This is for members of a JCF centre. Sign in with the email your centre has on record.'**
  String get stateMemberOnlyBody;

  /// Settings & system states (design 21–22): stateFindCentre.
  ///
  /// In en, this message translates to:
  /// **'Find a centre to become a member'**
  String get stateFindCentre;

  /// Settings & system states (design 21–22): stateStudentOnlyTitle.
  ///
  /// In en, this message translates to:
  /// **'Part of the student path'**
  String get stateStudentOnlyTitle;

  /// Settings & system states (design 21–22): stateStudentOnlyBody.
  ///
  /// In en, this message translates to:
  /// **'Your account opens general teachings. This belongs to the student path — ask your centre about enrolling.'**
  String get stateStudentOnlyBody;

  /// Settings & system states (design 21–22): stateStudentOnlyBodyNamed.
  ///
  /// In en, this message translates to:
  /// **'Your account opens general teachings. This belongs to the {program} programme — ask your centre about enrolling.'**
  String stateStudentOnlyBodyNamed(String program);

  /// Settings & system states (design 21–22): stateAboutStudentPath.
  ///
  /// In en, this message translates to:
  /// **'About the student path'**
  String get stateAboutStudentPath;

  /// Settings & system states (design 21–22): stateBackToPublic.
  ///
  /// In en, this message translates to:
  /// **'Back to public teachings'**
  String get stateBackToPublic;

  /// Settings & system states (design 21–22): statePaymentPending.
  ///
  /// In en, this message translates to:
  /// **'Payment pending'**
  String get statePaymentPending;

  /// Settings & system states (design 21–22): statePaymentPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'We haven’t confirmed your payment yet'**
  String get statePaymentPendingTitle;

  /// Settings & system states (design 21–22): statePaymentPendingBody.
  ///
  /// In en, this message translates to:
  /// **'If you completed it on Paystack, nothing is lost — we confirm automatically within a few minutes.'**
  String get statePaymentPendingBody;

  /// Settings & system states (design 21–22): stateReference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get stateReference;

  /// Settings & system states (design 21–22): stateAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get stateAmount;

  /// Settings & system states (design 21–22): statePaidCheckNow.
  ///
  /// In en, this message translates to:
  /// **'I’ve paid — check now'**
  String get statePaidCheckNow;

  /// Settings & system states (design 21–22): stateOpenPaystackAgain.
  ///
  /// In en, this message translates to:
  /// **'Open Paystack again'**
  String get stateOpenPaystackAgain;

  /// Settings & system states (design 21–22): stateConfirmingPayment.
  ///
  /// In en, this message translates to:
  /// **'Confirming your payment'**
  String get stateConfirmingPayment;

  /// Settings & system states (design 21–22): stateKeepAppOpen.
  ///
  /// In en, this message translates to:
  /// **'Please keep the app open. This usually takes a few seconds.'**
  String get stateKeepAppOpen;

  /// Settings & system states (design 21–22): stateScanQrTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan a QR code'**
  String get stateScanQrTitle;

  /// Settings & system states (design 21–22): stateScanQrBody.
  ///
  /// In en, this message translates to:
  /// **'To check in at a programme or verify a certificate, the app needs your camera. It’s only used while scanning.'**
  String get stateScanQrBody;

  /// Settings & system states (design 21–22): stateAllowCamera.
  ///
  /// In en, this message translates to:
  /// **'Allow camera'**
  String get stateAllowCamera;

  /// Settings & system states (design 21–22): stateEnterCodeInstead.
  ///
  /// In en, this message translates to:
  /// **'Enter the code instead'**
  String get stateEnterCodeInstead;

  /// Settings & system states (design 21–22): stateCameraOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Camera access is off'**
  String get stateCameraOffTitle;

  /// Settings & system states (design 21–22): stateCameraOffBody.
  ///
  /// In en, this message translates to:
  /// **'You declined camera access earlier, so the app can’t ask again. Turn it on in Settings to take a profile photo or scan codes.'**
  String get stateCameraOffBody;

  /// Settings & system states (design 21–22): stateCameraStep1.
  ///
  /// In en, this message translates to:
  /// **'Open Settings, then Jan Cosmic Foundation'**
  String get stateCameraStep1;

  /// Settings & system states (design 21–22): stateCameraStep2.
  ///
  /// In en, this message translates to:
  /// **'Turn on Camera'**
  String get stateCameraStep2;

  /// Settings & system states (design 21–22): stateOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get stateOpenSettings;

  /// Settings & system states (design 21–22): stateChoosePhotosInstead.
  ///
  /// In en, this message translates to:
  /// **'Choose from photos instead'**
  String get stateChoosePhotosInstead;

  /// Settings & system states (design 21–22): stateSaveToPhotosTitle.
  ///
  /// In en, this message translates to:
  /// **'Save to your photos?'**
  String get stateSaveToPhotosTitle;

  /// Settings & system states (design 21–22): stateSaveToPhotosBody.
  ///
  /// In en, this message translates to:
  /// **'The app needs permission to add this to your photo library. It never reads your existing photos.'**
  String get stateSaveToPhotosBody;

  /// Settings & system states (design 21–22): stateAllowAndSave.
  ///
  /// In en, this message translates to:
  /// **'Allow and save'**
  String get stateAllowAndSave;

  /// Settings & system states (design 21–22): stateShareInstead.
  ///
  /// In en, this message translates to:
  /// **'Share instead'**
  String get stateShareInstead;

  /// Settings & system states (design 21–22): stateShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get stateShare;

  /// Settings & system states (design 21–22): stateShareWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get stateShareWhatsApp;

  /// Settings & system states (design 21–22): stateCopyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get stateCopyLink;

  /// Settings & system states (design 21–22): stateLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get stateLinkCopied;

  /// Settings & system states (design 21–22): stateShareCard.
  ///
  /// In en, this message translates to:
  /// **'Share card'**
  String get stateShareCard;

  /// Settings & system states (design 21–22): stateSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get stateSave;

  /// Settings & system states (design 21–22): stateMoreOptions.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get stateMoreOptions;

  /// Settings & system states (design 21–22): stateKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get stateKeep;

  /// Settings & system states (design 21–22): stGroupLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get stGroupLanguage;

  /// Settings & system states (design 21–22): stGroupNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get stGroupNotifications;

  /// Settings & system states (design 21–22): stGroupMedia.
  ///
  /// In en, this message translates to:
  /// **'Media'**
  String get stGroupMedia;

  /// Settings & system states (design 21–22): stGroupPrivacyAbout.
  ///
  /// In en, this message translates to:
  /// **'Privacy and about'**
  String get stGroupPrivacyAbout;

  /// Settings & system states (design 21–22): stAppLanguage.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get stAppLanguage;

  /// Settings & system states (design 21–22): stContentLanguages.
  ///
  /// In en, this message translates to:
  /// **'Content languages'**
  String get stContentLanguages;

  /// Settings & system states (design 21–22): stNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get stNotifications;

  /// Settings & system states (design 21–22): stPracticeReminders.
  ///
  /// In en, this message translates to:
  /// **'Practice reminders'**
  String get stPracticeReminders;

  /// Settings & system states (design 21–22): stOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get stOff;

  /// Settings & system states (design 21–22): stRemindersOn.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 on} other{{count} on}}'**
  String stRemindersOn(int count);

  /// Settings & system states (design 21–22): stQuality.
  ///
  /// In en, this message translates to:
  /// **'Download quality'**
  String get stQuality;

  /// Settings & system states (design 21–22): stOfflineDownloads.
  ///
  /// In en, this message translates to:
  /// **'Offline downloads'**
  String get stOfflineDownloads;

  /// Settings & system states (design 21–22): stWifiOnly.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi only'**
  String get stWifiOnly;

  /// Settings & system states (design 21–22): stAnyNetwork.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi and mobile data'**
  String get stAnyNetwork;

  /// Settings & system states (design 21–22): stStorage.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get stStorage;

  /// Settings & system states (design 21–22): stDeleteDownloads.
  ///
  /// In en, this message translates to:
  /// **'Delete downloaded content'**
  String get stDeleteDownloads;

  /// Settings & system states (design 21–22): stDataPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Data and privacy'**
  String get stDataPrivacy;

  /// Settings & system states (design 21–22): stTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get stTerms;

  /// Settings & system states (design 21–22): stPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get stPrivacyPolicy;

  /// Settings & system states (design 21–22): stAbout.
  ///
  /// In en, this message translates to:
  /// **'About JCF'**
  String get stAbout;

  /// Settings & system states (design 21–22): stContactSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact and support'**
  String get stContactSupport;

  /// Settings & system states (design 21–22): stHelp.
  ///
  /// In en, this message translates to:
  /// **'Help and support'**
  String get stHelp;

  /// Settings & system states (design 21–22): stAppVersion.
  ///
  /// In en, this message translates to:
  /// **'App version'**
  String get stAppVersion;

  /// Settings & system states (design 21–22): stSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get stSignOut;

  /// Settings & system states (design 21–22): stSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'That didn’t save. Check your connection and try again.'**
  String get stSaveFailed;

  /// Settings & system states (design 21–22): stDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get stDone;

  /// Settings & system states (design 21–22): stWhatOthersSee.
  ///
  /// In en, this message translates to:
  /// **'What others see'**
  String get stWhatOthersSee;

  /// Settings & system states (design 21–22): stNameInGroups.
  ///
  /// In en, this message translates to:
  /// **'Show my name in group lists'**
  String get stNameInGroups;

  /// Settings & system states (design 21–22): stNameInGroupsSub.
  ///
  /// In en, this message translates to:
  /// **'Other members of your groups see your first name'**
  String get stNameInGroupsSub;

  /// Settings & system states (design 21–22): stNameOnTestimonies.
  ///
  /// In en, this message translates to:
  /// **'Show my name on testimonies'**
  String get stNameOnTestimonies;

  /// Settings & system states (design 21–22): stNameOnTestimoniesSub.
  ///
  /// In en, this message translates to:
  /// **'Otherwise new testimonies start as “A member”'**
  String get stNameOnTestimoniesSub;

  /// Settings & system states (design 21–22): stHelpingImprove.
  ///
  /// In en, this message translates to:
  /// **'Helping us improve'**
  String get stHelpingImprove;

  /// Settings & system states (design 21–22): stUsageStats.
  ///
  /// In en, this message translates to:
  /// **'Usage statistics'**
  String get stUsageStats;

  /// Settings & system states (design 21–22): stUsageStatsSub.
  ///
  /// In en, this message translates to:
  /// **'Which screens are used, never what you write'**
  String get stUsageStatsSub;

  /// Settings & system states (design 21–22): stCrashReports.
  ///
  /// In en, this message translates to:
  /// **'Crash reports'**
  String get stCrashReports;

  /// Settings & system states (design 21–22): stCrashReportsSub.
  ///
  /// In en, this message translates to:
  /// **'Sent when the app closes unexpectedly'**
  String get stCrashReportsSub;

  /// Settings & system states (design 21–22): stNoAnalyticsNote.
  ///
  /// In en, this message translates to:
  /// **'The app doesn’t collect usage statistics or crash reports yet. Your choice is kept on this phone and will be followed when they’re added.'**
  String get stNoAnalyticsNote;

  /// Settings & system states (design 21–22): stYourData.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get stYourData;

  /// Settings & system states (design 21–22): stGetCopy.
  ///
  /// In en, this message translates to:
  /// **'Get a copy of my data'**
  String get stGetCopy;

  /// Settings & system states (design 21–22): stGetCopySub.
  ///
  /// In en, this message translates to:
  /// **'Emailed within 30 days'**
  String get stGetCopySub;

  /// Settings & system states (design 21–22): stExportPending.
  ///
  /// In en, this message translates to:
  /// **'Requested · we’ll email it by {date}'**
  String stExportPending(String date);

  /// Settings & system states (design 21–22): stExportSent.
  ///
  /// In en, this message translates to:
  /// **'Sent on {date}. Ask again any time'**
  String stExportSent(String date);

  /// Settings & system states (design 21–22): stExportConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask for a copy of your data?'**
  String get stExportConfirmTitle;

  /// Settings & system states (design 21–22): stExportConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'The office prepares a summary of what we keep about you and emails it to your sign-in address within 30 days.'**
  String get stExportConfirmBody;

  /// Settings & system states (design 21–22): stExportConfirm.
  ///
  /// In en, this message translates to:
  /// **'Ask for my data'**
  String get stExportConfirm;

  /// Settings & system states (design 21–22): stExportRequested.
  ///
  /// In en, this message translates to:
  /// **'Asked. We’ll email your data within 30 days.'**
  String get stExportRequested;

  /// Settings & system states (design 21–22): stDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get stDeleteAccount;

  /// Settings & system states (design 21–22): stDeleteAccountSub.
  ///
  /// In en, this message translates to:
  /// **'Gift and order records are kept as the law requires'**
  String get stDeleteAccountSub;

  /// Settings & system states (design 21–22): stDeletionRequested.
  ///
  /// In en, this message translates to:
  /// **'Account deletion requested'**
  String get stDeletionRequested;

  /// Settings & system states (design 21–22): stDeletionPendingSub.
  ///
  /// In en, this message translates to:
  /// **'Done by {date}. Tap to cancel the request'**
  String stDeletionPendingSub(String date);

  /// Settings & system states (design 21–22): stDeletionInProgressSub.
  ///
  /// In en, this message translates to:
  /// **'The office is working on it'**
  String get stDeletionInProgressSub;

  /// Settings & system states (design 21–22): stCancelDeletionTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel the deletion request?'**
  String get stCancelDeletionTitle;

  /// Settings & system states (design 21–22): stCancelDeletionBody.
  ///
  /// In en, this message translates to:
  /// **'Your account stays as it is. You can ask again at any time.'**
  String get stCancelDeletionBody;

  /// Settings & system states (design 21–22): stCancelDeletion.
  ///
  /// In en, this message translates to:
  /// **'Cancel the request'**
  String get stCancelDeletion;

  /// Settings & system states (design 21–22): stKeepRequest.
  ///
  /// In en, this message translates to:
  /// **'Keep the request'**
  String get stKeepRequest;

  /// Settings & system states (design 21–22): stDeletionCancelled.
  ///
  /// In en, this message translates to:
  /// **'Request cancelled. Your account stays.'**
  String get stDeletionCancelled;

  /// Settings & system states (design 21–22): stDeletionNotCancellable.
  ///
  /// In en, this message translates to:
  /// **'The office has already started. Contact support to stop it.'**
  String get stDeletionNotCancellable;

  /// Settings & system states (design 21–22): stPrivacyGuestNote.
  ///
  /// In en, this message translates to:
  /// **'Sign in to choose what others see, ask for a copy of your data or delete your account.'**
  String get stPrivacyGuestNote;

  /// Settings & system states (design 21–22): stReadPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Read the privacy policy'**
  String get stReadPrivacyPolicy;

  /// Settings & system states (design 21–22): stDeleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Deleting your account'**
  String get stDeleteAccountTitle;

  /// Settings & system states (design 21–22): stDeleteWhat30Days.
  ///
  /// In en, this message translates to:
  /// **'The office completes your request within 30 days. You can cancel it while it’s waiting.'**
  String get stDeleteWhat30Days;

  /// Settings & system states (design 21–22): stDeleteWhatSignedOut.
  ///
  /// In en, this message translates to:
  /// **'When it’s done you’re signed out on every phone and can’t sign in to the app again.'**
  String get stDeleteWhatSignedOut;

  /// Settings & system states (design 21–22): stDeleteWhatRemoved.
  ///
  /// In en, this message translates to:
  /// **'Your app profile, photo, progress and saved items are removed.'**
  String get stDeleteWhatRemoved;

  /// Settings & system states (design 21–22): stDeleteKept.
  ///
  /// In en, this message translates to:
  /// **'Gift and order records are kept as the law requires.'**
  String get stDeleteKept;

  /// Settings & system states (design 21–22): stDeleteReason.
  ///
  /// In en, this message translates to:
  /// **'Why are you leaving? (optional)'**
  String get stDeleteReason;

  /// Settings & system states (design 21–22): stDeleteUnderstood.
  ///
  /// In en, this message translates to:
  /// **'I understand this can’t be undone once the office has completed it'**
  String get stDeleteUnderstood;

  /// Settings & system states (design 21–22): stRequestDeletion.
  ///
  /// In en, this message translates to:
  /// **'Request account deletion'**
  String get stRequestDeletion;

  /// Settings & system states (design 21–22): stDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get stDeleteConfirmTitle;

  /// Settings & system states (design 21–22): stDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'The office will remove your account within 30 days. Gift and order records are kept as the law requires.'**
  String get stDeleteConfirmBody;

  /// Settings & system states (design 21–22): stDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get stDeleteConfirm;

  /// Settings & system states (design 21–22): stKeepAccount.
  ///
  /// In en, this message translates to:
  /// **'Keep my account'**
  String get stKeepAccount;

  /// Settings & system states (design 21–22): stDeletionSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Request sent'**
  String get stDeletionSentTitle;

  /// Settings & system states (design 21–22): stDeletionSentBody.
  ///
  /// In en, this message translates to:
  /// **'The office will complete it by {date}. Until then you can cancel it in Data and privacy.'**
  String stDeletionSentBody(String date);

  /// Settings & system states (design 21–22): stFoundationName.
  ///
  /// In en, this message translates to:
  /// **'Jan Cosmic Foundation'**
  String get stFoundationName;

  /// Settings & system states (design 21–22): stAboutBody.
  ///
  /// In en, this message translates to:
  /// **'A spiritual foundation in Ghana teaching meditation and inner work through its centres, retreats and now this app, for anyone who wants to practise.'**
  String get stAboutBody;

  /// Settings & system states (design 21–22): stCentres.
  ///
  /// In en, this message translates to:
  /// **'Centres'**
  String get stCentres;

  /// Settings & system states (design 21–22): stTeachings.
  ///
  /// In en, this message translates to:
  /// **'Teachings'**
  String get stTeachings;

  /// Settings & system states (design 21–22): stLanguages.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get stLanguages;

  /// Settings & system states (design 21–22): stOurStory.
  ///
  /// In en, this message translates to:
  /// **'Our story'**
  String get stOurStory;

  /// Settings & system states (design 21–22): stOurCentres.
  ///
  /// In en, this message translates to:
  /// **'Our centres'**
  String get stOurCentres;

  /// Settings & system states (design 21–22): stWebsite.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get stWebsite;

  /// Settings & system states (design 21–22): stFollowUs.
  ///
  /// In en, this message translates to:
  /// **'Follow us'**
  String get stFollowUs;

  /// Settings & system states (design 21–22): stCommonQuestions.
  ///
  /// In en, this message translates to:
  /// **'Common questions'**
  String get stCommonQuestions;

  /// Settings & system states (design 21–22): stTalkToUs.
  ///
  /// In en, this message translates to:
  /// **'Talk to us'**
  String get stTalkToUs;

  /// Settings & system states (design 21–22): stWhatsAppOffice.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp the office'**
  String get stWhatsAppOffice;

  /// Settings & system states (design 21–22): stWhatsAppSub.
  ///
  /// In en, this message translates to:
  /// **'{number} · usually within an hour'**
  String stWhatsAppSub(String number);

  /// Settings & system states (design 21–22): stEmailSupport.
  ///
  /// In en, this message translates to:
  /// **'Email support'**
  String get stEmailSupport;

  /// Settings & system states (design 21–22): stEmailSub.
  ///
  /// In en, this message translates to:
  /// **'{email} · within 2 working days'**
  String stEmailSub(String email);

  /// Settings & system states (design 21–22): stCallOffice.
  ///
  /// In en, this message translates to:
  /// **'Call the office'**
  String get stCallOffice;

  /// Settings & system states (design 21–22): stCallSub.
  ///
  /// In en, this message translates to:
  /// **'{number} · in office hours'**
  String stCallSub(String number);

  /// Settings & system states (design 21–22): stContactYourCentre.
  ///
  /// In en, this message translates to:
  /// **'Contact your centre'**
  String get stContactYourCentre;

  /// Settings & system states (design 21–22): stNoChannels.
  ///
  /// In en, this message translates to:
  /// **'The office hasn’t added its contact details yet. Use Report a problem, or find a centre near you.'**
  String get stNoChannels;

  /// Settings & system states (design 21–22): stOfficeHours.
  ///
  /// In en, this message translates to:
  /// **'The office answers {days}, {opens} – {closes}.'**
  String stOfficeHours(String days, String opens, String closes);

  /// Settings & system states (design 21–22): stAskTeacherNote.
  ///
  /// In en, this message translates to:
  /// **'For guidance on your practice, ask a teacher instead.'**
  String get stAskTeacherNote;

  /// Settings & system states (design 21–22): stAskTeacher.
  ///
  /// In en, this message translates to:
  /// **'Ask a teacher'**
  String get stAskTeacher;

  /// Settings & system states (design 21–22): stVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String stVersionLabel(String version);

  /// Settings & system states (design 21–22): stVersionBuildLabel.
  ///
  /// In en, this message translates to:
  /// **'Version {version} ({build})'**
  String stVersionBuildLabel(String version, String build);

  /// Settings & system states (design 21–22): stWhatsNew.
  ///
  /// In en, this message translates to:
  /// **'New in 1.0'**
  String get stWhatsNew;

  /// Settings & system states (design 21–22): stWhatsNewBody.
  ///
  /// In en, this message translates to:
  /// **'Teachings, practice and live sessions in one app, plus giving, the shop and your membership card.'**
  String get stWhatsNewBody;

  /// Settings & system states (design 21–22): stCopyDetails.
  ///
  /// In en, this message translates to:
  /// **'Copy details for support'**
  String get stCopyDetails;

  /// Settings & system states (design 21–22): stDetailsCopied.
  ///
  /// In en, this message translates to:
  /// **'Details copied'**
  String get stDetailsCopied;

  /// Settings & system states (design 21–22): stLicences.
  ///
  /// In en, this message translates to:
  /// **'Open-source licences'**
  String get stLicences;

  /// Settings & system states (design 21–22): stCopiedDetailsNote.
  ///
  /// In en, this message translates to:
  /// **'Copied details: app version, phone system and version, and language. No personal data.'**
  String get stCopiedDetailsNote;

  /// Settings & system states (design 21–22): stDeleteAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete all downloads?'**
  String get stDeleteAllTitle;

  /// Settings & system states (design 21–22): stDeleteAllSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item · {size} will be freed.} other{{count} items · {size} will be freed.}}'**
  String stDeleteAllSummary(int count, String size);

  /// Settings & system states (design 21–22): stDeleteAllStays.
  ///
  /// In en, this message translates to:
  /// **'Your progress, notes and certificates stay.'**
  String get stDeleteAllStays;

  /// Settings & system states (design 21–22): stDeleteAllAgain.
  ///
  /// In en, this message translates to:
  /// **'You can download them again while online.'**
  String get stDeleteAllAgain;

  /// Settings & system states (design 21–22): stKeepLevelLessons.
  ///
  /// In en, this message translates to:
  /// **'Keep my current level’s lessons'**
  String get stKeepLevelLessons;

  /// Settings & system states (design 21–22): stDeleteItems.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Delete 1 item · {size}} other{Delete {count} items · {size}}}'**
  String stDeleteItems(int count, String size);

  /// Settings & system states (design 21–22): stDownloadsDeleted.
  ///
  /// In en, this message translates to:
  /// **'Downloads deleted'**
  String get stDownloadsDeleted;

  /// Settings & system states (design 21–22): stSignOutClears.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Personal data saved on this phone is cleared, including 1 download ({size}) and your saved membership card.} other{Personal data saved on this phone is cleared, including {count} downloads ({size}) and your saved membership card.}}'**
  String stSignOutClears(int count, String size);

  /// Settings & system states (design 21–22): stSignOutClearsCard.
  ///
  /// In en, this message translates to:
  /// **'Personal data saved on this phone is cleared, including your saved membership card.'**
  String get stSignOutClearsCard;

  /// Settings & system states (design 21–22): stSignOutReminders.
  ///
  /// In en, this message translates to:
  /// **'Practice reminders on this phone are turned off.'**
  String get stSignOutReminders;

  /// Settings & system states (design 21–22): helpTitle.
  ///
  /// In en, this message translates to:
  /// **'Help and support'**
  String get helpTitle;

  /// Settings & system states (design 21–22): helpSearchHint.
  ///
  /// In en, this message translates to:
  /// **'How can we help?'**
  String get helpSearchHint;

  /// Settings & system states (design 21–22): helpFaq.
  ///
  /// In en, this message translates to:
  /// **'Frequently asked questions'**
  String get helpFaq;

  /// Settings & system states (design 21–22): helpFaqSub.
  ///
  /// In en, this message translates to:
  /// **'Accounts, payments, practice'**
  String get helpFaqSub;

  /// Settings & system states (design 21–22): helpContactFoundation.
  ///
  /// In en, this message translates to:
  /// **'Contact the foundation'**
  String get helpContactFoundation;

  /// Settings & system states (design 21–22): helpContactFoundationSub.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp, email or phone'**
  String get helpContactFoundationSub;

  /// Settings & system states (design 21–22): helpReportSub.
  ///
  /// In en, this message translates to:
  /// **'Tell us what went wrong'**
  String get helpReportSub;

  /// Settings & system states (design 21–22): helpMyReports.
  ///
  /// In en, this message translates to:
  /// **'Your reports'**
  String get helpMyReports;

  /// Settings & system states (design 21–22): helpMyReportsSub.
  ///
  /// In en, this message translates to:
  /// **'Problems you reported and replies'**
  String get helpMyReportsSub;

  /// Settings & system states (design 21–22): helpTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms and privacy'**
  String get helpTerms;

  /// Settings & system states (design 21–22): helpTermsSub.
  ///
  /// In en, this message translates to:
  /// **'How we use your information'**
  String get helpTermsSub;

  /// Settings & system states (design 21–22): faqTitle.
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get faqTitle;

  /// Settings & system states (design 21–22): faqAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get faqAll;

  /// Settings & system states (design 21–22): faqCatAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get faqCatAccount;

  /// Settings & system states (design 21–22): faqCatPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get faqCatPayments;

  /// Settings & system states (design 21–22): faqCatPractice.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get faqCatPractice;

  /// Settings & system states (design 21–22): faqCatLearning.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get faqCatLearning;

  /// Settings & system states (design 21–22): faqCatProgrammes.
  ///
  /// In en, this message translates to:
  /// **'Programmes'**
  String get faqCatProgrammes;

  /// Settings & system states (design 21–22): faqCatApp.
  ///
  /// In en, this message translates to:
  /// **'The app'**
  String get faqCatApp;

  /// Settings & system states (design 21–22): faqCatOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get faqCatOther;

  /// Settings & system states (design 21–22): faqEnglishOnly.
  ///
  /// In en, this message translates to:
  /// **'These answers aren’t in your language yet. Showing English.'**
  String get faqEnglishOnly;

  /// Settings & system states (design 21–22): faqEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No questions here yet'**
  String get faqEmptyTitle;

  /// Settings & system states (design 21–22): faqNoMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches that'**
  String get faqNoMatchTitle;

  /// Settings & system states (design 21–22): faqEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Try other words, or tell us what you need.'**
  String get faqEmptyBody;

  /// Settings & system states (design 21–22): faqHelpful.
  ///
  /// In en, this message translates to:
  /// **'Was this helpful?'**
  String get faqHelpful;

  /// Settings & system states (design 21–22): faqYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get faqYes;

  /// Settings & system states (design 21–22): faqNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get faqNo;

  /// Settings & system states (design 21–22): faqThanks.
  ///
  /// In en, this message translates to:
  /// **'Thanks for telling us.'**
  String get faqThanks;

  /// Settings & system states (design 21–22): rpWhatWentWrong.
  ///
  /// In en, this message translates to:
  /// **'What went wrong?'**
  String get rpWhatWentWrong;

  /// Settings & system states (design 21–22): rpCatBroken.
  ///
  /// In en, this message translates to:
  /// **'Something broke'**
  String get rpCatBroken;

  /// Settings & system states (design 21–22): rpCatPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get rpCatPayment;

  /// Settings & system states (design 21–22): rpCatContent.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get rpCatContent;

  /// Settings & system states (design 21–22): rpCatOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get rpCatOther;

  /// Settings & system states (design 21–22): rpTellUsMore.
  ///
  /// In en, this message translates to:
  /// **'Tell us more'**
  String get rpTellUsMore;

  /// Settings & system states (design 21–22): rpCount.
  ///
  /// In en, this message translates to:
  /// **'{count} / {max}'**
  String rpCount(int count, int max);

  /// Settings & system states (design 21–22): rpAttach.
  ///
  /// In en, this message translates to:
  /// **'Attach a screenshot'**
  String get rpAttach;

  /// Settings & system states (design 21–22): rpAttached.
  ///
  /// In en, this message translates to:
  /// **'Screenshot attached. Only you chose to send it.'**
  String get rpAttached;

  /// Settings & system states (design 21–22): rpRemoveScreenshot.
  ///
  /// In en, this message translates to:
  /// **'Remove screenshot'**
  String get rpRemoveScreenshot;

  /// Settings & system states (design 21–22): rpIncludeContext.
  ///
  /// In en, this message translates to:
  /// **'Include app version and the screen I was on'**
  String get rpIncludeContext;

  /// Settings & system states (design 21–22): rpIncludeContextSub.
  ///
  /// In en, this message translates to:
  /// **'Plus the phone’s system and language. Never your name or messages.'**
  String get rpIncludeContextSub;

  /// Settings & system states (design 21–22): rpPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'If you’re signed in, the office sees the report on your record so it can reply. Don’t include passwords or card numbers.'**
  String get rpPrivacyNote;

  /// Settings & system states (design 21–22): rpSend.
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get rpSend;

  /// Settings & system states (design 21–22): rpErrCategory.
  ///
  /// In en, this message translates to:
  /// **'Choose what went wrong.'**
  String get rpErrCategory;

  /// Settings & system states (design 21–22): rpErrDetails.
  ///
  /// In en, this message translates to:
  /// **'Tell us a little about what happened.'**
  String get rpErrDetails;

  /// Settings & system states (design 21–22): rpErrTooLong.
  ///
  /// In en, this message translates to:
  /// **'That’s too long. Keep it under 1,000 characters.'**
  String get rpErrTooLong;

  /// Settings & system states (design 21–22): rpErrScreenshot.
  ///
  /// In en, this message translates to:
  /// **'That screenshot couldn’t be used. Try another or send without it.'**
  String get rpErrScreenshot;

  /// Settings & system states (design 21–22): rpErrScreenshotsOff.
  ///
  /// In en, this message translates to:
  /// **'Screenshots can’t be received yet. Remove it and send the report.'**
  String get rpErrScreenshotsOff;

  /// Settings & system states (design 21–22): rpErrSend.
  ///
  /// In en, this message translates to:
  /// **'That didn’t send. Check your connection and try again.'**
  String get rpErrSend;

  /// Settings & system states (design 21–22): rpSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Thanks — report sent'**
  String get rpSentTitle;

  /// Settings & system states (design 21–22): rpSentBody.
  ///
  /// In en, this message translates to:
  /// **'The office reads every report. If you’re signed in, a reply comes to your notifications.'**
  String get rpSentBody;

  /// Settings & system states (design 21–22): rpStatusOpen.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get rpStatusOpen;

  /// Settings & system states (design 21–22): rpStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'Being looked at'**
  String get rpStatusInProgress;

  /// Settings & system states (design 21–22): rpStatusResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get rpStatusResolved;

  /// Settings & system states (design 21–22): rpStatusClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get rpStatusClosed;

  /// Settings & system states (design 21–22): rpReplyFromOffice.
  ///
  /// In en, this message translates to:
  /// **'Reply from the office'**
  String get rpReplyFromOffice;

  /// Settings & system states (design 21–22): rpNoReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'No reports yet'**
  String get rpNoReportsTitle;

  /// Settings & system states (design 21–22): rpNoReportsBody.
  ///
  /// In en, this message translates to:
  /// **'Problems you report while signed in show here with the office’s reply.'**
  String get rpNoReportsBody;

  /// Lead-in to a one-week change on service times (14.6), e.g. "This Sunday only:". day = weekday name.
  ///
  /// In en, this message translates to:
  /// **'This {day} only:'**
  String centreThisDayOnly(String day);

  /// Service-times button when every gathering is on one weekday (1 = Monday … 7 = Sunday).
  ///
  /// In en, this message translates to:
  /// **'{weekday, select, 1{Add Mondays to my calendar} 2{Add Tuesdays to my calendar} 3{Add Wednesdays to my calendar} 4{Add Thursdays to my calendar} 5{Add Fridays to my calendar} 6{Add Saturdays to my calendar} 7{Add Sundays to my calendar} other{Add to my calendar}}'**
  String centreAddWeekdaysToCalendar(String weekday);

  /// Service-times button when gatherings fall on several days.
  ///
  /// In en, this message translates to:
  /// **'Add to my calendar'**
  String get centreAddToCalendar;

  /// Title of the sheet asking which weekly gathering to add to the calendar.
  ///
  /// In en, this message translates to:
  /// **'Which gathering?'**
  String get centreCalendarPick;

  /// Line under the calendar sheet title.
  ///
  /// In en, this message translates to:
  /// **'It’s added to your calendar every week.'**
  String get centreCalendarPickSub;

  /// A weekly gathering in the calendar sheet, e.g. "Every Sunday · 8:00 AM".
  ///
  /// In en, this message translates to:
  /// **'Every {day} · {time}'**
  String centreEveryWeekday(String day, String time);

  /// Shown when the phone calendar could not be opened.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open your calendar.'**
  String get centreCalendarFailed;

  /// Before the create-account link on the sign-in screen
  ///
  /// In en, this message translates to:
  /// **'New to JCF?'**
  String get authNewHere;

  /// Link/button to the sign-up screen
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get authCreateAccount;

  /// Sign-up screen title
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get signUpTitle;

  /// Sign-up screen intro
  ///
  /// In en, this message translates to:
  /// **'Tell us your name and email. We’ll send a 6-digit code to confirm your email.'**
  String get signUpSub;

  /// Sign-up field
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get givenNameLabel;

  /// Sign-up field
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get familyNameLabel;

  /// Name field error on sign-up
  ///
  /// In en, this message translates to:
  /// **'Enter at least 2 letters.'**
  String get authNameTooShort;

  /// Before the sign-in link on the sign-up screen
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get authHaveAccount;

  /// Link back to sign-in from sign-up
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignInInstead;

  /// Rate limit: one code a minute per address
  ///
  /// In en, this message translates to:
  /// **'Please wait a minute before asking for another code.'**
  String get authTooSoon;

  /// Wrong verification code
  ///
  /// In en, this message translates to:
  /// **'That code isn’t right. Check it and try again.'**
  String get authIncorrectCode;

  /// After too many wrong tries or when the attempt timed out
  ///
  /// In en, this message translates to:
  /// **'That code has expired. Ask for a new one.'**
  String get authCodeExpired;

  /// On the code screen after asking for a sign-in code: the server never says whether an account exists
  ///
  /// In en, this message translates to:
  /// **'If this email has no account yet, we’ve emailed you how to create one instead.'**
  String get authNoAccountNote;

  /// Sign-in step could not reach the server
  ///
  /// In en, this message translates to:
  /// **'Couldn’t reach JCF. Check your connection and try again.'**
  String get authNetworkError;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en', 'es', 'fr', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
