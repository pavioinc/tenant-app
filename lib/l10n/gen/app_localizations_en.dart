// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get amenitiesActionFailed => 'That did not work. Try again';

  @override
  String get amenitiesAfternoon => 'Afternoon';

  @override
  String get amenitiesAlreadyOnBill => 'This is already on your bill.';

  @override
  String get amenitiesAskForADropOff => 'Ask for a drop-off';

  @override
  String get amenitiesAskForDropOff => 'Ask for drop-off';

  @override
  String get amenitiesAsked => 'Asked. Take your things to the desk.';

  @override
  String get amenitiesBook => 'Book';

  @override
  String get amenitiesBookFailed => 'Could not book. Try again';

  @override
  String amenitiesBookFor(String price) {
    return 'Book for $price';
  }

  @override
  String get amenitiesBookTimeHeading => 'Book a time';

  @override
  String get amenitiesBooked => 'Booked';

  @override
  String get amenitiesBooking => 'Booking…';

  @override
  String get amenitiesBookingCancelled => 'Booking cancelled';

  @override
  String get amenitiesCameraFailed =>
      'The camera could not start. Ask the hostel to mark your slot as used.';

  @override
  String get amenitiesCameraPermission =>
      'Pavio needs the camera to read the code. Allow it in your phone settings.';

  @override
  String get amenitiesCancelBooking => 'Cancel booking';

  @override
  String get amenitiesCancelBookingTitle => 'Cancel this booking?';

  @override
  String get amenitiesCancelRequest => 'Cancel request';

  @override
  String get amenitiesCancelRequestTitle => 'Cancel this request?';

  @override
  String get amenitiesCancelled => 'Cancelled';

  @override
  String get amenitiesCodeFailed =>
      'Could not get a code. Check your connection';

  @override
  String get amenitiesCodeHint => 'Show this at the desk.';

  @override
  String amenitiesCodeSemantics(String digits) {
    return 'Code $digits';
  }

  @override
  String get amenitiesCollected => 'Collected';

  @override
  String amenitiesCollectedOn(String date) {
    return 'Collected $date';
  }

  @override
  String amenitiesCredited(String amount) {
    return '$amount credited.';
  }

  @override
  String get amenitiesDayToday => 'today';

  @override
  String get amenitiesDayTomorrow => 'tomorrow';

  @override
  String amenitiesDayUntil(String day, String time) {
    return '$day, until $time';
  }

  @override
  String amenitiesDropOffAbout(String day, int count) {
    return 'Drop off $day, about $count things';
  }

  @override
  String get amenitiesDropOffOn => 'Drop off on';

  @override
  String amenitiesDurationDays(int days) {
    return '$days days';
  }

  @override
  String amenitiesDurationHours(int hours) {
    return '$hours h';
  }

  @override
  String amenitiesDurationHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String amenitiesDurationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get amenitiesEvening => 'Evening';

  @override
  String get amenitiesFewer => 'Fewer';

  @override
  String get amenitiesFree => 'Free';

  @override
  String amenitiesFreeLeftThisMonth(int count) {
    return '$count free left this month';
  }

  @override
  String get amenitiesHowManyThings => 'About how many things';

  @override
  String amenitiesInUseUntil(String time) {
    return 'In use until $time';
  }

  @override
  String get amenitiesKeepIt => 'Keep it';

  @override
  String get amenitiesLast30Days => 'Last 30 days';

  @override
  String amenitiesLateCancelBody(String fee) {
    return 'It is late to cancel: a $fee fee goes on your next invoice.';
  }

  @override
  String get amenitiesLaundryHeading => 'Laundry and ironing';

  @override
  String get amenitiesLimitSemantics => 'Limit for extras used';

  @override
  String amenitiesLimitUsed(String owed, String limit) {
    return '$owed of your $limit limit for extras is in use';
  }

  @override
  String amenitiesLineBag(String quantity, String name) {
    return '$quantity bag $name';
  }

  @override
  String amenitiesLineBags(String quantity, String name) {
    return '$quantity bags $name';
  }

  @override
  String amenitiesLineKg(String quantity, String name) {
    return '$quantity kg $name';
  }

  @override
  String get amenitiesLoadFailed => 'Could not load. Pull down to try again';

  @override
  String amenitiesMinutesLeftToScan(int minutes) {
    return '$minutes min left to scan';
  }

  @override
  String get amenitiesMore => 'More';

  @override
  String get amenitiesMorning => 'Morning';

  @override
  String get amenitiesMyCode => 'My code';

  @override
  String get amenitiesNewCodeEveryTwoMinutes =>
      'A new code appears by itself every two minutes.';

  @override
  String amenitiesNextFreeToday(String time) {
    return 'Next free today at $time';
  }

  @override
  String get amenitiesNoCharge => 'There is no charge.';

  @override
  String get amenitiesNoDayOpen => 'No day is open right now.';

  @override
  String get amenitiesNoTimesLeft => 'No times left on this day';

  @override
  String get amenitiesNotNow => 'Not now';

  @override
  String get amenitiesNotOpenYet => 'Not open for booking yet';

  @override
  String get amenitiesNoteLabel => 'Anything to know (optional)';

  @override
  String get amenitiesNothingLeftToday =>
      'Nothing left today. See the coming days.';

  @override
  String get amenitiesNothingToBook => 'There is nothing to book yet.';

  @override
  String get amenitiesPayWhatCounted =>
      'You pay for what the desk counts, on your next invoice.';

  @override
  String amenitiesPriceEach(String price) {
    return '$price each';
  }

  @override
  String amenitiesPriceFrom(String price) {
    return 'from $price';
  }

  @override
  String amenitiesPriceOnStart(String price) {
    return '$price goes on your next invoice when you start.';
  }

  @override
  String amenitiesPricePerBag(String price) {
    return '$price a bag';
  }

  @override
  String amenitiesPricePerKg(String price) {
    return '$price a kg';
  }

  @override
  String amenitiesReadyAboutAfterDropOff(int hours) {
    return 'Ready about $hours hours after drop-off';
  }

  @override
  String amenitiesReadyAboutAfterYouDropOff(int hours) {
    return 'Ready about $hours hours after you drop off.';
  }

  @override
  String amenitiesReadyBy(String day, String time) {
    return 'Ready by $day, $time';
  }

  @override
  String get amenitiesReadyToCollect =>
      'Ready to collect. Show your code at the desk.';

  @override
  String amenitiesReply(String note) {
    return 'Reply: $note';
  }

  @override
  String get amenitiesReportExample => 'For example, one shirt is missing';

  @override
  String get amenitiesReportProblem => 'Report a problem';

  @override
  String get amenitiesReportSent => 'Sent to the desk';

  @override
  String get amenitiesRequestCancelled => 'Request cancelled';

  @override
  String amenitiesRuleCancel(int minutes, String fee) {
    return 'Free to cancel until $minutes minutes before. After that the fee is $fee.';
  }

  @override
  String get amenitiesRuleNoCharge => 'No charge for this time.';

  @override
  String amenitiesRulePrice(String price) {
    return '$price goes on your next invoice once you start.';
  }

  @override
  String amenitiesRuleScan(int minutes) {
    return 'Scan the code on the machine within $minutes minutes of the start, or the time is released.';
  }

  @override
  String amenitiesRuleScanFee(int minutes, String fee) {
    return 'Scan the code on the machine within $minutes minutes of the start, or the time is released and a $fee fee applies.';
  }

  @override
  String get amenitiesScanAMachine => 'Scan a machine';

  @override
  String get amenitiesScanTimePassed => 'The time to scan has passed';

  @override
  String get amenitiesScanTitle => 'Scan the machine';

  @override
  String get amenitiesScanToStart => 'Scan to start';

  @override
  String get amenitiesSend => 'Send';

  @override
  String get amenitiesSending => 'Loading…';

  @override
  String get amenitiesShowMyCode => 'Show my code';

  @override
  String amenitiesSlotFree(int count) {
    return '$count free';
  }

  @override
  String get amenitiesSlotFull => 'Full';

  @override
  String get amenitiesSlotYours => 'Yours';

  @override
  String get amenitiesSlotsLoadFailed => 'Could not load the times. Try again';

  @override
  String amenitiesSlotsNoCharge(String length) {
    return 'No charge. Each time is $length.';
  }

  @override
  String amenitiesSlotsPrice(String price, String length) {
    return '$price a time, added to your next invoice. Each is $length.';
  }

  @override
  String amenitiesStartedOn(String unit) {
    return 'Started on $unit';
  }

  @override
  String amenitiesStartsIn(String length) {
    return 'Starts in $length';
  }

  @override
  String get amenitiesStatusCancelledLate => 'Cancelled late';

  @override
  String get amenitiesStatusMissed => 'Missed';

  @override
  String get amenitiesStatusUsed => 'Used';

  @override
  String get amenitiesStepAsked => 'Asked';

  @override
  String get amenitiesStepReady => 'Ready';

  @override
  String amenitiesStepSemantics(String name, int step, int total) {
    return '$name, step $step of $total';
  }

  @override
  String get amenitiesStepWithStaff => 'With staff';

  @override
  String amenitiesStripSemantics(int free, int total) {
    return '$free of $total times free today';
  }

  @override
  String get amenitiesTimeLeftToScan => 'Time left to scan';

  @override
  String get amenitiesTimeUntilNewCode => 'Time until a new code';

  @override
  String get amenitiesTitle => 'Amenities';

  @override
  String get amenitiesTomorrow => 'Tomorrow';

  @override
  String get amenitiesTryAgain => 'Try again';

  @override
  String amenitiesUntilDate(String time, String date) {
    return 'to $time, $date';
  }

  @override
  String get amenitiesWaitingAnswer => 'Waiting for an answer.';

  @override
  String get amenitiesWhatIsWrong => 'What is wrong?';

  @override
  String amenitiesYouReported(String message) {
    return 'You reported: $message';
  }

  @override
  String get amenitiesYourQrCode => 'Your QR code';

  @override
  String get authBirthdate => 'Birthdate (Optional)';

  @override
  String get authBirthdateFormat => 'MM/dd/yyyy';

  @override
  String get authConfirmNewPassword => 'Confirm new password';

  @override
  String get authCreateAccount => 'Create Account';

  @override
  String get authCreateAccountLink => 'New to Pavio? Create an account';

  @override
  String get authCreateAccountTitle => 'Create an Account';

  @override
  String get authCreating => 'Creating…';

  @override
  String get authEmail => 'Email';

  @override
  String get authEnterEmailPassword => 'Enter your email and password';

  @override
  String get authEnterFirstName => 'Enter your first name';

  @override
  String get authEnterLastName => 'Enter your last name';

  @override
  String get authEnterPasswordHint => 'Enter your password';

  @override
  String get authEnterResetCode => 'Enter the reset code from your email';

  @override
  String get authFirstName => 'First Name';

  @override
  String get authFirstNameExample => 'John';

  @override
  String get authForgotIntro =>
      'Enter the email you signed up with. If it has an account, we\'ll send a reset code.';

  @override
  String get authForgotPasswordLink => 'Forgot password?';

  @override
  String get authForgotPasswordTitle => 'Forgot password';

  @override
  String get authHaveAccount => 'Already have an account?';

  @override
  String get authInvalidEmail => 'Enter a valid email address';

  @override
  String get authInvalidResetCode =>
      'This code is invalid or has expired — request a new one';

  @override
  String get authLastName => 'Last Name';

  @override
  String get authLastNameExample => 'Smith';

  @override
  String get authLeaseEmail => 'Email Associated With Your Lease';

  @override
  String get authLeaseEmailNote =>
      'Please Note: You must use the email address associated with your lease.';

  @override
  String get authLeaseEmailWhy =>
      'This is how we get you connected to your property. Please contact your property manager if you don\'t recall which email address you used when applying.';

  @override
  String get authLogIn => 'Log in';

  @override
  String get authLogInLink => 'Log In';

  @override
  String get authLoggingIn => 'Logging in…';

  @override
  String get authLoginSubtitle =>
      'Log in to pay rent, raise complaints, and manage your stay.';

  @override
  String get authNetworkError =>
      'Network error — check your connection and try again';

  @override
  String get authNewPassword => 'New password';

  @override
  String get authNewPasswordHint => 'Enter a new password';

  @override
  String get authPassword => 'Password';

  @override
  String get authPasswordHint => 'Your password';

  @override
  String get authPasswordMismatch => 'Passwords do not match';

  @override
  String get authPasswordResetDone =>
      'Password updated — log in with your new password';

  @override
  String get authPasswordRules =>
      'Minimum 8 characters, 1 lowercase letter, 1 uppercase letter, 1 number, and 1 special character';

  @override
  String get authReenterPasswordHint => 'Re-enter new password';

  @override
  String get authResetCode => 'Reset code';

  @override
  String get authResetCodeHint => 'Paste the code from your email';

  @override
  String get authResetCodeSent =>
      'If that email has an account, we\'ve sent a reset code.';

  @override
  String get authResetIntro =>
      'Enter the code we emailed you, along with your new password.';

  @override
  String get authResetPassword => 'Reset password';

  @override
  String get authResetting => 'Resetting…';

  @override
  String get authSendResetCode => 'Send reset code';

  @override
  String get authSending => 'Sending…';

  @override
  String get authWeakPassword =>
      'Password does not meet the requirements below';

  @override
  String get authWelcomeBack => 'Welcome back';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonClose => 'Close';

  @override
  String commonDaysAgo(int days) {
    return '$days days ago';
  }

  @override
  String get commonHidePassword => 'Hide password';

  @override
  String get commonRequestFailed => 'request failed';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonSave => 'Save';

  @override
  String get commonShowPassword => 'Show password';

  @override
  String get commonToday => 'Today';

  @override
  String get commonYesterday => 'Yesterday';

  @override
  String get complaintsAddUpdate => 'Add an update…';

  @override
  String get complaintsCategoryCleaning => 'Cleaning';

  @override
  String get complaintsCategoryElectrical => 'Electrical';

  @override
  String get complaintsCategoryFurniture => 'Furniture';

  @override
  String get complaintsCategoryInternet => 'Internet';

  @override
  String get complaintsCategoryLabel => 'Category';

  @override
  String get complaintsCategoryNoise => 'Noise';

  @override
  String get complaintsCategoryOther => 'Other';

  @override
  String get complaintsCategoryPlumbing => 'Plumbing';

  @override
  String complaintsCategoryRoom(String category, String room) {
    return '$category · Room $room';
  }

  @override
  String get complaintsDescribeIssue => 'Describe the issue';

  @override
  String get complaintsDescription => 'Description';

  @override
  String get complaintsEmptyOpen =>
      'No open requests — tap \"New request\" to raise one.';

  @override
  String get complaintsEmptyResolved => 'No resolved requests yet.';

  @override
  String get complaintsLoadFailed =>
      'Could not load your maintenance requests — try again';

  @override
  String get complaintsNewRequest => 'New request';

  @override
  String get complaintsNoReply => 'No reply yet';

  @override
  String get complaintsNoUpdates =>
      'No updates yet — your property manager will reply here.';

  @override
  String complaintsOpenTab(int count) {
    return 'Open · $count';
  }

  @override
  String get complaintsPropertyManager => 'Property manager';

  @override
  String complaintsResolvedTab(int count) {
    return 'Resolved · $count';
  }

  @override
  String get complaintsSendFailed => 'Could not send — try again';

  @override
  String get complaintsStatusInProgress => 'In progress';

  @override
  String get complaintsStatusOpen => 'Open';

  @override
  String get complaintsStatusResolved => 'Resolved';

  @override
  String get complaintsSubmit => 'Submit';

  @override
  String get complaintsSubmitFailed => 'Could not submit — try again';

  @override
  String get complaintsSubmitting => 'Submitting…';

  @override
  String get complaintsTitle => 'Maintenance';

  @override
  String get complaintsUpdatesLoadFailed =>
      'Could not load updates — try again';

  @override
  String get complaintsYou => 'You';

  @override
  String get contactsCall => 'Call';

  @override
  String get contactsEmpty => 'No contacts on file yet';

  @override
  String get contactsLoadFailed =>
      'Could not load your property\'s contacts — try again';

  @override
  String contactsNoEmailApp(String email) {
    return 'No email app found — write to $email directly';
  }

  @override
  String contactsNoPhoneApp(String phone) {
    return 'No phone app found — call $phone directly';
  }

  @override
  String get contactsRoleManager => 'Property manager';

  @override
  String get contactsRoleOwner => 'Owner';

  @override
  String get contactsTitle => 'Contacts';

  @override
  String get documentsDelete => 'Delete…';

  @override
  String get documentsDownload => 'Download';

  @override
  String get documentsEmpty =>
      'No documents yet — tap \"Upload a document\" to add an ID proof or other document.';

  @override
  String get documentsLoadFailed => 'Could not load your documents — try again';

  @override
  String get documentsOpenFailed => 'Could not open — try again';

  @override
  String get documentsRejected => 'Rejected';

  @override
  String documentsRejectedWithNote(String note) {
    return 'Rejected — $note';
  }

  @override
  String get documentsRemove => 'Remove';

  @override
  String documentsRemoveBody(String name) {
    return '\"$name\" will be permanently removed. This can\'t be undone.';
  }

  @override
  String get documentsRemoveTitle => 'Remove document?';

  @override
  String get documentsShare => 'Share';

  @override
  String get documentsShareFailed => 'Could not share — try again';

  @override
  String get documentsTitle => 'Documents';

  @override
  String get documentsUpload => 'Upload a document';

  @override
  String get documentsUploadFailed => 'Could not upload — try again';

  @override
  String get documentsUploading => 'Uploading…';

  @override
  String get documentsVisibility =>
      'Documents you upload are visible to your property manager.';

  @override
  String get foodAwayDays => 'Days you will be away';

  @override
  String get foodFirstDayAway => 'First day away';

  @override
  String get foodLastDayAway => 'Last day away';

  @override
  String get foodNotPaused => 'Meals are not paused';

  @override
  String foodCancelItemTitle(String item) {
    return 'Cancel $item?';
  }

  @override
  String get foodCancelOrder => 'Cancel order';

  @override
  String get foodCancelPause => 'Cancel pause';

  @override
  String get foodCannotLeave => 'You cannot leave this plan.';

  @override
  String foodChangeUntil(String when) {
    return 'Change until $when';
  }

  @override
  String get foodChooseItem => 'Choose an item';

  @override
  String get foodClosedForChanges => 'Closed for changes';

  @override
  String get foodCodeHint => 'Show this where you collect your food.';

  @override
  String foodCutoffWhen(String time, String day) {
    return '$time $day';
  }

  @override
  String foodDayRange(String start, String end) {
    return '$start to $end';
  }

  @override
  String get foodEatAfterAll => 'Eat after all';

  @override
  String get foodEndPause => 'End pause';

  @override
  String foodEndsOn(String date) {
    return 'Ends on $date';
  }

  @override
  String get foodEveryoneOnPlan => 'Everyone here is on this plan.';

  @override
  String foodExtraWith(String meal, String day) {
    return 'Extra with $meal $day';
  }

  @override
  String foodGoesOnInvoice(String when) {
    return 'Goes on your next invoice. You can cancel until $when.';
  }

  @override
  String get foodJoinAgain => 'Join again';

  @override
  String foodJoinBody(String price, String date) {
    return '$price a month, billed with your rent. It starts on $date, and you pay only for the days from then.';
  }

  @override
  String foodJoinNamed(String name) {
    return 'Join $name';
  }

  @override
  String get foodJoinPlan => 'Join plan';

  @override
  String foodJoinTitle(String name) {
    return 'Join $name?';
  }

  @override
  String get foodLeaveBody =>
      'Meals already being cooked are still served. Days you have paid for and will not eat come off your next invoice.';

  @override
  String get foodLeavePlan => 'Leave plan';

  @override
  String get foodLeaveThePlan => 'Leave the plan';

  @override
  String foodLeaveTitle(String name) {
    return 'Leave $name?';
  }

  @override
  String get foodLeft => 'You have left the plan';

  @override
  String foodLeftCount(int count) {
    return '$count left';
  }

  @override
  String foodListAnd(String rest, String last) {
    return '$rest and $last';
  }

  @override
  String foodMealBackOn(String meal, String day) {
    return '$meal $day is back on';
  }

  @override
  String get foodMealPlans => 'Meal plans';

  @override
  String foodMealSkipped(String meal, String day) {
    return '$meal $day skipped';
  }

  @override
  String foodMealSkippedCredit(String meal, String day, String amount) {
    return '$meal $day skipped. $amount comes off your next invoice';
  }

  @override
  String foodMealsEveryDay(String meals) {
    return '$meals, every day';
  }

  @override
  String foodMealsPaused(String days) {
    return 'Meals paused $days';
  }

  @override
  String get foodMenuNotSet => 'Menu not set yet';

  @override
  String get foodNoMealsHere => 'No meals are served here yet.';

  @override
  String get foodNonVegetarian => 'Non-vegetarian';

  @override
  String get foodOneLess => 'One less';

  @override
  String get foodOneMore => 'One more';

  @override
  String get foodOrderCancelled => 'Order cancelled';

  @override
  String get foodOrderExtra => 'Order extra';

  @override
  String get foodOrderFailed =>
      'Could not order. Check your connection and try again';

  @override
  String foodOrderFor(String price) {
    return 'Order for $price';
  }

  @override
  String get foodOrdered => 'Ordered';

  @override
  String get foodOrdering => 'Ordering…';

  @override
  String get foodPause => 'Pause';

  @override
  String get foodPauseEnded => 'Pause ended';

  @override
  String get foodPauseSomeDays => 'Pause for some days';

  @override
  String foodPausedRange(String days) {
    return 'Paused $days';
  }

  @override
  String foodPricePerMonth(String price) {
    return '$price a month';
  }

  @override
  String get foodRemindMe => 'Remind me before a meal closes';

  @override
  String get foodRemindersOff => 'Reminders off';

  @override
  String get foodRemindersOn => 'Reminders on';

  @override
  String get foodSkipAllowed => 'You can skip meals.';

  @override
  String foodSkipAllowedLimited(int count) {
    return 'You can skip meals, up to $count times a month.';
  }

  @override
  String foodSkipCredit(String amount) {
    return 'Skip a meal and get $amount back.';
  }

  @override
  String foodSkipCreditLimited(String amount, int count) {
    return 'Skip a meal and get $amount back, up to $count times a month.';
  }

  @override
  String get foodSkipThisMeal => 'Skip this meal';

  @override
  String foodSkippedThisPeriod(int used) {
    return '$used skipped this billing period';
  }

  @override
  String foodSkipsUsed(int used, int max) {
    return '$used of $max skips used this billing period';
  }

  @override
  String get foodSoldOut => 'Sold out';

  @override
  String get foodStandingCollected => 'Collected';

  @override
  String get foodStandingOnPlan => 'On your plan';

  @override
  String get foodStandingPaused => 'Paused';

  @override
  String get foodStandingSkipped => 'Skipped';

  @override
  String foodStartsOn(String date) {
    return 'Starts on $date';
  }

  @override
  String get foodStayOnIt => 'Stay on it';

  @override
  String get foodTitle => 'Food';

  @override
  String get foodVegetarian => 'Vegetarian';

  @override
  String foodWouldStartOn(String date) {
    return 'Would start on $date';
  }

  @override
  String foodYouAreOn(String name) {
    return 'You are on $name';
  }

  @override
  String get guestsAdd => 'Add';

  @override
  String get guestsAddAGuest => 'Add a guest';

  @override
  String get guestsAddFailed => 'Could not add — try again';

  @override
  String get guestsAddTitle => 'Add guest';

  @override
  String get guestsAdding => 'Adding…';

  @override
  String get guestsDelete => 'Delete';

  @override
  String get guestsDenied => 'Denied entry';

  @override
  String get guestsDeparted => 'Departed';

  @override
  String guestsDepartedAt(String time) {
    return 'Departed $time';
  }

  @override
  String get guestsEmptyMessage =>
      'Add your visitor here and the front desk will know they\'re coming. Only you and your property manager can see this list.';

  @override
  String get guestsEmptyTitle => 'Expecting someone?';

  @override
  String get guestsEnterName => 'Enter a name';

  @override
  String get guestsInside => 'Inside';

  @override
  String guestsInsideSince(String time) {
    return 'Inside since $time';
  }

  @override
  String get guestsLoadFailed => 'Could not load your guests — try again';

  @override
  String get guestsName => 'Name';

  @override
  String get guestsNotArrived => 'Not arrived yet';

  @override
  String get guestsNotesOptional => 'Notes (optional)';

  @override
  String get guestsPhoneOptional => 'Phone (optional)';

  @override
  String get guestsPickDate => 'Pick a visit date';

  @override
  String get guestsRemove => 'Remove';

  @override
  String guestsRemoveBody(String name) {
    return '\"$name\" will be removed from your guest list. This can\'t be undone.';
  }

  @override
  String get guestsRemoveFailed => 'Could not remove — try again';

  @override
  String get guestsRemoveTitle => 'Remove guest?';

  @override
  String get guestsTitle => 'Guests';

  @override
  String get guestsTryAgain => 'Try again';

  @override
  String guestsVisitDate(String date) {
    return 'Visit date: $date';
  }

  @override
  String get homeAccount => 'Account';

  @override
  String homeAcrossBills(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Across $count bills',
      one: 'Across $count bill',
    );
    return '$_temp0';
  }

  @override
  String get homeAllPaidUp => 'All paid up';

  @override
  String get homeAlmostThere => 'Almost there';

  @override
  String homeAlmostThereBody(String who) {
    return 'Your account is ready. Ask your property manager to add $who to your room — the moment they do, everything here unlocks on its own. There\'s no code to enter.';
  }

  @override
  String get homeAlmostThereYou => 'you using the email you signed up with';

  @override
  String get homeAmenities => 'Amenities';

  @override
  String homeBed(String name) {
    return 'Bed $name';
  }

  @override
  String get homeBillsAndReceipts => 'Bills and receipts';

  @override
  String get homeCheckAgain => 'Check again';

  @override
  String get homeCheckingRent => 'Checking your rent…';

  @override
  String get homeComingUp => 'Coming up';

  @override
  String get homeConnected => 'You\'re connected to your property!';

  @override
  String get homeConnectionCheckFailed =>
      'Could not check connection — try again';

  @override
  String get homeContacts => 'Contacts';

  @override
  String get homeCopyEmail => 'Copy my email address';

  @override
  String get homeDocuments => 'Documents';

  @override
  String homeDropOffToday(String name) {
    return '$name: drop off today';
  }

  @override
  String homeDueBy(String date) {
    return 'Due $date';
  }

  @override
  String get homeDueNow => 'Due now';

  @override
  String get homeDueToday => 'Due today';

  @override
  String get homeEmailCopied => 'Email address copied';

  @override
  String homeFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '$count file',
    );
    return '$_temp0';
  }

  @override
  String get homeFood => 'Food';

  @override
  String get homeGreeting => 'Namaskaram 🙏';

  @override
  String get homeGuests => 'Guests';

  @override
  String homeInUseUntil(String time) {
    return 'In use until $time';
  }

  @override
  String homeLastChecked(String when) {
    return 'Last checked $when. Could not update.';
  }

  @override
  String homeLaundryReady(String name) {
    return '$name ready';
  }

  @override
  String get homeLease => 'Lease';

  @override
  String get homeLeaseAwaitingSignature =>
      'Your lease is waiting for your signature';

  @override
  String get homeLeaseDraft => 'Draft';

  @override
  String homeLeaseEndsInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Your lease ends in $days days',
      one: 'Your lease ends in $days day',
    );
    return '$_temp0';
  }

  @override
  String get homeLeaseEndsToday => 'Your lease ends today';

  @override
  String get homeLeaseSigned => 'Signed';

  @override
  String homeLeaseStatusEnds(String status, String date) {
    return '$status, ends $date';
  }

  @override
  String get homeLeaseTerminated => 'Terminated';

  @override
  String get homeMenuAndPlans => 'Menu and meal plans';

  @override
  String get homeNoFiles => 'No files yet';

  @override
  String get homeNoOpenRequests => 'No open requests';

  @override
  String get homeNotConnectedYet =>
      'Not connected yet — check back after your manager adds you.';

  @override
  String get homeNow => 'Now';

  @override
  String homeOpenRequests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count open requests',
      one: '$count open request',
    );
    return '$_temp0';
  }

  @override
  String homeOverdueSince(String date) {
    return 'Overdue since $date';
  }

  @override
  String homePayAmount(String amount) {
    return 'Pay $amount';
  }

  @override
  String get homePayments => 'Payments';

  @override
  String homeReadyToCollect(String name) {
    return '$name is ready to collect';
  }

  @override
  String homeReadyToStart(String unit) {
    return '$unit, ready to start';
  }

  @override
  String get homeRentLoadFailed => 'Could not load your rent.';

  @override
  String homeRoom(String name) {
    return 'Room $name';
  }

  @override
  String homeServingUntil(String time) {
    return 'Serving until $time';
  }

  @override
  String get homeTryAgain => 'Try again';

  @override
  String get homeUnlocksWhenConnected => 'Unlocks once you\'re connected';

  @override
  String get homeUpdating => 'Updating…';

  @override
  String get homeYourAccount => 'Your account';

  @override
  String get homeYourStay => 'Your stay';

  @override
  String get kycAadhaarInvalid => 'Enter your 12-digit Aadhaar number';

  @override
  String get kycAadhaarNumber => 'Aadhaar number';

  @override
  String get kycDifferentNumber => 'Use a different Aadhaar number';

  @override
  String get kycEnterOtp => 'Enter the OTP';

  @override
  String get kycIntro =>
      'We\'ll send a one-time code to verify your identity. Your full Aadhaar number is never stored — only the last 4 digits.';

  @override
  String get kycOtpIntro =>
      'Enter the 6-digit code sent to verify your Aadhaar.';

  @override
  String get kycSendFailed =>
      'Could not send the OTP — check your connection and try again';

  @override
  String get kycSendOtp => 'Send OTP';

  @override
  String get kycSending => 'Sending…';

  @override
  String get kycTitle => 'Identity verification';

  @override
  String get kycUnavailable =>
      'Your property does not offer Aadhaar verification in the app.';

  @override
  String get kycVerify => 'Verify';

  @override
  String get kycVerifyFailed =>
      'Could not verify — check your connection and try again';

  @override
  String get kycVerifyWithAadhaar => 'Verify with Aadhaar';

  @override
  String get kycVerifying => 'Verifying…';

  @override
  String get languageLabel => 'App language';

  @override
  String get leaseAgreeConsent =>
      'I have read and agree to the terms of this Rental Agreement.';

  @override
  String get leaseAgreementTitle => 'Rental Agreement';

  @override
  String leaseDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '$count day left',
    );
    return '$_temp0';
  }

  @override
  String get leaseDeposit => 'Deposit';

  @override
  String get leaseEnded => 'Lease ended';

  @override
  String get leaseFullName => 'Full legal name';

  @override
  String get leaseFullNameHint => 'As it appears on your ID';

  @override
  String get leaseLoadFailed => 'Could not load your lease details';

  @override
  String get leaseLoadFailedRetry =>
      'Could not load your lease details — try again';

  @override
  String get leaseMonthlyRent => 'Monthly rent';

  @override
  String leaseMonthsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months left',
      one: '$count month left',
    );
    return '$_temp0';
  }

  @override
  String get leaseMovedIn => 'Moved in';

  @override
  String get leaseNoAgreement => 'No agreement on file yet';

  @override
  String get leaseNoBed => 'Not assigned to a bed yet';

  @override
  String get leaseNoBilling => 'No billing set up yet';

  @override
  String get leaseNotCheckedIn => 'Not checked in yet';

  @override
  String get leaseOpenAgreementFailed =>
      'Could not open the agreement — try again';

  @override
  String get leaseOpening => 'Opening…';

  @override
  String get leasePerDay => '/ day';

  @override
  String get leasePerMonth => '/ month';

  @override
  String get leasePerWeek => '/ week';

  @override
  String get leaseReadAgreement => 'Read the agreement';

  @override
  String get leaseRent => 'Rent';

  @override
  String get leaseReviewSign => 'Review & sign';

  @override
  String get leaseRoomAndBed => 'Room & bed';

  @override
  String leaseRoomBedValue(String room, String bed) {
    return 'Room $room · Bed $bed';
  }

  @override
  String get leaseSecurityDeposit => 'Security deposit';

  @override
  String get leaseSessionExpired =>
      'Your session expired — please log in again';

  @override
  String get leaseSignFailed => 'Could not sign the agreement — try again';

  @override
  String get leaseSignSubmit => 'Sign & Submit';

  @override
  String get leaseSignatureNotice =>
      'Typing your name above and submitting is a legally binding electronic signature under the Information Technology Act, 2000, Section 10A.';

  @override
  String leaseSince(String date) {
    return 'Since $date';
  }

  @override
  String get leaseStatusDraft => 'Draft';

  @override
  String get leaseStatusSigned => 'Signed';

  @override
  String get leaseStatusTerminated => 'Terminated';

  @override
  String get leaseSubmitting => 'Submitting…';

  @override
  String get leaseTerm => 'Term';

  @override
  String leaseTermRange(String start, String end) {
    return '$start to $end';
  }

  @override
  String get leaseTermsAndConditions => 'Terms & Conditions';

  @override
  String get leaseTitle => 'Lease';

  @override
  String get leaseTryAgain => 'Try again';

  @override
  String get leaseYourRental => 'Your rental';

  @override
  String get paymentsAllInvoices => 'All invoices';

  @override
  String get paymentsAmountDue => 'Amount due';

  @override
  String get paymentsCaughtUp => 'You\'re all caught up.';

  @override
  String get paymentsDownloadPdf => 'Download PDF';

  @override
  String paymentsDueDate(String date) {
    return 'Due $date';
  }

  @override
  String paymentsDueDateStatus(String date, String status) {
    return 'Due $date · $status';
  }

  @override
  String get paymentsEntryDeposit => 'Deposit';

  @override
  String get paymentsEntryPayment => 'Payment';

  @override
  String paymentsEntryRent(String month) {
    return 'Rent · $month';
  }

  @override
  String get paymentsFailed => 'Payment failed';

  @override
  String paymentsInCredit(String amount) {
    return 'You are in credit by $amount.';
  }

  @override
  String get paymentsInvoice => 'Invoice';

  @override
  String paymentsInvoiceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count invoices',
      one: '$count invoice',
    );
    return '$_temp0';
  }

  @override
  String get paymentsInvoices => 'Invoices';

  @override
  String get paymentsLoadError => 'Could not load — try again';

  @override
  String get paymentsLoadFailed => 'Could not load your dues — try again';

  @override
  String get paymentsMethodBankTransfer => 'Bank transfer';

  @override
  String get paymentsMethodCash => 'Cash';

  @override
  String get paymentsMethodOnline => 'Online';

  @override
  String get paymentsNoActivity => 'No recent activity';

  @override
  String get paymentsNoInvoices => 'No invoices yet';

  @override
  String get paymentsNotConfigured =>
      'Payments are not configured yet — try again later';

  @override
  String get paymentsNotYetBilled => 'Not yet billed';

  @override
  String get paymentsNothingRightNow => 'Nothing to pay right now';

  @override
  String get paymentsNothingToPay => 'Nothing to Pay';

  @override
  String paymentsPaidOn(String date) {
    return 'Paid $date';
  }

  @override
  String get paymentsPay => 'Pay';

  @override
  String paymentsPayAmount(String amount) {
    return 'Pay $amount';
  }

  @override
  String get paymentsPdfGetFailed => 'Could not get the PDF — try again';

  @override
  String get paymentsPdfOpenFailed => 'Could not open the PDF';

  @override
  String get paymentsRecent => 'Recent payments';

  @override
  String get paymentsReconnect => 'Reconnect';

  @override
  String get paymentsSeeDetails => 'See details';

  @override
  String paymentsSeeInvoices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'See the $count invoices',
      one: 'See the $count invoice',
    );
    return '$_temp0';
  }

  @override
  String get paymentsStartFailed => 'Could not start payment — try again';

  @override
  String get paymentsStatusCancelled => 'Cancelled';

  @override
  String get paymentsStatusPaid => 'Paid';

  @override
  String get paymentsStatusToPay => 'To pay';

  @override
  String get paymentsSubmitted =>
      'Payment submitted — pull to refresh in a moment to confirm';

  @override
  String get paymentsTitle => 'Payments';

  @override
  String get paymentsTotal => 'Total';

  @override
  String get paymentsTransactionsFailed => 'Could not load recent transactions';

  @override
  String get paymentsTryAgain => 'Try again';

  @override
  String get paymentsUnbilledFailed =>
      'Could not load charges since your last invoice';

  @override
  String paymentsUnbilledTotal(String amount) {
    return 'Total $amount. This goes on your next invoice.';
  }

  @override
  String get profileAccountDetails => 'Account Details';

  @override
  String get profileAccountTitle => 'Account';

  @override
  String get profileActionNeeded => 'Action needed';

  @override
  String get profileAdd => 'Add';

  @override
  String get profileAddContact => 'Add contact';

  @override
  String get profileAdding => 'Adding…';

  @override
  String get profileAppFeedback => 'App Feedback';

  @override
  String get profileButtonLoading => 'Loading…';

  @override
  String get profileChangePassword => 'Change password';

  @override
  String get profileContactSaveFailed => 'Could not save — try again';

  @override
  String get profileContactsLoadFailed =>
      'Could not load your emergency contacts — try again';

  @override
  String get profileCurrentPassword => 'Current password';

  @override
  String get profileCurrentPasswordHint => 'Your current password';

  @override
  String get profileCurrentPasswordWrong => 'Current password is incorrect';

  @override
  String get profileDelete => 'Delete';

  @override
  String get profileDetailsSaved => 'Account details updated';

  @override
  String get profileEditContact => 'Edit contact';

  @override
  String get profileEmergencyContacts => 'Emergency Contacts';

  @override
  String get profileEnterCurrentPassword => 'Enter your current password';

  @override
  String get profileFeedbackIntro =>
      'Tell us what’s working, what’s not, or what you wish the app did.';

  @override
  String profileFeedbackSentAs(String email) {
    return 'Sent as an email to $email';
  }

  @override
  String get profileIdentityVerification => 'Identity verification';

  @override
  String get profileLanguageEnglish => 'English';

  @override
  String get profileLanguageHindi => 'Hindi';

  @override
  String get profileLanguageMalayalam => 'Malayalam';

  @override
  String profileLanguageRow(String language) {
    return 'Language: $language';
  }

  @override
  String get profileLanguageTamil => 'Tamil';

  @override
  String get profileLanguageTelugu => 'Telugu';

  @override
  String get profileLanguageUpdateFailed =>
      'Could not update language — try again';

  @override
  String profileLegalUpdated(String date) {
    return 'Last updated $date';
  }

  @override
  String get profileLoadFailed => 'Could not load your profile';

  @override
  String get profileLoadFailedRetry =>
      'Could not load your profile — try again';

  @override
  String get profileMessagesBody =>
      'Messages about your rent and stay, such as payment updates, may be sent to your registered phone number — this can’t be turned off from the app yet.';

  @override
  String get profileMessagesTitle => 'WhatsApp & SMS messages';

  @override
  String get profileName => 'Name';

  @override
  String get profileNamePhoneRequired => 'Name and phone are required';

  @override
  String get profileNoEmail => 'No email on file';

  @override
  String get profileNoEmergencyContacts =>
      'No emergency contacts yet — tap \"Add contact\" to add one.';

  @override
  String get profileNoProperty => 'No property on file';

  @override
  String get profileNotVerified => 'Not verified';

  @override
  String get profileNotifications => 'Notifications';

  @override
  String get profileNotificationsIntro =>
      'Per-notification controls aren\'t available yet — here\'s what\'s on today.';

  @override
  String get profileOpeningEmail => 'Opening your email app…';

  @override
  String get profileOptional => 'Optional';

  @override
  String get profileOtpExpired => 'OTP expired — try again';

  @override
  String get profilePasswordMinHint => 'At least 8 characters';

  @override
  String get profilePasswordTooShort => 'Must be at least 8 characters';

  @override
  String get profilePasswordUpdated => 'Password updated';

  @override
  String get profilePending => 'Pending';

  @override
  String get profilePermanentAddress => 'Permanent address';

  @override
  String get profilePhone => 'Phone';

  @override
  String get profilePreferredLanguage => 'Preferred language';

  @override
  String get profilePrimary => 'Primary';

  @override
  String get profilePrivacyPolicy => 'Privacy Policy';

  @override
  String get profileProperty => 'Property';

  @override
  String get profilePushBody =>
      'Sent to this device when your property manager or the app has an update for you, if you granted permission on install.';

  @override
  String get profilePushTitle => 'Push notifications';

  @override
  String get profileRelationship => 'Relationship (optional)';

  @override
  String get profileRelationshipHint => 'e.g. Parent, Spouse, Sibling';

  @override
  String get profileRemoveFailed => 'Could not remove — try again';

  @override
  String get profileSaveFailed =>
      'Could not save — check your connection and try again';

  @override
  String get profileSaving => 'Saving…';

  @override
  String get profileSectionLegal => 'Legal';

  @override
  String get profileSectionPreferences => 'Preferences';

  @override
  String get profileSectionProfile => 'Profile';

  @override
  String get profileSend => 'Send';

  @override
  String get profileSetPrimary => 'Set as primary';

  @override
  String get profileSignOut => 'Sign out';

  @override
  String get profileSignOutBody =>
      'You\'ll need to sign in again to use the app.';

  @override
  String get profileSignOutRow => 'Sign Out';

  @override
  String get profileSignOutTitle => 'Sign out?';

  @override
  String get profileTerms => 'Terms & Conditions';

  @override
  String get profileTryAgain => 'Try again';

  @override
  String get profileUnconnected =>
      'Account Details, Emergency Contacts, and your property will show up here once your property manager adds you.';

  @override
  String get profileUpdateFailed => 'Could not update — try again';

  @override
  String get profileUpdatePassword => 'Update password';

  @override
  String get profileUpdating => 'Updating…';

  @override
  String get profileVerificationFailed => 'Verification failed — try again';

  @override
  String get profileVerificationInProgress => 'Verification in progress';

  @override
  String get profileVerified => 'Verified';

  @override
  String get profileVerifyNow => 'Verify now';

  @override
  String profileVersion(String version, String build) {
    return 'Version $version ($build)';
  }

  @override
  String get profileWriteMessage => 'Write a message before sending';

  @override
  String get profileYourFeedback => 'Your feedback';

  @override
  String get renewalAlreadyPending => 'A renewal request is already pending';

  @override
  String get renewalDateChange => 'Change';

  @override
  String get renewalDateOptional => 'Optional';

  @override
  String get renewalHistory => 'Request history';

  @override
  String get renewalIntro =>
      'Ask your manager to renew and they\'ll draw up a new agreement.';

  @override
  String renewalIntroEnds(String month) {
    return 'Your stay ends in $month. Ask your manager to renew and they\'ll draw up a new agreement.';
  }

  @override
  String get renewalNone => 'No renewal requests yet';

  @override
  String get renewalPendingNotice =>
      'A renewal request is pending — your property manager has been notified.';

  @override
  String get renewalPreferredDate => 'Preferred end date';

  @override
  String get renewalReconnectToRequest => 'Reconnect to request a renewal';

  @override
  String get renewalRequest => 'Request renewal';

  @override
  String get renewalRequested =>
      'Renewal requested — your property manager has been notified';

  @override
  String renewalRequestedEndDate(String date) {
    return 'Requested end date: $date';
  }

  @override
  String renewalRequestedOn(String date) {
    return 'Requested $date';
  }

  @override
  String get renewalSendFailed => 'Could not send the request — try again';

  @override
  String get renewalSending => 'Sending…';

  @override
  String get renewalStatusAcknowledged => 'Acknowledged';

  @override
  String get renewalStatusPending => 'Pending';

  @override
  String get renewalTitle => 'Renewal';

  @override
  String get staleEarlier =>
      'Showing saved data from earlier — check your connection';

  @override
  String staleSince(String when) {
    return 'Showing saved data from $when — check your connection';
  }

  @override
  String get vehiclesAdd => 'Add';

  @override
  String get vehiclesAddFailed => 'Could not add — try again';

  @override
  String get vehiclesAddRow => 'Add a vehicle';

  @override
  String get vehiclesAddTitle => 'Add vehicle';

  @override
  String get vehiclesAdding => 'Adding…';

  @override
  String get vehiclesColorOptional => 'Color (optional)';

  @override
  String get vehiclesEmpty =>
      'No vehicles yet — tap \"Add a vehicle\" below to add one.';

  @override
  String get vehiclesEnterPlate => 'Enter a plate number';

  @override
  String get vehiclesLoadFailed => 'Could not load your vehicles — try again';

  @override
  String get vehiclesMenuDelete => 'Delete…';

  @override
  String get vehiclesMenuStop => 'Stop parking…';

  @override
  String get vehiclesMenuWithdraw => 'Withdraw request…';

  @override
  String get vehiclesNoSpace => 'No parking space free';

  @override
  String get vehiclesParking => 'Parking';

  @override
  String vehiclesParkingDeclined(String reason) {
    return 'Parking declined: $reason';
  }

  @override
  String vehiclesParkingFrom(String date) {
    return 'Parking from $date';
  }

  @override
  String get vehiclesParkingLoadFailed =>
      'Could not load parking. Pull down to try again.';

  @override
  String get vehiclesParkingRequested =>
      'Parking requested · waiting for the hostel';

  @override
  String vehiclesParkingUntil(String date) {
    return 'Parking until $date';
  }

  @override
  String get vehiclesPlateNumber => 'Plate number';

  @override
  String get vehiclesPriceFree => 'free';

  @override
  String vehiclesPriceMonthly(String price) {
    return '$price a month';
  }

  @override
  String get vehiclesRemove => 'Remove';

  @override
  String vehiclesRemoveBody(String plate) {
    return '\"$plate\" will be permanently removed. This can\'t be undone.';
  }

  @override
  String get vehiclesRemoveFailed => 'Could not remove — try again';

  @override
  String get vehiclesRemoveTitle => 'Remove vehicle?';

  @override
  String get vehiclesRequestBodyFree =>
      'Free. It starts once the hostel approves it.';

  @override
  String vehiclesRequestBodyPaid(String price) {
    return '$price a month, added to your rent bill. It starts once the hostel approves it.';
  }

  @override
  String get vehiclesRequestParkingFree => 'Request parking · free';

  @override
  String vehiclesRequestParkingPaid(String price) {
    return 'Request parking · $price a month';
  }

  @override
  String get vehiclesRequestTitle => 'Request parking?';

  @override
  String get vehiclesSendFailed => 'Could not send — try again';

  @override
  String get vehiclesSendRequest => 'Send request';

  @override
  String vehiclesSpace(String space) {
    return 'space $space';
  }

  @override
  String vehiclesStopBody(String date) {
    return 'You keep the space until $date and pay up to then. Days you do not use are not refunded.';
  }

  @override
  String get vehiclesStopNotStarted =>
      'Your parking has not started, so nothing is charged.';

  @override
  String get vehiclesStopParking => 'Stop parking';

  @override
  String get vehiclesStopTitle => 'Stop parking?';

  @override
  String get vehiclesTitle => 'Vehicles';

  @override
  String get vehiclesType => 'Type';

  @override
  String get vehiclesTypeBike => 'Bike';

  @override
  String get vehiclesTypeCar => 'Car';

  @override
  String get vehiclesTypeOther => 'Other';

  @override
  String get vehiclesWithdraw => 'Withdraw';

  @override
  String vehiclesWithdrawBody(String plate) {
    return 'The hostel will no longer see your request for $plate.';
  }

  @override
  String get vehiclesWithdrawFirst => 'Withdraw the parking request first.';

  @override
  String get vehiclesWithdrawTitle => 'Withdraw request?';
}
