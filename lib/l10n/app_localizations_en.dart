// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Local Hire';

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
  String get savedTitle => 'Saved';

  @override
  String get savedEmpty => 'No saved artists yet';

  @override
  String get savedEmptySubtitle =>
      'Explore artists and save your favorites to view them here.';

  @override
  String get favouritesTitle => 'Favourites';

  @override
  String get favouritesEmpty => 'No favourited artists yet';

  @override
  String get favouritesEmptySubtitle =>
      'Heart artists you like to see them here.';

  @override
  String get favouriteAdd => 'Add to favourites';

  @override
  String get favouriteRemove => 'Remove from favourites';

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

  @override
  String get bookingRequestTitle => 'Send Booking Request';

  @override
  String get bookingRequestDateLabel => 'Event Date';

  @override
  String get bookingRequestDateHint => 'Select date';

  @override
  String get bookingRequestEventTypeLabel => 'Event Type';

  @override
  String get bookingRequestEventTypeHint => 'Select event type';

  @override
  String get bookingRequestEventTypeWedding => 'Wedding';

  @override
  String get bookingRequestEventTypeBihu => 'Bihu Function';

  @override
  String get bookingRequestEventTypePuja => 'Puja';

  @override
  String get bookingRequestEventTypeCollegeFest => 'College Fest';

  @override
  String get bookingRequestEventTypePrivateParty => 'Private Party';

  @override
  String get bookingRequestEventTypeOther => 'Other';

  @override
  String get bookingRequestDistrictLabel => 'District';

  @override
  String get bookingRequestDistrictHint => 'Select district';

  @override
  String get bookingRequestLocationLabel => 'Place (village/town)';

  @override
  String get bookingRequestLocationHint => 'Enter village or town name';

  @override
  String get bookingRequestAudienceLabel => 'Approximate Audience Size';

  @override
  String get bookingRequestAudienceHint => 'Enter number';

  @override
  String get bookingRequestNoteLabel => 'Note (optional)';

  @override
  String get bookingRequestNoteHint => 'Any special requirements...';

  @override
  String get bookingRequestPhoneLabel => 'Your Phone (from profile)';

  @override
  String get bookingRequestSubmit => 'Send Request';

  @override
  String get bookingRequestSubmitting => 'Sending...';

  @override
  String get bookingRequestSuccess =>
      'Request sent! The artist will respond soon.';

  @override
  String get bookingRequestWhatsAppOffer =>
      'Also send a WhatsApp message to the artist?';

  @override
  String get bookingRequestWhatsAppButton => 'Open WhatsApp';

  @override
  String get bookingRequestDateUnavailable =>
      'This date is not available for the artist';

  @override
  String get bookingRequestDateAvailable => 'Available';

  @override
  String get bookingRequestToastMessage =>
      'Request saved. It will be sent when you are back online.';

  @override
  String get myBookingsTitle => 'My Bookings';

  @override
  String get myBookingsEmpty =>
      'No bookings yet. Find an artist and send a request!';

  @override
  String get myBookingsStatusPending => 'Pending';

  @override
  String get myBookingsStatusAccepted => 'Accepted';

  @override
  String get myBookingsStatusDeclined => 'Declined';

  @override
  String get myBookingsStatusCounterOffered => 'Counter Offer';

  @override
  String get myBookingsStatusCompleted => 'Completed';

  @override
  String get myBookingsStatusCancelled => 'Cancelled';

  @override
  String get myBookingsDateLabel => 'Event Date';

  @override
  String get myBookingsArtistLabel => 'Artist';

  @override
  String get myBookingsActionCancel => 'Cancel';

  @override
  String get myBookingsActionComplete => 'Mark Completed';

  @override
  String get myBookingsActionAccept => 'Accept Offer';

  @override
  String get myBookingsActionDeclineCounter => 'Decline';

  @override
  String get myBookingsOfferedPrice => 'Offered price';

  @override
  String get myBookingsCancelConfirm => 'Cancel this booking?';

  @override
  String get myBookingsCompleteConfirm => 'Mark this booking as completed?';

  @override
  String get artistRequestsTitle => 'Requests';

  @override
  String get artistRequestsEmpty => 'No booking requests yet.';

  @override
  String get artistRequestsAccept => 'Accept';

  @override
  String get artistRequestsDecline => 'Decline';

  @override
  String get artistRequestsCounter => 'Propose Different Price';

  @override
  String get artistRequestsCounterLabel => 'Your Price (Rs.)';

  @override
  String get artistRequestsCounterHint => 'Enter your price';

  @override
  String get artistRequestsCounterSubmit => 'Send Counter Offer';

  @override
  String get artistRequestsAcceptSuccess =>
      'Booking accepted! Date is now blocked on your calendar.';

  @override
  String get artistRequestsDeclineSuccess => 'Booking declined.';

  @override
  String get artistRequestsCounterSuccess => 'Counter offer sent.';

  @override
  String get artistRequestsCustomerName => 'Customer';

  @override
  String get artistRequestsDateLabel => 'Date';

  @override
  String get artistRequestsEventTypeLabel => 'Event';

  @override
  String get artistRequestsLocationLabel => 'Place';

  @override
  String get artistRequestsAudienceLabel => 'Audience';

  @override
  String get artistRequestsNoteLabel => 'Note';

  @override
  String get bookingErrorInvalidTransition =>
      'This action is not allowed for the current status.';

  @override
  String get bookingErrorDateTaken => 'This date was taken by another booking.';

  @override
  String get bookingErrorCancelledByCustomer =>
      'This request was cancelled by the customer.';

  @override
  String get bookingErrorAlreadyResponded =>
      'You have already responded to this request.';

  @override
  String get bookingActionFailed => 'Action failed. Tap to retry.';

  @override
  String get bookingActionRetry => 'Retry';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get signInWithGoogle => 'Sign in with Google';

  @override
  String get signInSubtitle => 'Continue with Google';

  @override
  String get signInError => 'Sign-in failed. Please try again.';

  @override
  String get roleSelectionTitle => 'Choose your role';

  @override
  String get roleSelectionSubtitle => 'Are you a customer or an artist?';

  @override
  String get roleCustomer => 'Customer';

  @override
  String get roleArtist => 'Artist';

  @override
  String get roleRequired => 'Please select a role';

  @override
  String get nameLabel => 'Name';

  @override
  String get nameHint => 'Enter your name';

  @override
  String get phoneEntryTitle => 'Phone number';

  @override
  String get phoneEntrySubtitle => 'Enter your phone/WhatsApp number';

  @override
  String get phoneLabel => 'Phone number';

  @override
  String get phoneHint => 'e.g. 9876543210';

  @override
  String get phoneError => 'Enter a valid 10-digit phone number';

  @override
  String get phoneSave => 'Save';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsSignOut => 'Sign out';

  @override
  String get settingsSignOutConfirm => 'Are you sure you want to sign out?';

  @override
  String get writeReview => 'Write Review';

  @override
  String get reviewRatingLabel => 'Rating';

  @override
  String get reviewTextHint => 'Share your experience with the artist...';

  @override
  String get reviewSubmitted => 'Review submitted successfully!';

  @override
  String get cancelButton => 'Cancel';

  @override
  String get reportTitle => 'Report profile';

  @override
  String get reportReasonLabel => 'Reason';

  @override
  String get reportReasonHint => 'Choose a reason';

  @override
  String get reportReasonSpam => 'Spam or misleading content';

  @override
  String get reportReasonInappropriate => 'Inappropriate content';

  @override
  String get reportReasonFakeProfile => 'Fake or duplicate profile';

  @override
  String get reportReasonHarassment => 'Harassment or abuse';

  @override
  String get reportReasonWrongArtist => 'Wrong artist';

  @override
  String get reportReasonOther => 'Other';

  @override
  String get reportNoteLabel => 'Note (optional)';

  @override
  String get reportNoteHint => 'Add more detail (up to 200 characters)';

  @override
  String get reportSubmit => 'Submit report';

  @override
  String get reportSubmitted => 'Report submitted. Thank you.';

  @override
  String get reportError => 'Could not submit your report. Please try again.';

  @override
  String get reportReasonRequired => 'Please choose a reason';

  @override
  String get adminTitle => 'Admin';

  @override
  String get adminTabPending => 'Pending verification';

  @override
  String get adminTabReports => 'Reports';

  @override
  String get adminTabHidden => 'Hidden artists';

  @override
  String get adminVerify => 'Verify';

  @override
  String get adminUnverify => 'Unverify';

  @override
  String get adminHide => 'Hide';

  @override
  String get adminUnhide => 'Unhide';

  @override
  String get adminNoPending => 'No artists are waiting for verification.';

  @override
  String get adminNoReports => 'No reports yet.';

  @override
  String get adminNoHidden => 'No hidden artists.';

  @override
  String get adminLoadMore => 'Load more';

  @override
  String get adminLoading => 'Loading...';

  @override
  String get adminError => 'Could not load admin data. Please try again.';

  @override
  String get adminNotAuthorized =>
      'You do not have access to the admin screen.';

  @override
  String get adminActionFailed => 'Action failed. Please try again.';

  @override
  String get adminVerified => 'Verified';

  @override
  String get adminHidden => 'Hidden';

  @override
  String get adminPending => 'Pending verification';

  @override
  String get adminViewArtist => 'View profile';

  @override
  String get adminNote => 'Note';

  @override
  String get adminActionSuccess => 'Action completed.';

  @override
  String get settingsAdmin => 'Admin';

  @override
  String get settingsDeleteAccount => 'Delete my account and data';

  @override
  String get settingsDeleteAccountConfirm =>
      'This will permanently delete your profile, photos, favourites, reports, and your account. Your booking and review records will be kept but your personal details (phone, location, note) will be blanked. This cannot be undone. Continue?';

  @override
  String get settingsDeleteAccountRecentLogin =>
      'Please sign in again before deleting your account.';

  @override
  String get supportTitle => 'Support';

  @override
  String get supportConfiguredSubtitle => 'Chat on WhatsApp';

  @override
  String get supportNotConfigured => 'Not configured yet';

  @override
  String get supportWhatsAppMessage =>
      'Hello, I need help with the Local Hire app.';

  @override
  String get privacyPolicyTitle => 'Privacy policy';

  @override
  String get privacyPolicyNotConfigured => 'Not configured yet';

  @override
  String get appVersionTitle => 'App version';
}
