import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_th.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('th'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Memosyne'**
  String get appTitle;

  /// No description provided for @tabBot.
  ///
  /// In en, this message translates to:
  /// **'Bot'**
  String get tabBot;

  /// No description provided for @tabCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get tabCalendar;

  /// No description provided for @tabNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get tabNotes;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'SKIP'**
  String get skip;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @allNotes.
  ///
  /// In en, this message translates to:
  /// **'All notes'**
  String get allNotes;

  /// No description provided for @untitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled'**
  String get untitled;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchHint;

  /// No description provided for @emptyNotes.
  ///
  /// In en, this message translates to:
  /// **'No notes yet. Tap + to add one.'**
  String get emptyNotes;

  /// No description provided for @addNote.
  ///
  /// In en, this message translates to:
  /// **'New note'**
  String get addNote;

  /// No description provided for @openFolders.
  ///
  /// In en, this message translates to:
  /// **'Folders'**
  String get openFolders;

  /// No description provided for @addFolder.
  ///
  /// In en, this message translates to:
  /// **'Add folder'**
  String get addFolder;

  /// No description provided for @folderNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Folder name'**
  String get folderNameLabel;

  /// No description provided for @renameFolder.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get renameFolder;

  /// No description provided for @folderNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a folder name'**
  String get folderNameRequired;

  /// No description provided for @folderExists.
  ///
  /// In en, this message translates to:
  /// **'A folder with this name already exists'**
  String get folderExists;

  /// No description provided for @deleteFolderTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete folder \"{name}\"?'**
  String deleteFolderTitle(String name);

  /// No description provided for @deleteFolderMessage.
  ///
  /// In en, this message translates to:
  /// **'The notes inside will not be deleted. They stay in All notes.'**
  String get deleteFolderMessage;

  /// No description provided for @selectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String selectedCount(int count);

  /// No description provided for @deleteNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Delete this note?} other{Delete {count} notes?}}'**
  String deleteNotesTitle(int count);

  /// No description provided for @deleteNotesMessage.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone.'**
  String get deleteNotesMessage;

  /// No description provided for @noteTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get noteTitleHint;

  /// No description provided for @noteBodyHint.
  ///
  /// In en, this message translates to:
  /// **'Start writing...'**
  String get noteBodyHint;

  /// No description provided for @editMode.
  ///
  /// In en, this message translates to:
  /// **'Edit mode'**
  String get editMode;

  /// No description provided for @readMode.
  ///
  /// In en, this message translates to:
  /// **'Read mode'**
  String get readMode;

  /// No description provided for @addImage.
  ///
  /// In en, this message translates to:
  /// **'Add picture'**
  String get addImage;

  /// No description provided for @imageSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get imageSmall;

  /// No description provided for @imageMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get imageMedium;

  /// No description provided for @imageLarge.
  ///
  /// In en, this message translates to:
  /// **'Large (fit width)'**
  String get imageLarge;

  /// No description provided for @deleteImage.
  ///
  /// In en, this message translates to:
  /// **'Delete picture'**
  String get deleteImage;

  /// No description provided for @moveToFolder.
  ///
  /// In en, this message translates to:
  /// **'Move to folder'**
  String get moveToFolder;

  /// No description provided for @noFolder.
  ///
  /// In en, this message translates to:
  /// **'No folder'**
  String get noFolder;

  /// No description provided for @noFoldersYet.
  ///
  /// In en, this message translates to:
  /// **'No folders yet. Create one from the folder menu.'**
  String get noFoldersYet;

  /// No description provided for @searchNotesTypeHint.
  ///
  /// In en, this message translates to:
  /// **'Type to search your notes'**
  String get searchNotesTypeHint;

  /// No description provided for @notesOthers.
  ///
  /// In en, this message translates to:
  /// **'Others'**
  String get notesOthers;

  /// No description provided for @addTask.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addTask;

  /// No description provided for @tabTask.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get tabTask;

  /// No description provided for @noTasksToday.
  ///
  /// In en, this message translates to:
  /// **'No tasks today'**
  String get noTasksToday;

  /// No description provided for @editTask.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editTask;

  /// No description provided for @taskDeleted.
  ///
  /// In en, this message translates to:
  /// **'Task deleted'**
  String get taskDeleted;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @openMonthView.
  ///
  /// In en, this message translates to:
  /// **'Month calendar'**
  String get openMonthView;

  /// No description provided for @taskTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get taskTitleHint;

  /// No description provided for @taskTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a title'**
  String get taskTitleRequired;

  /// No description provided for @repeatUntilError.
  ///
  /// In en, this message translates to:
  /// **'* Repeat until the date cannot longer precede the start date'**
  String get repeatUntilError;

  /// No description provided for @detailLabel.
  ///
  /// In en, this message translates to:
  /// **'Detail'**
  String get detailLabel;

  /// No description provided for @detailHint.
  ///
  /// In en, this message translates to:
  /// **'Add detail here'**
  String get detailHint;

  /// No description provided for @dateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get dateLabel;

  /// No description provided for @oneDay.
  ///
  /// In en, this message translates to:
  /// **'1 day'**
  String get oneDay;

  /// No description provided for @recurrenceLabel.
  ///
  /// In en, this message translates to:
  /// **'Recurrence'**
  String get recurrenceLabel;

  /// No description provided for @doesNotRepeat.
  ///
  /// In en, this message translates to:
  /// **'Does not repeat'**
  String get doesNotRepeat;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @notificationLabel.
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get notificationLabel;

  /// No description provided for @addNotification.
  ///
  /// In en, this message translates to:
  /// **'Add notification'**
  String get addNotification;

  /// No description provided for @untilTaskDone.
  ///
  /// In en, this message translates to:
  /// **'Until task done'**
  String get untilTaskDone;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @stopWhenDone.
  ///
  /// In en, this message translates to:
  /// **'Stop when task done'**
  String get stopWhenDone;

  /// No description provided for @timeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get timeLabel;

  /// No description provided for @addTime.
  ///
  /// In en, this message translates to:
  /// **'Add time'**
  String get addTime;

  /// No description provided for @linkToNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Link to note'**
  String get linkToNoteLabel;

  /// No description provided for @noLinkedNote.
  ///
  /// In en, this message translates to:
  /// **'No linked note'**
  String get noLinkedNote;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @discardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get discardTitle;

  /// No description provided for @discardMessage.
  ///
  /// In en, this message translates to:
  /// **'Your changes have not been saved.'**
  String get discardMessage;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @keepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditing;

  /// No description provided for @noNotification.
  ///
  /// In en, this message translates to:
  /// **'No notification'**
  String get noNotification;

  /// No description provided for @permNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications?'**
  String get permNotificationsTitle;

  /// No description provided for @permNotificationsMessage.
  ///
  /// In en, this message translates to:
  /// **'Memosyne needs your permission to remind you about your tasks.'**
  String get permNotificationsMessage;

  /// No description provided for @permExactTitle.
  ///
  /// In en, this message translates to:
  /// **'Remind at the exact time?'**
  String get permExactTitle;

  /// No description provided for @permExactMessage.
  ///
  /// In en, this message translates to:
  /// **'On the next screen, allow \"Alarms & reminders\" for Memosyne. Without it, reminders can arrive a few minutes late.'**
  String get permExactMessage;

  /// No description provided for @permNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get permNotNow;

  /// No description provided for @permContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get permContinue;

  /// No description provided for @todayButton.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todayButton;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @noTasksOnDay.
  ///
  /// In en, this message translates to:
  /// **'No tasks on this day'**
  String get noTasksOnDay;

  /// No description provided for @taskCountTab.
  ///
  /// In en, this message translates to:
  /// **'Task ({count})'**
  String taskCountTab(int count);

  /// No description provided for @doneCount.
  ///
  /// In en, this message translates to:
  /// **'Done: {count}'**
  String doneCount(int count);

  /// No description provided for @repeatTitle.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get repeatTitle;

  /// No description provided for @repeatDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get repeatDaily;

  /// No description provided for @repeatWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get repeatWeekly;

  /// No description provided for @repeatMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get repeatMonthly;

  /// No description provided for @repeatYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get repeatYearly;

  /// No description provided for @repeatEveryLabel.
  ///
  /// In en, this message translates to:
  /// **'Every'**
  String get repeatEveryLabel;

  /// No description provided for @repeatUnitDay.
  ///
  /// In en, this message translates to:
  /// **'day(s)'**
  String get repeatUnitDay;

  /// No description provided for @repeatUnitWeek.
  ///
  /// In en, this message translates to:
  /// **'week(s)'**
  String get repeatUnitWeek;

  /// No description provided for @repeatUnitMonth.
  ///
  /// In en, this message translates to:
  /// **'month(s)'**
  String get repeatUnitMonth;

  /// No description provided for @repeatUnitYear.
  ///
  /// In en, this message translates to:
  /// **'year(s)'**
  String get repeatUnitYear;

  /// No description provided for @repeatOnDay.
  ///
  /// In en, this message translates to:
  /// **'On day {day}'**
  String repeatOnDay(int day);

  /// No description provided for @repeatOnLastDay.
  ///
  /// In en, this message translates to:
  /// **'On the last day'**
  String get repeatOnLastDay;

  /// No description provided for @repeatOnDays.
  ///
  /// In en, this message translates to:
  /// **'on {days}'**
  String repeatOnDays(String days);

  /// No description provided for @repeatYearlyInfo.
  ///
  /// In en, this message translates to:
  /// **'Same date every year ({date})'**
  String repeatYearlyInfo(String date);

  /// No description provided for @repeatEndsLabel.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get repeatEndsLabel;

  /// No description provided for @repeatEndsNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get repeatEndsNever;

  /// No description provided for @repeatEndsOnDate.
  ///
  /// In en, this message translates to:
  /// **'On date'**
  String get repeatEndsOnDate;

  /// No description provided for @repeatEndsAfter.
  ///
  /// In en, this message translates to:
  /// **'After'**
  String get repeatEndsAfter;

  /// No description provided for @repeatTimes.
  ///
  /// In en, this message translates to:
  /// **'times'**
  String get repeatTimes;

  /// No description provided for @repeatWarnMonthly.
  ///
  /// In en, this message translates to:
  /// **'Months without day {day} will be skipped.'**
  String repeatWarnMonthly(int day);

  /// No description provided for @repeatWarnLeap.
  ///
  /// In en, this message translates to:
  /// **'Years without 29 February will be skipped.'**
  String get repeatWarnLeap;

  /// No description provided for @repeatNeedsOneDay.
  ///
  /// In en, this message translates to:
  /// **'Repeating tasks must be single-day. Turn on \"1 day\" first.'**
  String get repeatNeedsOneDay;

  /// No description provided for @repeatEveryDay.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Every day} other{Every {n} days}}'**
  String repeatEveryDay(int n);

  /// No description provided for @repeatEveryWeek.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Every week} other{Every {n} weeks}}'**
  String repeatEveryWeek(int n);

  /// No description provided for @repeatEveryMonth.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Every month} other{Every {n} months}}'**
  String repeatEveryMonth(int n);

  /// No description provided for @repeatEveryYear.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Every year} other{Every {n} years}}'**
  String repeatEveryYear(int n);

  /// No description provided for @repeatUntil.
  ///
  /// In en, this message translates to:
  /// **'until {date}'**
  String repeatUntil(String date);

  /// No description provided for @repeatCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 time} other{{n} times}}'**
  String repeatCount(int n);

  /// No description provided for @deleteRepeatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete all repeats?'**
  String get deleteRepeatsTitle;

  /// No description provided for @deleteRepeatsMessage.
  ///
  /// In en, this message translates to:
  /// **'This removes every occurrence of this repeating task.'**
  String get deleteRepeatsMessage;

  /// No description provided for @scopeThisOnly.
  ///
  /// In en, this message translates to:
  /// **'This occurrence only'**
  String get scopeThisOnly;

  /// No description provided for @scopeThisAndFollowing.
  ///
  /// In en, this message translates to:
  /// **'This and following occurrences'**
  String get scopeThisAndFollowing;

  /// No description provided for @scopeAll.
  ///
  /// In en, this message translates to:
  /// **'All occurrences'**
  String get scopeAll;

  /// No description provided for @deleteRepeatScopeTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete which occurrences?'**
  String get deleteRepeatScopeTitle;

  /// No description provided for @editRepeatScopeTitle.
  ///
  /// In en, this message translates to:
  /// **'Apply changes to which occurrences?'**
  String get editRepeatScopeTitle;

  /// No description provided for @searchTabTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks ({count})'**
  String searchTabTasks(int count);

  /// No description provided for @searchTabRepeating.
  ///
  /// In en, this message translates to:
  /// **'Repeating ({count})'**
  String searchTabRepeating(int count);

  /// No description provided for @searchTypeHint.
  ///
  /// In en, this message translates to:
  /// **'Type to search your tasks'**
  String get searchTypeHint;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get noResults;

  /// No description provided for @searchNextDate.
  ///
  /// In en, this message translates to:
  /// **'Next: {date}'**
  String searchNextDate(String date);

  /// No description provided for @searchLastDate.
  ///
  /// In en, this message translates to:
  /// **'Last: {date}'**
  String searchLastDate(String date);

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @remindersCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders check'**
  String get remindersCheckTitle;

  /// No description provided for @remindersCheckSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Make sure your reminders arrive on time'**
  String get remindersCheckSubtitle;

  /// No description provided for @statusOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get statusOn;

  /// No description provided for @statusOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get statusOff;

  /// No description provided for @actionAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get actionAllow;

  /// No description provided for @actionTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get actionTurnOn;

  /// No description provided for @checkNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get checkNotifications;

  /// No description provided for @checkExactAlarms.
  ///
  /// In en, this message translates to:
  /// **'Exact timing (Alarms & reminders)'**
  String get checkExactAlarms;

  /// No description provided for @exactHint.
  ///
  /// In en, this message translates to:
  /// **'Without it, reminders may arrive a few minutes late.'**
  String get exactHint;

  /// No description provided for @scheduledCount.
  ///
  /// In en, this message translates to:
  /// **'Reminders scheduled for the next 14 days: {count}'**
  String scheduledCount(int count);

  /// No description provided for @testButton.
  ///
  /// In en, this message translates to:
  /// **'Send a test reminder in 10 seconds'**
  String get testButton;

  /// No description provided for @testReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Test reminder'**
  String get testReminderTitle;

  /// No description provided for @testReminderBody.
  ///
  /// In en, this message translates to:
  /// **'Reminders work on this phone.'**
  String get testReminderBody;

  /// No description provided for @testStartedTitle.
  ///
  /// In en, this message translates to:
  /// **'Test reminder scheduled'**
  String get testStartedTitle;

  /// No description provided for @testStartedMessage.
  ///
  /// In en, this message translates to:
  /// **'It will arrive in about 10 seconds. Now close Memosyne completely (swipe it away from the recent apps), lock the screen and wait. If nothing arrives, follow the steps below.'**
  String get testStartedMessage;

  /// No description provided for @testInexactNote.
  ///
  /// In en, this message translates to:
  /// **'Exact timing is off, so it may arrive a little later.'**
  String get testInexactNote;

  /// No description provided for @testNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Notifications are turned off. Allow them first.'**
  String get testNotAllowed;

  /// No description provided for @batterySectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Battery and background'**
  String get batterySectionTitle;

  /// No description provided for @batterySectionIntro.
  ///
  /// In en, this message translates to:
  /// **'Some phones stop apps in the background, which can block reminders. The app cannot detect this, so please follow the steps for your phone.'**
  String get batterySectionIntro;

  /// No description provided for @brandHeading.
  ///
  /// In en, this message translates to:
  /// **'Your phone: {phone}'**
  String brandHeading(String phone);

  /// No description provided for @brandUnknown.
  ///
  /// In en, this message translates to:
  /// **'Android phone'**
  String get brandUnknown;

  /// No description provided for @stepsNote.
  ///
  /// In en, this message translates to:
  /// **'Menu names differ between phone models and Android versions. If you can\'t find an option, search for \"battery\" in Settings.'**
  String get stepsNote;

  /// No description provided for @openBatterySettings.
  ///
  /// In en, this message translates to:
  /// **'Open battery settings'**
  String get openBatterySettings;

  /// No description provided for @openAppInfo.
  ///
  /// In en, this message translates to:
  /// **'Open app info'**
  String get openAppInfo;

  /// No description provided for @moreHelp.
  ///
  /// In en, this message translates to:
  /// **'More help for each brand: dontkillmyapp.com'**
  String get moreHelp;

  /// No description provided for @brandStepsSamsung.
  ///
  /// In en, this message translates to:
  /// **'Open Settings > Battery (or Battery and device care) > Background usage limits.\nTurn off \"Put unused apps to sleep\".\nOpen \"Never sleeping apps\" and add Memosyne.\nOpen Settings > Apps > Memosyne > Battery and choose \"Unrestricted\".'**
  String get brandStepsSamsung;

  /// No description provided for @brandStepsXiaomi.
  ///
  /// In en, this message translates to:
  /// **'Open Settings > Apps > Manage apps > Memosyne and turn on \"Autostart\".\nOn the same screen, open \"Battery saver\" (or \"Battery\") and choose \"No restrictions\".\nOpen the recent apps screen and lock Memosyne (press and hold its card, then tap the lock icon) so it is not cleared.'**
  String get brandStepsXiaomi;

  /// No description provided for @brandStepsOppo.
  ///
  /// In en, this message translates to:
  /// **'Open Settings > Apps > App management > Memosyne > Battery usage and allow background activity.\nOn the same screen, turn on \"Auto-launch\" if you see it.\nOpen Settings > Battery and set Memosyne to \"Don\'t optimize\" (or unrestricted).\nLock Memosyne in the recent apps screen.'**
  String get brandStepsOppo;

  /// No description provided for @brandStepsVivo.
  ///
  /// In en, this message translates to:
  /// **'Open Settings > Battery > Background power consumption management, choose Memosyne and allow high background power consumption.\nOpen Settings > Apps > Autostart and turn on Memosyne.\nLock Memosyne in the recent apps screen.'**
  String get brandStepsVivo;

  /// No description provided for @brandStepsHuawei.
  ///
  /// In en, this message translates to:
  /// **'Open Settings > Battery > App launch, find Memosyne and switch it to manual.\nTurn on \"Auto-launch\", \"Secondary launch\" and \"Run in background\".\nLock Memosyne in the recent apps screen.'**
  String get brandStepsHuawei;

  /// No description provided for @brandStepsGeneric.
  ///
  /// In en, this message translates to:
  /// **'Open Settings > Apps > Memosyne > Battery and choose \"Unrestricted\" (or \"Don\'t optimize\").\nDo not use \"Force stop\" on the app.\nIf your phone has a battery saver or \"app sleeping\" feature, add Memosyne to its exceptions.'**
  String get brandStepsGeneric;

  /// No description provided for @settingsExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export data'**
  String get settingsExportTitle;

  /// No description provided for @settingsExportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save all your tasks and notes in one file, to move them to another phone'**
  String get settingsExportSubtitle;

  /// No description provided for @settingsImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import data'**
  String get settingsImportTitle;

  /// No description provided for @settingsImportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add the data of a backup file to this phone (nothing is replaced)'**
  String get settingsImportSubtitle;

  /// No description provided for @exportWorking.
  ///
  /// In en, this message translates to:
  /// **'Preparing your backup...'**
  String get exportWorking;

  /// No description provided for @exportShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Memosyne backup'**
  String get exportShareTitle;

  /// No description provided for @exportFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Export failed'**
  String get exportFailedTitle;

  /// No description provided for @exportFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'The backup could not be created. Please try again.'**
  String get exportFailedMessage;

  /// No description provided for @importReading.
  ///
  /// In en, this message translates to:
  /// **'Reading the backup...'**
  String get importReading;

  /// No description provided for @importWorking.
  ///
  /// In en, this message translates to:
  /// **'Importing...'**
  String get importWorking;

  /// No description provided for @importFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Import failed'**
  String get importFailedTitle;

  /// No description provided for @importErrInvalid.
  ///
  /// In en, this message translates to:
  /// **'This file is not a Memosyne backup.'**
  String get importErrInvalid;

  /// No description provided for @importErrNewer.
  ///
  /// In en, this message translates to:
  /// **'This backup was made by a newer version of Memosyne. Please update the app first.'**
  String get importErrNewer;

  /// No description provided for @importErrFailed.
  ///
  /// In en, this message translates to:
  /// **'The import could not be completed. Nothing was added.'**
  String get importErrFailed;

  /// No description provided for @importConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Import this backup?'**
  String get importConfirmTitle;

  /// No description provided for @importConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This will add {notes} notes, {tasks} tasks and {folders} folders to this phone as new copies. Your current data stays as it is. Importing the same file again will create duplicates.'**
  String importConfirmMessage(int notes, int tasks, int folders);

  /// No description provided for @importButton.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importButton;

  /// No description provided for @importDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Import complete'**
  String get importDoneTitle;

  /// No description provided for @importDoneMessage.
  ///
  /// In en, this message translates to:
  /// **'Added {notes} notes and {tasks} tasks.'**
  String importDoneMessage(int notes, int tasks);

  /// No description provided for @importRemindersHint.
  ///
  /// In en, this message translates to:
  /// **'Some imported tasks have reminder notifications. Please check that reminders work on this phone.'**
  String get importRemindersHint;

  /// No description provided for @importOpenReminders.
  ///
  /// In en, this message translates to:
  /// **'Open reminders check'**
  String get importOpenReminders;

  /// No description provided for @onboardingWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Memosyne!'**
  String get onboardingWelcomeTitle;

  /// No description provided for @onboardingWelcomeDesc.
  ///
  /// In en, this message translates to:
  /// **'We will help you manage tasks and notes in one place'**
  String get onboardingWelcomeDesc;

  /// No description provided for @onboardingTaskTitle.
  ///
  /// In en, this message translates to:
  /// **'Track today\'s tasks and get notifications'**
  String get onboardingTaskTitle;

  /// No description provided for @onboardingTaskDesc.
  ///
  /// In en, this message translates to:
  /// **'Manage your tasks with one slide and check all tasks in the calendar'**
  String get onboardingTaskDesc;

  /// No description provided for @onboardingNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Manage notes in one tab'**
  String get onboardingNoteTitle;

  /// No description provided for @onboardingNoteDesc.
  ///
  /// In en, this message translates to:
  /// **'Hold to select a note and rearrange it into a folder'**
  String get onboardingNoteDesc;

  /// No description provided for @onboardingEndTitle.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingEndTitle;

  /// No description provided for @onboardingEndDesc.
  ///
  /// In en, this message translates to:
  /// **'Let\'s explore all features!'**
  String get onboardingEndDesc;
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
      <String>['en', 'th'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'th':
      return AppLocalizationsTh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
