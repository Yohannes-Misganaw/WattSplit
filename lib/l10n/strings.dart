import 'dart:ui';

class S {
  const S(this.isAm);

  final bool isAm;

  factory S.of(Locale locale) => S(locale.languageCode == 'am');

  String _(String en, String am) => isAm ? am : en;

  String get appName => 'WattSplit';
  String get tagline => _('Fair compound electricity splitting', 'ፍትሐዊ የጋራ የኤሌክትሪክ ክፍፍል');
  String get navDashboard => _('Dashboard', 'ዳሽቦርድ');
  String get navSnapshots => _('Snapshots', 'ንባቦች');
  String get navBills => _('Bills', 'ሂሳቦች');

  String get settings => _('Settings', 'ቅንብሮች');
  String get language => _('Language', 'ቋንቋ');
  String get languageEnglish => 'English';
  String get languageAmharic => 'አማርኛ';
  String get geezNumerals => _("Ge'ez numerals (፩፪፫)", 'የግዕዝ ቁጥሮች (፩፪፫)');
  String get geezNumeralsSub => _('Show Ethiopian dates & time in Ge\'ez digits',
      'የኢትዮጵያ ቀንና ሰዓት በግዕዝ አሃዞች ይታይ');
  String get done => _('Done', 'ተጠናቋል');

  String get backupSync => _('Backup & Sync', 'ምትኬና ማመሳሰል');
  String get backupSyncSub => _(
      'Back up every record to your Google Sheet so family devices share the same history.',
      'እያንዳንዱን መዝገብ ወደ ጎግል ሺትዎ ያስቀምጡ — የቤተሰብ ስልኮች አንድ አይነት ታሪክ እንዲኖራቸው።');
  String get autoBackup => _('Auto-backup to Google Sheets', 'ወደ ጎግል ሺት በራስ-ሰር ምትኬ');
  String get webAppUrl => _('Web App URL', 'የድር መተግበሪያ URL');
  String get webAppUrlHint =>
      _('https://script.google.com/macros/…', 'https://script.google.com/macros/…');
  String get sharedSecret => _('Shared secret', 'የጋራ ሚስጥር');
  String get sharedSecretHint =>
      _('Must match the script', 'ከስክሪፕቱ ጋር መመሳሰል አለበት');
  String get syncSetupHint => _(
      'Paste the Web App URL from your deployed Apps Script and the secret you set in it.',
      'ካሰማሩት Apps Script የድር መተግበሪያ URL እና በውስጡ ያስቀመጡትን ሚስጥር ይለጥፉ።');
  String get syncNow => _('Sync now', 'አሁን አመሳስል');
  String get syncingNow => _('Syncing…', 'በማመሳሰል ላይ…');
  String get backedUpAll => _('All records backed up', 'ሁሉም መዝገቦች ተመስጥረዋል');
  String get notBackedUpYet => _('Not backed up yet', 'እስካሁን ምትኬ የለም');
  String syncFailed(String msg) =>
      isAm ? 'ማመሳሰል አልተሳካም፡ $msg' : 'Sync failed: $msg';
  String pendingChanges(int n) => isAm
      ? '$n ለውጦች ለምትኬ በመጠባበቅ ላይ'
      : '$n change${n == 1 ? '' : 's'} waiting to back up';
  String get lastSyncedLabel => _('Last backed up', 'መጨረሻ የተመሳሰለው');
  String get justNow => _('just now', 'አሁን');
  String agoMinutes(int n) => isAm ? 'ከ$n ደቂቃ በፊት' : '${n}m ago';
  String agoHours(int n) => isAm ? 'ከ$n ሰዓት በፊት' : '${n}h ago';
  String agoDays(int n) => isAm ? 'ከ$n ቀን በፊት' : '${n}d ago';

  String get readingWindowOpen => _('Reading window is OPEN', 'የንባብ ጊዜው ክፍት ነው');
  String get readingWindowClosed => _('Outside reading window', 'ከንባብ ጊዜ ውጪ');
  String get today => _('Today', 'ዛሬ');
  String get now => _('Now', 'አሁን');
  String get readingWindowOpenMsg => _(
      'The EEU reader visits between the 24th and 30th. Log both meters today so the bill can be matched accurately.',
      'የመብራት ኃይል ቆጣሪ አንባቢው ከ24 እስከ 30 ባለው ጊዜ ይጎበኛል። ሂሳቡ በትክክል እንዲመዘን ዛሬ ሁለቱንም ቆጣሪዎች ይመዝግቡ።');
  String get readingWindowClosedMsg => _(
      'Daily snapshots matter most on Ethiopian days 24–30. You can still log a reading any time.',
      'የዕለት ንባቦች በተለይ በኢትዮጵያ አቆጣጠር ከ24–30 ቀናት ወሳኝ ናቸው። በማንኛውም ጊዜ መመዝገብ ይችላሉ።');
  String get logToday => _('Log today', 'ዛሬን ይመዝግቡ');
  String get logAgain => _('Log again', 'እንደገና ይመዝግቡ');
  String loggedToday(int n) => isAm ? '$n ዛሬ ተመዝግቧል' : '$n logged today';

  String get yourShareToPay => _('Your share to pay', 'የእርስዎ ድርሻ');
  String get estimatedShareToPay => _('Estimated share to pay', 'የተገመተ ድርሻ');
  String get cycle => _('Cycle', 'ዙር');
  String ofTotalShare(String pct) => isAm ? 'ከጠቅላላው $pct' : '$pct of total';
  String usedKwh(String kwh) => isAm ? '$kwh ጥቅም ላይ ውሏል' : '$kwh used';
  String get notEnoughData => _('Not enough data', 'በቂ መረጃ የለም');
  String get notEnoughDataMsg => _(
      'Add a baseline reading and snapshots to compute the split.',
      'ክፍፍሉን ለማስላት የመነሻ ንባብና ቅጽበታዊ ንባቦችን ይጨምሩ።');

  String get noBillYet => _('No bill calculated yet', 'እስካሁን የተሰላ ሂሳብ የለም');
  String get noBillYetMsg => _(
      'Log daily snapshots during the reading window, then paste the EEU SMS when it arrives to compute your share.',
      'በንባብ ጊዜው የዕለት ንባቦችን ይመዝግቡ፣ ከዚያም የመብራት መልዕክት ሲደርስ ድርሻዎን ለማስላት ይለጥፉ።');
  String get processEeuBill => _('Process EEU bill', 'ሂሳብ አስሉ');
  String get processNewEeuBill => _('Process new EEU bill', 'አዲስ ሂሳብ አስሉ');
  String get finalizedBills => _('Finalized bills', 'የተጠናቀቁ ሂሳቦች');
  String get recentCycles => _('Recent cycles', 'የቅርብ ጊዜ ዙሮች');
  String get seeAll => _('See all', 'ሁሉንም ይመልከቱ');

  String get calculationBreakdown => _('Calculation breakdown', 'የስሌት ዝርዝር');
  String get matchedReaderVisitDay => _('Matched reader-visit day', 'የተዛመደ የቆጣሪ ንባብ ቀን');
  String get gregorianDate => _('Gregorian date', 'የግሪጎሪያን ቀን');
  String get ethiopianDate => _('Ethiopian date', 'የኢትዮጵያ ቀን');
  String get baselineDay => _('Baseline day (previous match)', 'የመነሻ ቀን (የቀድሞ ተዛማጅ)');
  String get matchedMainMeter => _('Matched main-meter', 'የተዛመደ ዋና ቆጣሪ');
  String get eeuOfficialMainMeter => _('EEU official main-meter', 'ኦፊሴላዊ ዋና ቆጣሪ');
  String get matchDifference => _('Match difference', 'የተዛማጅ ልዩነት');
  String get subMeterCurrent => _('Sub-meter (current match)', 'ንዑስ ቆጣሪ (የአሁኑ)');
  String get subMeterBaseline => _('Sub-meter (baseline)', 'ንዑስ ቆጣሪ (መነሻ)');
  String get tenantTrueUsage => _('Tenant true usage', 'የተከራይ ትክክለኛ ፍጆታ');
  String get compoundTotalConsumption => _('Compound total consumption', 'የጋራ ጠቅላላ ፍጆታ');
  String get tenantUsageShare => _('Tenant usage share', 'የተከራይ ድርሻ መቶኛ');
  String get totalEeuBill => _('Total EEU bill', 'ጠቅላላ ሂሳብ');
  String get yourShare => _('Your share', 'የእርስዎ ድርሻ');
  String get remainingLandlord => _('Remaining (landlord / others)', 'ቀሪ (አከራይ / ሌሎች)');

  String get dailySnapshots => _('Daily Snapshots', 'የዕለት ንባቦች');
  String get addSnapshot => _('Add snapshot', 'ንባብ ይጨምሩ');
  String get logReading => _('Log reading', 'ንባብ ይመዝግቡ');
  String get noSnapshotsYet => _('No snapshots yet', 'እስካሁን ንባብ የለም');
  String get noSnapshotsYetMsg => _(
      'Log both meter readings each day during the EEU reading window (Ethiopian days 24–30).',
      'በንባብ ጊዜው (የኢትዮጵያ 24–30 ቀናት) በየዕለቱ ሁለቱንም የቆጣሪ ንባቦች ይመዝግቡ።');
  String get logFirstReading => _('Log first reading', 'የመጀመሪያ ንባብ ይመዝግቡ');
  String readingsLogged(int n) =>
      isAm ? '$n ንባቦች ተመዝግበዋል' : '$n reading${n == 1 ? '' : 's'} logged';
  String get colDate => _('Date', 'ቀን');
  String get colMain => _('Main', 'ዋና');
  String get colSub => _('Sub', 'ንዑስ');
  String get colDeltaSub => _('Δ Sub', 'Δ ንዑስ');

  String get logMeterSnapshot => _('New reading', 'አዲስ ንባብ');
  String get editSnapshot => _('Edit reading', 'ንባብ ያስተካክሉ');
  String get readingIntro => _(
      'Type both meter numbers exactly as they show on the meters.',
      'ሁለቱንም የቆጣሪ ቁጥሮች በቆጣሪው ላይ እንደሚታየው በትክክል ይጻፉ።');
  String get sharedMeterTitle => _('Shared meter', 'የጋራ ቆጣሪ');
  String get sharedMeterHelp =>
      _('The big meter for the whole compound', 'የጠቅላላውን ግቢ ዋና ቆጣሪ');
  String get myMeterTitle => _('My meter', 'የእኔ ቆጣሪ');
  String get myMeterHelp => _('Your own line', 'የራስዎ መስመር');
  String get readingDateLabel => _('Reading date', 'የንባብ ቀን');
  String get change => _('Change', 'ቀይር');
  String get mainMeterLabel => _('Main meter (compound) — kWh', 'ዋና ቆጣሪ (የጋራ) — kWh');
  String get subMeterLabel => _('Sub-meter (your unit) — kWh', 'ንዑስ ቆጣሪ (የእርስዎ) — kWh');
  String get saveSnapshot => _('Save reading', 'ንባብ ያስቀምጡ');
  String get updateSnapshot => _('Update reading', 'ንባብ ያዘምኑ');
  String get inWindow => _('In window', 'በጊዜ ውስጥ');
  String get readingDateEthiopian => _('Reading date (Ethiopian)', 'የንባብ ቀን (ኢትዮጵያ)');
  String get fieldRequired => _('Required', 'ያስፈልጋል');
  String get enterANumber => _('Enter a number', 'ቁጥር ያስገቡ');
  String get mustBeNonNegative => _('Must be ≥ 0', 'ከ0 በታች መሆን የለበትም');
  String get snapshotLogged => _('Snapshot logged', 'ንባብ ተመዝግቧል');

  String get selectDate => _('Select date', 'ቀን ይምረጡ');
  String get year => _('Year', 'ዓመት');
  String get month => _('Month', 'ወር');
  String get cancel => _('Cancel', 'ይቅር');
  String get ok => _('OK', 'እሺ');

  String get bills => _('Bills', 'ሂሳቦች');
  String get noBillsYet => _('No bills yet', 'እስካሁን ሂሳብ የለም');
  String get noBillsYetMsg => _(
      'When the EEU SMS arrives, paste it here to match the reader visit and compute your fair share.',
      'የመብራት መልዕክት ሲደርስ፣ የቆጣሪ ጉብኝቱን ለማዛመድና ፍትሐዊ ድርሻዎን ለማስላት እዚህ ይለጥፉ።');
  String get untitledCycle => _('Untitled cycle', 'ርዕስ የሌለው ዙር');
  String notesToReview(int n) => isAm
      ? '$n ማስታወሻዎች — ለመመልከት ይንኩ'
      : '$n note${n == 1 ? '' : 's'} — tap to review';
  String get deleteBillTitle => _('Delete this bill?', 'ይህ ሂሳብ ይሰረዝ?');
  String get deleteBillMsg => _(
      'The finalized cycle will be removed. Future calculations will use the next most recent bill as the baseline.',
      'የተጠናቀቀው ዙር ይወገዳል። ቀጣይ ስሌቶች የሚቀጥለውን የቅርብ ሂሳብ እንደ መነሻ ይጠቀማሉ።');
  String get deleteBill => _('Delete bill', 'ሂሳብ ይሰርዙ');
  String get delete => _('Delete', 'ሰርዝ');
  String get deleteSnapshotTitle => _('Delete snapshot?', 'ንባቡ ይሰረዝ?');
  String deleteSnapshotMsg(String date) => isAm
      ? 'ከ$date ያለውን ንባብ ይወገድ? ይህ መቀልበስ አይቻልም።'
      : 'Remove the reading from $date? This cannot be undone.';

  String get processEeuBillTitle => _('Process EEU Bill', 'ሂሳብ ማስላት');
  String get step1PasteSms => _('1 · Paste the bill message', '1 · የሂሳብ መልዕክቱን ይለጥፉ');
  String get step1Sub => _(
      "Tap Read the message and we'll fill in the numbers for you.",
      'መልዕክቱን አንብብ ይንኩ፤ ቁጥሮቹን ራሳችን እንሞላለን።');
  String get pasteHint => _('Paste the full message from EEU here…', 'ሙሉ መልዕክቱን እዚህ ይለጥፉ…');
  String get parseSms => _('Read the message', 'መልዕክቱን አንብብ');
  String get sample => _('Sample', 'ናሙና');
  String get enterManually => _('Type it in myself', 'እኔው ልጻፈው');
  String get step2Confirm => _('2 · Check the numbers', '2 · ቁጥሮቹን ያረጋግጡ');
  String get step2Sub => _('Fix anything that looks wrong.', 'የተሳሳተ ካለ ያስተካክሉ።');
  String get moreOptions => _('More options', 'ተጨማሪ አማራጮች');
  String get moreOptionsSub => _(
      'Billing period and starting reading — usually filled in automatically.',
      'የሂሳብ ወርና የመነሻ ንባብ — አብዛኛውን ጊዜ በራስ-ሰር ይሞላል።');
  String get seeHow => _('See how this was worked out', 'እንዴት እንደተሰላ ይመልከቱ');
  String get periodGregorian => _('Period (Gregorian)', 'ወር (ግሪጎሪያን)');
  String get periodEthiopian => _('Period (Ethiopian)', 'ወር (ኢትዮጵያ)');
  String get eeuMainMeterReading =>
      _('Meter number on the bill (kWh)', 'በሂሳቡ ላይ ያለው ቁጥር (kWh)');
  String get totalConsumptionField =>
      _('Units used this month (kWh)', 'በዚህ ወር የተጠቀሙት (kWh)');
  String totalBillAmountField(String unit) =>
      isAm ? 'ጠቅላላ የሂሳብ መጠን ($unit)' : 'Total bill amount ($unit)';
  String get step3Baseline => _('3 · Previous baseline', '3 · የቀድሞ መነሻ');
  String get step3Sub => _(
      "Last cycle's tenant sub-meter at the matched reader visit.",
      'ባለፈው ዙር በተዛመደው ቀን የነበረው ንዑስ ቆጣሪ ንባብ።');
  String autoBaseline(String kwh, String period, String date) => isAm
      ? 'ራስ-ሰር መነሻ፡ ከ$period ($date ተዛምዶ) $kwh። ለመጠቀም ባዶ ይተዉት።'
      : 'Auto baseline: $kwh from $period (matched $date). Leave the field blank to use it.';
  String get noPreviousCycle => _(
      "No previous cycle on record. Enter last reader visit's sub-meter reading to compute usage.",
      'የቀድሞ ዙር የለም። ፍጆታን ለማስላት ያለፈውን የቆጣሪ ጉብኝት ንዑስ ቆጣሪ ንባብ ያስገቡ።');
  String get baselineFieldLabel =>
      _('Baseline sub-meter (kWh) — optional override', 'የመነሻ ንዑስ ቆጣሪ (kWh) — አማራጭ');
  String baselineHintBlank(String meter) => isAm ? 'ባዶ = $meter' : 'Blank = $meter';
  String get livePreview => _('Live preview', 'ቀጥታ ቅድመ-እይታ');
  String get saveBillToHistory => _('Save bill to history', 'ሂሳቡን ያስቀምጡ');
  String get fillInToSeeShare => _(
      'Fill in the meter reading, consumption and amount to see your calculated share.',
      'ድርሻዎን ለማየት የቆጣሪ ንባብ፣ ፍጆታና መጠን ይሙሉ።');
  String get parsedSuccess =>
      _('Parsed successfully — review the fields below.', 'በተሳካ ሁኔታ ተተንትኗል — ከታች ያሉትን ይመልከቱ።');
  String get parsedNothing =>
      _('Nothing recognised. Enter the figures manually.', 'ምንም አልተገኘም። አሃዞቹን በእጅ ያስገቡ።');
  String parsedMissing(String fields) =>
      isAm ? 'ማንበብ አልተቻለም፡ $fields። በእጅ ያስገቡ።' : "Couldn't read: $fields. Enter them manually.";
  String get enterFiguresFirst => _(
      'Enter meter reading, consumption and amount first.',
      'መጀመሪያ የቆጣሪ ንባብ፣ ፍጆታና መጠን ያስገቡ።');
  String get billSaved => _('Bill saved to history', 'ሂሳቡ ተቀምጧል');

  String get fieldMeterReading => _('Meter reading', 'የቆጣሪ ንባብ');
  String get fieldConsumption => _('Consumption', 'ፍጆታ');
  String get fieldBillAmount => _('Bill amount', 'የሂሳብ መጠን');

  String get currency => _('ETB', 'ብር');
  String get eraSuffix => isAm ? 'ዓ.ም' : 'E.C.';
}
