import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:dhulia/core/connectivity/connectivity_service.dart';
import 'package:dhulia/core/errors/app_error.dart';
import 'package:dhulia/core/utils/formatters.dart';
import 'package:dhulia/core/utils/id_generator.dart';
import 'package:dhulia/core/utils/write_optimistic.dart';
import 'package:dhulia/core/widgets.dart';
import 'package:dhulia/features/artists/domain/artist_model.dart';
import 'package:dhulia/features/auth/presentation/auth_controller.dart';
import 'package:dhulia/features/booking/domain/booking_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:dhulia/l10n/app_localizations.dart';
import 'package:dhulia/main.dart' as app_main;

final _artistProvider = StreamProvider.family<Artist?, String>((ref, artistId) {
  final repository = ref.watch(app_main.artistRepositoryProvider);
  return repository.watchArtist(artistId);
});

class BookingRequestScreen extends ConsumerStatefulWidget {
  const BookingRequestScreen({super.key, required this.artistId});

  final String artistId;

  @override
  ConsumerState<BookingRequestScreen> createState() =>
      _BookingRequestScreenState();
}

class _BookingRequestScreenState extends ConsumerState<BookingRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _locationController = TextEditingController();
  final _audienceController = TextEditingController();
  final _noteController = TextEditingController();

  DateTime? _selectedDate;
  String? _selectedEventType;
  String? _selectedDistrict;
  bool _isSubmitting = false;
  String? _whatsAppUrl;
  OptimisticWriteResult<Booking>? _writeResult;
  bool _showToast = false;

  static const List<String> _eventTypes = [
    'wedding',
    'bihu_function',
    'puja',
    'college_fest',
    'private_party',
    'other',
  ];

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  @override
  void dispose() {
    _locationController.dispose();
    _audienceController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _loadUserProfile() async {
    _audienceController.text = '50';
  }

  String _eventTypeLabel(String eventType, AppLocalizations l10n) {
    switch (eventType) {
      case 'wedding':
        return l10n.bookingRequestEventTypeWedding;
      case 'bihu_function':
        return l10n.bookingRequestEventTypeBihu;
      case 'puja':
        return l10n.bookingRequestEventTypePuja;
      case 'college_fest':
        return l10n.bookingRequestEventTypeCollegeFest;
      case 'private_party':
        return l10n.bookingRequestEventTypePrivateParty;
      case 'other':
        return l10n.bookingRequestEventTypeOther;
      default:
        return eventType;
    }
  }

  bool _isDateAvailable(DateTime date, Artist artist) {
    final isoDate = DateFormat('yyyy-MM-dd').format(date);
    return !artist.unavailableDates.contains(isoDate);
  }

  Future<void> _pickDate(Artist artist) async {
    final now = DateTime.now();
    final initialDate = _selectedDate ?? now.add(const Duration(days: 1));
    final firstDate = now.add(const Duration(days: 1));
    final lastDate = now.add(const Duration(days: 365 * 2));

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate.isBefore(firstDate) ? firstDate : initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      selectableDayPredicate: (day) => _isDateAvailable(day, artist),
      helpText: AppLocalizations.of(context).bookingRequestDateHint,
    );

    if (picked != null && mounted) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _submit(Artist artist) async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).bookingRequestDateHint),
        ),
      );
      return;
    }
    if (_selectedEventType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).bookingRequestEventTypeHint,
          ),
        ),
      );
      return;
    }
    if (_selectedDistrict == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).bookingRequestDistrictHint,
          ),
        ),
      );
      return;
    }
    if (_locationController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).bookingRequestLocationHint,
          ),
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final authUser = ref.read(authControllerProvider).user;
      final firebaseUser = FirebaseAuth.instance.currentUser;
      final customerId = authUser?.uid ?? firebaseUser?.uid ?? '';
      final customerPhone = authUser?.phone ?? firebaseUser?.phoneNumber ?? '';

      if (customerId.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).signInError)),
        );
        setState(() {
          _isSubmitting = false;
        });
        return;
      }

      final rawCustomerName = authUser?.name ?? firebaseUser?.displayName ?? '';
      final customerName = rawCustomerName.trim().isNotEmpty ? rawCustomerName.trim() : null;
      final artistName = artist.name.trim().isNotEmpty ? artist.name.trim() : null;

      final bookingId = const IdGenerator().generate();

      final booking = Booking(
        id: bookingId,
        customerId: customerId,
        artistId: artist.id,
        customerName: customerName,
        artistName: artistName,
        date: DateFormat('yyyy-MM-dd').format(_selectedDate!),
        eventType: _selectedEventType!,
        district: _selectedDistrict!,
        locationText: _locationController.text.trim(),
        customerPhone: customerPhone,
        audienceSize: int.tryParse(_audienceController.text.trim()) ?? 0,
        note: _noteController.text.trim(),
        status: BookingStatus.pending,
        offeredPrice: null,
        createdAt: Timestamp.now(),
        updatedAt: Timestamp.now(),
      );

      final repository = ref.read(app_main.bookingRepositoryProvider);
      _writeResult = repository.createBookingOptimistic(
        booking: booking,
        onSuccess: (b) {
          if (mounted) {
            _buildWhatsAppUrl(b, artist);
            setState(() {
              _showToast = true;
              _isSubmitting = false;
            });
          }
        },
        onError: (error) {
          if (mounted) {
            final message = error is AppError
                ? error.localizedMessage(AppLocalizations.of(context))
                : AppLocalizations.of(context).errorUnknown;
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(message)));
            setState(() {
              _isSubmitting = false;
            });
          }
        },
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).errorUnknown)),
        );
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _buildWhatsAppUrl(Booking booking, Artist artist) {
    final l10n = AppLocalizations.of(context);
    final eventTypeLabel = _eventTypeLabel(booking.eventType, l10n);
    final message =
        'Booking request for $eventTypeLabel on ${booking.date} at ${booking.locationText}, ${booking.district}. Please check the Dhulia app for details.';
    final encodedMessage = Uri.encodeComponent(message);
    _whatsAppUrl = 'https://wa.me/${artist.whatsapp}?text=$encodedMessage';
  }

  Future<void> _launchWhatsApp(BuildContext context) async {
    if (_whatsAppUrl == null) return;
    try {
      await launchUrl(
        Uri.parse(_whatsAppUrl!),
        mode: LaunchMode.platformDefault,
      );
      if (context.mounted) Navigator.pop(context);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).errorUnknown)),
        );
      }
    }
  }

  void _dismissToast() {
    setState(() {
      _showToast = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isOnline = ref.watch(isOnlineProvider);

    final artistAsync = ref.watch(_artistProvider(widget.artistId));

    return Scaffold(
      backgroundColor: AppColors.bone,
      appBar: AppBar(
        backgroundColor: AppColors.bone,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          artistAsync.valueOrNull != null
              ? '${l10n.bookingRequestTitle} ${artistAsync.valueOrNull!.name}'
              : l10n.bookingRequestTitle,
          style: Theme.of(context).textTheme.displayMedium,
        ),
      ),
      body: Stack(
        children: [
          artistAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) {
              final appError = error is AppError
                  ? error
                  : mapFirebaseException(error);
              return _buildErrorState(
                l10n,
                appError.localizedMessage(l10n),
                ref,
              );
            },
            data: (artist) {
              if (artist == null) {
                return _buildErrorState(
                  l10n,
                  l10n.errorNotFound,
                  ref,
                  icon: Icons.people_outline,
                );
              }
              return _BookingForm(
                artist: artist,
                formKey: _formKey,
                locationController: _locationController,
                audienceController: _audienceController,
                noteController: _noteController,
                selectedDate: _selectedDate,
                selectedEventType: _selectedEventType,
                selectedDistrict: _selectedDistrict,
                isSubmitting: _isSubmitting,
                writeResult: _writeResult,
                eventTypes: _eventTypes,
                eventTypeLabel: _eventTypeLabel,
                isDateAvailable: (date) => _isDateAvailable(date, artist),
                onPickDate: () => _pickDate(artist),
                onEventTypeChanged: (value) =>
                    setState(() => _selectedEventType = value),
                onDistrictChanged: (value) =>
                    setState(() => _selectedDistrict = value),
                onSubmit: () => _submit(artist),
                onWhatsAppLaunch: _whatsAppUrl != null
                    ? () => _launchWhatsApp(context)
                    : null,
                showToast: _showToast,
                onDismissToast: _dismissToast,
                isOnline: isOnline,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(
    AppLocalizations l10n,
    String message,
    WidgetRef ref, {
    IconData? icon,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon ?? Icons.error_outline, size: 48, color: AppColors.muted),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 12),
            PrimaryButton(
              onPressed: () => ref.invalidate(_artistProvider(widget.artistId)),
              child: Text(l10n.retry),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookingForm extends StatelessWidget {
  const _BookingForm({
    required this.artist,
    required this.formKey,
    required this.locationController,
    required this.audienceController,
    required this.noteController,
    required this.selectedDate,
    required this.selectedEventType,
    required this.selectedDistrict,
    required this.isSubmitting,
    required this.writeResult,
    required this.eventTypes,
    required this.eventTypeLabel,
    required this.isDateAvailable,
    required this.onPickDate,
    required this.onEventTypeChanged,
    required this.onDistrictChanged,
    required this.onSubmit,
    this.onWhatsAppLaunch,
    required this.showToast,
    required this.onDismissToast,
    required this.isOnline,
  });

  final Artist artist;
  final GlobalKey<FormState> formKey;
  final TextEditingController locationController;
  final TextEditingController audienceController;
  final TextEditingController noteController;
  final DateTime? selectedDate;
  final String? selectedEventType;
  final String? selectedDistrict;
  final bool isSubmitting;
  final OptimisticWriteResult<Booking>? writeResult;
  final List<String> eventTypes;
  final String Function(String, AppLocalizations) eventTypeLabel;
  final bool Function(DateTime) isDateAvailable;
  final VoidCallback onPickDate;
  final ValueChanged<String?> onEventTypeChanged;
  final ValueChanged<String?> onDistrictChanged;
  final VoidCallback onSubmit;
  final VoidCallback? onWhatsAppLaunch;
  final bool showToast;
  final VoidCallback onDismissToast;
  final bool isOnline;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Stack(
      children: [
        Column(
          children: [
            const GamosaBand(),
            Expanded(
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenSide,
                    0,
                    AppSpacing.screenSide,
                    16,
                  ),
                  child: Column(
                    children: [
                      _buildDateField(context, l10n, theme),
                      const SizedBox(height: 16),
                      _buildEventTypeChips(context, l10n),
                      const SizedBox(height: 16),
                      _buildDistrictField(context, l10n),
                      const SizedBox(height: 16),
                      _buildLocationField(context, l10n),
                      const SizedBox(height: 16),
                      _buildAudienceField(context, l10n),
                      const SizedBox(height: 16),
                      _buildNoteField(context, l10n),
                      const SizedBox(height: 16),
                      _buildInfoBox(context, l10n),
                      const SizedBox(height: 16),
                      PrimaryButton(
                        isFullWidth: true,
                        onPressed: isSubmitting ? null : onSubmit,
                        isLoading: isSubmitting,
                        child: Text(
                          isSubmitting
                              ? l10n.bookingRequestSubmitting
                              : l10n.bookingRequestSubmit,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        if (showToast)
          Positioned(
            bottom: 16,
            left: 16,
            right: 16,
            child: ToastMessage(
              message: isOnline
                  ? l10n.bookingRequestSuccess
                  : l10n.bookingRequestToastMessage,
              actionLabel: l10n.bookingRequestWhatsAppButton,
              onAction: onWhatsAppLaunch,
            ),
          ),
      ],
    );
  }

  Widget _buildDateField(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.bookingRequestDateLabel,
          style: theme.textTheme.labelMedium!.copyWith(
            fontSize: AppTextSizes.chip,
            color: AppColors.muted,
          ),
        ),
        const SizedBox(height: 4),
        InkWell(
          onTap: onPickDate,
          borderRadius: AppRadii.formField,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.paper,
              borderRadius: AppRadii.formField,
              border: Border.all(color: AppColors.line),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    selectedDate != null
                        ? DateFormat('EEE, MMM d, yyyy').format(selectedDate!)
                        : l10n.bookingRequestDateHint,
                    style: TextStyle(
                      fontSize: AppTextSizes.body,
                      color: selectedDate != null
                          ? AppColors.ink
                          : AppColors.muted,
                    ),
                  ),
                ),
                Icon(Icons.calendar_today, color: AppColors.muted, size: 20),
              ],
            ),
          ),
        ),
        if (selectedDate != null && !isDateAvailable(selectedDate!))
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              l10n.bookingRequestDateUnavailable,
              style: TextStyle(color: AppColors.redDark, fontSize: 12),
            ),
          )
        else if (selectedDate != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              l10n.bookingRequestDateAvailable,
              style: TextStyle(color: AppColors.river, fontSize: AppTextSizes.smLabel),
            ),
          ),
      ],
    );
  }

  Widget _buildEventTypeChips(BuildContext context, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.bookingRequestEventTypeLabel,
          style: Theme.of(context).textTheme.labelMedium!
              .copyWith(fontSize: AppTextSizes.chip, color: AppColors.muted),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: eventTypes.map((type) {
            final isSelected = selectedEventType == type;
            return CategoryChip(
              label: eventTypeLabel(type, l10n),
              isSelected: isSelected,
              onTap: () => onEventTypeChanged(type),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDistrictField(BuildContext context, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.bookingRequestDistrictLabel,
          style: Theme.of(context).textTheme.labelMedium!
              .copyWith(fontSize: AppTextSizes.chip, color: AppColors.muted),
        ),
        const SizedBox(height: 4),
        DropdownButtonFormField<String>(
          initialValue: selectedDistrict,
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.paper,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            border: OutlineInputBorder(
              borderRadius: AppRadii.formField,
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: AppRadii.formField,
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: AppRadii.formField,
              borderSide: AppBorders.river,
            ),
          ),
          items: artist.districts.map((district) {
            return DropdownMenuItem(
              value: district,
              child: Text(formatDistrict(district)),
            );
          }).toList(),
          onChanged: onDistrictChanged,
          validator: (value) =>
              value == null ? l10n.bookingRequestDistrictHint : null,
        ),
      ],
    );
  }

  Widget _buildLocationField(BuildContext context, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.bookingRequestLocationLabel,
          style: Theme.of(context).textTheme.labelMedium!
              .copyWith(fontSize: AppTextSizes.chip, color: AppColors.muted),
        ),
        const SizedBox(height: 4),
        TextFormField(
          controller: locationController,
          decoration: InputDecoration(
            hintText: l10n.bookingRequestLocationHint,
            filled: true,
            fillColor: AppColors.paper,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            border: OutlineInputBorder(
              borderRadius: AppRadii.formField,
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: AppRadii.formField,
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: AppRadii.formField,
              borderSide: AppBorders.river,
            ),
          ),
          validator: (value) => value?.trim().isEmpty ?? true
              ? l10n.bookingRequestLocationHint
              : null,
        ),
      ],
    );
  }

  Widget _buildAudienceField(BuildContext context, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.bookingRequestAudienceLabel,
          style: Theme.of(context).textTheme.labelMedium!
              .copyWith(fontSize: AppTextSizes.chip, color: AppColors.muted),
        ),
        const SizedBox(height: 4),
        TextFormField(
          controller: audienceController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: l10n.bookingRequestAudienceHint,
            filled: true,
            fillColor: AppColors.paper,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            border: OutlineInputBorder(
              borderRadius: AppRadii.formField,
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: AppRadii.formField,
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: AppRadii.formField,
              borderSide: AppBorders.river,
            ),
          ),
          validator: (value) {
            if (value?.trim().isEmpty ?? true) {
              return l10n.bookingRequestAudienceHint;
            }
            if (int.tryParse(value!) == null) {
              return 'Enter a valid number';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildNoteField(BuildContext context, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.bookingRequestNoteLabel,
          style: Theme.of(context).textTheme.labelMedium!
              .copyWith(fontSize: AppTextSizes.chip, color: AppColors.muted),
        ),
        const SizedBox(height: 4),
        TextFormField(
          controller: noteController,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: l10n.bookingRequestNoteHint,
            filled: true,
            fillColor: AppColors.paper,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            border: OutlineInputBorder(
              borderRadius: AppRadii.formField,
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: AppRadii.formField,
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: AppRadii.formField,
              borderSide: AppBorders.river,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoBox(BuildContext context, AppLocalizations l10n) {
    return InfoBox(
      child: Text(
        l10n.bookingRequestPhoneLabel,
        style: Theme.of(context).textTheme.bodySmall!
            .copyWith(fontSize: 12, color: AppColors.ink),
      ),
    );
  }
}
