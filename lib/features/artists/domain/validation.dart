library;

/// Validation utilities for artist profile fields

/// Validates a video link URL
/// Returns null if valid, error message if invalid
String? validateVideoLink(String url) {
  if (url.trim().isEmpty) return null;

  final trimmed = url.trim();

  // Parse URL first to check format
  final uri = Uri.parse(trimmed);

  // Must have a valid https scheme
  if (uri.scheme.isEmpty) {
    return 'Invalid URL';
  }

  if (uri.scheme != 'https') {
    return 'Only https links are allowed';
  }

  // Allowed domains
  final allowedDomains = [
    'youtube.com',
    'youtu.be',
    'instagram.com',
    'facebook.com',
  ];

  final host = uri.host.toLowerCase();

  // Must have a host
  if (host.isEmpty) {
    return 'Invalid URL';
  }

  // Check if host matches allowed domains (including www. prefix)
  final isAllowed = allowedDomains.any((domain) =>
      host == domain || host == 'www.$domain' || host.endsWith('.$domain'));

  if (!isAllowed) {
    return 'Only youtube.com, youtu.be, instagram.com, or facebook.com links are allowed';
  }

  return null;
}

/// Validates a list of video links
/// Returns list of error messages (empty if all valid)
List<String> validateVideoLinks(List<String> urls) {
  final errors = <String>[];

  if (urls.length > 3) {
    errors.add('Maximum 3 video links allowed');
  }

  for (int i = 0; i < urls.length; i++) {
    final error = validateVideoLink(urls[i]);
    if (error != null) {
      errors.add('Video link ${i + 1}: $error');
    }
  }

  return errors;
}

/// Validates bio length (max 300 characters)
/// Returns null if valid, error message if invalid
String? validateBio(String bio) {
  if (bio.length > 300) {
    return 'Bio must be 300 characters or less';
  }
  return null;
}

/// Validates starting price
/// Returns null if valid, error message if invalid
String? validatePrice(int? price) {
  if (price == null || price <= 0) {
    return 'Starting price is required and must be positive';
  }
  return null;
}

/// Validates that at least one category is selected
/// Returns null if valid, error message if invalid
String? validateCategories(List<String> categories) {
  if (categories.isEmpty) {
    return 'At least one category is required';
  }
  return null;
}

/// Validates that at least one district is selected
/// Returns null if valid, error message if invalid
String? validateDistricts(List<String> districts) {
  if (districts.isEmpty) {
    return 'At least one district is required';
  }
  return null;
}

/// Validates name is not empty
/// Returns null if valid, error message if invalid
String? validateName(String name) {
  if (name.trim().isEmpty) {
    return 'Name is required';
  }
  return null;
}

/// Validates all artist profile fields
/// Returns a map of field names to error messages (empty if all valid)
Map<String, String> validateArtistProfile({
  required String name,
  required List<String> categories,
  required String groupSize,
  required List<String> districts,
  required int priceFrom,
  required String priceNote,
  required List<String> languages,
  required String bio,
  required List<String> videoLinks,
  required String phone,
  required String whatsapp,
}) {
  final errors = <String, String>{};

  final nameError = validateName(name);
  if (nameError != null) errors['name'] = nameError;

  final categoryError = validateCategories(categories);
  if (categoryError != null) errors['categories'] = categoryError;

  if (groupSize.trim().isEmpty) {
    errors['groupSize'] = 'Group size is required';
  }

  final districtError = validateDistricts(districts);
  if (districtError != null) errors['districts'] = districtError;

  final priceError = validatePrice(priceFrom);
  if (priceError != null) errors['priceFrom'] = priceError;

  final bioError = validateBio(bio);
  if (bioError != null) errors['bio'] = bioError;

  final videoLinkErrors = validateVideoLinks(videoLinks);
  if (videoLinkErrors.isNotEmpty) {
    errors['videoLinks'] = videoLinkErrors.join('; ');
  }

  return errors;
}

/// Profile completeness check
/// Returns a list of missing required fields
List<String> getMissingProfileFields({
  required String name,
  required List<String> categories,
  required List<String> districts,
  required int priceFrom,
  required int photoCount,
}) {
  final missing = <String>[];

  if (name.trim().isEmpty) missing.add('name');
  if (categories.isEmpty) missing.add('category');
  if (districts.isEmpty) missing.add('district');
  if (priceFrom <= 0) missing.add('price');
  if (photoCount == 0) missing.add('photo');

  return missing;
}

/// Checks if profile is complete
bool isProfileComplete({
  required String name,
  required List<String> categories,
  required List<String> districts,
  required int priceFrom,
  required int photoCount,
}) {
  return getMissingProfileFields(
    name: name,
    categories: categories,
    districts: districts,
    priceFrom: priceFrom,
    photoCount: photoCount,
  ).isEmpty;
}
