// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Memosyne';

  @override
  String get tabBot => 'Bot';

  @override
  String get tabCalendar => 'Calendar';

  @override
  String get tabNotes => 'Notes';

  @override
  String get delete => 'Delete';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get ok => 'OK';

  @override
  String get skip => 'SKIP';

  @override
  String get start => 'Start';

  @override
  String get allNotes => 'All notes';

  @override
  String get untitled => 'Untitled';

  @override
  String get searchHint => 'Search';

  @override
  String get emptyNotes => 'No notes yet. Tap + to add one.';

  @override
  String get addNote => 'New note';

  @override
  String get openFolders => 'Folders';

  @override
  String get addFolder => 'Add folder';

  @override
  String get folderNameLabel => 'Folder name';

  @override
  String get renameFolder => 'Rename';

  @override
  String get folderNameRequired => 'Please enter a folder name';

  @override
  String get folderExists => 'A folder with this name already exists';

  @override
  String deleteFolderTitle(String name) {
    return 'Delete folder \"$name\"?';
  }

  @override
  String get deleteFolderMessage =>
      'The notes inside will not be deleted. They stay in All notes.';

  @override
  String selectedCount(int count) {
    return '$count selected';
  }

  @override
  String deleteNotesTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $count notes?',
      one: 'Delete this note?',
    );
    return '$_temp0';
  }

  @override
  String get deleteNotesMessage => 'This cannot be undone.';

  @override
  String get noteTitleHint => 'Title';

  @override
  String get noteBodyHint => 'Start writing...';

  @override
  String get editMode => 'Edit mode';

  @override
  String get readMode => 'Read mode';

  @override
  String get addImage => 'Add picture';

  @override
  String get imageSmall => 'Small';

  @override
  String get imageMedium => 'Medium';

  @override
  String get imageLarge => 'Large (fit width)';

  @override
  String get deleteImage => 'Delete picture';

  @override
  String get moveToFolder => 'Move to folder';

  @override
  String get noFolder => 'No folder';

  @override
  String get noFoldersYet => 'No folders yet. Create one from the folder menu.';

  @override
  String get searchNotesTypeHint => 'Type to search your notes';

  @override
  String get notesOthers => 'Others';

  @override
  String get addTask => 'Add';

  @override
  String get tabTask => 'Task';

  @override
  String get noTasksToday => 'No tasks today';

  @override
  String get editTask => 'Edit';

  @override
  String get taskDeleted => 'Task deleted';

  @override
  String get undo => 'Undo';

  @override
  String get openMonthView => 'Month calendar';

  @override
  String get taskTitleHint => 'Title';

  @override
  String get taskTitleRequired => 'Please enter a title';

  @override
  String get repeatUntilError =>
      '* Repeat until the date cannot longer precede the start date';

  @override
  String get detailLabel => 'Detail';

  @override
  String get detailHint => 'Add detail here';

  @override
  String get dateLabel => 'Date';

  @override
  String get oneDay => '1 day';

  @override
  String get recurrenceLabel => 'Recurrence';

  @override
  String get doesNotRepeat => 'Does not repeat';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get notificationLabel => 'Notification';

  @override
  String get addNotification => 'Add notification';

  @override
  String get untilTaskDone => 'Until task done';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get stopWhenDone => 'Stop when task done';

  @override
  String get timeLabel => 'Time';

  @override
  String get addTime => 'Add time';

  @override
  String get linkToNoteLabel => 'Link to note';

  @override
  String get noLinkedNote => 'No linked note';

  @override
  String get done => 'Done';

  @override
  String get discardTitle => 'Discard changes?';

  @override
  String get discardMessage => 'Your changes have not been saved.';

  @override
  String get discard => 'Discard';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String get noNotification => 'No notification';

  @override
  String get permNotificationsTitle => 'Allow notifications?';

  @override
  String get permNotificationsMessage =>
      'Memosyne needs your permission to remind you about your tasks.';

  @override
  String get permExactTitle => 'Remind at the exact time?';

  @override
  String get permExactMessage =>
      'On the next screen, allow \"Alarms & reminders\" for Memosyne. Without it, reminders can arrive a few minutes late.';

  @override
  String get permNotNow => 'Not now';

  @override
  String get permContinue => 'Continue';

  @override
  String get todayButton => 'Today';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get noTasksOnDay => 'No tasks on this day';

  @override
  String taskCountTab(int count) {
    return 'Task ($count)';
  }

  @override
  String doneCount(int count) {
    return 'Done: $count';
  }

  @override
  String get repeatTitle => 'Repeat';

  @override
  String get repeatDaily => 'Daily';

  @override
  String get repeatWeekly => 'Weekly';

  @override
  String get repeatMonthly => 'Monthly';

  @override
  String get repeatYearly => 'Yearly';

  @override
  String get repeatEveryLabel => 'Every';

  @override
  String get repeatUnitDay => 'day(s)';

  @override
  String get repeatUnitWeek => 'week(s)';

  @override
  String get repeatUnitMonth => 'month(s)';

  @override
  String get repeatUnitYear => 'year(s)';

  @override
  String repeatOnDay(int day) {
    return 'On day $day';
  }

  @override
  String get repeatOnLastDay => 'On the last day';

  @override
  String repeatOnDays(String days) {
    return 'on $days';
  }

  @override
  String repeatYearlyInfo(String date) {
    return 'Same date every year ($date)';
  }

  @override
  String get repeatEndsLabel => 'Ends';

  @override
  String get repeatEndsNever => 'Never';

  @override
  String get repeatEndsOnDate => 'On date';

  @override
  String get repeatEndsAfter => 'After';

  @override
  String get repeatTimes => 'times';

  @override
  String repeatWarnMonthly(int day) {
    return 'Months without day $day will be skipped.';
  }

  @override
  String get repeatWarnLeap => 'Years without 29 February will be skipped.';

  @override
  String get repeatNeedsOneDay =>
      'Repeating tasks must be single-day. Turn on \"1 day\" first.';

  @override
  String repeatEveryDay(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Every $n days',
      one: 'Every day',
    );
    return '$_temp0';
  }

  @override
  String repeatEveryWeek(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Every $n weeks',
      one: 'Every week',
    );
    return '$_temp0';
  }

  @override
  String repeatEveryMonth(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Every $n months',
      one: 'Every month',
    );
    return '$_temp0';
  }

  @override
  String repeatEveryYear(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Every $n years',
      one: 'Every year',
    );
    return '$_temp0';
  }

  @override
  String repeatUntil(String date) {
    return 'until $date';
  }

  @override
  String repeatCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n times',
      one: '1 time',
    );
    return '$_temp0';
  }

  @override
  String get deleteRepeatsTitle => 'Delete all repeats?';

  @override
  String get deleteRepeatsMessage =>
      'This removes every occurrence of this repeating task.';

  @override
  String get scopeThisOnly => 'This occurrence only';

  @override
  String get scopeThisAndFollowing => 'This and following occurrences';

  @override
  String get scopeAll => 'All occurrences';

  @override
  String get deleteRepeatScopeTitle => 'Delete which occurrences?';

  @override
  String get editRepeatScopeTitle => 'Apply changes to which occurrences?';

  @override
  String searchTabTasks(int count) {
    return 'Tasks ($count)';
  }

  @override
  String searchTabRepeating(int count) {
    return 'Repeating ($count)';
  }

  @override
  String get searchTypeHint => 'Type to search your tasks';

  @override
  String get noResults => 'No results';

  @override
  String searchNextDate(String date) {
    return 'Next: $date';
  }

  @override
  String searchLastDate(String date) {
    return 'Last: $date';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get remindersCheckTitle => 'Reminders check';

  @override
  String get remindersCheckSubtitle =>
      'Make sure your reminders arrive on time';

  @override
  String get statusOn => 'On';

  @override
  String get statusOff => 'Off';

  @override
  String get actionAllow => 'Allow';

  @override
  String get actionTurnOn => 'Turn on';

  @override
  String get checkNotifications => 'Notifications';

  @override
  String get checkExactAlarms => 'Exact timing (Alarms & reminders)';

  @override
  String get exactHint =>
      'Without it, reminders may arrive a few minutes late.';

  @override
  String scheduledCount(int count) {
    return 'Reminders scheduled for the next 14 days: $count';
  }

  @override
  String get testButton => 'Send a test reminder in 10 seconds';

  @override
  String get testReminderTitle => 'Test reminder';

  @override
  String get testReminderBody => 'Reminders work on this phone.';

  @override
  String get testStartedTitle => 'Test reminder scheduled';

  @override
  String get testStartedMessage =>
      'It will arrive in about 10 seconds. Now close Memosyne completely (swipe it away from the recent apps), lock the screen and wait. If nothing arrives, follow the steps below.';

  @override
  String get testInexactNote =>
      'Exact timing is off, so it may arrive a little later.';

  @override
  String get testNotAllowed =>
      'Notifications are turned off. Allow them first.';

  @override
  String get batterySectionTitle => 'Battery and background';

  @override
  String get batterySectionIntro =>
      'Some phones stop apps in the background, which can block reminders. The app cannot detect this, so please follow the steps for your phone.';

  @override
  String brandHeading(String phone) {
    return 'Your phone: $phone';
  }

  @override
  String get brandUnknown => 'Android phone';

  @override
  String get stepsNote =>
      'Menu names differ between phone models and Android versions. If you can\'t find an option, search for \"battery\" in Settings.';

  @override
  String get openBatterySettings => 'Open battery settings';

  @override
  String get openAppInfo => 'Open app info';

  @override
  String get moreHelp => 'More help for each brand: dontkillmyapp.com';

  @override
  String get brandStepsSamsung =>
      'Open Settings > Battery (or Battery and device care) > Background usage limits.\nTurn off \"Put unused apps to sleep\".\nOpen \"Never sleeping apps\" and add Memosyne.\nOpen Settings > Apps > Memosyne > Battery and choose \"Unrestricted\".';

  @override
  String get brandStepsXiaomi =>
      'Open Settings > Apps > Manage apps > Memosyne and turn on \"Autostart\".\nOn the same screen, open \"Battery saver\" (or \"Battery\") and choose \"No restrictions\".\nOpen the recent apps screen and lock Memosyne (press and hold its card, then tap the lock icon) so it is not cleared.';

  @override
  String get brandStepsOppo =>
      'Open Settings > Apps > App management > Memosyne > Battery usage and allow background activity.\nOn the same screen, turn on \"Auto-launch\" if you see it.\nOpen Settings > Battery and set Memosyne to \"Don\'t optimize\" (or unrestricted).\nLock Memosyne in the recent apps screen.';

  @override
  String get brandStepsVivo =>
      'Open Settings > Battery > Background power consumption management, choose Memosyne and allow high background power consumption.\nOpen Settings > Apps > Autostart and turn on Memosyne.\nLock Memosyne in the recent apps screen.';

  @override
  String get brandStepsHuawei =>
      'Open Settings > Battery > App launch, find Memosyne and switch it to manual.\nTurn on \"Auto-launch\", \"Secondary launch\" and \"Run in background\".\nLock Memosyne in the recent apps screen.';

  @override
  String get brandStepsGeneric =>
      'Open Settings > Apps > Memosyne > Battery and choose \"Unrestricted\" (or \"Don\'t optimize\").\nDo not use \"Force stop\" on the app.\nIf your phone has a battery saver or \"app sleeping\" feature, add Memosyne to its exceptions.';

  @override
  String get settingsExportTitle => 'Export data';

  @override
  String get settingsExportSubtitle =>
      'Save all your tasks and notes in one file, to move them to another phone';

  @override
  String get settingsImportTitle => 'Import data';

  @override
  String get settingsImportSubtitle =>
      'Add the data of a backup file to this phone (nothing is replaced)';

  @override
  String get exportWorking => 'Preparing your backup...';

  @override
  String get exportShareTitle => 'Memosyne backup';

  @override
  String get exportFailedTitle => 'Export failed';

  @override
  String get exportFailedMessage =>
      'The backup could not be created. Please try again.';

  @override
  String get importReading => 'Reading the backup...';

  @override
  String get importWorking => 'Importing...';

  @override
  String get importFailedTitle => 'Import failed';

  @override
  String get importErrInvalid => 'This file is not a Memosyne backup.';

  @override
  String get importErrNewer =>
      'This backup was made by a newer version of Memosyne. Please update the app first.';

  @override
  String get importErrFailed =>
      'The import could not be completed. Nothing was added.';

  @override
  String get importConfirmTitle => 'Import this backup?';

  @override
  String importConfirmMessage(int notes, int tasks, int folders) {
    return 'This will add $notes notes, $tasks tasks and $folders folders to this phone as new copies. Your current data stays as it is. Importing the same file again will create duplicates.';
  }

  @override
  String get importButton => 'Import';

  @override
  String get importDoneTitle => 'Import complete';

  @override
  String importDoneMessage(int notes, int tasks) {
    return 'Added $notes notes and $tasks tasks.';
  }

  @override
  String get importRemindersHint =>
      'Some imported tasks have reminder notifications. Please check that reminders work on this phone.';

  @override
  String get importOpenReminders => 'Open reminders check';

  @override
  String get onboardingWelcomeTitle => 'Welcome to Memosyne!';

  @override
  String get onboardingWelcomeDesc =>
      'We will help you manage tasks and notes in one place';

  @override
  String get onboardingTaskTitle =>
      'Track today\'s tasks and get notifications';

  @override
  String get onboardingTaskDesc =>
      'Manage your tasks with one slide and check all tasks in the calendar';

  @override
  String get onboardingNoteTitle => 'Manage notes in one tab';

  @override
  String get onboardingNoteDesc =>
      'Hold to select a note and rearrange it into a folder';

  @override
  String get onboardingEndTitle => 'Get started';

  @override
  String get onboardingEndDesc => 'Let\'s explore all features!';
}
