import 'package:flutter/widgets.dart';

/// Languages supported by ZIA Connect in Part 1.
enum AppLanguage {
  english('en'),
  hausa('ha');

  const AppLanguage(this.code);

  final String code;

  static AppLanguage fromCode(String? code) {
    return AppLanguage.values.firstWhere(
      (language) => language.code == code,
      orElse: () => AppLanguage.english,
    );
  }
}

/// One localization layer for the whole application.
///
/// Every user-visible string lives in [_en] and [_ha]. Widgets read strings
/// through [AppLocalizations.of] or `context.l10n`, so a language change
/// rebuilds the tree without any per-widget switching logic.
///
/// Note: Material's own built-in strings (date pickers, for example) stay in
/// English until `flutter_localizations` is approved, because that package
/// requires an `intl` version upgrade.
class AppLocalizations {
  const AppLocalizations(this.language);

  final AppLanguage language;

  static const List<AppLanguage> supportedLanguages = AppLanguage.values;

  static AppLocalizations of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<AppLocalizationsScope>();
    return scope?.localizations ?? const AppLocalizations(AppLanguage.english);
  }

  /// Key set of the active language. Used by tests to prove parity.
  Map<String, String> get table =>
      language == AppLanguage.hausa ? _ha : _en;

  String _t(String key) => table[key] ?? _en[key] ?? key;

  // Brand.
  String get appName => _t('appName');
  String get airportName => _t('airportName');
  String get airportCity => _t('airportCity');
  String get tagline => _t('tagline');

  // Actions.
  String get retry => _t('retry');
  String get cancel => _t('cancel');
  String get save => _t('save');
  String get close => _t('close');
  String get search => _t('search');
  String get submit => _t('submit');
  String get submitting => _t('submitting');
  String get refresh => _t('refresh');
  String get viewAll => _t('viewAll');
  String get back => _t('back');
  String get next => _t('next');
  String get done => _t('done');
  String get all => _t('all');
  String get optional => _t('optional');
  String get copy => _t('copy');
  String get copied => _t('copied');

  // States.
  String get loading => _t('loading');
  String get errorGeneric => _t('errorGeneric');
  String get errorNetwork => _t('errorNetwork');
  String get errorPermission => _t('errorPermission');
  String get errorNotFound => _t('errorNotFound');
  String get errorUnauthenticated => _t('errorUnauthenticated');
  String get errorInvalidInput => _t('errorInvalidInput');
  String get errorUnsupportedPlatform => _t('errorUnsupportedPlatform');
  String get noResults => _t('noResults');
  String get awaitingVerification => _t('awaitingVerification');
  String get verifiedLabel => _t('verifiedLabel');
  String get dataUnavailable => _t('dataUnavailable');
  String get lastUpdated => _t('lastUpdated');

  // Startup.
  String get startupTitle => _t('startupTitle');
  String get startupBody => _t('startupBody');
  String get startupUnsupported => _t('startupUnsupported');
  String get splashLoading => _t('splashLoading');

  // Validation.
  String get validationRequired => _t('validationRequired');
  String get validationNameShort => _t('validationNameShort');
  String get validationEmail => _t('validationEmail');
  String get validationPasswordShort => _t('validationPasswordShort');
  String get validationPasswordMismatch => _t('validationPasswordMismatch');
  String get validationPhone => _t('validationPhone');
  String get validationDescriptionShort => _t('validationDescriptionShort');
  String get validationTooLong => _t('validationTooLong');
  String get validationSelectDate => _t('validationSelectDate');
  String get validationDateOrder => _t('validationDateOrder');

  // Navigation.
  String get navHome => _t('navHome');
  String get navFlights => _t('navFlights');
  String get navUpdates => _t('navUpdates');
  String get navRequests => _t('navRequests');
  String get navProfile => _t('navProfile');

  // Authentication.
  String get welcomeBack => _t('welcomeBack');
  String get loginSubtitle => _t('loginSubtitle');
  String get emailLabel => _t('emailLabel');
  String get passwordLabel => _t('passwordLabel');
  String get fullNameLabel => _t('fullNameLabel');
  String get phoneLabel => _t('phoneLabel');
  String get confirmPasswordLabel => _t('confirmPasswordLabel');
  String get loginButton => _t('loginButton');
  String get registerTitle => _t('registerTitle');
  String get registerSubtitle => _t('registerSubtitle');
  String get createAccount => _t('createAccount');
  String get noAccount => _t('noAccount');
  String get haveAccount => _t('haveAccount');
  String get forgotPassword => _t('forgotPassword');
  String get resetPasswordTitle => _t('resetPasswordTitle');
  String get resetPasswordBody => _t('resetPasswordBody');
  String get sendResetLink => _t('sendResetLink');
  String get resetSent => _t('resetSent');
  String get loginError => _t('loginError');
  String get registerError => _t('registerError');
  String get registerProfileWarning => _t('registerProfileWarning');
  String get sessionExpired => _t('sessionExpired');
  String get signOut => _t('signOut');
  String get signOutConfirm => _t('signOutConfirm');
  String get emailVerificationPending => _t('emailVerificationPending');
  String get verifyEmail => _t('verifyEmail');
  String get verificationSent => _t('verificationSent');
  String get emailVerified => _t('emailVerified');
  String get emailNotVerified => _t('emailNotVerified');
  String get loginRequiredTitle => _t('loginRequiredTitle');
  String get loginRequiredBody => _t('loginRequiredBody');
  String get loginOrRegister => _t('loginOrRegister');
  String get passwordHelper => _t('passwordHelper');
  String get rolePassenger => _t('rolePassenger');

  // Dashboard.
  String get greetingMorning => _t('greetingMorning');
  String get greetingAfternoon => _t('greetingAfternoon');
  String get greetingEvening => _t('greetingEvening');
  String get greetingGuest => _t('greetingGuest');
  String get dashboardWelcome => _t('dashboardWelcome');
  String get quickServices => _t('quickServices');
  String get latestUpdates => _t('latestUpdates');
  String get noUpdatesTitle => _t('noUpdatesTitle');
  String get noUpdatesBody => _t('noUpdatesBody');
  String get upcomingFlight => _t('upcomingFlight');
  String get noUpcomingFlight => _t('noUpcomingFlight');
  String get noUpcomingFlightBody => _t('noUpcomingFlightBody');
  String get travelInfoTitle => _t('travelInfoTitle');
  String get searchFlightHint => _t('searchFlightHint');

  // Flights.
  String get flightsTitle => _t('flightsTitle');
  String get arrivals => _t('arrivals');
  String get departures => _t('departures');
  String get flightSearchHint => _t('flightSearchHint');
  String get noFlightsTitle => _t('noFlightsTitle');
  String get noFlightsBody => _t('noFlightsBody');
  String get flightDetailsTitle => _t('flightDetailsTitle');
  String get airlineLabel => _t('airlineLabel');
  String get flightNumberLabel => _t('flightNumberLabel');
  String get scheduledLabel => _t('scheduledLabel');
  String get estimatedLabel => _t('estimatedLabel');
  String get actualLabel => _t('actualLabel');
  String get terminalLabel => _t('terminalLabel');
  String get gateLabel => _t('gateLabel');
  String get statusLabel => _t('statusLabel');
  String get scheduleNotice => _t('scheduleNotice');
  String get fromLabel => _t('fromLabel');
  String get toLabel => _t('toLabel');
  String get notAvailable => _t('notAvailable');
  String get statusScheduled => _t('statusScheduled');
  String get statusBoarding => _t('statusBoarding');
  String get statusDelayed => _t('statusDelayed');
  String get statusDeparted => _t('statusDeparted');
  String get statusArrived => _t('statusArrived');
  String get statusCancelled => _t('statusCancelled');
  String get statusUnknown => _t('statusUnknown');

  // Airport guide.
  String get guideTitle => _t('guideTitle');
  String get guideSearchHint => _t('guideSearchHint');
  String get guideNoItemsTitle => _t('guideNoItemsTitle');
  String get guideNoItemsBody => _t('guideNoItemsBody');
  String get categoryTerminal => _t('categoryTerminal');
  String get categoryCheckIn => _t('categoryCheckIn');
  String get categoryDepartures => _t('categoryDepartures');
  String get categoryArrivals => _t('categoryArrivals');
  String get categoryBaggage => _t('categoryBaggage');
  String get categorySecurity => _t('categorySecurity');
  String get categoryFacilities => _t('categoryFacilities');
  String get categoryPrayer => _t('categoryPrayer');
  String get categoryAccessibility => _t('categoryAccessibility');
  String get categoryTransport => _t('categoryTransport');
  String get categoryShops => _t('categoryShops');
  String get categoryEmergency => _t('categoryEmergency');
  String get categoryOther => _t('categoryOther');

  // Announcements.
  String get updatesTitle => _t('updatesTitle');
  String get updatesSearchHint => _t('updatesSearchHint');
  String get updateImportant => _t('updateImportant');
  String get updateNotice => _t('updateNotice');
  String get updateGeneral => _t('updateGeneral');
  String get markAllRead => _t('markAllRead');
  String get unreadLabel => _t('unreadLabel');
  String get publishedLabel => _t('publishedLabel');

  // Hotels.
  String get hotelsTitle => _t('hotelsTitle');
  String get hotelsSubtitle => _t('hotelsSubtitle');
  String get hotelSearchHint => _t('hotelSearchHint');
  String get noHotelsTitle => _t('noHotelsTitle');
  String get noHotelsBody => _t('noHotelsBody');
  String get hotelDetailsTitle => _t('hotelDetailsTitle');
  String get facilitiesLabel => _t('facilitiesLabel');
  String get contactLabel => _t('contactLabel');
  String get priceFromLabel => _t('priceFromLabel');
  String get priceOnRequest => _t('priceOnRequest');
  String get requestStay => _t('requestStay');
  String get stayRequestTitle => _t('stayRequestTitle');
  String get checkInLabel => _t('checkInLabel');
  String get checkOutLabel => _t('checkOutLabel');
  String get roomsLabel => _t('roomsLabel');
  String get guestsLabel => _t('guestsLabel');
  String get notesLabel => _t('notesLabel');
  String get requestSuccessTitle => _t('requestSuccessTitle');
  String get requestSuccessBody => _t('requestSuccessBody');
  String get requestReference => _t('requestReference');
  String get viewMyRequests => _t('viewMyRequests');
  String get contactUnavailable => _t('contactUnavailable');

  // Transport.
  String get transportTitle => _t('transportTitle');
  String get transportSubtitle => _t('transportSubtitle');
  String get providersLabel => _t('providersLabel');
  String get noProvidersTitle => _t('noProvidersTitle');
  String get noProvidersBody => _t('noProvidersBody');
  String get requestTransport => _t('requestTransport');
  String get transportRequestTitle => _t('transportRequestTitle');
  String get pickupLabel => _t('pickupLabel');
  String get dropoffLabel => _t('dropoffLabel');
  String get passengersLabel => _t('passengersLabel');
  String get pickupTimeLabel => _t('pickupTimeLabel');
  String get vehicleLabel => _t('vehicleLabel');

  // Prayer.
  String get prayerTitle => _t('prayerTitle');
  String get prayerSubtitle => _t('prayerSubtitle');
  String get nextPrayerLabel => _t('nextPrayerLabel');
  String get timeRemainingLabel => _t('timeRemainingLabel');
  String get calculationMethodLabel => _t('calculationMethodLabel');
  String get locationLabel => _t('locationLabel');
  String get qiblahTitle => _t('qiblahTitle');
  String get qiblahBearingLabel => _t('qiblahBearingLabel');
  String get qiblahNote => _t('qiblahNote');
  String get prayerSourceNote => _t('prayerSourceNote');
  String get fajr => _t('fajr');
  String get dhuhr => _t('dhuhr');
  String get asr => _t('asr');
  String get maghrib => _t('maghrib');
  String get isha => _t('isha');
  String get currentPrayerLabel => _t('currentPrayerLabel');
  String get methodMwl => _t('methodMwl');
  String get methodIsna => _t('methodIsna');
  String get methodEgyptian => _t('methodEgyptian');
  String get methodKarachi => _t('methodKarachi');
  String get methodUmmAlQura => _t('methodUmmAlQura');
  String get airportLocation => _t('airportLocation');
  String get cityLocation => _t('cityLocation');
  String get selectLocation => _t('selectLocation');
  String get selectMethod => _t('selectMethod');

  // Lost and found.
  String get lostFoundTitle => _t('lostFoundTitle');
  String get lostFoundSubtitle => _t('lostFoundSubtitle');
  String get reportLost => _t('reportLost');
  String get reportFound => _t('reportFound');
  String get reportFormTitle => _t('reportFormTitle');
  String get itemCategoryLabel => _t('itemCategoryLabel');
  String get itemDescriptionLabel => _t('itemDescriptionLabel');
  String get incidentDateLabel => _t('incidentDateLabel');
  String get incidentLocationLabel => _t('incidentLocationLabel');
  String get contactNameLabel => _t('contactNameLabel');
  String get contactPhoneLabel => _t('contactPhoneLabel');
  String get contactEmailLabel => _t('contactEmailLabel');
  String get myReportsLabel => _t('myReportsLabel');
  String get noReportsTitle => _t('noReportsTitle');
  String get noReportsBody => _t('noReportsBody');
  String get privacyNote => _t('privacyNote');
  String get reportTypeLost => _t('reportTypeLost');
  String get reportTypeFound => _t('reportTypeFound');
  String get categoryElectronics => _t('categoryElectronics');
  String get categoryDocuments => _t('categoryDocuments');
  String get categoryClothing => _t('categoryClothing');
  String get categoryPersonal => _t('categoryPersonal');

  // Passenger requests.
  String get requestsTitle => _t('requestsTitle');
  String get requestsSubtitle => _t('requestsSubtitle');
  String get noRequestsTitle => _t('noRequestsTitle');
  String get noRequestsBody => _t('noRequestsBody');
  String get requestTypeLabel => _t('requestTypeLabel');
  String get referenceLabel => _t('referenceLabel');
  String get submittedOnLabel => _t('submittedOnLabel');
  String get requestDetailsTitle => _t('requestDetailsTitle');
  String get typeAccommodation => _t('typeAccommodation');
  String get typeTransport => _t('typeTransport');
  String get typeLostFound => _t('typeLostFound');
  String get statusSubmitted => _t('statusSubmitted');
  String get statusInReview => _t('statusInReview');
  String get statusAccepted => _t('statusAccepted');
  String get statusRejected => _t('statusRejected');
  String get statusCompleted => _t('statusCompleted');
  String get statusMatched => _t('statusMatched');
  String get statusClosed => _t('statusClosed');
  String get signInToViewRequests => _t('signInToViewRequests');

  // Profile.
  String get profileTitle => _t('profileTitle');
  String get accountSection => _t('accountSection');
  String get editProfileTitle => _t('editProfileTitle');
  String get saveChanges => _t('saveChanges');
  String get profileUpdated => _t('profileUpdated');
  String get profileLoadError => _t('profileLoadError');
  String get memberSince => _t('memberSince');
  String get deleteAccount => _t('deleteAccount');
  String get deleteAccountBody => _t('deleteAccountBody');
  String get deleteAccountConfirm => _t('deleteAccountConfirm');
  String get deleteAccountDone => _t('deleteAccountDone');
  String get deleteAccountFailed => _t('deleteAccountFailed');
  String get phoneMissing => _t('phoneMissing');

  // Settings.
  String get settingsTitle => _t('settingsTitle');
  String get languageLabel => _t('languageLabel');
  String get english => _t('english');
  String get hausa => _t('hausa');
  String get appearanceLabel => _t('appearanceLabel');
  String get themeSystem => _t('themeSystem');
  String get themeLight => _t('themeLight');
  String get themeDark => _t('themeDark');
  String get aboutLabel => _t('aboutLabel');
  String get aboutBody => _t('aboutBody');
  String get versionLabel => _t('versionLabel');
  String get tourLabel => _t('tourLabel');
  String get tourSubtitle => _t('tourSubtitle');
  String get preferencesNote => _t('preferencesNote');

  // Onboarding tour.
  String get tourTitle1 => _t('tourTitle1');
  String get tourBody1 => _t('tourBody1');
  String get tourTitle2 => _t('tourTitle2');
  String get tourBody2 => _t('tourBody2');
  String get tourTitle3 => _t('tourTitle3');
  String get tourBody3 => _t('tourBody3');

  // Support.
  String get supportTitle => _t('supportTitle');
  String get supportSubtitle => _t('supportSubtitle');
  String get contactsLabel => _t('contactsLabel');
  String get faqLabel => _t('faqLabel');
  String get faqQ1 => _t('faqQ1');
  String get faqA1 => _t('faqA1');
  String get faqQ2 => _t('faqQ2');
  String get faqA2 => _t('faqA2');
  String get faqQ3 => _t('faqQ3');
  String get faqA3 => _t('faqA3');
  String get supportUnavailableTitle => _t('supportUnavailableTitle');
  String get supportUnavailableBody => _t('supportUnavailableBody');
  String get emergencyLabel => _t('emergencyLabel');
  String get emailSupport => _t('emailSupport');
  String get statusResolved => _t('statusResolved');
  String get saving => _t('saving');

  // Support requests.
  String get supportRequestTitle => _t('supportRequestTitle');
  String get supportRequestSubtitle => _t('supportRequestSubtitle');
  String get supportNewRequest => _t('supportNewRequest');
  String get supportMyRequests => _t('supportMyRequests');
  String get supportCategoryLabel => _t('supportCategoryLabel');
  String get supportSubjectLabel => _t('supportSubjectLabel');
  String get supportDescriptionLabel => _t('supportDescriptionLabel');
  String get supportSubjectShort => _t('supportSubjectShort');
  String get supportPrivacyNote => _t('supportPrivacyNote');
  String get supportNoRequestsTitle => _t('supportNoRequestsTitle');
  String get supportNoRequestsBody => _t('supportNoRequestsBody');
  String get supportLastUpdate => _t('supportLastUpdate');
  String get supportCategoryFlight => _t('supportCategoryFlight');
  String get supportCategoryBaggage => _t('supportCategoryBaggage');
  String get supportCategoryTerminal => _t('supportCategoryTerminal');
  String get supportCategoryAccessibility => _t('supportCategoryAccessibility');
  String get supportCategoryLostItem => _t('supportCategoryLostItem');
  String get supportCategoryFeedback => _t('supportCategoryFeedback');
  String get supportCategoryComplaint => _t('supportCategoryComplaint');

  // Dashboard and lists.
  String get requestsSummaryOpenLabel => _t('requestsSummaryOpenLabel');
  String get requestsSummaryTotalLabel => _t('requestsSummaryTotalLabel');
  String get loadMore => _t('loadMore');

  // Notifications.
  String get notificationsLabel => _t('notificationsLabel');
  String get notificationsFlights => _t('notificationsFlights');
  String get notificationsFlightsBody => _t('notificationsFlightsBody');
  String get notificationsAnnouncements => _t('notificationsAnnouncements');
  String get notificationsAnnouncementsBody =>
      _t('notificationsAnnouncementsBody');
  String get notificationsRequests => _t('notificationsRequests');
  String get notificationsRequestsBody => _t('notificationsRequestsBody');
  String get notificationsSaved => _t('notificationsSaved');
  String get notificationsLoadError => _t('notificationsLoadError');
  String get notificationsSignedOut => _t('notificationsSignedOut');
  String get notificationHistoryTitle => _t('notificationHistoryTitle');
  String get notificationHistoryBody => _t('notificationHistoryBody');
  String get notificationHistoryEmpty => _t('notificationHistoryEmpty');
  String get notificationHistoryEmptyBody =>
      _t('notificationHistoryEmptyBody');

  // Settings privacy.
  String get settingsPrivacyTitle => _t('settingsPrivacyTitle');
  String get settingsPrivacyBody => _t('settingsPrivacyBody');

  static const Map<String, String> _en = {
    'appName': 'ZIA Connect',
    'airportName': 'Zamfara International Airport',
    'airportCity': 'Gusau, Zamfara State',
    'tagline': 'Your journey begins here',
    'retry': 'Try again',
    'cancel': 'Cancel',
    'save': 'Save',
    'close': 'Close',
    'search': 'Search',
    'submit': 'Submit',
    'submitting': 'Submitting...',
    'refresh': 'Refresh',
    'viewAll': 'View all',
    'back': 'Back',
    'next': 'Next',
    'done': 'Done',
    'all': 'All',
    'optional': 'Optional',
    'copy': 'Copy',
    'copied': 'Copied',
    'loading': 'Loading...',
    'errorGeneric': 'Something went wrong. Please try again.',
    'errorNetwork':
        'No connection to airport services. Check your network and try again.',
    'errorPermission':
        'You do not have permission to do that. Sign in again and retry.',
    'errorNotFound': 'This information is not available.',
    'errorUnauthenticated': 'Please sign in to continue.',
    'errorInvalidInput': 'Please check the details you entered.',
    'errorUnsupportedPlatform':
        'This platform is not configured for ZIA Connect yet.',
    'noResults': 'No results',
    'awaitingVerification': 'Awaiting airport verification',
    'verifiedLabel': 'Verified by the airport',
    'dataUnavailable': 'Not available yet',
    'lastUpdated': 'Last updated',
    'startupTitle': 'ZIA Connect could not start',
    'startupBody':
        'The app could not connect to airport services. Check your network, then try again.',
    'startupUnsupported':
        'ZIA Connect is not configured for this device platform yet. Use the Android or web app.',
    'splashLoading': 'Preparing your airport companion',
    'validationRequired': 'This field is required.',
    'validationNameShort': 'Enter your full name.',
    'validationEmail': 'Enter a valid email address.',
    'validationPasswordShort': 'Use at least 6 characters.',
    'validationPasswordMismatch': 'Passwords do not match.',
    'validationPhone': 'Enter a valid phone number.',
    'validationDescriptionShort': 'Add a little more detail.',
    'validationTooLong': 'This text is too long.',
    'validationSelectDate': 'Select a date.',
    'validationDateOrder': 'The end date must be after the start date.',
    'navHome': 'Home',
    'navFlights': 'Flights',
    'navUpdates': 'Updates',
    'navRequests': 'Requests',
    'navProfile': 'Profile',
    'welcomeBack': 'Welcome back',
    'loginSubtitle': 'Sign in to manage your airport services.',
    'emailLabel': 'Email address',
    'passwordLabel': 'Password',
    'fullNameLabel': 'Full name',
    'phoneLabel': 'Phone number',
    'confirmPasswordLabel': 'Confirm password',
    'loginButton': 'Sign in',
    'registerTitle': 'Create your account',
    'registerSubtitle': 'One account for flights, requests and updates.',
    'createAccount': 'Create account',
    'noAccount': 'New to ZIA Connect?',
    'haveAccount': 'Already have an account?',
    'forgotPassword': 'Forgot password?',
    'resetPasswordTitle': 'Reset your password',
    'resetPasswordBody':
        'Enter your email address. If an account uses it, we will send a reset link.',
    'sendResetLink': 'Send reset link',
    'resetSent':
        'If an account uses that email address, a reset link has been sent.',
    'loginError': 'Sign in failed. Check your email and password.',
    'registerError': 'We could not create your account. Please try again.',
    'registerProfileWarning':
        'Your account was created but your profile is not ready. Sign in again to finish setup.',
    'sessionExpired': 'Your session ended. Please sign in again.',
    'signOut': 'Sign out',
    'signOutConfirm': 'Do you want to sign out of ZIA Connect?',
    'emailVerificationPending': 'Verify your email address to secure your account.',
    'verifyEmail': 'Verify email',
    'verificationSent': 'Verification email sent.',
    'emailVerified': 'Email verified',
    'emailNotVerified': 'Email not verified',
    'loginRequiredTitle': 'Sign in required',
    'loginRequiredBody':
        'This service keeps private records, so you must sign in first.',
    'loginOrRegister': 'Sign in or create an account',
    'passwordHelper': 'At least 6 characters.',
    'rolePassenger': 'Passenger',
    'greetingMorning': 'Good morning',
    'greetingAfternoon': 'Good afternoon',
    'greetingEvening': 'Good evening',
    'greetingGuest': 'Welcome',
    'dashboardWelcome': 'Your airport, in one place',
    'quickServices': 'Airport services',
    'latestUpdates': 'Latest updates',
    'noUpdatesTitle': 'No updates yet',
    'noUpdatesBody':
        'Airport announcements will appear here after staff publish them.',
    'upcomingFlight': 'Next flight',
    'noUpcomingFlight': 'No flights published',
    'noUpcomingFlightBody':
        'Flight information appears here when the airport publishes it.',
    'travelInfoTitle': 'Travel information',
    'searchFlightHint': 'Search flight number, city or airline',
    'flightsTitle': 'Flights',
    'arrivals': 'Arrivals',
    'departures': 'Departures',
    'flightSearchHint': 'Search flights',
    'noFlightsTitle': 'No flights published',
    'noFlightsBody':
        'The airport has not published flights for this list yet. Pull down to refresh.',
    'flightDetailsTitle': 'Flight details',
    'airlineLabel': 'Airline',
    'flightNumberLabel': 'Flight number',
    'scheduledLabel': 'Scheduled',
    'estimatedLabel': 'Estimated',
    'actualLabel': 'Actual',
    'terminalLabel': 'Terminal',
    'gateLabel': 'Gate',
    'statusLabel': 'Status',
    'scheduleNotice':
        'Scheduled information is published by airport staff. Check screens in the terminal for live changes.',
    'fromLabel': 'From',
    'toLabel': 'To',
    'notAvailable': 'Not available',
    'statusScheduled': 'Scheduled',
    'statusBoarding': 'Boarding',
    'statusDelayed': 'Delayed',
    'statusDeparted': 'Departed',
    'statusArrived': 'Arrived',
    'statusCancelled': 'Cancelled',
    'statusUnknown': 'Unknown',
    'guideTitle': 'Airport guide',
    'guideSearchHint': 'Search the airport guide',
    'guideNoItemsTitle': 'No guide entries yet',
    'guideNoItemsBody':
        'Airport information appears here when staff publish it.',
    'categoryTerminal': 'Terminal',
    'categoryCheckIn': 'Check-in',
    'categoryDepartures': 'Departing',
    'categoryArrivals': 'Arriving',
    'categoryBaggage': 'Baggage',
    'categorySecurity': 'Security',
    'categoryFacilities': 'Facilities',
    'categoryPrayer': 'Prayer',
    'categoryAccessibility': 'Accessibility',
    'categoryTransport': 'Transport',
    'categoryShops': 'Shops and food',
    'categoryEmergency': 'Emergency',
    'categoryOther': 'Other',
    'updatesTitle': 'Updates',
    'updatesSearchHint': 'Search updates',
    'updateImportant': 'Important',
    'updateNotice': 'Notice',
    'updateGeneral': 'General',
    'markAllRead': 'Mark all as read',
    'unreadLabel': 'Unread',
    'publishedLabel': 'Published',
    'hotelsTitle': 'Hotels',
    'hotelsSubtitle': 'Verified places to stay near the airport.',
    'hotelSearchHint': 'Search hotels',
    'noHotelsTitle': 'No verified hotels yet',
    'noHotelsBody':
        'The airport has not published verified hotels. Please check again later.',
    'hotelDetailsTitle': 'Hotel details',
    'facilitiesLabel': 'Facilities',
    'contactLabel': 'Contact',
    'priceFromLabel': 'Price from',
    'priceOnRequest': 'Price on request',
    'requestStay': 'Request a stay',
    'stayRequestTitle': 'Accommodation request',
    'checkInLabel': 'Check-in date',
    'checkOutLabel': 'Check-out date',
    'roomsLabel': 'Rooms',
    'guestsLabel': 'Guests',
    'notesLabel': 'Notes',
    'requestSuccessTitle': 'Request submitted',
    'requestSuccessBody':
        'The airport has your request. You can follow its status in Requests.',
    'requestReference': 'Reference',
    'viewMyRequests': 'View my requests',
    'contactUnavailable': 'Contact details not published',
    'transportTitle': 'Ground transport',
    'transportSubtitle': 'Request a verified airport transport provider.',
    'providersLabel': 'Providers',
    'noProvidersTitle': 'No verified providers yet',
    'noProvidersBody':
        'The airport has not published verified transport providers.',
    'requestTransport': 'Request transport',
    'transportRequestTitle': 'Transport request',
    'pickupLabel': 'Pickup point',
    'dropoffLabel': 'Destination',
    'passengersLabel': 'Passengers',
    'pickupTimeLabel': 'Pickup time',
    'vehicleLabel': 'Vehicle category',
    'prayerTitle': 'Prayer times',
    'prayerSubtitle': 'Calculated for the airport location.',
    'nextPrayerLabel': 'Next prayer',
    'timeRemainingLabel': 'Time remaining',
    'calculationMethodLabel': 'Calculation method',
    'locationLabel': 'Location',
    'qiblahTitle': 'Qiblah direction',
    'qiblahBearingLabel': 'Bearing from north',
    'qiblahNote':
        'This is a calculated bearing, not a live compass reading. Use a physical compass and confirm on site.',
    'prayerSourceNote':
        'Times are calculated on this device and may differ slightly from the airport announcement.',
    'fajr': 'Fajr',
    'dhuhr': 'Dhuhr',
    'asr': 'Asr',
    'maghrib': 'Maghrib',
    'isha': 'Isha',
    'currentPrayerLabel': 'Current prayer',
    'methodMwl': 'Muslim World League',
    'methodIsna': 'Islamic Society of North America',
    'methodEgyptian': 'Egyptian General Authority',
    'methodKarachi': 'University of Islamic Sciences, Karachi',
    'methodUmmAlQura': 'Umm al-Qura, Makkah',
    'airportLocation': 'Zamfara International Airport',
    'cityLocation': 'Gusau city centre',
    'selectLocation': 'Select location',
    'selectMethod': 'Select method',
    'lostFoundTitle': 'Lost and found',
    'lostFoundSubtitle': 'Report an item and follow its status.',
    'reportLost': 'Report a lost item',
    'reportFound': 'Report a found item',
    'reportFormTitle': 'Item report',
    'itemCategoryLabel': 'Item category',
    'itemDescriptionLabel': 'Description',
    'incidentDateLabel': 'Date',
    'incidentLocationLabel': 'Airport location',
    'contactNameLabel': 'Contact name',
    'contactPhoneLabel': 'Contact phone',
    'contactEmailLabel': 'Contact email',
    'myReportsLabel': 'My reports',
    'noReportsTitle': 'No reports yet',
    'noReportsBody': 'Reports you submit will appear here.',
    'privacyNote':
        'Your contact details are visible only to airport staff, not to other passengers.',
    'reportTypeLost': 'Lost item',
    'reportTypeFound': 'Found item',
    'categoryElectronics': 'Electronics',
    'categoryDocuments': 'Documents',
    'categoryClothing': 'Clothing',
    'categoryPersonal': 'Personal items',
    'requestsTitle': 'My requests',
    'requestsSubtitle': 'Accommodation, transport and lost-and-found records.',
    'noRequestsTitle': 'No requests yet',
    'noRequestsBody':
        'When you submit a request, you can follow its status here.',
    'requestTypeLabel': 'Type',
    'referenceLabel': 'Reference',
    'submittedOnLabel': 'Submitted',
    'requestDetailsTitle': 'Request details',
    'typeAccommodation': 'Accommodation',
    'typeTransport': 'Transport',
    'typeLostFound': 'Lost and found',
    'statusSubmitted': 'Submitted',
    'statusInReview': 'In review',
    'statusAccepted': 'Accepted',
    'statusRejected': 'Rejected',
    'statusCompleted': 'Completed',
    'statusMatched': 'Matched',
    'statusClosed': 'Closed',
    'signInToViewRequests': 'Sign in to see your private requests.',
    'profileTitle': 'Profile',
    'accountSection': 'Account',
    'editProfileTitle': 'Edit profile',
    'saveChanges': 'Save changes',
    'profileUpdated': 'Profile updated.',
    'profileLoadError': 'Your profile could not be loaded.',
    'memberSince': 'Member since',
    'deleteAccount': 'Delete account',
    'deleteAccountBody':
        'This removes your account and profile. Requests already sent to the airport stay in airport records without your login details. This action cannot be undone.',
    'deleteAccountConfirm': 'Delete my account',
    'deleteAccountDone': 'Your account has been deleted.',
    'deleteAccountFailed':
        'We could not delete your account. Sign in again and retry.',
    'phoneMissing': 'No phone number saved',
    'settingsTitle': 'Settings',
    'languageLabel': 'Language',
    'english': 'English',
    'hausa': 'Hausa',
    'appearanceLabel': 'Appearance',
    'themeSystem': 'Use device setting',
    'themeLight': 'Light',
    'themeDark': 'Dark',
    'aboutLabel': 'About',
    'aboutBody':
        'ZIA Connect is the passenger companion for Zamfara International Airport.',
    'versionLabel': 'Version',
    'tourLabel': 'Welcome tour',
    'tourSubtitle': 'See what ZIA Connect can do',
    'preferencesNote':
        'Language and appearance are saved to your account and restored when you sign in.',
    'settingsPrivacyTitle': 'Privacy',
    'settingsPrivacyBody':
        'Your profile, requests and contact details are visible only to you and airport staff.',
    'requestsSummaryOpenLabel': 'Open requests',
    'requestsSummaryTotalLabel': 'Total requests',
    'loadMore': 'Load more',
    'tourTitle1': 'Your airport companion',
    'tourBody1':
        'Follow arrivals and departures, and read the latest airport announcements.',
    'tourTitle2': 'Request services',
    'tourBody2':
        'Ask for accommodation, ground transport or help with a lost item.',
    'tourTitle3': 'Keep your records private',
    'tourBody3':
        'Only you and airport staff can see your requests and contact details.',
    'supportTitle': 'Help and support',
    'supportSubtitle': 'Airport contacts and common answers.',
    'contactsLabel': 'Airport contacts',
    'faqLabel': 'Frequently asked questions',
    'faqQ1': 'How early should I arrive?',
    'faqA1':
        'Contact your airline for the check-in time of your flight. The airport recommends arriving early for security screening.',
    'faqQ2': 'Where do I collect baggage?',
    'faqA2':
        'Baggage claim is in the arrivals area. Ask airport staff if your bag is delayed.',
    'faqQ3': 'How do I report a lost item?',
    'faqA3':
        'Open Lost and found and submit a report. Airport staff will review it.',
    'supportUnavailableTitle': 'Contacts not published',
    'supportUnavailableBody':
        'The airport has not published support contacts in the app yet. Ask at an information desk in the terminal.',
    'emergencyLabel': 'Emergency',
    'emailSupport': 'Email support',
    'statusResolved': 'Resolved',
    'saving': 'Saving...',
    'supportRequestTitle': 'New support request',
    'supportRequestSubtitle':
        'Tell us what happened. Airport staff answer here in the app.',
    'supportNewRequest': 'Send a request',
    'supportMyRequests': 'My support requests',
    'supportCategoryLabel': 'Enquiry category',
    'supportSubjectLabel': 'Subject',
    'supportDescriptionLabel': 'What happened?',
    'supportSubjectShort': 'Add a little more detail to the subject.',
    'supportPrivacyNote':
        'Only airport staff can read your request and your contact number.',
    'supportNoRequestsTitle': 'No support request yet',
    'supportNoRequestsBody':
        'Requests you send appear here with their status.',
    'supportLastUpdate': 'Last update',
    'supportCategoryFlight': 'Flight',
    'supportCategoryBaggage': 'Baggage',
    'supportCategoryTerminal': 'Terminal or facilities',
    'supportCategoryAccessibility': 'Accessibility help',
    'supportCategoryLostItem': 'Lost item',
    'supportCategoryFeedback': 'Feedback',
    'supportCategoryComplaint': 'Complaint',
    'notificationsLabel': 'Notifications',
    'notificationsFlights': 'Flight updates',
    'notificationsFlightsBody': 'Delay, gate and status changes.',
    'notificationsAnnouncements': 'Airport announcements',
    'notificationsAnnouncementsBody': 'Important notices from the airport.',
    'notificationsRequests': 'Request status',
    'notificationsRequestsBody': 'When staff update one of your requests.',
    'notificationsSaved': 'Your choice is saved.',
    'notificationsLoadError': 'Your notification choices did not load.',
    'notificationsSignedOut': 'Sign in to choose notifications.',
    'notificationHistoryTitle': 'Notification history',
    'notificationHistoryBody': 'Messages the airport sent.',
    'notificationHistoryEmpty': 'No message yet',
    'notificationHistoryEmptyBody':
        'Messages the airport sends appear here. A sent message is not proof '
        'that your device showed it.',
  };

  static const Map<String, String> _ha = {
    'appName': 'ZIA Connect',
    'airportName': 'Filin Jirgin Sama na Ƙasa na Zamfara',
    'airportCity': 'Gusau, Jihar Zamfara',
    'tagline': 'Tafiyar ku ta fara a nan',
    'retry': 'Sake gwadawa',
    'cancel': 'Soke',
    'save': 'Ajiye',
    'close': 'Rufe',
    'search': 'Bincike',
    'submit': 'Aika',
    'submitting': 'Ana aikawa...',
    'refresh': 'Sabunta',
    'viewAll': 'Duba duka',
    'back': 'Baya',
    'next': 'Gaba',
    'done': 'Kammala',
    'all': 'Duka',
    'optional': 'na zaɓi',
    'copy': 'Kwafi',
    'copied': 'An kwafa',
    'loading': 'Ana lodawa...',
    'errorGeneric': 'Wani abu ya ɓaci. Sake gwadawa.',
    'errorNetwork':
        'Babu haɗi da sabis na filin jirgin. Duba hanyar sadarwa ka sake gwadawa.',
    'errorPermission': 'Ba ka da izinin yin haka. Sake shiga ka gwada.',
    'errorNotFound': 'Wannan bayanin ba ya samuwa.',
    'errorUnauthenticated': 'Don Allah ka shiga don ci gaba.',
    'errorInvalidInput': 'Duba bayanan da ka shigar.',
    'errorUnsupportedPlatform':
        'Ba a saita ZIA Connect don wannan na\'urar ba tukuna.',
    'noResults': 'Babu sakamako',
    'awaitingVerification': 'Ana jiran tabbatarwa daga filin jirgin',
    'verifiedLabel': 'Filin jirgin ya tabbatar',
    'dataUnavailable': 'Ba ya samuwa tukuna',
    'lastUpdated': 'Sabuntawa ta ƙarshe',
    'startupTitle': 'ZIA Connect ya kasa farawa',
    'startupBody':
        'Manhajar ta kasa haɗi da sabis na filin jirgin. Duba hanyar sadarwa ka sake gwadawa.',
    'startupUnsupported':
        'Ba a saita ZIA Connect don wannan na\'urar ba tukuna. Yi amfani da manhajar Android ko yanar gizo.',
    'splashLoading': 'Ana shirya abokin tafiyar ku',
    'validationRequired': 'Ana bukatar wannan filin.',
    'validationNameShort': 'Shigar da cikakken sunanka.',
    'validationEmail': 'Shigar da ingantaccen adireshin imel.',
    'validationPasswordShort': 'Yi amfani da aƙalla haruffa 6.',
    'validationPasswordMismatch': 'Kalmomin sirri ba su daidaita.',
    'validationPhone': 'Shigar da ingantaccen lambar waya.',
    'validationDescriptionShort': 'Ƙara ɗan bayani.',
    'validationTooLong': 'Wannan rubutu ya yi tsawo.',
    'validationSelectDate': 'Zaɓi kwanan wata.',
    'validationDateOrder': 'Ranar ƙarshe dole ta biyo bayan ranar farawa.',
    'navHome': 'Gida',
    'navFlights': 'Jirage',
    'navUpdates': 'Sanarwa',
    'navRequests': 'Buƙatu',
    'navProfile': 'Bayanan martaba',
    'welcomeBack': 'Barka da dawowa',
    'loginSubtitle': 'Shiga don gudanar da sabis na filin jirgin.',
    'emailLabel': 'Adireshin imel',
    'passwordLabel': 'Kalmar sirri',
    'fullNameLabel': 'Cikakken suna',
    'phoneLabel': 'Lambar waya',
    'confirmPasswordLabel': 'Tabbatar da kalmar sirri',
    'loginButton': 'Shiga',
    'registerTitle': 'Ƙirƙiri asusunka',
    'registerSubtitle': 'Asusu ɗaya don jirage, buƙatu da sanarwa.',
    'createAccount': 'Ƙirƙiri asusu',
    'noAccount': 'Sabon zuwa ZIA Connect?',
    'haveAccount': 'Kana da asusu?',
    'forgotPassword': 'An manta kalmar sirri?',
    'resetPasswordTitle': 'Sake saita kalmar sirri',
    'resetPasswordBody':
        'Shigar da adireshin imel ɗinka. Idan akwai asusu da yake amfani da shi, za mu aika hanyar sake saitawa.',
    'sendResetLink': 'Aika hanyar sake saitawa',
    'resetSent':
        'Idan akwai asusu da ke amfani da wannan imel, an aika hanyar sake saitawa.',
    'loginError': 'Shiga ya kasa. Duba imel da kalmar sirri.',
    'registerError': 'Ba mu iya ƙirƙirar asusunka ba. Sake gwadawa.',
    'registerProfileWarning':
        'An ƙirƙiri asusunka amma bayanan martabarka ba su shirya ba. Sake shiga don kammalawa.',
    'sessionExpired': 'Zamanka ya ƙare. Don Allah sake shiga.',
    'signOut': 'Fita',
    'signOutConfirm': 'Kana so ka fita daga ZIA Connect?',
    'emailVerificationPending':
        'Tabbatar da imel ɗinka don kare asusunka.',
    'verifyEmail': 'Tabbatar da imel',
    'verificationSent': 'An aika imel ɗin tabbatarwa.',
    'emailVerified': 'An tabbatar da imel',
    'emailNotVerified': 'Ba a tabbatar da imel ba',
    'loginRequiredTitle': 'Ana bukatar shiga',
    'loginRequiredBody':
        'Wannan sabis yana adana bayanan sirri, don haka dole ka fara shiga.',
    'loginOrRegister': 'Shiga ko ƙirƙiri asusu',
    'passwordHelper': 'Aƙalla haruffa 6.',
    'rolePassenger': 'Fasinja',
    'greetingMorning': 'Barka da safiya',
    'greetingAfternoon': 'Barka da rana',
    'greetingEvening': 'Barka da yamma',
    'greetingGuest': 'Barka da zuwa',
    'dashboardWelcome': 'Filin jirginka, a wuri ɗaya',
    'quickServices': 'Sabis na filin jirgin',
    'latestUpdates': 'Sabbin sanarwa',
    'noUpdatesTitle': 'Babu sanarwa tukuna',
    'noUpdatesBody':
        'Sanarwar filin jirgin za ta bayyana a nan bayan ma\'aikata sun wallafa.',
    'upcomingFlight': 'Jirgi na gaba',
    'noUpcomingFlight': 'Babu jirgi da aka wallafa',
    'noUpcomingFlightBody':
        'Bayanan jirgi zai bayyana a nan idan filin jirgin ya wallafa.',
    'travelInfoTitle': 'Bayanan tafiya',
    'searchFlightHint': 'Nemo lambar jirgi, gari ko kamfanin jirgi',
    'flightsTitle': 'Jirage',
    'arrivals': 'Masu zuwa',
    'departures': 'Masu tashi',
    'flightSearchHint': 'Nemo jirage',
    'noFlightsTitle': 'Babu jirgi da aka wallafa',
    'noFlightsBody':
        'Filin jirgin bai wallafa jirage don wannan jeri ba tukuna. Ja ƙasa don sabuntawa.',
    'flightDetailsTitle': 'Bayanan jirgi',
    'airlineLabel': 'Kamfanin jirgi',
    'flightNumberLabel': 'Lambar jirgi',
    'scheduledLabel': 'Lokacin da aka tsara',
    'estimatedLabel': 'Lokacin da ake tsammani',
    'actualLabel': 'Lokacin gaskiya',
    'terminalLabel': 'Tasha',
    'gateLabel': 'Ƙofa',
    'statusLabel': 'Matsayi',
    'scheduleNotice':
        'Ma\'aikatan filin jirgin ne suka wallafa wannan jadawalin. Duba allon tasha don sauye-sauye.',
    'fromLabel': 'Daga',
    'toLabel': 'Zuwa',
    'notAvailable': 'Ba ya samuwa',
    'statusScheduled': 'An tsara',
    'statusBoarding': 'Ana hawa',
    'statusDelayed': 'An jinkirta',
    'statusDeparted': 'Ya tashi',
    'statusArrived': 'Ya isa',
    'statusCancelled': 'An soke',
    'statusUnknown': 'Ba a sani ba',
    'guideTitle': 'Jagorar filin jirgin',
    'guideSearchHint': 'Nemo a jagorar filin jirgin',
    'guideNoItemsTitle': 'Babu bayani tukuna',
    'guideNoItemsBody':
        'Bayanan filin jirgin zai bayyana a nan idan ma\'aikata sun wallafa.',
    'categoryTerminal': 'Tasha',
    'categoryCheckIn': 'Rajista',
    'categoryDepartures': 'Masu tashi',
    'categoryArrivals': 'Masu zuwa',
    'categoryBaggage': 'Kaya',
    'categorySecurity': 'Tsaro',
    'categoryFacilities': 'Kayan aiki',
    'categoryPrayer': 'Sallah',
    'categoryAccessibility': 'Taimako ga nakasassu',
    'categoryTransport': 'Motoci',
    'categoryShops': 'Shaguna da abinci',
    'categoryEmergency': 'Gaggawa',
    'categoryOther': 'Sauran',
    'updatesTitle': 'Sanarwa',
    'updatesSearchHint': 'Nemo sanarwa',
    'updateImportant': 'Muhimmi',
    'updateNotice': 'Sanarwa',
    'updateGeneral': 'Gabaɗaya',
    'markAllRead': 'Yi alama duka an karanta',
    'unreadLabel': 'Ba a karanta ba',
    'publishedLabel': 'An wallafa',
    'hotelsTitle': 'Otal',
    'hotelsSubtitle': 'Wuraren kwana da filin jirgin ya tabbatar.',
    'hotelSearchHint': 'Nemo otal',
    'noHotelsTitle': 'Babu otal da aka tabbatar',
    'noHotelsBody':
        'Filin jirgin bai wallafa otal da aka tabbatar ba. Sake dubawa daga baya.',
    'hotelDetailsTitle': 'Bayanan otal',
    'facilitiesLabel': 'Kayan aiki',
    'contactLabel': 'Tuntuɓi',
    'priceFromLabel': 'Farashi daga',
    'priceOnRequest': 'Farashi a kan buƙata',
    'requestStay': 'Nemi wurin kwana',
    'stayRequestTitle': 'Buƙatar wurin kwana',
    'checkInLabel': 'Ranar shiga',
    'checkOutLabel': 'Ranar fita',
    'roomsLabel': 'Ɗakuna',
    'guestsLabel': 'Baƙi',
    'notesLabel': 'Bayanan ƙari',
    'requestSuccessTitle': 'An aika buƙata',
    'requestSuccessBody':
        'Filin jirgin yana da buƙatarka. Kana iya bin matsayinta a Buƙatu.',
    'requestReference': 'Lambar tunani',
    'viewMyRequests': 'Duba buƙatuna',
    'contactUnavailable': 'Ba a wallafa bayanan tuntuɓi ba',
    'transportTitle': 'Motocin filin jirgin',
    'transportSubtitle': 'Nemi motar da filin jirgin ya tabbatar.',
    'providersLabel': 'Masu bayarwa',
    'noProvidersTitle': 'Babu masu bayarwa da aka tabbatar',
    'noProvidersBody':
        'Filin jirgin bai wallafa masu jigilar motoci da aka tabbatar ba.',
    'requestTransport': 'Nemi mota',
    'transportRequestTitle': 'Buƙatar mota',
    'pickupLabel': 'Wurin ɗauka',
    'dropoffLabel': 'Inda za a je',
    'passengersLabel': 'Fasinjoji',
    'pickupTimeLabel': 'Lokacin ɗauka',
    'vehicleLabel': 'IrIn mota',
    'prayerTitle': 'Lokutan sallah',
    'prayerSubtitle': 'An lissafta don wurin filin jirgin.',
    'nextPrayerLabel': 'Sallah ta gaba',
    'timeRemainingLabel': 'Sauran lokaci',
    'calculationMethodLabel': 'Hanyar lissafi',
    'locationLabel': 'Wuri',
    'qiblahTitle': 'Alkiblar sallah',
    'qiblahBearingLabel': 'Kwana daga arewa',
    'qiblahNote':
        'Wannan lissafin kwana ne, ba karatun kamfas ba. Yi amfani da kamfas na zahiri ka tabbatar a wuri.',
    'prayerSourceNote':
        'An lissafta lokutan a wannan na\'urar kuma suna iya bambanta kaɗan da sanarwar filin jirgin.',
    'fajr': 'Subhi',
    'dhuhr': 'Azahar',
    'asr': 'La\'asar',
    'maghrib': 'Magariba',
    'isha': 'Isha',
    'currentPrayerLabel': 'Sallah ta yanzu',
    'methodMwl': 'Ƙungiyar Musulmi ta Duniya',
    'methodIsna': 'Ƙungiyar Musulmi ta Amurka ta Arewa',
    'methodEgyptian': 'Hukumar Masar',
    'methodKarachi': 'Jami\'ar Kimiyyar Musulunci, Karachi',
    'methodUmmAlQura': 'Umm al-Qura, Makka',
    'airportLocation': 'Filin Jirgin Sama na Zamfara',
    'cityLocation': 'Tsakiyar Gusau',
    'selectLocation': 'Zaɓi wuri',
    'selectMethod': 'Zaɓi hanya',
    'lostFoundTitle': 'Abin da ya ɓace',
    'lostFoundSubtitle': 'Ba da rahoto ka bi matsayinsa.',
    'reportLost': 'Rahoto abin da ya ɓace',
    'reportFound': 'Rahoto abin da aka samu',
    'reportFormTitle': 'Rahoton abu',
    'itemCategoryLabel': 'Nau\'in abu',
    'itemDescriptionLabel': 'Bayanin abu',
    'incidentDateLabel': 'Kwanan wata',
    'incidentLocationLabel': 'Wuri a filin jirgin',
    'contactNameLabel': 'Sunan mai tuntuɓa',
    'contactPhoneLabel': 'Wayar mai tuntuɓa',
    'contactEmailLabel': 'Imel ɗin mai tuntuɓa',
    'myReportsLabel': 'Rahotaina',
    'noReportsTitle': 'Babu rahoto tukuna',
    'noReportsBody': 'Rahoton da ka aika zai bayyana a nan.',
    'privacyNote':
        'Bayanan tuntuɓarka ma\'aikatan filin jirgin ne kawai za su gani, ba sauran fasinjoji ba.',
    'reportTypeLost': 'Abin da ya ɓace',
    'reportTypeFound': 'Abin da aka samu',
    'categoryElectronics': 'Na\'urar lantarki',
    'categoryDocuments': 'Takardu',
    'categoryClothing': 'Tufafi',
    'categoryPersonal': 'Kayan sirri',
    'requestsTitle': 'Buƙatuna',
    'requestsSubtitle': 'Wurin kwana, mota da abin da ya ɓace.',
    'noRequestsTitle': 'Babu buƙata tukuna',
    'noRequestsBody': 'Idan ka aika buƙata, za ka iya bin matsayinta a nan.',
    'requestTypeLabel': 'Nau\'i',
    'referenceLabel': 'Lambar tunani',
    'submittedOnLabel': 'An aika',
    'requestDetailsTitle': 'Bayanan buƙata',
    'typeAccommodation': 'Wurin kwana',
    'typeTransport': 'Mota',
    'typeLostFound': 'Abin da ya ɓace',
    'statusSubmitted': 'An aika',
    'statusInReview': 'Ana dubawa',
    'statusAccepted': 'An karɓa',
    'statusRejected': 'An ƙi',
    'statusCompleted': 'An kammala',
    'statusMatched': 'An daidaita',
    'statusClosed': 'An rufe',
    'signInToViewRequests': 'Shiga don ganin buƙatunka na sirri.',
    'profileTitle': 'Bayanan martaba',
    'accountSection': 'Asusu',
    'editProfileTitle': 'Gyara bayanan martaba',
    'saveChanges': 'Ajiye canje-canje',
    'profileUpdated': 'An sabunta bayanan martaba.',
    'profileLoadError': 'Ba a iya loda bayanan martabarka ba.',
    'memberSince': 'Memba tun',
    'deleteAccount': 'Share asusu',
    'deleteAccountBody':
        'Wannan zai cire asusunka da bayanan martabarka. Buƙatun da ka riga ka aika zuwa filin jirgin za su kasance a rikodin filin jirgin ba tare da bayanan shigarka ba. Ba za a iya dawo da wannan ba.',
    'deleteAccountConfirm': 'Share asusuna',
    'deleteAccountDone': 'An share asusunka.',
    'deleteAccountFailed': 'Ba mu iya share asusunka ba. Sake shiga ka gwada.',
    'phoneMissing': 'Babu lambar waya da aka ajiye',
    'settingsTitle': 'Saituna',
    'languageLabel': 'Harshe',
    'english': 'Turanci',
    'hausa': 'Hausa',
    'appearanceLabel': 'Kamanni',
    'themeSystem': 'Bi saitun na\'ura',
    'themeLight': 'Haske',
    'themeDark': 'Duhu',
    'aboutLabel': 'Game da mu',
    'aboutBody':
        'ZIA Connect shine abokin tafiyar fasinja na Filin Jirgin Sama na Zamfara.',
    'versionLabel': 'Sigar',
    'tourLabel': 'Ziyarar maraba',
    'tourSubtitle': 'Duba abin da ZIA Connect zai iya yi',
    'preferencesNote':
        'Ana ajiye harshe da kamanni a asusunka, ana dawo da su idan ka shiga.',
    'settingsPrivacyTitle': 'Sirri',
    'settingsPrivacyBody':
        'Bayanan martabarka, buƙatunka da bayanan tuntuɓarka kai da ma\'aikatan filin jirgin ne kawai ke gani.',
    'requestsSummaryOpenLabel': 'Buƙatun da ke buɗe',
    'requestsSummaryTotalLabel': 'Duka buƙatu',
    'loadMore': 'Loda ƙari',
    'tourTitle1': 'Abokin tafiyar filin jirginka',
    'tourBody1':
        'Bi jirage masu zuwa da masu tashi, ka karanta sabbin sanarwa.',
    'tourTitle2': 'Nemi sabis',
    'tourBody2':
        'Nemi wurin kwana, mota ko taimako kan abin da ya ɓace.',
    'tourTitle3': 'Ka kiyaye bayananka a sirri',
    'tourBody3':
        'Kai da ma\'aikatan filin jirgin ne kawai za su ga buƙatunka da bayanan tuntuɓarka.',
    'supportTitle': 'Taimako da tallafi',
    'supportSubtitle': 'Bayanan tuntuɓi da amsoshin gama gari.',
    'contactsLabel': 'Bayanan tuntuɓin filin jirgin',
    'faqLabel': 'Tambayoyin da ake yawan yi',
    'faqQ1': 'Har yaushe zan isa filin jirgin?',
    'faqA1':
        'Tuntuɓi kamfanin jirginka don lokacin rajista. Filin jirgin na ba da shawarar isowa da wuri don binciken tsaro.',
    'faqQ2': 'A ina zan karɓi kayana?',
    'faqA2':
        'Ana karɓi kaya a yankin masu zuwa. Tambayi ma\'aikata idan kayanka ya jinkirta.',
    'faqQ3': 'Yaya zan rahoto abin da ya ɓace?',
    'faqA3':
        'Buɗe Abin da ya ɓace ka aika rahoto. Ma\'aikatan filin jirgin za su duba.',
    'supportUnavailableTitle': 'Ba a wallafa bayanan tuntuɓi ba',
    'supportUnavailableBody':
        'Filin jirgin bai wallafa bayanan tallafi a manhajar ba tukuna. Tambayi teburin bayanai a tasha.',
    'emergencyLabel': 'Gaggawa',
    'emailSupport': 'Taimako ta imel',
    'statusResolved': 'An warware',
    'saving': 'Ana ajiyawa...',
    'supportRequestTitle': 'Sabuwar buƙatar taimako',
    'supportRequestSubtitle':
        'Faɗa mana abin da ya faru. Ma\'aikatan filin jirgin za su amsa a nan.',
    'supportNewRequest': 'Aika buƙata',
    'supportMyRequests': 'Buƙatun taimako na',
    'supportCategoryLabel': 'Irin tambaya',
    'supportSubjectLabel': 'Take',
    'supportDescriptionLabel': 'Me ya faru?',
    'supportSubjectShort': 'Ƙara ɗan bayani a cikin take.',
    'supportPrivacyNote':
        'Ma\'aikatan filin jirgin ne kawai za su iya karanta buƙatarka da lambar wayarka.',
    'supportNoRequestsTitle': 'Babu buƙatar taimako tukuna',
    'supportNoRequestsBody':
        'Buƙatun da ka aika za su bayyana a nan tare da matsayinsu.',
    'supportLastUpdate': 'Sabuntawa ta ƙarshe',
    'supportCategoryFlight': 'Jirgi',
    'supportCategoryBaggage': 'Kaya',
    'supportCategoryTerminal': 'Tasha ko kayan aiki',
    'supportCategoryAccessibility': 'Taimako ga nakasassu',
    'supportCategoryLostItem': 'Abin da ya ɓace',
    'supportCategoryFeedback': 'Shawara',
    'supportCategoryComplaint': 'Ƙorafi',
    'notificationsLabel': 'Sanarwa',
    'notificationsFlights': 'Canjin jirage',
    'notificationsFlightsBody': 'Jinkiri, ƙofa da canjin matsayi.',
    'notificationsAnnouncements': 'Sanarwar filin jirgin',
    'notificationsAnnouncementsBody': 'Muhimman sanarwa daga filin jirgin.',
    'notificationsRequests': 'Matsayin buƙata',
    'notificationsRequestsBody':
        'Lokacin da ma\'aikata suka sabunta ɗaya daga cikin buƙatunka.',
    'notificationsSaved': 'An ajiye zaɓinka.',
    'notificationsLoadError': 'Zaɓin sanarwarka bai loda ba.',
    'notificationsSignedOut': 'Shiga don zaɓar sanarwa.',
    'notificationHistoryTitle': 'Tarihin sanarwa',
    'notificationHistoryBody': 'Saƙonnin da filin jirgin ya aika.',
    'notificationHistoryEmpty': 'Babu saƙo tukuna',
    'notificationHistoryEmptyBody':
        'Saƙonnin da filin jirgin ya aika za su bayyana a nan. Aika saƙo ba '
        'tabbacin cewa wayarka ta nuna shi ba ne.',
  };
}

/// Provides [AppLocalizations] to the widget tree.
class AppLocalizationsScope extends InheritedWidget {
  const AppLocalizationsScope({
    super.key,
    required this.language,
    required super.child,
  });

  final AppLanguage language;

  AppLocalizations get localizations => AppLocalizations(language);

  @override
  bool updateShouldNotify(AppLocalizationsScope oldWidget) {
    return oldWidget.language != language;
  }
}

/// Short access: `context.l10n.flightsTitle`.
extension AppLocalizationsContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
