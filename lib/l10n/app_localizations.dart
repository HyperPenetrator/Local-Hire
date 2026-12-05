import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_as.dart';
import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
    Locale('as'),
    Locale('en'),
    Locale('hi'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Dhulia'**
  String get appName;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get chooseLanguage;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @languageAssamese.
  ///
  /// In en, this message translates to:
  /// **'Assamese'**
  String get languageAssamese;

  /// No description provided for @languageHindi.
  ///
  /// In en, this message translates to:
  /// **'Hindi'**
  String get languageHindi;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @offlineBanner.
  ///
  /// In en, this message translates to:
  /// **'You are offline'**
  String get offlineBanner;

  /// No description provided for @backOnline.
  ///
  /// In en, this message translates to:
  /// **'Back online'**
  String get backOnline;

  /// No description provided for @offlineBannerMessage.
  ///
  /// In en, this message translates to:
  /// **'Offline. Your changes will be sent when you reconnect.'**
  String get offlineBannerMessage;

  /// No description provided for @backOnlineMessage.
  ///
  /// In en, this message translates to:
  /// **'Back online. Syncing…'**
  String get backOnlineMessage;

  /// No description provided for @syncStatePending.
  ///
  /// In en, this message translates to:
  /// **'Pending sync'**
  String get syncStatePending;

  /// No description provided for @syncStateSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get syncStateSyncing;

  /// No description provided for @syncStateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get syncStateFailed;

  /// No description provided for @syncStateSynced.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get syncStateSynced;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network error. Please check your connection.'**
  String get errorNetwork;

  /// No description provided for @errorPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Permission denied.'**
  String get errorPermissionDenied;

  /// No description provided for @errorResourceExhausted.
  ///
  /// In en, this message translates to:
  /// **'Busy right now, please try again later.'**
  String get errorResourceExhausted;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'Not found.'**
  String get errorNotFound;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorUnknown;

  /// No description provided for @lastUpdatedLabel.
  ///
  /// In en, this message translates to:
  /// **'Last updated:'**
  String get lastUpdatedLabel;

  /// No description provided for @photoAdd.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get photoAdd;

  /// No description provided for @photoDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get photoDelete;

  /// No description provided for @photoReorder.
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder'**
  String get photoReorder;

  /// No description provided for @photoCover.
  ///
  /// In en, this message translates to:
  /// **'Cover'**
  String get photoCover;

  /// No description provided for @photoMaxLimit.
  ///
  /// In en, this message translates to:
  /// **'Maximum 4 photos allowed'**
  String get photoMaxLimit;

  /// No description provided for @photoCompressFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not compress photo. Please choose a smaller image.'**
  String get photoCompressFailed;

  /// No description provided for @photoExifStripped.
  ///
  /// In en, this message translates to:
  /// **'Location data removed from photo'**
  String get photoExifStripped;

  /// No description provided for @photoSaveError.
  ///
  /// In en, this message translates to:
  /// **'Failed to save photo. Tap to retry.'**
  String get photoSaveError;

  /// No description provided for @photoDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this photo?'**
  String get photoDeleteConfirm;

  /// No description provided for @photoDeleteCoverConfirm.
  ///
  /// In en, this message translates to:
  /// **'This is the cover photo. The next photo will become the cover.'**
  String get photoDeleteCoverConfirm;

  /// No description provided for @editProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfileTitle;

  /// No description provided for @saveProfile.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveProfile;

  /// No description provided for @profileNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name or troupe name'**
  String get profileNameLabel;

  /// No description provided for @profileNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your name or troupe name'**
  String get profileNameHint;

  /// No description provided for @profileCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get profileCategoryLabel;

  /// No description provided for @profileCategoryHint.
  ///
  /// In en, this message translates to:
  /// **'Select one or more categories'**
  String get profileCategoryHint;

  /// No description provided for @profileGroupSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Group size'**
  String get profileGroupSizeLabel;

  /// No description provided for @profileGroupSizeHint.
  ///
  /// In en, this message translates to:
  /// **'Select group size'**
  String get profileGroupSizeHint;

  /// No description provided for @profileDistrictsLabel.
  ///
  /// In en, this message translates to:
  /// **'Districts served'**
  String get profileDistrictsLabel;

  /// No description provided for @profileDistrictsHint.
  ///
  /// In en, this message translates to:
  /// **'Select districts you serve'**
  String get profileDistrictsHint;

  /// No description provided for @profilePriceFromLabel.
  ///
  /// In en, this message translates to:
  /// **'Starting price (Rs.)'**
  String get profilePriceFromLabel;

  /// No description provided for @profilePriceFromHint.
  ///
  /// In en, this message translates to:
  /// **'Enter starting price'**
  String get profilePriceFromHint;

  /// No description provided for @profilePriceNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Price note'**
  String get profilePriceNoteLabel;

  /// No description provided for @profilePriceNoteHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. per event, within 50 km'**
  String get profilePriceNoteHint;

  /// No description provided for @profileLanguagesLabel.
  ///
  /// In en, this message translates to:
  /// **'Languages performed in'**
  String get profileLanguagesLabel;

  /// No description provided for @profileLanguagesHint.
  ///
  /// In en, this message translates to:
  /// **'Enter languages (comma separated)'**
  String get profileLanguagesHint;

  /// No description provided for @profileBioLabel.
  ///
  /// In en, this message translates to:
  /// **'Short bio'**
  String get profileBioLabel;

  /// No description provided for @profileBioHint.
  ///
  /// In en, this message translates to:
  /// **'Tell customers about yourself (max 300 characters)'**
  String get profileBioHint;

  /// No description provided for @profileBioCharCount.
  ///
  /// In en, this message translates to:
  /// **'{count}/300'**
  String profileBioCharCount(Object count);

  /// No description provided for @profileVideoLinksLabel.
  ///
  /// In en, this message translates to:
  /// **'Video links'**
  String get profileVideoLinksLabel;

  /// No description provided for @profileVideoLinksHint.
  ///
  /// In en, this message translates to:
  /// **'Add up to 3 YouTube/Instagram/Facebook links'**
  String get profileVideoLinksHint;

  /// No description provided for @profileVideoLinkHint.
  ///
  /// In en, this message translates to:
  /// **'https://youtube.com/... or https://instagram.com/...'**
  String get profileVideoLinkHint;

  /// No description provided for @profileVideoLinkError.
  ///
  /// In en, this message translates to:
  /// **'Only https links to youtube.com, youtu.be, instagram.com, or facebook.com are allowed'**
  String get profileVideoLinkError;

  /// No description provided for @profileVideoLinksMaxError.
  ///
  /// In en, this message translates to:
  /// **'Maximum 3 video links allowed'**
  String get profileVideoLinksMaxError;

  /// No description provided for @profilePhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get profilePhoneLabel;

  /// No description provided for @profilePhoneHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number'**
  String get profilePhoneHint;

  /// No description provided for @profilePhoneWarning.
  ///
  /// In en, this message translates to:
  /// **'Customers will see this on your profile'**
  String get profilePhoneWarning;

  /// No description provided for @profileWhatsAppLabel.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp number'**
  String get profileWhatsAppLabel;

  /// No description provided for @profileWhatsAppHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your WhatsApp number'**
  String get profileWhatsAppHint;

  /// No description provided for @profileWhatsAppWarning.
  ///
  /// In en, this message translates to:
  /// **'Customers will see this on your profile'**
  String get profileWhatsAppWarning;

  /// No description provided for @profileSaveSuccess.
  ///
  /// In en, this message translates to:
  /// **'Profile saved'**
  String get profileSaveSuccess;

  /// No description provided for @profileSaveError.
  ///
  /// In en, this message translates to:
  /// **'Failed to save profile'**
  String get profileSaveError;

  /// No description provided for @profileCompletenessTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile completeness'**
  String get profileCompletenessTitle;

  /// No description provided for @profileCompletenessComplete.
  ///
  /// In en, this message translates to:
  /// **'Your profile is complete!'**
  String get profileCompletenessComplete;

  /// No description provided for @profileCompletenessIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Complete your profile to get more bookings'**
  String get profileCompletenessIncomplete;

  /// No description provided for @profileCompletenessMissing.
  ///
  /// In en, this message translates to:
  /// **'Missing: {fields}'**
  String profileCompletenessMissing(Object fields);

  /// No description provided for @categoryBihuDancer.
  ///
  /// In en, this message translates to:
  /// **'Bihu dancer'**
  String get categoryBihuDancer;

  /// No description provided for @categoryDhulia.
  ///
  /// In en, this message translates to:
  /// **'Dhulia'**
  String get categoryDhulia;

  /// No description provided for @categoryDhol.
  ///
  /// In en, this message translates to:
  /// **'Dhol'**
  String get categoryDhol;

  /// No description provided for @categoryPepaPlayer.
  ///
  /// In en, this message translates to:
  /// **'Pepa player'**
  String get categoryPepaPlayer;

  /// No description provided for @categoryGogona.
  ///
  /// In en, this message translates to:
  /// **'Gogona'**
  String get categoryGogona;

  /// No description provided for @categoryToka.
  ///
  /// In en, this message translates to:
  /// **'Toka'**
  String get categoryToka;

  /// No description provided for @categoryBihuTroupe.
  ///
  /// In en, this message translates to:
  /// **'Bihu troupe'**
  String get categoryBihuTroupe;

  /// No description provided for @categoryBand.
  ///
  /// In en, this message translates to:
  /// **'Band'**
  String get categoryBand;

  /// No description provided for @categoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get categoryOther;

  /// No description provided for @groupSizeSolo.
  ///
  /// In en, this message translates to:
  /// **'Solo'**
  String get groupSizeSolo;

  /// No description provided for @groupSize2to5.
  ///
  /// In en, this message translates to:
  /// **'2 to 5'**
  String get groupSize2to5;

  /// No description provided for @groupSize6to15.
  ///
  /// In en, this message translates to:
  /// **'6 to 15'**
  String get groupSize6to15;

  /// No description provided for @groupSize15Plus.
  ///
  /// In en, this message translates to:
  /// **'15+'**
  String get groupSize15Plus;

  /// No description provided for @stateAssam.
  ///
  /// In en, this message translates to:
  /// **'Assam'**
  String get stateAssam;

  /// No description provided for @stateArunachalPradesh.
  ///
  /// In en, this message translates to:
  /// **'Arunachal Pradesh'**
  String get stateArunachalPradesh;

  /// No description provided for @stateManipur.
  ///
  /// In en, this message translates to:
  /// **'Manipur'**
  String get stateManipur;

  /// No description provided for @stateMeghalaya.
  ///
  /// In en, this message translates to:
  /// **'Meghalaya'**
  String get stateMeghalaya;

  /// No description provided for @stateMizoram.
  ///
  /// In en, this message translates to:
  /// **'Mizoram'**
  String get stateMizoram;

  /// No description provided for @stateNagaland.
  ///
  /// In en, this message translates to:
  /// **'Nagaland'**
  String get stateNagaland;

  /// No description provided for @stateSikkim.
  ///
  /// In en, this message translates to:
  /// **'Sikkim'**
  String get stateSikkim;

  /// No description provided for @stateTripura.
  ///
  /// In en, this message translates to:
  /// **'Tripura'**
  String get stateTripura;

  /// No description provided for @districtsNote.
  ///
  /// In en, this message translates to:
  /// **'Districts list needs verification by a local speaker'**
  String get districtsNote;

  /// No description provided for @validationBioTooLong.
  ///
  /// In en, this message translates to:
  /// **'Bio must be 300 characters or less'**
  String get validationBioTooLong;

  /// No description provided for @validationPriceRequired.
  ///
  /// In en, this message translates to:
  /// **'Starting price is required'**
  String get validationPriceRequired;

  /// No description provided for @validationCategoryRequired.
  ///
  /// In en, this message translates to:
  /// **'At least one category is required'**
  String get validationCategoryRequired;

  /// No description provided for @validationDistrictRequired.
  ///
  /// In en, this message translates to:
  /// **'At least one district is required'**
  String get validationDistrictRequired;

  /// No description provided for @validationNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get validationNameRequired;

  /// No description provided for @validationVideoLinkInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid video link format'**
  String get validationVideoLinkInvalid;

  /// No description provided for @addVideoLink.
  ///
  /// In en, this message translates to:
  /// **'Add video link'**
  String get addVideoLink;

  /// No description provided for @removeVideoLink.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeVideoLink;

  /// No description provided for @loadingDistricts.
  ///
  /// In en, this message translates to:
  /// **'Loading districts...'**
  String get loadingDistricts;

  /// No description provided for @districtsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load districts'**
  String get districtsLoadError;

  /// No description provided for @filtersLabel.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filtersLabel;

  /// No description provided for @reviewsLabel.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get reviewsLabel;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Artists'**
  String get homeTitle;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search artists by name'**
  String get searchHint;

  /// No description provided for @searchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchLabel;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterDistrict.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get filterDistrict;

  /// No description provided for @filterCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get filterCategory;

  /// No description provided for @filterGroupSize.
  ///
  /// In en, this message translates to:
  /// **'Group size'**
  String get filterGroupSize;

  /// No description provided for @filterBudget.
  ///
  /// In en, this message translates to:
  /// **'Max budget (Rs.)'**
  String get filterBudget;

  /// No description provided for @budgetHint.
  ///
  /// In en, this message translates to:
  /// **'Max price'**
  String get budgetHint;

  /// No description provided for @loadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get loadMore;

  /// No description provided for @noArtists.
  ///
  /// In en, this message translates to:
  /// **'No artists found'**
  String get noArtists;

  /// No description provided for @offlineEmpty.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Connect to see more artists.'**
  String get offlineEmpty;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @aboutLabel.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutLabel;

  /// No description provided for @priceLabel.
  ///
  /// In en, this message translates to:
  /// **'Starting price'**
  String get priceLabel;

  /// No description provided for @languagesLabel.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get languagesLabel;

  /// No description provided for @videosLabel.
  ///
  /// In en, this message translates to:
  /// **'Videos'**
  String get videosLabel;

  /// No description provided for @reviewsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet'**
  String get reviewsEmpty;

  /// No description provided for @callButton.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get callButton;

  /// No description provided for @whatsappButton.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get whatsappButton;

  /// No description provided for @sendBookingRequest.
  ///
  /// In en, this message translates to:
  /// **'Send booking request'**
  String get sendBookingRequest;

  /// No description provided for @bookingRequestComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Booking requests coming soon'**
  String get bookingRequestComingSoon;

  /// No description provided for @photoCounter.
  ///
  /// In en, this message translates to:
  /// **'{current} of {total}'**
  String photoCounter(Object current, Object total);

  /// No description provided for @verifiedBadge.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verifiedBadge;

  /// No description provided for @ratingFormat.
  ///
  /// In en, this message translates to:
  /// **'{rating} ({count} reviews)'**
  String ratingFormat(Object count, Object rating);

  /// No description provided for @priceStarting.
  ///
  /// In en, this message translates to:
  /// **'Rs. {price}'**
  String priceStarting(Object price);

  /// No description provided for @filterEventDate.
  ///
  /// In en, this message translates to:
  /// **'Event date'**
  String get filterEventDate;

  /// No description provided for @filterEventDateHint.
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get filterEventDateHint;

  /// No description provided for @availabilityUnavailableDates.
  ///
  /// In en, this message translates to:
  /// **'Unavailable dates'**
  String get availabilityUnavailableDates;

  /// No description provided for @availabilityNoUnavailableDates.
  ///
  /// In en, this message translates to:
  /// **'No unavailable dates'**
  String get availabilityNoUnavailableDates;

  /// No description provided for @availabilityLabel.
  ///
  /// In en, this message translates to:
  /// **'Availability'**
  String get availabilityLabel;

  /// No description provided for @availabilityAvailableAllDates.
  ///
  /// In en, this message translates to:
  /// **'Available on all dates'**
  String get availabilityAvailableAllDates;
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
      <String>['as', 'en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'as':
      return AppLocalizationsAs();
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
