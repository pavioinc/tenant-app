import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_ml.dart';
import 'app_localizations_ta.dart';
import 'app_localizations_te.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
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
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
    Locale('ml'),
    Locale('ta'),
    Locale('te'),
  ];

  /// No description provided for @amenitiesActionFailed.
  ///
  /// In en, this message translates to:
  /// **'That did not work. Try again'**
  String get amenitiesActionFailed;

  /// No description provided for @amenitiesAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Afternoon'**
  String get amenitiesAfternoon;

  /// No description provided for @amenitiesAlreadyOnBill.
  ///
  /// In en, this message translates to:
  /// **'This is already on your bill.'**
  String get amenitiesAlreadyOnBill;

  /// No description provided for @amenitiesAskForADropOff.
  ///
  /// In en, this message translates to:
  /// **'Ask for a drop-off'**
  String get amenitiesAskForADropOff;

  /// No description provided for @amenitiesAskForDropOff.
  ///
  /// In en, this message translates to:
  /// **'Ask for drop-off'**
  String get amenitiesAskForDropOff;

  /// No description provided for @amenitiesAsked.
  ///
  /// In en, this message translates to:
  /// **'Asked. Take your things to the desk.'**
  String get amenitiesAsked;

  /// No description provided for @amenitiesBook.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get amenitiesBook;

  /// No description provided for @amenitiesBookFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not book. Try again'**
  String get amenitiesBookFailed;

  /// No description provided for @amenitiesBookFor.
  ///
  /// In en, this message translates to:
  /// **'Book for {price}'**
  String amenitiesBookFor(String price);

  /// No description provided for @amenitiesBookTimeHeading.
  ///
  /// In en, this message translates to:
  /// **'Book a time'**
  String get amenitiesBookTimeHeading;

  /// No description provided for @amenitiesBooked.
  ///
  /// In en, this message translates to:
  /// **'Booked'**
  String get amenitiesBooked;

  /// No description provided for @amenitiesBooking.
  ///
  /// In en, this message translates to:
  /// **'Booking…'**
  String get amenitiesBooking;

  /// No description provided for @amenitiesBookingCancelled.
  ///
  /// In en, this message translates to:
  /// **'Booking cancelled'**
  String get amenitiesBookingCancelled;

  /// No description provided for @amenitiesCameraFailed.
  ///
  /// In en, this message translates to:
  /// **'The camera could not start. Ask the hostel to mark your slot as used.'**
  String get amenitiesCameraFailed;

  /// No description provided for @amenitiesCameraPermission.
  ///
  /// In en, this message translates to:
  /// **'Pavio needs the camera to read the code. Allow it in your phone settings.'**
  String get amenitiesCameraPermission;

  /// No description provided for @amenitiesCancelBooking.
  ///
  /// In en, this message translates to:
  /// **'Cancel booking'**
  String get amenitiesCancelBooking;

  /// No description provided for @amenitiesCancelBookingTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this booking?'**
  String get amenitiesCancelBookingTitle;

  /// No description provided for @amenitiesCancelRequest.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get amenitiesCancelRequest;

  /// No description provided for @amenitiesCancelRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this request?'**
  String get amenitiesCancelRequestTitle;

  /// No description provided for @amenitiesCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get amenitiesCancelled;

  /// No description provided for @amenitiesCodeFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not get a code. Check your connection'**
  String get amenitiesCodeFailed;

  /// No description provided for @amenitiesCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Show this at the desk.'**
  String get amenitiesCodeHint;

  /// No description provided for @amenitiesCodeSemantics.
  ///
  /// In en, this message translates to:
  /// **'Code {digits}'**
  String amenitiesCodeSemantics(String digits);

  /// No description provided for @amenitiesCollected.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get amenitiesCollected;

  /// No description provided for @amenitiesCollectedOn.
  ///
  /// In en, this message translates to:
  /// **'Collected {date}'**
  String amenitiesCollectedOn(String date);

  /// No description provided for @amenitiesCredited.
  ///
  /// In en, this message translates to:
  /// **'{amount} credited.'**
  String amenitiesCredited(String amount);

  /// No description provided for @amenitiesDayToday.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get amenitiesDayToday;

  /// No description provided for @amenitiesDayTomorrow.
  ///
  /// In en, this message translates to:
  /// **'tomorrow'**
  String get amenitiesDayTomorrow;

  /// No description provided for @amenitiesDayUntil.
  ///
  /// In en, this message translates to:
  /// **'{day}, until {time}'**
  String amenitiesDayUntil(String day, String time);

  /// No description provided for @amenitiesDropOffAbout.
  ///
  /// In en, this message translates to:
  /// **'Drop off {day}, about {count} things'**
  String amenitiesDropOffAbout(String day, int count);

  /// No description provided for @amenitiesDropOffOn.
  ///
  /// In en, this message translates to:
  /// **'Drop off on'**
  String get amenitiesDropOffOn;

  /// No description provided for @amenitiesDurationDays.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String amenitiesDurationDays(int days);

  /// No description provided for @amenitiesDurationHours.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String amenitiesDurationHours(int hours);

  /// No description provided for @amenitiesDurationHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String amenitiesDurationHoursMinutes(int hours, int minutes);

  /// No description provided for @amenitiesDurationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String amenitiesDurationMinutes(int minutes);

  /// No description provided for @amenitiesEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get amenitiesEvening;

  /// No description provided for @amenitiesFewer.
  ///
  /// In en, this message translates to:
  /// **'Fewer'**
  String get amenitiesFewer;

  /// No description provided for @amenitiesFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get amenitiesFree;

  /// No description provided for @amenitiesFreeLeftThisMonth.
  ///
  /// In en, this message translates to:
  /// **'{count} free left this month'**
  String amenitiesFreeLeftThisMonth(int count);

  /// No description provided for @amenitiesHowManyThings.
  ///
  /// In en, this message translates to:
  /// **'About how many things'**
  String get amenitiesHowManyThings;

  /// No description provided for @amenitiesInUseUntil.
  ///
  /// In en, this message translates to:
  /// **'In use until {time}'**
  String amenitiesInUseUntil(String time);

  /// No description provided for @amenitiesKeepIt.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get amenitiesKeepIt;

  /// No description provided for @amenitiesLast30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get amenitiesLast30Days;

  /// No description provided for @amenitiesLateCancelBody.
  ///
  /// In en, this message translates to:
  /// **'It is late to cancel: a {fee} fee goes on your next invoice.'**
  String amenitiesLateCancelBody(String fee);

  /// No description provided for @amenitiesLaundryHeading.
  ///
  /// In en, this message translates to:
  /// **'Laundry and ironing'**
  String get amenitiesLaundryHeading;

  /// No description provided for @amenitiesLimitSemantics.
  ///
  /// In en, this message translates to:
  /// **'Limit for extras used'**
  String get amenitiesLimitSemantics;

  /// No description provided for @amenitiesLimitUsed.
  ///
  /// In en, this message translates to:
  /// **'{owed} of your {limit} limit for extras is in use'**
  String amenitiesLimitUsed(String owed, String limit);

  /// No description provided for @amenitiesLineBag.
  ///
  /// In en, this message translates to:
  /// **'{quantity} bag {name}'**
  String amenitiesLineBag(String quantity, String name);

  /// No description provided for @amenitiesLineBags.
  ///
  /// In en, this message translates to:
  /// **'{quantity} bags {name}'**
  String amenitiesLineBags(String quantity, String name);

  /// No description provided for @amenitiesLineKg.
  ///
  /// In en, this message translates to:
  /// **'{quantity} kg {name}'**
  String amenitiesLineKg(String quantity, String name);

  /// No description provided for @amenitiesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load. Pull down to try again'**
  String get amenitiesLoadFailed;

  /// No description provided for @amenitiesMinutesLeftToScan.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min left to scan'**
  String amenitiesMinutesLeftToScan(int minutes);

  /// No description provided for @amenitiesMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get amenitiesMore;

  /// No description provided for @amenitiesMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get amenitiesMorning;

  /// No description provided for @amenitiesMyCode.
  ///
  /// In en, this message translates to:
  /// **'My code'**
  String get amenitiesMyCode;

  /// No description provided for @amenitiesNewCodeEveryTwoMinutes.
  ///
  /// In en, this message translates to:
  /// **'A new code appears by itself every two minutes.'**
  String get amenitiesNewCodeEveryTwoMinutes;

  /// No description provided for @amenitiesNextFreeToday.
  ///
  /// In en, this message translates to:
  /// **'Next free today at {time}'**
  String amenitiesNextFreeToday(String time);

  /// No description provided for @amenitiesNoCharge.
  ///
  /// In en, this message translates to:
  /// **'There is no charge.'**
  String get amenitiesNoCharge;

  /// No description provided for @amenitiesNoDayOpen.
  ///
  /// In en, this message translates to:
  /// **'No day is open right now.'**
  String get amenitiesNoDayOpen;

  /// No description provided for @amenitiesNoTimesLeft.
  ///
  /// In en, this message translates to:
  /// **'No times left on this day'**
  String get amenitiesNoTimesLeft;

  /// No description provided for @amenitiesNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get amenitiesNotNow;

  /// No description provided for @amenitiesNotOpenYet.
  ///
  /// In en, this message translates to:
  /// **'Not open for booking yet'**
  String get amenitiesNotOpenYet;

  /// No description provided for @amenitiesNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Anything to know (optional)'**
  String get amenitiesNoteLabel;

  /// No description provided for @amenitiesNothingLeftToday.
  ///
  /// In en, this message translates to:
  /// **'Nothing left today. See the coming days.'**
  String get amenitiesNothingLeftToday;

  /// No description provided for @amenitiesNothingToBook.
  ///
  /// In en, this message translates to:
  /// **'There is nothing to book yet.'**
  String get amenitiesNothingToBook;

  /// No description provided for @amenitiesPayWhatCounted.
  ///
  /// In en, this message translates to:
  /// **'You pay for what the desk counts, on your next invoice.'**
  String get amenitiesPayWhatCounted;

  /// No description provided for @amenitiesPriceEach.
  ///
  /// In en, this message translates to:
  /// **'{price} each'**
  String amenitiesPriceEach(String price);

  /// No description provided for @amenitiesPriceFrom.
  ///
  /// In en, this message translates to:
  /// **'from {price}'**
  String amenitiesPriceFrom(String price);

  /// No description provided for @amenitiesPriceOnStart.
  ///
  /// In en, this message translates to:
  /// **'{price} goes on your next invoice when you start.'**
  String amenitiesPriceOnStart(String price);

  /// No description provided for @amenitiesPricePerBag.
  ///
  /// In en, this message translates to:
  /// **'{price} a bag'**
  String amenitiesPricePerBag(String price);

  /// No description provided for @amenitiesPricePerKg.
  ///
  /// In en, this message translates to:
  /// **'{price} a kg'**
  String amenitiesPricePerKg(String price);

  /// No description provided for @amenitiesReadyAboutAfterDropOff.
  ///
  /// In en, this message translates to:
  /// **'Ready about {hours} hours after drop-off'**
  String amenitiesReadyAboutAfterDropOff(int hours);

  /// No description provided for @amenitiesReadyAboutAfterYouDropOff.
  ///
  /// In en, this message translates to:
  /// **'Ready about {hours} hours after you drop off.'**
  String amenitiesReadyAboutAfterYouDropOff(int hours);

  /// No description provided for @amenitiesReadyBy.
  ///
  /// In en, this message translates to:
  /// **'Ready by {day}, {time}'**
  String amenitiesReadyBy(String day, String time);

  /// No description provided for @amenitiesReadyToCollect.
  ///
  /// In en, this message translates to:
  /// **'Ready to collect. Show your code at the desk.'**
  String get amenitiesReadyToCollect;

  /// No description provided for @amenitiesReply.
  ///
  /// In en, this message translates to:
  /// **'Reply: {note}'**
  String amenitiesReply(String note);

  /// No description provided for @amenitiesReportExample.
  ///
  /// In en, this message translates to:
  /// **'For example, one shirt is missing'**
  String get amenitiesReportExample;

  /// No description provided for @amenitiesReportProblem.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get amenitiesReportProblem;

  /// No description provided for @amenitiesReportSent.
  ///
  /// In en, this message translates to:
  /// **'Sent to the desk'**
  String get amenitiesReportSent;

  /// No description provided for @amenitiesRequestCancelled.
  ///
  /// In en, this message translates to:
  /// **'Request cancelled'**
  String get amenitiesRequestCancelled;

  /// No description provided for @amenitiesRuleCancel.
  ///
  /// In en, this message translates to:
  /// **'Free to cancel until {minutes} minutes before. After that the fee is {fee}.'**
  String amenitiesRuleCancel(int minutes, String fee);

  /// No description provided for @amenitiesRuleNoCharge.
  ///
  /// In en, this message translates to:
  /// **'No charge for this time.'**
  String get amenitiesRuleNoCharge;

  /// No description provided for @amenitiesRulePrice.
  ///
  /// In en, this message translates to:
  /// **'{price} goes on your next invoice once you start.'**
  String amenitiesRulePrice(String price);

  /// No description provided for @amenitiesRuleScan.
  ///
  /// In en, this message translates to:
  /// **'Scan the code on the machine within {minutes} minutes of the start, or the time is released.'**
  String amenitiesRuleScan(int minutes);

  /// No description provided for @amenitiesRuleScanFee.
  ///
  /// In en, this message translates to:
  /// **'Scan the code on the machine within {minutes} minutes of the start, or the time is released and a {fee} fee applies.'**
  String amenitiesRuleScanFee(int minutes, String fee);

  /// No description provided for @amenitiesScanAMachine.
  ///
  /// In en, this message translates to:
  /// **'Scan a machine'**
  String get amenitiesScanAMachine;

  /// No description provided for @amenitiesScanTimePassed.
  ///
  /// In en, this message translates to:
  /// **'The time to scan has passed'**
  String get amenitiesScanTimePassed;

  /// No description provided for @amenitiesScanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan the machine'**
  String get amenitiesScanTitle;

  /// No description provided for @amenitiesScanToStart.
  ///
  /// In en, this message translates to:
  /// **'Scan to start'**
  String get amenitiesScanToStart;

  /// No description provided for @amenitiesSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get amenitiesSend;

  /// No description provided for @amenitiesSending.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get amenitiesSending;

  /// No description provided for @amenitiesShowMyCode.
  ///
  /// In en, this message translates to:
  /// **'Show my code'**
  String get amenitiesShowMyCode;

  /// No description provided for @amenitiesSlotFree.
  ///
  /// In en, this message translates to:
  /// **'{count} free'**
  String amenitiesSlotFree(int count);

  /// No description provided for @amenitiesSlotFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get amenitiesSlotFull;

  /// No description provided for @amenitiesSlotYours.
  ///
  /// In en, this message translates to:
  /// **'Yours'**
  String get amenitiesSlotYours;

  /// No description provided for @amenitiesSlotsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the times. Try again'**
  String get amenitiesSlotsLoadFailed;

  /// No description provided for @amenitiesSlotsNoCharge.
  ///
  /// In en, this message translates to:
  /// **'No charge. Each time is {length}.'**
  String amenitiesSlotsNoCharge(String length);

  /// No description provided for @amenitiesSlotsPrice.
  ///
  /// In en, this message translates to:
  /// **'{price} a time, added to your next invoice. Each is {length}.'**
  String amenitiesSlotsPrice(String price, String length);

  /// No description provided for @amenitiesStartedOn.
  ///
  /// In en, this message translates to:
  /// **'Started on {unit}'**
  String amenitiesStartedOn(String unit);

  /// No description provided for @amenitiesStartsIn.
  ///
  /// In en, this message translates to:
  /// **'Starts in {length}'**
  String amenitiesStartsIn(String length);

  /// No description provided for @amenitiesStatusCancelledLate.
  ///
  /// In en, this message translates to:
  /// **'Cancelled late'**
  String get amenitiesStatusCancelledLate;

  /// No description provided for @amenitiesStatusMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get amenitiesStatusMissed;

  /// No description provided for @amenitiesStatusUsed.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get amenitiesStatusUsed;

  /// No description provided for @amenitiesStepAsked.
  ///
  /// In en, this message translates to:
  /// **'Asked'**
  String get amenitiesStepAsked;

  /// No description provided for @amenitiesStepReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get amenitiesStepReady;

  /// No description provided for @amenitiesStepSemantics.
  ///
  /// In en, this message translates to:
  /// **'{name}, step {step} of {total}'**
  String amenitiesStepSemantics(String name, int step, int total);

  /// No description provided for @amenitiesStepWithStaff.
  ///
  /// In en, this message translates to:
  /// **'With staff'**
  String get amenitiesStepWithStaff;

  /// No description provided for @amenitiesStripSemantics.
  ///
  /// In en, this message translates to:
  /// **'{free} of {total} times free today'**
  String amenitiesStripSemantics(int free, int total);

  /// No description provided for @amenitiesTimeLeftToScan.
  ///
  /// In en, this message translates to:
  /// **'Time left to scan'**
  String get amenitiesTimeLeftToScan;

  /// No description provided for @amenitiesTimeUntilNewCode.
  ///
  /// In en, this message translates to:
  /// **'Time until a new code'**
  String get amenitiesTimeUntilNewCode;

  /// No description provided for @amenitiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Amenities'**
  String get amenitiesTitle;

  /// No description provided for @amenitiesTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get amenitiesTomorrow;

  /// No description provided for @amenitiesTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get amenitiesTryAgain;

  /// No description provided for @amenitiesUntilDate.
  ///
  /// In en, this message translates to:
  /// **'to {time}, {date}'**
  String amenitiesUntilDate(String time, String date);

  /// No description provided for @amenitiesWaitingAnswer.
  ///
  /// In en, this message translates to:
  /// **'Waiting for an answer.'**
  String get amenitiesWaitingAnswer;

  /// No description provided for @amenitiesWhatIsWrong.
  ///
  /// In en, this message translates to:
  /// **'What is wrong?'**
  String get amenitiesWhatIsWrong;

  /// No description provided for @amenitiesYouReported.
  ///
  /// In en, this message translates to:
  /// **'You reported: {message}'**
  String amenitiesYouReported(String message);

  /// No description provided for @amenitiesYourQrCode.
  ///
  /// In en, this message translates to:
  /// **'Your QR code'**
  String get amenitiesYourQrCode;

  /// No description provided for @authBirthdate.
  ///
  /// In en, this message translates to:
  /// **'Birthdate (Optional)'**
  String get authBirthdate;

  /// No description provided for @authBirthdateFormat.
  ///
  /// In en, this message translates to:
  /// **'MM/dd/yyyy'**
  String get authBirthdateFormat;

  /// No description provided for @authConfirmNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get authConfirmNewPassword;

  /// No description provided for @authCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get authCreateAccount;

  /// No description provided for @authCreateAccountLink.
  ///
  /// In en, this message translates to:
  /// **'New to Pavio? Create an account'**
  String get authCreateAccountLink;

  /// No description provided for @authCreateAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Create an Account'**
  String get authCreateAccountTitle;

  /// No description provided for @authCreating.
  ///
  /// In en, this message translates to:
  /// **'Creating…'**
  String get authCreating;

  /// No description provided for @authEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmail;

  /// No description provided for @authEnterEmailPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and password'**
  String get authEnterEmailPassword;

  /// No description provided for @authEnterFirstName.
  ///
  /// In en, this message translates to:
  /// **'Enter your first name'**
  String get authEnterFirstName;

  /// No description provided for @authEnterLastName.
  ///
  /// In en, this message translates to:
  /// **'Enter your last name'**
  String get authEnterLastName;

  /// No description provided for @authEnterPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get authEnterPasswordHint;

  /// No description provided for @authEnterResetCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the reset code from your email'**
  String get authEnterResetCode;

  /// No description provided for @authFirstName.
  ///
  /// In en, this message translates to:
  /// **'First Name'**
  String get authFirstName;

  /// No description provided for @authFirstNameExample.
  ///
  /// In en, this message translates to:
  /// **'John'**
  String get authFirstNameExample;

  /// No description provided for @authForgotIntro.
  ///
  /// In en, this message translates to:
  /// **'Enter the email you signed up with. If it has an account, we\'ll send a reset code.'**
  String get authForgotIntro;

  /// No description provided for @authForgotPasswordLink.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get authForgotPasswordLink;

  /// No description provided for @authForgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot password'**
  String get authForgotPasswordTitle;

  /// No description provided for @authHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get authHaveAccount;

  /// No description provided for @authInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get authInvalidEmail;

  /// No description provided for @authInvalidResetCode.
  ///
  /// In en, this message translates to:
  /// **'This code is invalid or has expired — request a new one'**
  String get authInvalidResetCode;

  /// No description provided for @authLastName.
  ///
  /// In en, this message translates to:
  /// **'Last Name'**
  String get authLastName;

  /// No description provided for @authLastNameExample.
  ///
  /// In en, this message translates to:
  /// **'Smith'**
  String get authLastNameExample;

  /// No description provided for @authLeaseEmail.
  ///
  /// In en, this message translates to:
  /// **'Email Associated With Your Lease'**
  String get authLeaseEmail;

  /// No description provided for @authLeaseEmailNote.
  ///
  /// In en, this message translates to:
  /// **'Please Note: You must use the email address associated with your lease.'**
  String get authLeaseEmailNote;

  /// No description provided for @authLeaseEmailWhy.
  ///
  /// In en, this message translates to:
  /// **'This is how we get you connected to your property. Please contact your property manager if you don\'t recall which email address you used when applying.'**
  String get authLeaseEmailWhy;

  /// No description provided for @authLogIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get authLogIn;

  /// No description provided for @authLogInLink.
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get authLogInLink;

  /// No description provided for @authLoggingIn.
  ///
  /// In en, this message translates to:
  /// **'Logging in…'**
  String get authLoggingIn;

  /// No description provided for @authLoginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Log in to pay rent, raise complaints, and manage your stay.'**
  String get authLoginSubtitle;

  /// No description provided for @authNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Network error — check your connection and try again'**
  String get authNetworkError;

  /// No description provided for @authNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get authNewPassword;

  /// No description provided for @authNewPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter a new password'**
  String get authNewPasswordHint;

  /// No description provided for @authPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// No description provided for @authPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Your password'**
  String get authPasswordHint;

  /// No description provided for @authPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get authPasswordMismatch;

  /// No description provided for @authPasswordResetDone.
  ///
  /// In en, this message translates to:
  /// **'Password updated — log in with your new password'**
  String get authPasswordResetDone;

  /// No description provided for @authPasswordRules.
  ///
  /// In en, this message translates to:
  /// **'Minimum 8 characters, 1 lowercase letter, 1 uppercase letter, 1 number, and 1 special character'**
  String get authPasswordRules;

  /// No description provided for @authReenterPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Re-enter new password'**
  String get authReenterPasswordHint;

  /// No description provided for @authResetCode.
  ///
  /// In en, this message translates to:
  /// **'Reset code'**
  String get authResetCode;

  /// No description provided for @authResetCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Paste the code from your email'**
  String get authResetCodeHint;

  /// No description provided for @authResetCodeSent.
  ///
  /// In en, this message translates to:
  /// **'If that email has an account, we\'ve sent a reset code.'**
  String get authResetCodeSent;

  /// No description provided for @authResetIntro.
  ///
  /// In en, this message translates to:
  /// **'Enter the code we emailed you, along with your new password.'**
  String get authResetIntro;

  /// No description provided for @authResetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get authResetPassword;

  /// No description provided for @authResetting.
  ///
  /// In en, this message translates to:
  /// **'Resetting…'**
  String get authResetting;

  /// No description provided for @authSendResetCode.
  ///
  /// In en, this message translates to:
  /// **'Send reset code'**
  String get authSendResetCode;

  /// No description provided for @authSending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get authSending;

  /// No description provided for @authWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Password does not meet the requirements below'**
  String get authWeakPassword;

  /// No description provided for @authWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get authWelcomeBack;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{days} days ago'**
  String commonDaysAgo(int days);

  /// No description provided for @commonHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get commonHidePassword;

  /// No description provided for @commonRequestFailed.
  ///
  /// In en, this message translates to:
  /// **'request failed'**
  String get commonRequestFailed;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get commonShowPassword;

  /// No description provided for @commonToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get commonToday;

  /// No description provided for @commonYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get commonYesterday;

  /// No description provided for @complaintsAddUpdate.
  ///
  /// In en, this message translates to:
  /// **'Add an update…'**
  String get complaintsAddUpdate;

  /// No description provided for @complaintsCategoryCleaning.
  ///
  /// In en, this message translates to:
  /// **'Cleaning'**
  String get complaintsCategoryCleaning;

  /// No description provided for @complaintsCategoryElectrical.
  ///
  /// In en, this message translates to:
  /// **'Electrical'**
  String get complaintsCategoryElectrical;

  /// No description provided for @complaintsCategoryFurniture.
  ///
  /// In en, this message translates to:
  /// **'Furniture'**
  String get complaintsCategoryFurniture;

  /// No description provided for @complaintsCategoryInternet.
  ///
  /// In en, this message translates to:
  /// **'Internet'**
  String get complaintsCategoryInternet;

  /// No description provided for @complaintsCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get complaintsCategoryLabel;

  /// No description provided for @complaintsCategoryNoise.
  ///
  /// In en, this message translates to:
  /// **'Noise'**
  String get complaintsCategoryNoise;

  /// No description provided for @complaintsCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get complaintsCategoryOther;

  /// No description provided for @complaintsCategoryPlumbing.
  ///
  /// In en, this message translates to:
  /// **'Plumbing'**
  String get complaintsCategoryPlumbing;

  /// No description provided for @complaintsCategoryRoom.
  ///
  /// In en, this message translates to:
  /// **'{category} · Room {room}'**
  String complaintsCategoryRoom(String category, String room);

  /// No description provided for @complaintsDescribeIssue.
  ///
  /// In en, this message translates to:
  /// **'Describe the issue'**
  String get complaintsDescribeIssue;

  /// No description provided for @complaintsDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get complaintsDescription;

  /// No description provided for @complaintsEmptyOpen.
  ///
  /// In en, this message translates to:
  /// **'No open requests — tap \"New request\" to raise one.'**
  String get complaintsEmptyOpen;

  /// No description provided for @complaintsEmptyResolved.
  ///
  /// In en, this message translates to:
  /// **'No resolved requests yet.'**
  String get complaintsEmptyResolved;

  /// No description provided for @complaintsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your maintenance requests — try again'**
  String get complaintsLoadFailed;

  /// No description provided for @complaintsNewRequest.
  ///
  /// In en, this message translates to:
  /// **'New request'**
  String get complaintsNewRequest;

  /// No description provided for @complaintsNoReply.
  ///
  /// In en, this message translates to:
  /// **'No reply yet'**
  String get complaintsNoReply;

  /// No description provided for @complaintsNoUpdates.
  ///
  /// In en, this message translates to:
  /// **'No updates yet — your property manager will reply here.'**
  String get complaintsNoUpdates;

  /// No description provided for @complaintsOpenTab.
  ///
  /// In en, this message translates to:
  /// **'Open · {count}'**
  String complaintsOpenTab(int count);

  /// No description provided for @complaintsPropertyManager.
  ///
  /// In en, this message translates to:
  /// **'Property manager'**
  String get complaintsPropertyManager;

  /// No description provided for @complaintsResolvedTab.
  ///
  /// In en, this message translates to:
  /// **'Resolved · {count}'**
  String complaintsResolvedTab(int count);

  /// No description provided for @complaintsSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send — try again'**
  String get complaintsSendFailed;

  /// No description provided for @complaintsStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get complaintsStatusInProgress;

  /// No description provided for @complaintsStatusOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get complaintsStatusOpen;

  /// No description provided for @complaintsStatusResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get complaintsStatusResolved;

  /// No description provided for @complaintsSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get complaintsSubmit;

  /// No description provided for @complaintsSubmitFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not submit — try again'**
  String get complaintsSubmitFailed;

  /// No description provided for @complaintsSubmitting.
  ///
  /// In en, this message translates to:
  /// **'Submitting…'**
  String get complaintsSubmitting;

  /// No description provided for @complaintsTitle.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get complaintsTitle;

  /// No description provided for @complaintsUpdatesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load updates — try again'**
  String get complaintsUpdatesLoadFailed;

  /// No description provided for @complaintsYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get complaintsYou;

  /// No description provided for @contactsCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get contactsCall;

  /// No description provided for @contactsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No contacts on file yet'**
  String get contactsEmpty;

  /// No description provided for @contactsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your property\'s contacts — try again'**
  String get contactsLoadFailed;

  /// No description provided for @contactsNoEmailApp.
  ///
  /// In en, this message translates to:
  /// **'No email app found — write to {email} directly'**
  String contactsNoEmailApp(String email);

  /// No description provided for @contactsNoPhoneApp.
  ///
  /// In en, this message translates to:
  /// **'No phone app found — call {phone} directly'**
  String contactsNoPhoneApp(String phone);

  /// No description provided for @contactsRoleManager.
  ///
  /// In en, this message translates to:
  /// **'Property manager'**
  String get contactsRoleManager;

  /// No description provided for @contactsRoleOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get contactsRoleOwner;

  /// No description provided for @contactsTitle.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get contactsTitle;

  /// No description provided for @documentsDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete…'**
  String get documentsDelete;

  /// No description provided for @documentsDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get documentsDownload;

  /// No description provided for @documentsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No documents yet — tap \"Upload a document\" to add an ID proof or other document.'**
  String get documentsEmpty;

  /// No description provided for @documentsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your documents — try again'**
  String get documentsLoadFailed;

  /// No description provided for @documentsOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open — try again'**
  String get documentsOpenFailed;

  /// No description provided for @documentsRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get documentsRejected;

  /// No description provided for @documentsRejectedWithNote.
  ///
  /// In en, this message translates to:
  /// **'Rejected — {note}'**
  String documentsRejectedWithNote(String note);

  /// No description provided for @documentsRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get documentsRemove;

  /// No description provided for @documentsRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" will be permanently removed. This can\'t be undone.'**
  String documentsRemoveBody(String name);

  /// No description provided for @documentsRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove document?'**
  String get documentsRemoveTitle;

  /// No description provided for @documentsShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get documentsShare;

  /// No description provided for @documentsShareFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not share — try again'**
  String get documentsShareFailed;

  /// No description provided for @documentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get documentsTitle;

  /// No description provided for @documentsUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload a document'**
  String get documentsUpload;

  /// No description provided for @documentsUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not upload — try again'**
  String get documentsUploadFailed;

  /// No description provided for @documentsUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading…'**
  String get documentsUploading;

  /// No description provided for @documentsVisibility.
  ///
  /// In en, this message translates to:
  /// **'Documents you upload are visible to your property manager.'**
  String get documentsVisibility;

  /// No description provided for @foodAwayDays.
  ///
  /// In en, this message translates to:
  /// **'Days you will be away'**
  String get foodAwayDays;

  /// No description provided for @foodFirstDayAway.
  ///
  /// In en, this message translates to:
  /// **'First day away'**
  String get foodFirstDayAway;

  /// No description provided for @foodLastDayAway.
  ///
  /// In en, this message translates to:
  /// **'Last day away'**
  String get foodLastDayAway;

  /// No description provided for @foodNotPaused.
  ///
  /// In en, this message translates to:
  /// **'Meals are not paused'**
  String get foodNotPaused;

  /// No description provided for @foodCancelItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel {item}?'**
  String foodCancelItemTitle(String item);

  /// No description provided for @foodCancelOrder.
  ///
  /// In en, this message translates to:
  /// **'Cancel order'**
  String get foodCancelOrder;

  /// No description provided for @foodCancelPause.
  ///
  /// In en, this message translates to:
  /// **'Cancel pause'**
  String get foodCancelPause;

  /// No description provided for @foodCannotLeave.
  ///
  /// In en, this message translates to:
  /// **'You cannot leave this plan.'**
  String get foodCannotLeave;

  /// No description provided for @foodChangeUntil.
  ///
  /// In en, this message translates to:
  /// **'Change until {when}'**
  String foodChangeUntil(String when);

  /// No description provided for @foodChooseItem.
  ///
  /// In en, this message translates to:
  /// **'Choose an item'**
  String get foodChooseItem;

  /// No description provided for @foodClosedForChanges.
  ///
  /// In en, this message translates to:
  /// **'Closed for changes'**
  String get foodClosedForChanges;

  /// No description provided for @foodCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Show this where you collect your food.'**
  String get foodCodeHint;

  /// No description provided for @foodCutoffWhen.
  ///
  /// In en, this message translates to:
  /// **'{time} {day}'**
  String foodCutoffWhen(String time, String day);

  /// No description provided for @foodDayRange.
  ///
  /// In en, this message translates to:
  /// **'{start} to {end}'**
  String foodDayRange(String start, String end);

  /// No description provided for @foodEatAfterAll.
  ///
  /// In en, this message translates to:
  /// **'Eat after all'**
  String get foodEatAfterAll;

  /// No description provided for @foodEndPause.
  ///
  /// In en, this message translates to:
  /// **'End pause'**
  String get foodEndPause;

  /// No description provided for @foodEndsOn.
  ///
  /// In en, this message translates to:
  /// **'Ends on {date}'**
  String foodEndsOn(String date);

  /// No description provided for @foodEveryoneOnPlan.
  ///
  /// In en, this message translates to:
  /// **'Everyone here is on this plan.'**
  String get foodEveryoneOnPlan;

  /// No description provided for @foodExtraWith.
  ///
  /// In en, this message translates to:
  /// **'Extra with {meal} {day}'**
  String foodExtraWith(String meal, String day);

  /// No description provided for @foodGoesOnInvoice.
  ///
  /// In en, this message translates to:
  /// **'Goes on your next invoice. You can cancel until {when}.'**
  String foodGoesOnInvoice(String when);

  /// No description provided for @foodJoinAgain.
  ///
  /// In en, this message translates to:
  /// **'Join again'**
  String get foodJoinAgain;

  /// No description provided for @foodJoinBody.
  ///
  /// In en, this message translates to:
  /// **'{price} a month, billed with your rent. It starts on {date}, and you pay only for the days from then.'**
  String foodJoinBody(String price, String date);

  /// No description provided for @foodJoinNamed.
  ///
  /// In en, this message translates to:
  /// **'Join {name}'**
  String foodJoinNamed(String name);

  /// No description provided for @foodJoinPlan.
  ///
  /// In en, this message translates to:
  /// **'Join plan'**
  String get foodJoinPlan;

  /// No description provided for @foodJoinTitle.
  ///
  /// In en, this message translates to:
  /// **'Join {name}?'**
  String foodJoinTitle(String name);

  /// No description provided for @foodLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'Meals already being cooked are still served. Days you have paid for and will not eat come off your next invoice.'**
  String get foodLeaveBody;

  /// No description provided for @foodLeavePlan.
  ///
  /// In en, this message translates to:
  /// **'Leave plan'**
  String get foodLeavePlan;

  /// No description provided for @foodLeaveThePlan.
  ///
  /// In en, this message translates to:
  /// **'Leave the plan'**
  String get foodLeaveThePlan;

  /// No description provided for @foodLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave {name}?'**
  String foodLeaveTitle(String name);

  /// No description provided for @foodLeft.
  ///
  /// In en, this message translates to:
  /// **'You have left the plan'**
  String get foodLeft;

  /// No description provided for @foodLeftCount.
  ///
  /// In en, this message translates to:
  /// **'{count} left'**
  String foodLeftCount(int count);

  /// No description provided for @foodListAnd.
  ///
  /// In en, this message translates to:
  /// **'{rest} and {last}'**
  String foodListAnd(String rest, String last);

  /// No description provided for @foodMealBackOn.
  ///
  /// In en, this message translates to:
  /// **'{meal} {day} is back on'**
  String foodMealBackOn(String meal, String day);

  /// No description provided for @foodMealPlans.
  ///
  /// In en, this message translates to:
  /// **'Meal plans'**
  String get foodMealPlans;

  /// No description provided for @foodMealSkipped.
  ///
  /// In en, this message translates to:
  /// **'{meal} {day} skipped'**
  String foodMealSkipped(String meal, String day);

  /// No description provided for @foodMealSkippedCredit.
  ///
  /// In en, this message translates to:
  /// **'{meal} {day} skipped. {amount} comes off your next invoice'**
  String foodMealSkippedCredit(String meal, String day, String amount);

  /// No description provided for @foodMealsEveryDay.
  ///
  /// In en, this message translates to:
  /// **'{meals}, every day'**
  String foodMealsEveryDay(String meals);

  /// No description provided for @foodMealsPaused.
  ///
  /// In en, this message translates to:
  /// **'Meals paused {days}'**
  String foodMealsPaused(String days);

  /// No description provided for @foodMenuNotSet.
  ///
  /// In en, this message translates to:
  /// **'Menu not set yet'**
  String get foodMenuNotSet;

  /// No description provided for @foodNoMealsHere.
  ///
  /// In en, this message translates to:
  /// **'No meals are served here yet.'**
  String get foodNoMealsHere;

  /// No description provided for @foodNonVegetarian.
  ///
  /// In en, this message translates to:
  /// **'Non-vegetarian'**
  String get foodNonVegetarian;

  /// No description provided for @foodOneLess.
  ///
  /// In en, this message translates to:
  /// **'One less'**
  String get foodOneLess;

  /// No description provided for @foodOneMore.
  ///
  /// In en, this message translates to:
  /// **'One more'**
  String get foodOneMore;

  /// No description provided for @foodOrderCancelled.
  ///
  /// In en, this message translates to:
  /// **'Order cancelled'**
  String get foodOrderCancelled;

  /// No description provided for @foodOrderExtra.
  ///
  /// In en, this message translates to:
  /// **'Order extra'**
  String get foodOrderExtra;

  /// No description provided for @foodOrderFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not order. Check your connection and try again'**
  String get foodOrderFailed;

  /// No description provided for @foodOrderFor.
  ///
  /// In en, this message translates to:
  /// **'Order for {price}'**
  String foodOrderFor(String price);

  /// No description provided for @foodOrdered.
  ///
  /// In en, this message translates to:
  /// **'Ordered'**
  String get foodOrdered;

  /// No description provided for @foodOrdering.
  ///
  /// In en, this message translates to:
  /// **'Ordering…'**
  String get foodOrdering;

  /// No description provided for @foodPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get foodPause;

  /// No description provided for @foodPauseEnded.
  ///
  /// In en, this message translates to:
  /// **'Pause ended'**
  String get foodPauseEnded;

  /// No description provided for @foodPauseSomeDays.
  ///
  /// In en, this message translates to:
  /// **'Pause for some days'**
  String get foodPauseSomeDays;

  /// No description provided for @foodPausedRange.
  ///
  /// In en, this message translates to:
  /// **'Paused {days}'**
  String foodPausedRange(String days);

  /// No description provided for @foodPricePerMonth.
  ///
  /// In en, this message translates to:
  /// **'{price} a month'**
  String foodPricePerMonth(String price);

  /// No description provided for @foodRemindMe.
  ///
  /// In en, this message translates to:
  /// **'Remind me before a meal closes'**
  String get foodRemindMe;

  /// No description provided for @foodRemindersOff.
  ///
  /// In en, this message translates to:
  /// **'Reminders off'**
  String get foodRemindersOff;

  /// No description provided for @foodRemindersOn.
  ///
  /// In en, this message translates to:
  /// **'Reminders on'**
  String get foodRemindersOn;

  /// No description provided for @foodSkipAllowed.
  ///
  /// In en, this message translates to:
  /// **'You can skip meals.'**
  String get foodSkipAllowed;

  /// No description provided for @foodSkipAllowedLimited.
  ///
  /// In en, this message translates to:
  /// **'You can skip meals, up to {count} times a month.'**
  String foodSkipAllowedLimited(int count);

  /// No description provided for @foodSkipCredit.
  ///
  /// In en, this message translates to:
  /// **'Skip a meal and get {amount} back.'**
  String foodSkipCredit(String amount);

  /// No description provided for @foodSkipCreditLimited.
  ///
  /// In en, this message translates to:
  /// **'Skip a meal and get {amount} back, up to {count} times a month.'**
  String foodSkipCreditLimited(String amount, int count);

  /// No description provided for @foodSkipThisMeal.
  ///
  /// In en, this message translates to:
  /// **'Skip this meal'**
  String get foodSkipThisMeal;

  /// No description provided for @foodSkippedThisPeriod.
  ///
  /// In en, this message translates to:
  /// **'{used} skipped this billing period'**
  String foodSkippedThisPeriod(int used);

  /// No description provided for @foodSkipsUsed.
  ///
  /// In en, this message translates to:
  /// **'{used} of {max} skips used this billing period'**
  String foodSkipsUsed(int used, int max);

  /// No description provided for @foodSoldOut.
  ///
  /// In en, this message translates to:
  /// **'Sold out'**
  String get foodSoldOut;

  /// No description provided for @foodStandingCollected.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get foodStandingCollected;

  /// No description provided for @foodStandingOnPlan.
  ///
  /// In en, this message translates to:
  /// **'On your plan'**
  String get foodStandingOnPlan;

  /// No description provided for @foodStandingPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get foodStandingPaused;

  /// No description provided for @foodStandingSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get foodStandingSkipped;

  /// No description provided for @foodStartsOn.
  ///
  /// In en, this message translates to:
  /// **'Starts on {date}'**
  String foodStartsOn(String date);

  /// No description provided for @foodStayOnIt.
  ///
  /// In en, this message translates to:
  /// **'Stay on it'**
  String get foodStayOnIt;

  /// No description provided for @foodTitle.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get foodTitle;

  /// No description provided for @foodVegetarian.
  ///
  /// In en, this message translates to:
  /// **'Vegetarian'**
  String get foodVegetarian;

  /// No description provided for @foodWouldStartOn.
  ///
  /// In en, this message translates to:
  /// **'Would start on {date}'**
  String foodWouldStartOn(String date);

  /// No description provided for @foodYouAreOn.
  ///
  /// In en, this message translates to:
  /// **'You are on {name}'**
  String foodYouAreOn(String name);

  /// No description provided for @guestsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get guestsAdd;

  /// No description provided for @guestsAddAGuest.
  ///
  /// In en, this message translates to:
  /// **'Add a guest'**
  String get guestsAddAGuest;

  /// No description provided for @guestsAddFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not add — try again'**
  String get guestsAddFailed;

  /// No description provided for @guestsAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add guest'**
  String get guestsAddTitle;

  /// No description provided for @guestsAdding.
  ///
  /// In en, this message translates to:
  /// **'Adding…'**
  String get guestsAdding;

  /// No description provided for @guestsDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get guestsDelete;

  /// No description provided for @guestsDenied.
  ///
  /// In en, this message translates to:
  /// **'Denied entry'**
  String get guestsDenied;

  /// No description provided for @guestsDeparted.
  ///
  /// In en, this message translates to:
  /// **'Departed'**
  String get guestsDeparted;

  /// No description provided for @guestsDepartedAt.
  ///
  /// In en, this message translates to:
  /// **'Departed {time}'**
  String guestsDepartedAt(String time);

  /// No description provided for @guestsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Add your visitor here and the front desk will know they\'re coming. Only you and your property manager can see this list.'**
  String get guestsEmptyMessage;

  /// No description provided for @guestsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Expecting someone?'**
  String get guestsEmptyTitle;

  /// No description provided for @guestsEnterName.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get guestsEnterName;

  /// No description provided for @guestsInside.
  ///
  /// In en, this message translates to:
  /// **'Inside'**
  String get guestsInside;

  /// No description provided for @guestsInsideSince.
  ///
  /// In en, this message translates to:
  /// **'Inside since {time}'**
  String guestsInsideSince(String time);

  /// No description provided for @guestsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your guests — try again'**
  String get guestsLoadFailed;

  /// No description provided for @guestsName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get guestsName;

  /// No description provided for @guestsNotArrived.
  ///
  /// In en, this message translates to:
  /// **'Not arrived yet'**
  String get guestsNotArrived;

  /// No description provided for @guestsNotesOptional.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get guestsNotesOptional;

  /// No description provided for @guestsPhoneOptional.
  ///
  /// In en, this message translates to:
  /// **'Phone (optional)'**
  String get guestsPhoneOptional;

  /// No description provided for @guestsPickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a visit date'**
  String get guestsPickDate;

  /// No description provided for @guestsRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get guestsRemove;

  /// No description provided for @guestsRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" will be removed from your guest list. This can\'t be undone.'**
  String guestsRemoveBody(String name);

  /// No description provided for @guestsRemoveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not remove — try again'**
  String get guestsRemoveFailed;

  /// No description provided for @guestsRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove guest?'**
  String get guestsRemoveTitle;

  /// No description provided for @guestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Guests'**
  String get guestsTitle;

  /// No description provided for @guestsTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get guestsTryAgain;

  /// No description provided for @guestsVisitDate.
  ///
  /// In en, this message translates to:
  /// **'Visit date: {date}'**
  String guestsVisitDate(String date);

  /// No description provided for @homeAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get homeAccount;

  /// No description provided for @homeAcrossBills.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Across {count} bill} other{Across {count} bills}}'**
  String homeAcrossBills(int count);

  /// No description provided for @homeAllPaidUp.
  ///
  /// In en, this message translates to:
  /// **'All paid up'**
  String get homeAllPaidUp;

  /// No description provided for @homeAlmostThere.
  ///
  /// In en, this message translates to:
  /// **'Almost there'**
  String get homeAlmostThere;

  /// No description provided for @homeAlmostThereBody.
  ///
  /// In en, this message translates to:
  /// **'Your account is ready. Ask your property manager to add {who} to your room — the moment they do, everything here unlocks on its own. There\'s no code to enter.'**
  String homeAlmostThereBody(String who);

  /// No description provided for @homeAlmostThereYou.
  ///
  /// In en, this message translates to:
  /// **'you using the email you signed up with'**
  String get homeAlmostThereYou;

  /// No description provided for @homeAmenities.
  ///
  /// In en, this message translates to:
  /// **'Amenities'**
  String get homeAmenities;

  /// No description provided for @homeBed.
  ///
  /// In en, this message translates to:
  /// **'Bed {name}'**
  String homeBed(String name);

  /// No description provided for @homeBillsAndReceipts.
  ///
  /// In en, this message translates to:
  /// **'Bills and receipts'**
  String get homeBillsAndReceipts;

  /// No description provided for @homeCheckAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get homeCheckAgain;

  /// No description provided for @homeCheckingRent.
  ///
  /// In en, this message translates to:
  /// **'Checking your rent…'**
  String get homeCheckingRent;

  /// No description provided for @homeComingUp.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get homeComingUp;

  /// No description provided for @homeConnected.
  ///
  /// In en, this message translates to:
  /// **'You\'re connected to your property!'**
  String get homeConnected;

  /// No description provided for @homeConnectionCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not check connection — try again'**
  String get homeConnectionCheckFailed;

  /// No description provided for @homeContacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get homeContacts;

  /// No description provided for @homeCopyEmail.
  ///
  /// In en, this message translates to:
  /// **'Copy my email address'**
  String get homeCopyEmail;

  /// No description provided for @homeDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get homeDocuments;

  /// No description provided for @homeDropOffToday.
  ///
  /// In en, this message translates to:
  /// **'{name}: drop off today'**
  String homeDropOffToday(String name);

  /// No description provided for @homeDueBy.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String homeDueBy(String date);

  /// No description provided for @homeDueNow.
  ///
  /// In en, this message translates to:
  /// **'Due now'**
  String get homeDueNow;

  /// No description provided for @homeDueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get homeDueToday;

  /// No description provided for @homeEmailCopied.
  ///
  /// In en, this message translates to:
  /// **'Email address copied'**
  String get homeEmailCopied;

  /// No description provided for @homeFileCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} file} other{{count} files}}'**
  String homeFileCount(int count);

  /// No description provided for @homeFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get homeFood;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Namaskaram 🙏'**
  String get homeGreeting;

  /// No description provided for @homeGuests.
  ///
  /// In en, this message translates to:
  /// **'Guests'**
  String get homeGuests;

  /// No description provided for @homeInUseUntil.
  ///
  /// In en, this message translates to:
  /// **'In use until {time}'**
  String homeInUseUntil(String time);

  /// No description provided for @homeLastChecked.
  ///
  /// In en, this message translates to:
  /// **'Last checked {when}. Could not update.'**
  String homeLastChecked(String when);

  /// No description provided for @homeLaundryReady.
  ///
  /// In en, this message translates to:
  /// **'{name} ready'**
  String homeLaundryReady(String name);

  /// No description provided for @homeLease.
  ///
  /// In en, this message translates to:
  /// **'Lease'**
  String get homeLease;

  /// No description provided for @homeLeaseAwaitingSignature.
  ///
  /// In en, this message translates to:
  /// **'Your lease is waiting for your signature'**
  String get homeLeaseAwaitingSignature;

  /// No description provided for @homeLeaseDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get homeLeaseDraft;

  /// No description provided for @homeLeaseEndsInDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, one{Your lease ends in {days} day} other{Your lease ends in {days} days}}'**
  String homeLeaseEndsInDays(int days);

  /// No description provided for @homeLeaseEndsToday.
  ///
  /// In en, this message translates to:
  /// **'Your lease ends today'**
  String get homeLeaseEndsToday;

  /// No description provided for @homeLeaseSigned.
  ///
  /// In en, this message translates to:
  /// **'Signed'**
  String get homeLeaseSigned;

  /// No description provided for @homeLeaseStatusEnds.
  ///
  /// In en, this message translates to:
  /// **'{status}, ends {date}'**
  String homeLeaseStatusEnds(String status, String date);

  /// No description provided for @homeLeaseTerminated.
  ///
  /// In en, this message translates to:
  /// **'Terminated'**
  String get homeLeaseTerminated;

  /// No description provided for @homeMenuAndPlans.
  ///
  /// In en, this message translates to:
  /// **'Menu and meal plans'**
  String get homeMenuAndPlans;

  /// No description provided for @homeNoFiles.
  ///
  /// In en, this message translates to:
  /// **'No files yet'**
  String get homeNoFiles;

  /// No description provided for @homeNoOpenRequests.
  ///
  /// In en, this message translates to:
  /// **'No open requests'**
  String get homeNoOpenRequests;

  /// No description provided for @homeNotConnectedYet.
  ///
  /// In en, this message translates to:
  /// **'Not connected yet — check back after your manager adds you.'**
  String get homeNotConnectedYet;

  /// No description provided for @homeNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get homeNow;

  /// No description provided for @homeOpenRequests.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} open request} other{{count} open requests}}'**
  String homeOpenRequests(int count);

  /// No description provided for @homeOverdueSince.
  ///
  /// In en, this message translates to:
  /// **'Overdue since {date}'**
  String homeOverdueSince(String date);

  /// No description provided for @homePayAmount.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount}'**
  String homePayAmount(String amount);

  /// No description provided for @homePayments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get homePayments;

  /// No description provided for @homeReadyToCollect.
  ///
  /// In en, this message translates to:
  /// **'{name} is ready to collect'**
  String homeReadyToCollect(String name);

  /// No description provided for @homeReadyToStart.
  ///
  /// In en, this message translates to:
  /// **'{unit}, ready to start'**
  String homeReadyToStart(String unit);

  /// No description provided for @homeRentLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your rent.'**
  String get homeRentLoadFailed;

  /// No description provided for @homeRoom.
  ///
  /// In en, this message translates to:
  /// **'Room {name}'**
  String homeRoom(String name);

  /// No description provided for @homeServingUntil.
  ///
  /// In en, this message translates to:
  /// **'Serving until {time}'**
  String homeServingUntil(String time);

  /// No description provided for @homeTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get homeTryAgain;

  /// No description provided for @homeUnlocksWhenConnected.
  ///
  /// In en, this message translates to:
  /// **'Unlocks once you\'re connected'**
  String get homeUnlocksWhenConnected;

  /// No description provided for @homeUpdating.
  ///
  /// In en, this message translates to:
  /// **'Updating…'**
  String get homeUpdating;

  /// No description provided for @homeYourAccount.
  ///
  /// In en, this message translates to:
  /// **'Your account'**
  String get homeYourAccount;

  /// No description provided for @homeYourStay.
  ///
  /// In en, this message translates to:
  /// **'Your stay'**
  String get homeYourStay;

  /// No description provided for @kycAadhaarInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter your 12-digit Aadhaar number'**
  String get kycAadhaarInvalid;

  /// No description provided for @kycAadhaarNumber.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar number'**
  String get kycAadhaarNumber;

  /// No description provided for @kycDifferentNumber.
  ///
  /// In en, this message translates to:
  /// **'Use a different Aadhaar number'**
  String get kycDifferentNumber;

  /// No description provided for @kycEnterOtp.
  ///
  /// In en, this message translates to:
  /// **'Enter the OTP'**
  String get kycEnterOtp;

  /// No description provided for @kycIntro.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send a one-time code to verify your identity. Your full Aadhaar number is never stored — only the last 4 digits.'**
  String get kycIntro;

  /// No description provided for @kycOtpIntro.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code sent to verify your Aadhaar.'**
  String get kycOtpIntro;

  /// No description provided for @kycSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send the OTP — check your connection and try again'**
  String get kycSendFailed;

  /// No description provided for @kycSendOtp.
  ///
  /// In en, this message translates to:
  /// **'Send OTP'**
  String get kycSendOtp;

  /// No description provided for @kycSending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get kycSending;

  /// No description provided for @kycTitle.
  ///
  /// In en, this message translates to:
  /// **'Identity verification'**
  String get kycTitle;

  /// No description provided for @kycUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Your property does not offer Aadhaar verification in the app.'**
  String get kycUnavailable;

  /// No description provided for @kycVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get kycVerify;

  /// No description provided for @kycVerifyFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not verify — check your connection and try again'**
  String get kycVerifyFailed;

  /// No description provided for @kycVerifyWithAadhaar.
  ///
  /// In en, this message translates to:
  /// **'Verify with Aadhaar'**
  String get kycVerifyWithAadhaar;

  /// No description provided for @kycVerifying.
  ///
  /// In en, this message translates to:
  /// **'Verifying…'**
  String get kycVerifying;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get languageLabel;

  /// No description provided for @leaseAgreeConsent.
  ///
  /// In en, this message translates to:
  /// **'I have read and agree to the terms of this Rental Agreement.'**
  String get leaseAgreeConsent;

  /// No description provided for @leaseAgreementTitle.
  ///
  /// In en, this message translates to:
  /// **'Rental Agreement'**
  String get leaseAgreementTitle;

  /// No description provided for @leaseDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} day left} other{{count} days left}}'**
  String leaseDaysLeft(int count);

  /// No description provided for @leaseDeposit.
  ///
  /// In en, this message translates to:
  /// **'Deposit'**
  String get leaseDeposit;

  /// No description provided for @leaseEnded.
  ///
  /// In en, this message translates to:
  /// **'Lease ended'**
  String get leaseEnded;

  /// No description provided for @leaseFullName.
  ///
  /// In en, this message translates to:
  /// **'Full legal name'**
  String get leaseFullName;

  /// No description provided for @leaseFullNameHint.
  ///
  /// In en, this message translates to:
  /// **'As it appears on your ID'**
  String get leaseFullNameHint;

  /// No description provided for @leaseLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your lease details'**
  String get leaseLoadFailed;

  /// No description provided for @leaseLoadFailedRetry.
  ///
  /// In en, this message translates to:
  /// **'Could not load your lease details — try again'**
  String get leaseLoadFailedRetry;

  /// No description provided for @leaseMonthlyRent.
  ///
  /// In en, this message translates to:
  /// **'Monthly rent'**
  String get leaseMonthlyRent;

  /// No description provided for @leaseMonthsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} month left} other{{count} months left}}'**
  String leaseMonthsLeft(int count);

  /// No description provided for @leaseMovedIn.
  ///
  /// In en, this message translates to:
  /// **'Moved in'**
  String get leaseMovedIn;

  /// No description provided for @leaseNoAgreement.
  ///
  /// In en, this message translates to:
  /// **'No agreement on file yet'**
  String get leaseNoAgreement;

  /// No description provided for @leaseNoBed.
  ///
  /// In en, this message translates to:
  /// **'Not assigned to a bed yet'**
  String get leaseNoBed;

  /// No description provided for @leaseNoBilling.
  ///
  /// In en, this message translates to:
  /// **'No billing set up yet'**
  String get leaseNoBilling;

  /// No description provided for @leaseNotCheckedIn.
  ///
  /// In en, this message translates to:
  /// **'Not checked in yet'**
  String get leaseNotCheckedIn;

  /// No description provided for @leaseOpenAgreementFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the agreement — try again'**
  String get leaseOpenAgreementFailed;

  /// No description provided for @leaseOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening…'**
  String get leaseOpening;

  /// No description provided for @leasePerDay.
  ///
  /// In en, this message translates to:
  /// **'/ day'**
  String get leasePerDay;

  /// No description provided for @leasePerMonth.
  ///
  /// In en, this message translates to:
  /// **'/ month'**
  String get leasePerMonth;

  /// No description provided for @leasePerWeek.
  ///
  /// In en, this message translates to:
  /// **'/ week'**
  String get leasePerWeek;

  /// No description provided for @leaseReadAgreement.
  ///
  /// In en, this message translates to:
  /// **'Read the agreement'**
  String get leaseReadAgreement;

  /// No description provided for @leaseRent.
  ///
  /// In en, this message translates to:
  /// **'Rent'**
  String get leaseRent;

  /// No description provided for @leaseReviewSign.
  ///
  /// In en, this message translates to:
  /// **'Review & sign'**
  String get leaseReviewSign;

  /// No description provided for @leaseRoomAndBed.
  ///
  /// In en, this message translates to:
  /// **'Room & bed'**
  String get leaseRoomAndBed;

  /// No description provided for @leaseRoomBedValue.
  ///
  /// In en, this message translates to:
  /// **'Room {room} · Bed {bed}'**
  String leaseRoomBedValue(String room, String bed);

  /// No description provided for @leaseSecurityDeposit.
  ///
  /// In en, this message translates to:
  /// **'Security deposit'**
  String get leaseSecurityDeposit;

  /// No description provided for @leaseSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session expired — please log in again'**
  String get leaseSessionExpired;

  /// No description provided for @leaseSignFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not sign the agreement — try again'**
  String get leaseSignFailed;

  /// No description provided for @leaseSignSubmit.
  ///
  /// In en, this message translates to:
  /// **'Sign & Submit'**
  String get leaseSignSubmit;

  /// No description provided for @leaseSignatureNotice.
  ///
  /// In en, this message translates to:
  /// **'Typing your name above and submitting is a legally binding electronic signature under the Information Technology Act, 2000, Section 10A.'**
  String get leaseSignatureNotice;

  /// No description provided for @leaseSince.
  ///
  /// In en, this message translates to:
  /// **'Since {date}'**
  String leaseSince(String date);

  /// No description provided for @leaseStatusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get leaseStatusDraft;

  /// No description provided for @leaseStatusSigned.
  ///
  /// In en, this message translates to:
  /// **'Signed'**
  String get leaseStatusSigned;

  /// No description provided for @leaseStatusTerminated.
  ///
  /// In en, this message translates to:
  /// **'Terminated'**
  String get leaseStatusTerminated;

  /// No description provided for @leaseSubmitting.
  ///
  /// In en, this message translates to:
  /// **'Submitting…'**
  String get leaseSubmitting;

  /// No description provided for @leaseTerm.
  ///
  /// In en, this message translates to:
  /// **'Term'**
  String get leaseTerm;

  /// No description provided for @leaseTermRange.
  ///
  /// In en, this message translates to:
  /// **'{start} to {end}'**
  String leaseTermRange(String start, String end);

  /// No description provided for @leaseTermsAndConditions.
  ///
  /// In en, this message translates to:
  /// **'Terms & Conditions'**
  String get leaseTermsAndConditions;

  /// No description provided for @leaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Lease'**
  String get leaseTitle;

  /// No description provided for @leaseTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get leaseTryAgain;

  /// No description provided for @leaseYourRental.
  ///
  /// In en, this message translates to:
  /// **'Your rental'**
  String get leaseYourRental;

  /// No description provided for @paymentsAllInvoices.
  ///
  /// In en, this message translates to:
  /// **'All invoices'**
  String get paymentsAllInvoices;

  /// No description provided for @paymentsAmountDue.
  ///
  /// In en, this message translates to:
  /// **'Amount due'**
  String get paymentsAmountDue;

  /// No description provided for @paymentsCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up.'**
  String get paymentsCaughtUp;

  /// No description provided for @paymentsDownloadPdf.
  ///
  /// In en, this message translates to:
  /// **'Download PDF'**
  String get paymentsDownloadPdf;

  /// No description provided for @paymentsDueDate.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String paymentsDueDate(String date);

  /// No description provided for @paymentsDueDateStatus.
  ///
  /// In en, this message translates to:
  /// **'Due {date} · {status}'**
  String paymentsDueDateStatus(String date, String status);

  /// No description provided for @paymentsEntryDeposit.
  ///
  /// In en, this message translates to:
  /// **'Deposit'**
  String get paymentsEntryDeposit;

  /// No description provided for @paymentsEntryPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get paymentsEntryPayment;

  /// No description provided for @paymentsEntryRent.
  ///
  /// In en, this message translates to:
  /// **'Rent · {month}'**
  String paymentsEntryRent(String month);

  /// No description provided for @paymentsFailed.
  ///
  /// In en, this message translates to:
  /// **'Payment failed'**
  String get paymentsFailed;

  /// No description provided for @paymentsInCredit.
  ///
  /// In en, this message translates to:
  /// **'You are in credit by {amount}.'**
  String paymentsInCredit(String amount);

  /// No description provided for @paymentsInvoice.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get paymentsInvoice;

  /// No description provided for @paymentsInvoiceCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} invoice} other{{count} invoices}}'**
  String paymentsInvoiceCount(int count);

  /// No description provided for @paymentsInvoices.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get paymentsInvoices;

  /// No description provided for @paymentsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load — try again'**
  String get paymentsLoadError;

  /// No description provided for @paymentsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your dues — try again'**
  String get paymentsLoadFailed;

  /// No description provided for @paymentsMethodBankTransfer.
  ///
  /// In en, this message translates to:
  /// **'Bank transfer'**
  String get paymentsMethodBankTransfer;

  /// No description provided for @paymentsMethodCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get paymentsMethodCash;

  /// No description provided for @paymentsMethodOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get paymentsMethodOnline;

  /// No description provided for @paymentsNoActivity.
  ///
  /// In en, this message translates to:
  /// **'No recent activity'**
  String get paymentsNoActivity;

  /// No description provided for @paymentsNoInvoices.
  ///
  /// In en, this message translates to:
  /// **'No invoices yet'**
  String get paymentsNoInvoices;

  /// No description provided for @paymentsNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Payments are not configured yet — try again later'**
  String get paymentsNotConfigured;

  /// No description provided for @paymentsNotYetBilled.
  ///
  /// In en, this message translates to:
  /// **'Not yet billed'**
  String get paymentsNotYetBilled;

  /// No description provided for @paymentsNothingRightNow.
  ///
  /// In en, this message translates to:
  /// **'Nothing to pay right now'**
  String get paymentsNothingRightNow;

  /// No description provided for @paymentsNothingToPay.
  ///
  /// In en, this message translates to:
  /// **'Nothing to Pay'**
  String get paymentsNothingToPay;

  /// No description provided for @paymentsPaidOn.
  ///
  /// In en, this message translates to:
  /// **'Paid {date}'**
  String paymentsPaidOn(String date);

  /// No description provided for @paymentsPay.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get paymentsPay;

  /// No description provided for @paymentsPayAmount.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount}'**
  String paymentsPayAmount(String amount);

  /// No description provided for @paymentsPdfGetFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not get the PDF — try again'**
  String get paymentsPdfGetFailed;

  /// No description provided for @paymentsPdfOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the PDF'**
  String get paymentsPdfOpenFailed;

  /// No description provided for @paymentsRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent payments'**
  String get paymentsRecent;

  /// No description provided for @paymentsReconnect.
  ///
  /// In en, this message translates to:
  /// **'Reconnect'**
  String get paymentsReconnect;

  /// No description provided for @paymentsSeeDetails.
  ///
  /// In en, this message translates to:
  /// **'See details'**
  String get paymentsSeeDetails;

  /// No description provided for @paymentsSeeInvoices.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{See the {count} invoice} other{See the {count} invoices}}'**
  String paymentsSeeInvoices(int count);

  /// No description provided for @paymentsStartFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not start payment — try again'**
  String get paymentsStartFailed;

  /// No description provided for @paymentsStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get paymentsStatusCancelled;

  /// No description provided for @paymentsStatusPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paymentsStatusPaid;

  /// No description provided for @paymentsStatusToPay.
  ///
  /// In en, this message translates to:
  /// **'To pay'**
  String get paymentsStatusToPay;

  /// No description provided for @paymentsSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Payment submitted — pull to refresh in a moment to confirm'**
  String get paymentsSubmitted;

  /// No description provided for @paymentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get paymentsTitle;

  /// No description provided for @paymentsTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get paymentsTotal;

  /// No description provided for @paymentsTransactionsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load recent transactions'**
  String get paymentsTransactionsFailed;

  /// No description provided for @paymentsTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get paymentsTryAgain;

  /// No description provided for @paymentsUnbilledFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load charges since your last invoice'**
  String get paymentsUnbilledFailed;

  /// No description provided for @paymentsUnbilledTotal.
  ///
  /// In en, this message translates to:
  /// **'Total {amount}. This goes on your next invoice.'**
  String paymentsUnbilledTotal(String amount);

  /// No description provided for @profileAccountDetails.
  ///
  /// In en, this message translates to:
  /// **'Account Details'**
  String get profileAccountDetails;

  /// No description provided for @profileAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get profileAccountTitle;

  /// No description provided for @profileActionNeeded.
  ///
  /// In en, this message translates to:
  /// **'Action needed'**
  String get profileActionNeeded;

  /// No description provided for @profileAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get profileAdd;

  /// No description provided for @profileAddContact.
  ///
  /// In en, this message translates to:
  /// **'Add contact'**
  String get profileAddContact;

  /// No description provided for @profileAdding.
  ///
  /// In en, this message translates to:
  /// **'Adding…'**
  String get profileAdding;

  /// No description provided for @profileAppFeedback.
  ///
  /// In en, this message translates to:
  /// **'App Feedback'**
  String get profileAppFeedback;

  /// No description provided for @profileButtonLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get profileButtonLoading;

  /// No description provided for @profileChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get profileChangePassword;

  /// No description provided for @profileContactSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save — try again'**
  String get profileContactSaveFailed;

  /// No description provided for @profileContactsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your emergency contacts — try again'**
  String get profileContactsLoadFailed;

  /// No description provided for @profileCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get profileCurrentPassword;

  /// No description provided for @profileCurrentPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Your current password'**
  String get profileCurrentPasswordHint;

  /// No description provided for @profileCurrentPasswordWrong.
  ///
  /// In en, this message translates to:
  /// **'Current password is incorrect'**
  String get profileCurrentPasswordWrong;

  /// No description provided for @profileDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get profileDelete;

  /// No description provided for @profileDetailsSaved.
  ///
  /// In en, this message translates to:
  /// **'Account details updated'**
  String get profileDetailsSaved;

  /// No description provided for @profileEditContact.
  ///
  /// In en, this message translates to:
  /// **'Edit contact'**
  String get profileEditContact;

  /// No description provided for @profileEmergencyContacts.
  ///
  /// In en, this message translates to:
  /// **'Emergency Contacts'**
  String get profileEmergencyContacts;

  /// No description provided for @profileEnterCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password'**
  String get profileEnterCurrentPassword;

  /// No description provided for @profileFeedbackIntro.
  ///
  /// In en, this message translates to:
  /// **'Tell us what’s working, what’s not, or what you wish the app did.'**
  String get profileFeedbackIntro;

  /// No description provided for @profileFeedbackSentAs.
  ///
  /// In en, this message translates to:
  /// **'Sent as an email to {email}'**
  String profileFeedbackSentAs(String email);

  /// No description provided for @profileIdentityVerification.
  ///
  /// In en, this message translates to:
  /// **'Identity verification'**
  String get profileIdentityVerification;

  /// No description provided for @profileLanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get profileLanguageEnglish;

  /// No description provided for @profileLanguageHindi.
  ///
  /// In en, this message translates to:
  /// **'Hindi'**
  String get profileLanguageHindi;

  /// No description provided for @profileLanguageMalayalam.
  ///
  /// In en, this message translates to:
  /// **'Malayalam'**
  String get profileLanguageMalayalam;

  /// No description provided for @profileLanguageRow.
  ///
  /// In en, this message translates to:
  /// **'Language: {language}'**
  String profileLanguageRow(String language);

  /// No description provided for @profileLanguageTamil.
  ///
  /// In en, this message translates to:
  /// **'Tamil'**
  String get profileLanguageTamil;

  /// No description provided for @profileLanguageTelugu.
  ///
  /// In en, this message translates to:
  /// **'Telugu'**
  String get profileLanguageTelugu;

  /// No description provided for @profileLanguageUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update language — try again'**
  String get profileLanguageUpdateFailed;

  /// No description provided for @profileLegalUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated {date}'**
  String profileLegalUpdated(String date);

  /// No description provided for @profileLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your profile'**
  String get profileLoadFailed;

  /// No description provided for @profileLoadFailedRetry.
  ///
  /// In en, this message translates to:
  /// **'Could not load your profile — try again'**
  String get profileLoadFailedRetry;

  /// No description provided for @profileMessagesBody.
  ///
  /// In en, this message translates to:
  /// **'Messages about your rent and stay, such as payment updates, may be sent to your registered phone number — this can’t be turned off from the app yet.'**
  String get profileMessagesBody;

  /// No description provided for @profileMessagesTitle.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp & SMS messages'**
  String get profileMessagesTitle;

  /// No description provided for @profileName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get profileName;

  /// No description provided for @profileNamePhoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Name and phone are required'**
  String get profileNamePhoneRequired;

  /// No description provided for @profileNoEmail.
  ///
  /// In en, this message translates to:
  /// **'No email on file'**
  String get profileNoEmail;

  /// No description provided for @profileNoEmergencyContacts.
  ///
  /// In en, this message translates to:
  /// **'No emergency contacts yet — tap \"Add contact\" to add one.'**
  String get profileNoEmergencyContacts;

  /// No description provided for @profileNoProperty.
  ///
  /// In en, this message translates to:
  /// **'No property on file'**
  String get profileNoProperty;

  /// No description provided for @profileNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Not verified'**
  String get profileNotVerified;

  /// No description provided for @profileNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get profileNotifications;

  /// No description provided for @profileNotificationsIntro.
  ///
  /// In en, this message translates to:
  /// **'Per-notification controls aren\'t available yet — here\'s what\'s on today.'**
  String get profileNotificationsIntro;

  /// No description provided for @profileOpeningEmail.
  ///
  /// In en, this message translates to:
  /// **'Opening your email app…'**
  String get profileOpeningEmail;

  /// No description provided for @profileOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get profileOptional;

  /// No description provided for @profileOtpExpired.
  ///
  /// In en, this message translates to:
  /// **'OTP expired — try again'**
  String get profileOtpExpired;

  /// No description provided for @profilePasswordMinHint.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get profilePasswordMinHint;

  /// No description provided for @profilePasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Must be at least 8 characters'**
  String get profilePasswordTooShort;

  /// No description provided for @profilePasswordUpdated.
  ///
  /// In en, this message translates to:
  /// **'Password updated'**
  String get profilePasswordUpdated;

  /// No description provided for @profilePending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get profilePending;

  /// No description provided for @profilePermanentAddress.
  ///
  /// In en, this message translates to:
  /// **'Permanent address'**
  String get profilePermanentAddress;

  /// No description provided for @profilePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get profilePhone;

  /// No description provided for @profilePreferredLanguage.
  ///
  /// In en, this message translates to:
  /// **'Preferred language'**
  String get profilePreferredLanguage;

  /// No description provided for @profilePrimary.
  ///
  /// In en, this message translates to:
  /// **'Primary'**
  String get profilePrimary;

  /// No description provided for @profilePrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get profilePrivacyPolicy;

  /// No description provided for @profileProperty.
  ///
  /// In en, this message translates to:
  /// **'Property'**
  String get profileProperty;

  /// No description provided for @profilePushBody.
  ///
  /// In en, this message translates to:
  /// **'Sent to this device when your property manager or the app has an update for you, if you granted permission on install.'**
  String get profilePushBody;

  /// No description provided for @profilePushTitle.
  ///
  /// In en, this message translates to:
  /// **'Push notifications'**
  String get profilePushTitle;

  /// No description provided for @profileRelationship.
  ///
  /// In en, this message translates to:
  /// **'Relationship (optional)'**
  String get profileRelationship;

  /// No description provided for @profileRelationshipHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Parent, Spouse, Sibling'**
  String get profileRelationshipHint;

  /// No description provided for @profileRemoveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not remove — try again'**
  String get profileRemoveFailed;

  /// No description provided for @profileSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save — check your connection and try again'**
  String get profileSaveFailed;

  /// No description provided for @profileSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get profileSaving;

  /// No description provided for @profileSectionLegal.
  ///
  /// In en, this message translates to:
  /// **'Legal'**
  String get profileSectionLegal;

  /// No description provided for @profileSectionPreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get profileSectionPreferences;

  /// No description provided for @profileSectionProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileSectionProfile;

  /// No description provided for @profileSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get profileSend;

  /// No description provided for @profileSetPrimary.
  ///
  /// In en, this message translates to:
  /// **'Set as primary'**
  String get profileSetPrimary;

  /// No description provided for @profileSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get profileSignOut;

  /// No description provided for @profileSignOutBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ll need to sign in again to use the app.'**
  String get profileSignOutBody;

  /// No description provided for @profileSignOutRow.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get profileSignOutRow;

  /// No description provided for @profileSignOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get profileSignOutTitle;

  /// No description provided for @profileTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms & Conditions'**
  String get profileTerms;

  /// No description provided for @profileTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get profileTryAgain;

  /// No description provided for @profileUnconnected.
  ///
  /// In en, this message translates to:
  /// **'Account Details, Emergency Contacts, and your property will show up here once your property manager adds you.'**
  String get profileUnconnected;

  /// No description provided for @profileUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update — try again'**
  String get profileUpdateFailed;

  /// No description provided for @profileUpdatePassword.
  ///
  /// In en, this message translates to:
  /// **'Update password'**
  String get profileUpdatePassword;

  /// No description provided for @profileUpdating.
  ///
  /// In en, this message translates to:
  /// **'Updating…'**
  String get profileUpdating;

  /// No description provided for @profileVerificationFailed.
  ///
  /// In en, this message translates to:
  /// **'Verification failed — try again'**
  String get profileVerificationFailed;

  /// No description provided for @profileVerificationInProgress.
  ///
  /// In en, this message translates to:
  /// **'Verification in progress'**
  String get profileVerificationInProgress;

  /// No description provided for @profileVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get profileVerified;

  /// No description provided for @profileVerifyNow.
  ///
  /// In en, this message translates to:
  /// **'Verify now'**
  String get profileVerifyNow;

  /// No description provided for @profileVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version} ({build})'**
  String profileVersion(String version, String build);

  /// No description provided for @profileWriteMessage.
  ///
  /// In en, this message translates to:
  /// **'Write a message before sending'**
  String get profileWriteMessage;

  /// No description provided for @profileYourFeedback.
  ///
  /// In en, this message translates to:
  /// **'Your feedback'**
  String get profileYourFeedback;

  /// No description provided for @renewalAlreadyPending.
  ///
  /// In en, this message translates to:
  /// **'A renewal request is already pending'**
  String get renewalAlreadyPending;

  /// No description provided for @renewalDateChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get renewalDateChange;

  /// No description provided for @renewalDateOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get renewalDateOptional;

  /// No description provided for @renewalHistory.
  ///
  /// In en, this message translates to:
  /// **'Request history'**
  String get renewalHistory;

  /// No description provided for @renewalIntro.
  ///
  /// In en, this message translates to:
  /// **'Ask your manager to renew and they\'ll draw up a new agreement.'**
  String get renewalIntro;

  /// No description provided for @renewalIntroEnds.
  ///
  /// In en, this message translates to:
  /// **'Your stay ends in {month}. Ask your manager to renew and they\'ll draw up a new agreement.'**
  String renewalIntroEnds(String month);

  /// No description provided for @renewalNone.
  ///
  /// In en, this message translates to:
  /// **'No renewal requests yet'**
  String get renewalNone;

  /// No description provided for @renewalPendingNotice.
  ///
  /// In en, this message translates to:
  /// **'A renewal request is pending — your property manager has been notified.'**
  String get renewalPendingNotice;

  /// No description provided for @renewalPreferredDate.
  ///
  /// In en, this message translates to:
  /// **'Preferred end date'**
  String get renewalPreferredDate;

  /// No description provided for @renewalReconnectToRequest.
  ///
  /// In en, this message translates to:
  /// **'Reconnect to request a renewal'**
  String get renewalReconnectToRequest;

  /// No description provided for @renewalRequest.
  ///
  /// In en, this message translates to:
  /// **'Request renewal'**
  String get renewalRequest;

  /// No description provided for @renewalRequested.
  ///
  /// In en, this message translates to:
  /// **'Renewal requested — your property manager has been notified'**
  String get renewalRequested;

  /// No description provided for @renewalRequestedEndDate.
  ///
  /// In en, this message translates to:
  /// **'Requested end date: {date}'**
  String renewalRequestedEndDate(String date);

  /// No description provided for @renewalRequestedOn.
  ///
  /// In en, this message translates to:
  /// **'Requested {date}'**
  String renewalRequestedOn(String date);

  /// No description provided for @renewalSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send the request — try again'**
  String get renewalSendFailed;

  /// No description provided for @renewalSending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get renewalSending;

  /// No description provided for @renewalStatusAcknowledged.
  ///
  /// In en, this message translates to:
  /// **'Acknowledged'**
  String get renewalStatusAcknowledged;

  /// No description provided for @renewalStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get renewalStatusPending;

  /// No description provided for @renewalTitle.
  ///
  /// In en, this message translates to:
  /// **'Renewal'**
  String get renewalTitle;

  /// No description provided for @staleEarlier.
  ///
  /// In en, this message translates to:
  /// **'Showing saved data from earlier — check your connection'**
  String get staleEarlier;

  /// No description provided for @staleSince.
  ///
  /// In en, this message translates to:
  /// **'Showing saved data from {when} — check your connection'**
  String staleSince(String when);

  /// No description provided for @vehiclesAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get vehiclesAdd;

  /// No description provided for @vehiclesAddFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not add — try again'**
  String get vehiclesAddFailed;

  /// No description provided for @vehiclesAddRow.
  ///
  /// In en, this message translates to:
  /// **'Add a vehicle'**
  String get vehiclesAddRow;

  /// No description provided for @vehiclesAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add vehicle'**
  String get vehiclesAddTitle;

  /// No description provided for @vehiclesAdding.
  ///
  /// In en, this message translates to:
  /// **'Adding…'**
  String get vehiclesAdding;

  /// No description provided for @vehiclesColorOptional.
  ///
  /// In en, this message translates to:
  /// **'Color (optional)'**
  String get vehiclesColorOptional;

  /// No description provided for @vehiclesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No vehicles yet — tap \"Add a vehicle\" below to add one.'**
  String get vehiclesEmpty;

  /// No description provided for @vehiclesEnterPlate.
  ///
  /// In en, this message translates to:
  /// **'Enter a plate number'**
  String get vehiclesEnterPlate;

  /// No description provided for @vehiclesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your vehicles — try again'**
  String get vehiclesLoadFailed;

  /// No description provided for @vehiclesMenuDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete…'**
  String get vehiclesMenuDelete;

  /// No description provided for @vehiclesMenuStop.
  ///
  /// In en, this message translates to:
  /// **'Stop parking…'**
  String get vehiclesMenuStop;

  /// No description provided for @vehiclesMenuWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw request…'**
  String get vehiclesMenuWithdraw;

  /// No description provided for @vehiclesNoSpace.
  ///
  /// In en, this message translates to:
  /// **'No parking space free'**
  String get vehiclesNoSpace;

  /// No description provided for @vehiclesParking.
  ///
  /// In en, this message translates to:
  /// **'Parking'**
  String get vehiclesParking;

  /// No description provided for @vehiclesParkingDeclined.
  ///
  /// In en, this message translates to:
  /// **'Parking declined: {reason}'**
  String vehiclesParkingDeclined(String reason);

  /// No description provided for @vehiclesParkingFrom.
  ///
  /// In en, this message translates to:
  /// **'Parking from {date}'**
  String vehiclesParkingFrom(String date);

  /// No description provided for @vehiclesParkingLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load parking. Pull down to try again.'**
  String get vehiclesParkingLoadFailed;

  /// No description provided for @vehiclesParkingRequested.
  ///
  /// In en, this message translates to:
  /// **'Parking requested · waiting for the hostel'**
  String get vehiclesParkingRequested;

  /// No description provided for @vehiclesParkingUntil.
  ///
  /// In en, this message translates to:
  /// **'Parking until {date}'**
  String vehiclesParkingUntil(String date);

  /// No description provided for @vehiclesPlateNumber.
  ///
  /// In en, this message translates to:
  /// **'Plate number'**
  String get vehiclesPlateNumber;

  /// No description provided for @vehiclesPriceFree.
  ///
  /// In en, this message translates to:
  /// **'free'**
  String get vehiclesPriceFree;

  /// No description provided for @vehiclesPriceMonthly.
  ///
  /// In en, this message translates to:
  /// **'{price} a month'**
  String vehiclesPriceMonthly(String price);

  /// No description provided for @vehiclesRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get vehiclesRemove;

  /// No description provided for @vehiclesRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'\"{plate}\" will be permanently removed. This can\'t be undone.'**
  String vehiclesRemoveBody(String plate);

  /// No description provided for @vehiclesRemoveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not remove — try again'**
  String get vehiclesRemoveFailed;

  /// No description provided for @vehiclesRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove vehicle?'**
  String get vehiclesRemoveTitle;

  /// No description provided for @vehiclesRequestBodyFree.
  ///
  /// In en, this message translates to:
  /// **'Free. It starts once the hostel approves it.'**
  String get vehiclesRequestBodyFree;

  /// No description provided for @vehiclesRequestBodyPaid.
  ///
  /// In en, this message translates to:
  /// **'{price} a month, added to your rent bill. It starts once the hostel approves it.'**
  String vehiclesRequestBodyPaid(String price);

  /// No description provided for @vehiclesRequestParkingFree.
  ///
  /// In en, this message translates to:
  /// **'Request parking · free'**
  String get vehiclesRequestParkingFree;

  /// No description provided for @vehiclesRequestParkingPaid.
  ///
  /// In en, this message translates to:
  /// **'Request parking · {price} a month'**
  String vehiclesRequestParkingPaid(String price);

  /// No description provided for @vehiclesRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Request parking?'**
  String get vehiclesRequestTitle;

  /// No description provided for @vehiclesSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send — try again'**
  String get vehiclesSendFailed;

  /// No description provided for @vehiclesSendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get vehiclesSendRequest;

  /// No description provided for @vehiclesSpace.
  ///
  /// In en, this message translates to:
  /// **'space {space}'**
  String vehiclesSpace(String space);

  /// No description provided for @vehiclesStopBody.
  ///
  /// In en, this message translates to:
  /// **'You keep the space until {date} and pay up to then. Days you do not use are not refunded.'**
  String vehiclesStopBody(String date);

  /// No description provided for @vehiclesStopNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Your parking has not started, so nothing is charged.'**
  String get vehiclesStopNotStarted;

  /// No description provided for @vehiclesStopParking.
  ///
  /// In en, this message translates to:
  /// **'Stop parking'**
  String get vehiclesStopParking;

  /// No description provided for @vehiclesStopTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop parking?'**
  String get vehiclesStopTitle;

  /// No description provided for @vehiclesTitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicles'**
  String get vehiclesTitle;

  /// No description provided for @vehiclesType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get vehiclesType;

  /// No description provided for @vehiclesTypeBike.
  ///
  /// In en, this message translates to:
  /// **'Bike'**
  String get vehiclesTypeBike;

  /// No description provided for @vehiclesTypeCar.
  ///
  /// In en, this message translates to:
  /// **'Car'**
  String get vehiclesTypeCar;

  /// No description provided for @vehiclesTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get vehiclesTypeOther;

  /// No description provided for @vehiclesWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get vehiclesWithdraw;

  /// No description provided for @vehiclesWithdrawBody.
  ///
  /// In en, this message translates to:
  /// **'The hostel will no longer see your request for {plate}.'**
  String vehiclesWithdrawBody(String plate);

  /// No description provided for @vehiclesWithdrawFirst.
  ///
  /// In en, this message translates to:
  /// **'Withdraw the parking request first.'**
  String get vehiclesWithdrawFirst;

  /// No description provided for @vehiclesWithdrawTitle.
  ///
  /// In en, this message translates to:
  /// **'Withdraw request?'**
  String get vehiclesWithdrawTitle;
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
      <String>['en', 'hi', 'ml', 'ta', 'te'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'ml':
      return AppLocalizationsMl();
    case 'ta':
      return AppLocalizationsTa();
    case 'te':
      return AppLocalizationsTe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
