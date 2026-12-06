// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Assamese (`as`).
class AppLocalizationsAs extends AppLocalizations {
  AppLocalizationsAs([String locale = 'as']) : super(locale);

  @override
  String get appName => 'Dhulia';

  @override
  String get chooseLanguage => 'Apunar bhasha bachani korok';

  @override
  String get continueButton => 'Agobadha';

  @override
  String get languageAssamese => 'Asomiya';

  @override
  String get languageHindi => 'Hindi';

  @override
  String get languageEnglish => 'English';

  @override
  String get offlineBanner => 'Apuni offline ah';

  @override
  String get backOnline => 'Punor online';

  @override
  String get offlineBannerMessage =>
      'Offline. Apunar paribartan somuh apuni pothi online hole prerit hob.';

  @override
  String get backOnlineMessage => 'Punor online. Sync kori ase…';

  @override
  String get syncStatePending => 'Sync apekhay';

  @override
  String get syncStateSyncing => 'Sync kori ase…';

  @override
  String get syncStateFailed => 'Biphal';

  @override
  String get syncStateSynced => 'Sync hoi goise';

  @override
  String get errorNetwork =>
      'Network truti. Anugroho kori apunar sangyog check korok.';

  @override
  String get errorPermissionDenied => 'Anumati aswikrito.';

  @override
  String get errorResourceExhausted =>
      'Server byasta. Anugroho kori sityo por prayas korok.';

  @override
  String get errorNotFound => 'Nokol.';

  @override
  String get errorUnknown =>
      'Ekta ajana truti hol. Anugroho kori punoraye prayas korok.';

  @override
  String get lastUpdatedLabel => 'Sesh update:';

  @override
  String get photoAdd => 'Chobi jog korok';

  @override
  String get photoDelete => 'Muchok';

  @override
  String get photoReorder => 'Krom bodolibo loi tanok';

  @override
  String get photoCover => 'Cover';

  @override
  String get photoMaxLimit => 'Sarboccho 4 ti chobi anumodito';

  @override
  String get photoCompressFailed =>
      'Chobi compress koribo nowarilo. Anugroho kori ksudra chobi bachoni korok.';

  @override
  String get photoExifStripped => 'Chobir pora sthan tathya apasaron kori ase';

  @override
  String get photoSaveError =>
      'Chobi save koribo nowarilo. Punoraye prayas koriboi tap korok.';

  @override
  String get photoDeleteConfirm => 'Ei chobita muchabo?';

  @override
  String get photoDeleteCoverConfirm =>
      'Ei cover chobi. Agomi chobita cover hob.';

  @override
  String get editProfileTitle => 'Profile sampadana korok';

  @override
  String get saveProfile => 'Save korok';

  @override
  String get profileNameLabel => 'Nam ba doler nam';

  @override
  String get profileNameHint => 'Apunar nam ba doler nam likhok';

  @override
  String get profileCategoryLabel => 'Sreni';

  @override
  String get profileCategoryHint => 'Ekbidh adhik sreni bachoni korok';

  @override
  String get profileGroupSizeLabel => 'Doler akar';

  @override
  String get profileGroupSizeHint => 'Doler akar bachoni korok';

  @override
  String get profileDistrictsLabel => 'Seva pradhan kora zilasmah';

  @override
  String get profileDistrictsHint =>
      'Apuni jizilasmahot seva dio tabele bachoni korok';

  @override
  String get profilePriceFromLabel => 'Arambhik dam (Rs.)';

  @override
  String get profilePriceFromHint => 'Arambhik dam likhok';

  @override
  String get profilePriceNoteLabel => 'Damor note';

  @override
  String get profilePriceNoteHint => 'Udaharan: proti anusthan, 50 km.tak';

  @override
  String get profileLanguagesLabel => 'Abhinoy kora bhashasmah';

  @override
  String get profileLanguagesHint =>
      'Bhashasmah likhok (koma diye prithok korok)';

  @override
  String get profileBioLabel => 'Sankhipto biography';

  @override
  String get profileBioHint =>
      'Grahek apunar bisayot kotha koba (sarboccho 300 okhor)';

  @override
  String profileBioCharCount(Object count) {
    return '$count/300';
  }

  @override
  String get profileVideoLinksLabel => 'Video linksmah';

  @override
  String get profileVideoLinksHint =>
      '3 ta parjont YouTube/Instagram/Facebook link jog korok';

  @override
  String get profileVideoLinkHint =>
      'https://youtube.com/... ba https://instagram.com/...';

  @override
  String get profileVideoLinkError =>
      'Shudhumatre youtube.com, youtu.be, instagram.com, ba facebook.comor https link anumodito';

  @override
  String get profileVideoLinksMaxError => 'Sarboccho 3 ti video link anumodito';

  @override
  String get profilePhoneLabel => 'Phone nombor';

  @override
  String get profilePhoneHint => 'Apunar phone nombor likhok';

  @override
  String get profilePhoneWarning => 'Grahek ei nombor apunar profileot dekhib';

  @override
  String get profileWhatsAppLabel => 'WhatsApp nombor';

  @override
  String get profileWhatsAppHint => 'Apunar WhatsApp nombor likhok';

  @override
  String get profileWhatsAppWarning =>
      'Grahek ei nombor apunar profileot dekhib';

  @override
  String get profileSaveSuccess => 'Profile save hoi goise';

  @override
  String get profileSaveError => 'Profile save koribo nowarilo';

  @override
  String get profileCompletenessTitle => 'Profile purnota';

  @override
  String get profileCompletenessComplete => 'Apunar profile purno!';

  @override
  String get profileCompletenessIncomplete =>
      'Apunar profile purno korok aru adhik booking pabo';

  @override
  String profileCompletenessMissing(Object fields) {
    return 'Abhab: $fields';
  }

  @override
  String get categoryBihuDancer => 'Bihu nritya shilpi';

  @override
  String get categoryDhulia => 'Dhulia';

  @override
  String get categoryDhol => 'Dhol';

  @override
  String get categoryPepaPlayer => 'Pepa badok';

  @override
  String get categoryGogona => 'Gogona';

  @override
  String get categoryToka => 'Toka';

  @override
  String get categoryBihuTroupe => 'Bihu dol';

  @override
  String get categoryBand => 'Band';

  @override
  String get categoryOther => 'Onayanya';

  @override
  String get groupSizeSolo => 'Ejon';

  @override
  String get groupSize2to5 => '2 dekhi 5';

  @override
  String get groupSize6to15 => '6 dekhi 15';

  @override
  String get groupSize15Plus => '15+';

  @override
  String get stateAssam => 'Asom';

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
      'Zila talikato sthaniya bhashabhasir dwara jachai korib lagibo';

  @override
  String get validationBioTooLong => 'Biography 300 okhoror adhik nohob';

  @override
  String get validationPriceRequired => 'Arambhik dam prayojon';

  @override
  String get validationCategoryRequired => 'Kom-t-kom ekta sreni prayojon';

  @override
  String get validationDistrictRequired => 'Kom-t-kom ekta zila prayojon';

  @override
  String get validationNameRequired => 'Nam prayojon';

  @override
  String get validationVideoLinkInvalid => 'Video linkor akar amanya';

  @override
  String get addVideoLink => 'Video link jog korok';

  @override
  String get removeVideoLink => 'Muchok';

  @override
  String get loadingDistricts => 'Zilasmah load kori ase...';

  @override
  String get districtsLoadError => 'Zilasmah load koribo nowarilo';

  @override
  String get filtersLabel => 'Phatiruk';

  @override
  String get reviewsLabel => 'Samikshya';

  @override
  String get homeTitle => 'Shilpisamuh';

  @override
  String get searchHint => 'Nam diye shilpi khojun';

  @override
  String get searchLabel => 'Khojun';

  @override
  String get filterAll => 'Sokol';

  @override
  String get filterDistrict => 'Jila';

  @override
  String get filterCategory => 'Sreni';

  @override
  String get filterGroupSize => 'Doler akar';

  @override
  String get filterBudget => 'Sorbocco budget (Rs.)';

  @override
  String get budgetHint => 'Sorbocco dam';

  @override
  String get loadMore => 'Aar load korun';

  @override
  String get noArtists => 'Konno shilpi nei';

  @override
  String get offlineEmpty =>
      'Apuni offline achun. Adhik shilpi dekhibar zoloy songyog korun.';

  @override
  String get retry => 'Punoraye chesta korun';

  @override
  String get aboutLabel => 'Byapti';

  @override
  String get priceLabel => 'Arambhik dam';

  @override
  String get languagesLabel => 'Bhashasamuh';

  @override
  String get videosLabel => 'Video';

  @override
  String get reviewsEmpty => 'Konno review nei';

  @override
  String get callButton => 'Call korun';

  @override
  String get whatsappButton => 'WhatsApp';

  @override
  String get sendBookingRequest => 'Booking onurudh pathaou';

  @override
  String get bookingRequestComingSoon => 'Booking onurudh shiroi asbe';

  @override
  String photoCounter(Object current, Object total) {
    return '$current of $total';
  }

  @override
  String get verifiedBadge => 'Jachai kora';

  @override
  String ratingFormat(Object count, Object rating) {
    return '$rating ($count review)';
  }

  @override
  String priceStarting(Object price) {
    return 'Rs. $price';
  }

  @override
  String get filterEventDate => 'Ghotonar tarik';

  @override
  String get filterEventDateHint => 'Tarik bachun';

  @override
  String get availabilityUnavailableDates => 'Anupolobdha tarik';

  @override
  String get availabilityNoUnavailableDates => 'Konno anupolobdha tarik nei';

  @override
  String get availabilityLabel => 'Upolobdhotarun';

  @override
  String get availabilityAvailableAllDates => 'Sokol tarikot upolobdha';

  @override
  String get bookingRequestTitle => 'Booking Onurudh Pathaou';

  @override
  String get bookingRequestDateLabel => 'Ghotonar Tarik';

  @override
  String get bookingRequestDateHint => 'Tarik bachun';

  @override
  String get bookingRequestEventTypeLabel => 'Ghotonar Prakar';

  @override
  String get bookingRequestEventTypeHint => 'Ghotonar prakar bachun';

  @override
  String get bookingRequestEventTypeWedding => 'Bibah';

  @override
  String get bookingRequestEventTypeBihu => 'Bihu Anusthan';

  @override
  String get bookingRequestEventTypePuja => 'Puja';

  @override
  String get bookingRequestEventTypeCollegeFest => 'College Fest';

  @override
  String get bookingRequestEventTypePrivateParty => 'Nijor Party';

  @override
  String get bookingRequestEventTypeOther => 'Onayanya';

  @override
  String get bookingRequestDistrictLabel => 'Zila';

  @override
  String get bookingRequestDistrictHint => 'Zila bachun';

  @override
  String get bookingRequestLocationLabel => 'Sthan (gaon/sohor)';

  @override
  String get bookingRequestLocationHint => 'Gaon ba sohoror nam likhok';

  @override
  String get bookingRequestAudienceLabel => 'Sankhipto Srotajog';

  @override
  String get bookingRequestAudienceHint => 'Sankhya likhok';

  @override
  String get bookingRequestNoteLabel => 'Note (baikalpik)';

  @override
  String get bookingRequestNoteHint => 'Kono bishesh dorkar...';

  @override
  String get bookingRequestPhoneLabel => 'Apunar Phone (profile theke)';

  @override
  String get bookingRequestSubmit => 'Onurudh Pathaou';

  @override
  String get bookingRequestSubmitting => 'Pathaise...';

  @override
  String get bookingRequestSuccess => 'Onurudh pathaise! Shilpita jawab dibek.';

  @override
  String get bookingRequestWhatsAppOffer =>
      'Shilpiloi WhatsApp message pathaibo?';

  @override
  String get bookingRequestWhatsAppButton => 'WhatsApp Khulok';

  @override
  String get bookingRequestDateUnavailable =>
      'Ei tarik shilpiloi upolobdha nohoi';

  @override
  String get myBookingsTitle => 'Mor Booking';

  @override
  String get myBookingsEmpty =>
      'Konno booking nei. Shilpi khuji onurudh pathaou!';

  @override
  String get myBookingsStatusPending => 'Apekshat';

  @override
  String get myBookingsStatusAccepted => 'Angikar Kora';

  @override
  String get myBookingsStatusDeclined => 'Aswikar Kora';

  @override
  String get myBookingsStatusCounterOffered => 'Uttar Dam';

  @override
  String get myBookingsStatusCompleted => 'Purna';

  @override
  String get myBookingsStatusCancelled => 'Raddho';

  @override
  String get myBookingsDateLabel => 'Ghotonar Tarik';

  @override
  String get myBookingsArtistLabel => 'Shilpi';

  @override
  String get myBookingsActionCancel => 'Raddho Korok';

  @override
  String get myBookingsActionComplete => 'Purna Korok';

  @override
  String get myBookingsCancelConfirm => 'Ei bookingta raddho koribo?';

  @override
  String get myBookingsCompleteConfirm => 'Ei bookingta purna koriboi nischit?';

  @override
  String get artistRequestsTitle => 'Onurudh';

  @override
  String get artistRequestsEmpty => 'Konno booking onurudh nei.';

  @override
  String get artistRequestsAccept => 'Angikar Korok';

  @override
  String get artistRequestsDecline => 'Aswikar Korok';

  @override
  String get artistRequestsCounter => 'Bhinno Dam Prastab Korok';

  @override
  String get artistRequestsCounterLabel => 'Apunar Dam (Rs.)';

  @override
  String get artistRequestsCounterHint => 'Dam likhok';

  @override
  String get artistRequestsCounterSubmit => 'Uttar Dam Pathaou';

  @override
  String get artistRequestsAcceptSuccess =>
      'Booking angikar korise! Tarik apunar calendarot blok hoi goise.';

  @override
  String get artistRequestsDeclineSuccess => 'Booking aswikar korise.';

  @override
  String get artistRequestsCounterSuccess => 'Uttar dam pathaise.';

  @override
  String get artistRequestsCustomerName => 'Grahek';

  @override
  String get artistRequestsDateLabel => 'Tarik';

  @override
  String get artistRequestsEventTypeLabel => 'Ghotona';

  @override
  String get artistRequestsLocationLabel => 'Sthan';

  @override
  String get artistRequestsAudienceLabel => 'Srotajog';

  @override
  String get artistRequestsNoteLabel => 'Note';

  @override
  String get bookingErrorInvalidTransition =>
      'Ei karma bartaman statusot anumodito nohoi.';

  @override
  String get bookingErrorDateTaken => 'Ei tarik anya bookingoi nise.';

  @override
  String get bookingErrorCancelledByCustomer =>
      'Ei onurudhta grahekoi raddho korise.';

  @override
  String get bookingErrorAlreadyResponded =>
      'Apuni ei onurudhaloi jawab dise achun.';

  @override
  String get bookingActionFailed =>
      'Karma biphol. Punoraye prayas koriboi tap korok.';

  @override
  String get bookingActionRetry => 'Punoraye Chesta Korok';

  @override
  String get signInTitle => 'Sign in kora';

  @override
  String get signInWithGoogle => 'Google dwara sign in kora';

  @override
  String get signInSubtitle => 'Google dwara abagaman korok';

  @override
  String get signInError =>
      'Sign-in biphol. Anugroho kori punoraye prayas korok.';

  @override
  String get roleSelectionTitle => 'Apunar bhumika bachoni korok';

  @override
  String get roleSelectionSubtitle => 'Apuni graheki ki shilpi?';

  @override
  String get roleCustomer => 'Grahek';

  @override
  String get roleArtist => 'Shilpi';

  @override
  String get nameLabel => 'Nam';

  @override
  String get nameHint => 'Apunar nam likhok';

  @override
  String get phoneEntryTitle => 'Phone nombor';

  @override
  String get phoneEntrySubtitle => 'Apunar phone/WhatsApp nombor likhok';

  @override
  String get phoneLabel => 'Phone nombor';

  @override
  String get phoneHint => 'udaharan: 9876543210';

  @override
  String get phoneError => 'Ekti manya 10 okhorer phone nombor likhok';

  @override
  String get phoneSave => 'Save korok';

  @override
  String get settingsTitle => 'Sothikarok';

  @override
  String get settingsLanguage => 'Bhasha';

  @override
  String get settingsSignOut => 'Sign out kora';

  @override
  String get settingsSignOutConfirm => 'Apuni sign out koriboi nischit?';
}
