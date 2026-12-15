import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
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
    Locale('bn'),
    Locale('en'),
  ];

  /// Application brand name
  ///
  /// In en, this message translates to:
  /// **'FindBookStay'**
  String get appName;

  /// Application tagline
  ///
  /// In en, this message translates to:
  /// **'Find, Book & Stay Anywhere'**
  String get appTagline;

  /// Bottom nav explore tab label
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get navExplore;

  /// Bottom nav bookings tab label
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get navBookings;

  /// Bottom nav saved tab label
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get navSaved;

  /// Bottom nav inbox tab label
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get navInbox;

  /// Bottom nav profile tab label
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// Search label
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// Search input placeholder
  ///
  /// In en, this message translates to:
  /// **'Search destinations, properties...'**
  String get searchPlaceholder;

  /// Filter label
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filter;

  /// Cancel button label
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Save button label
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// Save changes button label
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// Saving in-progress label
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get saving;

  /// Edit button label
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// Delete button label
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// Confirm button label
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// Back button label
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// Next button label
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// Done button label
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// Retry button label
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// View all action label
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// See all action label
  ///
  /// In en, this message translates to:
  /// **'See All'**
  String get seeAll;

  /// See more action label
  ///
  /// In en, this message translates to:
  /// **'See More'**
  String get seeMore;

  /// See less action label
  ///
  /// In en, this message translates to:
  /// **'See Less'**
  String get seeLess;

  /// Loading state label
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// Sign in button label
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// Sign up button label
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// Sign out button label
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOut;

  /// Register button label
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// Create an account button label
  ///
  /// In en, this message translates to:
  /// **'Create an Account'**
  String get createAnAccount;

  /// Guest mode badge text
  ///
  /// In en, this message translates to:
  /// **'Guest Mode'**
  String get guestMode;

  /// Guest user label
  ///
  /// In en, this message translates to:
  /// **'Guest User'**
  String get guestUser;

  /// Sign in callout for guest users
  ///
  /// In en, this message translates to:
  /// **'Sign in to access your full profile, saved wishlists, and bookings.'**
  String get signInToContinue;

  /// Don't have an account question
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? '**
  String get dontHaveAccount;

  /// Already have an account question
  ///
  /// In en, this message translates to:
  /// **'Already have an account? '**
  String get alreadyHaveAccount;

  /// Got it confirmation button label
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get gotIt;

  /// Guest hero banner title
  ///
  /// In en, this message translates to:
  /// **'Join FindBookStay'**
  String get joinFindBookStay;

  /// Guest hero banner subtitle
  ///
  /// In en, this message translates to:
  /// **'Sign in or create an account to book stays, rent flats, and reserve sports turfs with zero broker fees.'**
  String get guestHeroSubtitle;

  /// Brand pill badge text
  ///
  /// In en, this message translates to:
  /// **'FIND · BOOK · STAY'**
  String get findBookStayBadge;

  /// Account settings section title
  ///
  /// In en, this message translates to:
  /// **'Account Settings'**
  String get accountSettings;

  /// Preferences section title
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get preferences;

  /// Personal information menu title
  ///
  /// In en, this message translates to:
  /// **'Personal Information'**
  String get personalInfo;

  /// Personal information menu subtitle
  ///
  /// In en, this message translates to:
  /// **'Name, phone, address, and profile details'**
  String get personalInfoSubtitle;

  /// Payment methods menu title
  ///
  /// In en, this message translates to:
  /// **'Payment Methods & Invoices'**
  String get paymentMethods;

  /// Payment methods menu subtitle
  ///
  /// In en, this message translates to:
  /// **'Cards, bKash, transaction history'**
  String get paymentMethodsSubtitle;

  /// Notifications menu title
  ///
  /// In en, this message translates to:
  /// **'Notification Preferences'**
  String get notifications;

  /// Notifications menu subtitle
  ///
  /// In en, this message translates to:
  /// **'Booking alerts, owner messages'**
  String get notificationsSubtitle;

  /// Language menu label
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageAndCurrency;

  /// Select language modal title
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectLanguage;

  /// English language name
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// Bangla language name
  ///
  /// In en, this message translates to:
  /// **'বাংলা'**
  String get bangla;

  /// Theme mode label
  ///
  /// In en, this message translates to:
  /// **'Theme Mode'**
  String get themeMode;

  /// Dark mode active state
  ///
  /// In en, this message translates to:
  /// **'Dark Mode (Active)'**
  String get activeDarkMode;

  /// Light mode active state
  ///
  /// In en, this message translates to:
  /// **'Light Mode (Active)'**
  String get activeLightMode;

  /// Light mode label
  ///
  /// In en, this message translates to:
  /// **'Light Mode'**
  String get lightMode;

  /// Dark mode label
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkMode;

  /// System default theme label
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get systemDefault;

  /// Legal and support section title
  ///
  /// In en, this message translates to:
  /// **'Legal & Support'**
  String get legalAndSupport;

  /// Terms of service label
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfService;

  /// Terms of service subtitle
  ///
  /// In en, this message translates to:
  /// **'Platform rules and direct booking terms'**
  String get termsOfServiceSubtitle;

  /// Privacy policy label
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// Privacy policy subtitle
  ///
  /// In en, this message translates to:
  /// **'How FindBookStay protects your data'**
  String get privacyPolicySubtitle;

  /// Help center label
  ///
  /// In en, this message translates to:
  /// **'Help Center & 24/7 Support'**
  String get helpCenter;

  /// Help center subtitle
  ///
  /// In en, this message translates to:
  /// **'FAQs, contact agent, safety center'**
  String get helpCenterSubtitle;

  /// Sign out confirmation dialog title
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOutConfirmTitle;

  /// Sign out confirmation dialog message
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to sign out? You can sign back in at any time.'**
  String get signOutConfirmMessage;

  /// Signed out success snackbar
  ///
  /// In en, this message translates to:
  /// **'Signed out successfully. Switched to Guest mode.'**
  String get signedOutSuccess;

  /// Footer app version text
  ///
  /// In en, this message translates to:
  /// **'FindBookStay v1.0.0 (Build 1) · 0% Broker Fees'**
  String get appVersionInfo;

  /// Profile tab title when signed in
  ///
  /// In en, this message translates to:
  /// **'Account Profile'**
  String get accountProfile;

  /// Greeting user header
  ///
  /// In en, this message translates to:
  /// **'Hi, {name}'**
  String userGreeting(String name);

  /// Explore search card title
  ///
  /// In en, this message translates to:
  /// **'Where to stay or play?'**
  String get whereToStayOrPlay;

  /// Explore search card subtitle
  ///
  /// In en, this message translates to:
  /// **'Flats · Bachelor seats · Hotels · Sports turfs'**
  String get exploreSearchSubtext;

  /// Explore category all spaces
  ///
  /// In en, this message translates to:
  /// **'All Spaces'**
  String get categoryAllSpaces;

  /// Explore category rent flats
  ///
  /// In en, this message translates to:
  /// **'Rent Flats'**
  String get categoryRentFlats;

  /// Explore category hotel stays
  ///
  /// In en, this message translates to:
  /// **'Hotel Stays'**
  String get categoryHotelStays;

  /// Explore category sports turfs
  ///
  /// In en, this message translates to:
  /// **'Sports Turfs'**
  String get categorySportsTurfs;

  /// Explore category buy property
  ///
  /// In en, this message translates to:
  /// **'Buy Property'**
  String get categoryBuyProperty;

  /// 100% direct badge
  ///
  /// In en, this message translates to:
  /// **'100% DIRECT'**
  String get badgeDirect;

  /// Zero broker fees banner title
  ///
  /// In en, this message translates to:
  /// **'Zero Broker Fees Guaranteed'**
  String get zeroBrokerFeesTitle;

  /// Zero broker fees banner subtitle
  ///
  /// In en, this message translates to:
  /// **'Rent family apartments or reserve turfs directly with owners.'**
  String get zeroBrokerFeesSubtitle;

  /// Featured listings section title
  ///
  /// In en, this message translates to:
  /// **'Featured Across Spaces'**
  String get featuredAcrossSpaces;

  /// No listings empty state title
  ///
  /// In en, this message translates to:
  /// **'No listings available yet'**
  String get noListingsAvailable;

  /// No listings empty state description
  ///
  /// In en, this message translates to:
  /// **'Check back shortly as verified property owners add new listings.'**
  String get noListingsDesc;

  /// Bookings tab title
  ///
  /// In en, this message translates to:
  /// **'My Bookings & Stays'**
  String get myBookingsAndStays;

  /// Bookings guest auth gate title
  ///
  /// In en, this message translates to:
  /// **'Manage your reservations'**
  String get manageReservations;

  /// Bookings guest auth gate subtitle
  ///
  /// In en, this message translates to:
  /// **'Sign in to view your upcoming sports turf slots, hotel reservations, and rental viewing appointments in one place.'**
  String get manageReservationsSubtitle;

  /// Bookings guest auth gate CTA button
  ///
  /// In en, this message translates to:
  /// **'Sign In to View Bookings'**
  String get signInToViewBookings;

  /// Bookings filter upcoming
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get filterUpcoming;

  /// Bookings filter completed
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get filterCompleted;

  /// Bookings filter cancelled
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get filterCancelled;

  /// Bookings empty state title
  ///
  /// In en, this message translates to:
  /// **'No reservations found'**
  String get noBookingsFound;

  /// Bookings empty state description
  ///
  /// In en, this message translates to:
  /// **'When you book turf slots, resort suites, or schedule rental viewings, your bookings will be shown here.'**
  String get noBookingsDesc;

  /// Saved tab title
  ///
  /// In en, this message translates to:
  /// **'Saved Wishlist'**
  String get savedWishlist;

  /// Saved tab guest auth gate title
  ///
  /// In en, this message translates to:
  /// **'Save your favorite spots'**
  String get saveFavoriteSpots;

  /// Saved tab guest auth gate subtitle
  ///
  /// In en, this message translates to:
  /// **'Sign in to keep track of family flats, hotel getaways, and sports turfs you love across all your devices.'**
  String get saveFavoriteSpotsSubtitle;

  /// Saved tab guest auth gate CTA button
  ///
  /// In en, this message translates to:
  /// **'Sign In to View Wishlist'**
  String get signInToViewWishlist;

  /// Wishlist sync snackbar
  ///
  /// In en, this message translates to:
  /// **'Wishlist synced with your account'**
  String get wishlistSynced;

  /// Wishlist empty state title
  ///
  /// In en, this message translates to:
  /// **'Your wishlist is empty'**
  String get wishlistEmpty;

  /// Wishlist empty state description
  ///
  /// In en, this message translates to:
  /// **'Tap the heart icon on any flat, hotel, or turf to save it to your wishlist.'**
  String get wishlistEmptyDesc;

  /// Inbox tab title
  ///
  /// In en, this message translates to:
  /// **'Inbox & Inquiries'**
  String get inboxAndInquiries;

  /// Inbox guest auth gate title
  ///
  /// In en, this message translates to:
  /// **'Chat directly with owners'**
  String get chatDirectlyOwners;

  /// Inbox guest auth gate subtitle
  ///
  /// In en, this message translates to:
  /// **'Sign in to message verified property landlords, inquire about bachelor seats, and confirm turf reservations in real-time.'**
  String get chatDirectlyOwnersSubtitle;

  /// Inbox guest auth gate CTA button
  ///
  /// In en, this message translates to:
  /// **'Sign In to Access Messages'**
  String get signInToAccessMessages;

  /// Inbox empty state title
  ///
  /// In en, this message translates to:
  /// **'No conversations yet'**
  String get noMessages;

  /// Inbox empty state description
  ///
  /// In en, this message translates to:
  /// **'When you message property owners, landlord representatives, or turf managers, your chats will appear here.'**
  String get noMessagesDesc;

  /// Edit profile title
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// Basic information section title
  ///
  /// In en, this message translates to:
  /// **'Basic Information'**
  String get basicInformation;

  /// Full name field label
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// Phone number field label
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phone;

  /// Email address field label
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get emailAddress;

  /// Verified status badge
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verified;

  /// Unverified status badge
  ///
  /// In en, this message translates to:
  /// **'Unverified'**
  String get unverified;

  /// Present address section title
  ///
  /// In en, this message translates to:
  /// **'Present Address'**
  String get presentAddress;

  /// Permanent address section title
  ///
  /// In en, this message translates to:
  /// **'Permanent Address'**
  String get permanentAddress;

  /// Same address checkbox label
  ///
  /// In en, this message translates to:
  /// **'Permanent address is same as present'**
  String get sameAsPresent;

  /// Street address field label
  ///
  /// In en, this message translates to:
  /// **'Street Address'**
  String get street;

  /// City field label
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// State field label
  ///
  /// In en, this message translates to:
  /// **'State / Division'**
  String get state;

  /// Postal code field label
  ///
  /// In en, this message translates to:
  /// **'Postal / Zip Code'**
  String get zipCode;

  /// Change profile photo title
  ///
  /// In en, this message translates to:
  /// **'Change Profile Photo'**
  String get changeProfilePhoto;

  /// Choose photo from gallery option
  ///
  /// In en, this message translates to:
  /// **'Choose from Gallery'**
  String get chooseFromGallery;

  /// Take photo with camera option
  ///
  /// In en, this message translates to:
  /// **'Take a Photo'**
  String get takePhoto;

  /// Remove selected photo option
  ///
  /// In en, this message translates to:
  /// **'Remove Selected Photo'**
  String get removePhoto;

  /// Profile updated success message
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully!'**
  String get profileUpdatedSuccess;

  /// Name validation error message
  ///
  /// In en, this message translates to:
  /// **'Please enter your full name'**
  String get pleaseEnterFullName;

  /// Sign in screen main heading
  ///
  /// In en, this message translates to:
  /// **'Sign In to Account'**
  String get signInToAccount;

  /// Sign in screen description
  ///
  /// In en, this message translates to:
  /// **'Sign in to access your verified rentals, boutique stays, turf slots, and account preferences.'**
  String get signInDescription;

  /// Email required validation message
  ///
  /// In en, this message translates to:
  /// **'Email address is required'**
  String get emailAddressRequired;

  /// Valid email required validation message
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get validEmailRequired;

  /// Password field label
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// Password required validation message
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get passwordRequired;

  /// Password min length validation message
  ///
  /// In en, this message translates to:
  /// **'Min. 6 characters required'**
  String get passwordMinLength;

  /// Forgot password link label
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// Reset password label
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get resetPassword;

  /// Verify OTP label
  ///
  /// In en, this message translates to:
  /// **'Verify OTP'**
  String get verifyOtp;

  /// Welcome back badge title
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get welcomeBack;

  /// Security label
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get security;

  /// Skip onboarding label
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// Get started button label
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// Onboarding rent slide title
  ///
  /// In en, this message translates to:
  /// **'Rent Verified Spaces'**
  String get onboardingRentTitle;

  /// Onboarding rent slide subtitle
  ///
  /// In en, this message translates to:
  /// **'Rent family apartments, furnished flats, and flexible bachelor seats directly from verified owners with zero broker fees.'**
  String get onboardingRentSubtitle;

  /// Onboarding rent slide tag
  ///
  /// In en, this message translates to:
  /// **'01 / RENT'**
  String get onboardingRentTag;

  /// Onboarding book slide title
  ///
  /// In en, this message translates to:
  /// **'Book Stays & Getaways'**
  String get onboardingBookTitle;

  /// Onboarding book slide subtitle
  ///
  /// In en, this message translates to:
  /// **'Discover and book boutique hotels, vacation resorts, and short stays with transparent pricing and instant confirmations.'**
  String get onboardingBookSubtitle;

  /// Onboarding book slide tag
  ///
  /// In en, this message translates to:
  /// **'02 / BOOK'**
  String get onboardingBookTag;

  /// Onboarding sports slide title
  ///
  /// In en, this message translates to:
  /// **'Reserve Sports Turfs'**
  String get onboardingSportsTitle;

  /// Onboarding sports slide subtitle
  ///
  /// In en, this message translates to:
  /// **'Book football pitches, cricket nets, and sports arenas by the hour with real-time slot availability.'**
  String get onboardingSportsSubtitle;

  /// Onboarding sports slide tag
  ///
  /// In en, this message translates to:
  /// **'03 / SPORTS'**
  String get onboardingSportsTag;

  /// Onboarding buy slide title
  ///
  /// In en, this message translates to:
  /// **'Buy Verified Properties'**
  String get onboardingBuyTitle;

  /// Onboarding buy slide subtitle
  ///
  /// In en, this message translates to:
  /// **'Explore premium residential apartments, luxury villas, and verified plots with direct developer & owner connections.'**
  String get onboardingBuySubtitle;

  /// Onboarding buy slide tag
  ///
  /// In en, this message translates to:
  /// **'04 / BUY'**
  String get onboardingBuyTag;

  /// Step 1 of 2 tag
  ///
  /// In en, this message translates to:
  /// **'Step 1 of 2'**
  String get step1Of2;

  /// Role selection screen title
  ///
  /// In en, this message translates to:
  /// **'Select your role'**
  String get selectYourRole;

  /// Role selection screen subtitle
  ///
  /// In en, this message translates to:
  /// **'Choose how you want to use FindBookStay. You can always switch or manage both from account settings.'**
  String get selectYourRoleSubtitle;

  /// Tenant role title
  ///
  /// In en, this message translates to:
  /// **'Tenant, Guest or Player'**
  String get roleTenantTitle;

  /// Tenant role description
  ///
  /// In en, this message translates to:
  /// **'Rent family apartments, bachelor seats, book hotel stays, or reserve sports turfs.'**
  String get roleTenantDesc;

  /// Host role title
  ///
  /// In en, this message translates to:
  /// **'Host, Landlord or Turf Owner'**
  String get roleHostTitle;

  /// Host role description
  ///
  /// In en, this message translates to:
  /// **'List residential properties, rent shared seats, or manage sports turf reservations.'**
  String get roleHostDesc;

  /// Continue to sign up button
  ///
  /// In en, this message translates to:
  /// **'Continue to Sign Up'**
  String get continueToSignUp;

  /// Create account screen title
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// Registration step 1 title
  ///
  /// In en, this message translates to:
  /// **'Personal Details'**
  String get step1Title;

  /// Registration step 1 subtitle
  ///
  /// In en, this message translates to:
  /// **'Enter your name, contact information, and upload an optional profile photo.'**
  String get step1Subtitle;

  /// Registration step 2 title
  ///
  /// In en, this message translates to:
  /// **'Addresses & Referral'**
  String get step2Title;

  /// Registration step 2 subtitle
  ///
  /// In en, this message translates to:
  /// **'Provide your present address and permanent residence details for verified booking records.'**
  String get step2Subtitle;

  /// Registration step 3 title
  ///
  /// In en, this message translates to:
  /// **'Account Security'**
  String get step3Title;

  /// Registration step 3 subtitle
  ///
  /// In en, this message translates to:
  /// **'Create a strong password and accept our terms to safeguard your account.'**
  String get step3Subtitle;

  /// Step progress indicator
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String stepCountOf(int current, int total);

  /// Next step button
  ///
  /// In en, this message translates to:
  /// **'Next Step'**
  String get nextStep;

  /// Previous step button
  ///
  /// In en, this message translates to:
  /// **'Previous Step'**
  String get previousStep;

  /// Complete registration button
  ///
  /// In en, this message translates to:
  /// **'Complete Registration'**
  String get completeRegistration;

  /// Take photo with camera
  ///
  /// In en, this message translates to:
  /// **'Take Photo with Camera'**
  String get takePhotoWithCamera;

  /// Profile photo modal title
  ///
  /// In en, this message translates to:
  /// **'Profile Photo'**
  String get profilePhoto;

  /// Full name required message
  ///
  /// In en, this message translates to:
  /// **'Full name is required'**
  String get fullNameRequired;

  /// Confirm password label
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// Confirm password required message
  ///
  /// In en, this message translates to:
  /// **'Confirm password is required'**
  String get confirmPasswordRequired;

  /// Passwords do not match error
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// Passwords match success
  ///
  /// In en, this message translates to:
  /// **'Passwords match'**
  String get passwordsMatch;

  /// Referral code field
  ///
  /// In en, this message translates to:
  /// **'Referral Code (Optional)'**
  String get referralCodeOptional;

  /// Terms agreement checkbox text
  ///
  /// In en, this message translates to:
  /// **'I agree to the Terms of Service and Privacy Policy'**
  String get termsAgreementText;

  /// Please accept terms validation message
  ///
  /// In en, this message translates to:
  /// **'Please accept Terms of Service & Privacy Policy to continue'**
  String get pleaseAcceptTerms;

  /// Account recovery badge
  ///
  /// In en, this message translates to:
  /// **'Account Recovery'**
  String get accountRecovery;

  /// Forgot password screen heading
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get forgotYourPassword;

  /// Forgot password screen subtitle
  ///
  /// In en, this message translates to:
  /// **'Enter your registered email address and we will send you a 6-digit code to reset your password.'**
  String get forgotPasswordSubtitle;

  /// Send reset code button label
  ///
  /// In en, this message translates to:
  /// **'Send Reset Code'**
  String get sendResetCode;

  /// Remember password question
  ///
  /// In en, this message translates to:
  /// **'Remember your password? '**
  String get rememberPasswordQuestion;

  /// Verification badge
  ///
  /// In en, this message translates to:
  /// **'Verification'**
  String get verification;

  /// Verify email heading
  ///
  /// In en, this message translates to:
  /// **'Verify your email'**
  String get verifyYourEmail;

  /// OTP screen subtitle
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit verification code sent to {email}'**
  String otpSubtitle(String email);

  /// Verify code button
  ///
  /// In en, this message translates to:
  /// **'Verify Code'**
  String get verifyCode;

  /// Resend code timer
  ///
  /// In en, this message translates to:
  /// **'Resend Code in {seconds}s'**
  String resendCodeIn(int seconds);

  /// Resend code button
  ///
  /// In en, this message translates to:
  /// **'Resend Code'**
  String get resendCode;

  /// Didn't receive code prompt
  ///
  /// In en, this message translates to:
  /// **'Didn\'t receive code? '**
  String get didntReceiveCode;

  /// Clear code button
  ///
  /// In en, this message translates to:
  /// **'Clear Code'**
  String get clearCode;

  /// OTP required validation message
  ///
  /// In en, this message translates to:
  /// **'Please enter the 6-digit OTP code'**
  String get otpRequired;

  /// New credentials badge
  ///
  /// In en, this message translates to:
  /// **'New Credentials'**
  String get newCredentials;

  /// Reset password screen heading
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get resetYourPassword;

  /// Reset password screen subtitle
  ///
  /// In en, this message translates to:
  /// **'Create a strong new password with at least 8 characters and 1 number.'**
  String get resetPasswordSubtitle;

  /// New password label
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPassword;

  /// Password must contain number validation
  ///
  /// In en, this message translates to:
  /// **'Must contain at least 1 number'**
  String get passwordMustContainNumber;

  /// Password min 8 characters validation
  ///
  /// In en, this message translates to:
  /// **'Min. 8 characters required'**
  String get passwordMin8Characters;

  /// Reset password button
  ///
  /// In en, this message translates to:
  /// **'Reset Password & Sign In'**
  String get resetPasswordAndSignIn;

  /// Password reset success title
  ///
  /// In en, this message translates to:
  /// **'Password Reset Successful'**
  String get passwordResetSuccessTitle;

  /// Password reset success description
  ///
  /// In en, this message translates to:
  /// **'Your password has been updated. You can now sign in with your new credentials.'**
  String get passwordResetSuccessDesc;

  /// Go to sign in button
  ///
  /// In en, this message translates to:
  /// **'Go to Sign In'**
  String get goToSignIn;

  /// Account security menu title
  ///
  /// In en, this message translates to:
  /// **'Account Security & Devices'**
  String get accountSecurity;

  /// Account security menu subtitle
  ///
  /// In en, this message translates to:
  /// **'Manage active sessions and signed-in devices'**
  String get accountSecuritySubtitle;

  /// Active devices screen title
  ///
  /// In en, this message translates to:
  /// **'Active Devices'**
  String get activeDevicesTitle;

  /// Active devices screen header description
  ///
  /// In en, this message translates to:
  /// **'Devices currently signed in to your FindBookStay account. Revoke any session you don\'t recognize.'**
  String get activeDevicesHeaderDesc;

  /// Current device badge label
  ///
  /// In en, this message translates to:
  /// **'This Device'**
  String get thisDevice;

  /// Trusted device badge
  ///
  /// In en, this message translates to:
  /// **'Trusted'**
  String get trustedDevice;

  /// Last active timestamp label
  ///
  /// In en, this message translates to:
  /// **'Last active: {time}'**
  String lastActiveAt(String time);

  /// Revoke single session button
  ///
  /// In en, this message translates to:
  /// **'Revoke'**
  String get revokeSession;

  /// Confirm revoke session dialog title
  ///
  /// In en, this message translates to:
  /// **'Revoke Device Session?'**
  String get revokeSessionConfirmTitle;

  /// Confirm revoke other session dialog message
  ///
  /// In en, this message translates to:
  /// **'This device will be immediately signed out and will need to sign in again.'**
  String get revokeSessionConfirmMessage;

  /// Confirm revoke current device dialog message
  ///
  /// In en, this message translates to:
  /// **'This is your current device. Revoking it will immediately sign you out.'**
  String get revokeCurrentDeviceConfirmMessage;

  /// Terminate all sessions button
  ///
  /// In en, this message translates to:
  /// **'Sign Out All Devices'**
  String get terminateAllSessions;

  /// Confirm terminate all sessions dialog title
  ///
  /// In en, this message translates to:
  /// **'Sign Out All Devices?'**
  String get terminateAllConfirmTitle;

  /// Confirm terminate all sessions dialog message
  ///
  /// In en, this message translates to:
  /// **'All active sessions across every device (including this one) will be terminated immediately.'**
  String get terminateAllConfirmMessage;

  /// Single session revoked snackbar
  ///
  /// In en, this message translates to:
  /// **'Device session revoked successfully.'**
  String get sessionRevokedSuccess;

  /// Empty sessions title
  ///
  /// In en, this message translates to:
  /// **'No active sessions found'**
  String get noActiveSessions;

  /// Active sessions count pill
  ///
  /// In en, this message translates to:
  /// **'{count} Active Session(s)'**
  String activeSessionsCount(int count);

  /// Center radial menu Rent option
  ///
  /// In en, this message translates to:
  /// **'Rent'**
  String get radialRent;

  /// Center radial menu Stays option
  ///
  /// In en, this message translates to:
  /// **'Stays'**
  String get radialStays;

  /// Center radial menu Turfs option
  ///
  /// In en, this message translates to:
  /// **'Turfs'**
  String get radialTurfs;

  /// Center radial menu Buy option
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get radialBuy;

  /// Create home listing screen title
  ///
  /// In en, this message translates to:
  /// **'List a Home / Rental'**
  String get createHomeTitle;

  /// Create stay listing screen title
  ///
  /// In en, this message translates to:
  /// **'List a Stay / Hotel'**
  String get createStayTitle;

  /// Create turf listing screen title
  ///
  /// In en, this message translates to:
  /// **'List a Sports Turf'**
  String get createTurfTitle;

  /// Create property listing screen title
  ///
  /// In en, this message translates to:
  /// **'List a Property'**
  String get createPropertyTitle;

  /// Prompt shown when guest tries to create listing
  ///
  /// In en, this message translates to:
  /// **'Please sign in to publish a listing.'**
  String get signInToCreateListing;

  /// Success message after creating a listing
  ///
  /// In en, this message translates to:
  /// **'Listing submitted successfully for review!'**
  String get listingSubmittedSuccess;

  /// Submit listing button
  ///
  /// In en, this message translates to:
  /// **'Publish Listing'**
  String get submitListing;

  /// No description provided for @photosAndMediaSection.
  ///
  /// In en, this message translates to:
  /// **'Photos & Media'**
  String get photosAndMediaSection;

  /// No description provided for @coverPhotoLabel.
  ///
  /// In en, this message translates to:
  /// **'Cover Photo'**
  String get coverPhotoLabel;

  /// No description provided for @tapToUploadCover.
  ///
  /// In en, this message translates to:
  /// **'Tap to upload cover image'**
  String get tapToUploadCover;

  /// No description provided for @optimizedOnUpload.
  ///
  /// In en, this message translates to:
  /// **'Optimized automatically on upload'**
  String get optimizedOnUpload;

  /// No description provided for @galleryPhotosCount.
  ///
  /// In en, this message translates to:
  /// **'Gallery Photos ({count}/15)'**
  String galleryPhotosCount(int count);

  /// No description provided for @addPhotosBtn.
  ///
  /// In en, this message translates to:
  /// **'Add Photos'**
  String get addPhotosBtn;

  /// No description provided for @takeAPhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a Photo'**
  String get takeAPhoto;

  /// No description provided for @addCustomItemHint.
  ///
  /// In en, this message translates to:
  /// **'Add custom item...'**
  String get addCustomItemHint;

  /// No description provided for @addBtn.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addBtn;

  /// No description provided for @locationSection.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get locationSection;

  /// No description provided for @streetAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Street Address'**
  String get streetAddressLabel;

  /// No description provided for @streetAddressHint.
  ///
  /// In en, this message translates to:
  /// **'House 12, Road 4, Block B'**
  String get streetAddressHint;

  /// No description provided for @areaNeighborhoodLabel.
  ///
  /// In en, this message translates to:
  /// **'Area / Neighborhood'**
  String get areaNeighborhoodLabel;

  /// No description provided for @areaHint.
  ///
  /// In en, this message translates to:
  /// **'Banani'**
  String get areaHint;

  /// No description provided for @cityLabel.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get cityLabel;

  /// No description provided for @cityHint.
  ///
  /// In en, this message translates to:
  /// **'Dhaka'**
  String get cityHint;

  /// No description provided for @districtLabel.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get districtLabel;

  /// No description provided for @stateDivisionLabel.
  ///
  /// In en, this message translates to:
  /// **'State / Division'**
  String get stateDivisionLabel;

  /// No description provided for @zipCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Zip Code'**
  String get zipCodeLabel;

  /// No description provided for @divisionLabel.
  ///
  /// In en, this message translates to:
  /// **'Division'**
  String get divisionLabel;

  /// No description provided for @divisionHint.
  ///
  /// In en, this message translates to:
  /// **'Dhaka Division'**
  String get divisionHint;

  /// No description provided for @contactMediaLinksSection.
  ///
  /// In en, this message translates to:
  /// **'Contact & Media Links'**
  String get contactMediaLinksSection;

  /// No description provided for @contactPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Contact Phone'**
  String get contactPhoneLabel;

  /// No description provided for @whatsappOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp Number (Optional)'**
  String get whatsappOptionalLabel;

  /// No description provided for @contactEmailOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Contact Email (Optional)'**
  String get contactEmailOptionalLabel;

  /// No description provided for @videoUrlOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Video URL (Optional)'**
  String get videoUrlOptionalLabel;

  /// No description provided for @virtualTourOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Virtual Tour URL (Optional)'**
  String get virtualTourOptionalLabel;

  /// No description provided for @fieldIsRequired.
  ///
  /// In en, this message translates to:
  /// **'{field} is required.'**
  String fieldIsRequired(String field);

  /// No description provided for @fieldMinLength.
  ///
  /// In en, this message translates to:
  /// **'{field} must be at least {min} characters.'**
  String fieldMinLength(String field, int min);

  /// No description provided for @fieldValidNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number for {field}.'**
  String fieldValidNumber(String field);

  /// No description provided for @fieldMinValue.
  ///
  /// In en, this message translates to:
  /// **'{field} must be at least {min}.'**
  String fieldMinValue(String field, String min);

  /// No description provided for @contactPhoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Contact phone is required.'**
  String get contactPhoneRequired;

  /// No description provided for @contactPhoneMinLength.
  ///
  /// In en, this message translates to:
  /// **'Contact phone must be at least 11 characters.'**
  String get contactPhoneMinLength;

  /// No description provided for @validEmailError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get validEmailError;

  /// No description provided for @validUrlError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid URL (e.g. https://...)'**
  String get validUrlError;

  /// No description provided for @fixHighlightedFields.
  ///
  /// In en, this message translates to:
  /// **'Please fix the highlighted required fields.'**
  String get fixHighlightedFields;

  /// No description provided for @submitListingFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to submit listing. Please try again.'**
  String get submitListingFailed;

  /// No description provided for @descriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get descriptionLabel;

  /// No description provided for @titleValidationField.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get titleValidationField;

  /// No description provided for @addressValidationField.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get addressValidationField;

  /// No description provided for @areaValidationField.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get areaValidationField;

  /// No description provided for @cityValidationField.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get cityValidationField;

  /// No description provided for @originalPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Original Price'**
  String get originalPriceLabel;

  /// No description provided for @securityDepositLabel.
  ///
  /// In en, this message translates to:
  /// **'Security Deposit'**
  String get securityDepositLabel;

  /// No description provided for @bedroomsLabel.
  ///
  /// In en, this message translates to:
  /// **'Bedrooms'**
  String get bedroomsLabel;

  /// No description provided for @bathroomsLabel.
  ///
  /// In en, this message translates to:
  /// **'Bathrooms'**
  String get bathroomsLabel;

  /// No description provided for @balconiesLabel.
  ///
  /// In en, this message translates to:
  /// **'Balconies'**
  String get balconiesLabel;

  /// No description provided for @priceNegotiableLabel.
  ///
  /// In en, this message translates to:
  /// **'Price Negotiable'**
  String get priceNegotiableLabel;

  /// No description provided for @petsAllowedLabel.
  ///
  /// In en, this message translates to:
  /// **'Pets Allowed'**
  String get petsAllowedLabel;

  /// No description provided for @amenitiesLabel.
  ///
  /// In en, this message translates to:
  /// **'Amenities'**
  String get amenitiesLabel;

  /// No description provided for @amenitiesRulesNearbySection.
  ///
  /// In en, this message translates to:
  /// **'Amenities, Rules & Nearby'**
  String get amenitiesRulesNearbySection;

  /// No description provided for @nearbyPlacesLabel.
  ///
  /// In en, this message translates to:
  /// **'Nearby Places'**
  String get nearbyPlacesLabel;

  /// No description provided for @nearbyLandmarksLabel.
  ///
  /// In en, this message translates to:
  /// **'Nearby Landmarks'**
  String get nearbyLandmarksLabel;

  /// No description provided for @homeCategorySection.
  ///
  /// In en, this message translates to:
  /// **'Rental Category & Details'**
  String get homeCategorySection;

  /// No description provided for @spaceTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Space Type'**
  String get spaceTypeLabel;

  /// No description provided for @optFamilyFlat.
  ///
  /// In en, this message translates to:
  /// **'Family Flat'**
  String get optFamilyFlat;

  /// No description provided for @optBachelorSeat.
  ///
  /// In en, this message translates to:
  /// **'Bachelor Seat'**
  String get optBachelorSeat;

  /// No description provided for @optSingleRoom.
  ///
  /// In en, this message translates to:
  /// **'Single Room'**
  String get optSingleRoom;

  /// No description provided for @optSublet.
  ///
  /// In en, this message translates to:
  /// **'Sublet'**
  String get optSublet;

  /// No description provided for @optStudio.
  ///
  /// In en, this message translates to:
  /// **'Studio'**
  String get optStudio;

  /// No description provided for @optHostel.
  ///
  /// In en, this message translates to:
  /// **'Hostel'**
  String get optHostel;

  /// No description provided for @preferredTenantLabel.
  ///
  /// In en, this message translates to:
  /// **'Preferred Tenant'**
  String get preferredTenantLabel;

  /// No description provided for @optAnyone.
  ///
  /// In en, this message translates to:
  /// **'Anyone'**
  String get optAnyone;

  /// No description provided for @optFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get optFamily;

  /// No description provided for @optBachelor.
  ///
  /// In en, this message translates to:
  /// **'Bachelor'**
  String get optBachelor;

  /// No description provided for @optBachelorMale.
  ///
  /// In en, this message translates to:
  /// **'Bachelor (Male)'**
  String get optBachelorMale;

  /// No description provided for @optBachelorFemale.
  ///
  /// In en, this message translates to:
  /// **'Bachelor (Female)'**
  String get optBachelorFemale;

  /// No description provided for @optJobHolder.
  ///
  /// In en, this message translates to:
  /// **'Job Holder'**
  String get optJobHolder;

  /// No description provided for @optStudent.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get optStudent;

  /// No description provided for @optFemaleOnly.
  ///
  /// In en, this message translates to:
  /// **'Female Only'**
  String get optFemaleOnly;

  /// No description provided for @listingTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Listing Title'**
  String get listingTitleLabel;

  /// No description provided for @homeTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Spacious 3 Bed Family Flat in Banani'**
  String get homeTitleHint;

  /// No description provided for @homeDescHint.
  ///
  /// In en, this message translates to:
  /// **'Describe the flat, surroundings, and highlights...'**
  String get homeDescHint;

  /// No description provided for @monthlyRentChargesSection.
  ///
  /// In en, this message translates to:
  /// **'Monthly Rent & Charges (BDT)'**
  String get monthlyRentChargesSection;

  /// No description provided for @monthlyRentLabel.
  ///
  /// In en, this message translates to:
  /// **'Monthly Rent (৳)'**
  String get monthlyRentLabel;

  /// No description provided for @serviceChargeLabel.
  ///
  /// In en, this message translates to:
  /// **'Service Charge'**
  String get serviceChargeLabel;

  /// No description provided for @advanceMonthsLabel.
  ///
  /// In en, this message translates to:
  /// **'Advance Months'**
  String get advanceMonthsLabel;

  /// No description provided for @rentNegotiableLabel.
  ///
  /// In en, this message translates to:
  /// **'Rent Negotiable'**
  String get rentNegotiableLabel;

  /// No description provided for @homeSpecsSection.
  ///
  /// In en, this message translates to:
  /// **'Specifications & Facilities'**
  String get homeSpecsSection;

  /// No description provided for @sizeSqFtLabel.
  ///
  /// In en, this message translates to:
  /// **'Size (Sq Ft)'**
  String get sizeSqFtLabel;

  /// No description provided for @floorLevelLabel.
  ///
  /// In en, this message translates to:
  /// **'Floor Level'**
  String get floorLevelLabel;

  /// No description provided for @totalFloorsLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Floors'**
  String get totalFloorsLabel;

  /// No description provided for @totalSeatsLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Seats'**
  String get totalSeatsLabel;

  /// No description provided for @availableSeatsLabel.
  ///
  /// In en, this message translates to:
  /// **'Available Seats'**
  String get availableSeatsLabel;

  /// No description provided for @parkingLabel.
  ///
  /// In en, this message translates to:
  /// **'Parking'**
  String get parkingLabel;

  /// No description provided for @optNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get optNone;

  /// No description provided for @optBike.
  ///
  /// In en, this message translates to:
  /// **'Bike'**
  String get optBike;

  /// No description provided for @optCar.
  ///
  /// In en, this message translates to:
  /// **'Car'**
  String get optCar;

  /// No description provided for @optBikeAndCar.
  ///
  /// In en, this message translates to:
  /// **'Bike & Car'**
  String get optBikeAndCar;

  /// No description provided for @gasSupplyLabel.
  ///
  /// In en, this message translates to:
  /// **'Gas Supply'**
  String get gasSupplyLabel;

  /// No description provided for @optLineGas.
  ///
  /// In en, this message translates to:
  /// **'Line Gas'**
  String get optLineGas;

  /// No description provided for @optCylinder.
  ///
  /// In en, this message translates to:
  /// **'Cylinder'**
  String get optCylinder;

  /// No description provided for @electricityMeterLabel.
  ///
  /// In en, this message translates to:
  /// **'Electricity Meter'**
  String get electricityMeterLabel;

  /// No description provided for @optPrepaid.
  ///
  /// In en, this message translates to:
  /// **'Prepaid'**
  String get optPrepaid;

  /// No description provided for @optPostpaid.
  ///
  /// In en, this message translates to:
  /// **'Postpaid'**
  String get optPostpaid;

  /// No description provided for @optIncluded.
  ///
  /// In en, this message translates to:
  /// **'Included'**
  String get optIncluded;

  /// No description provided for @propertyOwnerLabel.
  ///
  /// In en, this message translates to:
  /// **'Property Owner'**
  String get propertyOwnerLabel;

  /// No description provided for @postingDirectlyAsOwner.
  ///
  /// In en, this message translates to:
  /// **'Posting directly as owner'**
  String get postingDirectlyAsOwner;

  /// No description provided for @furnishedLabel.
  ///
  /// In en, this message translates to:
  /// **'Furnished'**
  String get furnishedLabel;

  /// No description provided for @attachedBathLabel.
  ///
  /// In en, this message translates to:
  /// **'Attached Bath'**
  String get attachedBathLabel;

  /// No description provided for @liftElevatorLabel.
  ///
  /// In en, this message translates to:
  /// **'Lift / Elevator'**
  String get liftElevatorLabel;

  /// No description provided for @generatorBackupLabel.
  ///
  /// In en, this message translates to:
  /// **'Generator Backup'**
  String get generatorBackupLabel;

  /// No description provided for @cctvSurveillanceLabel.
  ///
  /// In en, this message translates to:
  /// **'CCTV Surveillance'**
  String get cctvSurveillanceLabel;

  /// No description provided for @securityGuardLabel.
  ///
  /// In en, this message translates to:
  /// **'Security Guard'**
  String get securityGuardLabel;

  /// No description provided for @mealSystemLabel.
  ///
  /// In en, this message translates to:
  /// **'Meal System Available'**
  String get mealSystemLabel;

  /// No description provided for @waterBillIncludedLabel.
  ///
  /// In en, this message translates to:
  /// **'Water Bill Included'**
  String get waterBillIncludedLabel;

  /// No description provided for @gasBillIncludedLabel.
  ///
  /// In en, this message translates to:
  /// **'Gas Bill Included'**
  String get gasBillIncludedLabel;

  /// No description provided for @internetIncludedLabel.
  ///
  /// In en, this message translates to:
  /// **'Internet Included'**
  String get internetIncludedLabel;

  /// No description provided for @smokingAllowedLabel.
  ///
  /// In en, this message translates to:
  /// **'Smoking Allowed'**
  String get smokingAllowedLabel;

  /// No description provided for @leaseAvailabilitySection.
  ///
  /// In en, this message translates to:
  /// **'Lease & Availability'**
  String get leaseAvailabilitySection;

  /// No description provided for @availableFromWithDate.
  ///
  /// In en, this message translates to:
  /// **'Available from: {date}'**
  String availableFromWithDate(String date);

  /// No description provided for @availableFromOptional.
  ///
  /// In en, this message translates to:
  /// **'Available From Date (Optional)'**
  String get availableFromOptional;

  /// No description provided for @minLeaseMonthsLabel.
  ///
  /// In en, this message translates to:
  /// **'Min Lease (Months)'**
  String get minLeaseMonthsLabel;

  /// No description provided for @noticePeriodMonthsLabel.
  ///
  /// In en, this message translates to:
  /// **'Notice Period (Months)'**
  String get noticePeriodMonthsLabel;

  /// No description provided for @preferredViewingTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Preferred Viewing Time'**
  String get preferredViewingTimeLabel;

  /// No description provided for @preferredViewingTimeHint.
  ///
  /// In en, this message translates to:
  /// **'4:00 PM - 7:00 PM'**
  String get preferredViewingTimeHint;

  /// No description provided for @houseRulesLabel.
  ///
  /// In en, this message translates to:
  /// **'House Rules'**
  String get houseRulesLabel;

  /// No description provided for @stayCategorySection.
  ///
  /// In en, this message translates to:
  /// **'Stay Type & Details'**
  String get stayCategorySection;

  /// No description provided for @stayCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Stay Category'**
  String get stayCategoryLabel;

  /// No description provided for @optHotel.
  ///
  /// In en, this message translates to:
  /// **'Hotel'**
  String get optHotel;

  /// No description provided for @optResort.
  ///
  /// In en, this message translates to:
  /// **'Resort'**
  String get optResort;

  /// No description provided for @optGuestHouse.
  ///
  /// In en, this message translates to:
  /// **'Guest House'**
  String get optGuestHouse;

  /// No description provided for @optHolidayHome.
  ///
  /// In en, this message translates to:
  /// **'Holiday Home'**
  String get optHolidayHome;

  /// No description provided for @optServicedApartment.
  ///
  /// In en, this message translates to:
  /// **'Serviced Apartment'**
  String get optServicedApartment;

  /// No description provided for @roomTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Room Type'**
  String get roomTypeLabel;

  /// No description provided for @optSingle.
  ///
  /// In en, this message translates to:
  /// **'Single'**
  String get optSingle;

  /// No description provided for @optDouble.
  ///
  /// In en, this message translates to:
  /// **'Double'**
  String get optDouble;

  /// No description provided for @optSuite.
  ///
  /// In en, this message translates to:
  /// **'Suite'**
  String get optSuite;

  /// No description provided for @optDeluxe.
  ///
  /// In en, this message translates to:
  /// **'Deluxe'**
  String get optDeluxe;

  /// No description provided for @optVilla.
  ///
  /// In en, this message translates to:
  /// **'Villa'**
  String get optVilla;

  /// No description provided for @stayTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Stay Title'**
  String get stayTitleLabel;

  /// No description provided for @stayTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Ocean View Deluxe Suite at Sea Breeze Resort'**
  String get stayTitleHint;

  /// No description provided for @stayDescHint.
  ///
  /// In en, this message translates to:
  /// **'Describe the room, view, dining, and hospitality...'**
  String get stayDescHint;

  /// No description provided for @ratesPolicySection.
  ///
  /// In en, this message translates to:
  /// **'Rates & Booking Policy'**
  String get ratesPolicySection;

  /// No description provided for @pricingUnitLabel.
  ///
  /// In en, this message translates to:
  /// **'Pricing Unit'**
  String get pricingUnitLabel;

  /// No description provided for @optPerNight.
  ///
  /// In en, this message translates to:
  /// **'Per Night'**
  String get optPerNight;

  /// No description provided for @optPerDay.
  ///
  /// In en, this message translates to:
  /// **'Per Day'**
  String get optPerDay;

  /// No description provided for @optPerMonth.
  ///
  /// In en, this message translates to:
  /// **'Per Month'**
  String get optPerMonth;

  /// No description provided for @rateLabel.
  ///
  /// In en, this message translates to:
  /// **'Rate (৳)'**
  String get rateLabel;

  /// No description provided for @extraGuestFeeLabel.
  ///
  /// In en, this message translates to:
  /// **'Extra Guest Fee'**
  String get extraGuestFeeLabel;

  /// No description provided for @cancellationPolicyLabel.
  ///
  /// In en, this message translates to:
  /// **'Cancellation Policy'**
  String get cancellationPolicyLabel;

  /// No description provided for @optFlexible.
  ///
  /// In en, this message translates to:
  /// **'Flexible'**
  String get optFlexible;

  /// No description provided for @optModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get optModerate;

  /// No description provided for @optStrict.
  ///
  /// In en, this message translates to:
  /// **'Strict'**
  String get optStrict;

  /// No description provided for @instantBookingEnabledLabel.
  ///
  /// In en, this message translates to:
  /// **'Instant Booking Enabled'**
  String get instantBookingEnabledLabel;

  /// No description provided for @guestCapacityTimingSection.
  ///
  /// In en, this message translates to:
  /// **'Guest Capacity & Timing'**
  String get guestCapacityTimingSection;

  /// No description provided for @maxGuestsLabel.
  ///
  /// In en, this message translates to:
  /// **'Max Guests'**
  String get maxGuestsLabel;

  /// No description provided for @bedCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Bed Count'**
  String get bedCountLabel;

  /// No description provided for @checkInTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Check-In Time'**
  String get checkInTimeLabel;

  /// No description provided for @checkOutTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Check-Out Time'**
  String get checkOutTimeLabel;

  /// No description provided for @reception24hLabel.
  ///
  /// In en, this message translates to:
  /// **'24/7 Reception Desk'**
  String get reception24hLabel;

  /// No description provided for @freeBreakfastLabel.
  ///
  /// In en, this message translates to:
  /// **'Complimentary Breakfast'**
  String get freeBreakfastLabel;

  /// No description provided for @childrenAllowedLabel.
  ///
  /// In en, this message translates to:
  /// **'Children Allowed'**
  String get childrenAllowedLabel;

  /// No description provided for @stayRulesLabel.
  ///
  /// In en, this message translates to:
  /// **'Stay Rules'**
  String get stayRulesLabel;

  /// No description provided for @nearbyAttractionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Nearby Attractions'**
  String get nearbyAttractionsLabel;

  /// No description provided for @turfSpecsSection.
  ///
  /// In en, this message translates to:
  /// **'Turf Specifications'**
  String get turfSpecsSection;

  /// No description provided for @sportTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Sport Type'**
  String get sportTypeLabel;

  /// No description provided for @optFootball.
  ///
  /// In en, this message translates to:
  /// **'Football'**
  String get optFootball;

  /// No description provided for @optCricket.
  ///
  /// In en, this message translates to:
  /// **'Cricket'**
  String get optCricket;

  /// No description provided for @optBadminton.
  ///
  /// In en, this message translates to:
  /// **'Badminton'**
  String get optBadminton;

  /// No description provided for @optBasketball.
  ///
  /// In en, this message translates to:
  /// **'Basketball'**
  String get optBasketball;

  /// No description provided for @optMultiSport.
  ///
  /// In en, this message translates to:
  /// **'Multi-Sport'**
  String get optMultiSport;

  /// No description provided for @turfSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Turf Size'**
  String get turfSizeLabel;

  /// No description provided for @opt5ASide.
  ///
  /// In en, this message translates to:
  /// **'5-a-side'**
  String get opt5ASide;

  /// No description provided for @opt7ASide.
  ///
  /// In en, this message translates to:
  /// **'7-a-side'**
  String get opt7ASide;

  /// No description provided for @opt11ASide.
  ///
  /// In en, this message translates to:
  /// **'11-a-side'**
  String get opt11ASide;

  /// No description provided for @optFullGround.
  ///
  /// In en, this message translates to:
  /// **'Full Ground'**
  String get optFullGround;

  /// No description provided for @optSingleCourt.
  ///
  /// In en, this message translates to:
  /// **'Single Court'**
  String get optSingleCourt;

  /// No description provided for @surfaceTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Surface Type'**
  String get surfaceTypeLabel;

  /// No description provided for @optArtificialGrass.
  ///
  /// In en, this message translates to:
  /// **'Artificial Grass'**
  String get optArtificialGrass;

  /// No description provided for @optNaturalGrass.
  ///
  /// In en, this message translates to:
  /// **'Natural Grass'**
  String get optNaturalGrass;

  /// No description provided for @optWooden.
  ///
  /// In en, this message translates to:
  /// **'Wooden'**
  String get optWooden;

  /// No description provided for @optSynthetic.
  ///
  /// In en, this message translates to:
  /// **'Synthetic'**
  String get optSynthetic;

  /// No description provided for @optClay.
  ///
  /// In en, this message translates to:
  /// **'Clay'**
  String get optClay;

  /// No description provided for @turfTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Turf Name / Title'**
  String get turfTitleLabel;

  /// No description provided for @turfTitleHint.
  ///
  /// In en, this message translates to:
  /// **'GreenField Rooftop FIFA Turf - Dhanmondi'**
  String get turfTitleHint;

  /// No description provided for @turfDescHint.
  ///
  /// In en, this message translates to:
  /// **'Describe pitch size, lighting, and venue rules...'**
  String get turfDescHint;

  /// No description provided for @pricingSlotRulesSection.
  ///
  /// In en, this message translates to:
  /// **'Pricing & Slot Rules'**
  String get pricingSlotRulesSection;

  /// No description provided for @rateUnitLabel.
  ///
  /// In en, this message translates to:
  /// **'Rate Unit'**
  String get rateUnitLabel;

  /// No description provided for @optPerHour.
  ///
  /// In en, this message translates to:
  /// **'Per Hour'**
  String get optPerHour;

  /// No description provided for @originalRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Original Rate'**
  String get originalRateLabel;

  /// No description provided for @slotDurationMinLabel.
  ///
  /// In en, this message translates to:
  /// **'Slot Duration (Min)'**
  String get slotDurationMinLabel;

  /// No description provided for @minBookingMinLabel.
  ///
  /// In en, this message translates to:
  /// **'Min Booking (Min)'**
  String get minBookingMinLabel;

  /// No description provided for @maxBookingMinLabel.
  ///
  /// In en, this message translates to:
  /// **'Max Booking (Min)'**
  String get maxBookingMinLabel;

  /// No description provided for @playersCapacityLabel.
  ///
  /// In en, this message translates to:
  /// **'Players Capacity'**
  String get playersCapacityLabel;

  /// No description provided for @bufferMinLabel.
  ///
  /// In en, this message translates to:
  /// **'Buffer (Min)'**
  String get bufferMinLabel;

  /// No description provided for @floodlightsAvailableLabel.
  ///
  /// In en, this message translates to:
  /// **'Floodlights Available'**
  String get floodlightsAvailableLabel;

  /// No description provided for @onlineSlotBookingLabel.
  ///
  /// In en, this message translates to:
  /// **'Online Slot Booking Enabled'**
  String get onlineSlotBookingLabel;

  /// No description provided for @equipmentRentalLabel.
  ///
  /// In en, this message translates to:
  /// **'Equipment Rental Available'**
  String get equipmentRentalLabel;

  /// No description provided for @equipmentIncludedLabel.
  ///
  /// In en, this message translates to:
  /// **'Equipment Included (Balls/Bibs)'**
  String get equipmentIncludedLabel;

  /// No description provided for @changingRoomLabel.
  ///
  /// In en, this message translates to:
  /// **'Changing Room Available'**
  String get changingRoomLabel;

  /// No description provided for @showerFacilitiesLabel.
  ///
  /// In en, this message translates to:
  /// **'Shower Facilities'**
  String get showerFacilitiesLabel;

  /// No description provided for @parkingAvailableLabel.
  ///
  /// In en, this message translates to:
  /// **'Parking Available'**
  String get parkingAvailableLabel;

  /// No description provided for @venueAmenitiesLabel.
  ///
  /// In en, this message translates to:
  /// **'Venue Amenities'**
  String get venueAmenitiesLabel;

  /// No description provided for @pitchRulesLabel.
  ///
  /// In en, this message translates to:
  /// **'Pitch Rules'**
  String get pitchRulesLabel;

  /// No description provided for @propertyTypeStatusSection.
  ///
  /// In en, this message translates to:
  /// **'Property Type & Status'**
  String get propertyTypeStatusSection;

  /// No description provided for @propertyTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Property Type'**
  String get propertyTypeLabel;

  /// No description provided for @optApartment.
  ///
  /// In en, this message translates to:
  /// **'Apartment'**
  String get optApartment;

  /// No description provided for @optDuplex.
  ///
  /// In en, this message translates to:
  /// **'Duplex'**
  String get optDuplex;

  /// No description provided for @optBuilding.
  ///
  /// In en, this message translates to:
  /// **'Building'**
  String get optBuilding;

  /// No description provided for @optResidentialPlot.
  ///
  /// In en, this message translates to:
  /// **'Residential Plot'**
  String get optResidentialPlot;

  /// No description provided for @optCommercial.
  ///
  /// In en, this message translates to:
  /// **'Commercial'**
  String get optCommercial;

  /// No description provided for @ownershipTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Ownership Type'**
  String get ownershipTypeLabel;

  /// No description provided for @optFreehold.
  ///
  /// In en, this message translates to:
  /// **'Freehold'**
  String get optFreehold;

  /// No description provided for @optLeasehold.
  ///
  /// In en, this message translates to:
  /// **'Leasehold'**
  String get optLeasehold;

  /// No description provided for @completionStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Completion Status'**
  String get completionStatusLabel;

  /// No description provided for @optReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get optReady;

  /// No description provided for @optUnderConstruction.
  ///
  /// In en, this message translates to:
  /// **'Under Construction'**
  String get optUnderConstruction;

  /// No description provided for @optUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get optUpcoming;

  /// No description provided for @propertyTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Property Title'**
  String get propertyTitleLabel;

  /// No description provided for @propertyTitleHint.
  ///
  /// In en, this message translates to:
  /// **'1850 Sq Ft South-Facing Luxury Flat in Bashundhara'**
  String get propertyTitleHint;

  /// No description provided for @propertyDescHint.
  ///
  /// In en, this message translates to:
  /// **'Describe construction quality, documents, and area...'**
  String get propertyDescHint;

  /// No description provided for @pricingFinancialsSection.
  ///
  /// In en, this message translates to:
  /// **'Pricing & Financials (BDT)'**
  String get pricingFinancialsSection;

  /// No description provided for @priceUnitLabel.
  ///
  /// In en, this message translates to:
  /// **'Price Unit'**
  String get priceUnitLabel;

  /// No description provided for @optTotalPrice.
  ///
  /// In en, this message translates to:
  /// **'Total Price'**
  String get optTotalPrice;

  /// No description provided for @optPerMonthInstallment.
  ///
  /// In en, this message translates to:
  /// **'Per Month (Installment)'**
  String get optPerMonthInstallment;

  /// No description provided for @askingPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Asking Price (৳)'**
  String get askingPriceLabel;

  /// No description provided for @tokenMoneyOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Booking / Token Money (Optional)'**
  String get tokenMoneyOptionalLabel;

  /// No description provided for @registeredDeedReadyLabel.
  ///
  /// In en, this message translates to:
  /// **'Registered Deed Ready'**
  String get registeredDeedReadyLabel;

  /// No description provided for @allowSiteVisitBookingLabel.
  ///
  /// In en, this message translates to:
  /// **'Allow Site-Visit / Booking Requests'**
  String get allowSiteVisitBookingLabel;

  /// No description provided for @dimensionsDeveloperSection.
  ///
  /// In en, this message translates to:
  /// **'Dimensions & Developer'**
  String get dimensionsDeveloperSection;

  /// No description provided for @flatSizeSqFtLabel.
  ///
  /// In en, this message translates to:
  /// **'Flat Size (Sq Ft)'**
  String get flatSizeSqFtLabel;

  /// No description provided for @landAreaSqFtLabel.
  ///
  /// In en, this message translates to:
  /// **'Land Area (Sq Ft)'**
  String get landAreaSqFtLabel;

  /// No description provided for @parkingSpacesLabel.
  ///
  /// In en, this message translates to:
  /// **'Parking Spaces'**
  String get parkingSpacesLabel;

  /// No description provided for @facingDirectionLabel.
  ///
  /// In en, this message translates to:
  /// **'Facing Direction'**
  String get facingDirectionLabel;

  /// No description provided for @southHint.
  ///
  /// In en, this message translates to:
  /// **'South'**
  String get southHint;

  /// No description provided for @roadWidthFtLabel.
  ///
  /// In en, this message translates to:
  /// **'Road Width (ft)'**
  String get roadWidthFtLabel;

  /// No description provided for @developerNameOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Developer Name (Optional)'**
  String get developerNameOptionalLabel;

  /// No description provided for @developerNameHint.
  ///
  /// In en, this message translates to:
  /// **'FindBookStay Builders Ltd.'**
  String get developerNameHint;

  /// No description provided for @handoverDateWithDate.
  ///
  /// In en, this message translates to:
  /// **'Handover Date: {date}'**
  String handoverDateWithDate(String date);

  /// No description provided for @handoverDateOptional.
  ///
  /// In en, this message translates to:
  /// **'Handover Date (Optional)'**
  String get handoverDateOptional;

  /// No description provided for @amenitiesNearbySection.
  ///
  /// In en, this message translates to:
  /// **'Amenities & Nearby'**
  String get amenitiesNearbySection;

  /// No description provided for @buildingAmenitiesLabel.
  ///
  /// In en, this message translates to:
  /// **'Building & Property Amenities'**
  String get buildingAmenitiesLabel;

  /// No description provided for @homeHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Find your next space'**
  String get homeHeroSubtitle;

  /// No description provided for @homeSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search area, flat, resort or turf...'**
  String get homeSearchHint;

  /// No description provided for @popularAreasTitle.
  ///
  /// In en, this message translates to:
  /// **'Popular Areas'**
  String get popularAreasTitle;

  /// No description provided for @latestSpacesTitle.
  ///
  /// In en, this message translates to:
  /// **'Latest Spaces'**
  String get latestSpacesTitle;

  /// No description provided for @browseByCategory.
  ///
  /// In en, this message translates to:
  /// **'Browse by Category'**
  String get browseByCategory;

  /// No description provided for @allCities.
  ///
  /// In en, this message translates to:
  /// **'All Cities'**
  String get allCities;

  /// No description provided for @selectCityTitle.
  ///
  /// In en, this message translates to:
  /// **'Select City'**
  String get selectCityTitle;

  /// No description provided for @sortByTitle.
  ///
  /// In en, this message translates to:
  /// **'Sort Listings'**
  String get sortByTitle;

  /// No description provided for @sortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest First'**
  String get sortNewest;

  /// No description provided for @sortPriceLow.
  ///
  /// In en, this message translates to:
  /// **'Price: Low to High'**
  String get sortPriceLow;

  /// No description provided for @sortPriceHigh.
  ///
  /// In en, this message translates to:
  /// **'Price: High to Low'**
  String get sortPriceHigh;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear Filters'**
  String get clearFilters;

  /// No description provided for @refreshFeed.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refreshFeed;

  /// No description provided for @verifiedBadge.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verifiedBadge;

  /// No description provided for @featuredBadge.
  ///
  /// In en, this message translates to:
  /// **'Featured'**
  String get featuredBadge;

  /// No description provided for @perMonthShort.
  ///
  /// In en, this message translates to:
  /// **'/mo'**
  String get perMonthShort;

  /// No description provided for @perNightShort.
  ///
  /// In en, this message translates to:
  /// **'/night'**
  String get perNightShort;

  /// No description provided for @perHourShort.
  ///
  /// In en, this message translates to:
  /// **'/hr'**
  String get perHourShort;

  /// No description provided for @totalPriceTag.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get totalPriceTag;

  /// No description provided for @hostBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Own a flat, stay, turf or property?'**
  String get hostBannerTitle;

  /// No description provided for @hostBannerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'List in 2 minutes with 0% broker fees.'**
  String get hostBannerSubtitle;

  /// No description provided for @hostBannerCta.
  ///
  /// In en, this message translates to:
  /// **'List Now'**
  String get hostBannerCta;

  /// No description provided for @quickViewCallOwner.
  ///
  /// In en, this message translates to:
  /// **'Call Owner'**
  String get quickViewCallOwner;

  /// No description provided for @quickViewAmenities.
  ///
  /// In en, this message translates to:
  /// **'Amenities'**
  String get quickViewAmenities;

  /// No description provided for @quickViewDescription.
  ///
  /// In en, this message translates to:
  /// **'About this space'**
  String get quickViewDescription;

  /// No description provided for @catSubRent.
  ///
  /// In en, this message translates to:
  /// **'Flats & Seats'**
  String get catSubRent;

  /// No description provided for @catSubStay.
  ///
  /// In en, this message translates to:
  /// **'Hotels & Resorts'**
  String get catSubStay;

  /// No description provided for @catSubTurf.
  ///
  /// In en, this message translates to:
  /// **'Hourly Pitches'**
  String get catSubTurf;

  /// No description provided for @catSubBuy.
  ///
  /// In en, this message translates to:
  /// **'Verified Deeds'**
  String get catSubBuy;

  /// No description provided for @chooseListingTypeTitle.
  ///
  /// In en, this message translates to:
  /// **'What would you like to list?'**
  String get chooseListingTypeTitle;

  /// No description provided for @chooseListingTypeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select a category to open its publishing form'**
  String get chooseListingTypeSubtitle;

  /// No description provided for @filterByTypeTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Listing Type'**
  String get filterByTypeTitle;

  /// No description provided for @filterControlsTitle.
  ///
  /// In en, this message translates to:
  /// **'Filters & Controls'**
  String get filterControlsTitle;

  /// No description provided for @subTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Sub-Type'**
  String get subTypeLabel;

  /// No description provided for @allTypes.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allTypes;

  /// No description provided for @budgetRangeLabel.
  ///
  /// In en, this message translates to:
  /// **'Budget Range'**
  String get budgetRangeLabel;

  /// No description provided for @anyBudget.
  ///
  /// In en, this message translates to:
  /// **'Any Budget'**
  String get anyBudget;

  /// No description provided for @verifiedOnlyLabel.
  ///
  /// In en, this message translates to:
  /// **'Verified Only'**
  String get verifiedOnlyLabel;

  /// No description provided for @applyFiltersBtn.
  ///
  /// In en, this message translates to:
  /// **'Apply Filters'**
  String get applyFiltersBtn;

  /// No description provided for @resultsFoundCount.
  ///
  /// In en, this message translates to:
  /// **'{count} space(s) found'**
  String resultsFoundCount(int count);

  /// No description provided for @viewAllBtn.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAllBtn;

  /// No description provided for @chooseLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose Location'**
  String get chooseLocationTitle;

  /// No description provided for @chooseLocationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a city or neighborhood in Bangladesh'**
  String get chooseLocationSubtitle;

  /// No description provided for @searchLocationHint.
  ///
  /// In en, this message translates to:
  /// **'Search city or area (e.g. Banani, Dhaka)...'**
  String get searchLocationHint;

  /// No description provided for @allBangladeshLabel.
  ///
  /// In en, this message translates to:
  /// **'All Bangladesh (Every City)'**
  String get allBangladeshLabel;

  /// No description provided for @popularNeighborhoodsLabel.
  ///
  /// In en, this message translates to:
  /// **'Popular Neighborhoods'**
  String get popularNeighborhoodsLabel;

  /// No description provided for @tapToPickCityArea.
  ///
  /// In en, this message translates to:
  /// **'Quick Pick City & Area'**
  String get tapToPickCityArea;

  /// No description provided for @addressPreviewLabel.
  ///
  /// In en, this message translates to:
  /// **'Address Preview'**
  String get addressPreviewLabel;

  /// No description provided for @noMatchingLocations.
  ///
  /// In en, this message translates to:
  /// **'No matching city or area found'**
  String get noMatchingLocations;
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
      <String>['bn', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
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
