// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Malayalam (`ml`).
class AppLocalizationsMl extends AppLocalizations {
  AppLocalizationsMl([String locale = 'ml']) : super(locale);

  @override
  String get amenitiesActionFailed => 'അത് നടന്നില്ല. വീണ്ടും ശ്രമിക്കുക';

  @override
  String get amenitiesAfternoon => 'ഉച്ചകഴിഞ്ഞ്';

  @override
  String get amenitiesAlreadyOnBill =>
      'ഇത് ഇതിനകം നിങ്ങളുടെ ബില്ലിൽ ചേർത്തിട്ടുണ്ട്.';

  @override
  String get amenitiesAskForADropOff => 'ഏൽപ്പിക്കാൻ അഭ്യർത്ഥിക്കുക';

  @override
  String get amenitiesAskForDropOff => 'ഏൽപ്പിക്കാൻ അഭ്യർത്ഥിക്കുക';

  @override
  String get amenitiesAsked => 'അഭ്യർത്ഥിച്ചു. സാധനങ്ങൾ കൗണ്ടറിൽ എത്തിക്കുക.';

  @override
  String get amenitiesBook => 'ബുക്ക് ചെയ്യുക';

  @override
  String get amenitiesBookFailed => 'ബുക്ക് ചെയ്യാനായില്ല. വീണ്ടും ശ്രമിക്കുക';

  @override
  String amenitiesBookFor(String price) {
    return '$price-ന് ബുക്ക് ചെയ്യുക';
  }

  @override
  String get amenitiesBookTimeHeading => 'ഒരു സമയം ബുക്ക് ചെയ്യുക';

  @override
  String get amenitiesBooked => 'ബുക്ക് ചെയ്തു';

  @override
  String get amenitiesBooking => 'ബുക്ക് ചെയ്യുന്നു…';

  @override
  String get amenitiesBookingCancelled => 'ബുക്കിംഗ് റദ്ദാക്കി';

  @override
  String get amenitiesCameraFailed =>
      'ക്യാമറ തുറക്കാനായില്ല. നിങ്ങളുടെ സ്ലോട്ട് ഉപയോഗിച്ചതായി രേഖപ്പെടുത്താൻ ഹോസ്റ്റലിനോട് ആവശ്യപ്പെടുക.';

  @override
  String get amenitiesCameraPermission =>
      'കോഡ് വായിക്കാൻ Pavio-ക്ക് ക്യാമറ വേണം. ഫോണിന്റെ ക്രമീകരണങ്ങളിൽ അനുമതി നൽകുക.';

  @override
  String get amenitiesCancelBooking => 'ബുക്കിംഗ് റദ്ദാക്കുക';

  @override
  String get amenitiesCancelBookingTitle => 'ഈ ബുക്കിംഗ് റദ്ദാക്കണോ?';

  @override
  String get amenitiesCancelRequest => 'അഭ്യർത്ഥന റദ്ദാക്കുക';

  @override
  String get amenitiesCancelRequestTitle => 'ഈ അഭ്യർത്ഥന റദ്ദാക്കണോ?';

  @override
  String get amenitiesCancelled => 'റദ്ദാക്കി';

  @override
  String get amenitiesCodeFailed =>
      'കോഡ് ലഭിച്ചില്ല. നിങ്ങളുടെ കണക്ഷൻ പരിശോധിക്കുക';

  @override
  String get amenitiesCodeHint => 'ഇത് കൗണ്ടറിൽ കാണിക്കുക.';

  @override
  String amenitiesCodeSemantics(String digits) {
    return 'കോഡ് $digits';
  }

  @override
  String get amenitiesCollected => 'കൈപ്പറ്റി';

  @override
  String amenitiesCollectedOn(String date) {
    return '$date-ന് കൈപ്പറ്റി';
  }

  @override
  String amenitiesCredited(String amount) {
    return '$amount ക്രെഡിറ്റ് ചെയ്തു.';
  }

  @override
  String get amenitiesDayToday => 'ഇന്ന്';

  @override
  String get amenitiesDayTomorrow => 'നാളെ';

  @override
  String amenitiesDayUntil(String day, String time) {
    return '$day, $time വരെ';
  }

  @override
  String amenitiesDropOffAbout(String day, int count) {
    return '$day ഏൽപ്പിക്കുക, ഏകദേശം $count എണ്ണം';
  }

  @override
  String get amenitiesDropOffOn => 'ഏൽപ്പിക്കുന്ന ദിവസം';

  @override
  String amenitiesDurationDays(int days) {
    return '$days ദിവസം';
  }

  @override
  String amenitiesDurationHours(int hours) {
    return '$hours മണിക്കൂർ';
  }

  @override
  String amenitiesDurationHoursMinutes(int hours, int minutes) {
    return '$hours മണിക്കൂർ $minutes മിനിറ്റ്';
  }

  @override
  String amenitiesDurationMinutes(int minutes) {
    return '$minutes മിനിറ്റ്';
  }

  @override
  String get amenitiesEvening => 'വൈകുന്നേരം';

  @override
  String get amenitiesFewer => 'കുറയ്ക്കുക';

  @override
  String get amenitiesFree => 'സൗജന്യം';

  @override
  String amenitiesFreeLeftThisMonth(int count) {
    return 'ഈ മാസം $count സൗജന്യം ബാക്കി';
  }

  @override
  String get amenitiesHowManyThings => 'ഏകദേശം എത്ര എണ്ണം';

  @override
  String amenitiesInUseUntil(String time) {
    return '$time വരെ ഉപയോഗത്തിൽ';
  }

  @override
  String get amenitiesKeepIt => 'വേണ്ട, നിലനിർത്തുക';

  @override
  String get amenitiesLast30Days => 'കഴിഞ്ഞ 30 ദിവസം';

  @override
  String amenitiesLateCancelBody(String fee) {
    return 'റദ്ദാക്കാൻ വൈകി: $fee ഫീസ് നിങ്ങളുടെ അടുത്ത ബില്ലിൽ ചേർക്കും.';
  }

  @override
  String get amenitiesLaundryHeading => 'അലക്കും ഇസ്തിരിയും';

  @override
  String get amenitiesLimitSemantics =>
      'അധിക സേവനങ്ങൾക്കുള്ള പരിധിയിൽ ഉപയോഗിച്ചത്';

  @override
  String amenitiesLimitUsed(String owed, String limit) {
    return 'അധിക സേവനങ്ങൾക്കുള്ള $limit പരിധിയിൽ $owed ഉപയോഗത്തിലാണ്';
  }

  @override
  String amenitiesLineBag(String quantity, String name) {
    return '$quantity ബാഗ് $name';
  }

  @override
  String amenitiesLineBags(String quantity, String name) {
    return '$quantity ബാഗ് $name';
  }

  @override
  String amenitiesLineKg(String quantity, String name) {
    return '$quantity കിലോ $name';
  }

  @override
  String get amenitiesLoadFailed =>
      'ലോഡ് ചെയ്യാനായില്ല. വീണ്ടും ശ്രമിക്കാൻ താഴേക്ക് വലിക്കുക';

  @override
  String amenitiesMinutesLeftToScan(int minutes) {
    return 'സ്കാൻ ചെയ്യാൻ $minutes മിനിറ്റ് ബാക്കി';
  }

  @override
  String get amenitiesMore => 'കൂട്ടുക';

  @override
  String get amenitiesMorning => 'രാവിലെ';

  @override
  String get amenitiesMyCode => 'എന്റെ കോഡ്';

  @override
  String get amenitiesNewCodeEveryTwoMinutes =>
      'ഓരോ രണ്ട് മിനിറ്റിലും പുതിയ കോഡ് തനിയെ വരും.';

  @override
  String amenitiesNextFreeToday(String time) {
    return 'ഇന്ന് അടുത്ത ഒഴിവ്: $time';
  }

  @override
  String get amenitiesNoCharge => 'ചാർജ് ഒന്നുമില്ല.';

  @override
  String get amenitiesNoDayOpen => 'ഇപ്പോൾ ഒരു ദിവസവും ലഭ്യമല്ല.';

  @override
  String get amenitiesNoTimesLeft => 'ഈ ദിവസം ഒഴിവുള്ള സമയമില്ല';

  @override
  String get amenitiesNotNow => 'ഇപ്പോൾ വേണ്ട';

  @override
  String get amenitiesNotOpenYet => 'ബുക്കിംഗ് ഇനിയും തുടങ്ങിയിട്ടില്ല';

  @override
  String get amenitiesNoteLabel => 'അറിയിക്കാനുള്ളത് (ഓപ്ഷണൽ)';

  @override
  String get amenitiesNothingLeftToday =>
      'ഇന്ന് ഒഴിവില്ല. വരും ദിവസങ്ങൾ നോക്കുക.';

  @override
  String get amenitiesNothingToBook => 'ഇതുവരെ ബുക്ക് ചെയ്യാൻ ഒന്നുമില്ല.';

  @override
  String get amenitiesPayWhatCounted =>
      'കൗണ്ടറിൽ എണ്ണുന്നതിനുള്ള തുക അടുത്ത ബില്ലിൽ അടച്ചാൽ മതി.';

  @override
  String amenitiesPriceEach(String price) {
    return 'ഒന്നിന് $price';
  }

  @override
  String amenitiesPriceFrom(String price) {
    return '$price മുതൽ';
  }

  @override
  String amenitiesPriceOnStart(String price) {
    return 'ഉപയോഗം തുടങ്ങുമ്പോൾ $price നിങ്ങളുടെ അടുത്ത ബില്ലിൽ ചേർക്കും.';
  }

  @override
  String amenitiesPricePerBag(String price) {
    return 'ഒരു ബാഗിന് $price';
  }

  @override
  String amenitiesPricePerKg(String price) {
    return 'കിലോയ്ക്ക് $price';
  }

  @override
  String amenitiesReadyAboutAfterDropOff(int hours) {
    return 'ഏൽപ്പിച്ച് ഏകദേശം $hours മണിക്കൂറിൽ തയ്യാറാകും';
  }

  @override
  String amenitiesReadyAboutAfterYouDropOff(int hours) {
    return 'നിങ്ങൾ ഏൽപ്പിച്ച് ഏകദേശം $hours മണിക്കൂറിൽ തയ്യാറാകും.';
  }

  @override
  String amenitiesReadyBy(String day, String time) {
    return '$day, $time-ഓടെ തയ്യാറാകും';
  }

  @override
  String get amenitiesReadyToCollect =>
      'കൈപ്പറ്റാൻ തയ്യാർ. കൗണ്ടറിൽ നിങ്ങളുടെ കോഡ് കാണിക്കുക.';

  @override
  String amenitiesReply(String note) {
    return 'മറുപടി: $note';
  }

  @override
  String get amenitiesReportExample => 'ഉദാഹരണത്തിന്, ഒരു ഷർട്ട് കാണാനില്ല';

  @override
  String get amenitiesReportProblem => 'ഒരു പ്രശ്നം അറിയിക്കുക';

  @override
  String get amenitiesReportSent => 'കൗണ്ടറിലേക്ക് അയച്ചു';

  @override
  String get amenitiesRequestCancelled => 'അഭ്യർത്ഥന റദ്ദാക്കി';

  @override
  String amenitiesRuleCancel(int minutes, String fee) {
    return '$minutes മിനിറ്റ് മുമ്പുവരെ സൗജന്യമായി റദ്ദാക്കാം. അതിനുശേഷം ഫീസ് $fee.';
  }

  @override
  String get amenitiesRuleNoCharge => 'ഈ സമയത്തിന് ചാർജ് ഇല്ല.';

  @override
  String amenitiesRulePrice(String price) {
    return 'ഉപയോഗം തുടങ്ങിയാൽ $price നിങ്ങളുടെ അടുത്ത ബില്ലിൽ ചേർക്കും.';
  }

  @override
  String amenitiesRuleScan(int minutes) {
    return 'തുടങ്ങുന്ന സമയം മുതൽ $minutes മിനിറ്റിനുള്ളിൽ മെഷീനിലെ കോഡ് സ്കാൻ ചെയ്യുക, അല്ലെങ്കിൽ ഈ സമയം മറ്റുള്ളവർക്ക് നൽകും.';
  }

  @override
  String amenitiesRuleScanFee(int minutes, String fee) {
    return 'തുടങ്ങുന്ന സമയം മുതൽ $minutes മിനിറ്റിനുള്ളിൽ മെഷീനിലെ കോഡ് സ്കാൻ ചെയ്യുക, അല്ലെങ്കിൽ ഈ സമയം മറ്റുള്ളവർക്ക് നൽകുകയും $fee ഫീസ് ഈടാക്കുകയും ചെയ്യും.';
  }

  @override
  String get amenitiesScanAMachine => 'ഒരു മെഷീൻ സ്കാൻ ചെയ്യുക';

  @override
  String get amenitiesScanTimePassed => 'സ്കാൻ ചെയ്യാനുള്ള സമയം കഴിഞ്ഞു';

  @override
  String get amenitiesScanTitle => 'മെഷീൻ സ്കാൻ ചെയ്യുക';

  @override
  String get amenitiesScanToStart => 'തുടങ്ങാൻ സ്കാൻ ചെയ്യുക';

  @override
  String get amenitiesSend => 'അയയ്ക്കുക';

  @override
  String get amenitiesSending => 'അയയ്ക്കുന്നു…';

  @override
  String get amenitiesShowMyCode => 'എന്റെ കോഡ് കാണിക്കുക';

  @override
  String amenitiesSlotFree(int count) {
    return '$count ഒഴിവ്';
  }

  @override
  String get amenitiesSlotFull => 'ഒഴിവില്ല';

  @override
  String get amenitiesSlotYours => 'നിങ്ങളുടേത്';

  @override
  String get amenitiesSlotsLoadFailed =>
      'സമയങ്ങൾ ലോഡ് ചെയ്യാനായില്ല. വീണ്ടും ശ്രമിക്കുക';

  @override
  String amenitiesSlotsNoCharge(String length) {
    return 'ചാർജ് ഇല്ല. ഓരോ തവണയും $length.';
  }

  @override
  String amenitiesSlotsPrice(String price, String length) {
    return 'ഓരോ തവണയും $price, അടുത്ത ബില്ലിൽ ചേർക്കും. ഓരോന്നും $length.';
  }

  @override
  String amenitiesStartedOn(String unit) {
    return '$unit പ്രവർത്തിച്ചു തുടങ്ങി';
  }

  @override
  String amenitiesStartsIn(String length) {
    return 'തുടങ്ങാൻ ഇനി $length';
  }

  @override
  String get amenitiesStatusCancelledLate => 'വൈകി റദ്ദാക്കി';

  @override
  String get amenitiesStatusMissed => 'പാഴായി';

  @override
  String get amenitiesStatusUsed => 'ഉപയോഗിച്ചു';

  @override
  String get amenitiesStepAsked => 'ചോദിച്ചു';

  @override
  String get amenitiesStepReady => 'തയ്യാർ';

  @override
  String amenitiesStepSemantics(String name, int step, int total) {
    return '$name, ഘട്ടം $step/$total';
  }

  @override
  String get amenitiesStepWithStaff => 'പണിയിൽ';

  @override
  String amenitiesStripSemantics(int free, int total) {
    return 'ഇന്ന് $total സമയങ്ങളിൽ $free എണ്ണം ഒഴിവുണ്ട്';
  }

  @override
  String get amenitiesTimeLeftToScan => 'സ്കാൻ ചെയ്യാൻ ബാക്കിയുള്ള സമയം';

  @override
  String get amenitiesTimeUntilNewCode => 'പുതിയ കോഡ് വരാനുള്ള സമയം';

  @override
  String get amenitiesTitle => 'സൗകര്യങ്ങൾ';

  @override
  String get amenitiesTomorrow => 'നാളെ';

  @override
  String get amenitiesTryAgain => 'വീണ്ടും ശ്രമിക്കുക';

  @override
  String amenitiesUntilDate(String time, String date) {
    return '$time വരെ, $date';
  }

  @override
  String get amenitiesWaitingAnswer => 'മറുപടിക്കായി കാത്തിരിക്കുന്നു.';

  @override
  String get amenitiesWhatIsWrong => 'എന്താണ് പ്രശ്നം?';

  @override
  String amenitiesYouReported(String message) {
    return 'നിങ്ങൾ അറിയിച്ചത്: $message';
  }

  @override
  String get amenitiesYourQrCode => 'നിങ്ങളുടെ QR കോഡ്';

  @override
  String get authBirthdate => 'ജനനത്തീയതി (ഓപ്ഷണൽ)';

  @override
  String get authBirthdateFormat => 'മാസം/ദിവസം/വർഷം';

  @override
  String get authConfirmNewPassword => 'പുതിയ പാസ്‌വേഡ് സ്ഥിരീകരിക്കുക';

  @override
  String get authCreateAccount => 'അക്കൗണ്ട് സൃഷ്ടിക്കുക';

  @override
  String get authCreateAccountLink =>
      'Pavio-യിൽ പുതിയ ആളാണോ? അക്കൗണ്ട് സൃഷ്ടിക്കുക';

  @override
  String get authCreateAccountTitle => 'അക്കൗണ്ട് സൃഷ്ടിക്കുക';

  @override
  String get authCreating => 'സൃഷ്ടിക്കുന്നു…';

  @override
  String get authEmail => 'ഇമെയിൽ';

  @override
  String get authEnterEmailPassword => 'നിങ്ങളുടെ ഇമെയിലും പാസ്‌വേഡും നൽകുക';

  @override
  String get authEnterFirstName => 'നിങ്ങളുടെ ആദ്യ പേര് നൽകുക';

  @override
  String get authEnterLastName => 'നിങ്ങളുടെ അവസാന പേര് നൽകുക';

  @override
  String get authEnterPasswordHint => 'പാസ്‌വേഡ് നൽകുക';

  @override
  String get authEnterResetCode => 'ഇമെയിലിൽ ലഭിച്ച റീസെറ്റ് കോഡ് നൽകുക';

  @override
  String get authFirstName => 'ആദ്യ പേര്';

  @override
  String get authFirstNameExample => 'ജോൺ';

  @override
  String get authForgotIntro =>
      'രജിസ്റ്റർ ചെയ്യാൻ ഉപയോഗിച്ച ഇമെയിൽ നൽകുക. അതിൽ അക്കൗണ്ട് ഉണ്ടെങ്കിൽ, ഞങ്ങൾ ഒരു റീസെറ്റ് കോഡ് അയയ്ക്കും.';

  @override
  String get authForgotPasswordLink => 'പാസ്‌വേഡ് മറന്നോ?';

  @override
  String get authForgotPasswordTitle => 'പാസ്‌വേഡ് മറന്നു';

  @override
  String get authHaveAccount => 'നേരത്തേ അക്കൗണ്ട് ഉണ്ടോ?';

  @override
  String get authInvalidEmail => 'ശരിയായ ഇമെയിൽ വിലാസം നൽകുക';

  @override
  String get authInvalidResetCode =>
      'ഈ കോഡ് തെറ്റാണ് അല്ലെങ്കിൽ കാലാവധി കഴിഞ്ഞു — പുതിയത് ആവശ്യപ്പെടുക';

  @override
  String get authLastName => 'അവസാന പേര്';

  @override
  String get authLastNameExample => 'സ്മിത്ത്';

  @override
  String get authLeaseEmail => 'വാടകക്കരാറിലെ ഇമെയിൽ';

  @override
  String get authLeaseEmailNote =>
      'ശ്രദ്ധിക്കുക: നിങ്ങളുടെ വാടകക്കരാറുമായി ബന്ധപ്പെട്ട ഇമെയിൽ വിലാസം തന്നെ ഉപയോഗിക്കണം.';

  @override
  String get authLeaseEmailWhy =>
      'ഇതുവഴിയാണ് നിങ്ങളെ നിങ്ങളുടെ പ്രോപ്പർട്ടിയുമായി ബന്ധിപ്പിക്കുന്നത്. അപേക്ഷിച്ചപ്പോൾ ഏത് ഇമെയിൽ വിലാസമാണ് നൽകിയതെന്ന് ഓർമ്മയില്ലെങ്കിൽ, ദയവായി പ്രോപ്പർട്ടി മാനേജരെ ബന്ധപ്പെടുക.';

  @override
  String get authLogIn => 'സൈൻ ഇൻ';

  @override
  String get authLogInLink => 'സൈൻ ഇൻ ചെയ്യുക';

  @override
  String get authLoggingIn => 'സൈൻ ഇൻ ചെയ്യുന്നു…';

  @override
  String get authLoginSubtitle =>
      'വാടക അടയ്ക്കാനും പരാതികൾ നൽകാനും താമസകാര്യങ്ങൾ നോക്കാനും സൈൻ ഇൻ ചെയ്യുക.';

  @override
  String get authNetworkError =>
      'നെറ്റ്‌വർക്ക് പിശക് — കണക്ഷൻ പരിശോധിച്ച് വീണ്ടും ശ്രമിക്കുക';

  @override
  String get authNewPassword => 'പുതിയ പാസ്‌വേഡ്';

  @override
  String get authNewPasswordHint => 'പുതിയ പാസ്‌വേഡ് നൽകുക';

  @override
  String get authPassword => 'പാസ്‌വേഡ്';

  @override
  String get authPasswordHint => 'നിങ്ങളുടെ പാസ്‌വേഡ്';

  @override
  String get authPasswordMismatch => 'പാസ്‌വേഡുകൾ ഒത്തുപോകുന്നില്ല';

  @override
  String get authPasswordResetDone =>
      'പാസ്‌വേഡ് മാറ്റി — പുതിയ പാസ്‌വേഡ് ഉപയോഗിച്ച് സൈൻ ഇൻ ചെയ്യുക';

  @override
  String get authPasswordRules =>
      'കുറഞ്ഞത് 8 അക്ഷരങ്ങൾ, 1 ഇംഗ്ലീഷ് ചെറിയക്ഷരം, 1 ഇംഗ്ലീഷ് വലിയക്ഷരം, 1 അക്കം, 1 പ്രത്യേക ചിഹ്നം';

  @override
  String get authReenterPasswordHint => 'പാസ്‌വേഡ് വീണ്ടും നൽകുക';

  @override
  String get authResetCode => 'റീസെറ്റ് കോഡ്';

  @override
  String get authResetCodeHint => 'ഇമെയിലിലെ കോഡ് ഒട്ടിക്കുക';

  @override
  String get authResetCodeSent =>
      'ആ ഇമെയിലിൽ അക്കൗണ്ട് ഉണ്ടെങ്കിൽ, ഞങ്ങൾ ഒരു റീസെറ്റ് കോഡ് അയച്ചിട്ടുണ്ട്.';

  @override
  String get authResetIntro =>
      'ഞങ്ങൾ ഇമെയിലിൽ അയച്ച കോഡും പുതിയ പാസ്‌വേഡും നൽകുക.';

  @override
  String get authResetPassword => 'പാസ്‌വേഡ് റീസെറ്റ് ചെയ്യുക';

  @override
  String get authResetting => 'റീസെറ്റ് ചെയ്യുന്നു…';

  @override
  String get authSendResetCode => 'റീസെറ്റ് കോഡ് അയയ്ക്കുക';

  @override
  String get authSending => 'അയയ്ക്കുന്നു…';

  @override
  String get authWeakPassword =>
      'പാസ്‌വേഡ് താഴെ പറഞ്ഞ നിബന്ധനകൾ പാലിക്കുന്നില്ല';

  @override
  String get authWelcomeBack => 'വീണ്ടും സ്വാഗതം';

  @override
  String get commonCancel => 'റദ്ദാക്കുക';

  @override
  String get commonClose => 'അടയ്ക്കുക';

  @override
  String commonDaysAgo(int days) {
    return '$days ദിവസം മുമ്പ്';
  }

  @override
  String get commonHidePassword => 'പാസ്‌വേഡ് മറയ്ക്കുക';

  @override
  String get commonRequestFailed => 'അഭ്യർത്ഥന പരാജയപ്പെട്ടു';

  @override
  String get commonRetry => 'വീണ്ടും ശ്രമിക്കുക';

  @override
  String get commonSave => 'സേവ് ചെയ്യുക';

  @override
  String get commonShowPassword => 'പാസ്‌വേഡ് കാണിക്കുക';

  @override
  String get commonToday => 'ഇന്ന്';

  @override
  String get commonYesterday => 'ഇന്നലെ';

  @override
  String get complaintsAddUpdate => 'ഒരു സന്ദേശം ചേർക്കുക…';

  @override
  String get complaintsCategoryCleaning => 'വൃത്തിയാക്കൽ';

  @override
  String get complaintsCategoryElectrical => 'ഇലക്ട്രിക്കൽ';

  @override
  String get complaintsCategoryFurniture => 'ഫർണിച്ചർ';

  @override
  String get complaintsCategoryInternet => 'ഇന്റർനെറ്റ്';

  @override
  String get complaintsCategoryLabel => 'വിഭാഗം';

  @override
  String get complaintsCategoryNoise => 'ശബ്ദശല്യം';

  @override
  String get complaintsCategoryOther => 'മറ്റുള്ളവ';

  @override
  String get complaintsCategoryPlumbing => 'പ്ലംബിംഗ്';

  @override
  String complaintsCategoryRoom(String category, String room) {
    return '$category · മുറി $room';
  }

  @override
  String get complaintsDescribeIssue => 'പ്രശ്നം വിവരിക്കുക';

  @override
  String get complaintsDescription => 'വിവരണം';

  @override
  String get complaintsEmptyOpen =>
      'തുറന്ന പരാതികളില്ല — പരാതി നൽകാൻ \"പുതിയ പരാതി\" അമർത്തുക.';

  @override
  String get complaintsEmptyResolved => 'പരിഹരിച്ച പരാതികൾ ഇതുവരെ ഇല്ല.';

  @override
  String get complaintsLoadFailed =>
      'നിങ്ങളുടെ പരാതികൾ ലോഡ് ചെയ്യാനായില്ല — വീണ്ടും ശ്രമിക്കുക';

  @override
  String get complaintsNewRequest => 'പുതിയ പരാതി';

  @override
  String get complaintsNoReply => 'ഇതുവരെ മറുപടിയില്ല';

  @override
  String get complaintsNoUpdates =>
      'ഇതുവരെ അപ്ഡേറ്റുകളില്ല — പ്രോപ്പർട്ടി മാനേജർ ഇവിടെ മറുപടി നൽകും.';

  @override
  String complaintsOpenTab(int count) {
    return 'തുറന്നവ · $count';
  }

  @override
  String get complaintsPropertyManager => 'പ്രോപ്പർട്ടി മാനേജർ';

  @override
  String complaintsResolvedTab(int count) {
    return 'പരിഹരിച്ചവ · $count';
  }

  @override
  String get complaintsSendFailed => 'അയയ്ക്കാനായില്ല — വീണ്ടും ശ്രമിക്കുക';

  @override
  String get complaintsStatusInProgress => 'പുരോഗതിയിൽ';

  @override
  String get complaintsStatusOpen => 'തുറന്നത്';

  @override
  String get complaintsStatusResolved => 'പരിഹരിച്ചു';

  @override
  String get complaintsSubmit => 'സമർപ്പിക്കുക';

  @override
  String get complaintsSubmitFailed =>
      'സമർപ്പിക്കാനായില്ല — വീണ്ടും ശ്രമിക്കുക';

  @override
  String get complaintsSubmitting => 'സമർപ്പിക്കുന്നു…';

  @override
  String get complaintsTitle => 'പരാതികൾ';

  @override
  String get complaintsUpdatesLoadFailed =>
      'അപ്ഡേറ്റുകൾ ലോഡ് ചെയ്യാനായില്ല — വീണ്ടും ശ്രമിക്കുക';

  @override
  String get complaintsYou => 'നിങ്ങൾ';

  @override
  String get contactsCall => 'വിളിക്കുക';

  @override
  String get contactsEmpty => 'ഇതുവരെ കോൺടാക്റ്റുകളില്ല';

  @override
  String get contactsLoadFailed =>
      'പ്രോപ്പർട്ടിയിലെ കോൺടാക്റ്റുകൾ ലോഡ് ചെയ്യാനായില്ല — വീണ്ടും ശ്രമിക്കുക';

  @override
  String contactsNoEmailApp(String email) {
    return 'ഇമെയിൽ ആപ്പ് കണ്ടെത്തിയില്ല — $email എന്ന വിലാസത്തിലേക്ക് നേരിട്ട് എഴുതുക';
  }

  @override
  String contactsNoPhoneApp(String phone) {
    return 'ഫോൺ ആപ്പ് കണ്ടെത്തിയില്ല — $phone എന്ന നമ്പറിൽ നേരിട്ട് വിളിക്കുക';
  }

  @override
  String get contactsRoleManager => 'പ്രോപ്പർട്ടി മാനേജർ';

  @override
  String get contactsRoleOwner => 'ഉടമ';

  @override
  String get contactsTitle => 'കോൺടാക്റ്റുകൾ';

  @override
  String get documentsDelete => 'ഇല്ലാതാക്കുക…';

  @override
  String get documentsDownload => 'ഡൗൺലോഡ്';

  @override
  String get documentsEmpty =>
      'ഇതുവരെ രേഖകളില്ല — തിരിച്ചറിയൽ രേഖയോ മറ്റു രേഖകളോ ചേർക്കാൻ \"രേഖ അപ്‌ലോഡ് ചെയ്യുക\" അമർത്തുക.';

  @override
  String get documentsLoadFailed =>
      'നിങ്ങളുടെ രേഖകൾ ലോഡ് ചെയ്യാനായില്ല — വീണ്ടും ശ്രമിക്കുക';

  @override
  String get documentsOpenFailed => 'തുറക്കാനായില്ല — വീണ്ടും ശ്രമിക്കുക';

  @override
  String get documentsRejected => 'നിരസിച്ചു';

  @override
  String documentsRejectedWithNote(String note) {
    return 'നിരസിച്ചു — $note';
  }

  @override
  String get documentsRemove => 'നീക്കം ചെയ്യുക';

  @override
  String documentsRemoveBody(String name) {
    return '\"$name\" സ്ഥിരമായി നീക്കം ചെയ്യും. ഇത് പഴയപടിയാക്കാനാകില്ല.';
  }

  @override
  String get documentsRemoveTitle => 'രേഖ നീക്കം ചെയ്യണോ?';

  @override
  String get documentsShare => 'പങ്കിടുക';

  @override
  String get documentsShareFailed => 'പങ്കിടാനായില്ല — വീണ്ടും ശ്രമിക്കുക';

  @override
  String get documentsTitle => 'രേഖകൾ';

  @override
  String get documentsUpload => 'രേഖ അപ്‌ലോഡ് ചെയ്യുക';

  @override
  String get documentsUploadFailed =>
      'അപ്‌ലോഡ് ചെയ്യാനായില്ല — വീണ്ടും ശ്രമിക്കുക';

  @override
  String get documentsUploading => 'അപ്‌ലോഡ് ചെയ്യുന്നു…';

  @override
  String get documentsVisibility =>
      'നിങ്ങൾ അപ്‌ലോഡ് ചെയ്യുന്ന രേഖകൾ പ്രോപ്പർട്ടി മാനേജർക്ക് കാണാം.';

  @override
  String get foodAwayDays => 'നിങ്ങൾ ഇല്ലാത്ത ദിവസങ്ങൾ';

  @override
  String get foodFirstDayAway => 'ഇല്ലാത്ത ആദ്യ ദിവസം';

  @override
  String get foodLastDayAway => 'ഇല്ലാത്ത അവസാന ദിവസം';

  @override
  String get foodNotPaused => 'ഭക്ഷണം നിർത്തിവച്ചിട്ടില്ല';

  @override
  String foodCancelItemTitle(String item) {
    return '$item റദ്ദാക്കണോ?';
  }

  @override
  String get foodCancelOrder => 'ഓർഡർ റദ്ദാക്കുക';

  @override
  String get foodCancelPause => 'ഇടവേള റദ്ദാക്കുക';

  @override
  String get foodCannotLeave => 'ഈ പ്ലാനിൽ നിന്ന് പിന്മാറാനാവില്ല.';

  @override
  String foodChangeUntil(String when) {
    return '$when വരെ മാറ്റാം';
  }

  @override
  String get foodChooseItem => 'ഒരു വിഭവം തിരഞ്ഞെടുക്കുക';

  @override
  String get foodClosedForChanges => 'ഇനി മാറ്റാനാവില്ല';

  @override
  String get foodCodeHint => 'ഭക്ഷണം വാങ്ങുന്നിടത്ത് ഇത് കാണിക്കുക.';

  @override
  String foodCutoffWhen(String time, String day) {
    return '$day $time';
  }

  @override
  String foodDayRange(String start, String end) {
    return '$start മുതൽ $end വരെ';
  }

  @override
  String get foodEatAfterAll => 'ഭക്ഷണം വേണം';

  @override
  String get foodEndPause => 'ഇടവേള അവസാനിപ്പിക്കുക';

  @override
  String foodEndsOn(String date) {
    return '$date-ന് അവസാനിക്കും';
  }

  @override
  String get foodEveryoneOnPlan => 'ഇവിടെയുള്ള എല്ലാവരും ഈ പ്ലാനിലാണ്.';

  @override
  String foodExtraWith(String meal, String day) {
    return '$day $meal: അധിക വിഭവം';
  }

  @override
  String foodGoesOnInvoice(String when) {
    return 'നിങ്ങളുടെ അടുത്ത ബില്ലിൽ ചേർക്കും. $when വരെ റദ്ദാക്കാം.';
  }

  @override
  String get foodJoinAgain => 'വീണ്ടും ചേരുക';

  @override
  String foodJoinBody(String price, String date) {
    return 'മാസം $price, വാടകയോടൊപ്പം ബിൽ ചെയ്യും. $date-ന് തുടങ്ങും, അന്നുമുതലുള്ള ദിവസങ്ങൾക്ക് മാത്രം അടച്ചാൽ മതി.';
  }

  @override
  String foodJoinNamed(String name) {
    return '$name പ്ലാനിൽ ചേരുക';
  }

  @override
  String get foodJoinPlan => 'പ്ലാനിൽ ചേരുക';

  @override
  String foodJoinTitle(String name) {
    return '$name പ്ലാനിൽ ചേരണോ?';
  }

  @override
  String get foodLeaveBody =>
      'ഇതിനകം പാചകം തുടങ്ങിയ ഭക്ഷണം ലഭിക്കും. പണമടച്ചതും നിങ്ങൾ കഴിക്കാത്തതുമായ ദിവസങ്ങളുടെ തുക അടുത്ത ബില്ലിൽ നിന്ന് കുറയ്ക്കും.';

  @override
  String get foodLeavePlan => 'പ്ലാൻ ഉപേക്ഷിക്കുക';

  @override
  String get foodLeaveThePlan => 'പ്ലാൻ ഉപേക്ഷിക്കുക';

  @override
  String foodLeaveTitle(String name) {
    return '$name പ്ലാൻ ഉപേക്ഷിക്കണോ?';
  }

  @override
  String get foodLeft => 'നിങ്ങൾ പ്ലാൻ ഉപേക്ഷിച്ചു';

  @override
  String foodLeftCount(int count) {
    return '$count ബാക്കി';
  }

  @override
  String foodListAnd(String rest, String last) {
    return '$rest, $last എന്നിവ';
  }

  @override
  String foodMealBackOn(String meal, String day) {
    return '$day $meal വീണ്ടും ഉണ്ട്';
  }

  @override
  String get foodMealPlans => 'ഭക്ഷണ പ്ലാനുകൾ';

  @override
  String foodMealSkipped(String meal, String day) {
    return '$day $meal ഒഴിവാക്കി';
  }

  @override
  String foodMealSkippedCredit(String meal, String day, String amount) {
    return '$day $meal ഒഴിവാക്കി. അടുത്ത ബില്ലിൽ നിന്ന് $amount കുറയ്ക്കും';
  }

  @override
  String foodMealsEveryDay(String meals) {
    return '$meals, എല്ലാ ദിവസവും';
  }

  @override
  String foodMealsPaused(String days) {
    return 'ഭക്ഷണം നിർത്തിവച്ചു: $days';
  }

  @override
  String get foodMenuNotSet => 'മെനു ഇതുവരെ ചേർത്തിട്ടില്ല';

  @override
  String get foodNoMealsHere => 'ഇവിടെ ഇതുവരെ ഭക്ഷണം നൽകുന്നില്ല.';

  @override
  String get foodNonVegetarian => 'നോൺ-വെജിറ്റേറിയൻ';

  @override
  String get foodOneLess => 'ഒന്ന് കുറയ്ക്കുക';

  @override
  String get foodOneMore => 'ഒന്ന് കൂട്ടുക';

  @override
  String get foodOrderCancelled => 'ഓർഡർ റദ്ദാക്കി';

  @override
  String get foodOrderExtra => 'അധികം ഓർഡർ ചെയ്യുക';

  @override
  String get foodOrderFailed =>
      'ഓർഡർ ചെയ്യാനായില്ല. കണക്ഷൻ പരിശോധിച്ച് വീണ്ടും ശ്രമിക്കുക';

  @override
  String foodOrderFor(String price) {
    return '$price-ന് ഓർഡർ ചെയ്യുക';
  }

  @override
  String get foodOrdered => 'ഓർഡർ ചെയ്തു';

  @override
  String get foodOrdering => 'ഓർഡർ ചെയ്യുന്നു…';

  @override
  String get foodPause => 'നിർത്തിവയ്ക്കുക';

  @override
  String get foodPauseEnded => 'ഇടവേള അവസാനിപ്പിച്ചു';

  @override
  String get foodPauseSomeDays => 'കുറച്ച് ദിവസത്തേക്ക് നിർത്തിവയ്ക്കുക';

  @override
  String foodPausedRange(String days) {
    return 'നിർത്തിവച്ചു: $days';
  }

  @override
  String foodPricePerMonth(String price) {
    return 'മാസം $price';
  }

  @override
  String get foodRemindMe =>
      'ഭക്ഷണ ഓർഡർ അവസാനിക്കുന്നതിന് മുമ്പ് ഓർമ്മിപ്പിക്കുക';

  @override
  String get foodRemindersOff => 'ഓർമ്മപ്പെടുത്തലുകൾ ഓഫാക്കി';

  @override
  String get foodRemindersOn => 'ഓർമ്മപ്പെടുത്തലുകൾ ഓണാക്കി';

  @override
  String get foodSkipAllowed => 'നിങ്ങൾക്ക് ഭക്ഷണം ഒഴിവാക്കാം.';

  @override
  String foodSkipAllowedLimited(int count) {
    return 'നിങ്ങൾക്ക് ഭക്ഷണം ഒഴിവാക്കാം, മാസം പരമാവധി $count തവണ.';
  }

  @override
  String foodSkipCredit(String amount) {
    return 'ഒരു ഭക്ഷണം ഒഴിവാക്കിയാൽ $amount തിരികെ ലഭിക്കും.';
  }

  @override
  String foodSkipCreditLimited(String amount, int count) {
    return 'ഒരു ഭക്ഷണം ഒഴിവാക്കിയാൽ $amount തിരികെ ലഭിക്കും, മാസം പരമാവധി $count തവണ.';
  }

  @override
  String get foodSkipThisMeal => 'ഈ ഭക്ഷണം ഒഴിവാക്കുക';

  @override
  String foodSkippedThisPeriod(int used) {
    return 'ഈ ബില്ലിംഗ് കാലയളവിൽ $used ഒഴിവാക്കി';
  }

  @override
  String foodSkipsUsed(int used, int max) {
    return 'ഈ ബില്ലിംഗ് കാലയളവിൽ $max-ൽ $used ഒഴിവാക്കൽ ഉപയോഗിച്ചു';
  }

  @override
  String get foodSoldOut => 'തീർന്നു';

  @override
  String get foodStandingCollected => 'കൈപ്പറ്റി';

  @override
  String get foodStandingOnPlan => 'നിങ്ങളുടെ പ്ലാനിലുണ്ട്';

  @override
  String get foodStandingPaused => 'നിർത്തിവച്ചു';

  @override
  String get foodStandingSkipped => 'ഒഴിവാക്കി';

  @override
  String foodStartsOn(String date) {
    return '$date-ന് തുടങ്ങും';
  }

  @override
  String get foodStayOnIt => 'പ്ലാനിൽ തുടരുക';

  @override
  String get foodTitle => 'ഭക്ഷണം';

  @override
  String get foodVegetarian => 'വെജിറ്റേറിയൻ';

  @override
  String foodWouldStartOn(String date) {
    return '$date-ന് തുടങ്ങും';
  }

  @override
  String foodYouAreOn(String name) {
    return 'നിങ്ങൾ $name പ്ലാനിലാണ്';
  }

  @override
  String get guestsAdd => 'ചേർക്കുക';

  @override
  String get guestsAddAGuest => 'അതിഥിയെ ചേർക്കുക';

  @override
  String get guestsAddFailed => 'ചേർക്കാനായില്ല — വീണ്ടും ശ്രമിക്കുക';

  @override
  String get guestsAddTitle => 'അതിഥിയെ ചേർക്കുക';

  @override
  String get guestsAdding => 'ചേർക്കുന്നു…';

  @override
  String get guestsDelete => 'നീക്കം ചെയ്യുക';

  @override
  String get guestsDenied => 'പ്രവേശനം നിഷേധിച്ചു';

  @override
  String get guestsDeparted => 'പോയി';

  @override
  String guestsDepartedAt(String time) {
    return 'പോയ സമയം: $time';
  }

  @override
  String get guestsEmptyMessage =>
      'നിങ്ങളുടെ സന്ദർശകനെ ഇവിടെ ചേർക്കുക; അവർ വരുന്ന കാര്യം ഫ്രണ്ട് ഡെസ്ക് അറിയും. ഈ പട്ടിക നിങ്ങൾക്കും നിങ്ങളുടെ പ്രോപ്പർട്ടി മാനേജർക്കും മാത്രമേ കാണാനാകൂ.';

  @override
  String get guestsEmptyTitle => 'ആരെങ്കിലും വരാനുണ്ടോ?';

  @override
  String get guestsEnterName => 'പേര് നൽകുക';

  @override
  String get guestsInside => 'അകത്ത്';

  @override
  String guestsInsideSince(String time) {
    return '$time മുതൽ അകത്തുണ്ട്';
  }

  @override
  String get guestsLoadFailed =>
      'നിങ്ങളുടെ അതിഥികളുടെ പട്ടിക ലോഡ് ചെയ്യാനായില്ല — വീണ്ടും ശ്രമിക്കുക';

  @override
  String get guestsName => 'പേര്';

  @override
  String get guestsNotArrived => 'എത്തിയിട്ടില്ല';

  @override
  String get guestsNotesOptional => 'കുറിപ്പുകൾ (ഓപ്ഷണൽ)';

  @override
  String get guestsPhoneOptional => 'ഫോൺ (ഓപ്ഷണൽ)';

  @override
  String get guestsPickDate => 'സന്ദർശന തീയതി തിരഞ്ഞെടുക്കുക';

  @override
  String get guestsRemove => 'നീക്കം ചെയ്യുക';

  @override
  String guestsRemoveBody(String name) {
    return '\"$name\" നിങ്ങളുടെ അതിഥി പട്ടികയിൽ നിന്ന് നീക്കം ചെയ്യും. ഇത് പഴയപടിയാക്കാനാകില്ല.';
  }

  @override
  String get guestsRemoveFailed => 'നീക്കം ചെയ്യാനായില്ല — വീണ്ടും ശ്രമിക്കുക';

  @override
  String get guestsRemoveTitle => 'അതിഥിയെ നീക്കം ചെയ്യണോ?';

  @override
  String get guestsTitle => 'അതിഥികൾ';

  @override
  String get guestsTryAgain => 'വീണ്ടും ശ്രമിക്കുക';

  @override
  String guestsVisitDate(String date) {
    return 'സന്ദർശന തീയതി: $date';
  }

  @override
  String get homeAccount => 'അക്കൗണ്ട്';

  @override
  String homeAcrossBills(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ബില്ലുകളിലായി',
      one: '$count ബില്ലിൽ',
    );
    return '$_temp0';
  }

  @override
  String get homeAllPaidUp => 'എല്ലാം അടച്ചുതീർത്തു';

  @override
  String get homeAlmostThere => 'ഏതാണ്ട് പൂർത്തിയായി';

  @override
  String homeAlmostThereBody(String who) {
    return 'നിങ്ങളുടെ അക്കൗണ്ട് തയ്യാറാണ്. നിങ്ങളെ മുറിയിൽ ചേർക്കാൻ പ്രോപ്പർട്ടി മാനേജറോട് ആവശ്യപ്പെടുക, ഈ ഇമെയിൽ നൽകുക: $who. ചേർത്തയുടൻ ഇവിടെയുള്ളതെല്ലാം തനിയെ തുറക്കും. കോഡ് ഒന്നും നൽകേണ്ടതില്ല.';
  }

  @override
  String get homeAlmostThereYou => 'നിങ്ങൾ സൈൻ അപ്പ് ചെയ്തത്';

  @override
  String get homeAmenities => 'സൗകര്യങ്ങൾ';

  @override
  String homeBed(String name) {
    return 'ബെഡ് $name';
  }

  @override
  String get homeBillsAndReceipts => 'ബില്ലുകളും രസീതുകളും';

  @override
  String get homeCheckAgain => 'വീണ്ടും പരിശോധിക്കുക';

  @override
  String get homeCheckingRent => 'നിങ്ങളുടെ വാടക പരിശോധിക്കുന്നു…';

  @override
  String get homeComingUp => 'വരാനിരിക്കുന്നവ';

  @override
  String get homeConnected => 'നിങ്ങൾ പ്രോപ്പർട്ടിയുമായി ബന്ധിപ്പിക്കപ്പെട്ടു!';

  @override
  String get homeConnectionCheckFailed =>
      'കണക്ഷൻ പരിശോധിക്കാനായില്ല — വീണ്ടും ശ്രമിക്കുക';

  @override
  String get homeContacts => 'കോൺടാക്റ്റുകൾ';

  @override
  String get homeCopyEmail => 'എന്റെ ഇമെയിൽ വിലാസം പകർത്തുക';

  @override
  String get homeDocuments => 'രേഖകൾ';

  @override
  String homeDropOffToday(String name) {
    return '$name: ഇന്ന് ഏൽപ്പിക്കുക';
  }

  @override
  String homeDueBy(String date) {
    return 'അടയ്ക്കേണ്ട തീയതി: $date';
  }

  @override
  String get homeDueNow => 'ഇപ്പോൾ അടയ്ക്കണം';

  @override
  String get homeDueToday => 'ഇന്ന് അടയ്ക്കണം';

  @override
  String get homeEmailCopied => 'ഇമെയിൽ വിലാസം പകർത്തി';

  @override
  String homeFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ഫയലുകൾ',
      one: '$count ഫയൽ',
    );
    return '$_temp0';
  }

  @override
  String get homeFood => 'ഭക്ഷണം';

  @override
  String get homeGreeting => 'നമസ്കാരം 🙏';

  @override
  String get homeGuests => 'അതിഥികൾ';

  @override
  String homeInUseUntil(String time) {
    return '$time വരെ ഉപയോഗത്തിൽ';
  }

  @override
  String homeLastChecked(String when) {
    return 'അവസാനം പരിശോധിച്ചത്: $when. പുതുക്കാനായില്ല.';
  }

  @override
  String homeLaundryReady(String name) {
    return '$name തയ്യാർ';
  }

  @override
  String get homeLease => 'കരാർ';

  @override
  String get homeLeaseAwaitingSignature =>
      'കരാർ നിങ്ങളുടെ ഒപ്പിനായി കാത്തിരിക്കുന്നു';

  @override
  String get homeLeaseDraft => 'കരട്';

  @override
  String homeLeaseEndsInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'നിങ്ങളുടെ കരാർ $days ദിവസത്തിനുള്ളിൽ അവസാനിക്കും',
      one: 'നിങ്ങളുടെ കരാർ $days ദിവസത്തിനുള്ളിൽ അവസാനിക്കും',
    );
    return '$_temp0';
  }

  @override
  String get homeLeaseEndsToday => 'നിങ്ങളുടെ കരാർ ഇന്ന് അവസാനിക്കുന്നു';

  @override
  String get homeLeaseSigned => 'ഒപ്പിട്ടു';

  @override
  String homeLeaseStatusEnds(String status, String date) {
    return '$status, അവസാന തീയതി $date';
  }

  @override
  String get homeLeaseTerminated => 'അവസാനിപ്പിച്ചു';

  @override
  String get homeMenuAndPlans => 'മെനുവും ഭക്ഷണ പ്ലാനുകളും';

  @override
  String get homeNoFiles => 'ഇതുവരെ ഫയലുകളില്ല';

  @override
  String get homeNoOpenRequests => 'തുറന്ന പരാതികളില്ല';

  @override
  String get homeNotConnectedYet =>
      'ഇതുവരെ ബന്ധിപ്പിച്ചിട്ടില്ല — മാനേജർ നിങ്ങളെ ചേർത്ത ശേഷം വീണ്ടും നോക്കുക.';

  @override
  String get homeNow => 'ഇപ്പോൾ';

  @override
  String homeOpenRequests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count തുറന്ന പരാതികൾ',
      one: '$count തുറന്ന പരാതി',
    );
    return '$_temp0';
  }

  @override
  String homeOverdueSince(String date) {
    return '$date മുതൽ കാലാവധി കഴിഞ്ഞു';
  }

  @override
  String homePayAmount(String amount) {
    return '$amount അടയ്ക്കുക';
  }

  @override
  String get homePayments => 'പേയ്‌മെന്റുകൾ';

  @override
  String homeReadyToCollect(String name) {
    return '$name: കൈപ്പറ്റാൻ തയ്യാറാണ്';
  }

  @override
  String homeReadyToStart(String unit) {
    return '$unit, തുടങ്ങാൻ തയ്യാർ';
  }

  @override
  String get homeRentLoadFailed => 'നിങ്ങളുടെ വാടക വിവരം ലോഡ് ചെയ്യാനായില്ല.';

  @override
  String homeRoom(String name) {
    return 'മുറി $name';
  }

  @override
  String homeServingUntil(String time) {
    return '$time വരെ വിളമ്പും';
  }

  @override
  String get homeTryAgain => 'വീണ്ടും ശ്രമിക്കുക';

  @override
  String get homeUnlocksWhenConnected => 'ബന്ധിപ്പിച്ചാൽ ഇവ ലഭ്യമാകും';

  @override
  String get homeUpdating => 'പുതുക്കുന്നു…';

  @override
  String get homeYourAccount => 'നിങ്ങളുടെ അക്കൗണ്ട്';

  @override
  String get homeYourStay => 'നിങ്ങളുടെ താമസം';

  @override
  String get kycAadhaarInvalid => 'നിങ്ങളുടെ 12 അക്ക Aadhaar നമ്പർ നൽകുക';

  @override
  String get kycAadhaarNumber => 'Aadhaar നമ്പർ';

  @override
  String get kycDifferentNumber => 'മറ്റൊരു Aadhaar നമ്പർ ഉപയോഗിക്കുക';

  @override
  String get kycEnterOtp => 'OTP നൽകുക';

  @override
  String get kycIntro =>
      'നിങ്ങളുടെ തിരിച്ചറിയൽ സ്ഥിരീകരിക്കാൻ ഞങ്ങൾ ഒരു ഒറ്റത്തവണ കോഡ് അയയ്ക്കും. നിങ്ങളുടെ മുഴുവൻ Aadhaar നമ്പർ ഒരിക്കലും സൂക്ഷിക്കില്ല — അവസാനത്തെ 4 അക്കങ്ങൾ മാത്രമേ സൂക്ഷിക്കൂ.';

  @override
  String get kycOtpIntro => 'Aadhaar സ്ഥിരീകരിക്കാൻ അയച്ച 6 അക്ക കോഡ് നൽകുക.';

  @override
  String get kycSendFailed =>
      'OTP അയയ്ക്കാനായില്ല — കണക്ഷൻ പരിശോധിച്ച് വീണ്ടും ശ്രമിക്കുക';

  @override
  String get kycSendOtp => 'OTP അയയ്ക്കുക';

  @override
  String get kycSending => 'അയയ്ക്കുന്നു…';

  @override
  String get kycTitle => 'തിരിച്ചറിയൽ സ്ഥിരീകരണം';

  @override
  String get kycUnavailable =>
      'നിങ്ങളുടെ പ്രോപ്പർട്ടിയിൽ ആപ്പ് വഴിയുള്ള Aadhaar സ്ഥിരീകരണം ലഭ്യമല്ല.';

  @override
  String get kycVerify => 'സ്ഥിരീകരിക്കുക';

  @override
  String get kycVerifyFailed =>
      'സ്ഥിരീകരിക്കാനായില്ല — കണക്ഷൻ പരിശോധിച്ച് വീണ്ടും ശ്രമിക്കുക';

  @override
  String get kycVerifyWithAadhaar => 'Aadhaar ഉപയോഗിച്ച് സ്ഥിരീകരിക്കുക';

  @override
  String get kycVerifying => 'സ്ഥിരീകരിക്കുന്നു…';

  @override
  String get languageLabel => 'ആപ്പ് ഭാഷ';

  @override
  String get leaseAgreeConsent =>
      'ഈ വാടകക്കരാറിലെ വ്യവസ്ഥകൾ ഞാൻ വായിച്ചു, അവ അംഗീകരിക്കുന്നു.';

  @override
  String get leaseAgreementTitle => 'വാടകക്കരാർ';

  @override
  String leaseDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ദിവസം ബാക്കി',
      one: '$count ദിവസം ബാക്കി',
    );
    return '$_temp0';
  }

  @override
  String get leaseDeposit => 'ഡെപ്പോസിറ്റ്';

  @override
  String get leaseEnded => 'കരാർ അവസാനിച്ചു';

  @override
  String get leaseFullName => 'നിയമപരമായ മുഴുവൻ പേര്';

  @override
  String get leaseFullNameHint => 'ഐഡിയിൽ ഉള്ളതുപോലെ';

  @override
  String get leaseLoadFailed => 'നിങ്ങളുടെ വാടക വിവരങ്ങൾ ലോഡ് ചെയ്യാനായില്ല';

  @override
  String get leaseLoadFailedRetry =>
      'നിങ്ങളുടെ വാടക വിവരങ്ങൾ ലോഡ് ചെയ്യാനായില്ല — വീണ്ടും ശ്രമിക്കുക';

  @override
  String get leaseMonthlyRent => 'മാസ വാടക';

  @override
  String leaseMonthsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count മാസം ബാക്കി',
      one: '$count മാസം ബാക്കി',
    );
    return '$_temp0';
  }

  @override
  String get leaseMovedIn => 'താമസം തുടങ്ങി';

  @override
  String get leaseNoAgreement => 'ഇതുവരെ കരാർ ഒന്നും ഇല്ല';

  @override
  String get leaseNoBed => 'ഇതുവരെ ബെഡ് നൽകിയിട്ടില്ല';

  @override
  String get leaseNoBilling => 'ബില്ലിംഗ് ഇതുവരെ സജ്ജമാക്കിയിട്ടില്ല';

  @override
  String get leaseNotCheckedIn => 'ഇതുവരെ ചെക്ക് ഇൻ ചെയ്തിട്ടില്ല';

  @override
  String get leaseOpenAgreementFailed =>
      'കരാർ തുറക്കാനായില്ല — വീണ്ടും ശ്രമിക്കുക';

  @override
  String get leaseOpening => 'തുറക്കുന്നു…';

  @override
  String get leasePerDay => '/ ദിവസം';

  @override
  String get leasePerMonth => '/ മാസം';

  @override
  String get leasePerWeek => '/ ആഴ്ച';

  @override
  String get leaseReadAgreement => 'കരാർ വായിക്കുക';

  @override
  String get leaseRent => 'വാടക';

  @override
  String get leaseReviewSign => 'വായിച്ച് ഒപ്പിടുക';

  @override
  String get leaseRoomAndBed => 'മുറിയും ബെഡും';

  @override
  String leaseRoomBedValue(String room, String bed) {
    return 'മുറി $room · ബെഡ് $bed';
  }

  @override
  String get leaseSecurityDeposit => 'സെക്യൂരിറ്റി ഡെപ്പോസിറ്റ്';

  @override
  String get leaseSessionExpired =>
      'നിങ്ങളുടെ സെഷൻ കാലഹരണപ്പെട്ടു — വീണ്ടും സൈൻ ഇൻ ചെയ്യുക';

  @override
  String get leaseSignFailed => 'കരാറിൽ ഒപ്പിടാനായില്ല — വീണ്ടും ശ്രമിക്കുക';

  @override
  String get leaseSignSubmit => 'ഒപ്പിട്ട് സമർപ്പിക്കുക';

  @override
  String get leaseSignatureNotice =>
      'മുകളിൽ നിങ്ങളുടെ പേര് ടൈപ്പ് ചെയ്ത് സമർപ്പിക്കുന്നത്, ഇൻഫർമേഷൻ ടെക്നോളജി ആക്ട്, 2000, സെക്ഷൻ 10A പ്രകാരം നിയമപരമായി ബാധകമായ ഇലക്ട്രോണിക് ഒപ്പാണ്.';

  @override
  String leaseSince(String date) {
    return '$date മുതൽ';
  }

  @override
  String get leaseStatusDraft => 'കരട്';

  @override
  String get leaseStatusSigned => 'ഒപ്പിട്ടു';

  @override
  String get leaseStatusTerminated => 'അവസാനിപ്പിച്ചു';

  @override
  String get leaseSubmitting => 'സമർപ്പിക്കുന്നു…';

  @override
  String get leaseTerm => 'കാലാവധി';

  @override
  String leaseTermRange(String start, String end) {
    return '$start മുതൽ $end വരെ';
  }

  @override
  String get leaseTermsAndConditions => 'നിബന്ധനകളും വ്യവസ്ഥകളും';

  @override
  String get leaseTitle => 'വാടകക്കരാർ';

  @override
  String get leaseTryAgain => 'വീണ്ടും ശ്രമിക്കുക';

  @override
  String get leaseYourRental => 'നിങ്ങളുടെ താമസം';

  @override
  String get paymentsAllInvoices => 'എല്ലാ ബില്ലുകളും';

  @override
  String get paymentsAmountDue => 'അടയ്ക്കാനുള്ള തുക';

  @override
  String get paymentsCaughtUp => 'എല്ലാം അടച്ചുകഴിഞ്ഞു.';

  @override
  String get paymentsDownloadPdf => 'PDF ഡൗൺലോഡ് ചെയ്യുക';

  @override
  String paymentsDueDate(String date) {
    return 'അടയ്ക്കേണ്ട തീയതി: $date';
  }

  @override
  String paymentsDueDateStatus(String date, String status) {
    return 'അടയ്ക്കേണ്ട തീയതി: $date · $status';
  }

  @override
  String get paymentsEntryDeposit => 'ഡെപ്പോസിറ്റ്';

  @override
  String get paymentsEntryPayment => 'പേയ്‌മെന്റ്';

  @override
  String paymentsEntryRent(String month) {
    return 'വാടക · $month';
  }

  @override
  String get paymentsFailed => 'പേയ്‌മെന്റ് പരാജയപ്പെട്ടു';

  @override
  String paymentsInCredit(String amount) {
    return 'നിങ്ങൾക്ക് $amount ക്രെഡിറ്റ് ബാക്കിയുണ്ട്.';
  }

  @override
  String get paymentsInvoice => 'ബിൽ';

  @override
  String paymentsInvoiceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ബില്ലുകൾ',
      one: '$count ബിൽ',
    );
    return '$_temp0';
  }

  @override
  String get paymentsInvoices => 'ബില്ലുകൾ';

  @override
  String get paymentsLoadError => 'ലോഡ് ചെയ്യാനായില്ല — വീണ്ടും ശ്രമിക്കുക';

  @override
  String get paymentsLoadFailed =>
      'നിങ്ങളുടെ കുടിശ്ശിക ലോഡ് ചെയ്യാനായില്ല — വീണ്ടും ശ്രമിക്കുക';

  @override
  String get paymentsMethodBankTransfer => 'ബാങ്ക് ട്രാൻസ്ഫർ';

  @override
  String get paymentsMethodCash => 'പണമായി';

  @override
  String get paymentsMethodOnline => 'ഓൺലൈൻ';

  @override
  String get paymentsNoActivity => 'സമീപകാല ഇടപാടുകളൊന്നുമില്ല';

  @override
  String get paymentsNoInvoices => 'ഇതുവരെ ബില്ലുകളില്ല';

  @override
  String get paymentsNotConfigured =>
      'പേയ്‌മെന്റ് സൗകര്യം ഇതുവരെ സജ്ജമാക്കിയിട്ടില്ല — പിന്നീട് ശ്രമിക്കുക';

  @override
  String get paymentsNotYetBilled => 'ബിൽ ആകാത്തവ';

  @override
  String get paymentsNothingRightNow => 'ഇപ്പോൾ അടയ്ക്കാൻ ഒന്നുമില്ല';

  @override
  String get paymentsNothingToPay => 'ഒന്നും അടയ്ക്കാനില്ല';

  @override
  String paymentsPaidOn(String date) {
    return 'അടച്ചത്: $date';
  }

  @override
  String get paymentsPay => 'അടയ്ക്കുക';

  @override
  String paymentsPayAmount(String amount) {
    return '$amount അടയ്ക്കുക';
  }

  @override
  String get paymentsPdfGetFailed => 'PDF ലഭിച്ചില്ല — വീണ്ടും ശ്രമിക്കുക';

  @override
  String get paymentsPdfOpenFailed => 'PDF തുറക്കാനായില്ല';

  @override
  String get paymentsRecent => 'സമീപകാല പേയ്‌മെന്റുകൾ';

  @override
  String get paymentsReconnect => 'വീണ്ടും കണക്ട് ചെയ്യുക';

  @override
  String get paymentsSeeDetails => 'വിശദാംശങ്ങൾ കാണുക';

  @override
  String paymentsSeeInvoices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ബില്ലുകൾ കാണുക',
      one: '$count ബിൽ കാണുക',
    );
    return '$_temp0';
  }

  @override
  String get paymentsStartFailed =>
      'പേയ്‌മെന്റ് തുടങ്ങാനായില്ല — വീണ്ടും ശ്രമിക്കുക';

  @override
  String get paymentsStatusCancelled => 'റദ്ദാക്കി';

  @override
  String get paymentsStatusPaid => 'അടച്ചു';

  @override
  String get paymentsStatusToPay => 'അടയ്ക്കാനുള്ളത്';

  @override
  String get paymentsSubmitted =>
      'പേയ്‌മെന്റ് സമർപ്പിച്ചു — ഉറപ്പാക്കാൻ അൽപ്പസമയത്തിനു ശേഷം താഴേക്ക് വലിച്ച് പുതുക്കുക';

  @override
  String get paymentsTitle => 'പേയ്‌മെന്റുകൾ';

  @override
  String get paymentsTotal => 'ആകെ';

  @override
  String get paymentsTransactionsFailed =>
      'സമീപകാല ഇടപാടുകൾ ലോഡ് ചെയ്യാനായില്ല';

  @override
  String get paymentsTryAgain => 'വീണ്ടും ശ്രമിക്കുക';

  @override
  String get paymentsUnbilledFailed =>
      'കഴിഞ്ഞ ബില്ലിന് ശേഷമുള്ള ചാർജുകൾ ലോഡ് ചെയ്യാനായില്ല';

  @override
  String paymentsUnbilledTotal(String amount) {
    return 'ആകെ $amount. ഇത് നിങ്ങളുടെ അടുത്ത ബില്ലിൽ ചേർക്കും.';
  }

  @override
  String get profileAccountDetails => 'അക്കൗണ്ട് വിവരങ്ങൾ';

  @override
  String get profileAccountTitle => 'അക്കൗണ്ട്';

  @override
  String get profileActionNeeded => 'നടപടി വേണം';

  @override
  String get profileAdd => 'ചേർക്കുക';

  @override
  String get profileAddContact => 'കോൺടാക്റ്റ് ചേർക്കുക';

  @override
  String get profileAdding => 'ചേർക്കുന്നു…';

  @override
  String get profileAppFeedback => 'ആപ്പ് അഭിപ്രായം';

  @override
  String get profileButtonLoading => 'ലോഡ് ചെയ്യുന്നു…';

  @override
  String get profileChangePassword => 'പാസ്‌വേഡ് മാറ്റുക';

  @override
  String get profileContactSaveFailed =>
      'സേവ് ചെയ്യാനായില്ല — വീണ്ടും ശ്രമിക്കുക';

  @override
  String get profileContactsLoadFailed =>
      'അടിയന്തര കോൺടാക്റ്റുകൾ ലോഡ് ചെയ്യാനായില്ല — വീണ്ടും ശ്രമിക്കുക';

  @override
  String get profileCurrentPassword => 'നിലവിലെ പാസ്‌വേഡ്';

  @override
  String get profileCurrentPasswordHint => 'നിലവിലെ പാസ്‌വേഡ്';

  @override
  String get profileCurrentPasswordWrong => 'നിലവിലെ പാസ്‌വേഡ് തെറ്റാണ്';

  @override
  String get profileDelete => 'ഇല്ലാതാക്കുക';

  @override
  String get profileDetailsSaved => 'അക്കൗണ്ട് വിവരങ്ങൾ പുതുക്കി';

  @override
  String get profileEditContact => 'കോൺടാക്റ്റ് തിരുത്തുക';

  @override
  String get profileEmergencyContacts => 'അടിയന്തര കോൺടാക്റ്റുകൾ';

  @override
  String get profileEnterCurrentPassword => 'നിലവിലെ പാസ്‌വേഡ് നൽകുക';

  @override
  String get profileFeedbackIntro =>
      'എന്താണ് നന്നായി പ്രവർത്തിക്കുന്നത്, എന്താണ് പ്രവർത്തിക്കാത്തത്, ആപ്പിൽ ഇനി എന്തു വേണം എന്ന് ഞങ്ങളോട് പറയുക.';

  @override
  String profileFeedbackSentAs(String email) {
    return '$email എന്ന വിലാസത്തിലേക്ക് ഇമെയിലായി അയയ്ക്കും';
  }

  @override
  String get profileIdentityVerification => 'തിരിച്ചറിയൽ സ്ഥിരീകരണം';

  @override
  String get profileLanguageEnglish => 'ഇംഗ്ലീഷ്';

  @override
  String get profileLanguageHindi => 'ഹിന്ദി';

  @override
  String get profileLanguageMalayalam => 'മലയാളം';

  @override
  String profileLanguageRow(String language) {
    return 'ഭാഷ: $language';
  }

  @override
  String get profileLanguageTamil => 'തമിഴ്';

  @override
  String get profileLanguageTelugu => 'തെലുങ്ക്';

  @override
  String get profileLanguageUpdateFailed =>
      'ഭാഷ മാറ്റാനായില്ല — വീണ്ടും ശ്രമിക്കുക';

  @override
  String profileLegalUpdated(String date) {
    return 'അവസാനം പുതുക്കിയത്: $date';
  }

  @override
  String get profileLoadFailed => 'നിങ്ങളുടെ പ്രൊഫൈൽ ലോഡ് ചെയ്യാനായില്ല';

  @override
  String get profileLoadFailedRetry =>
      'നിങ്ങളുടെ പ്രൊഫൈൽ ലോഡ് ചെയ്യാനായില്ല — വീണ്ടും ശ്രമിക്കുക';

  @override
  String get profileMessagesBody =>
      'പേയ്‌മെന്റ് വിവരങ്ങൾ പോലെ, വാടകയെയും താമസത്തെയും കുറിച്ചുള്ള സന്ദേശങ്ങൾ നിങ്ങൾ രജിസ്റ്റർ ചെയ്ത ഫോൺ നമ്പറിലേക്ക് അയച്ചേക്കാം — ഇത് ഇപ്പോൾ ആപ്പിൽ നിന്ന് ഓഫ് ചെയ്യാനാകില്ല.';

  @override
  String get profileMessagesTitle => 'WhatsApp, SMS സന്ദേശങ്ങൾ';

  @override
  String get profileName => 'പേര്';

  @override
  String get profileNamePhoneRequired => 'പേരും ഫോൺ നമ്പറും നൽകണം';

  @override
  String get profileNoEmail => 'ഇമെയിൽ ചേർത്തിട്ടില്ല';

  @override
  String get profileNoEmergencyContacts =>
      'ഇതുവരെ അടിയന്തര കോൺടാക്റ്റുകളില്ല — ചേർക്കാൻ \"കോൺടാക്റ്റ് ചേർക്കുക\" അമർത്തുക.';

  @override
  String get profileNoProperty => 'പ്രോപ്പർട്ടി വിവരം ഇല്ല';

  @override
  String get profileNotVerified => 'സ്ഥിരീകരിച്ചിട്ടില്ല';

  @override
  String get profileNotifications => 'അറിയിപ്പുകൾ';

  @override
  String get profileNotificationsIntro =>
      'ഓരോ അറിയിപ്പും വെവ്വേറെ ക്രമീകരിക്കാൻ ഇതുവരെ സൗകര്യമില്ല — നിലവിൽ ഓണായിരിക്കുന്നവ ഇതാ.';

  @override
  String get profileOpeningEmail => 'നിങ്ങളുടെ ഇമെയിൽ ആപ്പ് തുറക്കുന്നു…';

  @override
  String get profileOptional => 'ഓപ്ഷണൽ';

  @override
  String get profileOtpExpired => 'OTP കാലാവധി കഴിഞ്ഞു — വീണ്ടും ശ്രമിക്കുക';

  @override
  String get profilePasswordMinHint => 'കുറഞ്ഞത് 8 അക്ഷരങ്ങൾ';

  @override
  String get profilePasswordTooShort => 'കുറഞ്ഞത് 8 അക്ഷരങ്ങൾ വേണം';

  @override
  String get profilePasswordUpdated => 'പാസ്‌വേഡ് മാറ്റി';

  @override
  String get profilePending => 'തീർപ്പാകാത്തത്';

  @override
  String get profilePermanentAddress => 'സ്ഥിരം വിലാസം';

  @override
  String get profilePhone => 'ഫോൺ';

  @override
  String get profilePreferredLanguage => 'ഇഷ്ട ഭാഷ';

  @override
  String get profilePrimary => 'പ്രധാനം';

  @override
  String get profilePrivacyPolicy => 'സ്വകാര്യതാ നയം';

  @override
  String get profileProperty => 'പ്രോപ്പർട്ടി';

  @override
  String get profilePushBody =>
      'ഇൻസ്റ്റാൾ ചെയ്തപ്പോൾ അനുമതി നൽകിയിട്ടുണ്ടെങ്കിൽ, പ്രോപ്പർട്ടി മാനേജർക്കോ ആപ്പിനോ നിങ്ങളെ അറിയിക്കാൻ എന്തെങ്കിലും ഉള്ളപ്പോൾ ഈ ഫോണിലേക്ക് അയയ്ക്കും.';

  @override
  String get profilePushTitle => 'പുഷ് അറിയിപ്പുകൾ';

  @override
  String get profileRelationship => 'ബന്ധം (ഓപ്ഷണൽ)';

  @override
  String get profileRelationshipHint => 'ഉദാ. രക്ഷിതാവ്, പങ്കാളി';

  @override
  String get profileRemoveFailed => 'നീക്കം ചെയ്യാനായില്ല — വീണ്ടും ശ്രമിക്കുക';

  @override
  String get profileSaveFailed =>
      'സേവ് ചെയ്യാനായില്ല — കണക്ഷൻ പരിശോധിച്ച് വീണ്ടും ശ്രമിക്കുക';

  @override
  String get profileSaving => 'സേവ് ചെയ്യുന്നു…';

  @override
  String get profileSectionLegal => 'നിയമപരം';

  @override
  String get profileSectionPreferences => 'താൽപ്പര്യങ്ങൾ';

  @override
  String get profileSectionProfile => 'പ്രൊഫൈൽ';

  @override
  String get profileSend => 'അയയ്ക്കുക';

  @override
  String get profileSetPrimary => 'പ്രധാനമാക്കുക';

  @override
  String get profileSignOut => 'സൈൻ ഔട്ട്';

  @override
  String get profileSignOutBody =>
      'ആപ്പ് ഉപയോഗിക്കാൻ നിങ്ങൾ വീണ്ടും സൈൻ ഇൻ ചെയ്യേണ്ടിവരും.';

  @override
  String get profileSignOutRow => 'സൈൻ ഔട്ട്';

  @override
  String get profileSignOutTitle => 'സൈൻ ഔട്ട് ചെയ്യണോ?';

  @override
  String get profileTerms => 'നിബന്ധനകളും വ്യവസ്ഥകളും';

  @override
  String get profileTryAgain => 'വീണ്ടും ശ്രമിക്കുക';

  @override
  String get profileUnconnected =>
      'പ്രോപ്പർട്ടി മാനേജർ നിങ്ങളെ ചേർത്താൽ അക്കൗണ്ട് വിവരങ്ങളും അടിയന്തര കോൺടാക്റ്റുകളും നിങ്ങളുടെ പ്രോപ്പർട്ടിയും ഇവിടെ കാണാം.';

  @override
  String get profileUpdateFailed =>
      'മാറ്റം വരുത്താനായില്ല — വീണ്ടും ശ്രമിക്കുക';

  @override
  String get profileUpdatePassword => 'പാസ്‌വേഡ് പുതുക്കുക';

  @override
  String get profileUpdating => 'പുതുക്കുന്നു…';

  @override
  String get profileVerificationFailed =>
      'സ്ഥിരീകരണം പരാജയപ്പെട്ടു — വീണ്ടും ശ്രമിക്കുക';

  @override
  String get profileVerificationInProgress => 'സ്ഥിരീകരണം നടക്കുന്നു';

  @override
  String get profileVerified => 'സ്ഥിരീകരിച്ചു';

  @override
  String get profileVerifyNow => 'ഇപ്പോൾ സ്ഥിരീകരിക്കുക';

  @override
  String profileVersion(String version, String build) {
    return 'പതിപ്പ് $version ($build)';
  }

  @override
  String get profileWriteMessage => 'അയയ്ക്കുന്നതിന് മുമ്പ് ഒരു സന്ദേശം എഴുതുക';

  @override
  String get profileYourFeedback => 'നിങ്ങളുടെ അഭിപ്രായം';

  @override
  String get renewalAlreadyPending =>
      'പുതുക്കാനുള്ള ഒരു അഭ്യർത്ഥന ഇതിനകം തീർപ്പാകാതെയുണ്ട്';

  @override
  String get renewalDateChange => 'മാറ്റുക';

  @override
  String get renewalDateOptional => 'ഓപ്ഷണൽ';

  @override
  String get renewalHistory => 'അഭ്യർത്ഥനകളുടെ ചരിത്രം';

  @override
  String get renewalIntro =>
      'പുതുക്കാൻ നിങ്ങളുടെ മാനേജറോട് ആവശ്യപ്പെടുക, അവർ പുതിയ കരാർ തയ്യാറാക്കും.';

  @override
  String renewalIntroEnds(String month) {
    return '$month മാസത്തിൽ നിങ്ങളുടെ താമസ കാലാവധി അവസാനിക്കും. പുതുക്കാൻ നിങ്ങളുടെ മാനേജറോട് ആവശ്യപ്പെടുക, അവർ പുതിയ കരാർ തയ്യാറാക്കും.';
  }

  @override
  String get renewalNone => 'പുതുക്കൽ അഭ്യർത്ഥനകളൊന്നും ഇതുവരെയില്ല';

  @override
  String get renewalPendingNotice =>
      'പുതുക്കാനുള്ള അഭ്യർത്ഥന തീർപ്പാകാനുണ്ട് — നിങ്ങളുടെ പ്രോപ്പർട്ടി മാനേജറെ അറിയിച്ചിട്ടുണ്ട്.';

  @override
  String get renewalPreferredDate => 'താൽപ്പര്യമുള്ള അവസാന തീയതി';

  @override
  String get renewalReconnectToRequest =>
      'പുതുക്കൽ അഭ്യർത്ഥിക്കാൻ വീണ്ടും കണക്ട് ചെയ്യുക';

  @override
  String get renewalRequest => 'പുതുക്കാൻ അഭ്യർത്ഥിക്കുക';

  @override
  String get renewalRequested =>
      'പുതുക്കാൻ അഭ്യർത്ഥിച്ചു — നിങ്ങളുടെ പ്രോപ്പർട്ടി മാനേജറെ അറിയിച്ചിട്ടുണ്ട്';

  @override
  String renewalRequestedEndDate(String date) {
    return 'ആവശ്യപ്പെട്ട അവസാന തീയതി: $date';
  }

  @override
  String renewalRequestedOn(String date) {
    return 'അഭ്യർത്ഥിച്ചത്: $date';
  }

  @override
  String get renewalSendFailed =>
      'അഭ്യർത്ഥന അയയ്ക്കാനായില്ല — വീണ്ടും ശ്രമിക്കുക';

  @override
  String get renewalSending => 'അയയ്ക്കുന്നു…';

  @override
  String get renewalStatusAcknowledged => 'കണ്ടു';

  @override
  String get renewalStatusPending => 'തീർപ്പാകാനുണ്ട്';

  @override
  String get renewalTitle => 'പുതുക്കൽ';

  @override
  String get staleEarlier =>
      'നേരത്തെ സേവ് ചെയ്ത വിവരങ്ങളാണ് കാണിക്കുന്നത് — നിങ്ങളുടെ കണക്ഷൻ പരിശോധിക്കുക';

  @override
  String staleSince(String when) {
    return '$when-ന് സേവ് ചെയ്ത വിവരങ്ങളാണ് കാണിക്കുന്നത് — നിങ്ങളുടെ കണക്ഷൻ പരിശോധിക്കുക';
  }

  @override
  String get vehiclesAdd => 'ചേർക്കുക';

  @override
  String get vehiclesAddFailed => 'ചേർക്കാനായില്ല — വീണ്ടും ശ്രമിക്കുക';

  @override
  String get vehiclesAddRow => 'വാഹനം ചേർക്കുക';

  @override
  String get vehiclesAddTitle => 'വാഹനം ചേർക്കുക';

  @override
  String get vehiclesAdding => 'ചേർക്കുന്നു…';

  @override
  String get vehiclesColorOptional => 'നിറം (ഓപ്ഷണൽ)';

  @override
  String get vehiclesEmpty =>
      'ഇതുവരെ വാഹനങ്ങളില്ല — ചേർക്കാൻ താഴെയുള്ള \"വാഹനം ചേർക്കുക\" അമർത്തുക.';

  @override
  String get vehiclesEnterPlate => 'വാഹന നമ്പർ നൽകുക';

  @override
  String get vehiclesLoadFailed =>
      'നിങ്ങളുടെ വാഹനങ്ങൾ ലോഡ് ചെയ്യാനായില്ല — വീണ്ടും ശ്രമിക്കുക';

  @override
  String get vehiclesMenuDelete => 'ഇല്ലാതാക്കുക…';

  @override
  String get vehiclesMenuStop => 'പാർക്കിംഗ് നിർത്തുക…';

  @override
  String get vehiclesMenuWithdraw => 'അഭ്യർത്ഥന പിൻവലിക്കുക…';

  @override
  String get vehiclesNoSpace => 'ഒഴിവുള്ള പാർക്കിംഗ് സ്ഥലമില്ല';

  @override
  String get vehiclesParking => 'പാർക്കിംഗ്';

  @override
  String vehiclesParkingDeclined(String reason) {
    return 'പാർക്കിംഗ് നിരസിച്ചു: $reason';
  }

  @override
  String vehiclesParkingFrom(String date) {
    return '$date മുതൽ പാർക്കിംഗ്';
  }

  @override
  String get vehiclesParkingLoadFailed =>
      'പാർക്കിംഗ് വിവരം ലോഡ് ചെയ്യാനായില്ല. വീണ്ടും ശ്രമിക്കാൻ താഴേക്ക് വലിക്കുക.';

  @override
  String get vehiclesParkingRequested =>
      'പാർക്കിംഗ് അഭ്യർത്ഥിച്ചു · ഹോസ്റ്റലിന്റെ മറുപടിക്കായി കാത്തിരിക്കുന്നു';

  @override
  String vehiclesParkingUntil(String date) {
    return '$date വരെ പാർക്കിംഗ്';
  }

  @override
  String get vehiclesPlateNumber => 'വാഹന നമ്പർ';

  @override
  String get vehiclesPriceFree => 'സൗജന്യം';

  @override
  String vehiclesPriceMonthly(String price) {
    return 'മാസം $price';
  }

  @override
  String get vehiclesRemove => 'നീക്കം ചെയ്യുക';

  @override
  String vehiclesRemoveBody(String plate) {
    return '\"$plate\" സ്ഥിരമായി നീക്കം ചെയ്യും. ഇത് പഴയപടിയാക്കാനാകില്ല.';
  }

  @override
  String get vehiclesRemoveFailed =>
      'നീക്കം ചെയ്യാനായില്ല — വീണ്ടും ശ്രമിക്കുക';

  @override
  String get vehiclesRemoveTitle => 'വാഹനം നീക്കം ചെയ്യണോ?';

  @override
  String get vehiclesRequestBodyFree =>
      'സൗജന്യം. ഹോസ്റ്റൽ അംഗീകരിച്ചാൽ ആരംഭിക്കും.';

  @override
  String vehiclesRequestBodyPaid(String price) {
    return 'മാസം $price, നിങ്ങളുടെ വാടക ബില്ലിൽ ചേർക്കും. ഹോസ്റ്റൽ അംഗീകരിച്ചാൽ ആരംഭിക്കും.';
  }

  @override
  String get vehiclesRequestParkingFree =>
      'പാർക്കിംഗ് അഭ്യർത്ഥിക്കുക · സൗജന്യം';

  @override
  String vehiclesRequestParkingPaid(String price) {
    return 'പാർക്കിംഗ് അഭ്യർത്ഥിക്കുക · മാസം $price';
  }

  @override
  String get vehiclesRequestTitle => 'പാർക്കിംഗ് അഭ്യർത്ഥിക്കണോ?';

  @override
  String get vehiclesSendFailed => 'അയയ്ക്കാനായില്ല — വീണ്ടും ശ്രമിക്കുക';

  @override
  String get vehiclesSendRequest => 'അഭ്യർത്ഥന അയയ്ക്കുക';

  @override
  String vehiclesSpace(String space) {
    return 'സ്ഥലം $space';
  }

  @override
  String vehiclesStopBody(String date) {
    return '$date വരെ സ്ഥലം നിങ്ങളുടേതാണ്, അതുവരെ പണം നൽകണം. ഉപയോഗിക്കാത്ത ദിവസങ്ങളുടെ തുക തിരികെ ലഭിക്കില്ല.';
  }

  @override
  String get vehiclesStopNotStarted =>
      'നിങ്ങളുടെ പാർക്കിംഗ് ആരംഭിച്ചിട്ടില്ല, അതിനാൽ തുകയൊന്നും ഈടാക്കില്ല.';

  @override
  String get vehiclesStopParking => 'പാർക്കിംഗ് നിർത്തുക';

  @override
  String get vehiclesStopTitle => 'പാർക്കിംഗ് നിർത്തണോ?';

  @override
  String get vehiclesTitle => 'വാഹനങ്ങൾ';

  @override
  String get vehiclesType => 'തരം';

  @override
  String get vehiclesTypeBike => 'ബൈക്ക്';

  @override
  String get vehiclesTypeCar => 'കാർ';

  @override
  String get vehiclesTypeOther => 'മറ്റുള്ളവ';

  @override
  String get vehiclesWithdraw => 'പിൻവലിക്കുക';

  @override
  String vehiclesWithdrawBody(String plate) {
    return '$plate-നുള്ള നിങ്ങളുടെ അഭ്യർത്ഥന ഇനി ഹോസ്റ്റലിന് കാണാനാകില്ല.';
  }

  @override
  String get vehiclesWithdrawFirst => 'ആദ്യം പാർക്കിംഗ് അഭ്യർത്ഥന പിൻവലിക്കുക.';

  @override
  String get vehiclesWithdrawTitle => 'അഭ്യർത്ഥന പിൻവലിക്കണോ?';
}
