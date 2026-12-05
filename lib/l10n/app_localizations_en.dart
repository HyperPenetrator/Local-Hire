// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Dhulia';

  @override
  String get chooseLanguage => 'Choose your language';

  @override
  String get continueButton => 'Continue';

  @override
  String get languageAssamese => 'Assamese';

  @override
  String get languageHindi => 'Hindi';

  @override
  String get languageEnglish => 'English';

  @override
  String get offlineBanner => 'You are offline';

  @override
  String get backOnline => 'Back online';

  @override
  String get offlineBannerMessage =>
      'Offline. Your changes will be sent when you reconnect.';

  @override
  String get backOnlineMessage => 'Back online. Syncing…';

  @override
  String get syncStatePending => 'Pending sync';

  @override
  String get syncStateSyncing => 'Syncing…';

  @override
  String get syncStateFailed => 'Failed';

  @override
  String get syncStateSynced => 'Synced';

  @override
  String get errorNetwork => 'Network error. Please check your connection.';

  @override
  String get errorPermissionDenied => 'Permission denied.';

  @override
  String get errorResourceExhausted =>
      'Busy right now, please try again later.';

  @override
  String get errorNotFound => 'Not found.';

  @override
  String get errorUnknown => 'Something went wrong. Please try again.';

  @override
  String get lastUpdatedLabel => 'Last updated:';

  @override
  String get photoAdd => 'Add photo';

  @override
  String get photoDelete => 'Delete';

  @override
  String get photoReorder => 'Drag to reorder';

  @override
  String get photoCover => 'Cover';

  @override
  String get photoMaxLimit => 'Maximum 4 photos allowed';

  @override
  String get photoCompressFailed =>
      'Could not compress photo. Please choose a smaller image.';

  @override
  String get photoExifStripped => 'Location data removed from photo';

  @override
  String get photoSaveError => 'Failed to save photo. Tap to retry.';

  @override
  String get photoDeleteConfirm => 'Delete this photo?';

  @override
  String get photoDeleteCoverConfirm =>
      'This is the cover photo. The next photo will become the cover.';

  @override
  String get editProfileTitle => 'Edit Profile';

  @override
  String get saveProfile => 'Save';

  @override
  String get profileNameLabel => 'Name or troupe name';

  @override
  String get profileNameHint => 'Enter your name or troupe name';

  @override
  String get profileCategoryLabel => 'Category';

  @override
  String get profileCategoryHint => 'Select one or more categories';

  @override
  String get profileGroupSizeLabel => 'Group size';

  @override
  String get profileGroupSizeHint => 'Select group size';

  @override
  String get profileDistrictsLabel => 'Districts served';

  @override
  String get profileDistrictsHint => 'Select districts you serve';

  @override
  String get profilePriceFromLabel => 'Starting price (Rs.)';

  @override
  String get profilePriceFromHint => 'Enter starting price';

  @override
  String get profilePriceNoteLabel => 'Price note';

  @override
  String get profilePriceNoteHint => 'e.g. per event, within 50 km';

  @override
  String get profileLanguagesLabel => 'Languages performed in';

  @override
  String get profileLanguagesHint => 'Enter languages (comma separated)';

  @override
  String get profileBioLabel => 'Short bio';

  @override
  String get profileBioHint =>
      'Tell customers about yourself (max 300 characters)';

  @override
  String profileBioCharCount(Object count) {
    return '$count/300';
  }

  @override
  String get profileVideoLinksLabel => 'Video links';

  @override
  String get profileVideoLinksHint =>
      'Add up to 3 YouTube/Instagram/Facebook links';

  @override
  String get profileVideoLinkHint =>
      'https://youtube.com/... or https://instagram.com/...';

  @override
  String get profileVideoLinkError =>
      'Only https links to youtube.com, youtu.be, instagram.com, or facebook.com are allowed';

  @override
  String get profileVideoLinksMaxError => 'Maximum 3 video links allowed';

  @override
  String get profilePhoneLabel => 'Phone number';

  @override
  String get profilePhoneHint => 'Enter your phone number';

  @override
  String get profilePhoneWarning => 'Customers will see this on your profile';

  @override
  String get profileWhatsAppLabel => 'WhatsApp number';

  @override
  String get profileWhatsAppHint => 'Enter your WhatsApp number';

  @override
  String get profileWhatsAppWarning =>
      'Customers will see this on your profile';

  @override
  String get profileSaveSuccess => 'Profile saved';

  @override
  String get profileSaveError => 'Failed to save profile';

  @override
  String get profileCompletenessTitle => 'Profile completeness';

  @override
  String get profileCompletenessComplete => 'Your profile is complete!';

  @override
  String get profileCompletenessIncomplete =>
      'Complete your profile to get more bookings';

  @override
  String profileCompletenessMissing(Object fields) {
    return 'Missing: $fields';
  }

  @override
  String get categoryBihuDancer => 'Bihu dancer';

  @override
  String get categoryDhulia => 'Dhulia';

  @override
  String get categoryDhol => 'Dhol';

  @override
  String get categoryPepaPlayer => 'Pepa player';

  @override
  String get categoryGogona => 'Gogona';

  @override
  String get categoryToka => 'Toka';

  @override
  String get categoryBihuTroupe => 'Bihu troupe';

  @override
  String get categoryBand => 'Band';

  @override
  String get categoryOther => 'Other';

  @override
  String get groupSizeSolo => 'Solo';

  @override
  String get groupSize2to5 => '2 to 5';

  @override
  String get groupSize6to15 => '6 to 15';

  @override
  String get groupSize15Plus => '15+';

  @override
  String get stateAssam => 'Assam';

  @override
  String get stateArunachalPradesh => 'Arunachal Pradesh';

  @override
  String get stateManipur => 'Manipur';

  @override
  String get stateMeghalaya => 'Meghalaya';

  @override
  String get stateMizoram => 'Mizoram';

  @override
  String get stateNagaland => 'Nagaland';

  @override
  String get stateSikkim => 'Sikkim';

  @override
  String get stateTripura => 'Tripura';

  @override
  String get districtsNote =>
      'Districts list needs verification by a local speaker';

  @override
  String get validationBioTooLong => 'Bio must be 300 characters or less';

  @override
  String get validationPriceRequired => 'Starting price is required';

  @override
  String get validationCategoryRequired => 'At least one category is required';

  @override
  String get validationDistrictRequired => 'At least one district is required';

  @override
  String get validationNameRequired => 'Name is required';

  @override
  String get validationVideoLinkInvalid => 'Invalid video link format';

  @override
  String get addVideoLink => 'Add video link';

  @override
  String get removeVideoLink => 'Remove';

  @override
  String get loadingDistricts => 'Loading districts...';

  @override
  String get districtsLoadError => 'Failed to load districts';

  @override
  String get filtersLabel => 'Filters';

  @override
  String get reviewsLabel => 'Reviews';

  @override
  String get homeTitle => 'Artists';

  @override
  String get searchHint => 'Search artists by name';

  @override
  String get searchLabel => 'Search';

  @override
  String get filterAll => 'All';

  @override
  String get filterDistrict => 'District';

  @override
  String get filterCategory => 'Category';

  @override
  String get filterGroupSize => 'Group size';

  @override
  String get filterBudget => 'Max budget (Rs.)';

  @override
  String get budgetHint => 'Max price';

  @override
  String get loadMore => 'Load more';

  @override
  String get noArtists => 'No artists found';

  @override
  String get offlineEmpty => 'You\'re offline. Connect to see more artists.';

  @override
  String get retry => 'Retry';

  @override
  String get aboutLabel => 'About';

  @override
  String get priceLabel => 'Starting price';

  @override
  String get languagesLabel => 'Languages';

  @override
  String get videosLabel => 'Videos';

  @override
  String get reviewsEmpty => 'No reviews yet';

  @override
  String get callButton => 'Call';

  @override
  String get whatsappButton => 'WhatsApp';

  @override
  String get sendBookingRequest => 'Send booking request';

  @override
  String get bookingRequestComingSoon => 'Booking requests coming soon';

  @override
  String photoCounter(Object current, Object total) {
    return '$current of $total';
  }

  @override
  String get verifiedBadge => 'Verified';

  @override
  String ratingFormat(Object count, Object rating) {
    return '$rating ($count reviews)';
  }

  @override
  String priceStarting(Object price) {
    return 'Rs. $price';
  }

  @override
  String get filterEventDate => 'Event date';

  @override
  String get filterEventDateHint => 'Select date';

  @override
  String get availabilityUnavailableDates => 'Unavailable dates';

  @override
  String get availabilityNoUnavailableDates => 'No unavailable dates';

  @override
  String get availabilityLabel => 'Availability';

  @override
  String get availabilityAvailableAllDates => 'Available on all dates';
}
