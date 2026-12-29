// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get amenitiesActionFailed => 'यह नहीं हो पाया। फिर से कोशिश करें';

  @override
  String get amenitiesAfternoon => 'दोपहर';

  @override
  String get amenitiesAlreadyOnBill => 'यह पहले से आपके बिल में है।';

  @override
  String get amenitiesAskForADropOff => 'सामान जमा करने का अनुरोध करें';

  @override
  String get amenitiesAskForDropOff => 'जमा करने का अनुरोध करें';

  @override
  String get amenitiesAsked => 'अनुरोध हो गया। अपना सामान काउंटर पर ले जाएँ।';

  @override
  String get amenitiesBook => 'बुक करें';

  @override
  String get amenitiesBookFailed => 'बुक नहीं हो सका। फिर से कोशिश करें';

  @override
  String amenitiesBookFor(String price) {
    return '$price में बुक करें';
  }

  @override
  String get amenitiesBookTimeHeading => 'समय बुक करें';

  @override
  String get amenitiesBooked => 'बुक हो गया';

  @override
  String get amenitiesBooking => 'बुक हो रहा है…';

  @override
  String get amenitiesBookingCancelled => 'बुकिंग रद्द की गई';

  @override
  String get amenitiesCameraFailed =>
      'कैमरा चालू नहीं हो सका। हॉस्टल से अपना स्लॉट इस्तेमाल हुआ दर्ज करने को कहें।';

  @override
  String get amenitiesCameraPermission =>
      'कोड पढ़ने के लिए Pavio को कैमरा चाहिए। अपने फ़ोन की सेटिंग्स में अनुमति दें।';

  @override
  String get amenitiesCancelBooking => 'बुकिंग रद्द करें';

  @override
  String get amenitiesCancelBookingTitle => 'यह बुकिंग रद्द करें?';

  @override
  String get amenitiesCancelRequest => 'अनुरोध रद्द करें';

  @override
  String get amenitiesCancelRequestTitle => 'यह अनुरोध रद्द करें?';

  @override
  String get amenitiesCancelled => 'रद्द';

  @override
  String get amenitiesCodeFailed => 'कोड नहीं मिल सका। अपना कनेक्शन जाँचें';

  @override
  String get amenitiesCodeHint => 'इसे काउंटर पर दिखाएँ।';

  @override
  String amenitiesCodeSemantics(String digits) {
    return 'कोड $digits';
  }

  @override
  String get amenitiesCollected => 'ले लिया गया';

  @override
  String amenitiesCollectedOn(String date) {
    return '$date को ले लिया';
  }

  @override
  String amenitiesCredited(String amount) {
    return '$amount का क्रेडिट दिया गया।';
  }

  @override
  String get amenitiesDayToday => 'आज';

  @override
  String get amenitiesDayTomorrow => 'कल';

  @override
  String amenitiesDayUntil(String day, String time) {
    return '$day, $time तक';
  }

  @override
  String amenitiesDropOffAbout(String day, int count) {
    return '$day सामान जमा करें, लगभग $count नग';
  }

  @override
  String get amenitiesDropOffOn => 'किस दिन जमा करेंगे';

  @override
  String amenitiesDurationDays(int days) {
    return '$days दिन';
  }

  @override
  String amenitiesDurationHours(int hours) {
    return '$hours घंटे';
  }

  @override
  String amenitiesDurationHoursMinutes(int hours, int minutes) {
    return '$hours घंटे $minutes मिनट';
  }

  @override
  String amenitiesDurationMinutes(int minutes) {
    return '$minutes मिनट';
  }

  @override
  String get amenitiesEvening => 'शाम';

  @override
  String get amenitiesFewer => 'कम करें';

  @override
  String get amenitiesFree => 'मुफ़्त';

  @override
  String amenitiesFreeLeftThisMonth(int count) {
    return 'इस महीने $count मुफ़्त बाकी';
  }

  @override
  String get amenitiesHowManyThings => 'लगभग कितने नग';

  @override
  String amenitiesInUseUntil(String time) {
    return '$time तक इस्तेमाल में';
  }

  @override
  String get amenitiesKeepIt => 'रहने दें';

  @override
  String get amenitiesLast30Days => 'पिछले 30 दिन';

  @override
  String amenitiesLateCancelBody(String fee) {
    return 'रद्द करने में देर हो गई है: $fee शुल्क आपके अगले बिल में जुड़ेगा।';
  }

  @override
  String get amenitiesLaundryHeading => 'लॉन्ड्री और इस्त्री';

  @override
  String get amenitiesLimitSemantics =>
      'अतिरिक्त चीज़ों की सीमा में से इस्तेमाल';

  @override
  String amenitiesLimitUsed(String owed, String limit) {
    return 'अतिरिक्त चीज़ों की $limit सीमा में से $owed इस्तेमाल हो रहा है';
  }

  @override
  String amenitiesLineBag(String quantity, String name) {
    return '$quantity बैग $name';
  }

  @override
  String amenitiesLineBags(String quantity, String name) {
    return '$quantity बैग $name';
  }

  @override
  String amenitiesLineKg(String quantity, String name) {
    return '$quantity किलो $name';
  }

  @override
  String get amenitiesLoadFailed =>
      'लोड नहीं हो सका। फिर से कोशिश के लिए नीचे खींचें';

  @override
  String amenitiesMinutesLeftToScan(int minutes) {
    return 'स्कैन करने के लिए $minutes मिनट बाकी';
  }

  @override
  String get amenitiesMore => 'बढ़ाएँ';

  @override
  String get amenitiesMorning => 'सुबह';

  @override
  String get amenitiesMyCode => 'मेरा कोड';

  @override
  String get amenitiesNewCodeEveryTwoMinutes =>
      'हर दो मिनट में नया कोड अपने-आप आ जाता है।';

  @override
  String amenitiesNextFreeToday(String time) {
    return 'आज अगला खाली समय: $time';
  }

  @override
  String get amenitiesNoCharge => 'कोई शुल्क नहीं लगेगा।';

  @override
  String get amenitiesNoDayOpen => 'अभी कोई दिन उपलब्ध नहीं है।';

  @override
  String get amenitiesNoTimesLeft => 'इस दिन कोई समय नहीं बचा';

  @override
  String get amenitiesNotNow => 'अभी नहीं';

  @override
  String get amenitiesNotOpenYet => 'बुकिंग अभी शुरू नहीं हुई';

  @override
  String get amenitiesNoteLabel => 'कुछ बताना हो (वैकल्पिक)';

  @override
  String get amenitiesNothingLeftToday =>
      'आज कोई समय खाली नहीं। आने वाले दिन देखें।';

  @override
  String get amenitiesNothingToBook => 'अभी बुक करने के लिए कुछ नहीं है।';

  @override
  String get amenitiesPayWhatCounted =>
      'काउंटर पर जितनी गिनती होगी, उतने का भुगतान अगले बिल में करना होगा।';

  @override
  String amenitiesPriceEach(String price) {
    return '$price प्रति नग';
  }

  @override
  String amenitiesPriceFrom(String price) {
    return '$price से शुरू';
  }

  @override
  String amenitiesPriceOnStart(String price) {
    return 'शुरू करते ही $price आपके अगले बिल में जुड़ेगा।';
  }

  @override
  String amenitiesPricePerBag(String price) {
    return '$price प्रति बैग';
  }

  @override
  String amenitiesPricePerKg(String price) {
    return '$price प्रति किलो';
  }

  @override
  String amenitiesReadyAboutAfterDropOff(int hours) {
    return 'जमा करने के लगभग $hours घंटे बाद तैयार';
  }

  @override
  String amenitiesReadyAboutAfterYouDropOff(int hours) {
    return 'आपके जमा करने के लगभग $hours घंटे बाद तैयार होगा।';
  }

  @override
  String amenitiesReadyBy(String day, String time) {
    return '$day, $time तक तैयार';
  }

  @override
  String get amenitiesReadyToCollect =>
      'लेने के लिए तैयार। काउंटर पर अपना कोड दिखाएँ।';

  @override
  String amenitiesReply(String note) {
    return 'जवाब: $note';
  }

  @override
  String get amenitiesReportExample => 'जैसे, एक शर्ट नहीं मिली';

  @override
  String get amenitiesReportProblem => 'समस्या बताएँ';

  @override
  String get amenitiesReportSent => 'काउंटर को भेज दिया गया';

  @override
  String get amenitiesRequestCancelled => 'अनुरोध रद्द किया गया';

  @override
  String amenitiesRuleCancel(int minutes, String fee) {
    return '$minutes मिनट पहले तक मुफ़्त रद्द करें। उसके बाद शुल्क $fee है।';
  }

  @override
  String get amenitiesRuleNoCharge => 'इस समय के लिए कोई शुल्क नहीं।';

  @override
  String amenitiesRulePrice(String price) {
    return 'शुरू करने पर $price आपके अगले बिल में जुड़ेगा।';
  }

  @override
  String amenitiesRuleScan(int minutes) {
    return 'शुरू होने के $minutes मिनट के अंदर मशीन पर लगा कोड स्कैन करें, वरना यह स्लॉट खाली कर दिया जाएगा।';
  }

  @override
  String amenitiesRuleScanFee(int minutes, String fee) {
    return 'शुरू होने के $minutes मिनट के अंदर मशीन पर लगा कोड स्कैन करें, वरना यह स्लॉट खाली कर दिया जाएगा और $fee शुल्क लगेगा।';
  }

  @override
  String get amenitiesScanAMachine => 'मशीन स्कैन करें';

  @override
  String get amenitiesScanTimePassed => 'स्कैन करने का समय निकल चुका है';

  @override
  String get amenitiesScanTitle => 'मशीन स्कैन करें';

  @override
  String get amenitiesScanToStart => 'शुरू करने के लिए स्कैन करें';

  @override
  String get amenitiesSend => 'भेजें';

  @override
  String get amenitiesSending => 'भेजा जा रहा है…';

  @override
  String get amenitiesShowMyCode => 'मेरा कोड दिखाएँ';

  @override
  String amenitiesSlotFree(int count) {
    return '$count खाली';
  }

  @override
  String get amenitiesSlotFull => 'भरा हुआ';

  @override
  String get amenitiesSlotYours => 'आपका';

  @override
  String get amenitiesSlotsLoadFailed =>
      'समय लोड नहीं हो सके। फिर से कोशिश करें';

  @override
  String amenitiesSlotsNoCharge(String length) {
    return 'कोई शुल्क नहीं। हर स्लॉट $length का।';
  }

  @override
  String amenitiesSlotsPrice(String price, String length) {
    return 'हर स्लॉट $price का, अगले बिल में जुड़ेगा। अवधि $length।';
  }

  @override
  String amenitiesStartedOn(String unit) {
    return '$unit पर शुरू हो गया';
  }

  @override
  String amenitiesStartsIn(String length) {
    return '$length में शुरू होगा';
  }

  @override
  String get amenitiesStatusCancelledLate => 'देर से रद्द';

  @override
  String get amenitiesStatusMissed => 'छूट गया';

  @override
  String get amenitiesStatusUsed => 'इस्तेमाल हुआ';

  @override
  String get amenitiesStepAsked => 'अनुरोध';

  @override
  String get amenitiesStepReady => 'तैयार';

  @override
  String amenitiesStepSemantics(String name, int step, int total) {
    return '$name, चरण $step/$total';
  }

  @override
  String get amenitiesStepWithStaff => 'स्टाफ़ के पास';

  @override
  String amenitiesStripSemantics(int free, int total) {
    return 'आज $total में से $free समय खाली';
  }

  @override
  String get amenitiesTimeLeftToScan => 'स्कैन करने के लिए बचा समय';

  @override
  String get amenitiesTimeUntilNewCode => 'नया कोड आने में बचा समय';

  @override
  String get amenitiesTitle => 'सुविधाएँ';

  @override
  String get amenitiesTomorrow => 'कल';

  @override
  String get amenitiesTryAgain => 'फिर से कोशिश करें';

  @override
  String amenitiesUntilDate(String time, String date) {
    return '$time तक, $date';
  }

  @override
  String get amenitiesWaitingAnswer => 'जवाब का इंतज़ार है।';

  @override
  String get amenitiesWhatIsWrong => 'क्या समस्या है?';

  @override
  String amenitiesYouReported(String message) {
    return 'आपने बताया: $message';
  }

  @override
  String get amenitiesYourQrCode => 'आपका QR कोड';

  @override
  String get authBirthdate => 'जन्म तिथि (वैकल्पिक)';

  @override
  String get authBirthdateFormat => 'महीना/दिन/साल';

  @override
  String get authConfirmNewPassword => 'नए पासवर्ड की पुष्टि करें';

  @override
  String get authCreateAccount => 'खाता बनाएँ';

  @override
  String get authCreateAccountLink => 'Pavio पर नए हैं? खाता बनाएँ';

  @override
  String get authCreateAccountTitle => 'खाता बनाएँ';

  @override
  String get authCreating => 'बन रहा है…';

  @override
  String get authEmail => 'ईमेल';

  @override
  String get authEnterEmailPassword => 'अपना ईमेल और पासवर्ड डालें';

  @override
  String get authEnterFirstName => 'अपना पहला नाम डालें';

  @override
  String get authEnterLastName => 'अपना उपनाम डालें';

  @override
  String get authEnterPasswordHint => 'अपना पासवर्ड डालें';

  @override
  String get authEnterResetCode => 'ईमेल में आया रीसेट कोड डालें';

  @override
  String get authFirstName => 'पहला नाम';

  @override
  String get authFirstNameExample => 'जॉन';

  @override
  String get authForgotIntro =>
      'वह ईमेल डालें जिससे आपने साइन अप किया था। अगर उस पर खाता है, तो हम रीसेट कोड भेजेंगे।';

  @override
  String get authForgotPasswordLink => 'पासवर्ड भूल गए?';

  @override
  String get authForgotPasswordTitle => 'पासवर्ड भूल गए';

  @override
  String get authHaveAccount => 'पहले से खाता है?';

  @override
  String get authInvalidEmail => 'सही ईमेल पता डालें';

  @override
  String get authInvalidResetCode =>
      'यह कोड गलत है या इसकी समय सीमा खत्म हो गई है — नया कोड मँगाएँ';

  @override
  String get authLastName => 'उपनाम';

  @override
  String get authLastNameExample => 'स्मिथ';

  @override
  String get authLeaseEmail => 'अनुबंध से जुड़ा ईमेल';

  @override
  String get authLeaseEmailNote =>
      'ध्यान दें: आपको वही ईमेल पता इस्तेमाल करना होगा जो आपके किराया अनुबंध से जुड़ा है।';

  @override
  String get authLeaseEmailWhy =>
      'इसी से हम आपको आपकी प्रॉपर्टी से जोड़ते हैं। अगर याद नहीं कि आवेदन करते समय कौन-सा ईमेल पता दिया था, तो अपने प्रॉपर्टी मैनेजर से संपर्क करें।';

  @override
  String get authLogIn => 'साइन इन करें';

  @override
  String get authLogInLink => 'साइन इन करें';

  @override
  String get authLoggingIn => 'साइन इन हो रहा है…';

  @override
  String get authLoginSubtitle =>
      'किराया चुकाने, शिकायत दर्ज करने और अपने रहने से जुड़े काम देखने के लिए साइन इन करें।';

  @override
  String get authNetworkError =>
      'नेटवर्क में दिक्कत — अपना कनेक्शन जाँचें और फिर से कोशिश करें';

  @override
  String get authNewPassword => 'नया पासवर्ड';

  @override
  String get authNewPasswordHint => 'नया पासवर्ड डालें';

  @override
  String get authPassword => 'पासवर्ड';

  @override
  String get authPasswordHint => 'आपका पासवर्ड';

  @override
  String get authPasswordMismatch => 'पासवर्ड मेल नहीं खाते';

  @override
  String get authPasswordResetDone =>
      'पासवर्ड बदल गया — नए पासवर्ड से साइन इन करें';

  @override
  String get authPasswordRules =>
      'कम से कम 8 अक्षर, 1 छोटा अंग्रेज़ी अक्षर, 1 बड़ा अंग्रेज़ी अक्षर, 1 अंक और 1 विशेष चिह्न';

  @override
  String get authReenterPasswordHint => 'नया पासवर्ड दोबारा डालें';

  @override
  String get authResetCode => 'रीसेट कोड';

  @override
  String get authResetCodeHint => 'ईमेल वाला कोड पेस्ट करें';

  @override
  String get authResetCodeSent =>
      'अगर उस ईमेल पर खाता है, तो हमने रीसेट कोड भेज दिया है।';

  @override
  String get authResetIntro =>
      'हमने आपको ईमेल में जो कोड भेजा है, उसे और अपना नया पासवर्ड डालें।';

  @override
  String get authResetPassword => 'पासवर्ड रीसेट करें';

  @override
  String get authResetting => 'रीसेट हो रहा है…';

  @override
  String get authSendResetCode => 'रीसेट कोड भेजें';

  @override
  String get authSending => 'भेजा जा रहा है…';

  @override
  String get authWeakPassword => 'पासवर्ड नीचे दी गई शर्तें पूरी नहीं करता';

  @override
  String get authWelcomeBack => 'आपका फिर से स्वागत है';

  @override
  String get commonCancel => 'रद्द करें';

  @override
  String get commonClose => 'बंद करें';

  @override
  String commonDaysAgo(int days) {
    return '$days दिन पहले';
  }

  @override
  String get commonHidePassword => 'पासवर्ड छिपाएँ';

  @override
  String get commonRequestFailed => 'अनुरोध विफल रहा';

  @override
  String get commonRetry => 'फिर से कोशिश करें';

  @override
  String get commonSave => 'सहेजें';

  @override
  String get commonShowPassword => 'पासवर्ड दिखाएँ';

  @override
  String get commonToday => 'आज';

  @override
  String get commonYesterday => 'कल';

  @override
  String get complaintsAddUpdate => 'अपडेट जोड़ें…';

  @override
  String get complaintsCategoryCleaning => 'सफ़ाई';

  @override
  String get complaintsCategoryElectrical => 'बिजली';

  @override
  String get complaintsCategoryFurniture => 'फ़र्नीचर';

  @override
  String get complaintsCategoryInternet => 'इंटरनेट';

  @override
  String get complaintsCategoryLabel => 'श्रेणी';

  @override
  String get complaintsCategoryNoise => 'शोर';

  @override
  String get complaintsCategoryOther => 'अन्य';

  @override
  String get complaintsCategoryPlumbing => 'प्लंबिंग';

  @override
  String complaintsCategoryRoom(String category, String room) {
    return '$category · कमरा $room';
  }

  @override
  String get complaintsDescribeIssue => 'समस्या बताएँ';

  @override
  String get complaintsDescription => 'विवरण';

  @override
  String get complaintsEmptyOpen =>
      'कोई खुली शिकायत नहीं — नई शिकायत दर्ज करने के लिए \"नई शिकायत\" दबाएँ।';

  @override
  String get complaintsEmptyResolved => 'अभी कोई हल हुई शिकायत नहीं।';

  @override
  String get complaintsLoadFailed =>
      'आपकी शिकायतें लोड नहीं हो सकीं — फिर से कोशिश करें';

  @override
  String get complaintsNewRequest => 'नई शिकायत';

  @override
  String get complaintsNoReply => 'अभी कोई जवाब नहीं';

  @override
  String get complaintsNoUpdates =>
      'अभी कोई अपडेट नहीं — आपका प्रॉपर्टी मैनेजर यहाँ जवाब देगा।';

  @override
  String complaintsOpenTab(int count) {
    return 'खुली · $count';
  }

  @override
  String get complaintsPropertyManager => 'प्रॉपर्टी मैनेजर';

  @override
  String complaintsResolvedTab(int count) {
    return 'हल हुई · $count';
  }

  @override
  String get complaintsSendFailed => 'भेजा नहीं जा सका — फिर से कोशिश करें';

  @override
  String get complaintsStatusInProgress => 'काम जारी';

  @override
  String get complaintsStatusOpen => 'खुली';

  @override
  String get complaintsStatusResolved => 'हल हुई';

  @override
  String get complaintsSubmit => 'भेजें';

  @override
  String get complaintsSubmitFailed => 'भेजा नहीं जा सका — फिर से कोशिश करें';

  @override
  String get complaintsSubmitting => 'भेजा जा रहा है…';

  @override
  String get complaintsTitle => 'शिकायतें';

  @override
  String get complaintsUpdatesLoadFailed =>
      'अपडेट लोड नहीं हो सके — फिर से कोशिश करें';

  @override
  String get complaintsYou => 'आप';

  @override
  String get contactsCall => 'कॉल करें';

  @override
  String get contactsEmpty => 'अभी कोई संपर्क दर्ज नहीं';

  @override
  String get contactsLoadFailed =>
      'आपकी प्रॉपर्टी के संपर्क लोड नहीं हो सके — फिर से कोशिश करें';

  @override
  String contactsNoEmailApp(String email) {
    return 'कोई ईमेल ऐप नहीं मिला — सीधे $email पर लिखें';
  }

  @override
  String contactsNoPhoneApp(String phone) {
    return 'कोई फ़ोन ऐप नहीं मिला — सीधे $phone पर कॉल करें';
  }

  @override
  String get contactsRoleManager => 'प्रॉपर्टी मैनेजर';

  @override
  String get contactsRoleOwner => 'मालिक';

  @override
  String get contactsTitle => 'संपर्क';

  @override
  String get documentsDelete => 'हटाएँ…';

  @override
  String get documentsDownload => 'डाउनलोड करें';

  @override
  String get documentsEmpty =>
      'अभी कोई दस्तावेज़ नहीं — पहचान पत्र या कोई और दस्तावेज़ जोड़ने के लिए \"दस्तावेज़ अपलोड करें\" दबाएँ।';

  @override
  String get documentsLoadFailed =>
      'आपके दस्तावेज़ लोड नहीं हो सके — फिर से कोशिश करें';

  @override
  String get documentsOpenFailed => 'खोला नहीं जा सका — फिर से कोशिश करें';

  @override
  String get documentsRejected => 'अस्वीकृत';

  @override
  String documentsRejectedWithNote(String note) {
    return 'अस्वीकृत — $note';
  }

  @override
  String get documentsRemove => 'हटाएँ';

  @override
  String documentsRemoveBody(String name) {
    return '\"$name\" हमेशा के लिए हटा दिया जाएगा। इसे वापस नहीं लाया जा सकता।';
  }

  @override
  String get documentsRemoveTitle => 'दस्तावेज़ हटाएँ?';

  @override
  String get documentsShare => 'शेयर करें';

  @override
  String get documentsShareFailed => 'शेयर नहीं हो सका — फिर से कोशिश करें';

  @override
  String get documentsTitle => 'दस्तावेज़';

  @override
  String get documentsUpload => 'दस्तावेज़ अपलोड करें';

  @override
  String get documentsUploadFailed => 'अपलोड नहीं हो सका — फिर से कोशिश करें';

  @override
  String get documentsUploading => 'अपलोड हो रहा है…';

  @override
  String get documentsVisibility =>
      'आपके अपलोड किए दस्तावेज़ आपका प्रॉपर्टी मैनेजर देख सकता है।';

  @override
  String get foodAwayDays => 'जिन दिनों आप बाहर रहेंगे';

  @override
  String get foodFirstDayAway => 'बाहर रहने का पहला दिन';

  @override
  String get foodLastDayAway => 'बाहर रहने का आखिरी दिन';

  @override
  String get foodNotPaused => 'खाना रोका नहीं गया';

  @override
  String foodCancelItemTitle(String item) {
    return '$item रद्द करें?';
  }

  @override
  String get foodCancelOrder => 'ऑर्डर रद्द करें';

  @override
  String get foodCancelPause => 'रोक रद्द करें';

  @override
  String get foodCannotLeave => 'आप यह प्लान छोड़ नहीं सकते।';

  @override
  String foodChangeUntil(String when) {
    return '$when तक बदल सकते हैं';
  }

  @override
  String get foodChooseItem => 'कोई चीज़ चुनें';

  @override
  String get foodClosedForChanges => 'अब बदलाव बंद';

  @override
  String get foodCodeHint => 'जहाँ से खाना लेते हैं, वहाँ इसे दिखाएँ।';

  @override
  String foodCutoffWhen(String time, String day) {
    return '$day $time';
  }

  @override
  String foodDayRange(String start, String end) {
    return '$start से $end तक';
  }

  @override
  String get foodEatAfterAll => 'अब खाना है';

  @override
  String get foodEndPause => 'रोक खत्म करें';

  @override
  String foodEndsOn(String date) {
    return '$date को खत्म होगा';
  }

  @override
  String get foodEveryoneOnPlan => 'यहाँ सभी इसी प्लान पर हैं।';

  @override
  String foodExtraWith(String meal, String day) {
    return '$day के $meal के साथ अतिरिक्त';
  }

  @override
  String foodGoesOnInvoice(String when) {
    return 'आपके अगले बिल में जुड़ेगा। आप $when तक रद्द कर सकते हैं।';
  }

  @override
  String get foodJoinAgain => 'फिर से जुड़ें';

  @override
  String foodJoinBody(String price, String date) {
    return '$price प्रति माह, किराये के साथ बिल होगा। यह $date से शुरू होगा, और आप तब से आगे के दिनों का ही भुगतान करेंगे।';
  }

  @override
  String foodJoinNamed(String name) {
    return '$name से जुड़ें';
  }

  @override
  String get foodJoinPlan => 'प्लान से जुड़ें';

  @override
  String foodJoinTitle(String name) {
    return '$name से जुड़ें?';
  }

  @override
  String get foodLeaveBody =>
      'जो खाना पहले से बन रहा है, वह मिलेगा। जिन दिनों का भुगतान हो चुका है और आप नहीं खाएँगे, उनकी राशि अगले बिल से कम होगी।';

  @override
  String get foodLeavePlan => 'प्लान छोड़ें';

  @override
  String get foodLeaveThePlan => 'प्लान छोड़ें';

  @override
  String foodLeaveTitle(String name) {
    return '$name छोड़ें?';
  }

  @override
  String get foodLeft => 'आपने प्लान छोड़ दिया है';

  @override
  String foodLeftCount(int count) {
    return '$count बचे';
  }

  @override
  String foodListAnd(String rest, String last) {
    return '$rest और $last';
  }

  @override
  String foodMealBackOn(String meal, String day) {
    return '$day का $meal फिर चालू है';
  }

  @override
  String get foodMealPlans => 'खाने के प्लान';

  @override
  String foodMealSkipped(String meal, String day) {
    return '$day का $meal छोड़ा गया';
  }

  @override
  String foodMealSkippedCredit(String meal, String day, String amount) {
    return '$day का $meal छोड़ा गया। अगले बिल से $amount कम होंगे';
  }

  @override
  String foodMealsEveryDay(String meals) {
    return '$meals, हर दिन';
  }

  @override
  String foodMealsPaused(String days) {
    return '$days खाना रोका गया';
  }

  @override
  String get foodMenuNotSet => 'मेन्यू अभी तय नहीं हुआ';

  @override
  String get foodNoMealsHere => 'यहाँ अभी खाना नहीं मिलता।';

  @override
  String get foodNonVegetarian => 'मांसाहारी';

  @override
  String get foodOneLess => 'एक कम करें';

  @override
  String get foodOneMore => 'एक और जोड़ें';

  @override
  String get foodOrderCancelled => 'ऑर्डर रद्द किया गया';

  @override
  String get foodOrderExtra => 'अतिरिक्त चीज़ मँगाएँ';

  @override
  String get foodOrderFailed =>
      'ऑर्डर नहीं हो सका। अपना कनेक्शन जाँचकर फिर से कोशिश करें';

  @override
  String foodOrderFor(String price) {
    return '$price का ऑर्डर करें';
  }

  @override
  String get foodOrdered => 'ऑर्डर हो गया';

  @override
  String get foodOrdering => 'ऑर्डर हो रहा है…';

  @override
  String get foodPause => 'रोकें';

  @override
  String get foodPauseEnded => 'रोक खत्म हुई';

  @override
  String get foodPauseSomeDays => 'कुछ दिन के लिए रोकें';

  @override
  String foodPausedRange(String days) {
    return '$days रोका गया';
  }

  @override
  String foodPricePerMonth(String price) {
    return '$price प्रति माह';
  }

  @override
  String get foodRemindMe => 'भोजन बंद होने से पहले याद दिलाएँ';

  @override
  String get foodRemindersOff => 'रिमाइंडर बंद';

  @override
  String get foodRemindersOn => 'रिमाइंडर चालू';

  @override
  String get foodSkipAllowed => 'आप भोजन छोड़ सकते हैं।';

  @override
  String foodSkipAllowedLimited(int count) {
    return 'आप महीने में अधिकतम $count बार भोजन छोड़ सकते हैं।';
  }

  @override
  String foodSkipCredit(String amount) {
    return 'एक भोजन छोड़ें और $amount वापस पाएँ।';
  }

  @override
  String foodSkipCreditLimited(String amount, int count) {
    return 'एक भोजन छोड़ें और $amount वापस पाएँ, महीने में अधिकतम $count बार।';
  }

  @override
  String get foodSkipThisMeal => 'यह भोजन छोड़ें';

  @override
  String foodSkippedThisPeriod(int used) {
    return 'इस बिलिंग अवधि में $used छोड़े';
  }

  @override
  String foodSkipsUsed(int used, int max) {
    return 'इस बिलिंग अवधि में $max में से $used बार भोजन छोड़ा';
  }

  @override
  String get foodSoldOut => 'खत्म हो गया';

  @override
  String get foodStandingCollected => 'ले लिया';

  @override
  String get foodStandingOnPlan => 'आपके प्लान में';

  @override
  String get foodStandingPaused => 'रुका हुआ';

  @override
  String get foodStandingSkipped => 'छोड़ा गया';

  @override
  String foodStartsOn(String date) {
    return '$date को शुरू होगा';
  }

  @override
  String get foodStayOnIt => 'प्लान पर बने रहें';

  @override
  String get foodTitle => 'खाना';

  @override
  String get foodVegetarian => 'शाकाहारी';

  @override
  String foodWouldStartOn(String date) {
    return '$date से शुरू होगा';
  }

  @override
  String foodYouAreOn(String name) {
    return 'आप $name प्लान पर हैं';
  }

  @override
  String get guestsAdd => 'जोड़ें';

  @override
  String get guestsAddAGuest => 'मेहमान जोड़ें';

  @override
  String get guestsAddFailed => 'जोड़ा नहीं जा सका — फिर से कोशिश करें';

  @override
  String get guestsAddTitle => 'मेहमान जोड़ें';

  @override
  String get guestsAdding => 'जोड़ा जा रहा है…';

  @override
  String get guestsDelete => 'हटाएँ';

  @override
  String get guestsDenied => 'प्रवेश से मना किया';

  @override
  String get guestsDeparted => 'चले गए';

  @override
  String guestsDepartedAt(String time) {
    return 'जाने का समय: $time';
  }

  @override
  String get guestsEmptyMessage =>
      'अपने आगंतुक को यहाँ जोड़ें, ताकि फ्रंट डेस्क को पता रहे कि वे आने वाले हैं। यह सूची सिर्फ़ आप और आपके प्रॉपर्टी मैनेजर देख सकते हैं।';

  @override
  String get guestsEmptyTitle => 'कोई आने वाला है?';

  @override
  String get guestsEnterName => 'नाम डालें';

  @override
  String get guestsInside => 'अंदर';

  @override
  String guestsInsideSince(String time) {
    return '$time से अंदर';
  }

  @override
  String get guestsLoadFailed =>
      'आपके मेहमानों की सूची लोड नहीं हो सकी — फिर से कोशिश करें';

  @override
  String get guestsName => 'नाम';

  @override
  String get guestsNotArrived => 'अभी नहीं आए';

  @override
  String get guestsNotesOptional => 'नोट (वैकल्पिक)';

  @override
  String get guestsPhoneOptional => 'फ़ोन (वैकल्पिक)';

  @override
  String get guestsPickDate => 'आने की तारीख चुनें';

  @override
  String get guestsRemove => 'हटाएँ';

  @override
  String guestsRemoveBody(String name) {
    return '\"$name\" को आपकी मेहमान सूची से हटा दिया जाएगा। इसे वापस नहीं लाया जा सकता।';
  }

  @override
  String get guestsRemoveFailed => 'हटाया नहीं जा सका — फिर से कोशिश करें';

  @override
  String get guestsRemoveTitle => 'मेहमान को सूची से हटाएँ?';

  @override
  String get guestsTitle => 'मेहमान';

  @override
  String get guestsTryAgain => 'फिर से कोशिश करें';

  @override
  String guestsVisitDate(String date) {
    return 'आने की तारीख: $date';
  }

  @override
  String get homeAccount => 'खाता';

  @override
  String homeAcrossBills(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बिलों में',
      one: '$count बिल में',
    );
    return '$_temp0';
  }

  @override
  String get homeAllPaidUp => 'कोई बकाया नहीं';

  @override
  String get homeAlmostThere => 'बस थोड़ा और';

  @override
  String homeAlmostThereBody(String who) {
    return 'आपका खाता तैयार है। अपने प्रॉपर्टी मैनेजर से कहें कि वे आपके कमरे में $who जोड़ें — जोड़ते ही यहाँ सब कुछ अपने आप खुल जाएगा। कोई कोड डालने की ज़रूरत नहीं है।';
  }

  @override
  String get homeAlmostThereYou => 'साइन अप वाले ईमेल से आपको';

  @override
  String get homeAmenities => 'सुविधाएँ';

  @override
  String homeBed(String name) {
    return 'बिस्तर $name';
  }

  @override
  String get homeBillsAndReceipts => 'बिल और रसीदें';

  @override
  String get homeCheckAgain => 'फिर से जाँचें';

  @override
  String get homeCheckingRent => 'आपका किराया जाँचा जा रहा है…';

  @override
  String get homeComingUp => 'आगे क्या है';

  @override
  String get homeConnected => 'आप अपनी प्रॉपर्टी से जुड़ गए हैं!';

  @override
  String get homeConnectionCheckFailed =>
      'कनेक्शन जाँचा नहीं जा सका — फिर से कोशिश करें';

  @override
  String get homeContacts => 'संपर्क';

  @override
  String get homeCopyEmail => 'मेरा ईमेल पता कॉपी करें';

  @override
  String get homeDocuments => 'दस्तावेज़';

  @override
  String homeDropOffToday(String name) {
    return '$name: आज जमा करें';
  }

  @override
  String homeDueBy(String date) {
    return 'देय तारीख: $date';
  }

  @override
  String get homeDueNow => 'अभी चुकाना है';

  @override
  String get homeDueToday => 'आज चुकाना है';

  @override
  String get homeEmailCopied => 'ईमेल पता कॉपी हो गया';

  @override
  String homeFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count फ़ाइलें',
      one: '$count फ़ाइल',
    );
    return '$_temp0';
  }

  @override
  String get homeFood => 'खाना';

  @override
  String get homeGreeting => 'नमस्ते 🙏';

  @override
  String get homeGuests => 'मेहमान';

  @override
  String homeInUseUntil(String time) {
    return '$time तक इस्तेमाल में';
  }

  @override
  String homeLastChecked(String when) {
    return 'पिछली जाँच: $when। अपडेट नहीं हो सका।';
  }

  @override
  String homeLaundryReady(String name) {
    return '$name तैयार';
  }

  @override
  String get homeLease => 'अनुबंध';

  @override
  String get homeLeaseAwaitingSignature =>
      'आपके अनुबंध पर आपके हस्ताक्षर बाकी हैं';

  @override
  String get homeLeaseDraft => 'ड्राफ़्ट';

  @override
  String homeLeaseEndsInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'आपका अनुबंध $days दिन में खत्म होगा',
      one: 'आपका अनुबंध $days दिन में खत्म होगा',
    );
    return '$_temp0';
  }

  @override
  String get homeLeaseEndsToday => 'आपका अनुबंध आज खत्म हो रहा है';

  @override
  String get homeLeaseSigned => 'हस्ताक्षरित';

  @override
  String homeLeaseStatusEnds(String status, String date) {
    return '$status, समाप्ति $date';
  }

  @override
  String get homeLeaseTerminated => 'समाप्त किया गया';

  @override
  String get homeMenuAndPlans => 'मेन्यू और खाने के प्लान';

  @override
  String get homeNoFiles => 'अभी कोई फ़ाइल नहीं';

  @override
  String get homeNoOpenRequests => 'कोई खुली शिकायत नहीं';

  @override
  String get homeNotConnectedYet =>
      'अभी जुड़े नहीं हैं — मैनेजर के जोड़ने के बाद फिर देखें।';

  @override
  String get homeNow => 'अभी';

  @override
  String homeOpenRequests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count खुली शिकायतें',
      one: '$count खुली शिकायत',
    );
    return '$_temp0';
  }

  @override
  String homeOverdueSince(String date) {
    return 'देर से बकाया: $date से';
  }

  @override
  String homePayAmount(String amount) {
    return '$amount चुकाएँ';
  }

  @override
  String get homePayments => 'भुगतान';

  @override
  String homeReadyToCollect(String name) {
    return '$name: ले जाने के लिए तैयार';
  }

  @override
  String homeReadyToStart(String unit) {
    return '$unit, शुरू करने के लिए तैयार';
  }

  @override
  String get homeRentLoadFailed => 'आपका किराया लोड नहीं हो सका।';

  @override
  String homeRoom(String name) {
    return 'कमरा $name';
  }

  @override
  String homeServingUntil(String time) {
    return '$time तक परोसा जाएगा';
  }

  @override
  String get homeTryAgain => 'फिर से कोशिश करें';

  @override
  String get homeUnlocksWhenConnected => 'जुड़ने के बाद ये खुलेंगे';

  @override
  String get homeUpdating => 'अपडेट हो रहा है…';

  @override
  String get homeYourAccount => 'आपका खाता';

  @override
  String get homeYourStay => 'आपका निवास';

  @override
  String get kycAadhaarInvalid => 'अपना 12 अंकों का Aadhaar नंबर डालें';

  @override
  String get kycAadhaarNumber => 'Aadhaar नंबर';

  @override
  String get kycDifferentNumber => 'दूसरा Aadhaar नंबर इस्तेमाल करें';

  @override
  String get kycEnterOtp => 'OTP डालें';

  @override
  String get kycIntro =>
      'आपकी पहचान की पुष्टि के लिए हम एक OTP भेजेंगे। आपका पूरा Aadhaar नंबर कभी सहेजा नहीं जाता — सिर्फ़ आखिरी 4 अंक।';

  @override
  String get kycOtpIntro =>
      'आपके Aadhaar के सत्यापन के लिए भेजा गया 6 अंकों का कोड डालें।';

  @override
  String get kycSendFailed =>
      'OTP नहीं भेजा जा सका — अपना कनेक्शन जाँचकर फिर से कोशिश करें';

  @override
  String get kycSendOtp => 'OTP भेजें';

  @override
  String get kycSending => 'भेजा जा रहा है…';

  @override
  String get kycTitle => 'पहचान सत्यापन';

  @override
  String get kycUnavailable =>
      'आपकी प्रॉपर्टी ऐप में Aadhaar सत्यापन की सुविधा नहीं देती है।';

  @override
  String get kycVerify => 'सत्यापित करें';

  @override
  String get kycVerifyFailed =>
      'सत्यापन नहीं हो सका — अपना कनेक्शन जाँचकर फिर से कोशिश करें';

  @override
  String get kycVerifyWithAadhaar => 'Aadhaar से सत्यापन करें';

  @override
  String get kycVerifying => 'सत्यापन हो रहा है…';

  @override
  String get languageLabel => 'ऐप की भाषा';

  @override
  String get leaseAgreeConsent =>
      'मैंने इस किराया अनुबंध की शर्तें पढ़ ली हैं और मैं इनसे सहमत हूँ।';

  @override
  String get leaseAgreementTitle => 'किराया अनुबंध';

  @override
  String leaseDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन बाकी',
      one: '$count दिन बाकी',
    );
    return '$_temp0';
  }

  @override
  String get leaseDeposit => 'डिपॉज़िट';

  @override
  String get leaseEnded => 'अनुबंध समाप्त';

  @override
  String get leaseFullName => 'पूरा कानूनी नाम';

  @override
  String get leaseFullNameHint => 'जैसा आपके पहचान पत्र पर है';

  @override
  String get leaseLoadFailed => 'आपके अनुबंध का विवरण लोड नहीं हो सका';

  @override
  String get leaseLoadFailedRetry =>
      'आपके अनुबंध का विवरण लोड नहीं हो सका — फिर से कोशिश करें';

  @override
  String get leaseMonthlyRent => 'मासिक किराया';

  @override
  String leaseMonthsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count महीने बाकी',
      one: '$count महीना बाकी',
    );
    return '$_temp0';
  }

  @override
  String get leaseMovedIn => 'रहने आए';

  @override
  String get leaseNoAgreement => 'अभी कोई अनुबंध दर्ज नहीं है';

  @override
  String get leaseNoBed => 'अभी कोई बिस्तर नहीं दिया गया';

  @override
  String get leaseNoBilling => 'बिलिंग अभी सेट नहीं हुई है';

  @override
  String get leaseNotCheckedIn => 'अभी चेक-इन नहीं हुआ';

  @override
  String get leaseOpenAgreementFailed =>
      'अनुबंध नहीं खुल सका — फिर से कोशिश करें';

  @override
  String get leaseOpening => 'खुल रहा है…';

  @override
  String get leasePerDay => '/ दिन';

  @override
  String get leasePerMonth => '/ माह';

  @override
  String get leasePerWeek => '/ सप्ताह';

  @override
  String get leaseReadAgreement => 'अनुबंध पढ़ें';

  @override
  String get leaseRent => 'किराया';

  @override
  String get leaseReviewSign => 'पढ़ें और हस्ताक्षर करें';

  @override
  String get leaseRoomAndBed => 'कमरा और बिस्तर';

  @override
  String leaseRoomBedValue(String room, String bed) {
    return 'कमरा $room · बिस्तर $bed';
  }

  @override
  String get leaseSecurityDeposit => 'सिक्योरिटी डिपॉज़िट';

  @override
  String get leaseSessionExpired =>
      'आपका सेशन समाप्त हो गया है — फिर से साइन इन करें';

  @override
  String get leaseSignFailed =>
      'अनुबंध पर हस्ताक्षर नहीं हो सका — फिर से कोशिश करें';

  @override
  String get leaseSignSubmit => 'हस्ताक्षर करके जमा करें';

  @override
  String get leaseSignatureNotice =>
      'ऊपर अपना नाम टाइप करके जमा करना सूचना प्रौद्योगिकी अधिनियम, 2000 की धारा 10A के तहत कानूनी रूप से बाध्यकारी इलेक्ट्रॉनिक हस्ताक्षर है।';

  @override
  String leaseSince(String date) {
    return '$date से';
  }

  @override
  String get leaseStatusDraft => 'ड्राफ़्ट';

  @override
  String get leaseStatusSigned => 'हस्ताक्षरित';

  @override
  String get leaseStatusTerminated => 'समाप्त';

  @override
  String get leaseSubmitting => 'जमा हो रहा है…';

  @override
  String get leaseTerm => 'अवधि';

  @override
  String leaseTermRange(String start, String end) {
    return '$start से $end तक';
  }

  @override
  String get leaseTermsAndConditions => 'नियम और शर्तें';

  @override
  String get leaseTitle => 'किराया अनुबंध';

  @override
  String get leaseTryAgain => 'फिर से कोशिश करें';

  @override
  String get leaseYourRental => 'आपका किराया विवरण';

  @override
  String get paymentsAllInvoices => 'सभी बिल';

  @override
  String get paymentsAmountDue => 'बकाया राशि';

  @override
  String get paymentsCaughtUp => 'आपका कोई भुगतान बाकी नहीं है।';

  @override
  String get paymentsDownloadPdf => 'PDF डाउनलोड करें';

  @override
  String paymentsDueDate(String date) {
    return 'देय तारीख: $date';
  }

  @override
  String paymentsDueDateStatus(String date, String status) {
    return 'देय तारीख: $date · $status';
  }

  @override
  String get paymentsEntryDeposit => 'डिपॉज़िट';

  @override
  String get paymentsEntryPayment => 'भुगतान';

  @override
  String paymentsEntryRent(String month) {
    return 'किराया · $month';
  }

  @override
  String get paymentsFailed => 'भुगतान विफल';

  @override
  String paymentsInCredit(String amount) {
    return 'आपके खाते में $amount का क्रेडिट है।';
  }

  @override
  String get paymentsInvoice => 'बिल';

  @override
  String paymentsInvoiceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बिल',
      one: '$count बिल',
    );
    return '$_temp0';
  }

  @override
  String get paymentsInvoices => 'बिल';

  @override
  String get paymentsLoadError => 'लोड नहीं हो सका — फिर से कोशिश करें';

  @override
  String get paymentsLoadFailed =>
      'आपका बकाया लोड नहीं हो सका — फिर से कोशिश करें';

  @override
  String get paymentsMethodBankTransfer => 'बैंक ट्रांसफ़र';

  @override
  String get paymentsMethodCash => 'नकद';

  @override
  String get paymentsMethodOnline => 'ऑनलाइन';

  @override
  String get paymentsNoActivity => 'हाल में कोई लेन-देन नहीं';

  @override
  String get paymentsNoInvoices => 'अभी तक कोई बिल नहीं';

  @override
  String get paymentsNotConfigured =>
      'भुगतान की सुविधा अभी सेट नहीं हुई है — बाद में कोशिश करें';

  @override
  String get paymentsNotYetBilled => 'अभी बिल नहीं बना';

  @override
  String get paymentsNothingRightNow => 'अभी चुकाने के लिए कुछ नहीं है';

  @override
  String get paymentsNothingToPay => 'कोई बकाया नहीं';

  @override
  String paymentsPaidOn(String date) {
    return 'चुकाया: $date';
  }

  @override
  String get paymentsPay => 'चुकाएँ';

  @override
  String paymentsPayAmount(String amount) {
    return '$amount चुकाएँ';
  }

  @override
  String get paymentsPdfGetFailed => 'PDF नहीं मिल सका — फिर से कोशिश करें';

  @override
  String get paymentsPdfOpenFailed => 'PDF नहीं खुल सका';

  @override
  String get paymentsRecent => 'हाल के भुगतान';

  @override
  String get paymentsReconnect => 'फिर कनेक्ट करें';

  @override
  String get paymentsSeeDetails => 'विवरण देखें';

  @override
  String paymentsSeeInvoices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बिल देखें',
      one: '$count बिल देखें',
    );
    return '$_temp0';
  }

  @override
  String get paymentsStartFailed =>
      'भुगतान शुरू नहीं हो सका — फिर से कोशिश करें';

  @override
  String get paymentsStatusCancelled => 'रद्द';

  @override
  String get paymentsStatusPaid => 'चुकाया गया';

  @override
  String get paymentsStatusToPay => 'बकाया';

  @override
  String get paymentsSubmitted =>
      'भुगतान भेज दिया गया — पुष्टि के लिए थोड़ी देर में नीचे खींचकर रीफ़्रेश करें';

  @override
  String get paymentsTitle => 'भुगतान';

  @override
  String get paymentsTotal => 'कुल';

  @override
  String get paymentsTransactionsFailed => 'हाल के लेन-देन लोड नहीं हो सके';

  @override
  String get paymentsTryAgain => 'फिर से कोशिश करें';

  @override
  String get paymentsUnbilledFailed =>
      'पिछले बिल के बाद के शुल्क लोड नहीं हो सके';

  @override
  String paymentsUnbilledTotal(String amount) {
    return 'कुल $amount। यह आपके अगले बिल में जुड़ेगा।';
  }

  @override
  String get profileAccountDetails => 'खाते की जानकारी';

  @override
  String get profileAccountTitle => 'खाता';

  @override
  String get profileActionNeeded => 'कार्रवाई ज़रूरी';

  @override
  String get profileAdd => 'जोड़ें';

  @override
  String get profileAddContact => 'संपर्क जोड़ें';

  @override
  String get profileAdding => 'जोड़ा जा रहा है…';

  @override
  String get profileAppFeedback => 'ऐप पर सुझाव';

  @override
  String get profileButtonLoading => 'लोड हो रहा है…';

  @override
  String get profileChangePassword => 'पासवर्ड बदलें';

  @override
  String get profileContactSaveFailed =>
      'सहेजा नहीं जा सका — फिर से कोशिश करें';

  @override
  String get profileContactsLoadFailed =>
      'आपातकालीन संपर्क लोड नहीं हो सके — फिर से कोशिश करें';

  @override
  String get profileCurrentPassword => 'मौजूदा पासवर्ड';

  @override
  String get profileCurrentPasswordHint => 'आपका मौजूदा पासवर्ड';

  @override
  String get profileCurrentPasswordWrong => 'मौजूदा पासवर्ड गलत है';

  @override
  String get profileDelete => 'हटाएँ';

  @override
  String get profileDetailsSaved => 'खाते की जानकारी अपडेट हो गई';

  @override
  String get profileEditContact => 'संपर्क बदलें';

  @override
  String get profileEmergencyContacts => 'आपातकालीन संपर्क';

  @override
  String get profileEnterCurrentPassword => 'अपना मौजूदा पासवर्ड डालें';

  @override
  String get profileFeedbackIntro =>
      'हमें बताएँ कि क्या ठीक चल रहा है, क्या नहीं, या आप ऐप में और क्या चाहते हैं।';

  @override
  String profileFeedbackSentAs(String email) {
    return '$email पर ईमेल के रूप में भेजा जाता है';
  }

  @override
  String get profileIdentityVerification => 'पहचान सत्यापन';

  @override
  String get profileLanguageEnglish => 'अंग्रेज़ी';

  @override
  String get profileLanguageHindi => 'हिन्दी';

  @override
  String get profileLanguageMalayalam => 'मलयालम';

  @override
  String profileLanguageRow(String language) {
    return 'भाषा: $language';
  }

  @override
  String get profileLanguageTamil => 'तमिल';

  @override
  String get profileLanguageTelugu => 'तेलुगु';

  @override
  String get profileLanguageUpdateFailed =>
      'भाषा बदली नहीं जा सकी — फिर से कोशिश करें';

  @override
  String profileLegalUpdated(String date) {
    return 'आखिरी अपडेट: $date';
  }

  @override
  String get profileLoadFailed => 'आपकी प्रोफ़ाइल लोड नहीं हो सकी';

  @override
  String get profileLoadFailedRetry =>
      'आपकी प्रोफ़ाइल लोड नहीं हो सकी — फिर से कोशिश करें';

  @override
  String get profileMessagesBody =>
      'आपके किराये और रहने से जुड़े संदेश, जैसे भुगतान की जानकारी, आपके रजिस्टर किए गए फ़ोन नंबर पर भेजे जा सकते हैं — इन्हें अभी ऐप से बंद नहीं किया जा सकता।';

  @override
  String get profileMessagesTitle => 'WhatsApp और SMS संदेश';

  @override
  String get profileName => 'नाम';

  @override
  String get profileNamePhoneRequired => 'नाम और फ़ोन नंबर ज़रूरी हैं';

  @override
  String get profileNoEmail => 'कोई ईमेल दर्ज नहीं';

  @override
  String get profileNoEmergencyContacts =>
      'अभी कोई आपातकालीन संपर्क नहीं — जोड़ने के लिए \"संपर्क जोड़ें\" दबाएँ।';

  @override
  String get profileNoProperty => 'कोई प्रॉपर्टी दर्ज नहीं';

  @override
  String get profileNotVerified => 'सत्यापित नहीं';

  @override
  String get profileNotifications => 'सूचनाएँ';

  @override
  String get profileNotificationsIntro =>
      'हर सूचना को अलग-अलग नियंत्रित करने की सुविधा अभी नहीं है — फ़िलहाल ये चालू हैं।';

  @override
  String get profileOpeningEmail => 'आपका ईमेल ऐप खुल रहा है…';

  @override
  String get profileOptional => 'वैकल्पिक';

  @override
  String get profileOtpExpired => 'OTP की समय सीमा खत्म — फिर से कोशिश करें';

  @override
  String get profilePasswordMinHint => 'कम से कम 8 अक्षर';

  @override
  String get profilePasswordTooShort => 'कम से कम 8 अक्षर होने चाहिए';

  @override
  String get profilePasswordUpdated => 'पासवर्ड अपडेट हो गया';

  @override
  String get profilePending => 'लंबित';

  @override
  String get profilePermanentAddress => 'स्थायी पता';

  @override
  String get profilePhone => 'फ़ोन';

  @override
  String get profilePreferredLanguage => 'पसंदीदा भाषा';

  @override
  String get profilePrimary => 'मुख्य';

  @override
  String get profilePrivacyPolicy => 'गोपनीयता नीति';

  @override
  String get profileProperty => 'प्रॉपर्टी';

  @override
  String get profilePushBody =>
      'अगर आपने इंस्टॉल करते समय अनुमति दी थी, तो प्रॉपर्टी मैनेजर या ऐप के पास आपके लिए कोई अपडेट होने पर वह इस फ़ोन पर भेजा जाता है।';

  @override
  String get profilePushTitle => 'पुश सूचनाएँ';

  @override
  String get profileRelationship => 'रिश्ता (वैकल्पिक)';

  @override
  String get profileRelationshipHint => 'जैसे माता-पिता, पति/पत्नी, भाई-बहन';

  @override
  String get profileRemoveFailed => 'हटाया नहीं जा सका — फिर से कोशिश करें';

  @override
  String get profileSaveFailed =>
      'सहेजा नहीं जा सका — कनेक्शन जाँचें और फिर से कोशिश करें';

  @override
  String get profileSaving => 'सहेजा जा रहा है…';

  @override
  String get profileSectionLegal => 'कानूनी';

  @override
  String get profileSectionPreferences => 'पसंद';

  @override
  String get profileSectionProfile => 'प्रोफ़ाइल';

  @override
  String get profileSend => 'भेजें';

  @override
  String get profileSetPrimary => 'मुख्य बनाएँ';

  @override
  String get profileSignOut => 'साइन आउट';

  @override
  String get profileSignOutBody =>
      'ऐप इस्तेमाल करने के लिए आपको फिर से साइन इन करना होगा।';

  @override
  String get profileSignOutRow => 'साइन आउट';

  @override
  String get profileSignOutTitle => 'साइन आउट करें?';

  @override
  String get profileTerms => 'नियम और शर्तें';

  @override
  String get profileTryAgain => 'फिर से कोशिश करें';

  @override
  String get profileUnconnected =>
      'प्रॉपर्टी मैनेजर के आपको जोड़ते ही खाते की जानकारी, आपातकालीन संपर्क और आपकी प्रॉपर्टी यहाँ दिखेगी।';

  @override
  String get profileUpdateFailed => 'अपडेट नहीं हो सका — फिर से कोशिश करें';

  @override
  String get profileUpdatePassword => 'पासवर्ड अपडेट करें';

  @override
  String get profileUpdating => 'अपडेट हो रहा है…';

  @override
  String get profileVerificationFailed =>
      'सत्यापन नहीं हो सका — फिर से कोशिश करें';

  @override
  String get profileVerificationInProgress => 'सत्यापन जारी है';

  @override
  String get profileVerified => 'सत्यापित';

  @override
  String get profileVerifyNow => 'अभी सत्यापित करें';

  @override
  String profileVersion(String version, String build) {
    return 'वर्ज़न $version ($build)';
  }

  @override
  String get profileWriteMessage => 'भेजने से पहले संदेश लिखें';

  @override
  String get profileYourFeedback => 'आपका सुझाव';

  @override
  String get renewalAlreadyPending => 'नवीनीकरण का एक अनुरोध पहले से लंबित है';

  @override
  String get renewalDateChange => 'बदलें';

  @override
  String get renewalDateOptional => 'वैकल्पिक';

  @override
  String get renewalHistory => 'अनुरोधों का इतिहास';

  @override
  String get renewalIntro =>
      'नवीनीकरण के लिए अपने मैनेजर से कहें, वे नया अनुबंध बनाएँगे।';

  @override
  String renewalIntroEnds(String month) {
    return 'आपके रहने की अवधि $month में खत्म होती है। नवीनीकरण के लिए अपने मैनेजर से कहें, वे नया अनुबंध बनाएँगे।';
  }

  @override
  String get renewalNone => 'अभी तक नवीनीकरण का कोई अनुरोध नहीं';

  @override
  String get renewalPendingNotice =>
      'नवीनीकरण का अनुरोध लंबित है — आपके प्रॉपर्टी मैनेजर को सूचना दे दी गई है।';

  @override
  String get renewalPreferredDate => 'पसंदीदा समाप्ति तारीख';

  @override
  String get renewalReconnectToRequest =>
      'नवीनीकरण के अनुरोध के लिए फिर कनेक्ट करें';

  @override
  String get renewalRequest => 'नवीनीकरण का अनुरोध करें';

  @override
  String get renewalRequested =>
      'नवीनीकरण का अनुरोध भेज दिया — आपके प्रॉपर्टी मैनेजर को सूचना दे दी गई है';

  @override
  String renewalRequestedEndDate(String date) {
    return 'माँगी गई समाप्ति तारीख: $date';
  }

  @override
  String renewalRequestedOn(String date) {
    return 'अनुरोध की तारीख: $date';
  }

  @override
  String get renewalSendFailed => 'अनुरोध नहीं भेजा जा सका — फिर से कोशिश करें';

  @override
  String get renewalSending => 'भेजा जा रहा है…';

  @override
  String get renewalStatusAcknowledged => 'देख लिया गया';

  @override
  String get renewalStatusPending => 'लंबित';

  @override
  String get renewalTitle => 'नवीनीकरण';

  @override
  String get staleEarlier =>
      'पहले का सहेजा हुआ डेटा दिखाया जा रहा है — अपना कनेक्शन जाँचें';

  @override
  String staleSince(String when) {
    return '$when का सहेजा हुआ डेटा दिखाया जा रहा है — अपना कनेक्शन जाँचें';
  }

  @override
  String get vehiclesAdd => 'जोड़ें';

  @override
  String get vehiclesAddFailed => 'जोड़ा नहीं जा सका — फिर से कोशिश करें';

  @override
  String get vehiclesAddRow => 'वाहन जोड़ें';

  @override
  String get vehiclesAddTitle => 'वाहन जोड़ें';

  @override
  String get vehiclesAdding => 'जोड़ा जा रहा है…';

  @override
  String get vehiclesColorOptional => 'रंग (वैकल्पिक)';

  @override
  String get vehiclesEmpty =>
      'अभी कोई वाहन नहीं — जोड़ने के लिए नीचे \"वाहन जोड़ें\" दबाएँ।';

  @override
  String get vehiclesEnterPlate => 'गाड़ी का नंबर डालें';

  @override
  String get vehiclesLoadFailed =>
      'आपके वाहन लोड नहीं हो सके — फिर से कोशिश करें';

  @override
  String get vehiclesMenuDelete => 'हटाएँ…';

  @override
  String get vehiclesMenuStop => 'पार्किंग बंद करें…';

  @override
  String get vehiclesMenuWithdraw => 'अनुरोध वापस लें…';

  @override
  String get vehiclesNoSpace => 'कोई पार्किंग जगह खाली नहीं';

  @override
  String get vehiclesParking => 'पार्किंग';

  @override
  String vehiclesParkingDeclined(String reason) {
    return 'पार्किंग अस्वीकृत: $reason';
  }

  @override
  String vehiclesParkingFrom(String date) {
    return '$date से पार्किंग';
  }

  @override
  String get vehiclesParkingLoadFailed =>
      'पार्किंग की जानकारी लोड नहीं हो सकी। फिर से कोशिश के लिए नीचे खींचें।';

  @override
  String get vehiclesParkingRequested =>
      'पार्किंग का अनुरोध भेजा · हॉस्टल के जवाब का इंतज़ार';

  @override
  String vehiclesParkingUntil(String date) {
    return '$date तक पार्किंग';
  }

  @override
  String get vehiclesPlateNumber => 'गाड़ी का नंबर';

  @override
  String get vehiclesPriceFree => 'मुफ़्त';

  @override
  String vehiclesPriceMonthly(String price) {
    return '$price प्रति माह';
  }

  @override
  String get vehiclesRemove => 'हटाएँ';

  @override
  String vehiclesRemoveBody(String plate) {
    return '\"$plate\" हमेशा के लिए हटा दिया जाएगा। इसे वापस नहीं लाया जा सकता।';
  }

  @override
  String get vehiclesRemoveFailed => 'हटाया नहीं जा सका — फिर से कोशिश करें';

  @override
  String get vehiclesRemoveTitle => 'वाहन हटाएँ?';

  @override
  String get vehiclesRequestBodyFree =>
      'मुफ़्त। हॉस्टल की मंज़ूरी के बाद शुरू होगी।';

  @override
  String vehiclesRequestBodyPaid(String price) {
    return '$price प्रति माह, आपके किराये के बिल में जुड़ेगा। हॉस्टल की मंज़ूरी के बाद शुरू होगी।';
  }

  @override
  String get vehiclesRequestParkingFree => 'पार्किंग माँगें · मुफ़्त';

  @override
  String vehiclesRequestParkingPaid(String price) {
    return 'पार्किंग माँगें · $price प्रति माह';
  }

  @override
  String get vehiclesRequestTitle => 'पार्किंग का अनुरोध करें?';

  @override
  String get vehiclesSendFailed => 'भेजा नहीं जा सका — फिर से कोशिश करें';

  @override
  String get vehiclesSendRequest => 'अनुरोध भेजें';

  @override
  String vehiclesSpace(String space) {
    return 'जगह $space';
  }

  @override
  String vehiclesStopBody(String date) {
    return '$date तक जगह आपकी रहेगी और तब तक का भुगतान करना होगा। इस्तेमाल न किए गए दिनों का पैसा वापस नहीं होगा।';
  }

  @override
  String get vehiclesStopNotStarted =>
      'आपकी पार्किंग शुरू नहीं हुई है, इसलिए कोई शुल्क नहीं लगेगा।';

  @override
  String get vehiclesStopParking => 'पार्किंग बंद करें';

  @override
  String get vehiclesStopTitle => 'पार्किंग बंद करें?';

  @override
  String get vehiclesTitle => 'वाहन';

  @override
  String get vehiclesType => 'प्रकार';

  @override
  String get vehiclesTypeBike => 'बाइक';

  @override
  String get vehiclesTypeCar => 'कार';

  @override
  String get vehiclesTypeOther => 'अन्य';

  @override
  String get vehiclesWithdraw => 'वापस लें';

  @override
  String vehiclesWithdrawBody(String plate) {
    return '$plate के लिए आपका अनुरोध अब हॉस्टल को नहीं दिखेगा।';
  }

  @override
  String get vehiclesWithdrawFirst => 'पहले पार्किंग का अनुरोध वापस लें।';

  @override
  String get vehiclesWithdrawTitle => 'अनुरोध वापस लें?';
}
