// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appName => 'Dhulia';

  @override
  String get chooseLanguage => 'Apni bhasha chunein';

  @override
  String get continueButton => 'Jari rakhein';

  @override
  String get languageAssamese => 'Asamiya';

  @override
  String get languageHindi => 'Hindi';

  @override
  String get languageEnglish => 'English';

  @override
  String get offlineBanner => 'Aap offline hain';

  @override
  String get backOnline => 'Wapas online';

  @override
  String get offlineBannerMessage =>
      'Offline. Aapke badlav phir se connect hone par bheje jayenge.';

  @override
  String get backOnlineMessage => 'Wapas online. Sync ho raha hai…';

  @override
  String get syncStatePending => 'Sync pratiksharat';

  @override
  String get syncStateSyncing => 'Sync ho raha hai…';

  @override
  String get syncStateFailed => 'Viphal';

  @override
  String get syncStateSynced => 'Sync ho gaya';

  @override
  String get errorNetwork =>
      'Network truti. Kripya apna connection check karein.';

  @override
  String get errorPermissionDenied => 'Anumati asweekrit.';

  @override
  String get errorResourceExhausted =>
      'Server vyast hai, kripya baad mein punah prayas karein.';

  @override
  String get errorNotFound => 'Nahi mila.';

  @override
  String get errorUnknown => 'Kuch galat ho gaya. Kripya punah prayas karein.';

  @override
  String get lastUpdatedLabel => 'Antim update:';

  @override
  String get photoAdd => 'Photo jodein';

  @override
  String get photoDelete => 'Hataein';

  @override
  String get photoReorder => 'Kram badalne ke liye khinchein';

  @override
  String get photoCover => 'Cover';

  @override
  String get photoMaxLimit => 'Adhikta 4 photo anumati hain';

  @override
  String get photoCompressFailed =>
      'Photo ko compress nahi kiya ja saka. Kripya chhoti image chunein.';

  @override
  String get photoExifStripped => 'Photo se sthan data hata diya gaya';

  @override
  String get photoSaveError =>
      'Photo save karne mein viphal. Punah prayas karne ke liye tap karein.';

  @override
  String get photoDeleteConfirm => 'Is photo ko hataein?';

  @override
  String get photoDeleteCoverConfirm =>
      'Yeh cover photo hai. Agli photo cover ban jayegi.';

  @override
  String get editProfileTitle => 'Profile sampadit karein';

  @override
  String get saveProfile => 'Save karein';

  @override
  String get profileNameLabel => 'Nam ya dal ka nam';

  @override
  String get profileNameHint => 'Apna ya apne dal ka nam darj karein';

  @override
  String get profileCategoryLabel => 'Shreni';

  @override
  String get profileCategoryHint => 'Ek ya adhik shreniyan chunein';

  @override
  String get profileGroupSizeLabel => 'Samuh ka aakar';

  @override
  String get profileGroupSizeHint => 'Samuh ka aakar chunein';

  @override
  String get profileDistrictsLabel => 'Seva kshetra (jile)';

  @override
  String get profileDistrictsHint =>
      'Aap jin jilon mein seva dete hain unhe chunein';

  @override
  String get profilePriceFromLabel => 'Shuruati keemat (Rs.)';

  @override
  String get profilePriceFromHint => 'Shuruati keemat darj karein';

  @override
  String get profilePriceNoteLabel => 'Keemat note';

  @override
  String get profilePriceNoteHint => 'Udaharan: prati ayojan, 50 km ke andar';

  @override
  String get profileLanguagesLabel => 'Pradarshan ki bhashayein';

  @override
  String get profileLanguagesHint =>
      'Bhashayein darj karein (comma se alag karein)';

  @override
  String get profileBioLabel => 'Sankshipt jivani';

  @override
  String get profileBioHint =>
      'Graahkon ko apne baare mein batayein (adhiktam 300 varn)';

  @override
  String profileBioCharCount(Object count) {
    return '$count/300';
  }

  @override
  String get profileVideoLinksLabel => 'Video link';

  @override
  String get profileVideoLinksHint =>
      'Adhiktam 3 YouTube/Instagram/Facebook link jodein';

  @override
  String get profileVideoLinkHint =>
      'https://youtube.com/... ya https://instagram.com/...';

  @override
  String get profileVideoLinkError =>
      'Kewal youtube.com, youtu.be, instagram.com, ya facebook.com ke https link anumati hain';

  @override
  String get profileVideoLinksMaxError => 'Adhiktam 3 video link anumati hain';

  @override
  String get profilePhoneLabel => 'Phone number';

  @override
  String get profilePhoneHint => 'Apna phone number darj karein';

  @override
  String get profilePhoneWarning => 'Graahak yeh aapki profile par dekhenge';

  @override
  String get profileWhatsAppLabel => 'WhatsApp number';

  @override
  String get profileWhatsAppHint => 'Apna WhatsApp number darj karein';

  @override
  String get profileWhatsAppWarning => 'Graahak yeh aapki profile par dekhenge';

  @override
  String get profileSaveSuccess => 'Profile save ho gayi';

  @override
  String get profileSaveError => 'Profile save karne mein viphal';

  @override
  String get profileCompletenessTitle => 'Profile purnata';

  @override
  String get profileCompletenessComplete => 'Aapki profile purna hai!';

  @override
  String get profileCompletenessIncomplete =>
      'Adhik booking paane ke liye apni profile purna karein';

  @override
  String profileCompletenessMissing(Object fields) {
    return 'Anuplabdh: $fields';
  }

  @override
  String get categoryBihuDancer => 'Bihu nartak';

  @override
  String get categoryDhulia => 'Dhulia';

  @override
  String get categoryDhol => 'Dhol';

  @override
  String get categoryPepaPlayer => 'Pepa vadak';

  @override
  String get categoryGogona => 'Gogona';

  @override
  String get categoryToka => 'Toka';

  @override
  String get categoryBihuTroupe => 'Bihu dal';

  @override
  String get categoryBand => 'Band';

  @override
  String get categoryOther => 'Any';

  @override
  String get groupSizeSolo => 'Ekal';

  @override
  String get groupSize2to5 => '2 se 5';

  @override
  String get groupSize6to15 => '6 se 15';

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
      'Jilon ki suchi ko sthaniya vakta dwara satyapit karne ki avashyakta hai';

  @override
  String get validationBioTooLong => 'Jivani 300 varnon se adhik nahi ho sakti';

  @override
  String get validationPriceRequired => 'Shuruati keemat aavashyak hai';

  @override
  String get validationCategoryRequired => 'Kam se kam ek shreni aavashyak hai';

  @override
  String get validationDistrictRequired => 'Kam se kam ek jila aavashyak hai';

  @override
  String get validationNameRequired => 'Nam aavashyak hai';

  @override
  String get validationVideoLinkInvalid => 'Amanya video link format';

  @override
  String get addVideoLink => 'Video link jodein';

  @override
  String get removeVideoLink => 'Hataein';

  @override
  String get loadingDistricts => 'Jile load ho rahe hain...';

  @override
  String get districtsLoadError => 'Jile load karne mein viphal';

  @override
  String get filtersLabel => 'Filter';

  @override
  String get reviewsLabel => 'Samikshayein';

  @override
  String get homeTitle => 'Kalaakar';

  @override
  String get searchHint => 'Naam dwara kalaakar khojein';

  @override
  String get searchLabel => 'Khojein';

  @override
  String get filterAll => 'Sab';

  @override
  String get filterDistrict => 'Jila';

  @override
  String get filterCategory => 'Shreni';

  @override
  String get filterGroupSize => 'Samuh ka aakar';

  @override
  String get filterBudget => 'Adhiktam budget (Rs.)';

  @override
  String get budgetHint => 'Adhiktam keemat';

  @override
  String get loadMore => 'Aur load karein';

  @override
  String get noArtists => 'Koi kalaakar nahi';

  @override
  String get offlineEmpty =>
      'Aap offline hain. Zyada kalaakar dekhne ke liye phir se connect karein.';

  @override
  String get retry => 'Punah prayas karein';

  @override
  String get aboutLabel => 'Baare mein';

  @override
  String get priceLabel => 'Shuruati keemat';

  @override
  String get languagesLabel => 'Bhashayein';

  @override
  String get videosLabel => 'Videos';

  @override
  String get reviewsEmpty => 'Koi review nahi';

  @override
  String get callButton => 'Call karein';

  @override
  String get whatsappButton => 'WhatsApp';

  @override
  String get sendBookingRequest => 'Booking anuroop bhejein';

  @override
  String get bookingRequestComingSoon => 'Booking anuroop jaldi aa raha hai';

  @override
  String photoCounter(Object current, Object total) {
    return '$current of $total';
  }

  @override
  String get verifiedBadge => 'Satyaapit';

  @override
  String ratingFormat(Object count, Object rating) {
    return '$rating ($count review)';
  }

  @override
  String priceStarting(Object price) {
    return 'Rs. $price';
  }

  @override
  String get filterEventDate => 'Ivrent tareekh';

  @override
  String get filterEventDateHint => 'Tareekh chunein';

  @override
  String get availabilityUnavailableDates => 'Anupalabdh tareekhein';

  @override
  String get availabilityNoUnavailableDates => 'Koi anupalabdh tareekh nahi';

  @override
  String get availabilityLabel => 'Uplabdhata';

  @override
  String get availabilityAvailableAllDates => 'Sabhi tareekhon mein uplabdh';

  @override
  String get bookingRequestTitle => 'Booking Anuroop Bhejein';

  @override
  String get bookingRequestDateLabel => 'Ivrent Ki Tareekh';

  @override
  String get bookingRequestDateHint => 'Tareekh chunein';

  @override
  String get bookingRequestEventTypeLabel => 'Ivrent Ka Prakar';

  @override
  String get bookingRequestEventTypeHint => 'Ivrent ka prakar chunein';

  @override
  String get bookingRequestEventTypeWedding => 'Shaadi';

  @override
  String get bookingRequestEventTypeBihu => 'Bihu Karyakram';

  @override
  String get bookingRequestEventTypePuja => 'Puja';

  @override
  String get bookingRequestEventTypeCollegeFest => 'College Fest';

  @override
  String get bookingRequestEventTypePrivateParty => 'Niji Party';

  @override
  String get bookingRequestEventTypeOther => 'Any';

  @override
  String get bookingRequestDistrictLabel => 'Jila';

  @override
  String get bookingRequestDistrictHint => 'Jila chunein';

  @override
  String get bookingRequestLocationLabel => 'Sthaan (gaon/shehar)';

  @override
  String get bookingRequestLocationHint => 'Gaon ya shehar ka naam darj karein';

  @override
  String get bookingRequestAudienceLabel => 'Anumanit Darshak Sankhya';

  @override
  String get bookingRequestAudienceHint => 'Sankhya darj karein';

  @override
  String get bookingRequestNoteLabel => 'Note (vaikalpik)';

  @override
  String get bookingRequestNoteHint => 'Koi vishesh aavashyakta...';

  @override
  String get bookingRequestPhoneLabel => 'Aapka Phone (profile se)';

  @override
  String get bookingRequestSubmit => 'Anuroop Bhejein';

  @override
  String get bookingRequestSubmitting => 'Bhej rahe hain...';

  @override
  String get bookingRequestSuccess =>
      'Anuroop bhej diya gaya! Kalaakar jaldi jawab denge.';

  @override
  String get bookingRequestWhatsAppOffer =>
      'Kya kalaakar ko WhatsApp message bhi bhejna chahte hain?';

  @override
  String get bookingRequestWhatsAppButton => 'WhatsApp Kholein';

  @override
  String get bookingRequestDateUnavailable =>
      'Yeh tareekh kalaakar ke liye uplabdh nahi hai';

  @override
  String get myBookingsTitle => 'Mere Bookings';

  @override
  String get myBookingsEmpty =>
      'Koi booking nahi. Ek kalaakar dhoondhein aur anuroop bhejein!';

  @override
  String get myBookingsStatusPending => 'Pratiksharat';

  @override
  String get myBookingsStatusAccepted => 'Sweekrit';

  @override
  String get myBookingsStatusDeclined => 'Asweekrit';

  @override
  String get myBookingsStatusCounterOffered => 'Counter Offer';

  @override
  String get myBookingsStatusCompleted => 'Purna';

  @override
  String get myBookingsStatusCancelled => 'Raddh';

  @override
  String get myBookingsDateLabel => 'Ivrent Ki Tareekh';

  @override
  String get myBookingsArtistLabel => 'Kalaakar';

  @override
  String get myBookingsActionCancel => 'Raddh Karein';

  @override
  String get myBookingsActionComplete => 'Purna Chinhit Karein';

  @override
  String get myBookingsCancelConfirm =>
      'Kya aap is booking ko raddh karna chahte hain?';

  @override
  String get myBookingsCompleteConfirm =>
      'Kya aap is booking ko purna chinhit karna chahte hain?';

  @override
  String get artistRequestsTitle => 'Anuroop';

  @override
  String get artistRequestsEmpty => 'Koi booking anuroop nahi.';

  @override
  String get artistRequestsAccept => 'Sweekar Karein';

  @override
  String get artistRequestsDecline => 'Asweekar Karein';

  @override
  String get artistRequestsCounter => 'Alag Keemat Prastavit Karein';

  @override
  String get artistRequestsCounterLabel => 'Aapki Keemat (Rs.)';

  @override
  String get artistRequestsCounterHint => 'Keemat darj karein';

  @override
  String get artistRequestsCounterSubmit => 'Counter Offer Bhejein';

  @override
  String get artistRequestsAcceptSuccess =>
      'Booking sweekrit! Tareekh ab aapke calendar par block hai.';

  @override
  String get artistRequestsDeclineSuccess => 'Booking asweekrit.';

  @override
  String get artistRequestsCounterSuccess => 'Counter offer bhej diya gaya.';

  @override
  String get artistRequestsCustomerName => 'Graahak';

  @override
  String get artistRequestsDateLabel => 'Tareekh';

  @override
  String get artistRequestsEventTypeLabel => 'Ivrent';

  @override
  String get artistRequestsLocationLabel => 'Sthaan';

  @override
  String get artistRequestsAudienceLabel => 'Darshak';

  @override
  String get artistRequestsNoteLabel => 'Note';

  @override
  String get bookingErrorInvalidTransition =>
      'Ye karyavahi bartaman status ke liye anumati nahi hai.';

  @override
  String get bookingErrorDateTaken =>
      'Ye tareekh anya booking dwara le li gayi hai.';

  @override
  String get bookingErrorCancelledByCustomer =>
      'Ye anuroop graahak dwara raddh kiya gaya tha.';

  @override
  String get bookingErrorAlreadyResponded =>
      'Aap is anuroop ka jawab pehle hi de chuke hain.';

  @override
  String get bookingActionFailed =>
      'Karyavahi viphal. Punah prayas karne ke liye tap karein.';

  @override
  String get bookingActionRetry => 'Punah Prayas Karein';

  @override
  String get signInTitle => 'Sign in karein';

  @override
  String get signInWithGoogle => 'Google se sign in karein';

  @override
  String get signInSubtitle => 'Google ke saath jari rakhein';

  @override
  String get signInError =>
      'Sign in mein vifalta hui. Kripya punah prayas karein.';

  @override
  String get roleSelectionTitle => 'Apni bhumika chunein';

  @override
  String get roleSelectionSubtitle => 'Aap grahak hain ya kalakar?';

  @override
  String get roleCustomer => 'Grahak';

  @override
  String get roleArtist => 'Kalakar';

  @override
  String get nameLabel => 'Nam';

  @override
  String get nameHint => 'Apna nam darj karein';

  @override
  String get phoneEntryTitle => 'Phone number';

  @override
  String get phoneEntrySubtitle => 'Apna phone/WhatsApp number darj karein';

  @override
  String get phoneLabel => 'Phone number';

  @override
  String get phoneHint => 'udaharan: 9876543210';

  @override
  String get phoneError => 'Ek manya 10 ank ka phone number darj karein';

  @override
  String get phoneSave => 'Save karein';

  @override
  String get settingsTitle => 'Setein';

  @override
  String get settingsLanguage => 'Bhasha';

  @override
  String get settingsSignOut => 'Sign out karein';

  @override
  String get settingsSignOutConfirm => 'Kya aap sign out karna chahte hain?';
}
