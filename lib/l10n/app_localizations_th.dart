// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Thai (`th`).
class AppLocalizationsTh extends AppLocalizations {
  AppLocalizationsTh([String locale = 'th']) : super(locale);

  @override
  String get appTitle => 'Memosyne';

  @override
  String get tabBot => 'บอท';

  @override
  String get tabCalendar => 'ปฏิทิน';

  @override
  String get tabNotes => 'โน้ต';

  @override
  String get delete => 'ลบ';

  @override
  String get cancel => 'ยกเลิก';

  @override
  String get save => 'บันทึก';

  @override
  String get ok => 'ตกลง';

  @override
  String get skip => 'ข้าม';

  @override
  String get start => 'เริ่มกันเลย!';

  @override
  String get allNotes => 'โน้ตทั้งหมด';

  @override
  String get untitled => 'ไม่มีชื่อเรื่อง';

  @override
  String get searchHint => 'ค้นหา';

  @override
  String get emptyNotes => 'ไม่มีโน้ต กดปุ่ม + เพื่อเพิ่ม';

  @override
  String get addNote => 'สร้างโน้ตใหม่';

  @override
  String get openFolders => 'โฟลเดอร์';

  @override
  String get addFolder => 'เพิ่มโฟลเดอร์';

  @override
  String get folderNameLabel => 'ชื่อโฟลเดอร์';

  @override
  String get renameFolder => 'เปลี่ยนชื่อโฟลเดอร์';

  @override
  String get folderNameRequired => 'กรุณากรอกชื่อโฟลเดอร์';

  @override
  String get folderExists => 'มีโฟลเดอร์ชื่อนี้แล้ว';

  @override
  String deleteFolderTitle(String name) {
    return 'ลบโฟลเดอร์ \"$name\"?';
  }

  @override
  String get deleteFolderMessage =>
      'โน้ตในโฟลเดอร์จะไม่ถูกลบและยังอยู่ใน \"โน้ตทั้งหมด\"';

  @override
  String selectedCount(int count) {
    return 'เลือกแล้ว $count';
  }

  @override
  String deleteNotesTitle(int count) {
    return 'ลบโน้ต $count รายการ?';
  }

  @override
  String get deleteNotesMessage => 'การลบนี้ไม่สามารถย้อนกลับได้';

  @override
  String get noteTitleHint => 'ชื่อเรื่อง';

  @override
  String get noteBodyHint => 'เริ่มเขียนที่นี่...';

  @override
  String get editMode => 'โหมดแก้ไข';

  @override
  String get readMode => 'โหมดอ่าน';

  @override
  String get addImage => 'เพิ่มรูปภาพ';

  @override
  String get imageSmall => 'เล็ก';

  @override
  String get imageMedium => 'กลาง';

  @override
  String get imageLarge => 'ใหญ่ (เต็มความกว้าง)';

  @override
  String get deleteImage => 'ลบรูปภาพ';

  @override
  String get moveToFolder => 'ย้ายไปโฟลเดอร์';

  @override
  String get noFolder => 'ไม่มีโฟลเดอร์';

  @override
  String get noFoldersYet => 'ยังไม่มีโฟลเดอร์ สร้างได้จากเมนูโฟลเดอร์';

  @override
  String get searchNotesTypeHint => 'พิมพ์เพื่อค้นหาโน้ตของคุณ';

  @override
  String get notesOthers => 'อื่น ๆ';

  @override
  String get addTask => 'เพิ่ม';

  @override
  String get tabTask => 'งาน';

  @override
  String get noTasksToday => 'ไม่มีงานของวันนี้';

  @override
  String get editTask => 'แก้ไข';

  @override
  String get taskDeleted => 'ลบงานแล้ว';

  @override
  String get undo => 'เลิกทำ';

  @override
  String get openMonthView => 'ปฏิทินรายเดือน';

  @override
  String get taskTitleHint => 'ชื่องาน';

  @override
  String get taskTitleRequired => 'กรุณากรอกชื่องาน';

  @override
  String get repeatUntilError =>
      '* วันที่สิ้นสุดการทำซ้ำไม่สามารถมาก่อนวันที่เริ่มงานได้';

  @override
  String get detailLabel => 'รายละเอียด';

  @override
  String get detailHint => 'เพิ่มรายละเอียดที่นี่';

  @override
  String get dateLabel => 'วันที่';

  @override
  String get oneDay => '1 วัน';

  @override
  String get recurrenceLabel => 'การทำซ้ำ';

  @override
  String get doesNotRepeat => 'ไม่ทำซ้ำ';

  @override
  String get comingSoon => 'เร็วๆ นี้';

  @override
  String get notificationLabel => 'การแจ้งเตือน';

  @override
  String get addNotification => 'เพิ่มการแจ้งเตือน';

  @override
  String get untilTaskDone => 'จนกว่างานจะเสร็จ';

  @override
  String get notificationsTitle => 'การแจ้งเตือน';

  @override
  String get stopWhenDone => 'หยุดเมื่อทำงานเสร็จ';

  @override
  String get timeLabel => 'เวลา';

  @override
  String get addTime => 'เพิ่มเวลา';

  @override
  String get linkToNoteLabel => 'เชื่อมโยงโน้ต';

  @override
  String get noLinkedNote => 'ยังไม่มีโน้ต';

  @override
  String get done => 'เสร็จสิ้น';

  @override
  String get discardTitle => 'ละทิ้งการเปลี่ยนแปลง?';

  @override
  String get discardMessage => 'การเปลี่ยนแปลงยังไม่ถูกบันทึก';

  @override
  String get discard => 'ทิ้ง';

  @override
  String get keepEditing => 'แก้ไขต่อ';

  @override
  String get noNotification => 'ไม่มีการแจ้งเตือน';

  @override
  String get permNotificationsTitle => 'อนุญาตการแจ้งเตือนหรือไม่?';

  @override
  String get permNotificationsMessage =>
      'Memosyne ต้องได้รับอนุญาตเพื่อแจ้งเตือนงานของคุณ';

  @override
  String get permExactTitle => 'หากต้องการให้การแจ้งเตือนตรงเวลามากขึ้น';

  @override
  String get permExactMessage =>
      'ในหน้าถัดไป ให้อนุญาต \"การปลุกและการช่วยเตือน\" สำหรับ Memosyne หากไม่อนุญาต การแจ้งเตือนอาจมาช้า2-3นาที';

  @override
  String get permNotNow => 'ไว้ทีหลัง';

  @override
  String get permContinue => 'ต่อไป';

  @override
  String get todayButton => 'วันนี้';

  @override
  String get previousMonth => 'เดือนก่อนหน้า';

  @override
  String get nextMonth => 'เดือนถัดไป';

  @override
  String get noTasksOnDay => 'ไม่มีงานในวันนี้';

  @override
  String taskCountTab(int count) {
    return 'งาน ($count)';
  }

  @override
  String doneCount(int count) {
    return 'เสร็จแล้ว: $count';
  }

  @override
  String get repeatTitle => 'ทำซ้ำ';

  @override
  String get repeatDaily => 'รายวัน';

  @override
  String get repeatWeekly => 'รายสัปดาห์';

  @override
  String get repeatMonthly => 'รายเดือน';

  @override
  String get repeatYearly => 'รายปี';

  @override
  String get repeatEveryLabel => 'ทุก';

  @override
  String get repeatUnitDay => 'วัน';

  @override
  String get repeatUnitWeek => 'สัปดาห์';

  @override
  String get repeatUnitMonth => 'เดือน';

  @override
  String get repeatUnitYear => 'ปี';

  @override
  String repeatOnDay(int day) {
    return 'ทุกวันที่ $day';
  }

  @override
  String get repeatOnLastDay => 'ทุกวันสิ้นเดือน';

  @override
  String repeatOnDays(String days) {
    return 'ในวัน $days';
  }

  @override
  String repeatYearlyInfo(String date) {
    return 'วันที่เดิมทุกปี ($date)';
  }

  @override
  String get repeatEndsLabel => 'สิ้นสุด';

  @override
  String get repeatEndsNever => 'ไม่สิ้นสุด';

  @override
  String get repeatEndsOnDate => 'ในวันที่';

  @override
  String get repeatEndsAfter => 'หลังจาก';

  @override
  String get repeatTimes => 'ครั้ง';

  @override
  String repeatWarnMonthly(int day) {
    return 'เดือนที่ไม่มีวันที่ $day จะถูกข้าม';
  }

  @override
  String get repeatWarnLeap => 'ปีที่ไม่มีวันที่ 29 กุมภาพันธ์ จะถูกข้าม';

  @override
  String get repeatNeedsOneDay =>
      'งานที่ทำซ้ำต้องเป็นงานวันเดียว กรุณาเปิด \"1 วัน\" ก่อน';

  @override
  String repeatEveryDay(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'ทุก $n วัน',
      one: 'ทุกวัน',
    );
    return '$_temp0';
  }

  @override
  String repeatEveryWeek(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'ทุก $n สัปดาห์',
      one: 'ทุกสัปดาห์',
    );
    return '$_temp0';
  }

  @override
  String repeatEveryMonth(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'ทุก $n เดือน',
      one: 'ทุกเดือน',
    );
    return '$_temp0';
  }

  @override
  String repeatEveryYear(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'ทุก $n ปี',
      one: 'ทุกปี',
    );
    return '$_temp0';
  }

  @override
  String repeatUntil(String date) {
    return 'จนถึง $date';
  }

  @override
  String repeatCount(int n) {
    return '$n ครั้ง';
  }

  @override
  String get deleteRepeatsTitle => 'ลบทุกงานซ้ำหรือไม่?';

  @override
  String get deleteRepeatsMessage => 'การลบนี้จะลบงานที่ทำซ้ำทุกครั้งของงานนี้';

  @override
  String get scopeThisOnly => 'เฉพาะครั้งนี้';

  @override
  String get scopeThisAndFollowing => 'ครั้งนี้และครั้งถัดไป';

  @override
  String get scopeAll => 'ทุกครั้ง';

  @override
  String get deleteRepeatScopeTitle => 'ลบครั้งไหนบ้าง?';

  @override
  String get editRepeatScopeTitle => 'ใช้การเปลี่ยนแปลงนี้กับครั้งไหนบ้าง?';

  @override
  String searchTabTasks(int count) {
    return 'งาน ($count)';
  }

  @override
  String searchTabRepeating(int count) {
    return 'ทำซ้ำ ($count)';
  }

  @override
  String get searchTypeHint => 'พิมพ์เพื่อค้นหางานของคุณ';

  @override
  String get noResults => 'ไม่พบผลลัพธ์';

  @override
  String searchNextDate(String date) {
    return 'ครั้งถัดไป: $date';
  }

  @override
  String searchLastDate(String date) {
    return 'ครั้งล่าสุด: $date';
  }

  @override
  String get settingsTitle => 'ตั้งค่า';

  @override
  String get remindersCheckTitle => 'ตรวจสอบการแจ้งเตือน';

  @override
  String get remindersCheckSubtitle => 'ตรวจให้แน่ใจว่าการแจ้งเตือนมาตรงเวลา';

  @override
  String get statusOn => 'เปิดอยู่';

  @override
  String get statusOff => 'ปิดอยู่';

  @override
  String get actionAllow => 'อนุญาต';

  @override
  String get actionTurnOn => 'เปิด';

  @override
  String get checkNotifications => 'การแจ้งเตือน';

  @override
  String get checkExactAlarms => 'ตรงเวลา (การปลุกและการช่วยเตือน)';

  @override
  String get exactHint => 'หากไม่เปิด การแจ้งเตือนอาจมาช้าไป2-3นาที';

  @override
  String scheduledCount(int count) {
    return 'การแจ้งเตือนที่ตั้งไว้ใน 14 วันข้างหน้า: $count';
  }

  @override
  String get testButton => 'ส่งการแจ้งเตือนทดสอบใน 10 วินาที';

  @override
  String get testReminderTitle => 'ทดสอบการแจ้งเตือน';

  @override
  String get testReminderBody => 'การแจ้งเตือนใช้งานได้บนเครื่องนี้';

  @override
  String get testStartedTitle => 'ตั้งการแจ้งเตือนทดสอบแล้ว';

  @override
  String get testStartedMessage =>
      'จะมาถึงในอีกประมาณ 10 วินาที ตอนนี้ให้ปิด Memosyne (ปัดออกจากแอปล่าสุด) ล็อกหน้าจอ แล้วรอ หากไม่มีอะไรมา ให้ทำตามขั้นตอนด้านล่าง';

  @override
  String get testInexactNote =>
      'การตั้งแบบตรงเวลาถูกปิดอยู่ จึงอาจมาช้าเล็กน้อย';

  @override
  String get testNotAllowed => 'การแจ้งเตือนถูกปิดอยู่ กรุณาอนุญาตก่อน';

  @override
  String get batterySectionTitle => 'แบตเตอรี่และการทำงานเบื้องหลัง';

  @override
  String get batterySectionIntro =>
      'โทรศัพท์บางรุ่นหยุดแอปที่ทำงานเบื้องหลัง ซึ่งอาจทำให้การแจ้งเตือนไม่มา แอปตรวจเรื่องนี้เองไม่ได้ กรุณาทำตามขั้นตอนสำหรับโทรศัพท์ของคุณ';

  @override
  String brandHeading(String phone) {
    return 'โทรศัพท์ของคุณ: $phone';
  }

  @override
  String get brandUnknown => 'โทรศัพท์ Android';

  @override
  String get stepsNote =>
      'ชื่อเมนูแตกต่างกันตามรุ่นและเวอร์ชัน Android หากหาไม่เจอ ให้ค้นหาคำว่า \"แบตเตอรี่\" ในการตั้งค่า';

  @override
  String get openBatterySettings => 'เปิดการตั้งค่าแบตเตอรี่';

  @override
  String get openAppInfo => 'เปิดข้อมูลแอป';

  @override
  String get moreHelp => 'ข้อมูลเพิ่มเติมสำหรับแต่ละยี่ห้อ: dontkillmyapp.com';

  @override
  String get brandStepsSamsung =>
      'เปิดการตั้งค่า > แบตเตอรี่ (หรือ แบตเตอรี่และการดูแลอุปกรณ์) > ขีดจำกัดการใช้งานเบื้องหลัง\nปิด \"ให้แอปที่ไม่ได้ใช้เข้าสู่โหมดสลีป\"\nเปิด \"แอปที่ไม่เข้าสู่โหมดสลีป\" แล้วเพิ่ม Memosyne\nเปิดการตั้งค่า > แอป > Memosyne > แบตเตอรี่ แล้วเลือก \"ไม่จำกัด\"';

  @override
  String get brandStepsXiaomi =>
      'เปิดการตั้งค่า > แอป > จัดการแอป > Memosyne แล้วเปิด \"เริ่มอัตโนมัติ\"\nในหน้าเดียวกัน เปิด \"ตัวประหยัดแบตเตอรี่\" (หรือ \"แบตเตอรี่\") แล้วเลือก \"ไม่มีข้อจำกัด\"\nเปิดหน้าแอปล่าสุดแล้วล็อก Memosyne (กดการ์ดค้างไว้ แล้วแตะไอคอนกุญแจ) เพื่อไม่ให้ถูกล้าง';

  @override
  String get brandStepsOppo =>
      'เปิดการตั้งค่า > แอป > การจัดการแอป > Memosyne > การใช้แบตเตอรี่ แล้วอนุญาตให้ทำงานเบื้องหลัง\nในหน้าเดียวกัน เปิด \"เปิดอัตโนมัติ\" หากมี\nเปิดการตั้งค่า > แบตเตอรี่ แล้วตั้ง Memosyne เป็น \"ไม่ปรับให้เหมาะสม\" (หรือไม่จำกัด)\nล็อก Memosyne ในหน้าแอปล่าสุด';

  @override
  String get brandStepsVivo =>
      'เปิดการตั้งค่า > แบตเตอรี่ > การจัดการการใช้พลังงานเบื้องหลัง เลือก Memosyne แล้วอนุญาตให้ใช้พลังงานเบื้องหลังสูง\nเปิดการตั้งค่า > แอป > เริ่มอัตโนมัติ แล้วเปิด Memosyne\nล็อก Memosyne ในหน้าแอปล่าสุด';

  @override
  String get brandStepsHuawei =>
      'เปิดการตั้งค่า > แบตเตอรี่ > การเปิดแอป หา Memosyne แล้วสลับเป็นแบบกำหนดเอง\nเปิด \"เปิดอัตโนมัติ\" \"เปิดโดยแอปอื่น\" และ \"ทำงานเบื้องหลัง\"\nล็อก Memosyne ในหน้าแอปล่าสุด';

  @override
  String get brandStepsGeneric =>
      'เปิดการตั้งค่า > แอป > Memosyne > แบตเตอรี่ แล้วเลือก \"ไม่จำกัด\" (หรือ \"ไม่ปรับให้เหมาะสม\")\nอย่าใช้ \"บังคับหยุด\" กับแอป\nหากโทรศัพท์มีตัวประหยัดแบตเตอรี่หรือฟีเจอร์ให้แอปสลีป ให้เพิ่ม Memosyne ในรายการยกเว้น';

  @override
  String get settingsExportTitle => 'ส่งออกข้อมูล';

  @override
  String get settingsExportSubtitle =>
      'บันทึกงานและโน้ตทั้งหมดไว้ในไฟล์เดียว เพื่อย้ายไปโทรศัพท์เครื่องอื่น';

  @override
  String get settingsImportTitle => 'นำเข้าข้อมูล';

  @override
  String get settingsImportSubtitle =>
      'เพิ่มข้อมูลจากไฟล์สำรองลงในโทรศัพท์เครื่องนี้ (ไม่มีอะไรถูกแทนที่)';

  @override
  String get exportWorking => 'กำลังเตรียมไฟล์สำรอง...';

  @override
  String get exportShareTitle => 'ไฟล์สำรอง Memosyne';

  @override
  String get exportFailedTitle => 'ส่งออกไม่สำเร็จ';

  @override
  String get exportFailedMessage => 'สร้างไฟล์สำรองไม่ได้ กรุณาลองอีกครั้ง';

  @override
  String get importReading => 'กำลังอ่านไฟล์สำรอง...';

  @override
  String get importWorking => 'กำลังนำเข้า...';

  @override
  String get importFailedTitle => 'นำเข้าไม่สำเร็จ';

  @override
  String get importErrInvalid => 'ไฟล์นี้ไม่ใช่ไฟล์สำรองของ Memosyne';

  @override
  String get importErrNewer =>
      'ไฟล์สำรองนี้สร้างจาก Memosyne เวอร์ชันใหม่กว่า กรุณาอัปเดตแอปก่อน';

  @override
  String get importErrFailed => 'นำเข้าไม่สำเร็จ ไม่มีข้อมูลใดถูกเพิ่ม';

  @override
  String get importConfirmTitle => 'นำเข้าไฟล์สำรองนี้?';

  @override
  String importConfirmMessage(int notes, int tasks, int folders) {
    return 'จะเพิ่มโน้ต $notes รายการ งาน $tasks รายการ และโฟลเดอร์ $folders รายการ ลงในโทรศัพท์เครื่องนี้เป็นสำเนาใหม่ ข้อมูลปัจจุบันจะไม่เปลี่ยนแปลง หากนำเข้าไฟล์เดิมซ้ำ ข้อมูลจะซ้ำกัน';
  }

  @override
  String get importButton => 'นำเข้า';

  @override
  String get importDoneTitle => 'นำเข้าเสร็จแล้ว';

  @override
  String importDoneMessage(int notes, int tasks) {
    return 'เพิ่มโน้ต $notes รายการ และงาน $tasks รายการ';
  }

  @override
  String get importRemindersHint =>
      'งานที่นำเข้าบางงานมีการแจ้งเตือน กรุณาตรวจสอบว่าการแจ้งเตือนสามารถใช้งานได้บนโทรศัพท์เครื่องนี้';

  @override
  String get importOpenReminders => 'เปิดการตรวจสอบการแจ้งเตือน';

  @override
  String get onboardingWelcomeTitle => 'ยินดีต้อนรับสู่ Memosyne!';

  @override
  String get onboardingWelcomeDesc =>
      'เราจะช่วยให้คุณจัดการงานและจดบันทึกได้ง่ายยิ่งขึ้น';

  @override
  String get onboardingTaskTitle => 'ติดตามงานของวันนี้และรับการแจ้งเตือน';

  @override
  String get onboardingTaskDesc =>
      'จัดการงานของคุณง่าย ๆ ด้วยการปัดกล่องงานไปทางด้านซ้าย';

  @override
  String get onboardingNoteTitle => 'จัดระเบียบบันทึกได้ในคลิ๊กเดียว';

  @override
  String get onboardingNoteDesc => 'กดค้างเพื่อเลือกโน๊ตและจัดเข้าสู่โฟลเดอร์';

  @override
  String get onboardingEndTitle => 'มาเริ่มกันเลย';

  @override
  String get onboardingEndDesc => 'ไปสำรวจฟีเจอร์ทั้งหมดนี้ด้วยตัวคุณเอง!';
}
