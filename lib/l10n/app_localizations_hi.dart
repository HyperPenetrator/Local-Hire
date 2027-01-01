// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appName => 'Local Hire';

  @override
  String get chooseLanguage => 'अपनी भाषा चुनें';

  @override
  String get continueButton => 'जारी रखें';

  @override
  String get languageAssamese => 'असमिया';

  @override
  String get languageHindi => 'हिंदी';

  @override
  String get languageEnglish => 'अंग्रेज़ी';

  @override
  String get offlineBanner => 'आप ऑफ़लाइन हैं';

  @override
  String get backOnline => 'वापस ऑनलाइन';

  @override
  String get offlineBannerMessage =>
      'ऑफ़लाइन। आपके बदलाव फिर से कनेक्ट होने पर भेजे जाएंगे।';

  @override
  String get backOnlineMessage => 'वापस ऑनलाइन। सिंक हो रहा है…';

  @override
  String get syncStatePending => 'सिंक प्रतिक्षारत';

  @override
  String get syncStateSyncing => 'सिंक हो रहा है…';

  @override
  String get syncStateFailed => 'विफल';

  @override
  String get syncStateSynced => 'सिंक हो गया';

  @override
  String get errorNetwork => 'नेटवर्क त्रुटि। कृपया अपना कनेक्शन जांचें।';

  @override
  String get errorPermissionDenied => 'अनुमति अस्वीकृत।';

  @override
  String get errorResourceExhausted =>
      'सर्वर व्यस्त है, कृपया बाद में पुनः प्रयास करें।';

  @override
  String get errorNotFound => 'नहीं मिला।';

  @override
  String get errorUnknown => 'कुछ गलत हो गया। कृपया पुनः प्रयास करें।';

  @override
  String get lastUpdatedLabel => 'अंतिम अपडेट:';

  @override
  String get photoAdd => 'फ़ोटो जोड़ें';

  @override
  String get photoDelete => 'हटाएं';

  @override
  String get photoReorder => 'क्रम बदलने के लिए खींचें';

  @override
  String get photoCover => 'कवर';

  @override
  String get photoMaxLimit => 'अधिकतम 4 फ़ोटो अनुमत हैं';

  @override
  String get photoCompressFailed =>
      'फ़ोटो को कंप्रेस नहीं किया जा सका। कृपया छोटी इमेज चुनें।';

  @override
  String get photoExifStripped => 'फ़ोटो से स्थान डेटा हटा दिया गया';

  @override
  String get photoSaveError =>
      'फ़ोटो सेव करने में विफल। पुनः प्रयास करने के लिए टैप करें।';

  @override
  String get photoDeleteConfirm => 'इस फ़ोटो को हटाएं?';

  @override
  String get photoDeleteCoverConfirm =>
      'यह कवर फ़ोटो है। अगली फ़ोटो कवर बन जाएगी।';

  @override
  String get editProfileTitle => 'प्रोफ़ाइल संपादित करें';

  @override
  String get saveProfile => 'सेव करें';

  @override
  String get profileNameLabel => 'नाम या दल का नाम';

  @override
  String get profileNameHint => 'अपना या अपने दल का नाम दर्ज करें';

  @override
  String get profileCategoryLabel => 'श्रेणी';

  @override
  String get profileCategoryHint => 'एक या अधिक श्रेणियां चुनें';

  @override
  String get profileGroupSizeLabel => 'समूह का आकार';

  @override
  String get profileGroupSizeHint => 'समूह का आकार चुनें';

  @override
  String get profileDistrictsLabel => 'सेवा क्षेत्र (जिले)';

  @override
  String get profileDistrictsHint =>
      'आप जिन जिलों में सेवा देते हैं उन्हें चुनें';

  @override
  String get profilePriceFromLabel => 'शुरुआती कीमत (₹)';

  @override
  String get profilePriceFromHint => 'शुरुआती कीमत दर्ज करें';

  @override
  String get profilePriceNoteLabel => 'कीमत नोट';

  @override
  String get profilePriceNoteHint => 'उदाहरण: प्रति आयोजन, 50 किमी के अंदर';

  @override
  String get profileLanguagesLabel => 'प्रदर्शन की भाषाएं';

  @override
  String get profileLanguagesHint => 'भाषाएं दर्ज करें (कॉमा से अलग करें)';

  @override
  String get profileBioLabel => 'संक्षिप्त जीवनी';

  @override
  String get profileBioHint =>
      'ग्राहकों को अपने बारे में बताएं (अधिकतम 300 वर्ण)';

  @override
  String profileBioCharCount(Object count) {
    return '$count/300';
  }

  @override
  String get profileVideoLinksLabel => 'वीडियो लिंक';

  @override
  String get profileVideoLinksHint =>
      'अधिकतम 3 YouTube/Instagram/Facebook लिंक जोड़ें';

  @override
  String get profileVideoLinkHint =>
      'https://youtube.com/... या https://instagram.com/...';

  @override
  String get profileVideoLinkError =>
      'केवल youtube.com, youtu.be, instagram.com या facebook.com के https लिंक अनुमत हैं';

  @override
  String get profileVideoLinksMaxError => 'अधिकतम 3 वीडियो लिंक अनुमत हैं';

  @override
  String get profilePhoneLabel => 'फोन नंबर';

  @override
  String get profilePhoneHint => 'अपना फोन नंबर दर्ज करें';

  @override
  String get profilePhoneWarning => 'ग्राहक यह आपकी प्रोफ़ाइल पर देखेंगे';

  @override
  String get profileWhatsAppLabel => 'व्हाट्सएप नंबर';

  @override
  String get profileWhatsAppHint => 'अपना व्हाट्सएप नंबर दर्ज करें';

  @override
  String get profileWhatsAppWarning => 'ग्राहक यह आपकी प्रोफ़ाइल पर देखेंगे';

  @override
  String get profileSaveSuccess => 'प्रोफ़ाइल सेव हो गई';

  @override
  String get profileSaveError => 'प्रोफ़ाइल सेव करने में विफल';

  @override
  String get profileCompletenessTitle => 'प्रोफ़ाइल पूर्णता';

  @override
  String get profileCompletenessComplete => 'आपकी प्रोफ़ाइल पूर्ण है!';

  @override
  String get profileCompletenessIncomplete =>
      'अधिक बुकिंग पाने के लिए अपनी प्रोफ़ाइल पूर्ण करें';

  @override
  String profileCompletenessMissing(Object fields) {
    return 'अनुपलब्ध: $fields';
  }

  @override
  String get categoryBihuDancer => 'बिहू नर्तक';

  @override
  String get categoryDhulia => 'धुलिया';

  @override
  String get categoryDhol => 'ढोल वादक';

  @override
  String get categoryPepaPlayer => 'पेपा वादक';

  @override
  String get categoryGogona => 'गोगोना वादक';

  @override
  String get categoryToka => 'टोका वादक';

  @override
  String get categoryBihuTroupe => 'बिहू दल';

  @override
  String get categoryBand => 'बैंड';

  @override
  String get categoryOther => 'अन्य';

  @override
  String get groupSizeSolo => 'एकल';

  @override
  String get groupSize2to5 => '2 से 5';

  @override
  String get groupSize6to15 => '6 से 15';

  @override
  String get groupSize15Plus => '15+';

  @override
  String get stateAssam => 'असम';

  @override
  String get stateArunachalPradesh => 'अरुणाचल प्रदेश';

  @override
  String get stateManipur => 'मणिपुर';

  @override
  String get stateMeghalaya => 'मेघालय';

  @override
  String get stateMizoram => 'मिजोरम';

  @override
  String get stateNagaland => 'नागालैंड';

  @override
  String get stateSikkim => 'सिक्किम';

  @override
  String get stateTripura => 'त्रिपुरा';

  @override
  String get districtsNote =>
      'जिलों की सूची को स्थानीय वक्ता द्वारा सत्यापित करने की आवश्यकता है';

  @override
  String get validationBioTooLong => 'जीवनी 300 वर्णों से अधिक नहीं हो सकती';

  @override
  String get validationPriceRequired => 'शुरुआती कीमत आवश्यक है';

  @override
  String get validationCategoryRequired => 'कम से कम एक श्रेणी आवश्यक है';

  @override
  String get validationDistrictRequired => 'कम से कम एक जिला आवश्यक है';

  @override
  String get validationNameRequired => 'नाम आवश्यक है';

  @override
  String get validationVideoLinkInvalid => 'अमान्य वीडियो लिंक प्रारूप';

  @override
  String get addVideoLink => 'वीडियो लिंक जोड़ें';

  @override
  String get removeVideoLink => 'हटाएं';

  @override
  String get loadingDistricts => 'जिले लोड हो रहे हैं...';

  @override
  String get districtsLoadError => 'जिले लोड करने में विफल';

  @override
  String get filtersLabel => 'फ़िल्टर';

  @override
  String get reviewsLabel => 'समीक्षाएं';

  @override
  String get homeTitle => 'कलाकार';

  @override
  String get savedTitle => 'सहेजे गए';

  @override
  String get savedEmpty => 'कोई सहेजे गए कलाकार नहीं';

  @override
  String get savedEmptySubtitle =>
      'कलाकार देखें और अपने पसंदीदा को यहां सहेजें।';

  @override
  String get favouritesTitle => 'पसंदीदा';

  @override
  String get favouritesEmpty => 'कोई पसंदीदा कलाकार नहीं';

  @override
  String get favouritesEmptySubtitle =>
      'जिन कलाकारों को पसंद करें उन्हें हार्ट करें ताकि यहां देख सकें।';

  @override
  String get favouriteAdd => 'पसंदीदा में जोड़ें';

  @override
  String get favouriteRemove => 'पसंदीदा से हटाएं';

  @override
  String get searchHint => 'नाम द्वारा कलाकार खोजें';

  @override
  String get searchLabel => 'खोजें';

  @override
  String get filterAll => 'सब';

  @override
  String get filterDistrict => 'जिला';

  @override
  String get filterCategory => 'श्रेणी';

  @override
  String get filterGroupSize => 'समूह का आकार';

  @override
  String get filterBudget => 'अधिकतम बजट (₹)';

  @override
  String get budgetHint => 'अधिकतम कीमत';

  @override
  String get loadMore => 'और लोड करें';

  @override
  String get noArtists => 'कोई कलाकार नहीं मिला';

  @override
  String get offlineEmpty =>
      'आप ऑफ़लाइन हैं। ज़्यादा कलाकार देखने के लिए फिर से कनेक्ट करें।';

  @override
  String get retry => 'पुनः प्रयास करें';

  @override
  String get aboutLabel => 'के बारे में';

  @override
  String get priceLabel => 'शुरुआती कीमत';

  @override
  String get languagesLabel => 'भाषाएं';

  @override
  String get videosLabel => 'वीडियो';

  @override
  String get reviewsEmpty => 'कोई समीक्षा नहीं';

  @override
  String get callButton => 'कॉल करें';

  @override
  String get whatsappButton => 'व्हाट्सएप';

  @override
  String get sendBookingRequest => 'बुकिंग अनुरोध भेजें';

  @override
  String get bookingRequestComingSoon => 'बुकिंग अनुरोध जल्द आ रहा है';

  @override
  String photoCounter(Object current, Object total) {
    return '$current / $total';
  }

  @override
  String get verifiedBadge => 'सत्यापित';

  @override
  String ratingFormat(Object count, Object rating) {
    return '$rating ($count समीक्षाएं)';
  }

  @override
  String priceStarting(Object price) {
    return '₹$price';
  }

  @override
  String get filterEventDate => 'कार्यक्रम की तारीख';

  @override
  String get filterEventDateHint => 'तारीख चुनें';

  @override
  String get availabilityUnavailableDates => 'अनुपलब्ध तारीखें';

  @override
  String get availabilityNoUnavailableDates => 'कोई अनुपलब्ध तारीख नहीं';

  @override
  String get availabilityLabel => 'उपलब्धता';

  @override
  String get availabilityAvailableAllDates => 'सभी तारीखों में उपलब्ध';

  @override
  String get bookingRequestTitle => 'बुकिंग अनुरोध भेजें';

  @override
  String get bookingRequestDateLabel => 'कार्यक्रम की तारीख';

  @override
  String get bookingRequestDateHint => 'तारीख चुनें';

  @override
  String get bookingRequestEventTypeLabel => 'कार्यक्रम का प्रकार';

  @override
  String get bookingRequestEventTypeHint => 'कार्यक्रम का प्रकार चुनें';

  @override
  String get bookingRequestEventTypeWedding => 'शादी';

  @override
  String get bookingRequestEventTypeBihu => 'बिहू कार्यक्रम';

  @override
  String get bookingRequestEventTypePuja => 'पूजा';

  @override
  String get bookingRequestEventTypeCollegeFest => 'कॉलेज फेस्ट';

  @override
  String get bookingRequestEventTypePrivateParty => 'निजी पार्टी';

  @override
  String get bookingRequestEventTypeOther => 'अन्य';

  @override
  String get bookingRequestDistrictLabel => 'जिला';

  @override
  String get bookingRequestDistrictHint => 'जिला चुनें';

  @override
  String get bookingRequestLocationLabel => 'स्थान (गांव/शहर)';

  @override
  String get bookingRequestLocationHint => 'गांव या शहर का नाम दर्ज करें';

  @override
  String get bookingRequestAudienceLabel => 'अनुमानित दर्शक संख्या';

  @override
  String get bookingRequestAudienceHint => 'संख्या दर्ज करें';

  @override
  String get bookingRequestNoteLabel => 'नोट (वैकल्पिक)';

  @override
  String get bookingRequestNoteHint => 'कोई विशेष आवश्यकता...';

  @override
  String get bookingRequestPhoneLabel => 'आपका फोन (प्रोफ़ाइल से)';

  @override
  String get bookingRequestSubmit => 'अनुरोध भेजें';

  @override
  String get bookingRequestSubmitting => 'भेज रहे हैं...';

  @override
  String get bookingRequestSuccess =>
      'अनुरोध भेज दिया गया! कलाकार जल्द ही जवाब देंगे।';

  @override
  String get bookingRequestWhatsAppOffer =>
      'क्या कलाकार को व्हाट्सएप मैसेज भी भेजना चाहते हैं?';

  @override
  String get bookingRequestWhatsAppButton => 'व्हाट्सएप खोलें';

  @override
  String get bookingRequestDateUnavailable =>
      'यह तारीख कलाकार के लिए उपलब्ध नहीं है';

  @override
  String get bookingRequestDateAvailable => 'उपलब्ध';

  @override
  String get bookingRequestToastMessage =>
      'अनुरोध सेव हो गया। वापस ऑनलाइन होने पर भेजा जाएगा।';

  @override
  String get myBookingsTitle => 'मेरी बुकिंग्स';

  @override
  String get myBookingsEmpty =>
      'कोई बुकिंग नहीं। एक कलाकार ढूंढें और अनुरोध भेजें!';

  @override
  String get myBookingsStatusPending => 'प्रतिक्षारत';

  @override
  String get myBookingsStatusAccepted => 'स्वीकृत';

  @override
  String get myBookingsStatusDeclined => 'अस्वीकृत';

  @override
  String get myBookingsStatusCounterOffered => 'काउंटर ऑफर';

  @override
  String get myBookingsStatusCompleted => 'पूर्ण';

  @override
  String get myBookingsStatusCancelled => 'रद्द';

  @override
  String get myBookingsDateLabel => 'कार्यक्रम की तारीख';

  @override
  String get myBookingsArtistLabel => 'कलाकार';

  @override
  String get myBookingsActionCancel => 'रद्द करें';

  @override
  String get myBookingsActionComplete => 'पूर्ण चिह्नित करें';

  @override
  String get myBookingsActionAccept => 'प्रस्ताव स्वीकार करें';

  @override
  String get myBookingsActionDeclineCounter => 'अस्वीकार करें';

  @override
  String get myBookingsOfferedPrice => 'प्रस्तावित मूल्य';

  @override
  String get myBookingsCancelConfirm =>
      'क्या आप इस बुकिंग को रद्द करना चाहते हैं?';

  @override
  String get myBookingsCompleteConfirm =>
      'क्या आप इस बुकिंग को पूर्ण चिह्नित करना चाहते हैं?';

  @override
  String get artistRequestsTitle => 'अनुरोध';

  @override
  String get artistRequestsEmpty => 'कोई बुकिंग अनुरोध नहीं।';

  @override
  String get artistRequestsAccept => 'स्वीकार करें';

  @override
  String get artistRequestsDecline => 'अस्वीकार करें';

  @override
  String get artistRequestsCounter => 'अलग कीमत प्रस्तावित करें';

  @override
  String get artistRequestsCounterLabel => 'आपकी कीमत (₹)';

  @override
  String get artistRequestsCounterHint => 'कीमत दर्ज करें';

  @override
  String get artistRequestsCounterSubmit => 'काउंटर ऑफर भेजें';

  @override
  String get artistRequestsAcceptSuccess =>
      'बुकिंग स्वीकृत! तारीख अब आपके कैलेंडर पर ब्लॉक है।';

  @override
  String get artistRequestsDeclineSuccess => 'बुकिंग अस्वीकृत।';

  @override
  String get artistRequestsCounterSuccess => 'काउंटर ऑफर भेज दिया गया।';

  @override
  String get artistRequestsCustomerName => 'ग्राहक';

  @override
  String get artistRequestsDateLabel => 'तारीख';

  @override
  String get artistRequestsEventTypeLabel => 'कार्यक्रम';

  @override
  String get artistRequestsLocationLabel => 'स्थान';

  @override
  String get artistRequestsAudienceLabel => 'दर्शक';

  @override
  String get artistRequestsNoteLabel => 'नोट';

  @override
  String get bookingErrorInvalidTransition =>
      'यह कार्रवाई वर्तमान स्थिति के लिए अनुमत नहीं है।';

  @override
  String get bookingErrorDateTaken =>
      'यह तारीख अन्य बुकिंग द्वारा ले ली गई है।';

  @override
  String get bookingErrorCancelledByCustomer =>
      'यह अनुरोध ग्राहक द्वारा रद्द किया गया था।';

  @override
  String get bookingErrorAlreadyResponded =>
      'आप इस अनुरोध का जवाब पहले ही दे चुके हैं।';

  @override
  String get bookingActionFailed =>
      'कार्रवाई विफल। पुनः प्रयास करने के लिए टैप करें।';

  @override
  String get bookingActionRetry => 'पुनः प्रयास करें';

  @override
  String get signInTitle => 'साइन इन करें';

  @override
  String get signInWithGoogle => 'गूगल से साइन इन करें';

  @override
  String get signInSubtitle => 'गूगल के साथ जारी रखें';

  @override
  String get signInError => 'साइन इन में विफलता हुई। कृपया पुनः प्रयास करें।';

  @override
  String get roleSelectionTitle => 'अपनी भूमिका चुनें';

  @override
  String get roleSelectionSubtitle => 'आप ग्राहक हैं या कलाकार?';

  @override
  String get roleCustomer => 'ग्राहक';

  @override
  String get roleArtist => 'कलाकार';

  @override
  String get roleRequired => 'कृपया एक भूमिका चुनें';

  @override
  String get nameLabel => 'नाम';

  @override
  String get nameHint => 'अपना नाम दर्ज करें';

  @override
  String get phoneEntryTitle => 'फोन नंबर';

  @override
  String get phoneEntrySubtitle => 'अपना फोन/व्हाट्सएप नंबर दर्ज करें';

  @override
  String get phoneLabel => 'फोन नंबर';

  @override
  String get phoneHint => 'उदाहरण: 9876543210';

  @override
  String get phoneError => 'एक मान्य 10 अंक का फोन नंबर दर्ज करें';

  @override
  String get phoneSave => 'सेव करें';

  @override
  String get settingsTitle => 'सेटिंग्स';

  @override
  String get settingsLanguage => 'भाषा';

  @override
  String get settingsSignOut => 'साइन आउट करें';

  @override
  String get settingsSignOutConfirm => 'क्या आप साइन आउट करना चाहते हैं?';

  @override
  String get writeReview => 'समीक्षा लिखें';

  @override
  String get reviewRatingLabel => 'रेटिंग';

  @override
  String get reviewTextHint => 'कलाकार के साथ अपना अनुभव साझा करें...';

  @override
  String get reviewSubmitted => 'समीक्षा सफलतापूर्वक सबमिट की गई!';

  @override
  String get cancelButton => 'रद्द करें';

  @override
  String get reportTitle => 'प्रोफ़ाइल रिपोर्ट करें';

  @override
  String get reportReasonLabel => 'कारण';

  @override
  String get reportReasonHint => 'कारण चुनें';

  @override
  String get reportReasonSpam => 'स्पैम या गुमराहकारी सामग्री';

  @override
  String get reportReasonInappropriate => 'अनुचित सामग्री';

  @override
  String get reportReasonFakeProfile => 'नक़्म या डुप्लीकेट प्रोफ़ाइल';

  @override
  String get reportReasonHarassment => 'उत्पीड़न या दुर्व्यवहार';

  @override
  String get reportReasonWrongArtist => 'गलत कलाकार';

  @override
  String get reportReasonOther => 'अन्य';

  @override
  String get reportNoteLabel => 'नोट (ऐच्छिक)';

  @override
  String get reportNoteHint => 'अधिक विवरण दें (200 characters तक)';

  @override
  String get reportSubmit => 'रिपोर्ट जमा करें';

  @override
  String get reportSubmitted => 'रिपोर्ट जमा हो गई। धन्यवाद।';

  @override
  String get reportError => 'रिपोर्ट जमा नहीं हो सकी। कृपया पुनः प्रयास करें।';

  @override
  String get reportReasonRequired => 'कृपया कारण चुनें';

  @override
  String get adminTitle => 'प्रशासक';

  @override
  String get adminTabPending => 'सत्यापन का प्रतीक्षा';

  @override
  String get adminTabReports => 'रिपोर्ट';

  @override
  String get adminTabHidden => 'छिपे कलाकार';

  @override
  String get adminVerify => 'सत्यापित करें';

  @override
  String get adminUnverify => 'सत्यापन हटाएं';

  @override
  String get adminHide => 'छिपाएं';

  @override
  String get adminUnhide => 'पुनः दिखाएं';

  @override
  String get adminNoPending => 'कोई कलाकार सत्यापन का प्रतीक्षा नहीं है।';

  @override
  String get adminNoReports => 'अभी कोई रिपोर्ट नहीं है।';

  @override
  String get adminNoHidden => 'कोई छिपा हुआ कलाकार नहीं।';

  @override
  String get adminLoadMore => 'और देखें';

  @override
  String get adminLoading => 'लोड हो रहा है...';

  @override
  String get adminError =>
      'प्रशासक डेटा लोड नहीं हो सका। कृपया पुनः प्रयास करें।';

  @override
  String get adminNotAuthorized => 'आप प्रशासक स्क्रीन तक पहुँच नहीं सकते।';

  @override
  String get adminActionFailed => 'कार्य नहीं हो सका। कृपया पुनः प्रयास करें।';

  @override
  String get adminVerified => 'सत्यापित';

  @override
  String get adminHidden => 'छिपा हुआ';

  @override
  String get adminPending => 'सत्यापन का प्रतीक्षा';

  @override
  String get adminViewArtist => 'प्रोफ़ाइल देखें';

  @override
  String get adminNote => 'नोट';

  @override
  String get adminActionSuccess => 'कार्य पूर्ण हुआ।';

  @override
  String get settingsAdmin => 'प्रशासक';

  @override
  String get settingsDeleteAccount => 'मेरा खाता और डेटा हटाएं';

  @override
  String get settingsDeleteAccountConfirm =>
      'यह आपका प्रोफ़ाइल, फोटो, पसंदीदा, रिपोर्ट और खाता स्थायी रूप से हटा देगा। आपकी बुकिंग और समीक्षा रिकॉर्ड रखे जाएंगे, लेकिन आपके व्यक्तिगत विवरण (फ़ोन, स्थान, नोट) हटा दिए जाएंगे। इसे पूर्ववत नहीं किया जा सकता। जारी रखें?';

  @override
  String get settingsDeleteAccountRecentLogin =>
      'खाता हटाने से पहले कृपया पुनः साइन इन करें।';

  @override
  String get supportTitle => 'सहायता';

  @override
  String get supportConfiguredSubtitle => 'WhatsApp पर चैट करें';

  @override
  String get supportNotConfigured => 'अभी तक कॉन्फ़िगर नहीं किया गया';

  @override
  String get supportWhatsAppMessage =>
      'नमस्ते, मुझे Local Hire ऐप में मदद चाहिए।';

  @override
  String get privacyPolicyTitle => 'गोपनीयता नीति';

  @override
  String get privacyPolicyNotConfigured => 'अभी तक कॉन्फ़िगर नहीं किया गया';

  @override
  String get appVersionTitle => 'ऐप संस्करण';
}
