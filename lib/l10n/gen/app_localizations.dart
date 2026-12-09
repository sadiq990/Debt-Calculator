import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalCupertinoLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalCupertinoLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Borrow'**
  String get appTitle;

  /// No description provided for @customersTitle.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get customersTitle;

  /// No description provided for @searchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search name or phone'**
  String get searchPlaceholder;

  /// No description provided for @addCustomer.
  ///
  /// In en, this message translates to:
  /// **'Add customer'**
  String get addCustomer;

  /// No description provided for @totalOwed.
  ///
  /// In en, this message translates to:
  /// **'Owed to you'**
  String get totalOwed;

  /// No description provided for @customersWithDebt.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No one owes you} =1{1 customer owes you} other{{count} customers owe you}}'**
  String customersWithDebt(int count);

  /// No description provided for @todayCredit.
  ///
  /// In en, this message translates to:
  /// **'Credit today'**
  String get todayCredit;

  /// No description provided for @todayPayments.
  ///
  /// In en, this message translates to:
  /// **'Paid today'**
  String get todayPayments;

  /// No description provided for @emptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your credit book is empty'**
  String get emptyTitle;

  /// No description provided for @emptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add the first customer who buys on credit. Borrow keeps every balance on this iPhone only.'**
  String get emptyBody;

  /// No description provided for @noResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get noResultsTitle;

  /// No description provided for @noResultsBody.
  ///
  /// In en, this message translates to:
  /// **'No customer matches “{query}”.'**
  String noResultsBody(String query);

  /// No description provided for @errorTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorTitle;

  /// No description provided for @errorBody.
  ///
  /// In en, this message translates to:
  /// **'Your data is safe. Please try again.'**
  String get errorBody;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @owes.
  ///
  /// In en, this message translates to:
  /// **'Owes'**
  String get owes;

  /// No description provided for @settled.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get settled;

  /// No description provided for @inCredit.
  ///
  /// In en, this message translates to:
  /// **'In credit'**
  String get inCredit;

  /// No description provided for @balance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get balance;

  /// No description provided for @remind.
  ///
  /// In en, this message translates to:
  /// **'Remind'**
  String get remind;

  /// No description provided for @giveCredit.
  ///
  /// In en, this message translates to:
  /// **'Credit'**
  String get giveCredit;

  /// No description provided for @getPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get getPayment;

  /// No description provided for @gaveCreditLabel.
  ///
  /// In en, this message translates to:
  /// **'Gave credit'**
  String get gaveCreditLabel;

  /// No description provided for @gotPaymentLabel.
  ///
  /// In en, this message translates to:
  /// **'Got payment'**
  String get gotPaymentLabel;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTitle;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No entries yet. Tap Credit when they take goods, Payment when they pay.'**
  String get historyEmpty;

  /// No description provided for @editCustomer.
  ///
  /// In en, this message translates to:
  /// **'Edit customer'**
  String get editCustomer;

  /// No description provided for @newCustomer.
  ///
  /// In en, this message translates to:
  /// **'New customer'**
  String get newCustomer;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @namePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'e.g. Aylin Kaya'**
  String get namePlaceholder;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a name.'**
  String get nameRequired;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone (optional)'**
  String get phoneLabel;

  /// No description provided for @phonePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'+44 7700 900123'**
  String get phonePlaceholder;

  /// No description provided for @phoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Use international format, e.g. +44 7700 900123.'**
  String get phoneInvalid;

  /// No description provided for @noteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteLabel;

  /// No description provided for @notePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Anything to remember'**
  String get notePlaceholder;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @deleteCustomer.
  ///
  /// In en, this message translates to:
  /// **'Delete customer'**
  String get deleteCustomer;

  /// No description provided for @deleteCustomerTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteCustomerTitle(String name);

  /// No description provided for @deleteCustomerBody.
  ///
  /// In en, this message translates to:
  /// **'This removes the customer and their whole history. It cannot be undone.'**
  String get deleteCustomerBody;

  /// No description provided for @deleteEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this entry?'**
  String get deleteEntryTitle;

  /// No description provided for @deleteEntryBody.
  ///
  /// In en, this message translates to:
  /// **'The balance will be recalculated. It cannot be undone.'**
  String get deleteEntryBody;

  /// No description provided for @amountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amountLabel;

  /// No description provided for @amountRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount above zero.'**
  String get amountRequired;

  /// No description provided for @dateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get dateLabel;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @editEntry.
  ///
  /// In en, this message translates to:
  /// **'Edit entry'**
  String get editEntry;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @shopSection.
  ///
  /// In en, this message translates to:
  /// **'Your shop'**
  String get shopSection;

  /// No description provided for @shopNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Shop name'**
  String get shopNameLabel;

  /// No description provided for @shopNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Shown in reminders'**
  String get shopNamePlaceholder;

  /// No description provided for @currencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currencyLabel;

  /// No description provided for @dataSection.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get dataSection;

  /// No description provided for @exportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export as CSV'**
  String get exportCsv;

  /// No description provided for @exportCsvHint.
  ///
  /// In en, this message translates to:
  /// **'Opens in Excel or Numbers'**
  String get exportCsvHint;

  /// No description provided for @backupJson.
  ///
  /// In en, this message translates to:
  /// **'Back up'**
  String get backupJson;

  /// No description provided for @backupJsonHint.
  ///
  /// In en, this message translates to:
  /// **'Save a backup file'**
  String get backupJsonHint;

  /// No description provided for @restoreJson.
  ///
  /// In en, this message translates to:
  /// **'Restore from backup'**
  String get restoreJson;

  /// No description provided for @restoreJsonHint.
  ///
  /// In en, this message translates to:
  /// **'Replaces all current data'**
  String get restoreJsonHint;

  /// No description provided for @restoreConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace all data?'**
  String get restoreConfirmTitle;

  /// No description provided for @restoreConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Your current customers and entries will be replaced by the backup.'**
  String get restoreConfirmBody;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @restoreDone.
  ///
  /// In en, this message translates to:
  /// **'Backup restored: {count} customers.'**
  String restoreDone(int count);

  /// No description provided for @restoreInvalid.
  ///
  /// In en, this message translates to:
  /// **'That file is not a Borrow backup.'**
  String get restoreInvalid;

  /// No description provided for @privacyNote.
  ///
  /// In en, this message translates to:
  /// **'Everything stays on this device. Borrow has no account, no server and no tracking.'**
  String get privacyNote;

  /// No description provided for @remindVia.
  ///
  /// In en, this message translates to:
  /// **'Send reminder'**
  String get remindVia;

  /// No description provided for @whatsapp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get whatsapp;

  /// No description provided for @sms.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get sms;

  /// No description provided for @shareOther.
  ///
  /// In en, this message translates to:
  /// **'Share…'**
  String get shareOther;

  /// No description provided for @reminderText.
  ///
  /// In en, this message translates to:
  /// **'Hi {name}, a friendly reminder: your balance at {shop} is {amount}. Thank you!'**
  String reminderText(String name, String shop, String amount);

  /// No description provided for @defaultShopName.
  ///
  /// In en, this message translates to:
  /// **'our shop'**
  String get defaultShopName;

  /// No description provided for @couldNotOpen.
  ///
  /// In en, this message translates to:
  /// **'Could not open {app}.'**
  String couldNotOpen(String app);

  /// No description provided for @nothingToRemind.
  ///
  /// In en, this message translates to:
  /// **'{name} owes nothing right now.'**
  String nothingToRemind(String name);

  /// No description provided for @csvHeader.
  ///
  /// In en, this message translates to:
  /// **'Date,Customer,Phone,Type,Amount,Note'**
  String get csvHeader;

  /// No description provided for @csvCredit.
  ///
  /// In en, this message translates to:
  /// **'Credit'**
  String get csvCredit;

  /// No description provided for @csvPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get csvPayment;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get filterOverdue;

  /// No description provided for @overdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get overdue;

  /// No description provided for @dueOn.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String dueOn(String date);

  /// No description provided for @quietDays.
  ///
  /// In en, this message translates to:
  /// **'No payment for {days} days'**
  String quietDays(int days);

  /// No description provided for @noOverdueTitle.
  ///
  /// In en, this message translates to:
  /// **'Nobody is overdue'**
  String get noOverdueTitle;

  /// No description provided for @noOverdueBody.
  ///
  /// In en, this message translates to:
  /// **'Customers show up here when a promised date has passed or they have not paid for 30 days.'**
  String get noOverdueBody;

  /// No description provided for @dueDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Promised to pay on (optional)'**
  String get dueDateLabel;

  /// No description provided for @dueDateNone.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get dueDateNone;

  /// No description provided for @clearDueDate.
  ///
  /// In en, this message translates to:
  /// **'Clear date'**
  String get clearDueDate;

  /// No description provided for @statement.
  ///
  /// In en, this message translates to:
  /// **'Statement'**
  String get statement;

  /// No description provided for @statementTitle.
  ///
  /// In en, this message translates to:
  /// **'{shop} · Statement for {name}'**
  String statementTitle(String shop, String name);

  /// No description provided for @statementBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance owed: {amount}'**
  String statementBalance(String amount);

  /// No description provided for @statementSettled.
  ///
  /// In en, this message translates to:
  /// **'Balance: {amount} — all settled. Thank you!'**
  String statementSettled(String amount);

  /// No description provided for @statementDue.
  ///
  /// In en, this message translates to:
  /// **'Promised to pay on {date}.'**
  String statementDue(String date);

  /// No description provided for @notifTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} promised to pay today'**
  String notifTitle(String name);

  /// No description provided for @notifBody.
  ///
  /// In en, this message translates to:
  /// **'Balance: {amount}. Tap to open Borrow and send a reminder.'**
  String notifBody(String amount);

  /// No description provided for @notifDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for Borrow. Turn them on in Settings to get a reminder on the promised day.'**
  String get notifDenied;

  /// No description provided for @securitySection.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get securitySection;

  /// No description provided for @faceIdLock.
  ///
  /// In en, this message translates to:
  /// **'Lock with Face ID'**
  String get faceIdLock;

  /// No description provided for @faceIdLockHint.
  ///
  /// In en, this message translates to:
  /// **'Ask for Face ID or passcode when Borrow opens'**
  String get faceIdLockHint;

  /// No description provided for @unlockReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock your credit book'**
  String get unlockReason;

  /// No description provided for @lockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Borrow is locked'**
  String get lockedTitle;

  /// No description provided for @lockedBody.
  ///
  /// In en, this message translates to:
  /// **'Your customers\' balances are protected.'**
  String get lockedBody;

  /// No description provided for @unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlock;

  /// No description provided for @authUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Face ID or a passcode is not set up on this iPhone.'**
  String get authUnavailable;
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
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
