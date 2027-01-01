// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Telugu (`te`).
class AppLocalizationsTe extends AppLocalizations {
  AppLocalizationsTe([String locale = 'te']) : super(locale);

  @override
  String get amenitiesActionFailed => 'అది జరగలేదు. మళ్లీ ప్రయత్నించండి';

  @override
  String get amenitiesAfternoon => 'మధ్యాహ్నం';

  @override
  String get amenitiesAlreadyOnBill => 'ఇది ఇప్పటికే మీ బిల్లులో ఉంది.';

  @override
  String get amenitiesAskForADropOff => 'ఇవ్వడానికి కోరండి';

  @override
  String get amenitiesAskForDropOff => 'ఇవ్వడానికి కోరండి';

  @override
  String get amenitiesAsked =>
      'అభ్యర్థన పంపాం. మీ వస్తువులను కౌంటర్‌కు తీసుకెళ్లండి.';

  @override
  String get amenitiesBook => 'బుక్ చేయండి';

  @override
  String get amenitiesBookFailed => 'బుక్ చేయలేకపోయాం. మళ్లీ ప్రయత్నించండి';

  @override
  String amenitiesBookFor(String price) {
    return '$priceకి బుక్ చేయండి';
  }

  @override
  String get amenitiesBookTimeHeading => 'సమయం బుక్ చేయండి';

  @override
  String get amenitiesBooked => 'బుక్ అయింది';

  @override
  String get amenitiesBooking => 'బుక్ అవుతోంది…';

  @override
  String get amenitiesBookingCancelled => 'బుకింగ్ రద్దయింది';

  @override
  String get amenitiesCameraFailed =>
      'కెమెరా తెరుచుకోలేదు. మీ స్లాట్ వాడినట్లు గుర్తించమని హాస్టల్‌ను అడగండి.';

  @override
  String get amenitiesCameraPermission =>
      'కోడ్ చదవడానికి Pavioకి కెమెరా కావాలి. మీ ఫోన్ సెట్టింగ్‌లలో అనుమతించండి.';

  @override
  String get amenitiesCancelBooking => 'బుకింగ్ రద్దు చేయండి';

  @override
  String get amenitiesCancelBookingTitle => 'ఈ బుకింగ్‌ను రద్దు చేయాలా?';

  @override
  String get amenitiesCancelRequest => 'అభ్యర్థన రద్దు చేయండి';

  @override
  String get amenitiesCancelRequestTitle => 'ఈ అభ్యర్థనను రద్దు చేయాలా?';

  @override
  String get amenitiesCancelled => 'రద్దయింది';

  @override
  String get amenitiesCodeFailed => 'కోడ్ రాలేదు. మీ కనెక్షన్‌ను తనిఖీ చేయండి';

  @override
  String get amenitiesCodeHint => 'దీన్ని కౌంటర్‌లో చూపించండి.';

  @override
  String amenitiesCodeSemantics(String digits) {
    return 'కోడ్ $digits';
  }

  @override
  String get amenitiesCollected => 'తీసుకున్నారు';

  @override
  String amenitiesCollectedOn(String date) {
    return '$dateన తీసుకున్నారు';
  }

  @override
  String amenitiesCredited(String amount) {
    return '$amount మీ ఖాతాలో జమ చేయబడింది.';
  }

  @override
  String get amenitiesDayToday => 'ఈ రోజు';

  @override
  String get amenitiesDayTomorrow => 'రేపు';

  @override
  String amenitiesDayUntil(String day, String time) {
    return '$day, $time వరకు';
  }

  @override
  String amenitiesDropOffAbout(String day, int count) {
    return '$day ఇవ్వండి, వస్తువులు సుమారు $count';
  }

  @override
  String get amenitiesDropOffOn => 'ఇచ్చే రోజు';

  @override
  String amenitiesDurationDays(int days) {
    return '$days రోజులు';
  }

  @override
  String amenitiesDurationHours(int hours) {
    return '$hours గం';
  }

  @override
  String amenitiesDurationHoursMinutes(int hours, int minutes) {
    return '$hours గం $minutes నిమి';
  }

  @override
  String amenitiesDurationMinutes(int minutes) {
    return '$minutes నిమి';
  }

  @override
  String get amenitiesEvening => 'సాయంత్రం';

  @override
  String get amenitiesFewer => 'తగ్గించండి';

  @override
  String get amenitiesFree => 'ఉచితం';

  @override
  String amenitiesFreeLeftThisMonth(int count) {
    return 'ఈ నెలలో మిగిలిన ఉచితాలు: $count';
  }

  @override
  String get amenitiesHowManyThings => 'సుమారు ఎన్ని వస్తువులు';

  @override
  String amenitiesInUseUntil(String time) {
    return '$time వరకు వాడుకలో';
  }

  @override
  String get amenitiesKeepIt => 'అలాగే ఉంచండి';

  @override
  String get amenitiesLast30Days => 'గత 30 రోజులు';

  @override
  String amenitiesLateCancelBody(String fee) {
    return 'రద్దు చేయడానికి ఆలస్యమైంది: $fee రుసుము మీ తదుపరి బిల్లులో చేరుతుంది.';
  }

  @override
  String get amenitiesLaundryHeading => 'లాండ్రీ మరియు ఇస్త్రీ';

  @override
  String get amenitiesLimitSemantics => 'అదనపు వాటి పరిమితిలో వాడినది';

  @override
  String amenitiesLimitUsed(String owed, String limit) {
    return 'అదనపు వాటి కోసం ఉన్న $limit పరిమితిలో $owed వాడుకలో ఉంది';
  }

  @override
  String amenitiesLineBag(String quantity, String name) {
    return '$quantity బ్యాగ్ $name';
  }

  @override
  String amenitiesLineBags(String quantity, String name) {
    return '$quantity బ్యాగ్‌లు $name';
  }

  @override
  String amenitiesLineKg(String quantity, String name) {
    return '$quantity కిలోల $name';
  }

  @override
  String get amenitiesLoadFailed =>
      'లోడ్ చేయలేకపోయాం. మళ్లీ ప్రయత్నించడానికి కిందికి లాగండి';

  @override
  String amenitiesMinutesLeftToScan(int minutes) {
    return 'స్కాన్ చేయడానికి $minutes నిమి మిగిలింది';
  }

  @override
  String get amenitiesMore => 'పెంచండి';

  @override
  String get amenitiesMorning => 'ఉదయం';

  @override
  String get amenitiesMyCode => 'నా కోడ్';

  @override
  String get amenitiesNewCodeEveryTwoMinutes =>
      'ప్రతి రెండు నిమిషాలకు కొత్త కోడ్ దానంతట అదే వస్తుంది.';

  @override
  String amenitiesNextFreeToday(String time) {
    return 'ఈ రోజు తదుపరి ఖాళీ సమయం: $time';
  }

  @override
  String get amenitiesNoCharge => 'ఎటువంటి రుసుము లేదు.';

  @override
  String get amenitiesNoDayOpen => 'ప్రస్తుతం ఏ రోజూ అందుబాటులో లేదు.';

  @override
  String get amenitiesNoTimesLeft => 'ఈ రోజున సమయాలు మిగలలేదు';

  @override
  String get amenitiesNotNow => 'ఇప్పుడు వద్దు';

  @override
  String get amenitiesNotOpenYet => 'బుకింగ్ ఇంకా మొదలుకాలేదు';

  @override
  String get amenitiesNoteLabel => 'ఏదైనా చెప్పాలంటే (ఐచ్ఛికం)';

  @override
  String get amenitiesNothingLeftToday =>
      'ఈ రోజు ఖాళీ లేదు. రాబోయే రోజులు చూడండి.';

  @override
  String get amenitiesNothingToBook => 'బుక్ చేయడానికి ఇంకా ఏమీ లేదు.';

  @override
  String get amenitiesPayWhatCounted =>
      'కౌంటర్‌లో లెక్కించిన వాటికి, మీ తదుపరి బిల్లులో చెల్లిస్తారు.';

  @override
  String amenitiesPriceEach(String price) {
    return 'ఒక్కోదానికి $price';
  }

  @override
  String amenitiesPriceFrom(String price) {
    return '$price నుండి';
  }

  @override
  String amenitiesPriceOnStart(String price) {
    return 'మీరు మొదలుపెట్టినప్పుడు $price మీ తదుపరి బిల్లులో చేరుతుంది.';
  }

  @override
  String amenitiesPricePerBag(String price) {
    return 'ఒక్కో బ్యాగుకు $price';
  }

  @override
  String amenitiesPricePerKg(String price) {
    return 'కిలోకు $price';
  }

  @override
  String amenitiesReadyAboutAfterDropOff(int hours) {
    return 'ఇచ్చిన సుమారు $hours గంటల్లో సిద్ధం';
  }

  @override
  String amenitiesReadyAboutAfterYouDropOff(int hours) {
    return 'మీరు ఇచ్చిన సుమారు $hours గంటల్లో సిద్ధమవుతుంది.';
  }

  @override
  String amenitiesReadyBy(String day, String time) {
    return '$day, $time కల్లా సిద్ధం';
  }

  @override
  String get amenitiesReadyToCollect =>
      'తీసుకోవడానికి సిద్ధం. కౌంటర్‌లో మీ కోడ్ చూపించండి.';

  @override
  String amenitiesReply(String note) {
    return 'సమాధానం: $note';
  }

  @override
  String get amenitiesReportExample => 'ఉదాహరణకు, ఒక చొక్కా కనిపించడం లేదు';

  @override
  String get amenitiesReportProblem => 'సమస్యను తెలియజేయండి';

  @override
  String get amenitiesReportSent => 'కౌంటర్‌కు పంపబడింది';

  @override
  String get amenitiesRequestCancelled => 'అభ్యర్థన రద్దయింది';

  @override
  String amenitiesRuleCancel(int minutes, String fee) {
    return '$minutes నిమిషాల ముందు వరకు ఉచితంగా రద్దు చేయవచ్చు. ఆ తర్వాత రుసుము $fee.';
  }

  @override
  String get amenitiesRuleNoCharge => 'ఈ సమయానికి రుసుము లేదు.';

  @override
  String amenitiesRulePrice(String price) {
    return 'మీరు మొదలుపెట్టాక $price మీ తదుపరి బిల్లులో చేరుతుంది.';
  }

  @override
  String amenitiesRuleScan(int minutes) {
    return 'మొదలైన $minutes నిమిషాలలోపు యంత్రంపై ఉన్న కోడ్‌ను స్కాన్ చేయండి, లేదంటే ఆ సమయం విడుదల అవుతుంది.';
  }

  @override
  String amenitiesRuleScanFee(int minutes, String fee) {
    return 'మొదలైన $minutes నిమిషాలలోపు యంత్రంపై ఉన్న కోడ్‌ను స్కాన్ చేయండి, లేదంటే ఆ సమయం విడుదలై $fee రుసుము పడుతుంది.';
  }

  @override
  String get amenitiesScanAMachine => 'యంత్రాన్ని స్కాన్ చేయండి';

  @override
  String get amenitiesScanTimePassed => 'స్కాన్ చేసే సమయం ముగిసింది';

  @override
  String get amenitiesScanTitle => 'యంత్రాన్ని స్కాన్ చేయండి';

  @override
  String get amenitiesScanToStart => 'మొదలుపెట్టడానికి స్కాన్ చేయండి';

  @override
  String get amenitiesSend => 'పంపండి';

  @override
  String get amenitiesSending => 'పంపుతోంది…';

  @override
  String get amenitiesShowMyCode => 'నా కోడ్ చూపండి';

  @override
  String amenitiesSlotFree(int count) {
    return '$count ఖాళీ';
  }

  @override
  String get amenitiesSlotFull => 'నిండింది';

  @override
  String get amenitiesSlotYours => 'మీది';

  @override
  String get amenitiesSlotsLoadFailed =>
      'సమయాలు లోడ్ కాలేదు. మళ్లీ ప్రయత్నించండి';

  @override
  String amenitiesSlotsNoCharge(String length) {
    return 'రుసుము లేదు. ప్రతి సమయం $length.';
  }

  @override
  String amenitiesSlotsPrice(String price, String length) {
    return 'ఒక్కోసారి $price, తదుపరి బిల్లులో చేరుతుంది. ఒక్కోటి $length.';
  }

  @override
  String amenitiesStartedOn(String unit) {
    return '$unit లో మొదలైంది';
  }

  @override
  String amenitiesStartsIn(String length) {
    return '$lengthలో మొదలవుతుంది';
  }

  @override
  String get amenitiesStatusCancelledLate => 'ఆలస్యంగా రద్దయింది';

  @override
  String get amenitiesStatusMissed => 'తప్పింది';

  @override
  String get amenitiesStatusUsed => 'వాడారు';

  @override
  String get amenitiesStepAsked => 'కోరారు';

  @override
  String get amenitiesStepReady => 'సిద్ధం';

  @override
  String amenitiesStepSemantics(String name, int step, int total) {
    return '$name, దశ $step/$total';
  }

  @override
  String get amenitiesStepWithStaff => 'సిబ్బంది వద్ద';

  @override
  String amenitiesStripSemantics(int free, int total) {
    return 'ఈ రోజు $total సమయాల్లో $free ఖాళీ';
  }

  @override
  String get amenitiesTimeLeftToScan => 'స్కాన్ చేయడానికి మిగిలిన సమయం';

  @override
  String get amenitiesTimeUntilNewCode => 'కొత్త కోడ్ వచ్చే వరకు సమయం';

  @override
  String get amenitiesTitle => 'సౌకర్యాలు';

  @override
  String get amenitiesTomorrow => 'రేపు';

  @override
  String get amenitiesTryAgain => 'మళ్లీ ప్రయత్నించండి';

  @override
  String amenitiesUntilDate(String time, String date) {
    return '$time వరకు, $date';
  }

  @override
  String get amenitiesWaitingAnswer => 'సమాధానం కోసం వేచి ఉంది.';

  @override
  String get amenitiesWhatIsWrong => 'సమస్య ఏమిటి?';

  @override
  String amenitiesYouReported(String message) {
    return 'మీరు తెలిపింది: $message';
  }

  @override
  String get amenitiesYourQrCode => 'మీ QR కోడ్';

  @override
  String get authBirthdate => 'పుట్టిన తేదీ (ఐచ్ఛికం)';

  @override
  String get authBirthdateFormat => 'నెల/రోజు/సంవత్సరం';

  @override
  String get authConfirmNewPassword => 'కొత్త పాస్‌వర్డ్‌ను నిర్ధారించండి';

  @override
  String get authCreateAccount => 'ఖాతా సృష్టించండి';

  @override
  String get authCreateAccountLink => 'Pavio కు కొత్తవారా? ఖాతా సృష్టించండి';

  @override
  String get authCreateAccountTitle => 'ఖాతా సృష్టించండి';

  @override
  String get authCreating => 'సృష్టిస్తోంది…';

  @override
  String get authEmail => 'ఇమెయిల్';

  @override
  String get authEnterEmailPassword => 'మీ ఇమెయిల్, పాస్‌వర్డ్ నమోదు చేయండి';

  @override
  String get authEnterFirstName => 'మీ మొదటి పేరు నమోదు చేయండి';

  @override
  String get authEnterLastName => 'మీ ఇంటి పేరు నమోదు చేయండి';

  @override
  String get authEnterPasswordHint => 'మీ పాస్‌వర్డ్ నమోదు చేయండి';

  @override
  String get authEnterResetCode => 'ఇమెయిల్‌లో వచ్చిన రీసెట్ కోడ్ నమోదు చేయండి';

  @override
  String get authFirstName => 'మొదటి పేరు';

  @override
  String get authFirstNameExample => 'జాన్';

  @override
  String get authForgotIntro =>
      'మీరు సైన్ అప్ చేసిన ఇమెయిల్ నమోదు చేయండి. దానికి ఖాతా ఉంటే, రీసెట్ కోడ్ పంపుతాము.';

  @override
  String get authForgotPasswordLink => 'పాస్‌వర్డ్ మర్చిపోయారా?';

  @override
  String get authForgotPasswordTitle => 'మర్చిపోయిన పాస్‌వర్డ్';

  @override
  String get authHaveAccount => 'ఇప్పటికే ఖాతా ఉందా?';

  @override
  String get authInvalidEmail => 'సరైన ఇమెయిల్ చిరునామా నమోదు చేయండి';

  @override
  String get authInvalidResetCode =>
      'ఈ కోడ్ చెల్లదు లేదా గడువు ముగిసింది — కొత్తది కోరండి';

  @override
  String get authLastName => 'ఇంటి పేరు';

  @override
  String get authLastNameExample => 'స్మిత్';

  @override
  String get authLeaseEmail => 'అద్దె ఒప్పందంలోని ఇమెయిల్';

  @override
  String get authLeaseEmailNote =>
      'గమనిక: మీ అద్దె ఒప్పందంతో ముడిపడిన ఇమెయిల్ చిరునామానే మీరు ఉపయోగించాలి.';

  @override
  String get authLeaseEmailWhy =>
      'దీని ద్వారానే మిమ్మల్ని మీ ప్రాపర్టీకి కలుపుతాము. దరఖాస్తు చేసేటప్పుడు ఏ ఇమెయిల్ చిరునామా ఇచ్చారో గుర్తులేకపోతే, దయచేసి మీ ప్రాపర్టీ మేనేజర్‌ను సంప్రదించండి.';

  @override
  String get authLogIn => 'సైన్ ఇన్ చేయండి';

  @override
  String get authLogInLink => 'సైన్ ఇన్ చేయండి';

  @override
  String get authLoggingIn => 'సైన్ ఇన్ అవుతోంది…';

  @override
  String get authLoginSubtitle =>
      'అద్దె చెల్లించడానికి, ఫిర్యాదులు చేయడానికి, మీ బస విషయాలు చూసుకోవడానికి సైన్ ఇన్ చేయండి.';

  @override
  String get authNetworkError =>
      'నెట్‌వర్క్ లోపం — మీ కనెక్షన్ తనిఖీ చేసి మళ్లీ ప్రయత్నించండి';

  @override
  String get authNewPassword => 'కొత్త పాస్‌వర్డ్';

  @override
  String get authNewPasswordHint => 'కొత్త పాస్‌వర్డ్ నమోదు చేయండి';

  @override
  String get authPassword => 'పాస్‌వర్డ్';

  @override
  String get authPasswordHint => 'మీ పాస్‌వర్డ్';

  @override
  String get authPasswordMismatch => 'పాస్‌వర్డ్‌లు సరిపోలడం లేదు';

  @override
  String get authPasswordResetDone =>
      'పాస్‌వర్డ్ మారింది — కొత్త పాస్‌వర్డ్‌తో సైన్ ఇన్ చేయండి';

  @override
  String get authPasswordRules =>
      'కనీసం 8 అక్షరాలు, 1 ఇంగ్లీష్ చిన్న అక్షరం, 1 ఇంగ్లీష్ పెద్ద అక్షరం, 1 అంకె, 1 ప్రత్యేక గుర్తు';

  @override
  String get authReenterPasswordHint => 'కొత్త పాస్‌వర్డ్ మళ్లీ ఇవ్వండి';

  @override
  String get authResetCode => 'రీసెట్ కోడ్';

  @override
  String get authResetCodeHint => 'ఇమెయిల్‌లోని కోడ్‌ను పేస్ట్ చేయండి';

  @override
  String get authResetCodeSent => 'ఆ ఇమెయిల్‌కు ఖాతా ఉంటే, రీసెట్ కోడ్ పంపాము.';

  @override
  String get authResetIntro =>
      'మేము ఇమెయిల్ చేసిన కోడ్‌ను, మీ కొత్త పాస్‌వర్డ్‌ను నమోదు చేయండి.';

  @override
  String get authResetPassword => 'పాస్‌వర్డ్ రీసెట్ చేయండి';

  @override
  String get authResetting => 'రీసెట్ అవుతోంది…';

  @override
  String get authSendResetCode => 'రీసెట్ కోడ్ పంపండి';

  @override
  String get authSending => 'పంపుతోంది…';

  @override
  String get authWeakPassword => 'పాస్‌వర్డ్ కింద ఉన్న నిబంధనలకు సరిపోవడం లేదు';

  @override
  String get authWelcomeBack => 'మళ్లీ స్వాగతం';

  @override
  String get commonCancel => 'రద్దు చేయండి';

  @override
  String get commonClose => 'మూసివేయండి';

  @override
  String commonDaysAgo(int days) {
    return '$days రోజుల క్రితం';
  }

  @override
  String get commonHidePassword => 'పాస్‌వర్డ్ దాచండి';

  @override
  String get commonRequestFailed => 'అభ్యర్థన విఫలమైంది';

  @override
  String get commonRetry => 'మళ్లీ ప్రయత్నించండి';

  @override
  String get commonSave => 'సేవ్ చేయండి';

  @override
  String get commonShowPassword => 'పాస్‌వర్డ్ చూపించండి';

  @override
  String get commonToday => 'ఈ రోజు';

  @override
  String get commonYesterday => 'నిన్న';

  @override
  String get complaintsAddUpdate => 'అప్‌డేట్ రాయండి…';

  @override
  String get complaintsCategoryCleaning => 'శుభ్రత';

  @override
  String get complaintsCategoryElectrical => 'విద్యుత్';

  @override
  String get complaintsCategoryFurniture => 'ఫర్నిచర్';

  @override
  String get complaintsCategoryInternet => 'ఇంటర్నెట్';

  @override
  String get complaintsCategoryLabel => 'వర్గం';

  @override
  String get complaintsCategoryNoise => 'శబ్దం';

  @override
  String get complaintsCategoryOther => 'ఇతరం';

  @override
  String get complaintsCategoryPlumbing => 'ప్లంబింగ్';

  @override
  String complaintsCategoryRoom(String category, String room) {
    return '$category · గది $room';
  }

  @override
  String get complaintsDescribeIssue => 'సమస్యను వివరించండి';

  @override
  String get complaintsDescription => 'వివరణ';

  @override
  String get complaintsEmptyOpen =>
      'తెరిచిన ఫిర్యాదులు లేవు — ఫిర్యాదు చేయడానికి \"కొత్త ఫిర్యాదు\" నొక్కండి.';

  @override
  String get complaintsEmptyResolved => 'ఇంకా పరిష్కరించిన ఫిర్యాదులు లేవు.';

  @override
  String get complaintsLoadFailed =>
      'మీ ఫిర్యాదులు లోడ్ కాలేదు — మళ్లీ ప్రయత్నించండి';

  @override
  String get complaintsNewRequest => 'కొత్త ఫిర్యాదు';

  @override
  String get complaintsNoReply => 'ఇంకా సమాధానం రాలేదు';

  @override
  String get complaintsNoUpdates =>
      'ఇంకా అప్‌డేట్‌లు లేవు — మీ ప్రాపర్టీ మేనేజర్ ఇక్కడ సమాధానం ఇస్తారు.';

  @override
  String complaintsOpenTab(int count) {
    return 'తెరిచినవి · $count';
  }

  @override
  String get complaintsPropertyManager => 'ప్రాపర్టీ మేనేజర్';

  @override
  String complaintsResolvedTab(int count) {
    return 'పరిష్కరించినవి · $count';
  }

  @override
  String get complaintsSendFailed => 'పంపలేకపోయాం — మళ్లీ ప్రయత్నించండి';

  @override
  String get complaintsStatusInProgress => 'పని జరుగుతోంది';

  @override
  String get complaintsStatusOpen => 'తెరిచి ఉంది';

  @override
  String get complaintsStatusResolved => 'పరిష్కరించబడింది';

  @override
  String get complaintsSubmit => 'సమర్పించండి';

  @override
  String get complaintsSubmitFailed => 'సమర్పించలేకపోయాం — మళ్లీ ప్రయత్నించండి';

  @override
  String get complaintsSubmitting => 'సమర్పిస్తోంది…';

  @override
  String get complaintsTitle => 'ఫిర్యాదులు';

  @override
  String get complaintsUpdatesLoadFailed =>
      'అప్‌డేట్‌లు లోడ్ కాలేదు — మళ్లీ ప్రయత్నించండి';

  @override
  String get complaintsYou => 'మీరు';

  @override
  String get contactsCall => 'కాల్ చేయండి';

  @override
  String get contactsEmpty => 'ఇంకా కాంటాక్ట్‌లు లేవు';

  @override
  String get contactsLoadFailed =>
      'మీ ప్రాపర్టీ కాంటాక్ట్‌లు లోడ్ కాలేదు — మళ్లీ ప్రయత్నించండి';

  @override
  String contactsNoEmailApp(String email) {
    return 'ఇమెయిల్ యాప్ లేదు — నేరుగా $email కు రాయండి';
  }

  @override
  String contactsNoPhoneApp(String phone) {
    return 'ఫోన్ యాప్ లేదు — నేరుగా $phone కు కాల్ చేయండి';
  }

  @override
  String get contactsRoleManager => 'ప్రాపర్టీ మేనేజర్';

  @override
  String get contactsRoleOwner => 'యజమాని';

  @override
  String get contactsTitle => 'కాంటాక్ట్‌లు';

  @override
  String get documentsDelete => 'తొలగించండి…';

  @override
  String get documentsDownload => 'డౌన్‌లోడ్';

  @override
  String get documentsEmpty =>
      'ఇంకా పత్రాలు లేవు — గుర్తింపు పత్రం లేదా మరో పత్రం జోడించడానికి \"పత్రాన్ని అప్‌లోడ్ చేయండి\" నొక్కండి.';

  @override
  String get documentsLoadFailed =>
      'మీ పత్రాలు లోడ్ కాలేదు — మళ్లీ ప్రయత్నించండి';

  @override
  String get documentsOpenFailed => 'తెరవలేకపోయాం — మళ్లీ ప్రయత్నించండి';

  @override
  String get documentsRejected => 'తిరస్కరించబడింది';

  @override
  String documentsRejectedWithNote(String note) {
    return 'తిరస్కరించబడింది — $note';
  }

  @override
  String get documentsRemove => 'తీసివేయండి';

  @override
  String documentsRemoveBody(String name) {
    return '\"$name\" శాశ్వతంగా తీసివేయబడుతుంది. దీన్ని వెనక్కి తీసుకోలేరు.';
  }

  @override
  String get documentsRemoveTitle => 'పత్రాన్ని తీసివేయాలా?';

  @override
  String get documentsShare => 'షేర్ చేయండి';

  @override
  String get documentsShareFailed => 'షేర్ కాలేదు — మళ్లీ ప్రయత్నించండి';

  @override
  String get documentsTitle => 'పత్రాలు';

  @override
  String get documentsUpload => 'పత్రాన్ని అప్‌లోడ్ చేయండి';

  @override
  String get documentsUploadFailed => 'అప్‌లోడ్ కాలేదు — మళ్లీ ప్రయత్నించండి';

  @override
  String get documentsUploading => 'అప్‌లోడ్ అవుతోంది…';

  @override
  String get documentsVisibility =>
      'మీరు అప్‌లోడ్ చేసే పత్రాలు మీ ప్రాపర్టీ మేనేజర్‌కు కనిపిస్తాయి.';

  @override
  String get foodAwayDays => 'మీరు లేని రోజులు';

  @override
  String get foodFirstDayAway => 'మీరు లేని మొదటి రోజు';

  @override
  String get foodLastDayAway => 'మీరు లేని చివరి రోజు';

  @override
  String get foodNotPaused => 'భోజనం నిలిపివేయలేదు';

  @override
  String foodCancelItemTitle(String item) {
    return '$item రద్దు చేయాలా?';
  }

  @override
  String get foodCancelOrder => 'ఆర్డర్ రద్దు చేయండి';

  @override
  String get foodCancelPause => 'విరామం రద్దు చేయండి';

  @override
  String get foodCannotLeave => 'మీరు ఈ ప్లాన్ నుండి వైదొలగలేరు.';

  @override
  String foodChangeUntil(String when) {
    return '$when వరకు మార్చవచ్చు';
  }

  @override
  String get foodChooseItem => 'ఒక పదార్థాన్ని ఎంచుకోండి';

  @override
  String get foodClosedForChanges => 'ఇక మార్పులు చేయలేరు';

  @override
  String get foodCodeHint => 'మీరు ఆహారం తీసుకునే చోట దీన్ని చూపించండి.';

  @override
  String foodCutoffWhen(String time, String day) {
    return '$day $time';
  }

  @override
  String foodDayRange(String start, String end) {
    return '$start నుండి $end వరకు';
  }

  @override
  String get foodEatAfterAll => 'భోజనం కావాలి';

  @override
  String get foodEndPause => 'విరామం ముగించండి';

  @override
  String foodEndsOn(String date) {
    return '$dateన ముగుస్తుంది';
  }

  @override
  String get foodEveryoneOnPlan => 'ఇక్కడ అందరూ ఈ ప్లాన్‌లోనే ఉన్నారు.';

  @override
  String foodExtraWith(String meal, String day) {
    return '$day $mealతో అదనంగా';
  }

  @override
  String foodGoesOnInvoice(String when) {
    return 'మీ తదుపరి బిల్లులో చేరుతుంది. $when వరకు రద్దు చేయవచ్చు.';
  }

  @override
  String get foodJoinAgain => 'మళ్లీ చేరండి';

  @override
  String foodJoinBody(String price, String date) {
    return 'నెలకు $price, మీ అద్దెతో పాటు బిల్లు అవుతుంది. ఇది $dateన మొదలవుతుంది, అప్పటి నుండి ఉన్న రోజులకే మీరు చెల్లిస్తారు.';
  }

  @override
  String foodJoinNamed(String name) {
    return '$nameలో చేరండి';
  }

  @override
  String get foodJoinPlan => 'ప్లాన్‌లో చేరండి';

  @override
  String foodJoinTitle(String name) {
    return '$nameలో చేరాలా?';
  }

  @override
  String get foodLeaveBody =>
      'ఇప్పటికే వండుతున్న భోజనం అందుతుంది. మీరు చెల్లించి, తినని రోజుల మొత్తం తదుపరి బిల్లు నుండి తగ్గుతుంది.';

  @override
  String get foodLeavePlan => 'ప్లాన్ వదిలేయండి';

  @override
  String get foodLeaveThePlan => 'ప్లాన్ వదిలేయండి';

  @override
  String foodLeaveTitle(String name) {
    return '$name నుండి వైదొలగాలా?';
  }

  @override
  String get foodLeft => 'మీరు ప్లాన్ నుండి వైదొలిగారు';

  @override
  String foodLeftCount(int count) {
    return '$count మిగిలాయి';
  }

  @override
  String foodListAnd(String rest, String last) {
    return '$rest మరియు $last';
  }

  @override
  String foodMealBackOn(String meal, String day) {
    return '$day $meal మళ్లీ ఉంది';
  }

  @override
  String get foodMealPlans => 'భోజన ప్లాన్‌లు';

  @override
  String foodMealSkipped(String meal, String day) {
    return '$day $meal దాటవేశారు';
  }

  @override
  String foodMealSkippedCredit(String meal, String day, String amount) {
    return '$day $meal దాటవేశారు. తదుపరి బిల్లు నుండి $amount తగ్గుతుంది';
  }

  @override
  String foodMealsEveryDay(String meals) {
    return '$meals, ప్రతి రోజు';
  }

  @override
  String foodMealsPaused(String days) {
    return '$days భోజనం నిలిపివేశారు';
  }

  @override
  String get foodMenuNotSet => 'మెనూ ఇంకా పెట్టలేదు';

  @override
  String get foodNoMealsHere => 'ఇక్కడ ఇంకా భోజనం అందించడం లేదు.';

  @override
  String get foodNonVegetarian => 'మాంసాహారం';

  @override
  String get foodOneLess => 'ఒకటి తగ్గించండి';

  @override
  String get foodOneMore => 'ఒకటి పెంచండి';

  @override
  String get foodOrderCancelled => 'ఆర్డర్ రద్దయింది';

  @override
  String get foodOrderExtra => 'అదనంగా ఆర్డర్ చేయండి';

  @override
  String get foodOrderFailed =>
      'ఆర్డర్ చేయలేకపోయాం. కనెక్షన్ తనిఖీ చేసి మళ్లీ ప్రయత్నించండి';

  @override
  String foodOrderFor(String price) {
    return '$priceకి ఆర్డర్ చేయండి';
  }

  @override
  String get foodOrdered => 'ఆర్డర్ అయింది';

  @override
  String get foodOrdering => 'ఆర్డర్ అవుతోంది…';

  @override
  String get foodPause => 'నిలిపివేయండి';

  @override
  String get foodPauseEnded => 'విరామం ముగిసింది';

  @override
  String get foodPauseSomeDays => 'కొన్ని రోజులు నిలిపివేయండి';

  @override
  String foodPausedRange(String days) {
    return '$days నిలిపివేశారు';
  }

  @override
  String foodPricePerMonth(String price) {
    return 'నెలకు $price';
  }

  @override
  String get foodRemindMe => 'భోజనం ఆర్డర్ గడువు ముగిసే ముందు గుర్తు చేయండి';

  @override
  String get foodRemindersOff => 'రిమైండర్‌లు ఆఫ్ అయ్యాయి';

  @override
  String get foodRemindersOn => 'రిమైండర్‌లు ఆన్ అయ్యాయి';

  @override
  String get foodSkipAllowed => 'మీరు భోజనాలను దాటవేయవచ్చు.';

  @override
  String foodSkipAllowedLimited(int count) {
    return 'మీరు నెలకు గరిష్ఠంగా $count సార్లు భోజనాలను దాటవేయవచ్చు.';
  }

  @override
  String foodSkipCredit(String amount) {
    return 'ఒక భోజనం దాటవేస్తే $amount తిరిగి వస్తుంది.';
  }

  @override
  String foodSkipCreditLimited(String amount, int count) {
    return 'ఒక భోజనం దాటవేస్తే $amount తిరిగి వస్తుంది, నెలకు గరిష్ఠంగా $count సార్లు.';
  }

  @override
  String get foodSkipThisMeal => 'ఈ భోజనం దాటవేయండి';

  @override
  String foodSkippedThisPeriod(int used) {
    return 'ఈ బిల్లింగ్ కాలంలో $used దాటవేశారు';
  }

  @override
  String foodSkipsUsed(int used, int max) {
    return 'ఈ బిల్లింగ్ కాలంలో $max దాటవేతల్లో $used వాడారు';
  }

  @override
  String get foodSoldOut => 'అయిపోయింది';

  @override
  String get foodStandingCollected => 'తీసుకున్నారు';

  @override
  String get foodStandingOnPlan => 'మీ ప్లాన్‌లో ఉంది';

  @override
  String get foodStandingPaused => 'నిలిపివేశారు';

  @override
  String get foodStandingSkipped => 'దాటవేశారు';

  @override
  String foodStartsOn(String date) {
    return '$dateన మొదలవుతుంది';
  }

  @override
  String get foodStayOnIt => 'ప్లాన్‌లోనే ఉంటాను';

  @override
  String get foodTitle => 'ఆహారం';

  @override
  String get foodVegetarian => 'శాకాహారం';

  @override
  String foodWouldStartOn(String date) {
    return '$dateన మొదలవుతుంది';
  }

  @override
  String foodYouAreOn(String name) {
    return 'మీరు $name ప్లాన్‌లో ఉన్నారు';
  }

  @override
  String get guestsAdd => 'జోడించండి';

  @override
  String get guestsAddAGuest => 'అతిథిని జోడించండి';

  @override
  String get guestsAddFailed => 'జోడించలేకపోయాం — మళ్లీ ప్రయత్నించండి';

  @override
  String get guestsAddTitle => 'అతిథిని జోడించండి';

  @override
  String get guestsAdding => 'జోడిస్తోంది…';

  @override
  String get guestsDelete => 'తీసివేయండి';

  @override
  String get guestsDenied => 'ప్రవేశం నిరాకరించబడింది';

  @override
  String get guestsDeparted => 'వెళ్లిపోయారు';

  @override
  String guestsDepartedAt(String time) {
    return 'వెళ్లిన సమయం: $time';
  }

  @override
  String get guestsEmptyMessage =>
      'మీ సందర్శకుడిని ఇక్కడ జోడించండి, వారు వస్తున్నారని ఫ్రంట్ డెస్క్‌కు తెలుస్తుంది. ఈ జాబితాను మీరు, మీ ప్రాపర్టీ మేనేజర్ మాత్రమే చూడగలరు.';

  @override
  String get guestsEmptyTitle => 'ఎవరైనా వస్తున్నారా?';

  @override
  String get guestsEnterName => 'పేరు నమోదు చేయండి';

  @override
  String get guestsInside => 'లోపల';

  @override
  String guestsInsideSince(String time) {
    return '$time నుంచి లోపల';
  }

  @override
  String get guestsLoadFailed =>
      'మీ అతిథుల జాబితా లోడ్ కాలేదు — మళ్లీ ప్రయత్నించండి';

  @override
  String get guestsName => 'పేరు';

  @override
  String get guestsNotArrived => 'ఇంకా రాలేదు';

  @override
  String get guestsNotesOptional => 'గమనికలు (ఐచ్ఛికం)';

  @override
  String get guestsPhoneOptional => 'ఫోన్ (ఐచ్ఛికం)';

  @override
  String get guestsPickDate => 'సందర్శన తేదీని ఎంచుకోండి';

  @override
  String get guestsRemove => 'తీసివేయండి';

  @override
  String guestsRemoveBody(String name) {
    return '\"$name\" మీ అతిథుల జాబితా నుండి తీసివేయబడతారు. దీన్ని వెనక్కి తీసుకోలేరు.';
  }

  @override
  String get guestsRemoveFailed => 'తీసివేయలేకపోయాం — మళ్లీ ప్రయత్నించండి';

  @override
  String get guestsRemoveTitle => 'అతిథిని తీసివేయాలా?';

  @override
  String get guestsTitle => 'అతిథులు';

  @override
  String get guestsTryAgain => 'మళ్లీ ప్రయత్నించండి';

  @override
  String guestsVisitDate(String date) {
    return 'సందర్శన తేదీ: $date';
  }

  @override
  String get homeAccount => 'ఖాతా';

  @override
  String homeAcrossBills(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count బిల్లుల్లో',
      one: '$count బిల్లులో',
    );
    return '$_temp0';
  }

  @override
  String get homeAllPaidUp => 'బకాయిలు ఏవీ లేవు';

  @override
  String get homeAlmostThere => 'దాదాపు పూర్తయింది';

  @override
  String homeAlmostThereBody(String who) {
    return 'మీ ఖాతా సిద్ధంగా ఉంది. $who‌తో మిమ్మల్ని మీ గదికి జోడించమని మీ ప్రాపర్టీ మేనేజర్‌ను అడగండి — వారు జోడించిన వెంటనే ఇక్కడ అన్నీ వాటంతట అవే తెరుచుకుంటాయి. ఏ కోడ్ నమోదు చేయనవసరం లేదు.';
  }

  @override
  String get homeAlmostThereYou => 'మీరు సైన్ అప్ చేసిన ఇమెయిల్';

  @override
  String get homeAmenities => 'సౌకర్యాలు';

  @override
  String homeBed(String name) {
    return 'బెడ్ $name';
  }

  @override
  String get homeBillsAndReceipts => 'బిల్లులు, రసీదులు';

  @override
  String get homeCheckAgain => 'మళ్లీ తనిఖీ చేయండి';

  @override
  String get homeCheckingRent => 'మీ అద్దెను తనిఖీ చేస్తున్నాం…';

  @override
  String get homeComingUp => 'రాబోయేవి';

  @override
  String get homeConnected => 'మీరు మీ ప్రాపర్టీకి కనెక్ట్ అయ్యారు!';

  @override
  String get homeConnectionCheckFailed =>
      'కనెక్షన్‌ను తనిఖీ చేయలేకపోయాం — మళ్లీ ప్రయత్నించండి';

  @override
  String get homeContacts => 'కాంటాక్ట్‌లు';

  @override
  String get homeCopyEmail => 'నా ఇమెయిల్ చిరునామాను కాపీ చేయండి';

  @override
  String get homeDocuments => 'పత్రాలు';

  @override
  String homeDropOffToday(String name) {
    return '$name: ఈ రోజు అందజేయండి';
  }

  @override
  String homeDueBy(String date) {
    return 'గడువు తేదీ: $date';
  }

  @override
  String get homeDueNow => 'ఇప్పుడే చెల్లించాలి';

  @override
  String get homeDueToday => 'ఈ రోజు చెల్లించాలి';

  @override
  String get homeEmailCopied => 'ఇమెయిల్ చిరునామా కాపీ అయింది';

  @override
  String homeFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ఫైల్‌లు',
      one: '$count ఫైల్',
    );
    return '$_temp0';
  }

  @override
  String get homeFood => 'ఆహారం';

  @override
  String get homeGreeting => 'నమస్కారం 🙏';

  @override
  String get homeGuests => 'అతిథులు';

  @override
  String homeInUseUntil(String time) {
    return '$time వరకు వాడుకలో';
  }

  @override
  String homeLastChecked(String when) {
    return 'చివరిగా తనిఖీ చేసింది: $when. నవీకరించలేకపోయాం.';
  }

  @override
  String homeLaundryReady(String name) {
    return '$name సిద్ధం';
  }

  @override
  String get homeLease => 'ఒప్పందం';

  @override
  String get homeLeaseAwaitingSignature => 'మీ ఒప్పందం మీ సంతకం కోసం వేచి ఉంది';

  @override
  String get homeLeaseDraft => 'ముసాయిదా';

  @override
  String homeLeaseEndsInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'మీ ఒప్పందం $days రోజుల్లో ముగుస్తుంది',
      one: 'మీ ఒప్పందం $days రోజులో ముగుస్తుంది',
    );
    return '$_temp0';
  }

  @override
  String get homeLeaseEndsToday => 'మీ ఒప్పందం ఈ రోజు ముగుస్తుంది';

  @override
  String get homeLeaseSigned => 'సంతకం అయింది';

  @override
  String homeLeaseStatusEnds(String status, String date) {
    return '$status, ముగింపు తేదీ $date';
  }

  @override
  String get homeLeaseTerminated => 'రద్దయింది';

  @override
  String get homeMenuAndPlans => 'మెనూ, భోజన ప్లాన్‌లు';

  @override
  String get homeNoFiles => 'ఇంకా ఫైల్‌లు లేవు';

  @override
  String get homeNoOpenRequests => 'తెరిచిన ఫిర్యాదులు లేవు';

  @override
  String get homeNotConnectedYet =>
      'ఇంకా కనెక్ట్ కాలేదు — మేనేజర్ మిమ్మల్ని జోడించిన తర్వాత మళ్లీ చూడండి.';

  @override
  String get homeNow => 'ఇప్పుడు';

  @override
  String homeOpenRequests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count తెరిచిన ఫిర్యాదులు',
      one: '$count తెరిచిన ఫిర్యాదు',
    );
    return '$_temp0';
  }

  @override
  String homeOverdueSince(String date) {
    return '$date నుండి గడువు మీరింది';
  }

  @override
  String homePayAmount(String amount) {
    return '$amount చెల్లించండి';
  }

  @override
  String get homePayments => 'చెల్లింపులు';

  @override
  String homeReadyToCollect(String name) {
    return '$name: తీసుకెళ్లడానికి సిద్ధంగా ఉంది';
  }

  @override
  String homeReadyToStart(String unit) {
    return '$unit, ప్రారంభించడానికి సిద్ధం';
  }

  @override
  String get homeRentLoadFailed => 'మీ అద్దె వివరాలు లోడ్ కాలేదు.';

  @override
  String homeRoom(String name) {
    return 'గది $name';
  }

  @override
  String homeServingUntil(String time) {
    return '$time వరకు వడ్డిస్తారు';
  }

  @override
  String get homeTryAgain => 'మళ్లీ ప్రయత్నించండి';

  @override
  String get homeUnlocksWhenConnected => 'కనెక్ట్ అయ్యాక ఇవి తెరుచుకుంటాయి';

  @override
  String get homeUpdating => 'నవీకరిస్తోంది…';

  @override
  String get homeYourAccount => 'మీ ఖాతా';

  @override
  String get homeYourStay => 'మీ బస';

  @override
  String get kycAadhaarInvalid => 'మీ 12 అంకెల Aadhaar నంబర్‌ను నమోదు చేయండి';

  @override
  String get kycAadhaarNumber => 'Aadhaar నంబర్';

  @override
  String get kycDifferentNumber => 'మరో Aadhaar నంబర్‌ను ఉపయోగించండి';

  @override
  String get kycEnterOtp => 'OTP నమోదు చేయండి';

  @override
  String get kycIntro =>
      'మీ గుర్తింపును ధృవీకరించడానికి మేము ఒక OTP పంపుతాం. మీ పూర్తి Aadhaar నంబర్ ఎప్పటికీ నిల్వ చేయబడదు — చివరి 4 అంకెలు మాత్రమే.';

  @override
  String get kycOtpIntro =>
      'మీ Aadhaar ధృవీకరణ కోసం పంపిన 6 అంకెల కోడ్‌ను నమోదు చేయండి.';

  @override
  String get kycSendFailed =>
      'OTP పంపలేకపోయాం — మీ కనెక్షన్‌ను తనిఖీ చేసి మళ్లీ ప్రయత్నించండి';

  @override
  String get kycSendOtp => 'OTP పంపండి';

  @override
  String get kycSending => 'పంపుతోంది…';

  @override
  String get kycTitle => 'గుర్తింపు ధృవీకరణ';

  @override
  String get kycUnavailable =>
      'మీ ప్రాపర్టీలో యాప్ ద్వారా Aadhaar ధృవీకరణ సౌకర్యం లేదు.';

  @override
  String get kycVerify => 'ధృవీకరించండి';

  @override
  String get kycVerifyFailed =>
      'ధృవీకరించలేకపోయాం — మీ కనెక్షన్‌ను తనిఖీ చేసి మళ్లీ ప్రయత్నించండి';

  @override
  String get kycVerifyWithAadhaar => 'Aadhaar‌తో ధృవీకరించండి';

  @override
  String get kycVerifying => 'ధృవీకరిస్తోంది…';

  @override
  String get languageLabel => 'యాప్ భాష';

  @override
  String get leaseAgreeConsent =>
      'ఈ అద్దె ఒప్పందంలోని నిబంధనలను నేను చదివాను, వాటికి అంగీకరిస్తున్నాను.';

  @override
  String get leaseAgreementTitle => 'అద్దె ఒప్పందం';

  @override
  String leaseDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count రోజులు మిగిలాయి',
      one: '$count రోజు మిగిలింది',
    );
    return '$_temp0';
  }

  @override
  String get leaseDeposit => 'డిపాజిట్';

  @override
  String get leaseEnded => 'ఒప్పందం ముగిసింది';

  @override
  String get leaseFullName => 'పూర్తి చట్టబద్ధమైన పేరు';

  @override
  String get leaseFullNameHint => 'మీ గుర్తింపు కార్డులో ఉన్నట్లు';

  @override
  String get leaseLoadFailed => 'మీ అద్దె వివరాలను లోడ్ చేయలేకపోయాం';

  @override
  String get leaseLoadFailedRetry =>
      'మీ అద్దె వివరాలను లోడ్ చేయలేకపోయాం — మళ్లీ ప్రయత్నించండి';

  @override
  String get leaseMonthlyRent => 'నెలవారీ అద్దె';

  @override
  String leaseMonthsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count నెలలు మిగిలాయి',
      one: '$count నెల మిగిలింది',
    );
    return '$_temp0';
  }

  @override
  String get leaseMovedIn => 'చేరిన తేదీ';

  @override
  String get leaseNoAgreement => 'ఇంకా ఒప్పందం ఏదీ నమోదు కాలేదు';

  @override
  String get leaseNoBed => 'ఇంకా బెడ్ కేటాయించలేదు';

  @override
  String get leaseNoBilling => 'బిల్లింగ్ ఇంకా సెటప్ చేయలేదు';

  @override
  String get leaseNotCheckedIn => 'ఇంకా చెక్ ఇన్ కాలేదు';

  @override
  String get leaseOpenAgreementFailed =>
      'ఒప్పందాన్ని తెరవలేకపోయాం — మళ్లీ ప్రయత్నించండి';

  @override
  String get leaseOpening => 'తెరుచుకుంటోంది…';

  @override
  String get leasePerDay => '/ రోజు';

  @override
  String get leasePerMonth => '/ నెల';

  @override
  String get leasePerWeek => '/ వారం';

  @override
  String get leaseReadAgreement => 'ఒప్పందం చదవండి';

  @override
  String get leaseRent => 'అద్దె';

  @override
  String get leaseReviewSign => 'చదివి సంతకం చేయండి';

  @override
  String get leaseRoomAndBed => 'గది, బెడ్';

  @override
  String leaseRoomBedValue(String room, String bed) {
    return 'గది $room · బెడ్ $bed';
  }

  @override
  String get leaseSecurityDeposit => 'సెక్యూరిటీ డిపాజిట్';

  @override
  String get leaseSessionExpired =>
      'మీ సెషన్ ముగిసింది — మళ్లీ సైన్ ఇన్ చేయండి';

  @override
  String get leaseSignFailed =>
      'ఒప్పందంపై సంతకం చేయలేకపోయాం — మళ్లీ ప్రయత్నించండి';

  @override
  String get leaseSignSubmit => 'సంతకం చేసి సమర్పించండి';

  @override
  String get leaseSignatureNotice =>
      'పైన మీ పేరు టైప్ చేసి సమర్పించడం, ఇన్ఫర్మేషన్ టెక్నాలజీ చట్టం, 2000, సెక్షన్ 10A ప్రకారం చట్టపరంగా మిమ్మల్ని కట్టుబడేలా చేసే ఎలక్ట్రానిక్ సంతకం.';

  @override
  String leaseSince(String date) {
    return '$date నుండి';
  }

  @override
  String get leaseStatusDraft => 'ముసాయిదా';

  @override
  String get leaseStatusSigned => 'సంతకం అయింది';

  @override
  String get leaseStatusTerminated => 'రద్దయింది';

  @override
  String get leaseSubmitting => 'సమర్పిస్తోంది…';

  @override
  String get leaseTerm => 'కాల వ్యవధి';

  @override
  String leaseTermRange(String start, String end) {
    return '$start నుండి $end వరకు';
  }

  @override
  String get leaseTermsAndConditions => 'నిబంధనలు మరియు షరతులు';

  @override
  String get leaseTitle => 'అద్దె ఒప్పందం';

  @override
  String get leaseTryAgain => 'మళ్లీ ప్రయత్నించండి';

  @override
  String get leaseYourRental => 'మీ అద్దె';

  @override
  String get paymentsAllInvoices => 'అన్ని బిల్లులు';

  @override
  String get paymentsAmountDue => 'బకాయి మొత్తం';

  @override
  String get paymentsCaughtUp => 'మీరు అన్నీ చెల్లించేశారు.';

  @override
  String get paymentsDownloadPdf => 'PDF డౌన్‌లోడ్ చేయండి';

  @override
  String paymentsDueDate(String date) {
    return 'గడువు తేదీ: $date';
  }

  @override
  String paymentsDueDateStatus(String date, String status) {
    return 'గడువు తేదీ: $date · $status';
  }

  @override
  String get paymentsEntryDeposit => 'డిపాజిట్';

  @override
  String get paymentsEntryPayment => 'చెల్లింపు';

  @override
  String paymentsEntryRent(String month) {
    return 'అద్దె · $month';
  }

  @override
  String get paymentsFailed => 'చెల్లింపు విఫలమైంది';

  @override
  String paymentsInCredit(String amount) {
    return 'మీ ఖాతాలో $amount క్రెడిట్ ఉంది.';
  }

  @override
  String get paymentsInvoice => 'బిల్లు';

  @override
  String paymentsInvoiceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count బిల్లులు',
      one: '$count బిల్లు',
    );
    return '$_temp0';
  }

  @override
  String get paymentsInvoices => 'బిల్లులు';

  @override
  String get paymentsLoadError => 'లోడ్ చేయలేకపోయాం — మళ్లీ ప్రయత్నించండి';

  @override
  String get paymentsLoadFailed =>
      'మీ బకాయిలను లోడ్ చేయలేకపోయాం — మళ్లీ ప్రయత్నించండి';

  @override
  String get paymentsMethodBankTransfer => 'బ్యాంకు బదిలీ';

  @override
  String get paymentsMethodCash => 'నగదు';

  @override
  String get paymentsMethodOnline => 'ఆన్‌లైన్';

  @override
  String get paymentsNoActivity => 'ఇటీవలి లావాదేవీలు లేవు';

  @override
  String get paymentsNoInvoices => 'ఇంకా బిల్లులు లేవు';

  @override
  String get paymentsNotConfigured =>
      'చెల్లింపు సౌకర్యం ఇంకా సెటప్ కాలేదు — తర్వాత ప్రయత్నించండి';

  @override
  String get paymentsNotYetBilled => 'ఇంకా బిల్లు చేయనివి';

  @override
  String get paymentsNothingRightNow => 'ఇప్పుడు చెల్లించాల్సినది ఏమీ లేదు';

  @override
  String get paymentsNothingToPay => 'బకాయి ఏమీ లేదు';

  @override
  String paymentsPaidOn(String date) {
    return 'చెల్లించిన తేదీ: $date';
  }

  @override
  String get paymentsPay => 'చెల్లించండి';

  @override
  String paymentsPayAmount(String amount) {
    return '$amount చెల్లించండి';
  }

  @override
  String get paymentsPdfGetFailed => 'PDF పొందలేకపోయాం — మళ్లీ ప్రయత్నించండి';

  @override
  String get paymentsPdfOpenFailed => 'PDFను తెరవలేకపోయాం';

  @override
  String get paymentsRecent => 'ఇటీవలి చెల్లింపులు';

  @override
  String get paymentsReconnect => 'మళ్లీ కనెక్ట్ చేయండి';

  @override
  String get paymentsSeeDetails => 'వివరాలు చూడండి';

  @override
  String paymentsSeeInvoices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count బిల్లులు చూడండి',
      one: '$count బిల్లు చూడండి',
    );
    return '$_temp0';
  }

  @override
  String get paymentsStartFailed =>
      'చెల్లింపు ప్రారంభించలేకపోయాం — మళ్లీ ప్రయత్నించండి';

  @override
  String get paymentsStatusCancelled => 'రద్దయింది';

  @override
  String get paymentsStatusPaid => 'చెల్లించబడింది';

  @override
  String get paymentsStatusToPay => 'చెల్లించాల్సి ఉంది';

  @override
  String get paymentsSubmitted =>
      'చెల్లింపు సమర్పించబడింది — నిర్ధారణ కోసం కొద్దిసేపటి తర్వాత కిందికి లాగి రిఫ్రెష్ చేయండి';

  @override
  String get paymentsTitle => 'చెల్లింపులు';

  @override
  String get paymentsTotal => 'మొత్తం';

  @override
  String get paymentsTransactionsFailed =>
      'ఇటీవలి లావాదేవీలను లోడ్ చేయలేకపోయాం';

  @override
  String get paymentsTryAgain => 'మళ్లీ ప్రయత్నించండి';

  @override
  String get paymentsUnbilledFailed =>
      'చివరి బిల్లు తర్వాతి ఛార్జీలను లోడ్ చేయలేకపోయాం';

  @override
  String paymentsUnbilledTotal(String amount) {
    return 'మొత్తం $amount. ఇది మీ తదుపరి బిల్లులో చేరుతుంది.';
  }

  @override
  String get profileAccountDetails => 'ఖాతా వివరాలు';

  @override
  String get profileAccountTitle => 'ఖాతా';

  @override
  String get profileActionNeeded => 'చర్య అవసరం';

  @override
  String get profileAdd => 'జోడించండి';

  @override
  String get profileAddContact => 'కాంటాక్ట్ జోడించండి';

  @override
  String get profileAdding => 'జోడిస్తోంది…';

  @override
  String get profileAppFeedback => 'యాప్ అభిప్రాయం';

  @override
  String get profileButtonLoading => 'లోడ్ అవుతోంది…';

  @override
  String get profileChangePassword => 'పాస్‌వర్డ్ మార్చండి';

  @override
  String get profileContactSaveFailed => 'సేవ్ కాలేదు — మళ్లీ ప్రయత్నించండి';

  @override
  String get profileContactsLoadFailed =>
      'అత్యవసర కాంటాక్ట్‌లు లోడ్ కాలేదు — మళ్లీ ప్రయత్నించండి';

  @override
  String get profileCurrentPassword => 'ప్రస్తుత పాస్‌వర్డ్';

  @override
  String get profileCurrentPasswordHint => 'మీ ప్రస్తుత పాస్‌వర్డ్';

  @override
  String get profileCurrentPasswordWrong => 'ప్రస్తుత పాస్‌వర్డ్ తప్పు';

  @override
  String get profileDelete => 'తొలగించండి';

  @override
  String get profileDetailsSaved => 'ఖాతా వివరాలు నవీకరించబడ్డాయి';

  @override
  String get profileEditContact => 'కాంటాక్ట్ సవరించండి';

  @override
  String get profileEmergencyContacts => 'అత్యవసర కాంటాక్ట్‌లు';

  @override
  String get profileEnterCurrentPassword =>
      'మీ ప్రస్తుత పాస్‌వర్డ్ నమోదు చేయండి';

  @override
  String get profileFeedbackIntro =>
      'ఏది బాగా పనిచేస్తోంది, ఏది పనిచేయడం లేదు, యాప్‌లో ఇంకా ఏం కావాలో మాకు చెప్పండి.';

  @override
  String profileFeedbackSentAs(String email) {
    return '$email కు ఇమెయిల్‌గా పంపబడుతుంది';
  }

  @override
  String get profileIdentityVerification => 'గుర్తింపు ధృవీకరణ';

  @override
  String get profileLanguageEnglish => 'ఇంగ్లీష్';

  @override
  String get profileLanguageHindi => 'హిందీ';

  @override
  String get profileLanguageMalayalam => 'మలయాళం';

  @override
  String profileLanguageRow(String language) {
    return 'భాష: $language';
  }

  @override
  String get profileLanguageTamil => 'తమిళం';

  @override
  String get profileLanguageTelugu => 'తెలుగు';

  @override
  String get profileLanguageUpdateFailed => 'భాష మారలేదు — మళ్లీ ప్రయత్నించండి';

  @override
  String profileLegalUpdated(String date) {
    return 'చివరిగా నవీకరించినది: $date';
  }

  @override
  String get profileLoadFailed => 'మీ ప్రొఫైల్ లోడ్ కాలేదు';

  @override
  String get profileLoadFailedRetry =>
      'మీ ప్రొఫైల్ లోడ్ కాలేదు — మళ్లీ ప్రయత్నించండి';

  @override
  String get profileMessagesBody =>
      'చెల్లింపు సమాచారం వంటి మీ అద్దె, బసకు సంబంధించిన సందేశాలు మీరు నమోదు చేసిన ఫోన్ నంబర్‌కు పంపవచ్చు — వీటిని ప్రస్తుతం యాప్ నుండి ఆఫ్ చేయలేరు.';

  @override
  String get profileMessagesTitle => 'WhatsApp & SMS సందేశాలు';

  @override
  String get profileName => 'పేరు';

  @override
  String get profileNamePhoneRequired => 'పేరు, ఫోన్ నంబర్ తప్పనిసరి';

  @override
  String get profileNoEmail => 'ఇమెయిల్ నమోదు కాలేదు';

  @override
  String get profileNoEmergencyContacts =>
      'ఇంకా అత్యవసర కాంటాక్ట్‌లు లేవు — జోడించడానికి \"కాంటాక్ట్ జోడించండి\" నొక్కండి.';

  @override
  String get profileNoProperty => 'ప్రాపర్టీ వివరాలు లేవు';

  @override
  String get profileNotVerified => 'ధృవీకరించలేదు';

  @override
  String get profileNotifications => 'నోటిఫికేషన్‌లు';

  @override
  String get profileNotificationsIntro =>
      'ప్రతి నోటిఫికేషన్‌ను విడిగా నియంత్రించే సౌకర్యం ఇంకా లేదు — ప్రస్తుతం ఆన్‌లో ఉన్నవి ఇవి.';

  @override
  String get profileOpeningEmail => 'మీ ఇమెయిల్ యాప్ తెరుచుకుంటోంది…';

  @override
  String get profileOptional => 'ఐచ్ఛికం';

  @override
  String get profileOtpExpired => 'OTP గడువు ముగిసింది — మళ్లీ ప్రయత్నించండి';

  @override
  String get profilePasswordMinHint => 'కనీసం 8 అక్షరాలు';

  @override
  String get profilePasswordTooShort => 'కనీసం 8 అక్షరాలు ఉండాలి';

  @override
  String get profilePasswordUpdated => 'పాస్‌వర్డ్ నవీకరించబడింది';

  @override
  String get profilePending => 'పెండింగ్';

  @override
  String get profilePermanentAddress => 'శాశ్వత చిరునామా';

  @override
  String get profilePhone => 'ఫోన్';

  @override
  String get profilePreferredLanguage => 'ప్రాధాన్య భాష';

  @override
  String get profilePrimary => 'ప్రధానం';

  @override
  String get profilePrivacyPolicy => 'గోప్యతా విధానం';

  @override
  String get profileProperty => 'ప్రాపర్టీ';

  @override
  String get profilePushBody =>
      'ఇన్‌స్టాల్ సమయంలో మీరు అనుమతి ఇచ్చి ఉంటే, మీ ప్రాపర్టీ మేనేజర్ లేదా యాప్ నుండి కొత్త సమాచారం ఉన్నప్పుడు ఈ పరికరానికి పంపబడుతుంది.';

  @override
  String get profilePushTitle => 'పుష్ నోటిఫికేషన్‌లు';

  @override
  String get profileRelationship => 'బంధుత్వం (ఐచ్ఛికం)';

  @override
  String get profileRelationshipHint => 'ఉదా. తల్లిదండ్రులు, భార్య/భర్త';

  @override
  String get profileRemoveFailed => 'తీసివేయలేకపోయాం — మళ్లీ ప్రయత్నించండి';

  @override
  String get profileSaveFailed =>
      'సేవ్ కాలేదు — కనెక్షన్ తనిఖీ చేసి మళ్లీ ప్రయత్నించండి';

  @override
  String get profileSaving => 'సేవ్ అవుతోంది…';

  @override
  String get profileSectionLegal => 'చట్టపరమైనవి';

  @override
  String get profileSectionPreferences => 'ప్రాధాన్యతలు';

  @override
  String get profileSectionProfile => 'ప్రొఫైల్';

  @override
  String get profileSend => 'పంపండి';

  @override
  String get profileSetPrimary => 'ప్రధానంగా పెట్టండి';

  @override
  String get profileSignOut => 'సైన్ అవుట్';

  @override
  String get profileSignOutBody =>
      'యాప్ ఉపయోగించడానికి మీరు మళ్లీ సైన్ ఇన్ చేయాలి.';

  @override
  String get profileSignOutRow => 'సైన్ అవుట్';

  @override
  String get profileSignOutTitle => 'సైన్ అవుట్ చేయాలా?';

  @override
  String get profileTerms => 'నిబంధనలు & షరతులు';

  @override
  String get profileTryAgain => 'మళ్లీ ప్రయత్నించండి';

  @override
  String get profileUnconnected =>
      'మీ ప్రాపర్టీ మేనేజర్ మిమ్మల్ని జోడించాక ఖాతా వివరాలు, అత్యవసర కాంటాక్ట్‌లు, మీ ప్రాపర్టీ ఇక్కడ కనిపిస్తాయి.';

  @override
  String get profileUpdateFailed => 'నవీకరించలేకపోయాం — మళ్లీ ప్రయత్నించండి';

  @override
  String get profileUpdatePassword => 'పాస్‌వర్డ్ నవీకరించండి';

  @override
  String get profileUpdating => 'నవీకరిస్తోంది…';

  @override
  String get profileVerificationFailed =>
      'ధృవీకరణ విఫలమైంది — మళ్లీ ప్రయత్నించండి';

  @override
  String get profileVerificationInProgress => 'ధృవీకరణ జరుగుతోంది';

  @override
  String get profileVerified => 'ధృవీకరించబడింది';

  @override
  String get profileVerifyNow => 'ఇప్పుడే ధృవీకరించండి';

  @override
  String profileVersion(String version, String build) {
    return 'వెర్షన్ $version ($build)';
  }

  @override
  String get profileWriteMessage => 'పంపే ముందు సందేశం రాయండి';

  @override
  String get profileYourFeedback => 'మీ అభిప్రాయం';

  @override
  String get renewalAlreadyPending =>
      'పునరుద్ధరణ అభ్యర్థన ఒకటి ఇప్పటికే పెండింగ్‌లో ఉంది';

  @override
  String get renewalDateChange => 'మార్చండి';

  @override
  String get renewalDateOptional => 'ఐచ్ఛికం';

  @override
  String get renewalHistory => 'అభ్యర్థనల చరిత్ర';

  @override
  String get renewalIntro =>
      'పునరుద్ధరణ కోసం మీ మేనేజర్‌ను అడగండి, వారు కొత్త ఒప్పందాన్ని తయారు చేస్తారు.';

  @override
  String renewalIntroEnds(String month) {
    return '$month నెలలో మీ బస గడువు ముగుస్తుంది. పునరుద్ధరణ కోసం మీ మేనేజర్‌ను అడగండి, వారు కొత్త ఒప్పందాన్ని తయారు చేస్తారు.';
  }

  @override
  String get renewalNone => 'ఇంకా పునరుద్ధరణ అభ్యర్థనలు లేవు';

  @override
  String get renewalPendingNotice =>
      'పునరుద్ధరణ అభ్యర్థన పెండింగ్‌లో ఉంది — మీ ప్రాపర్టీ మేనేజర్‌కు తెలియజేశాం.';

  @override
  String get renewalPreferredDate => 'కోరుకునే ముగింపు తేదీ';

  @override
  String get renewalReconnectToRequest =>
      'పునరుద్ధరణ కోరడానికి మళ్లీ కనెక్ట్ చేయండి';

  @override
  String get renewalRequest => 'పునరుద్ధరణ కోరండి';

  @override
  String get renewalRequested =>
      'పునరుద్ధరణ కోరారు — మీ ప్రాపర్టీ మేనేజర్‌కు తెలియజేశాం';

  @override
  String renewalRequestedEndDate(String date) {
    return 'కోరిన ముగింపు తేదీ: $date';
  }

  @override
  String renewalRequestedOn(String date) {
    return 'కోరిన తేదీ: $date';
  }

  @override
  String get renewalSendFailed =>
      'అభ్యర్థనను పంపలేకపోయాం — మళ్లీ ప్రయత్నించండి';

  @override
  String get renewalSending => 'పంపుతోంది…';

  @override
  String get renewalStatusAcknowledged => 'గమనించారు';

  @override
  String get renewalStatusPending => 'పెండింగ్';

  @override
  String get renewalTitle => 'పునరుద్ధరణ';

  @override
  String get staleEarlier =>
      'ఇంతకు ముందు సేవ్ చేసిన సమాచారం చూపబడుతోంది — మీ కనెక్షన్‌ను తనిఖీ చేయండి';

  @override
  String staleSince(String when) {
    return '$when నాటి సేవ్ చేసిన సమాచారం చూపబడుతోంది — మీ కనెక్షన్‌ను తనిఖీ చేయండి';
  }

  @override
  String get vehiclesAdd => 'జోడించండి';

  @override
  String get vehiclesAddFailed => 'జోడించలేకపోయాం — మళ్లీ ప్రయత్నించండి';

  @override
  String get vehiclesAddRow => 'వాహనం జోడించండి';

  @override
  String get vehiclesAddTitle => 'వాహనం జోడించండి';

  @override
  String get vehiclesAdding => 'జోడిస్తోంది…';

  @override
  String get vehiclesColorOptional => 'రంగు (ఐచ్ఛికం)';

  @override
  String get vehiclesEmpty =>
      'ఇంకా వాహనాలు లేవు — జోడించడానికి కింద ఉన్న \"వాహనం జోడించండి\" నొక్కండి.';

  @override
  String get vehiclesEnterPlate => 'ప్లేట్ నంబర్ నమోదు చేయండి';

  @override
  String get vehiclesLoadFailed =>
      'మీ వాహనాలు లోడ్ కాలేదు — మళ్లీ ప్రయత్నించండి';

  @override
  String get vehiclesMenuDelete => 'తొలగించండి…';

  @override
  String get vehiclesMenuStop => 'పార్కింగ్ ఆపండి…';

  @override
  String get vehiclesMenuWithdraw => 'అభ్యర్థన వెనక్కి తీసుకోండి…';

  @override
  String get vehiclesNoSpace => 'ఖాళీ పార్కింగ్ స్థలం లేదు';

  @override
  String get vehiclesParking => 'పార్కింగ్';

  @override
  String vehiclesParkingDeclined(String reason) {
    return 'పార్కింగ్ తిరస్కరించబడింది: $reason';
  }

  @override
  String vehiclesParkingFrom(String date) {
    return '$date నుండి పార్కింగ్';
  }

  @override
  String get vehiclesParkingLoadFailed =>
      'పార్కింగ్ వివరాలు లోడ్ కాలేదు. మళ్లీ ప్రయత్నించడానికి కిందికి లాగండి.';

  @override
  String get vehiclesParkingRequested =>
      'పార్కింగ్ కోరారు · హాస్టల్ స్పందన కోసం వేచి ఉంది';

  @override
  String vehiclesParkingUntil(String date) {
    return '$date వరకు పార్కింగ్';
  }

  @override
  String get vehiclesPlateNumber => 'ప్లేట్ నంబర్';

  @override
  String get vehiclesPriceFree => 'ఉచితం';

  @override
  String vehiclesPriceMonthly(String price) {
    return 'నెలకు $price';
  }

  @override
  String get vehiclesRemove => 'తీసివేయండి';

  @override
  String vehiclesRemoveBody(String plate) {
    return '\"$plate\" శాశ్వతంగా తీసివేయబడుతుంది. దీన్ని వెనక్కి తీసుకోలేరు.';
  }

  @override
  String get vehiclesRemoveFailed => 'తీసివేయలేకపోయాం — మళ్లీ ప్రయత్నించండి';

  @override
  String get vehiclesRemoveTitle => 'వాహనాన్ని తీసివేయాలా?';

  @override
  String get vehiclesRequestBodyFree =>
      'ఉచితం. హాస్టల్ ఆమోదించాక ప్రారంభమవుతుంది.';

  @override
  String vehiclesRequestBodyPaid(String price) {
    return 'నెలకు $price, మీ అద్దె బిల్లులో చేరుతుంది. హాస్టల్ ఆమోదించాక ప్రారంభమవుతుంది.';
  }

  @override
  String get vehiclesRequestParkingFree => 'పార్కింగ్ కోరండి · ఉచితం';

  @override
  String vehiclesRequestParkingPaid(String price) {
    return 'పార్కింగ్ కోరండి · నెలకు $price';
  }

  @override
  String get vehiclesRequestTitle => 'పార్కింగ్ కోరాలా?';

  @override
  String get vehiclesSendFailed => 'పంపలేకపోయాం — మళ్లీ ప్రయత్నించండి';

  @override
  String get vehiclesSendRequest => 'అభ్యర్థన పంపండి';

  @override
  String vehiclesSpace(String space) {
    return 'స్థలం $space';
  }

  @override
  String vehiclesStopBody(String date) {
    return '$date వరకు స్థలం మీదే, అప్పటి వరకు చెల్లించాలి. వాడని రోజులకు డబ్బు తిరిగి ఇవ్వబడదు.';
  }

  @override
  String get vehiclesStopNotStarted =>
      'మీ పార్కింగ్ ఇంకా ప్రారంభం కాలేదు, కాబట్టి ఏ రుసుమూ విధించబడదు.';

  @override
  String get vehiclesStopParking => 'పార్కింగ్ ఆపండి';

  @override
  String get vehiclesStopTitle => 'పార్కింగ్ ఆపాలా?';

  @override
  String get vehiclesTitle => 'వాహనాలు';

  @override
  String get vehiclesType => 'రకం';

  @override
  String get vehiclesTypeBike => 'బైక్';

  @override
  String get vehiclesTypeCar => 'కారు';

  @override
  String get vehiclesTypeOther => 'ఇతరం';

  @override
  String get vehiclesWithdraw => 'వెనక్కి తీసుకోండి';

  @override
  String vehiclesWithdrawBody(String plate) {
    return '$plate కోసం మీ అభ్యర్థన ఇక హాస్టల్‌కు కనిపించదు.';
  }

  @override
  String get vehiclesWithdrawFirst =>
      'ముందుగా పార్కింగ్ అభ్యర్థనను వెనక్కి తీసుకోండి.';

  @override
  String get vehiclesWithdrawTitle => 'అభ్యర్థనను వెనక్కి తీసుకోవాలా?';
}
