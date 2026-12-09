// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Borrow';

  @override
  String get customersTitle => 'Customers';

  @override
  String get searchPlaceholder => 'Search name or phone';

  @override
  String get addCustomer => 'Add customer';

  @override
  String get totalOwed => 'Owed to you';

  @override
  String customersWithDebt(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count customers owe you',
      one: '1 customer owes you',
      zero: 'No one owes you',
    );
    return '$_temp0';
  }

  @override
  String get todayCredit => 'Credit today';

  @override
  String get todayPayments => 'Paid today';

  @override
  String get emptyTitle => 'Your credit book is empty';

  @override
  String get emptyBody =>
      'Add the first customer who buys on credit. Borrow keeps every balance on this iPhone only.';

  @override
  String get noResultsTitle => 'No matches';

  @override
  String noResultsBody(String query) {
    return 'No customer matches “$query”.';
  }

  @override
  String get errorTitle => 'Something went wrong';

  @override
  String get errorBody => 'Your data is safe. Please try again.';

  @override
  String get retry => 'Try again';

  @override
  String get loading => 'Loading…';

  @override
  String get owes => 'Owes';

  @override
  String get settled => 'Settled';

  @override
  String get inCredit => 'In credit';

  @override
  String get balance => 'Balance';

  @override
  String get remind => 'Remind';

  @override
  String get giveCredit => 'Credit';

  @override
  String get getPayment => 'Payment';

  @override
  String get gaveCreditLabel => 'Gave credit';

  @override
  String get gotPaymentLabel => 'Got payment';

  @override
  String get historyTitle => 'History';

  @override
  String get historyEmpty =>
      'No entries yet. Tap Credit when they take goods, Payment when they pay.';

  @override
  String get editCustomer => 'Edit customer';

  @override
  String get newCustomer => 'New customer';

  @override
  String get nameLabel => 'Name';

  @override
  String get namePlaceholder => 'e.g. Aylin Kaya';

  @override
  String get nameRequired => 'Enter a name.';

  @override
  String get phoneLabel => 'Phone (optional)';

  @override
  String get phonePlaceholder => '+44 7700 900123';

  @override
  String get phoneInvalid => 'Use international format, e.g. +44 7700 900123.';

  @override
  String get noteLabel => 'Note (optional)';

  @override
  String get notePlaceholder => 'Anything to remember';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get deleteCustomer => 'Delete customer';

  @override
  String deleteCustomerTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get deleteCustomerBody =>
      'This removes the customer and their whole history. It cannot be undone.';

  @override
  String get deleteEntryTitle => 'Delete this entry?';

  @override
  String get deleteEntryBody =>
      'The balance will be recalculated. It cannot be undone.';

  @override
  String get amountLabel => 'Amount';

  @override
  String get amountRequired => 'Enter an amount above zero.';

  @override
  String get dateLabel => 'Date';

  @override
  String get today => 'Today';

  @override
  String get done => 'Done';

  @override
  String get editEntry => 'Edit entry';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get shopSection => 'Your shop';

  @override
  String get shopNameLabel => 'Shop name';

  @override
  String get shopNamePlaceholder => 'Shown in reminders';

  @override
  String get currencyLabel => 'Currency';

  @override
  String get dataSection => 'Your data';

  @override
  String get exportCsv => 'Export as CSV';

  @override
  String get exportCsvHint => 'Opens in Excel or Numbers';

  @override
  String get backupJson => 'Back up';

  @override
  String get backupJsonHint => 'Save a backup file';

  @override
  String get restoreJson => 'Restore from backup';

  @override
  String get restoreJsonHint => 'Replaces all current data';

  @override
  String get restoreConfirmTitle => 'Replace all data?';

  @override
  String get restoreConfirmBody =>
      'Your current customers and entries will be replaced by the backup.';

  @override
  String get restore => 'Restore';

  @override
  String restoreDone(int count) {
    return 'Backup restored: $count customers.';
  }

  @override
  String get restoreInvalid => 'That file is not a Borrow backup.';

  @override
  String get privacyNote =>
      'Everything stays on this device. Borrow has no account, no server and no tracking.';

  @override
  String get remindVia => 'Send reminder';

  @override
  String get whatsapp => 'WhatsApp';

  @override
  String get sms => 'Messages';

  @override
  String get shareOther => 'Share…';

  @override
  String reminderText(String name, String shop, String amount) {
    return 'Hi $name, a friendly reminder: your balance at $shop is $amount. Thank you!';
  }

  @override
  String get defaultShopName => 'our shop';

  @override
  String couldNotOpen(String app) {
    return 'Could not open $app.';
  }

  @override
  String nothingToRemind(String name) {
    return '$name owes nothing right now.';
  }

  @override
  String get csvHeader => 'Date,Customer,Phone,Type,Amount,Note';

  @override
  String get csvCredit => 'Credit';

  @override
  String get csvPayment => 'Payment';

  @override
  String get ok => 'OK';

  @override
  String get back => 'Back';

  @override
  String get filterAll => 'All';

  @override
  String get filterOverdue => 'Overdue';

  @override
  String get overdue => 'Overdue';

  @override
  String dueOn(String date) {
    return 'Due $date';
  }

  @override
  String quietDays(int days) {
    return 'No payment for $days days';
  }

  @override
  String get noOverdueTitle => 'Nobody is overdue';

  @override
  String get noOverdueBody =>
      'Customers show up here when a promised date has passed or they have not paid for 30 days.';

  @override
  String get dueDateLabel => 'Promised to pay on (optional)';

  @override
  String get dueDateNone => 'Not set';

  @override
  String get clearDueDate => 'Clear date';

  @override
  String get statement => 'Statement';

  @override
  String statementTitle(String shop, String name) {
    return '$shop · Statement for $name';
  }

  @override
  String statementBalance(String amount) {
    return 'Balance owed: $amount';
  }

  @override
  String statementSettled(String amount) {
    return 'Balance: $amount — all settled. Thank you!';
  }

  @override
  String statementDue(String date) {
    return 'Promised to pay on $date.';
  }

  @override
  String notifTitle(String name) {
    return '$name promised to pay today';
  }

  @override
  String notifBody(String amount) {
    return 'Balance: $amount. Tap to open Borrow and send a reminder.';
  }

  @override
  String get notifDenied =>
      'Notifications are off for Borrow. Turn them on in Settings to get a reminder on the promised day.';

  @override
  String get securitySection => 'Security';

  @override
  String get faceIdLock => 'Lock with Face ID';

  @override
  String get faceIdLockHint => 'Ask for Face ID or passcode when Borrow opens';

  @override
  String get unlockReason => 'Unlock your credit book';

  @override
  String get lockedTitle => 'Borrow is locked';

  @override
  String get lockedBody => 'Your customers\' balances are protected.';

  @override
  String get unlock => 'Unlock';

  @override
  String get authUnavailable =>
      'Face ID or a passcode is not set up on this iPhone.';
}
