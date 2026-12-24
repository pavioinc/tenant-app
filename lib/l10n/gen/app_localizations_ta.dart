// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tamil (`ta`).
class AppLocalizationsTa extends AppLocalizations {
  AppLocalizationsTa([String locale = 'ta']) : super(locale);

  @override
  String get amenitiesActionFailed => 'அது நடக்கவில்லை. மீண்டும் முயலவும்';

  @override
  String get amenitiesAfternoon => 'மதியம்';

  @override
  String get amenitiesAlreadyOnBill => 'இது ஏற்கனவே உங்கள் பில்லில் உள்ளது.';

  @override
  String get amenitiesAskForADropOff => 'ஒப்படைக்கக் கோருங்கள்';

  @override
  String get amenitiesAskForDropOff => 'ஒப்படைக்கக் கோரு';

  @override
  String get amenitiesAsked =>
      'கோரப்பட்டது. உங்கள் பொருட்களைக் கவுன்ட்டருக்கு எடுத்துச் செல்லவும்.';

  @override
  String get amenitiesBook => 'முன்பதிவு செய்';

  @override
  String get amenitiesBookFailed =>
      'முன்பதிவு செய்ய முடியவில்லை. மீண்டும் முயலவும்';

  @override
  String amenitiesBookFor(String price) {
    return '$price-க்கு முன்பதிவு செய்';
  }

  @override
  String get amenitiesBookTimeHeading => 'நேரத்தை முன்பதிவு செய்';

  @override
  String get amenitiesBooked => 'முன்பதிவு ஆனது';

  @override
  String get amenitiesBooking => 'பதிவாகிறது…';

  @override
  String get amenitiesBookingCancelled => 'முன்பதிவு ரத்து செய்யப்பட்டது';

  @override
  String get amenitiesCameraFailed =>
      'கேமரா இயங்கவில்லை. உங்கள் நேரத்தைப் பயன்படுத்தியதாகக் குறிக்க விடுதியிடம் கேளுங்கள்.';

  @override
  String get amenitiesCameraPermission =>
      'குறியீட்டைப் படிக்க Pavio-வுக்குக் கேமரா தேவை. உங்கள் ஃபோன் அமைப்புகளில் அனுமதிக்கவும்.';

  @override
  String get amenitiesCancelBooking => 'முன்பதிவை ரத்துசெய்';

  @override
  String get amenitiesCancelBookingTitle => 'இந்த முன்பதிவை ரத்துசெய்யவா?';

  @override
  String get amenitiesCancelRequest => 'கோரிக்கையை ரத்துசெய்';

  @override
  String get amenitiesCancelRequestTitle => 'இந்தக் கோரிக்கையை ரத்துசெய்யவா?';

  @override
  String get amenitiesCancelled => 'ரத்துசெய்யப்பட்டது';

  @override
  String get amenitiesCodeFailed =>
      'குறியீடு கிடைக்கவில்லை. உங்கள் இணைப்பைச் சரிபார்க்கவும்';

  @override
  String get amenitiesCodeHint => 'இதைக் கவுன்ட்டரில் காட்டவும்.';

  @override
  String amenitiesCodeSemantics(String digits) {
    return 'குறியீடு $digits';
  }

  @override
  String get amenitiesCollected => 'பெற்றது';

  @override
  String amenitiesCollectedOn(String date) {
    return '$date அன்று பெறப்பட்டது';
  }

  @override
  String amenitiesCredited(String amount) {
    return '$amount உங்கள் கணக்கில் வரவு வைக்கப்பட்டது.';
  }

  @override
  String get amenitiesDayToday => 'இன்று';

  @override
  String get amenitiesDayTomorrow => 'நாளை';

  @override
  String amenitiesDayUntil(String day, String time) {
    return '$day, $time வரை';
  }

  @override
  String amenitiesDropOffAbout(String day, int count) {
    return '$day ஒப்படைக்கவும், பொருட்கள்: சுமார் $count';
  }

  @override
  String get amenitiesDropOffOn => 'ஒப்படைக்கும் நாள்';

  @override
  String amenitiesDurationDays(int days) {
    return '$days நாட்கள்';
  }

  @override
  String amenitiesDurationHours(int hours) {
    return '$hours மணி';
  }

  @override
  String amenitiesDurationHoursMinutes(int hours, int minutes) {
    return '$hours மணி $minutes நிமிடம்';
  }

  @override
  String amenitiesDurationMinutes(int minutes) {
    return '$minutes நிமிடம்';
  }

  @override
  String get amenitiesEvening => 'மாலை';

  @override
  String get amenitiesFewer => 'குறை';

  @override
  String get amenitiesFree => 'இலவசம்';

  @override
  String amenitiesFreeLeftThisMonth(int count) {
    return 'இந்த மாதம் $count இலவசம் மீதம்';
  }

  @override
  String get amenitiesHowManyThings => 'சுமார் எத்தனை பொருட்கள்';

  @override
  String amenitiesInUseUntil(String time) {
    return '$time வரை பயன்பாட்டில்';
  }

  @override
  String get amenitiesKeepIt => 'அப்படியே இருக்கட்டும்';

  @override
  String get amenitiesLast30Days => 'கடந்த 30 நாட்கள்';

  @override
  String amenitiesLateCancelBody(String fee) {
    return 'ரத்துசெய்யத் தாமதமாகிவிட்டது: $fee கட்டணம் உங்கள் அடுத்த பில்லில் சேரும்.';
  }

  @override
  String get amenitiesLaundryHeading => 'சலவை மற்றும் இஸ்திரி';

  @override
  String get amenitiesLimitSemantics =>
      'கூடுதல் செலவுகளுக்கான வரம்பில் பயன்படுத்தியது';

  @override
  String amenitiesLimitUsed(String owed, String limit) {
    return 'கூடுதல் செலவுகளுக்கான $limit வரம்பில் $owed பயன்பாட்டில் உள்ளது';
  }

  @override
  String amenitiesLineBag(String quantity, String name) {
    return '$quantity பை $name';
  }

  @override
  String amenitiesLineBags(String quantity, String name) {
    return '$quantity பைகள் $name';
  }

  @override
  String amenitiesLineKg(String quantity, String name) {
    return '$quantity கிலோ $name';
  }

  @override
  String get amenitiesLoadFailed =>
      'ஏற்ற முடியவில்லை. மீண்டும் முயல கீழே இழுக்கவும்';

  @override
  String amenitiesMinutesLeftToScan(int minutes) {
    return 'ஸ்கேன் செய்ய $minutes நிமிடம் உள்ளது';
  }

  @override
  String get amenitiesMore => 'கூட்டு';

  @override
  String get amenitiesMorning => 'காலை';

  @override
  String get amenitiesMyCode => 'என் குறியீடு';

  @override
  String get amenitiesNewCodeEveryTwoMinutes =>
      'ஒவ்வொரு இரண்டு நிமிடத்துக்கும் புதிய குறியீடு தானாகவே வரும்.';

  @override
  String amenitiesNextFreeToday(String time) {
    return 'இன்று அடுத்த காலி நேரம்: $time';
  }

  @override
  String get amenitiesNoCharge => 'கட்டணம் எதுவும் இல்லை.';

  @override
  String get amenitiesNoDayOpen => 'இப்போது எந்த நாளும் கிடைக்கவில்லை.';

  @override
  String get amenitiesNoTimesLeft => 'இந்த நாளில் காலி நேரம் இல்லை';

  @override
  String get amenitiesNotNow => 'இப்போது வேண்டாம்';

  @override
  String get amenitiesNotOpenYet => 'முன்பதிவு இன்னும் திறக்கப்படவில்லை';

  @override
  String get amenitiesNoteLabel => 'தெரிவிக்க வேண்டியது (விருப்பம்)';

  @override
  String get amenitiesNothingLeftToday =>
      'இன்று காலி இல்லை. வரும் நாட்களைப் பாருங்கள்.';

  @override
  String get amenitiesNothingToBook => 'முன்பதிவு செய்ய இன்னும் எதுவும் இல்லை.';

  @override
  String get amenitiesPayWhatCounted =>
      'கவுன்ட்டரில் எண்ணப்படுவதற்கு, அடுத்த பில்லில் பணம் செலுத்துவீர்கள்.';

  @override
  String amenitiesPriceEach(String price) {
    return 'ஒன்றுக்கு $price';
  }

  @override
  String amenitiesPriceFrom(String price) {
    return '$price முதல்';
  }

  @override
  String amenitiesPriceOnStart(String price) {
    return 'நீங்கள் தொடங்கும்போது $price உங்கள் அடுத்த பில்லில் சேரும்.';
  }

  @override
  String amenitiesPricePerBag(String price) {
    return 'ஒரு பைக்கு $price';
  }

  @override
  String amenitiesPricePerKg(String price) {
    return 'கிலோவுக்கு $price';
  }

  @override
  String amenitiesReadyAboutAfterDropOff(int hours) {
    return 'ஒப்படைத்த சுமார் $hours மணி நேரத்தில் தயாராகும்';
  }

  @override
  String amenitiesReadyAboutAfterYouDropOff(int hours) {
    return 'நீங்கள் ஒப்படைத்த சுமார் $hours மணி நேரத்தில் தயாராகும்.';
  }

  @override
  String amenitiesReadyBy(String day, String time) {
    return '$day, $time-க்குள் தயாராகும்';
  }

  @override
  String get amenitiesReadyToCollect =>
      'பெற்றுக்கொள்ளத் தயார். கவுன்ட்டரில் உங்கள் குறியீட்டைக் காட்டவும்.';

  @override
  String amenitiesReply(String note) {
    return 'பதில்: $note';
  }

  @override
  String get amenitiesReportExample => 'உதாரணமாக, ஒரு சட்டை காணவில்லை';

  @override
  String get amenitiesReportProblem => 'சிக்கலைத் தெரிவி';

  @override
  String get amenitiesReportSent => 'கவுன்ட்டருக்கு அனுப்பப்பட்டது';

  @override
  String get amenitiesRequestCancelled => 'கோரிக்கை ரத்து செய்யப்பட்டது';

  @override
  String amenitiesRuleCancel(int minutes, String fee) {
    return '$minutes நிமிடங்களுக்கு முன்பு வரை இலவசமாக ரத்துசெய்யலாம். அதன் பிறகு கட்டணம் $fee.';
  }

  @override
  String get amenitiesRuleNoCharge => 'இந்த நேரத்துக்குக் கட்டணம் இல்லை.';

  @override
  String amenitiesRulePrice(String price) {
    return 'நீங்கள் தொடங்கியதும் $price உங்கள் அடுத்த பில்லில் சேரும்.';
  }

  @override
  String amenitiesRuleScan(int minutes) {
    return 'தொடங்கிய $minutes நிமிடங்களுக்குள் இயந்திரத்தில் உள்ள குறியீட்டை ஸ்கேன் செய்யவும், இல்லையெனில் நேரம் விடுவிக்கப்படும்.';
  }

  @override
  String amenitiesRuleScanFee(int minutes, String fee) {
    return 'தொடங்கிய $minutes நிமிடங்களுக்குள் இயந்திரத்தில் உள்ள குறியீட்டை ஸ்கேன் செய்யவும், இல்லையெனில் நேரம் விடுவிக்கப்பட்டு $fee கட்டணம் விதிக்கப்படும்.';
  }

  @override
  String get amenitiesScanAMachine => 'இயந்திரத்தை ஸ்கேன் செய்';

  @override
  String get amenitiesScanTimePassed => 'ஸ்கேன் செய்யும் நேரம் முடிந்துவிட்டது';

  @override
  String get amenitiesScanTitle => 'இயந்திரத்தை ஸ்கேன் செய்';

  @override
  String get amenitiesScanToStart => 'தொடங்க ஸ்கேன் செய்';

  @override
  String get amenitiesSend => 'அனுப்பு';

  @override
  String get amenitiesSending => 'அனுப்புகிறது…';

  @override
  String get amenitiesShowMyCode => 'என் குறியீட்டைக் காட்டு';

  @override
  String amenitiesSlotFree(int count) {
    return '$count காலி';
  }

  @override
  String get amenitiesSlotFull => 'நிரம்பியது';

  @override
  String get amenitiesSlotYours => 'உங்களுடையது';

  @override
  String get amenitiesSlotsLoadFailed =>
      'நேரங்களை ஏற்ற முடியவில்லை. மீண்டும் முயலவும்';

  @override
  String amenitiesSlotsNoCharge(String length) {
    return 'கட்டணம் இல்லை. ஒவ்வொரு நேரமும் $length.';
  }

  @override
  String amenitiesSlotsPrice(String price, String length) {
    return 'ஒரு முறைக்கு $price, அடுத்த பில்லில் சேரும். ஒவ்வொன்றும் $length.';
  }

  @override
  String amenitiesStartedOn(String unit) {
    return '$unit இயங்கத் தொடங்கியது';
  }

  @override
  String amenitiesStartsIn(String length) {
    return 'தொடங்க இன்னும் $length';
  }

  @override
  String get amenitiesStatusCancelledLate => 'தாமதமாக ரத்து';

  @override
  String get amenitiesStatusMissed => 'தவறவிட்டது';

  @override
  String get amenitiesStatusUsed => 'பயன்படுத்தப்பட்டது';

  @override
  String get amenitiesStepAsked => 'கேட்டது';

  @override
  String get amenitiesStepReady => 'தயார்';

  @override
  String amenitiesStepSemantics(String name, int step, int total) {
    return '$name, படி $step/$total';
  }

  @override
  String get amenitiesStepWithStaff => 'பணியில்';

  @override
  String amenitiesStripSemantics(int free, int total) {
    return 'இன்று $total நேரங்களில் $free காலி';
  }

  @override
  String get amenitiesTimeLeftToScan => 'ஸ்கேன் செய்ய மீதமுள்ள நேரம்';

  @override
  String get amenitiesTimeUntilNewCode => 'புதிய குறியீடு வரும் வரையான நேரம்';

  @override
  String get amenitiesTitle => 'வசதிகள்';

  @override
  String get amenitiesTomorrow => 'நாளை';

  @override
  String get amenitiesTryAgain => 'மீண்டும் முயல்';

  @override
  String amenitiesUntilDate(String time, String date) {
    return '$time வரை, $date';
  }

  @override
  String get amenitiesWaitingAnswer => 'பதிலுக்காகக் காத்திருக்கிறது.';

  @override
  String get amenitiesWhatIsWrong => 'என்ன சிக்கல்?';

  @override
  String amenitiesYouReported(String message) {
    return 'நீங்கள் தெரிவித்தது: $message';
  }

  @override
  String get amenitiesYourQrCode => 'உங்கள் QR குறியீடு';

  @override
  String get authBirthdate => 'பிறந்த தேதி (விருப்பத்தேர்வு)';

  @override
  String get authBirthdateFormat => 'மாதம்/நாள்/ஆண்டு';

  @override
  String get authConfirmNewPassword => 'புதிய கடவுச்சொல்லை உறுதிசெய்';

  @override
  String get authCreateAccount => 'கணக்கை உருவாக்கு';

  @override
  String get authCreateAccountLink =>
      'Pavio-க்குப் புதியவரா? கணக்கை உருவாக்குங்கள்';

  @override
  String get authCreateAccountTitle => 'கணக்கை உருவாக்கு';

  @override
  String get authCreating => 'உருவாக்குகிறது…';

  @override
  String get authEmail => 'மின்னஞ்சல்';

  @override
  String get authEnterEmailPassword =>
      'உங்கள் மின்னஞ்சலையும் கடவுச்சொல்லையும் உள்ளிடுங்கள்';

  @override
  String get authEnterFirstName => 'உங்கள் முதல் பெயரை உள்ளிடுங்கள்';

  @override
  String get authEnterLastName => 'உங்கள் கடைசிப் பெயரை உள்ளிடுங்கள்';

  @override
  String get authEnterPasswordHint => 'உங்கள் கடவுச்சொல்லை உள்ளிடுங்கள்';

  @override
  String get authEnterResetCode =>
      'மின்னஞ்சலில் வந்த மீட்டமைப்புக் குறியீட்டை உள்ளிடுங்கள்';

  @override
  String get authFirstName => 'முதல் பெயர்';

  @override
  String get authFirstNameExample => 'ஜான்';

  @override
  String get authForgotIntro =>
      'நீங்கள் பதிவு செய்த மின்னஞ்சலை உள்ளிடுங்கள். அதில் கணக்கு இருந்தால், மீட்டமைப்புக் குறியீட்டை அனுப்புவோம்.';

  @override
  String get authForgotPasswordLink => 'கடவுச்சொல் மறந்துவிட்டதா?';

  @override
  String get authForgotPasswordTitle => 'கடவுச்சொல் மறந்தது';

  @override
  String get authHaveAccount => 'ஏற்கெனவே கணக்கு உள்ளதா?';

  @override
  String get authInvalidEmail => 'சரியான மின்னஞ்சல் முகவரியை உள்ளிடுங்கள்';

  @override
  String get authInvalidResetCode =>
      'இந்தக் குறியீடு தவறானது அல்லது காலாவதியானது — புதிய குறியீட்டைக் கேளுங்கள்';

  @override
  String get authLastName => 'கடைசிப் பெயர்';

  @override
  String get authLastNameExample => 'ஸ்மித்';

  @override
  String get authLeaseEmail => 'ஒப்பந்தத்தில் உள்ள மின்னஞ்சல்';

  @override
  String get authLeaseEmailNote =>
      'கவனிக்கவும்: உங்கள் வாடகை ஒப்பந்தத்துடன் இணைந்த மின்னஞ்சல் முகவரியையே பயன்படுத்த வேண்டும்.';

  @override
  String get authLeaseEmailWhy =>
      'இதன் மூலமே உங்களை உங்கள் சொத்துடன் இணைக்கிறோம். விண்ணப்பிக்கும்போது எந்த மின்னஞ்சல் முகவரியைப் பயன்படுத்தினீர்கள் என்று நினைவில்லை எனில், உங்கள் சொத்து மேலாளரைத் தொடர்புகொள்ளுங்கள்.';

  @override
  String get authLogIn => 'உள்நுழை';

  @override
  String get authLogInLink => 'உள்நுழையுங்கள்';

  @override
  String get authLoggingIn => 'உள்நுழைகிறது…';

  @override
  String get authLoginSubtitle =>
      'வாடகை செலுத்த, புகார் அளிக்க, உங்கள் தங்குதலை நிர்வகிக்க உள்நுழையுங்கள்.';

  @override
  String get authNetworkError =>
      'நெட்வொர்க் பிழை — இணைப்பைச் சரிபார்த்து மீண்டும் முயலுங்கள்';

  @override
  String get authNewPassword => 'புதிய கடவுச்சொல்';

  @override
  String get authNewPasswordHint => 'புதிய கடவுச்சொல்லை உள்ளிடுங்கள்';

  @override
  String get authPassword => 'கடவுச்சொல்';

  @override
  String get authPasswordHint => 'உங்கள் கடவுச்சொல்';

  @override
  String get authPasswordMismatch => 'கடவுச்சொற்கள் பொருந்தவில்லை';

  @override
  String get authPasswordResetDone =>
      'கடவுச்சொல் மாற்றப்பட்டது — புதிய கடவுச்சொல்லுடன் உள்நுழையுங்கள்';

  @override
  String get authPasswordRules =>
      'குறைந்தது 8 எழுத்துகள், 1 ஆங்கிலச் சிறிய எழுத்து, 1 ஆங்கிலப் பெரிய எழுத்து, 1 எண், 1 சிறப்புக் குறியீடு';

  @override
  String get authReenterPasswordHint =>
      'புதிய கடவுச்சொல்லை மீண்டும் உள்ளிடுங்கள்';

  @override
  String get authResetCode => 'மீட்டமைப்புக் குறியீடு';

  @override
  String get authResetCodeHint => 'மின்னஞ்சலில் உள்ள குறியீட்டை ஒட்டுங்கள்';

  @override
  String get authResetCodeSent =>
      'அந்த மின்னஞ்சலில் கணக்கு இருந்தால், மீட்டமைப்புக் குறியீட்டை அனுப்பியுள்ளோம்.';

  @override
  String get authResetIntro =>
      'நாங்கள் மின்னஞ்சலில் அனுப்பிய குறியீட்டையும் புதிய கடவுச்சொல்லையும் உள்ளிடுங்கள்.';

  @override
  String get authResetPassword => 'கடவுச்சொல்லை மீட்டமை';

  @override
  String get authResetting => 'மீட்டமைக்கிறது…';

  @override
  String get authSendResetCode => 'குறியீட்டை அனுப்பு';

  @override
  String get authSending => 'அனுப்புகிறது…';

  @override
  String get authWeakPassword =>
      'கடவுச்சொல் கீழே உள்ள நிபந்தனைகளைப் பூர்த்தி செய்யவில்லை';

  @override
  String get authWelcomeBack => 'மீண்டும் வரவேற்கிறோம்';

  @override
  String get commonCancel => 'ரத்துசெய்';

  @override
  String get commonClose => 'மூடு';

  @override
  String commonDaysAgo(int days) {
    return '$days நாட்களுக்கு முன்';
  }

  @override
  String get commonHidePassword => 'கடவுச்சொல்லை மறை';

  @override
  String get commonRequestFailed => 'கோரிக்கை தோல்வியடைந்தது';

  @override
  String get commonRetry => 'மீண்டும் முயல்';

  @override
  String get commonSave => 'சேமி';

  @override
  String get commonShowPassword => 'கடவுச்சொல்லைக் காட்டு';

  @override
  String get commonToday => 'இன்று';

  @override
  String get commonYesterday => 'நேற்று';

  @override
  String get complaintsAddUpdate => 'ஒரு தகவலைச் சேர்க்கவும்…';

  @override
  String get complaintsCategoryCleaning => 'சுத்தம் செய்தல்';

  @override
  String get complaintsCategoryElectrical => 'மின்சாரம்';

  @override
  String get complaintsCategoryFurniture => 'மரச்சாமான்கள்';

  @override
  String get complaintsCategoryInternet => 'இணையம்';

  @override
  String get complaintsCategoryLabel => 'வகை';

  @override
  String get complaintsCategoryNoise => 'சத்தத் தொந்தரவு';

  @override
  String get complaintsCategoryOther => 'மற்றவை';

  @override
  String get complaintsCategoryPlumbing => 'பிளம்பிங்';

  @override
  String complaintsCategoryRoom(String category, String room) {
    return '$category · அறை $room';
  }

  @override
  String get complaintsDescribeIssue => 'சிக்கலை விவரிக்கவும்';

  @override
  String get complaintsDescription => 'விளக்கம்';

  @override
  String get complaintsEmptyOpen =>
      'நிலுவைப் புகார்கள் இல்லை — புகார் அளிக்க \"புதிய புகார்\" என்பதைத் தட்டவும்.';

  @override
  String get complaintsEmptyResolved =>
      'தீர்க்கப்பட்ட புகார்கள் இன்னும் இல்லை.';

  @override
  String get complaintsLoadFailed =>
      'உங்கள் புகார்களை ஏற்ற முடியவில்லை — மீண்டும் முயலவும்';

  @override
  String get complaintsNewRequest => 'புதிய புகார்';

  @override
  String get complaintsNoReply => 'இன்னும் பதில் இல்லை';

  @override
  String get complaintsNoUpdates =>
      'இன்னும் புதுப்பிப்புகள் இல்லை — சொத்து மேலாளர் இங்கே பதிலளிப்பார்.';

  @override
  String complaintsOpenTab(int count) {
    return 'நிலுவை · $count';
  }

  @override
  String get complaintsPropertyManager => 'சொத்து மேலாளர்';

  @override
  String complaintsResolvedTab(int count) {
    return 'தீர்ந்தவை · $count';
  }

  @override
  String get complaintsSendFailed => 'அனுப்ப முடியவில்லை — மீண்டும் முயலவும்';

  @override
  String get complaintsStatusInProgress => 'நடைபெறுகிறது';

  @override
  String get complaintsStatusOpen => 'நிலுவையில்';

  @override
  String get complaintsStatusResolved => 'தீர்க்கப்பட்டது';

  @override
  String get complaintsSubmit => 'சமர்ப்பி';

  @override
  String get complaintsSubmitFailed =>
      'சமர்ப்பிக்க முடியவில்லை — மீண்டும் முயலவும்';

  @override
  String get complaintsSubmitting => 'அனுப்புகிறது…';

  @override
  String get complaintsTitle => 'புகார்கள்';

  @override
  String get complaintsUpdatesLoadFailed =>
      'புதுப்பிப்புகளை ஏற்ற முடியவில்லை — மீண்டும் முயலவும்';

  @override
  String get complaintsYou => 'நீங்கள்';

  @override
  String get contactsCall => 'அழை';

  @override
  String get contactsEmpty => 'இதுவரை தொடர்புகள் இல்லை';

  @override
  String get contactsLoadFailed =>
      'உங்கள் சொத்தின் தொடர்புகளை ஏற்ற முடியவில்லை — மீண்டும் முயலுங்கள்';

  @override
  String contactsNoEmailApp(String email) {
    return 'மின்னஞ்சல் செயலி இல்லை — $email முகவரிக்கு நேரடியாக எழுதுங்கள்';
  }

  @override
  String contactsNoPhoneApp(String phone) {
    return 'தொலைபேசி செயலி இல்லை — $phone எண்ணை நேரடியாக அழையுங்கள்';
  }

  @override
  String get contactsRoleManager => 'சொத்து மேலாளர்';

  @override
  String get contactsRoleOwner => 'உரிமையாளர்';

  @override
  String get contactsTitle => 'தொடர்புகள்';

  @override
  String get documentsDelete => 'நீக்கு…';

  @override
  String get documentsDownload => 'பதிவிறக்கு';

  @override
  String get documentsEmpty =>
      'இதுவரை ஆவணங்கள் இல்லை — அடையாளச் சான்று அல்லது வேறு ஆவணத்தைச் சேர்க்க \"ஆவணத்தைப் பதிவேற்று\" என்பதைத் தட்டுங்கள்.';

  @override
  String get documentsLoadFailed =>
      'உங்கள் ஆவணங்களை ஏற்ற முடியவில்லை — மீண்டும் முயலுங்கள்';

  @override
  String get documentsOpenFailed => 'திறக்க முடியவில்லை — மீண்டும் முயலுங்கள்';

  @override
  String get documentsRejected => 'நிராகரிக்கப்பட்டது';

  @override
  String documentsRejectedWithNote(String note) {
    return 'நிராகரிக்கப்பட்டது — $note';
  }

  @override
  String get documentsRemove => 'நீக்கு';

  @override
  String documentsRemoveBody(String name) {
    return '\"$name\" நிரந்தரமாக நீக்கப்படும். இதைத் திரும்பப் பெற முடியாது.';
  }

  @override
  String get documentsRemoveTitle => 'ஆவணத்தை நீக்கவா?';

  @override
  String get documentsShare => 'பகிர்';

  @override
  String get documentsShareFailed => 'பகிர முடியவில்லை — மீண்டும் முயலுங்கள்';

  @override
  String get documentsTitle => 'ஆவணங்கள்';

  @override
  String get documentsUpload => 'ஆவணத்தைப் பதிவேற்று';

  @override
  String get documentsUploadFailed =>
      'பதிவேற்ற முடியவில்லை — மீண்டும் முயலுங்கள்';

  @override
  String get documentsUploading => 'பதிவேற்றுகிறது…';

  @override
  String get documentsVisibility =>
      'நீங்கள் பதிவேற்றும் ஆவணங்களை உங்கள் சொத்து மேலாளர் பார்க்க முடியும்.';

  @override
  String get foodAwayDays => 'நீங்கள் வெளியில் இருக்கும் நாட்கள்';

  @override
  String get foodFirstDayAway => 'வெளியில் முதல் நாள்';

  @override
  String get foodLastDayAway => 'வெளியில் கடைசி நாள்';

  @override
  String foodCancelItemTitle(String item) {
    return '$item ரத்துசெய்யவா?';
  }

  @override
  String get foodCancelOrder => 'ஆர்டரை ரத்துசெய்';

  @override
  String get foodCancelPause => 'நிறுத்தத்தை ரத்துசெய்';

  @override
  String get foodCannotLeave => 'இந்தத் திட்டத்திலிருந்து விலக முடியாது.';

  @override
  String foodChangeUntil(String when) {
    return '$when வரை மாற்றலாம்';
  }

  @override
  String get foodChooseItem => 'பொருள் தேர்வுசெய்';

  @override
  String get foodClosedForChanges => 'இனி மாற்ற முடியாது';

  @override
  String get foodCodeHint => 'உணவு பெறும் இடத்தில் இதைக் காட்டவும்.';

  @override
  String foodCutoffWhen(String time, String day) {
    return '$day $time';
  }

  @override
  String foodDayRange(String start, String end) {
    return '$start முதல் $end வரை';
  }

  @override
  String get foodEatAfterAll => 'சாப்பிடுவேன்';

  @override
  String get foodEndPause => 'நிறுத்தத்தை முடி';

  @override
  String foodEndsOn(String date) {
    return '$date அன்று முடியும்';
  }

  @override
  String get foodEveryoneOnPlan =>
      'இங்குள்ள அனைவரும் இந்தத் திட்டத்தில் உள்ளனர்.';

  @override
  String foodExtraWith(String meal, String day) {
    return '$day $meal: கூடுதல் உணவு';
  }

  @override
  String foodGoesOnInvoice(String when) {
    return 'உங்கள் அடுத்த பில்லில் சேரும். $when வரை ரத்துசெய்யலாம்.';
  }

  @override
  String get foodJoinAgain => 'மீண்டும் சேருங்கள்';

  @override
  String foodJoinBody(String price, String date) {
    return 'மாதம் $price, வாடகையுடன் பில் செய்யப்படும். $date அன்று தொடங்கும், அன்றிலிருந்துள்ள நாட்களுக்கு மட்டுமே கட்டணம்.';
  }

  @override
  String foodJoinNamed(String name) {
    return '$name திட்டத்தில் சேர்';
  }

  @override
  String get foodJoinPlan => 'திட்டத்தில் சேர்';

  @override
  String foodJoinTitle(String name) {
    return '$name திட்டத்தில் சேரவா?';
  }

  @override
  String get foodLeaveBody =>
      'ஏற்கனவே சமைக்கப்படும் உணவு வழங்கப்படும். நீங்கள் பணம் செலுத்தி, சாப்பிடாத நாட்களின் தொகை அடுத்த பில்லில் குறையும்.';

  @override
  String get foodLeavePlan => 'திட்டத்திலிருந்து விலகு';

  @override
  String get foodLeaveThePlan => 'திட்டத்திலிருந்து விலகு';

  @override
  String foodLeaveTitle(String name) {
    return '$name திட்டத்திலிருந்து விலகவா?';
  }

  @override
  String get foodLeft => 'நீங்கள் திட்டத்திலிருந்து விலகிவிட்டீர்கள்';

  @override
  String foodLeftCount(int count) {
    return '$count மீதம்';
  }

  @override
  String foodListAnd(String rest, String last) {
    return '$rest மற்றும் $last';
  }

  @override
  String foodMealBackOn(String meal, String day) {
    return '$day $meal மீண்டும் சேர்க்கப்பட்டது';
  }

  @override
  String get foodMealPlans => 'உணவுத் திட்டங்கள்';

  @override
  String foodMealSkipped(String meal, String day) {
    return '$day $meal தவிர்க்கப்பட்டது';
  }

  @override
  String foodMealSkippedCredit(String meal, String day, String amount) {
    return '$day $meal தவிர்க்கப்பட்டது. அடுத்த பில்லில் $amount குறையும்';
  }

  @override
  String foodMealsEveryDay(String meals) {
    return '$meals, தினமும்';
  }

  @override
  String foodMealsPaused(String days) {
    return '$days உணவு நிறுத்தப்பட்டது';
  }

  @override
  String get foodMenuNotSet => 'மெனு இன்னும் அமைக்கப்படவில்லை';

  @override
  String get foodNoMealsHere => 'இங்கு இன்னும் உணவு வழங்கப்படவில்லை.';

  @override
  String get foodNonVegetarian => 'அசைவம்';

  @override
  String get foodOneLess => 'ஒன்று குறை';

  @override
  String get foodOneMore => 'ஒன்று கூட்டு';

  @override
  String get foodOrderCancelled => 'ஆர்டர் ரத்து செய்யப்பட்டது';

  @override
  String get foodOrderExtra => 'கூடுதல் ஆர்டர் செய்';

  @override
  String get foodOrderFailed =>
      'ஆர்டர் செய்ய முடியவில்லை. இணைப்பைச் சரிபார்த்து மீண்டும் முயலவும்';

  @override
  String foodOrderFor(String price) {
    return '$price-க்கு ஆர்டர் செய்';
  }

  @override
  String get foodOrdered => 'ஆர்டர் செய்யப்பட்டது';

  @override
  String get foodOrdering => 'ஆர்டராகிறது…';

  @override
  String get foodPause => 'நிறுத்து';

  @override
  String get foodPauseEnded => 'இடைநிறுத்தம் முடிந்தது';

  @override
  String get foodPauseSomeDays => 'சில நாட்களுக்கு நிறுத்து';

  @override
  String foodPausedRange(String days) {
    return '$days நிறுத்தம்';
  }

  @override
  String foodPricePerMonth(String price) {
    return 'மாதம் $price';
  }

  @override
  String get foodRemindMe => 'உணவுக்கான நேரம் முடியும் முன் நினைவூட்டு';

  @override
  String get foodRemindersOff => 'நினைவூட்டல்கள் அணைக்கப்பட்டன';

  @override
  String get foodRemindersOn => 'நினைவூட்டல்கள் இயக்கப்பட்டன';

  @override
  String get foodSkipAllowed => 'நீங்கள் உணவைத் தவிர்க்கலாம்.';

  @override
  String foodSkipAllowedLimited(int count) {
    return 'நீங்கள் உணவைத் தவிர்க்கலாம், மாதத்திற்கு அதிகபட்சம் $count முறை.';
  }

  @override
  String foodSkipCredit(String amount) {
    return 'ஒரு உணவைத் தவிர்த்தால் $amount திரும்பக் கிடைக்கும்.';
  }

  @override
  String foodSkipCreditLimited(String amount, int count) {
    return 'ஒரு உணவைத் தவிர்த்தால் $amount திரும்பக் கிடைக்கும், மாதத்திற்கு அதிகபட்சம் $count முறை.';
  }

  @override
  String get foodSkipThisMeal => 'இந்த உணவைத் தவிர்';

  @override
  String foodSkippedThisPeriod(int used) {
    return 'இந்த பில்லிங் காலத்தில் $used தவிர்க்கப்பட்டது';
  }

  @override
  String foodSkipsUsed(int used, int max) {
    return 'இந்த பில்லிங் காலத்தில் $max தவிர்ப்புகளில் $used பயன்படுத்தப்பட்டது';
  }

  @override
  String get foodSoldOut => 'தீர்ந்துவிட்டது';

  @override
  String get foodStandingCollected => 'பெறப்பட்டது';

  @override
  String get foodStandingOnPlan => 'உங்கள் திட்டத்தில் உள்ளது';

  @override
  String get foodStandingPaused => 'நிறுத்தப்பட்டது';

  @override
  String get foodStandingSkipped => 'தவிர்க்கப்பட்டது';

  @override
  String foodStartsOn(String date) {
    return '$date அன்று தொடங்கும்';
  }

  @override
  String get foodStayOnIt => 'திட்டத்தில் தொடர்';

  @override
  String get foodTitle => 'உணவு';

  @override
  String get foodVegetarian => 'சைவம்';

  @override
  String foodWouldStartOn(String date) {
    return '$date அன்று தொடங்கும்';
  }

  @override
  String foodYouAreOn(String name) {
    return 'நீங்கள் $name திட்டத்தில் உள்ளீர்கள்';
  }

  @override
  String get guestsAdd => 'சேர்';

  @override
  String get guestsAddAGuest => 'விருந்தினரைச் சேர்';

  @override
  String get guestsAddFailed => 'சேர்க்க முடியவில்லை — மீண்டும் முயலவும்';

  @override
  String get guestsAddTitle => 'விருந்தினரைச் சேர்';

  @override
  String get guestsAdding => 'சேர்க்கிறது…';

  @override
  String get guestsDelete => 'நீக்கு';

  @override
  String get guestsDenied => 'நுழைவு மறுக்கப்பட்டது';

  @override
  String get guestsDeparted => 'வெளியேறினார்';

  @override
  String guestsDepartedAt(String time) {
    return 'வெளியேறினார்: $time';
  }

  @override
  String get guestsEmptyMessage =>
      'உங்கள் பார்வையாளரை இங்கே சேருங்கள்; அவர் வருவது வரவேற்பறைக்குத் தெரியும். இந்தப் பட்டியலை நீங்களும் உங்கள் சொத்து மேலாளரும் மட்டுமே பார்க்க முடியும்.';

  @override
  String get guestsEmptyTitle => 'யாராவது வரப்போகிறார்களா?';

  @override
  String get guestsEnterName => 'பெயரை உள்ளிடவும்';

  @override
  String get guestsInside => 'உள்ளே';

  @override
  String guestsInsideSince(String time) {
    return '$time முதல் உள்ளே';
  }

  @override
  String get guestsLoadFailed =>
      'உங்கள் விருந்தினர்களை ஏற்ற முடியவில்லை — மீண்டும் முயலவும்';

  @override
  String get guestsName => 'பெயர்';

  @override
  String get guestsNotArrived => 'இன்னும் வரவில்லை';

  @override
  String get guestsNotesOptional => 'குறிப்புகள் (விருப்பத்தேர்வு)';

  @override
  String get guestsPhoneOptional => 'தொலைபேசி (விருப்பத்தேர்வு)';

  @override
  String get guestsPickDate => 'வருகைத் தேதியைத் தேர்ந்தெடுக்கவும்';

  @override
  String get guestsRemove => 'நீக்கு';

  @override
  String guestsRemoveBody(String name) {
    return '\"$name\" உங்கள் விருந்தினர் பட்டியலிலிருந்து நீக்கப்படுவார். இதை மீட்டெடுக்க முடியாது.';
  }

  @override
  String get guestsRemoveFailed => 'நீக்க முடியவில்லை — மீண்டும் முயலவும்';

  @override
  String get guestsRemoveTitle => 'விருந்தினரை நீக்கவா?';

  @override
  String get guestsTitle => 'விருந்தினர்கள்';

  @override
  String get guestsTryAgain => 'மீண்டும் முயல்';

  @override
  String guestsVisitDate(String date) {
    return 'வருகைத் தேதி: $date';
  }

  @override
  String get homeAccount => 'கணக்கு';

  @override
  String homeAcrossBills(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பில்களில்',
      one: '$count பில்லில்',
    );
    return '$_temp0';
  }

  @override
  String get homeAllPaidUp => 'அனைத்தும் செலுத்தப்பட்டது';

  @override
  String get homeAlmostThere => 'கிட்டத்தட்ட முடிந்தது';

  @override
  String homeAlmostThereBody(String who) {
    return 'உங்கள் கணக்கு தயார். $who உங்கள் அறையில் சேர்க்குமாறு சொத்து மேலாளரிடம் கேளுங்கள் — அவர் சேர்த்தவுடன் இங்குள்ள அனைத்தும் தானாகத் திறக்கும். எந்தக் குறியீடும் உள்ளிடத் தேவையில்லை.';
  }

  @override
  String get homeAlmostThereYou => 'நீங்கள் பதிவுசெய்த மின்னஞ்சல் மூலம் உங்களை';

  @override
  String get homeAmenities => 'வசதிகள்';

  @override
  String homeBed(String name) {
    return 'படுக்கை $name';
  }

  @override
  String get homeBillsAndReceipts => 'பில்கள் மற்றும் ரசீதுகள்';

  @override
  String get homeCheckAgain => 'மீண்டும் சரிபார்க்கவும்';

  @override
  String get homeCheckingRent => 'உங்கள் வாடகையைச் சரிபார்க்கிறது…';

  @override
  String get homeComingUp => 'அடுத்து வருபவை';

  @override
  String get homeConnected =>
      'நீங்கள் உங்கள் சொத்துடன் இணைக்கப்பட்டுவிட்டீர்கள்!';

  @override
  String get homeConnectionCheckFailed =>
      'இணைப்பைச் சரிபார்க்க முடியவில்லை — மீண்டும் முயலவும்';

  @override
  String get homeContacts => 'தொடர்புகள்';

  @override
  String get homeCopyEmail => 'என் மின்னஞ்சல் முகவரியை நகலெடு';

  @override
  String get homeDocuments => 'ஆவணங்கள்';

  @override
  String homeDropOffToday(String name) {
    return '$name: இன்று ஒப்படைக்கவும்';
  }

  @override
  String homeDueBy(String date) {
    return 'செலுத்த வேண்டிய நாள்: $date';
  }

  @override
  String get homeDueNow => 'இப்போதே செலுத்த வேண்டும்';

  @override
  String get homeDueToday => 'இன்று செலுத்த வேண்டும்';

  @override
  String get homeEmailCopied => 'மின்னஞ்சல் முகவரி நகலெடுக்கப்பட்டது';

  @override
  String homeFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count கோப்புகள்',
      one: '$count கோப்பு',
    );
    return '$_temp0';
  }

  @override
  String get homeFood => 'உணவு';

  @override
  String get homeGreeting => 'வணக்கம் 🙏';

  @override
  String get homeGuests => 'விருந்தினர்கள்';

  @override
  String homeInUseUntil(String time) {
    return '$time வரை பயன்பாட்டில்';
  }

  @override
  String homeLastChecked(String when) {
    return 'கடைசியாகச் சரிபார்த்தது: $when. புதுப்பிக்க முடியவில்லை.';
  }

  @override
  String homeLaundryReady(String name) {
    return '$name தயார்';
  }

  @override
  String get homeLease => 'ஒப்பந்தம்';

  @override
  String get homeLeaseAwaitingSignature =>
      'உங்கள் ஒப்பந்தம் உங்கள் கையெழுத்துக்காகக் காத்திருக்கிறது';

  @override
  String get homeLeaseDraft => 'வரைவு';

  @override
  String homeLeaseEndsInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'உங்கள் ஒப்பந்தம் $days நாட்களில் முடிவடையும்',
      one: 'உங்கள் ஒப்பந்தம் $days நாளில் முடிவடையும்',
    );
    return '$_temp0';
  }

  @override
  String get homeLeaseEndsToday => 'உங்கள் ஒப்பந்தம் இன்று முடிவடைகிறது';

  @override
  String get homeLeaseSigned => 'கையெழுத்தானது';

  @override
  String homeLeaseStatusEnds(String status, String date) {
    return '$status, முடிவுத் தேதி $date';
  }

  @override
  String get homeLeaseTerminated => 'முடித்துவைக்கப்பட்டது';

  @override
  String get homeMenuAndPlans => 'மெனு மற்றும் உணவுத் திட்டங்கள்';

  @override
  String get homeNoFiles => 'இன்னும் கோப்புகள் இல்லை';

  @override
  String get homeNoOpenRequests => 'நிலுவைப் புகார்கள் இல்லை';

  @override
  String get homeNotConnectedYet =>
      'இன்னும் இணைக்கப்படவில்லை — மேலாளர் உங்களைச் சேர்த்த பிறகு மீண்டும் பாருங்கள்.';

  @override
  String get homeNow => 'இப்போது';

  @override
  String homeOpenRequests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count நிலுவைப் புகார்கள்',
      one: '$count நிலுவைப் புகார்',
    );
    return '$_temp0';
  }

  @override
  String homeOverdueSince(String date) {
    return '$date முதல் தாமதமானது';
  }

  @override
  String homePayAmount(String amount) {
    return '$amount செலுத்துங்கள்';
  }

  @override
  String get homePayments => 'பேமென்ட்கள்';

  @override
  String homeReadyToCollect(String name) {
    return '$name: பெற்றுக்கொள்ளத் தயார்';
  }

  @override
  String homeReadyToStart(String unit) {
    return '$unit, தொடங்கத் தயார்';
  }

  @override
  String get homeRentLoadFailed => 'உங்கள் வாடகை விவரத்தை ஏற்ற முடியவில்லை.';

  @override
  String homeRoom(String name) {
    return 'அறை $name';
  }

  @override
  String homeServingUntil(String time) {
    return '$time வரை பரிமாறப்படும்';
  }

  @override
  String get homeTryAgain => 'மீண்டும் முயலவும்';

  @override
  String get homeUnlocksWhenConnected => 'இணைக்கப்பட்டதும் இவை திறக்கும்';

  @override
  String get homeUpdating => 'புதுப்பிக்கிறது…';

  @override
  String get homeYourAccount => 'உங்கள் கணக்கு';

  @override
  String get homeYourStay => 'உங்கள் தங்குமிடம்';

  @override
  String get kycAadhaarInvalid => 'உங்கள் 12 இலக்க Aadhaar எண்ணை உள்ளிடவும்';

  @override
  String get kycAadhaarNumber => 'Aadhaar எண்';

  @override
  String get kycDifferentNumber => 'வேறு Aadhaar எண்ணைப் பயன்படுத்தவும்';

  @override
  String get kycEnterOtp => 'OTP-ஐ உள்ளிடவும்';

  @override
  String get kycIntro =>
      'உங்கள் அடையாளத்தைச் சரிபார்க்க ஒரு OTP அனுப்புவோம். உங்கள் முழு Aadhaar எண் ஒருபோதும் சேமிக்கப்படாது — கடைசி 4 இலக்கங்கள் மட்டுமே.';

  @override
  String get kycOtpIntro =>
      'உங்கள் Aadhaar-ஐச் சரிபார்க்க அனுப்பிய 6 இலக்கக் குறியீட்டை உள்ளிடவும்.';

  @override
  String get kycSendFailed =>
      'OTP அனுப்ப முடியவில்லை — இணைப்பைச் சரிபார்த்து மீண்டும் முயலவும்';

  @override
  String get kycSendOtp => 'OTP அனுப்பு';

  @override
  String get kycSending => 'அனுப்புகிறது…';

  @override
  String get kycTitle => 'அடையாளச் சரிபார்ப்பு';

  @override
  String get kycUnavailable =>
      'உங்கள் சொத்தில் செயலி வழி Aadhaar சரிபார்ப்பு வசதி இல்லை.';

  @override
  String get kycVerify => 'சரிபார்';

  @override
  String get kycVerifyFailed =>
      'சரிபார்க்க முடியவில்லை — இணைப்பைச் சரிபார்த்து மீண்டும் முயலவும்';

  @override
  String get kycVerifyWithAadhaar => 'Aadhaar மூலம் சரிபார்க்கவும்';

  @override
  String get kycVerifying => 'சரிபார்க்கிறது…';

  @override
  String get languageLabel => 'செயலி மொழி';

  @override
  String get leaseAgreeConsent =>
      'இந்த வாடகை ஒப்பந்தத்தின் விதிமுறைகளைப் படித்தேன், அவற்றை ஏற்கிறேன்.';

  @override
  String get leaseAgreementTitle => 'வாடகை ஒப்பந்தம்';

  @override
  String leaseDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count நாட்கள் மீதம்',
      one: '$count நாள் மீதம்',
    );
    return '$_temp0';
  }

  @override
  String get leaseDeposit => 'வைப்புத்தொகை';

  @override
  String get leaseEnded => 'ஒப்பந்தம் முடிந்தது';

  @override
  String get leaseFullName => 'முழு சட்டப்பூர்வப் பெயர்';

  @override
  String get leaseFullNameHint => 'அடையாள அட்டையில் உள்ளபடி';

  @override
  String get leaseLoadFailed => 'உங்கள் வாடகை விவரங்களை ஏற்ற முடியவில்லை';

  @override
  String get leaseLoadFailedRetry =>
      'உங்கள் வாடகை விவரங்களை ஏற்ற முடியவில்லை — மீண்டும் முயலவும்';

  @override
  String get leaseMonthlyRent => 'மாத வாடகை';

  @override
  String leaseMonthsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count மாதங்கள் மீதம்',
      one: '$count மாதம் மீதம்',
    );
    return '$_temp0';
  }

  @override
  String get leaseMovedIn => 'குடிவந்தது';

  @override
  String get leaseNoAgreement => 'இன்னும் ஒப்பந்தம் எதுவும் பதிவில் இல்லை';

  @override
  String get leaseNoBed => 'இன்னும் படுக்கை ஒதுக்கப்படவில்லை';

  @override
  String get leaseNoBilling => 'பில்லிங் இன்னும் அமைக்கப்படவில்லை';

  @override
  String get leaseNotCheckedIn => 'இன்னும் செக்-இன் ஆகவில்லை';

  @override
  String get leaseOpenAgreementFailed =>
      'ஒப்பந்தத்தைத் திறக்க முடியவில்லை — மீண்டும் முயலவும்';

  @override
  String get leaseOpening => 'திறக்கிறது…';

  @override
  String get leasePerDay => '/ நாள்';

  @override
  String get leasePerMonth => '/ மாதம்';

  @override
  String get leasePerWeek => '/ வாரம்';

  @override
  String get leaseReadAgreement => 'ஒப்பந்தத்தைப் படிக்கவும்';

  @override
  String get leaseRent => 'வாடகை';

  @override
  String get leaseReviewSign => 'படித்துக் கையெழுத்திடு';

  @override
  String get leaseRoomAndBed => 'அறை, படுக்கை';

  @override
  String leaseRoomBedValue(String room, String bed) {
    return 'அறை $room · படுக்கை $bed';
  }

  @override
  String get leaseSecurityDeposit => 'பாதுகாப்பு வைப்புத்தொகை';

  @override
  String get leaseSessionExpired =>
      'உங்கள் அமர்வு காலாவதியானது — மீண்டும் உள்நுழையவும்';

  @override
  String get leaseSignFailed =>
      'ஒப்பந்தத்தில் கையெழுத்திட முடியவில்லை — மீண்டும் முயலவும்';

  @override
  String get leaseSignSubmit => 'கையெழுத்திட்டுச் சமர்ப்பி';

  @override
  String get leaseSignatureNotice =>
      'மேலே உங்கள் பெயரைத் தட்டச்சு செய்து சமர்ப்பிப்பது, தகவல் தொழில்நுட்பச் சட்டம், 2000, பிரிவு 10A-இன் கீழ் சட்டப்படி கட்டுப்படுத்தும் மின்னணுக் கையெழுத்தாகும்.';

  @override
  String leaseSince(String date) {
    return '$date முதல்';
  }

  @override
  String get leaseStatusDraft => 'வரைவு';

  @override
  String get leaseStatusSigned => 'கையெழுத்தானது';

  @override
  String get leaseStatusTerminated => 'முடிவுக்கு வந்தது';

  @override
  String get leaseSubmitting => 'சமர்ப்பிக்கிறது…';

  @override
  String get leaseTerm => 'ஒப்பந்தக் காலம்';

  @override
  String leaseTermRange(String start, String end) {
    return '$start முதல் $end வரை';
  }

  @override
  String get leaseTermsAndConditions => 'விதிமுறைகளும் நிபந்தனைகளும்';

  @override
  String get leaseTitle => 'வாடகை ஒப்பந்தம்';

  @override
  String get leaseTryAgain => 'மீண்டும் முயல்';

  @override
  String get leaseYourRental => 'உங்கள் வாடகை';

  @override
  String get paymentsAllInvoices => 'அனைத்து பில்களும்';

  @override
  String get paymentsAmountDue => 'நிலுவைத் தொகை';

  @override
  String get paymentsCaughtUp => 'அனைத்தும் செலுத்திவிட்டீர்கள்.';

  @override
  String get paymentsDownloadPdf => 'PDF பதிவிறக்கு';

  @override
  String paymentsDueDate(String date) {
    return 'செலுத்த வேண்டிய தேதி: $date';
  }

  @override
  String paymentsDueDateStatus(String date, String status) {
    return 'செலுத்த வேண்டிய தேதி: $date · $status';
  }

  @override
  String get paymentsEntryDeposit => 'வைப்புத்தொகை';

  @override
  String get paymentsEntryPayment => 'பேமென்ட்';

  @override
  String paymentsEntryRent(String month) {
    return 'வாடகை · $month';
  }

  @override
  String get paymentsFailed => 'கட்டணம் செலுத்துதல் தோல்வி';

  @override
  String paymentsInCredit(String amount) {
    return 'உங்கள் கணக்கில் $amount வரவு உள்ளது.';
  }

  @override
  String get paymentsInvoice => 'பில்';

  @override
  String paymentsInvoiceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பில்கள்',
      one: '$count பில்',
    );
    return '$_temp0';
  }

  @override
  String get paymentsInvoices => 'பில்கள்';

  @override
  String get paymentsLoadError => 'ஏற்ற முடியவில்லை — மீண்டும் முயலவும்';

  @override
  String get paymentsLoadFailed =>
      'உங்கள் நிலுவைகளை ஏற்ற முடியவில்லை — மீண்டும் முயலவும்';

  @override
  String get paymentsMethodBankTransfer => 'வங்கிப் பரிமாற்றம்';

  @override
  String get paymentsMethodCash => 'ரொக்கம்';

  @override
  String get paymentsMethodOnline => 'ஆன்லைன்';

  @override
  String get paymentsNoActivity => 'சமீபத்திய செயல்பாடு எதுவும் இல்லை';

  @override
  String get paymentsNoInvoices => 'இதுவரை பில்கள் இல்லை';

  @override
  String get paymentsNotConfigured =>
      'கட்டணம் செலுத்தும் வசதி இன்னும் அமைக்கப்படவில்லை — பிறகு முயலவும்';

  @override
  String get paymentsNotYetBilled => 'பில் ஆகாதவை';

  @override
  String get paymentsNothingRightNow => 'இப்போது செலுத்த எதுவும் இல்லை';

  @override
  String get paymentsNothingToPay => 'செலுத்த எதுவும் இல்லை';

  @override
  String paymentsPaidOn(String date) {
    return 'செலுத்திய தேதி: $date';
  }

  @override
  String get paymentsPay => 'செலுத்து';

  @override
  String paymentsPayAmount(String amount) {
    return '$amount செலுத்து';
  }

  @override
  String get paymentsPdfGetFailed =>
      'PDF-ஐப் பெற முடியவில்லை — மீண்டும் முயலவும்';

  @override
  String get paymentsPdfOpenFailed => 'PDF-ஐத் திறக்க முடியவில்லை';

  @override
  String get paymentsRecent => 'சமீபத்தியவை';

  @override
  String get paymentsReconnect => 'மீண்டும் இணை';

  @override
  String get paymentsSeeDetails => 'விவரங்கள்';

  @override
  String paymentsSeeInvoices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பில்களைப் பார்',
      one: '$count பில்லைப் பார்',
    );
    return '$_temp0';
  }

  @override
  String get paymentsStartFailed =>
      'கட்டணம் செலுத்துதலைத் தொடங்க முடியவில்லை — மீண்டும் முயலவும்';

  @override
  String get paymentsStatusCancelled => 'ரத்து செய்யப்பட்டது';

  @override
  String get paymentsStatusPaid => 'செலுத்தப்பட்டது';

  @override
  String get paymentsStatusToPay => 'செலுத்த வேண்டியது';

  @override
  String get paymentsSubmitted =>
      'கட்டணம் அனுப்பப்பட்டது — உறுதிசெய்ய சிறிது நேரத்தில் கீழே இழுத்துப் புதுப்பிக்கவும்';

  @override
  String get paymentsTitle => 'கட்டணங்கள்';

  @override
  String get paymentsTotal => 'மொத்தம்';

  @override
  String get paymentsTransactionsFailed =>
      'சமீபத்திய பரிவர்த்தனைகளை ஏற்ற முடியவில்லை';

  @override
  String get paymentsTryAgain => 'மீண்டும் முயல்';

  @override
  String get paymentsUnbilledFailed =>
      'கடைசி பில்லுக்குப் பிறகான கட்டணங்களை ஏற்ற முடியவில்லை';

  @override
  String paymentsUnbilledTotal(String amount) {
    return 'மொத்தம் $amount. இது உங்கள் அடுத்த பில்லில் சேர்க்கப்படும்.';
  }

  @override
  String get profileAccountDetails => 'கணக்கு விவரங்கள்';

  @override
  String get profileAccountTitle => 'கணக்கு';

  @override
  String get profileActionNeeded => 'நடவடிக்கை தேவை';

  @override
  String get profileAdd => 'சேர்';

  @override
  String get profileAddContact => 'தொடர்பைச் சேர்';

  @override
  String get profileAdding => 'சேர்க்கிறது…';

  @override
  String get profileAppFeedback => 'செயலி பற்றிய கருத்து';

  @override
  String get profileButtonLoading => 'ஏற்றுகிறது…';

  @override
  String get profileChangePassword => 'கடவுச்சொல்லை மாற்று';

  @override
  String get profileContactSaveFailed =>
      'சேமிக்க முடியவில்லை — மீண்டும் முயலுங்கள்';

  @override
  String get profileContactsLoadFailed =>
      'அவசரகாலத் தொடர்புகளை ஏற்ற முடியவில்லை — மீண்டும் முயலுங்கள்';

  @override
  String get profileCurrentPassword => 'தற்போதைய கடவுச்சொல்';

  @override
  String get profileCurrentPasswordHint => 'உங்கள் தற்போதைய கடவுச்சொல்';

  @override
  String get profileCurrentPasswordWrong => 'தற்போதைய கடவுச்சொல் தவறு';

  @override
  String get profileDelete => 'நீக்கு';

  @override
  String get profileDetailsSaved => 'கணக்கு விவரங்கள் புதுப்பிக்கப்பட்டன';

  @override
  String get profileEditContact => 'தொடர்பைத் திருத்து';

  @override
  String get profileEmergencyContacts => 'அவசரகாலத் தொடர்புகள்';

  @override
  String get profileEnterCurrentPassword =>
      'தற்போதைய கடவுச்சொல்லை உள்ளிடுங்கள்';

  @override
  String get profileFeedbackIntro =>
      'எது நன்றாக வேலை செய்கிறது, எது செய்யவில்லை, செயலியில் இன்னும் என்ன வேண்டும் என்று சொல்லுங்கள்.';

  @override
  String profileFeedbackSentAs(String email) {
    return '$email முகவரிக்கு மின்னஞ்சலாக அனுப்பப்படும்';
  }

  @override
  String get profileIdentityVerification => 'அடையாளச் சரிபார்ப்பு';

  @override
  String get profileLanguageEnglish => 'ஆங்கிலம்';

  @override
  String get profileLanguageHindi => 'இந்தி';

  @override
  String get profileLanguageMalayalam => 'மலையாளம்';

  @override
  String profileLanguageRow(String language) {
    return 'விருப்ப மொழி: $language';
  }

  @override
  String get profileLanguageTamil => 'தமிழ்';

  @override
  String get profileLanguageTelugu => 'தெலுங்கு';

  @override
  String get profileLanguageUpdateFailed =>
      'மொழியைப் புதுப்பிக்க முடியவில்லை — மீண்டும் முயலுங்கள்';

  @override
  String profileLegalUpdated(String date) {
    return 'கடைசியாகப் புதுப்பித்தது: $date';
  }

  @override
  String get profileLoadFailed => 'உங்கள் சுயவிவரத்தை ஏற்ற முடியவில்லை';

  @override
  String get profileLoadFailedRetry =>
      'உங்கள் சுயவிவரத்தை ஏற்ற முடியவில்லை — மீண்டும் முயலுங்கள்';

  @override
  String get profileMessagesBody =>
      'கட்டணத் தகவல் போன்ற, உங்கள் வாடகை மற்றும் தங்குதல் பற்றிய செய்திகள் நீங்கள் பதிவு செய்த தொலைபேசி எண்ணுக்கு அனுப்பப்படலாம் — இதை இப்போதைக்குச் செயலியில் முடக்க முடியாது.';

  @override
  String get profileMessagesTitle => 'WhatsApp & SMS செய்திகள்';

  @override
  String get profileName => 'பெயர்';

  @override
  String get profileNamePhoneRequired => 'பெயரும் தொலைபேசி எண்ணும் தேவை';

  @override
  String get profileNoEmail => 'மின்னஞ்சல் பதிவில் இல்லை';

  @override
  String get profileNoEmergencyContacts =>
      'இதுவரை அவசரகாலத் தொடர்புகள் இல்லை — சேர்க்க \"தொடர்பைச் சேர்\" என்பதைத் தட்டுங்கள்.';

  @override
  String get profileNoProperty => 'சொத்து விவரம் இல்லை';

  @override
  String get profileNotVerified => 'சரிபார்க்கவில்லை';

  @override
  String get profileNotifications => 'அறிவிப்புகள்';

  @override
  String get profileNotificationsIntro =>
      'ஒவ்வொரு அறிவிப்பையும் தனித்தனியாகக் கட்டுப்படுத்தும் வசதி இன்னும் இல்லை — தற்போது இயக்கத்தில் உள்ளவை இவை.';

  @override
  String get profileOpeningEmail => 'உங்கள் மின்னஞ்சல் செயலி திறக்கிறது…';

  @override
  String get profileOptional => 'விருப்பத்தேர்வு';

  @override
  String get profileOtpExpired => 'OTP காலாவதியானது — மீண்டும் முயலுங்கள்';

  @override
  String get profilePasswordMinHint => 'குறைந்தது 8 எழுத்துகள்';

  @override
  String get profilePasswordTooShort =>
      'குறைந்தது 8 எழுத்துகள் இருக்க வேண்டும்';

  @override
  String get profilePasswordUpdated => 'கடவுச்சொல் புதுப்பிக்கப்பட்டது';

  @override
  String get profilePending => 'நிலுவையில்';

  @override
  String get profilePermanentAddress => 'நிரந்தர முகவரி';

  @override
  String get profilePhone => 'தொலைபேசி';

  @override
  String get profilePreferredLanguage => 'விருப்ப மொழி';

  @override
  String get profilePrimary => 'முதன்மை';

  @override
  String get profilePrivacyPolicy => 'தனியுரிமைக் கொள்கை';

  @override
  String get profileProperty => 'சொத்து';

  @override
  String get profilePushBody =>
      'நிறுவும்போது நீங்கள் அனுமதி அளித்திருந்தால், சொத்து மேலாளரிடமிருந்தோ செயலியிடமிருந்தோ புதிய தகவல் இருக்கும்போது இந்தச் சாதனத்துக்கு அனுப்பப்படும்.';

  @override
  String get profilePushTitle => 'புஷ் அறிவிப்புகள்';

  @override
  String get profileRelationship => 'உறவுமுறை (விருப்பத்தேர்வு)';

  @override
  String get profileRelationshipHint =>
      'எ.கா. பெற்றோர், வாழ்க்கைத் துணை, உடன்பிறப்பு';

  @override
  String get profileRemoveFailed => 'நீக்க முடியவில்லை — மீண்டும் முயலுங்கள்';

  @override
  String get profileSaveFailed =>
      'சேமிக்க முடியவில்லை — இணைப்பைச் சரிபார்த்து மீண்டும் முயலுங்கள்';

  @override
  String get profileSaving => 'சேமிக்கிறது…';

  @override
  String get profileSectionLegal => 'சட்டம் சார்ந்தவை';

  @override
  String get profileSectionPreferences => 'விருப்பங்கள்';

  @override
  String get profileSectionProfile => 'சுயவிவரம்';

  @override
  String get profileSend => 'அனுப்பு';

  @override
  String get profileSetPrimary => 'முதன்மையாக்கு';

  @override
  String get profileSignOut => 'வெளியேறு';

  @override
  String get profileSignOutBody =>
      'செயலியைப் பயன்படுத்த மீண்டும் உள்நுழைய வேண்டும்.';

  @override
  String get profileSignOutRow => 'வெளியேறு';

  @override
  String get profileSignOutTitle => 'வெளியேறவா?';

  @override
  String get profileTerms => 'விதிமுறைகளும் நிபந்தனைகளும்';

  @override
  String get profileTryAgain => 'மீண்டும் முயல்';

  @override
  String get profileUnconnected =>
      'சொத்து மேலாளர் உங்களைச் சேர்த்தவுடன் கணக்கு விவரங்கள், அவசரகாலத் தொடர்புகள், உங்கள் சொத்து ஆகியவை இங்கே தோன்றும்.';

  @override
  String get profileUpdateFailed =>
      'புதுப்பிக்க முடியவில்லை — மீண்டும் முயலுங்கள்';

  @override
  String get profileUpdatePassword => 'கடவுச்சொல்லைப் புதுப்பி';

  @override
  String get profileUpdating => 'புதுப்பிக்கிறது…';

  @override
  String get profileVerificationFailed =>
      'சரிபார்ப்பு தோல்வி — மீண்டும் முயலுங்கள்';

  @override
  String get profileVerificationInProgress => 'சரிபார்ப்பு நடைபெறுகிறது';

  @override
  String get profileVerified => 'சரிபார்க்கப்பட்டது';

  @override
  String get profileVerifyNow => 'இப்போது சரிபார்';

  @override
  String profileVersion(String version, String build) {
    return 'பதிப்பு $version ($build)';
  }

  @override
  String get profileWriteMessage => 'அனுப்பும் முன் ஒரு செய்தியை எழுதுங்கள்';

  @override
  String get profileYourFeedback => 'உங்கள் கருத்து';

  @override
  String get renewalAlreadyPending =>
      'புதுப்பித்தல் கோரிக்கை ஒன்று ஏற்கனவே நிலுவையில் உள்ளது';

  @override
  String get renewalDateChange => 'மாற்று';

  @override
  String get renewalDateOptional => 'விருப்பம்';

  @override
  String get renewalHistory => 'கோரிக்கை வரலாறு';

  @override
  String get renewalIntro =>
      'புதுப்பிக்க உங்கள் மேலாளரிடம் கேளுங்கள், அவர் புதிய ஒப்பந்தத்தைத் தயாரிப்பார்.';

  @override
  String renewalIntroEnds(String month) {
    return '$month மாதத்தில் உங்கள் தங்கும் காலம் முடிகிறது. புதுப்பிக்க உங்கள் மேலாளரிடம் கேளுங்கள், அவர் புதிய ஒப்பந்தத்தைத் தயாரிப்பார்.';
  }

  @override
  String get renewalNone => 'இதுவரை புதுப்பித்தல் கோரிக்கைகள் இல்லை';

  @override
  String get renewalPendingNotice =>
      'புதுப்பித்தல் கோரிக்கை நிலுவையில் உள்ளது — உங்கள் சொத்து மேலாளருக்குத் தெரிவிக்கப்பட்டது.';

  @override
  String get renewalPreferredDate => 'விரும்பும் முடிவுத் தேதி';

  @override
  String get renewalReconnectToRequest =>
      'புதுப்பிக்கக் கோர மீண்டும் இணைக்கவும்';

  @override
  String get renewalRequest => 'புதுப்பிக்கக் கோரு';

  @override
  String get renewalRequested =>
      'புதுப்பிக்கக் கோரப்பட்டது — உங்கள் சொத்து மேலாளருக்குத் தெரிவிக்கப்பட்டது';

  @override
  String renewalRequestedEndDate(String date) {
    return 'கோரிய முடிவுத் தேதி: $date';
  }

  @override
  String renewalRequestedOn(String date) {
    return 'கோரிய தேதி: $date';
  }

  @override
  String get renewalSendFailed =>
      'கோரிக்கையை அனுப்ப முடியவில்லை — மீண்டும் முயலவும்';

  @override
  String get renewalSending => 'அனுப்புகிறது…';

  @override
  String get renewalStatusAcknowledged => 'பார்க்கப்பட்டது';

  @override
  String get renewalStatusPending => 'நிலுவையில்';

  @override
  String get renewalTitle => 'புதுப்பித்தல்';

  @override
  String get staleEarlier =>
      'முன்பு சேமித்த தகவல் காட்டப்படுகிறது — உங்கள் இணைப்பைச் சரிபார்க்கவும்';

  @override
  String staleSince(String when) {
    return '$when அன்று சேமித்த தகவல் காட்டப்படுகிறது — உங்கள் இணைப்பைச் சரிபார்க்கவும்';
  }

  @override
  String get vehiclesAdd => 'சேர்';

  @override
  String get vehiclesAddFailed => 'சேர்க்க முடியவில்லை — மீண்டும் முயலவும்';

  @override
  String get vehiclesAddRow => 'வாகனத்தைச் சேர்';

  @override
  String get vehiclesAddTitle => 'வாகனத்தைச் சேர்';

  @override
  String get vehiclesAdding => 'சேர்க்கிறது…';

  @override
  String get vehiclesColorOptional => 'நிறம் (விருப்பத்தேர்வு)';

  @override
  String get vehiclesEmpty =>
      'இன்னும் வாகனங்கள் இல்லை — சேர்க்க கீழே உள்ள \"வாகனத்தைச் சேர்\" என்பதைத் தட்டவும்.';

  @override
  String get vehiclesEnterPlate => 'வாகனப் பதிவு எண்ணை உள்ளிடவும்';

  @override
  String get vehiclesLoadFailed =>
      'உங்கள் வாகனங்களை ஏற்ற முடியவில்லை — மீண்டும் முயலவும்';

  @override
  String get vehiclesMenuDelete => 'நீக்கு…';

  @override
  String get vehiclesMenuStop => 'நிறுத்தத்தை முடி…';

  @override
  String get vehiclesMenuWithdraw => 'கோரிக்கையைத் திரும்பப் பெறு…';

  @override
  String get vehiclesNoSpace => 'காலியான நிறுத்த இடம் இல்லை';

  @override
  String get vehiclesParking => 'வாகன நிறுத்தம்';

  @override
  String vehiclesParkingDeclined(String reason) {
    return 'வாகன நிறுத்தம் நிராகரிக்கப்பட்டது: $reason';
  }

  @override
  String vehiclesParkingFrom(String date) {
    return '$date முதல் வாகன நிறுத்தம்';
  }

  @override
  String get vehiclesParkingLoadFailed =>
      'வாகன நிறுத்த விவரத்தை ஏற்ற முடியவில்லை. மீண்டும் முயல கீழே இழுக்கவும்.';

  @override
  String get vehiclesParkingRequested =>
      'வாகன நிறுத்தம் கோரப்பட்டது · விடுதியின் பதிலுக்காகக் காத்திருக்கிறது';

  @override
  String vehiclesParkingUntil(String date) {
    return '$date வரை வாகன நிறுத்தம்';
  }

  @override
  String get vehiclesPlateNumber => 'வாகனப் பதிவு எண்';

  @override
  String get vehiclesPriceFree => 'இலவசம்';

  @override
  String vehiclesPriceMonthly(String price) {
    return 'மாதம் $price';
  }

  @override
  String get vehiclesRemove => 'நீக்கு';

  @override
  String vehiclesRemoveBody(String plate) {
    return '\"$plate\" நிரந்தரமாக நீக்கப்படும். இதை மீட்டெடுக்க முடியாது.';
  }

  @override
  String get vehiclesRemoveFailed => 'நீக்க முடியவில்லை — மீண்டும் முயலவும்';

  @override
  String get vehiclesRemoveTitle => 'வாகனத்தை நீக்கவா?';

  @override
  String get vehiclesRequestBodyFree =>
      'இலவசம். விடுதி ஒப்புதல் அளித்ததும் தொடங்கும்.';

  @override
  String vehiclesRequestBodyPaid(String price) {
    return 'மாதம் $price, உங்கள் வாடகை பில்லில் சேர்க்கப்படும். விடுதி ஒப்புதல் அளித்ததும் தொடங்கும்.';
  }

  @override
  String get vehiclesRequestParkingFree => 'நிறுத்த இடம் கோரு · இலவசம்';

  @override
  String vehiclesRequestParkingPaid(String price) {
    return 'நிறுத்த இடம் கோரு · மாதம் $price';
  }

  @override
  String get vehiclesRequestTitle => 'வாகன நிறுத்தம் கோரவா?';

  @override
  String get vehiclesSendFailed => 'அனுப்ப முடியவில்லை — மீண்டும் முயலவும்';

  @override
  String get vehiclesSendRequest => 'கோரிக்கையை அனுப்பு';

  @override
  String vehiclesSpace(String space) {
    return 'இடம் $space';
  }

  @override
  String vehiclesStopBody(String date) {
    return '$date வரை இடம் உங்களுடையது, அதுவரை கட்டணம் செலுத்த வேண்டும். பயன்படுத்தாத நாட்களுக்குப் பணம் திருப்பித் தரப்படாது.';
  }

  @override
  String get vehiclesStopNotStarted =>
      'உங்கள் வாகன நிறுத்தம் இன்னும் தொடங்கவில்லை, எனவே கட்டணம் எதுவும் வசூலிக்கப்படாது.';

  @override
  String get vehiclesStopParking => 'நிறுத்தத்தை முடி';

  @override
  String get vehiclesStopTitle => 'வாகன நிறுத்தத்தை நிறுத்தவா?';

  @override
  String get vehiclesTitle => 'வாகனங்கள்';

  @override
  String get vehiclesType => 'வகை';

  @override
  String get vehiclesTypeBike => 'பைக்';

  @override
  String get vehiclesTypeCar => 'கார்';

  @override
  String get vehiclesTypeOther => 'மற்றவை';

  @override
  String get vehiclesWithdraw => 'திரும்பப் பெறு';

  @override
  String vehiclesWithdrawBody(String plate) {
    return '$plate-க்கான உங்கள் கோரிக்கையை விடுதி இனி பார்க்காது.';
  }

  @override
  String get vehiclesWithdrawFirst =>
      'முதலில் வாகன நிறுத்தக் கோரிக்கையைத் திரும்பப் பெறுங்கள்.';

  @override
  String get vehiclesWithdrawTitle => 'கோரிக்கையைத் திரும்பப் பெறவா?';
}
