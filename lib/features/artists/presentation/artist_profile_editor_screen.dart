import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:dhulia/core/sync/sync_chip.dart';
import 'package:dhulia/core/sync/sync_state.dart';
import 'package:dhulia/core/utils/formatters.dart';
import 'package:dhulia/core/widgets/bottom_navigation.dart';
import 'package:dhulia/core/widgets/gamosa_band.dart';
import 'package:dhulia/features/auth/presentation/auth_controller.dart';
import 'package:dhulia/features/artists/data/photo_compressor.dart';
import "package:dhulia/core/theme/app_tokens.dart";
import 'package:dhulia/features/artists/data/photo_picker.dart';
import 'package:dhulia/features/artists/data/static_data.dart';
import 'package:dhulia/features/artists/domain/artist_model.dart';
import 'package:dhulia/features/artists/domain/artist_repository.dart';
import 'package:dhulia/features/artists/domain/photo_model.dart';
import 'package:dhulia/features/artists/domain/photo_repository.dart';
import 'package:dhulia/features/artists/domain/validation.dart';
import 'package:dhulia/features/artists/presentation/photo_grid_editor.dart';
import 'package:dhulia/l10n/app_localizations.dart';
import 'package:dhulia/main.dart' as main;
import 'package:uuid/uuid.dart';

/// Provider for the current artist's profile (watches the document)
final artistProfileProvider = StreamProvider.family<Artist?, String>((
  ref,
  artistId,
) {
  final repository = ref.watch(main.artistRepositoryProvider);
  return repository.watchArtist(artistId);
});

/// Provider for the artist's photos
final artistPhotosProvider = StreamProvider.family<List<Photo>, String>((
  ref,
  artistId,
) {
  final repository = ref.watch(main.photoRepositoryProvider);
  return repository.watchPhotos(artistId);
});

/// State for the artist profile editor
class ArtistProfileEditorState {
  const ArtistProfileEditorState({
    this.name = '',
    this.nameLower = '',
    this.categories = const [],
    this.groupSize = '',
    this.districts = const [],
    this.priceFrom = 0,
    this.priceNote = '',
    this.languages = const [],
    this.bio = '',
    this.videoLinks = const [],
    this.phone = '',
    this.whatsapp = '',
    this.unavailableDates = const [],
    this.coverThumb,
    this.photos = const [],
    this.syncState = SyncState.synced,
    this.photoSyncStates = const {},
    this.isSaving = false,
    this.validationErrors = const {},
    this.missingFields = const [],
  });

  final String name;
  final String nameLower;
  final List<String> categories;
  final String groupSize;
  final List<String> districts;
  final int priceFrom;
  final String priceNote;
  final List<String> languages;
  final String bio;
  final List<String> videoLinks;
  final String phone;
  final String whatsapp;
  final List<String> unavailableDates;
  final Uint8List? coverThumb;
  final List<PhotoGridItem> photos;
  final SyncState syncState;
  final Map<int, SyncState> photoSyncStates;
  final bool isSaving;
  final Map<String, String> validationErrors;
  final List<String> missingFields;

  ArtistProfileEditorState copyWith({
    String? name,
    String? nameLower,
    List<String>? categories,
    String? groupSize,
    List<String>? districts,
    int? priceFrom,
    String? priceNote,
    List<String>? languages,
    String? bio,
    List<String>? videoLinks,
    String? phone,
    String? whatsapp,
    List<String>? unavailableDates,
    Uint8List? coverThumb,
    List<PhotoGridItem>? photos,
    SyncState? syncState,
    Map<int, SyncState>? photoSyncStates,
    bool? isSaving,
    Map<String, String>? validationErrors,
    List<String>? missingFields,
  }) {
    return ArtistProfileEditorState(
      name: name ?? this.name,
      nameLower: nameLower ?? this.nameLower,
      categories: categories ?? this.categories,
      groupSize: groupSize ?? this.groupSize,
      districts: districts ?? this.districts,
      priceFrom: priceFrom ?? this.priceFrom,
      priceNote: priceNote ?? this.priceNote,
      languages: languages ?? this.languages,
      bio: bio ?? this.bio,
      videoLinks: videoLinks ?? this.videoLinks,
      phone: phone ?? this.phone,
      whatsapp: whatsapp ?? this.whatsapp,
      unavailableDates: unavailableDates ?? this.unavailableDates,
      coverThumb: coverThumb ?? this.coverThumb,
      photos: photos ?? this.photos,
      syncState: syncState ?? this.syncState,
      photoSyncStates: photoSyncStates ?? this.photoSyncStates,
      isSaving: isSaving ?? this.isSaving,
      validationErrors: validationErrors ?? this.validationErrors,
      missingFields: missingFields ?? this.missingFields,
    );
  }
}

/// Notifier for the artist profile editor
class ArtistProfileEditorNotifier
    extends StateNotifier<ArtistProfileEditorState> {
  ArtistProfileEditorNotifier({
    required this.artistId,
    required this.artistRepository,
    required this.photoRepository,
    required Artist initialArtist,
    required List<Photo> initialPhotos,
  }) : super(_initialState(initialArtist, initialPhotos));

  final String artistId;
  final ArtistRepository artistRepository;
  final PhotoRepository photoRepository;

  static ArtistProfileEditorState _initialState(
    Artist artist,
    List<Photo> photos,
  ) {
    final photoItems = photos.asMap().entries.map((entry) {
      final index = entry.key;
      final photo = entry.value;
      return PhotoGridItem(
        id: photo.id,
        thumb: photo.thumb,
        full: photo.full,
        isCover: index == 0,
      );
    }).toList();

    final missingFields = getMissingProfileFields(
      name: artist.name,
      categories: artist.categories,
      districts: artist.districts,
      priceFrom: artist.priceFrom,
      photoCount: photos.length,
    );

    return ArtistProfileEditorState(
      name: artist.name,
      nameLower: artist.nameLower,
      categories: artist.categories,
      groupSize: artist.groupSize,
      districts: artist.districts,
      priceFrom: artist.priceFrom,
      priceNote: artist.priceNote,
      languages: artist.languages,
      bio: artist.bio,
      videoLinks: artist.videoLinks,
      phone: artist.phone,
      whatsapp: artist.whatsapp,
      unavailableDates: artist.unavailableDates,
      coverThumb: artist.coverThumb,
      photos: photoItems,
      missingFields: missingFields,
    );
  }

  void initialize(Artist artist, List<Photo> photos) {
    state = _initialState(artist, photos);
  }

  void updateName(String name) {
    if (state.name == name) return;
    final nameLower = name.toLowerCase();
    final missingFields = getMissingProfileFields(
      name: name,
      categories: state.categories,
      districts: state.districts,
      priceFrom: state.priceFrom,
      photoCount: state.photos.length,
    );
    state = state.copyWith(
      name: name,
      nameLower: nameLower,
      missingFields: missingFields,
    );
    _clearError('name');
  }

  void updateCategories(List<String> categories) {
    if (listEquals(state.categories, categories)) return;
    final missingFields = getMissingProfileFields(
      name: state.name,
      categories: categories,
      districts: state.districts,
      priceFrom: state.priceFrom,
      photoCount: state.photos.length,
    );
    state = state.copyWith(
      categories: categories,
      missingFields: missingFields,
    );
    _clearError('categories');
  }

  void updateGroupSize(String groupSize) {
    if (state.groupSize == groupSize) return;
    state = state.copyWith(groupSize: groupSize);
  }

  void updateDistricts(List<String> districts) {
    if (listEquals(state.districts, districts)) return;
    final missingFields = getMissingProfileFields(
      name: state.name,
      categories: state.categories,
      districts: districts,
      priceFrom: state.priceFrom,
      photoCount: state.photos.length,
    );
    state = state.copyWith(districts: districts, missingFields: missingFields);
    _clearError('districts');
  }

  void updatePriceFrom(int priceFrom) {
    if (state.priceFrom == priceFrom) return;
    final missingFields = getMissingProfileFields(
      name: state.name,
      categories: state.categories,
      districts: state.districts,
      priceFrom: priceFrom,
      photoCount: state.photos.length,
    );
    state = state.copyWith(priceFrom: priceFrom, missingFields: missingFields);
    _clearError('priceFrom');
  }

  void updatePriceNote(String priceNote) {
    if (state.priceNote == priceNote) return;
    state = state.copyWith(priceNote: priceNote);
  }

  void updateLanguages(List<String> languages) {
    if (listEquals(state.languages, languages)) return;
    state = state.copyWith(languages: languages);
  }

  void updateBio(String bio) {
    if (state.bio == bio) return;
    state = state.copyWith(bio: bio);
    _clearError('bio');
  }

  void updateVideoLinks(List<String> videoLinks) {
    if (listEquals(state.videoLinks, videoLinks)) return;
    state = state.copyWith(videoLinks: videoLinks);
    _clearError('videoLinks');
  }

  void updatePhone(String phone) {
    if (state.phone == phone) return;
    state = state.copyWith(phone: phone);
  }

  void updateWhatsApp(String whatsapp) {
    if (state.whatsapp == whatsapp) return;
    state = state.copyWith(whatsapp: whatsapp);
  }

  void updateUnavailableDates(List<String> unavailableDates) {
    if (listEquals(state.unavailableDates, unavailableDates)) return;
    state = state.copyWith(unavailableDates: unavailableDates);
  }

  void addPhoto(PhotoGridItem photo) {
    final newPhotos = [...state.photos, photo];
    final missingFields = getMissingProfileFields(
      name: state.name,
      categories: state.categories,
      districts: state.districts,
      priceFrom: state.priceFrom,
      photoCount: newPhotos.length,
    );
    state = state.copyWith(
      photos: newPhotos,
      coverThumb: state.coverThumb ?? photo.thumb,
      missingFields: missingFields,
    );
  }

  void deletePhoto(int index) {
    if (state.photos.length <= 1) return;

    final isCover = index == 0;
    final newPhotos = List<PhotoGridItem>.from(state.photos);
    newPhotos.removeAt(index);

    final updatedPhotos = newPhotos.asMap().entries.map((entry) {
      final newIndex = entry.key;
      final photo = entry.value;
      return PhotoGridItem(
        id: photo.id,
        thumb: photo.thumb,
        full: photo.full,
        isCover: newIndex == 0,
      );
    }).toList();

    Uint8List? newCoverThumb = state.coverThumb;
    if (isCover && updatedPhotos.isNotEmpty) {
      newCoverThumb = updatedPhotos.first.thumb;
    }

    final missingFields = getMissingProfileFields(
      name: state.name,
      categories: state.categories,
      districts: state.districts,
      priceFrom: state.priceFrom,
      photoCount: updatedPhotos.length,
    );

    state = state.copyWith(
      photos: updatedPhotos,
      coverThumb: newCoverThumb,
      missingFields: missingFields,
    );
  }

  void reorderPhotos(List<PhotoGridItem> newOrder) {
    state = state.copyWith(photos: newOrder);
  }

  void setCover(int index) {
    final newPhotos = state.photos.asMap().entries.map((entry) {
      final newIndex = entry.key;
      final photo = entry.value;
      return PhotoGridItem(
        id: photo.id,
        thumb: photo.thumb,
        full: photo.full,
        isCover: newIndex == index,
      );
    }).toList();

    state = state.copyWith(
      photos: newPhotos,
      coverThumb: newPhotos[index].thumb,
    );
  }

  void updatePhotoSyncState(int index, SyncState syncState) {
    final newSyncStates = Map<int, SyncState>.from(state.photoSyncStates);
    newSyncStates[index] = syncState;
    state = state.copyWith(photoSyncStates: newSyncStates);
  }

  void _clearError(String field) {
    if (state.validationErrors.containsKey(field)) {
      final newErrors = Map<String, String>.from(state.validationErrors);
      newErrors.remove(field);
      state = state.copyWith(validationErrors: newErrors);
    }
  }

  Future<void> saveProfile(BuildContext context) async {
    final l10n = AppLocalizations.of(context);

    // Validate all fields
    final errors = validateArtistProfile(
      name: state.name,
      categories: state.categories,
      groupSize: state.groupSize,
      districts: state.districts,
      priceFrom: state.priceFrom,
      priceNote: state.priceNote,
      languages: state.languages,
      bio: state.bio,
      videoLinks: state.videoLinks,
      phone: state.phone,
      whatsapp: state.whatsapp,
    );

    if (errors.isNotEmpty) {
      state = state.copyWith(validationErrors: errors);
      return;
    }

    state = state.copyWith(isSaving: true, syncState: SyncState.pendingSync);

    try {
      final data = <String, dynamic>{
        'name': state.name,
        'nameLower': state.nameLower,
        'categories': state.categories,
        'groupSize': state.groupSize,
        'districts': state.districts,
        'priceFrom': state.priceFrom,
        'priceNote': state.priceNote,
        'languages': state.languages,
        'bio': state.bio,
        'videoLinks': state.videoLinks,
        'phone': state.phone,
        'whatsapp': state.whatsapp,
        'unavailableDates': state.unavailableDates,
        'coverThumb': state.coverThumb,
        'photosCount': state.photos.length,
      };

      await artistRepository.updateArtist(artistId: artistId, data: data);

      state = state.copyWith(isSaving: false, syncState: SyncState.synced);

      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.profileSaveSuccess)));
      }
    } catch (e, stack) {
      debugPrint('SAVE PROFILE ERROR: $e\n$stack');
      state = state.copyWith(isSaving: false, syncState: SyncState.failed);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Profile error: $e')));
      }
    }
  }
}

/// Provider for the artist profile editor notifier
final artistProfileEditorProvider =
    StateNotifierProvider.family<
      ArtistProfileEditorNotifier,
      ArtistProfileEditorState,
      String
    >((ref, artistId) {
      final artistRepository = ref.watch(main.artistRepositoryProvider);
      final photoRepository = ref.watch(main.photoRepositoryProvider);

      return ArtistProfileEditorNotifier(
        artistId: artistId,
        artistRepository: artistRepository,
        photoRepository: photoRepository,
        initialArtist: const Artist(
          id: '',
          name: '',
          nameLower: '',
          categories: [],
          groupSize: '',
          districts: [],
          priceFrom: 0,
          priceNote: '',
          languages: [],
          bio: '',
          videoLinks: [],
          phone: '',
          whatsapp: '',
          unavailableDates: [],
          verified: false,
          ratingSum: 0,
          ratingCount: 0,
          hidden: false,
        ),
        initialPhotos: [],
      );
    });

/// Provider to track if the editor has been initialized
final artistProfileEditorInitializedProvider =
    StateProvider.family<bool, String>((ref, artistId) {
      return false;
    });

/// Screen for editing artist profile
class ArtistProfileEditorScreen extends ConsumerStatefulWidget {
  const ArtistProfileEditorScreen({super.key});

  @override
  ConsumerState<ArtistProfileEditorScreen> createState() =>
      _ArtistProfileEditorScreenState();
}

class _ArtistProfileEditorScreenState
    extends ConsumerState<ArtistProfileEditorScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _priceFromController;
  late final TextEditingController _priceNoteController;
  late final TextEditingController _languagesController;
  late final TextEditingController _bioController;
  late final List<TextEditingController> _videoLinkControllers;
  late final TextEditingController _phoneController;
  late final TextEditingController _whatsappController;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _priceFromController = TextEditingController();
    _priceNoteController = TextEditingController();
    _languagesController = TextEditingController();
    _bioController = TextEditingController();
    _videoLinkControllers = [TextEditingController()];
    _phoneController = TextEditingController();
    _whatsappController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceFromController.dispose();
    _priceNoteController.dispose();
    _languagesController.dispose();
    _bioController.dispose();
    for (final c in _videoLinkControllers) {
      c.dispose();
    }
    _phoneController.dispose();
    _whatsappController.dispose();
    super.dispose();
  }

  Artist _defaultArtist(String artistId) {
    final user = ref.read(authControllerProvider).user;
    final name = (user?.name ?? '').trim().isNotEmpty ? user!.name : 'Artist';
    return Artist(
      id: artistId,
      name: name,
      nameLower: name.toLowerCase(),
      categories: const ['categoriesBihuTroupe'],
      groupSize: 'groupSizeSolo',
      districts: const ['districtsKamrupMetropolitan'],
      priceFrom: 1000,
      priceNote: '',
      languages: const ['languagesAssamese'],
      bio: '',
      coverThumb: null,
      videoLinks: const [],
      phone: user?.phone ?? '',
      whatsapp: user?.phone ?? '',
      unavailableDates: const [],
      verified: false,
      ratingSum: 0,
      ratingCount: 0,
      hidden: false,
      photosCount: 0,
    );
  }

  String? get _currentAuthUid {
    try {
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    final user = ref.watch(authControllerProvider).user;
    final artistId = _currentAuthUid ?? user?.uid ?? 'current_user_id';

    final artistAsync = ref.watch(artistProfileProvider(artistId));
    final photosAsync = ref.watch(artistPhotosProvider(artistId));
    final districtsAsync = ref.watch(districtDataProvider);
    final categories = ref.watch(artistCategoriesProvider);
    final groupSizes = ref.watch(groupSizesProvider);

    final photos = photosAsync.valueOrNull ?? const <Photo>[];

    return districtsAsync.when(
      data: (districtData) {
        final artist = artistAsync.valueOrNull ?? _defaultArtist(artistId);
        return _buildEditor(
          context,
          l10n,
          theme,
          artist,
          photos,
          districtData,
          categories,
          groupSizes,
          artistId,
        );
      },
      loading: () => _buildLoading(context, l10n),
      error: (e, _) => _buildError(context, l10n, e.toString()),
    );
  }

  Widget _buildLoading(BuildContext context, AppLocalizations l10n) {
    return Scaffold(
      appBar: AppBar(title: Text(l10n.editProfileTitle, style: TextStyle(fontFamily: AppFonts.heading, fontSize: AppTextSizes.wordmark, color: AppColors.red))),
      body: const Center(child: CircularProgressIndicator()),
    );
  }

  Widget _buildError(
    BuildContext context,
    AppLocalizations l10n,
    String error,
  ) {
    return Scaffold(
      appBar: AppBar(title: Text(l10n.editProfileTitle, style: TextStyle(fontFamily: AppFonts.heading, fontSize: AppTextSizes.wordmark, color: AppColors.red))),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(l10n.errorUnknown),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.pop(),
              child: Text(l10n.continueButton),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEditor(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
    Artist? artist,
    List<Photo> photos,
    DistrictData districtData,
    List<String> categories,
    List<String> groupSizes,
    String artistId,
  ) {
    if (!_initialized && artist != null) {
      _initialized = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _initializeEditor(artist, photos, artistId);
        }
      });
    }

    final editorState = ref.watch(artistProfileEditorProvider(artistId));

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.editProfileTitle, style: TextStyle(fontFamily: AppFonts.heading, fontSize: AppTextSizes.wordmark, color: AppColors.red)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(child: SyncChip(state: editorState.syncState)),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const GamosaBand(),
          const SizedBox(height: AppSpacing.appBarBottom),
          Expanded(
            child: _buildForm(
              context,
              l10n,
              theme,
              artist,
              photos,
              districtData,
              categories,
              groupSizes,
              editorState,
              artistId,
            ),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNavigation(
        variant: BottomNavVariant.artist,
        currentIndex: 2,
      ),
    );
  }

  void _initializeEditor(Artist artist, List<Photo> photos, String artistId) {
    if (_nameController.text != artist.name) {
      _nameController.text = artist.name;
    }
    final priceStr = artist.priceFrom.toString();
    if (_priceFromController.text != priceStr) {
      _priceFromController.text = priceStr;
    }
    if (_priceNoteController.text != artist.priceNote) {
      _priceNoteController.text = artist.priceNote;
    }
    final langs = artist.languages.map((l) => formatLanguage(l)).join(', ');
    if (_languagesController.text != langs) {
      _languagesController.text = langs;
    }
    if (_bioController.text != artist.bio) {
      _bioController.text = artist.bio;
    }
    if (_phoneController.text != artist.phone) {
      _phoneController.text = artist.phone;
    }
    if (_whatsappController.text != artist.whatsapp) {
      _whatsappController.text = artist.whatsapp;
    }

    if (_videoLinkControllers.isEmpty) {
      if (artist.videoLinks.isNotEmpty) {
        _videoLinkControllers.addAll(
          artist.videoLinks.map((link) => TextEditingController(text: link)),
        );
      } else {
        _videoLinkControllers.add(TextEditingController());
      }
    }

    ref
        .read(artistProfileEditorProvider(artistId).notifier)
        .initialize(artist, photos);
  }

  Widget _buildForm(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
    Artist? artist,
    List<Photo> photos,
    DistrictData districtData,
    List<String> categories,
    List<String> groupSizes,
    ArtistProfileEditorState editorState,
    String artistId,
  ) {
    final notifier = ref.read(artistProfileEditorProvider(artistId).notifier);

    return Form(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (artist != null) _buildCompletenessIndicator(l10n, editorState),
          const SizedBox(height: 16),

          _buildTextField(
            controller: _nameController,
            label: l10n.profileNameLabel,
            hint: l10n.profileNameHint,
            errorText: editorState.validationErrors['name'],
            onChanged: notifier.updateName,
          ),
          const SizedBox(height: 16),

          _buildMultiSelectChips(
            label: l10n.profileCategoryLabel,
            options: categories,
            selected: editorState.categories,
            onChanged: notifier.updateCategories,
            l10n: l10n,
            errorText: editorState.validationErrors['categories'],
          ),
          const SizedBox(height: 16),

          _buildSingleSelectChips(
            label: l10n.profileGroupSizeLabel,
            options: groupSizes,
            selected: editorState.groupSize,
            onChanged: notifier.updateGroupSize,
            l10n: l10n,
          ),
          const SizedBox(height: 16),

          _buildDistrictSelector(
            label: l10n.profileDistrictsLabel,
            districtData: districtData,
            selected: editorState.districts,
            onChanged: notifier.updateDistricts,
            l10n: l10n,
            errorText: editorState.validationErrors['districts'],
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  controller: _priceFromController,
                  label: l10n.profilePriceFromLabel,
                  hint: l10n.profilePriceFromHint,
                  keyboardType: TextInputType.number,
                  errorText: editorState.validationErrors['priceFrom'],
                  onChanged: (value) =>
                      notifier.updatePriceFrom(int.tryParse(value) ?? 0),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildTextField(
                  controller: _priceNoteController,
                  label: l10n.profilePriceNoteLabel,
                  hint: l10n.profilePriceNoteHint,
                  errorText: null,
                  onChanged: notifier.updatePriceNote,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          _buildTextField(
            controller: _languagesController,
            label: l10n.profileLanguagesLabel,
            hint: l10n.profileLanguagesHint,
            errorText: null,
            onChanged: (value) => notifier.updateLanguages(
              value
                  .split(',')
                  .map((e) => e.trim())
                  .where((e) => e.isNotEmpty)
                  .toList(),
            ),
          ),
          const SizedBox(height: 16),

          _buildBioField(
            controller: _bioController,
            label: l10n.profileBioLabel,
            hint: l10n.profileBioHint,
            errorText: editorState.validationErrors['bio'],
            l10n: l10n,
            onChanged: notifier.updateBio,
          ),
          const SizedBox(height: 16),

          _buildVideoLinksField(
            controllers: _videoLinkControllers,
            label: l10n.profileVideoLinksLabel,
            hint: l10n.profileVideoLinkHint,
            errorText: editorState.validationErrors['videoLinks'],
            l10n: l10n,
            onAdd: () {
              setState(() {
                _videoLinkControllers.add(TextEditingController());
              });
              _updateVideoLinksFromControllers(artistId);
            },
            onRemove: (index) {
              if (_videoLinkControllers.length > 1) {
                setState(() {
                  _videoLinkControllers[index].dispose();
                  _videoLinkControllers.removeAt(index);
                });
                _updateVideoLinksFromControllers(artistId);
              }
            },
            onChanged: () => _updateVideoLinksFromControllers(artistId),
          ),
          const SizedBox(height: 16),

          _buildPhoneField(
            controller: _phoneController,
            label: l10n.profilePhoneLabel,
            hint: l10n.profilePhoneHint,
            warning: l10n.profilePhoneWarning,
            errorText: null,
            onChanged: notifier.updatePhone,
          ),
          const SizedBox(height: 16),

          _buildPhoneField(
            controller: _whatsappController,
            label: l10n.profileWhatsAppLabel,
            hint: l10n.profileWhatsAppHint,
            warning: l10n.profileWhatsAppWarning,
            errorText: null,
            onChanged: notifier.updateWhatsApp,
          ),
          const SizedBox(height: 24),

          if (artist != null)
            PhotoGridEditor(
              photos: editorState.photos,
              onAddPhoto: () => _pickAndAddPhoto(artistId),
              onDeletePhoto: (index) => _deletePhoto(artistId, index),
              onReorderPhotos: notifier.reorderPhotos,
              onSetCover: notifier.setCover,
              syncStates: editorState.photoSyncStates,
            ),
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: editorState.isSaving
                  ? null
                  : () => notifier.saveProfile(context),
              child: editorState.isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.saveProfile),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Future<void> _pickAndAddPhoto(String artistId) async {
    final l10n = AppLocalizations.of(context);
    final notifier = ref.read(artistProfileEditorProvider(artistId).notifier);
    final editorState = ref.read(artistProfileEditorProvider(artistId));

    if (editorState.photos.length >= 4) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.photoMaxLimit)));
      return;
    }

    try {
      final bytes = await PhotoPicker().pickImage();
      if (bytes == null) return;

      final compressed = await PhotoCompressor().compress(bytes);
      final photoRepo = ref.read(main.photoRepositoryProvider);
      final artistRepo = ref.read(main.artistRepositoryProvider);

      final existingArtist = await artistRepo.getArtist(artistId);
      if (existingArtist == null) {
        final defaultArtist = _defaultArtist(artistId);
        await artistRepo.createArtist(
          artistId: artistId,
          artist: defaultArtist,
        );
      }

      final order = editorState.photos.length;
      await photoRepo.addPhoto(
        artistId: artistId,
        compressed: compressed,
        order: order,
      );

      final photoItem = PhotoGridItem(
        id: const Uuid().v4(),
        thumb: compressed.thumb,
        full: compressed.full,
        isCover: order == 0,
      );

      notifier.addPhoto(photoItem);
    } catch (e, stack) {
      debugPrint('ADD PHOTO ERROR: $e\n$stack');
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Photo error: $e')));
      }
    }
  }

  Future<void> _deletePhoto(String artistId, int index) async {
    final notifier = ref.read(artistProfileEditorProvider(artistId).notifier);
    final editorState = ref.read(artistProfileEditorProvider(artistId));
    if (index < 0 || index >= editorState.photos.length) return;

    final photoItem = editorState.photos[index];
    final photoRepo = ref.read(main.photoRepositoryProvider);

    try {
      final isCover = index == 0;
      String? nextThumbBase64;
      if (isCover && editorState.photos.length > 1) {
        final nextPhoto = editorState.photos[1];
        nextThumbBase64 = String.fromCharCodes(nextPhoto.thumb);
      }

      await photoRepo.deletePhoto(
        artistId: artistId,
        photoId: photoItem.id,
        isCover: isCover,
        nextPhotoThumbBase64: nextThumbBase64,
      );

      notifier.deletePhoto(index);
    } catch (_) {
      notifier.deletePhoto(index);
    }
  }

  void _updateVideoLinksFromControllers(String artistId) {
    final notifier = ref.read(artistProfileEditorProvider(artistId).notifier);
    final links = _videoLinkControllers
        .map((c) => c.text.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    notifier.updateVideoLinks(links);
  }

  Widget _buildCompletenessIndicator(
    AppLocalizations l10n,
    ArtistProfileEditorState state,
  ) {
    final missingFields = state.missingFields;
    final isComplete = missingFields.isEmpty;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isComplete ? Icons.check_circle : Icons.info_outline,
                  color: isComplete ? AppColors.river : AppColors.muted,
                ),
                const SizedBox(width: 8),
                Text(
                  l10n.profileCompletenessTitle,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              isComplete
                  ? l10n.profileCompletenessComplete
                  : l10n.profileCompletenessMissing(missingFields.join(', ')),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    String? errorText,
    required void Function(String) onChanged,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        errorText: errorText,
        border: const OutlineInputBorder(
          borderSide: AppBorders.line,
          borderRadius: AppRadii.formField,
        ),
      ),
      onChanged: onChanged,
    );
  }

  Widget _buildMultiSelectChips({
    required String label,
    required List<String> options,
    required List<String> selected,
    required void Function(List<String>) onChanged,
    required AppLocalizations l10n,
    String? errorText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.map((option) {
            final isSelected = selected.contains(option);
            final displayText = _getLocalizedString(l10n, option);
            return FilterChip(
              label: Text(displayText),
              selected: isSelected,
              onSelected: (isSelectedNow) {
                final newSelected = List<String>.from(selected);
                if (isSelectedNow) {
                  newSelected.add(option);
                } else {
                  newSelected.remove(option);
                }
                onChanged(newSelected);
              },
            );
          }).toList(),
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              errorText,
              style: TextStyle(
                color: AppColors.red,
                fontSize: AppTextSizes.chip,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSingleSelectChips({
    required String label,
    required List<String> options,
    required String selected,
    required void Function(String) onChanged,
    required AppLocalizations l10n,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.map((option) {
            final isSelected = selected == option;
            final displayText = _getLocalizedString(l10n, option);
            return ChoiceChip(
              label: Text(displayText),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) onChanged(option);
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  String _getLocalizedString(AppLocalizations l10n, String key) {
    switch (key) {
      case 'categoryBihuDancer':
      case 'categoriesBihuDancer':
        return l10n.categoryBihuDancer;
      case 'categoryDhulia':
      case 'categoriesDhulia':
        return l10n.categoryDhulia;
      case 'categoryDhol':
      case 'categoriesDhol':
        return l10n.categoryDhol;
      case 'categoryPepaPlayer':
      case 'categoriesPepaPlayer':
        return l10n.categoryPepaPlayer;
      case 'categoryGogona':
      case 'categoriesGogona':
        return l10n.categoryGogona;
      case 'categoryToka':
      case 'categoriesToka':
        return l10n.categoryToka;
      case 'categoryBihuTroupe':
      case 'categoriesBihuTroupe':
        return l10n.categoryBihuTroupe;
      case 'categoryBand':
      case 'categoriesBand':
        return l10n.categoryBand;
      case 'categoryOther':
      case 'categoriesOther':
        return l10n.categoryOther;
      case 'groupSizeSolo':
        return l10n.groupSizeSolo;
      case 'groupSize2to5':
        return l10n.groupSize2to5;
      case 'groupSize6to15':
        return l10n.groupSize6to15;
      case 'groupSize15Plus':
        return l10n.groupSize15Plus;
      case 'stateAssam':
      case 'assam':
        return l10n.stateAssam;
      case 'stateArunachalPradesh':
      case 'arunachal_pradesh':
        return l10n.stateArunachalPradesh;
      case 'stateManipur':
      case 'manipur':
        return l10n.stateManipur;
      case 'stateMeghalaya':
      case 'meghalaya':
        return l10n.stateMeghalaya;
      case 'stateMizoram':
      case 'mizoram':
        return l10n.stateMizoram;
      case 'stateNagaland':
      case 'nagaland':
        return l10n.stateNagaland;
      case 'stateSikkim':
      case 'sikkim':
        return l10n.stateSikkim;
      case 'stateTripura':
      case 'tripura':
        return l10n.stateTripura;
      default:
        if (key.toLowerCase().startsWith('state')) {
          final cleanKey = key.substring(5).replaceAll('_', '').toLowerCase();
          switch (cleanKey) {
            case 'assam': return l10n.stateAssam;
            case 'arunachalpradesh': return l10n.stateArunachalPradesh;
            case 'manipur': return l10n.stateManipur;
            case 'meghalaya': return l10n.stateMeghalaya;
            case 'mizoram': return l10n.stateMizoram;
            case 'nagaland': return l10n.stateNagaland;
            case 'sikkim': return l10n.stateSikkim;
            case 'tripura': return l10n.stateTripura;
          }
        }
        return formatEnumKey(key);
    }
  }

  Widget _buildDistrictSelector({
    required String label,
    required DistrictData districtData,
    required List<String> selected,
    required void Function(List<String>) onChanged,
    required AppLocalizations l10n,
    String? errorText,
  }) {
    final stateEntries = districtData.districtsByState.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        Column(
          children: stateEntries.map((entry) {
            final stateKey = entry.key;
            final districts = entry.value;
            final stateLabel = _getLocalizedString(l10n, 'state$stateKey');

            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ExpansionTile(
                title: Text(stateLabel),
                subtitle: Text('${districts.length} districts'),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: districts.map((district) {
                        final isSelected = selected.contains(district);
                        return FilterChip(
                          label: Text(formatDistrict(district)),
                          selected: isSelected,
                          onSelected: (isSelectedNow) {
                            final newSelected = List<String>.from(selected);
                            if (isSelectedNow) {
                              newSelected.add(district);
                            } else {
                              newSelected.remove(district);
                            }
                            onChanged(newSelected);
                          },
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              errorText,
              style: TextStyle(
                color: AppColors.red,
                fontSize: AppTextSizes.chip,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildBioField({
    required TextEditingController controller,
    required String label,
    required String hint,
    String? errorText,
    required AppLocalizations l10n,
    required void Function(String) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: controller,
          maxLines: 4,
          maxLength: 300,
          decoration: InputDecoration(
            labelText: label,
            hintText: hint,
            errorText: errorText,
            border: const OutlineInputBorder(
              borderSide: AppBorders.line,
              borderRadius: AppRadii.formField,
            ),
            counterText: '${controller.text.length}/300',
          ),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildVideoLinksField({
    required List<TextEditingController> controllers,
    required String label,
    required String hint,
    String? errorText,
    required AppLocalizations l10n,
    required VoidCallback onAdd,
    required void Function(int) onRemove,
    required void Function() onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: Theme.of(context).textTheme.titleSmall),
            if (controllers.length < 3)
              TextButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add, size: 18),
                label: Text(l10n.addVideoLink),
              ),
          ],
        ),
        const SizedBox(height: 8),
        ...controllers.asMap().entries.map((entry) {
          final index = entry.key;
          final controller = entry.value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: controller,
                    decoration: InputDecoration(
                      hintText: hint,
                      errorText: index == controllers.length - 1
                          ? errorText
                          : null,
                      border: const OutlineInputBorder(
              borderSide: AppBorders.line,
              borderRadius: AppRadii.formField,
            ),
                      prefixIcon: const Icon(Icons.link),
                    ),
                    onChanged: (_) => onChanged(),
                  ),
                ),
                if (controllers.length > 1)
                  IconButton(
                    onPressed: () => onRemove(index),
                    icon: const Icon(Icons.remove_circle_outline),
                    tooltip: l10n.removeVideoLink,
                  ),
              ],
            ),
          );
        }),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              errorText,
              style: TextStyle(
                color: AppColors.red,
                fontSize: AppTextSizes.chip,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPhoneField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required String warning,
    String? errorText,
    required void Function(String) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: controller,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            labelText: label,
            hintText: hint,
            errorText: errorText,
            border: const OutlineInputBorder(
              borderSide: AppBorders.line,
              borderRadius: AppRadii.formField,
            ),
          ),
          onChanged: onChanged,
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              size: AppTextSizes.body,
              color: AppColors.muted,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                warning,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: AppColors.muted),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
