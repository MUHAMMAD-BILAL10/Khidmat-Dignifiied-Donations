import 'package:flutter/material.dart';

/// App strings with English and Urdu translations
class AppStrings {
  final Locale locale;

  AppStrings(this.locale);

  static AppStrings of(BuildContext context) {
    return Localizations.of<AppStrings>(context, AppStrings) ??
        AppStrings(const Locale('en'));
  }

  bool get isUrdu => locale.languageCode == 'ur';

  // Auth Screen Strings
  String get welcomeBack => isUrdu ? 'خوش آمدید' : 'Welcome Back';
  String get signInToContinue => isUrdu
      ? 'مدد جاری رکھنے کے لیے سائن ان کریں'
      : 'Sign in to continue helping others';
  String get signIn => isUrdu ? 'سائن ان' : 'Sign In';
  String get signUp => isUrdu ? 'سائن اپ' : 'Sign Up';
  String get email => isUrdu ? 'ای میل' : 'Email';
  String get password => isUrdu ? 'پاس ورڈ' : 'Password';
  String get confirmPassword =>
      isUrdu ? 'پاس ورڈ کی تصدیق' : 'Confirm Password';
  String get forgotPassword =>
      isUrdu ? 'پاس ورڈ بھول گئے؟' : 'Forgot Password?';
  String get dontHaveAccount =>
      isUrdu ? 'اکاؤنٹ نہیں ہے؟' : "Don't have an account?";
  String get alreadyHaveAccount =>
      isUrdu ? 'پہلے سے اکاؤنٹ ہے؟' : 'Already have an account?';
  String get createAccount => isUrdu ? 'اکاؤنٹ بنائیں' : 'Create Account';
  String get joinKhidmat => isUrdu ? 'خدمت میں شامل ہوں' : 'Join Khidmat';
  String get fullName => isUrdu ? 'پورا نام' : 'Full Name';
  String get cnic => isUrdu ? 'شناختی کارڈ نمبر' : 'CNIC';
  String get cnicHint => isUrdu ? '13 ہندسے درج کریں' : 'Enter 13 digits';
  String get bloodType => isUrdu ? 'خون کی قسم' : 'Blood Type';
  String get selectBloodType =>
      isUrdu ? 'خون کی قسم منتخب کریں' : 'Select Blood Type';
  String get optional => isUrdu ? '(اختیاری)' : '(Optional)';

  // Role Selection
  String get selectRole =>
      isUrdu ? 'اپنا کردار منتخب کریں' : 'Select Your Role';
  String get donor => isUrdu ? 'عطیہ دہندہ' : 'Donor';
  String get recipient => isUrdu ? 'وصول کنندہ' : 'Recipient';
  String get donorDescription => isUrdu
      ? 'میں ضرورت مندوں کی مدد کرنا چاہتا ہوں'
      : 'I want to help those in need';
  String get recipientDescription =>
      isUrdu ? 'مجھے مدد کی ضرورت ہے' : 'I need assistance';

  // Home Screen
  String get home => isUrdu ? 'ہوم' : 'Home';
  String get welcomeDonor =>
      isUrdu ? 'خوش آمدید، عطیہ دہندہ!' : 'Welcome, Donor!';
  String get welcomeRecipient => isUrdu ? 'خوش آمدید!' : 'Welcome!';
  String get yourImpact => isUrdu ? 'آپ کا اثر' : 'Your Impact';
  String get donationsGiven => isUrdu ? 'دیے گئے عطیات' : 'Donations Given';
  String get livesTouched => isUrdu ? 'متاثر زندگیاں' : 'Lives Touched';
  String get requestsHelped => isUrdu ? 'مدد کی درخواستیں' : 'Requests Helped';
  String get users => isUrdu ? 'صارفین' : 'Users';

  // Quick Actions
  String get quickActions => isUrdu ? 'فوری اقدامات' : 'Quick Actions';
  String get browseRequests => isUrdu ? 'درخواستیں دیکھیں' : 'Browse Requests';
  String get browseRequestsDesc =>
      isUrdu ? 'مدد کے لیے درخواستیں تلاش کریں' : 'Find requests to help';
  String get createRequest => isUrdu ? 'درخواست بنائیں' : 'Create Request';
  String get createRequestDesc =>
      isUrdu ? 'مدد کے لیے درخواست دیں' : 'Request for assistance';
  String get myDonations => isUrdu ? 'میرے عطیات' : 'My Donations';
  String get myDonationsDesc =>
      isUrdu ? 'اپنی عطیات کی تاریخ دیکھیں' : 'View your giving history';
  String get myRequests => isUrdu ? 'میری درخواستیں' : 'My Requests';
  String get myRequestsDesc =>
      isUrdu ? 'اپنی درخواستوں کی حیثیت دیکھیں' : 'Track your requests';
  String get messages => isUrdu ? 'پیغامات' : 'Messages';
  String get messagesDesc =>
      isUrdu ? 'اپنی گفتگو دیکھیں' : 'View your conversations';

  // Menu Items
  String get settings => isUrdu ? 'ترتیبات' : 'Settings';
  String get share => isUrdu ? 'شیئر کریں' : 'Share';
  String get help => isUrdu ? 'مدد' : 'Help';
  String get faq => isUrdu ? 'اکثر پوچھے گئے سوالات' : 'FAQ';
  String get feedback => isUrdu ? 'رائے' : 'Feedback';
  String get darkMode => isUrdu ? 'ڈارک موڈ' : 'Dark Mode';
  String get lightMode => isUrdu ? 'لائٹ موڈ' : 'Light Mode';
  String get logout => isUrdu ? 'لاگ آؤٹ' : 'Logout';
  String get language => isUrdu ? 'زبان' : 'Language';
  String get english => isUrdu ? 'انگریزی' : 'English';
  String get urdu => isUrdu ? 'اردو' : 'Urdu';

  // Request Related
  String get category => isUrdu ? 'زمرہ' : 'Category';
  String get description => isUrdu ? 'تفصیل' : 'Description';
  String get urgency => isUrdu ? 'فوری ضرورت' : 'Urgency';
  String get low => isUrdu ? 'کم' : 'Low';
  String get medium => isUrdu ? 'درمیانہ' : 'Medium';
  String get high => isUrdu ? 'زیادہ' : 'High';
  String get critical => isUrdu ? 'انتہائی ضروری' : 'Critical';
  String get submit => isUrdu ? 'جمع کرائیں' : 'Submit';
  String get cancel => isUrdu ? 'منسوخ' : 'Cancel';
  String get confirm => isUrdu ? 'تصدیق' : 'Confirm';
  String get status => isUrdu ? 'حیثیت' : 'Status';
  String get open => isUrdu ? 'کھلا' : 'Open';
  String get matched => isUrdu ? 'ملا' : 'Matched';
  String get completed => isUrdu ? 'مکمل' : 'Completed';

  // Categories
  String get food => isUrdu ? 'خوراک' : 'Food';
  String get clothing => isUrdu ? 'کپڑے' : 'Clothing';
  String get medicine => isUrdu ? 'دوائیں' : 'Medicine';
  String get education => isUrdu ? 'تعلیم' : 'Education';
  String get shelter => isUrdu ? 'رہائش' : 'Shelter';
  String get blood => isUrdu ? 'خون' : 'Blood';
  String get other => isUrdu ? 'دیگر' : 'Other';

  // Validation Messages
  String get required => isUrdu ? 'ضروری ہے' : 'Required';
  String get invalidEmail =>
      isUrdu ? 'درست ای میل درج کریں' : 'Enter a valid email';
  String get passwordTooShort => isUrdu
      ? 'پاس ورڈ کم از کم 6 حروف کا ہونا چاہیے'
      : 'Password must be at least 6 characters';
  String get passwordsDoNotMatch =>
      isUrdu ? 'پاس ورڈ مماثل نہیں ہیں' : 'Passwords do not match';
  String get invalidCnic =>
      isUrdu ? 'درست شناختی نمبر درج کریں' : 'Enter a valid CNIC';

  // Success/Error Messages
  String get success => isUrdu ? 'کامیاب' : 'Success';
  String get error => isUrdu ? 'خرابی' : 'Error';
  String get loading => isUrdu ? 'لوڈ ہو رہا ہے...' : 'Loading...';
  String get noData => isUrdu ? 'کوئی ڈیٹا نہیں' : 'No data available';
  String get noRequests => isUrdu ? 'کوئی درخواست نہیں' : 'No requests yet';
  String get noDonations => isUrdu ? 'کوئی عطیات نہیں' : 'No donations yet';

  // Chat
  String get typeMessage => isUrdu ? 'پیغام لکھیں...' : 'Type a message...';
  String get send => isUrdu ? 'بھیجیں' : 'Send';
  String get noMessages => isUrdu ? 'کوئی پیغامات نہیں' : 'No messages yet';

  // Password Reset
  String get resetPassword =>
      isUrdu ? 'پاس ورڈ دوبارہ ترتیب دیں' : 'Reset Password';
  String get enterEmailForReset => isUrdu
      ? 'اپنا ای میل درج کریں اور ہم آپ کو ری سیٹ لنک بھیجیں گے'
      : "Enter your email and we'll send you a reset link";
  String get sendResetLink => isUrdu ? 'ری سیٹ لنک بھیجیں' : 'Send Reset Link';
  String get resetLinkSent => isUrdu
      ? 'ری سیٹ لنک آپ کی ای میل پر بھیج دیا گیا!'
      : 'Reset link sent to your email!';
  String get verifyIdentity =>
      isUrdu ? 'اپنی شناخت کی تصدیق کریں' : 'Verify Your Identity';
  String get enterDetailsForReset => isUrdu
      ? 'پاس ورڈ دوبارہ ترتیب دینے کے لیے اپنا ای میل اور شناختی کارڈ نمبر درج کریں'
      : 'Enter your Email and CNIC to reset your password';
  String get detailsMismatch => isUrdu
      ? 'دی گئی تفصیلات ہمارے ریکارڈ سے مماثل نہیں ہیں'
      : 'The details provided do not match our records';

  // Misc
  String get khidmat => 'خدمت'; // Keep app name in Urdu script
  String get appTagline => isUrdu ? 'عزت کے ساتھ عطیات' : 'Dignified Donations';
  String get offerHelp => isUrdu ? 'مدد کی پیشکش' : 'Offer Help';
  String get viewDetails => isUrdu ? 'تفصیلات دیکھیں' : 'View Details';
  String get helpNow => isUrdu ? 'ابھی مدد کریں' : 'Help Now';

  // Create Request Screen
  String get stepCategory => isUrdu ? 'زمرہ منتخب کریں' : 'Select Category';
  String get stepCategoryDesc =>
      isUrdu ? 'آپ کو کس قسم کی مدد چاہیے؟' : 'What kind of help do you need?';
  String get stepDetails => isUrdu ? 'اپنی کہانی بتائیں' : 'Tell Your Story';
  String get stepDetailsDesc => isUrdu
      ? 'ڈونرز کو اپنی صورتحال سمجھائیں'
      : 'Help donors understand your situation';
  String get stepProof => isUrdu ? 'ثبوت اپ لوڈ کریں' : 'Upload Proof';
  String get stepProofDesc => isUrdu
      ? 'اختیاری: معاون دستاویزات شامل کریں'
      : 'Optional: Add supporting documents';

  String get reqTitle => isUrdu ? 'درخواست کا عنوان' : 'Request Title';
  String get reqTitleHint => isUrdu
      ? 'مثال: 5 افراد کے خاندان کے لیے راشن'
      : 'e.g., Groceries for family of 5';
  String get reqTitleError => isUrdu
      ? 'برائے مہربانی عنوان درج کریں'
      : 'Please enter a title for your request';
  String get reqTitleShortError => isUrdu
      ? 'عنوان کم از کم 10 حروف کا ہونا چاہیے'
      : 'Title must be at least 10 characters';
  String get reqDesc => isUrdu ? 'آپ کی کہانی' : 'Your Story';
  String get reqDescHint => isUrdu
      ? 'برائے مہربانی اپنی صورتحال بیان کریں...'
      : 'Please share your situation and how this help would impact your life...';
  String get reqDescError => isUrdu
      ? 'برائے مہربانی اپنی صورتحال بیان کریں'
      : 'Please describe your situation';
  String get reqDescShortError => isUrdu
      ? 'مزید تفصیلات فراہم کریں (کم از کم 50 حروف)'
      : 'Please provide more details (at least 50 characters)';

  String get bloodDetails =>
      isUrdu ? 'خون کے عطیہ کی تفصیلات' : 'Blood Donation Details';
  String get bloodTypeRequired =>
      isUrdu ? 'خون کی ضرورت *' : 'Blood Type Required *';

  String get unitsRequired => isUrdu ? 'یونٹس درکار:' : 'Units Required:';
  String get bloodUnitInfo =>
      isUrdu ? '1 یونٹ ≈ 450 ملی لیٹر خون' : '1 unit ≈ 450ml of blood';

  String get uploadProofTitle =>
      isUrdu ? 'معاون دستاویزات اپ لوڈ کریں' : 'Upload Supporting Documents';
  String get uploadProofSubtitle => isUrdu
      ? 'میڈیکل بل، یوٹیلیٹی بل، یا دیگر ثبوت\n(زیادہ سے زیادہ 3 تصاویر)'
      : 'Medical bills, utility bills, or other proof\n(Max 3 images)';
  String get imagesSelected =>
      isUrdu ? 'تصاویر منتخب کی گئیں' : 'images selected';
  String get chooseImages => isUrdu ? 'تصاویر منتخب کریں' : 'Choose Images';
  String get addMore => isUrdu ? 'مزید شامل کریں' : 'Add More';
  String get maxImagesError => isUrdu
      ? 'زیادہ سے زیادہ 3 تصاویر کی اجازت ہے'
      : 'Maximum 3 images allowed';

  String get optionalStepInfo => isUrdu
      ? 'یہ مرحلہ اختیاری ہے۔ آپ اسے چھوڑ کر اپنی درخواست جمع کروا سکتے ہیں۔'
      : 'This step is optional. You can skip it and still submit your request.';

  String get requestSubmitted =>
      isUrdu ? 'درخواست جمع کر دی گئی!' : 'Request Submitted!';
  String get submitRequest => isUrdu ? 'درخواست جمع کرائیں' : 'Submit Request';
  String get requestSubmittedDesc => isUrdu
      ? 'آپ کی درخواست پوسٹ کر دی گئی ہے۔ عطیہ دہندہ جلد ہی اس کا جائزہ لے گا۔'
      : 'Your request has been posted. A donor will review it soon.';
  String get done => isUrdu ? 'مکمل' : 'Done';
  String get continueBtn => isUrdu ? 'جاری رکھیں' : 'Continue';
  String get back => isUrdu ? 'واپس' : 'Back';
  String get goBack => isUrdu ? 'واپس جائیں' : 'Go Back';

  String get notEligible => isUrdu ? 'ابھی اہل نہیں' : 'Not Yet Eligible';
  String get eligibleIn =>
      isUrdu ? 'آپ دوبارہ درخواست دے سکتے ہیں' : 'You can request aid again in';
  String get days => isUrdu ? 'دنوں میں' : 'days';

  String get eligibilityDialogTitle =>
      isUrdu ? 'براہ کرم انتظار کریں' : 'Please Wait';
  String get eligibilityDialogDesc => isUrdu
      ? 'امداد کی منصفانہ تقسیم کو یقینی بنانے کے لیے، وصول کنندگان ہر 4 ماہ میں صرف ایک بار مدد کی درخواست کر سکتے ہیں۔'
      : 'To ensure fair distribution of aid, recipients can only request help once every 4 months.';
  String get emergencyNote => isUrdu
      ? 'ہنگامی حالات (شادی/فوتگی) کے لیے، دستی منظوری کے لیے ایڈمن سے رابطہ کریں۔'
      : 'For emergencies (wedding/funeral), contact admin for manual approval.';
  String get understand => isUrdu ? 'میں سمجھ گیا/گئی' : 'I Understand';

  String get catMoney => isUrdu ? 'رقم' : 'Money';
  String get catGroceries => isUrdu ? 'راشن' : 'Groceries';
  String get catClothes => isUrdu ? 'کپڑے' : 'Clothes';
  String get catHousehold => isUrdu ? 'گھریلو سامان' : 'Household';
  String get catBlood => isUrdu ? 'خون' : 'Blood';

  String get urgencyLevel => isUrdu ? 'ضرورت کی شدت' : 'Urgency Level';
  String get urgencyNormal => isUrdu ? 'عام' : 'Normal';
  String get urgencyUrgent => isUrdu ? 'فوری' : 'Urgent';
  String get urgencyCritical => isUrdu ? 'انتہائی اہم' : 'Critical';

  // Browse/My Requests/Donations
  // Browse/My Requests/Donations

  String get errorLoadingRequests =>
      isUrdu ? 'درخواستیں لوڈ کرنے میں خرابی' : 'Error Loading Requests';
  String get errorLoadingDonations =>
      isUrdu ? 'عطیات لوڈ کرنے میں خرابی' : 'Error Loading Donations';
  String get somethingWentWrong =>
      isUrdu ? 'کچھ غلط ہو گیا' : 'Something went wrong';
  String get tryAgain => isUrdu ? 'دوبارہ کوشش کریں' : 'Try Again';
  String get refresh => isUrdu ? 'تازہ کریں' : 'Refresh';

  String get noRequestsYet =>
      isUrdu ? 'ابھی کوئی درخواست نہیں' : 'No Requests Yet';
  String get noDonationsYet =>
      isUrdu ? 'ابھی کوئی عطیہ نہیں' : 'No Donations Yet';
  String get noOpenRequestsDesc => isUrdu
      ? 'فی الحال کوئی کھلی درخواست نہیں ہے۔\nبعد میں دوبارہ چیک کریں!'
      : 'There are no open aid requests at the moment.\nCheck back later!';
  String get noUserRequestsDesc => isUrdu
      ? 'آپ نے ابھی تک کوئی درخواست نہیں بنائی۔\nبنانے کے لیے + کا بٹن دبائیں۔'
      : 'You haven\'t created any requests yet.\nTap the + button to create one.';
  String get noDonationsDesc => isUrdu
      ? 'جب آپ کسی کی مدد کریں گے تو آپ کے\nعطیات یہاں نظر آئیں گے۔'
      : 'When you help someone, your\ndonations will appear here.';

  String get requestNum => isUrdu ? 'درخواست نمبر' : 'Request #';
  String get bloodTypeLabel => isUrdu ? 'خون کا گروپ:' : 'Blood Type:';
  String get unitsAbbr => isUrdu ? 'یونٹ' : 'unit(s)';
  String get photos => isUrdu ? 'تصاویر' : 'Photos';

  String get helpBtn => isUrdu ? 'مدد کریں' : 'Help';
  String get offerHelpTitle => isUrdu ? 'مدد کی پیشکش' : 'Offer to Help';
  String get offerHelpDesc => isUrdu
      ? 'کیا آپ واقعی اس درخواست میں مدد کرنا چاہتے ہیں؟'
      : 'Are you sure you want to help with this request?';
  String get offerHelpNote => isUrdu
      ? 'آپ کو وصول کنندہ سے گمنام طور پر جوڑ دیا جائے گا۔'
      : 'You will be connected with the recipient anonymously.';

  String get daysAgo => isUrdu ? 'دن پہلے' : 'd ago';
  String get hoursAgo => isUrdu ? 'گھنٹے پہلے' : 'h ago';
  String get minutesAgo => isUrdu ? 'منٹ پہلے' : 'm ago';
  String get justNow => isUrdu ? 'ابھی' : 'Just now';

  String get statusOpen => isUrdu ? 'کھلی' : 'Open';
  String get statusMatched => isUrdu ? 'منسلک' : 'Matched';
  String get statusCompleted => isUrdu ? 'مکمل' : 'Completed';
  String get statusExpired => isUrdu ? 'میعاد ختم' : 'Expired';

  // Zakat Calculator
  String get zakatCalculator => isUrdu ? 'زکوٰۃ کیلکولیٹر' : 'Zakat Calculator';
  String get zakatCalculatorDesc =>
      isUrdu ? 'اپنی زکوٰۃ حساب کریں' : 'Calculate your Zakat obligation';
  String get zakatCalculatorTagline => isUrdu
      ? 'اپنی زکوٰۃ درست حساب کریں'
      : 'Calculate your Zakat accurately';
  String get nisabLabel => isUrdu ? 'نصاب' : 'Nisab Threshold';
  String get ratesUpdated => isUrdu ? 'نرخ:' : 'Rates as of';

  String get zakatStepAssets => isUrdu ? 'اثاثے' : 'Assets';
  String get zakatStepLiabilities => isUrdu ? 'واجبات' : 'Liabilities';

  String get zakatAssetsTitle =>
      isUrdu ? 'آپ کے اثاثے' : 'Your Zakatable Assets';
  String get zakatAssetsSubtitle => isUrdu
      ? 'وہ تمام اثاثے درج کریں جو ایک قمری سال سے آپ کے پاس ہیں'
      : 'Enter assets held for one lunar year or more';
  String get zakatLiabilitiesTitle =>
      isUrdu ? 'آپ کے واجبات' : 'Your Liabilities';
  String get zakatLiabilitiesSubtitle => isUrdu
      ? 'وہ قرضے درج کریں جو ابھی ادا کرنے ہیں'
      : 'Enter debts currently due and payable';

  String get zakatCash =>
      isUrdu ? 'نقد اور بینک بیلنس' : 'Cash & Bank Balance';
  String get zakatCashHint => isUrdu ? 'مثال: 50000' : 'e.g. 50000';
  String get zakatGold => isUrdu ? 'سونا (گرام میں)' : 'Gold (grams)';
  String get zakatGoldHint => isUrdu ? 'مثال: 10' : 'e.g. 10';
  String get zakatSilver => isUrdu ? 'چاندی (گرام میں)' : 'Silver (grams)';
  String get zakatSilverHint => isUrdu ? 'مثال: 100' : 'e.g. 100';
  String get zakatBusiness => isUrdu ? 'کاروباری مال' : 'Business Inventory';
  String get zakatBusinessHint => isUrdu ? 'مثال: 200000' : 'e.g. 200000';
  String get zakatInvestments =>
      isUrdu ? 'سرمایہ کاری اور حصص' : 'Investments & Shares';
  String get zakatInvestmentsHint => isUrdu ? 'مثال: 100000' : 'e.g. 100000';
  String get zakatReceivables =>
      isUrdu ? 'قابل وصول رقم' : 'Money Owed to You';
  String get zakatReceivablesHint => isUrdu ? 'مثال: 10000' : 'e.g. 10000';
  String get zakatDebts => isUrdu ? 'کل قرضے' : 'Total Debts / Liabilities';
  String get zakatDebtsHint => isUrdu ? 'مثال: 20000' : 'e.g. 20000';
  String get zakatDebtsHelper => isUrdu
      ? 'صرف فوری واجب الادا قرضے شامل کریں'
      : 'Only include immediately due debts';
  String get zakatCurrentRate => isUrdu ? 'موجودہ نرخ' : 'Current rate';
  String get zakatCalculateBtn =>
      isUrdu ? 'زکوٰۃ حساب کریں' : 'Calculate Zakat';

  String get zakatObligatoryTitle =>
      isUrdu ? 'زکوٰۃ واجب ہے' : 'Zakat is Obligatory';
  String get zakatNotObligatoryTitle =>
      isUrdu ? 'زکوٰۃ واجب نہیں' : 'Zakat Not Obligatory';
  String get zakatNotObligatoryDesc => isUrdu
      ? 'آپ کی دولت نصاب سے کم ہے۔ زکوٰۃ آپ پر فرض نہیں لیکن آپ صدقہ دے سکتے ہیں۔'
      : 'Your wealth is below the Nisab threshold. Zakat is not obligatory, but Sadqa is always welcome.';
  String get zakatAmountLabel =>
      isUrdu ? 'آپ کی زکوٰۃ' : 'Your Zakat Amount';

  String get zakatBreakdown => isUrdu ? 'تفصیل' : 'Breakdown';
  String get zakatTotalAssets => isUrdu ? 'کل اثاثے' : 'Total Assets';
  String get zakatTotalDebts => isUrdu ? 'کل قرضے' : 'Total Debts';
  String get zakatNetWealth => isUrdu ? 'خالص قابلِ زکوٰۃ دولت' : 'Net Zakatable Wealth';
  String get zakatRate => isUrdu ? 'زکوٰۃ کی شرح' : 'Zakat Rate';
  String get zakatDue => isUrdu ? 'واجب الادا زکوٰۃ' : 'Zakat Due';

  String get zakatEligibleCTA => isUrdu
      ? 'ان افراد کو ابھی ڈھونڈیں جو زکوٰۃ کے مستحق ہیں'
      : 'Find Zakat-eligible recipients to fulfill your obligation';
  String get browseZakatRequests =>
      isUrdu ? 'زکوٰۃ قابل درخواستیں دیکھیں' : 'Browse Zakat-Eligible Requests';
  String get zakatRecalculate =>
      isUrdu ? 'دوبارہ حساب کریں' : 'Recalculate';
  String get zakatDisclaimer => isUrdu
      ? 'نوٹ: یہ حساب تخمینی ہے۔ نصاب کی تصدیق کے لیے معتمد عالم دین سے رجوع کریں۔ نرخ وقت کے ساتھ تبدیل ہو سکتے ہیں۔'
      : 'Note: This is an estimate. Consult a qualified Islamic scholar to verify your Zakat obligation. Precious metal rates may vary.';

  // Zakat eligibility on request creation
  String get zakatEligibilityLabel =>
      isUrdu ? 'زکوٰۃ کی اہلیت' : 'Zakat Eligibility';
  String get zakatEligibilityDesc => isUrdu
      ? 'اگر آپ زکوٰۃ وصول کرنے کے شرعی معیار پر پورا اترتے ہیں تو یہ آپشن فعال کریں'
      : 'Enable if you meet the Islamic criteria to receive Zakat (Mustahiq)';
  String get zakatEligibilityToggle =>
      isUrdu ? 'میں زکوٰۃ کا مستحق ہوں' : 'I am eligible to receive Zakat';
  String get zakatEligibilityNote => isUrdu
      ? 'آپ کی درخواست پر زکوٰۃ کا نشان لگایا جائے گا تاکہ زکوٰۃ ادا کرنے والے آپ کو آسانی سے تلاش کر سکیں'
      : 'Your request will be marked with a Zakat badge so donors fulfilling Zakat obligations can find you';

  // Filter on browse screen
  String get zakatEligibleFilter =>
      isUrdu ? 'زکوٰۃ قابل' : 'Zakat Eligible';

  // Donation type
  String get donationTypeLabel =>
      isUrdu ? 'عطیے کی قسم منتخب کریں' : 'Select Donation Type';

  // Blood Bank
  String get bloodBank => isUrdu ? 'بلڈ بینک' : 'Blood Bank';
  String get bloodBankDesc => isUrdu
      ? 'ڈونر تلاش کریں یا بلڈ بینک دیکھیں'
      : 'Find donors or browse blood banks';
  String get communityDonors => isUrdu ? 'کمیونٹی ڈونرز' : 'Community Donors';
  String get bloodBanks => isUrdu ? 'بلڈ بینکس' : 'Blood Banks';
  String get registerAsDonor =>
      isUrdu ? 'ڈونر کے طور پر رجسٹر کریں' : 'Register as Donor';
  String get availableNow => isUrdu ? 'ابھی دستیاب' : 'Available Now';
  String get bloodTypeRequiredMsg =>
      isUrdu ? 'خون کی قسم ضروری ہے' : 'Blood type is required';
  String get cityRequired => isUrdu ? 'شہر ضروری ہے' : 'City is required';
  String get donationCount => isUrdu ? 'عطیات' : 'Donations';
  String get lastDonated => isUrdu ? 'آخری عطیہ' : 'Last donated';
  String get donorDaysAgo => isUrdu ? 'دن پہلے' : 'days ago';
  String get bloodAvailability =>
      isUrdu ? 'خون کی دستیابی' : 'Blood Availability';
  String get verifiedBank => isUrdu ? 'تصدیق شدہ' : 'Verified';
  String get copyNumber => isUrdu ? 'نمبر کاپی کریں' : 'Copy Number';

  // Geo-tagged Map
  String get mapView => isUrdu ? 'نقشہ' : 'Map View';
  String get mapViewDesc =>
      isUrdu ? 'قریبی درخواستیں نقشے پر دیکھیں' : 'See nearby requests on a map';
  String get nearbyRequests => isUrdu ? 'قریبی درخواستیں' : 'Nearby Requests';
  String get addLocation => isUrdu ? 'مقام شامل کریں (اختیاری)' : 'Add Location (Optional)';
  String get locationAdded => isUrdu ? 'مقام شامل ہو گیا' : 'Location Added';
  String get locationHelp =>
      isUrdu ? 'ڈونرز کو آپ کا مقام تلاش کرنے میں مدد ملتی ہے' : 'Helps donors find you on the map';
  String get removeLocation => isUrdu ? 'مقام ہٹائیں' : 'Remove Location';
  String get shareLocation => isUrdu ? 'مقام شیئر کریں' : 'Share Location';
  String get showContact => isUrdu ? 'رابطہ دیکھیں' : 'Show Contact';
  String get becomeDonor => isUrdu ? 'ڈونر بنیں' : 'Become a Donor';
  String get saveLives => isUrdu ? 'زندگیاں بچائیں' : 'Save Lives';
  String get totalUnits => isUrdu ? 'کل یونٹس' : 'Total Units';
  String get noDonorsFound =>
      isUrdu ? 'کوئی ڈونر نہیں ملا' : 'No donors found';
  String get sharePhoneForContact => isUrdu
      ? 'براہ راست رابطے کے لیے فون نمبر شیئر کریں'
      : 'Share phone number for direct contact';
  String get medicalGuidelines =>
      isUrdu ? 'طبی ہدایات' : 'Medical Guidelines';
}

/// Localization delegate
class AppStringsDelegate extends LocalizationsDelegate<AppStrings> {
  const AppStringsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'ur'].contains(locale.languageCode);
  }

  @override
  Future<AppStrings> load(Locale locale) async {
    return AppStrings(locale);
  }

  @override
  bool shouldReload(AppStringsDelegate old) => false;
}
