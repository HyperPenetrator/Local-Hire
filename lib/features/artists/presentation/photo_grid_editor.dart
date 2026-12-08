import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vector_math/vector_math_64.dart';

import 'package:dhulia/core/sync/sync_chip.dart';
import 'package:dhulia/core/sync/sync_state.dart';
import 'package:dhulia/l10n/app_localizations.dart';

class PhotoGridEditor extends ConsumerStatefulWidget {
  const PhotoGridEditor({
    super.key,
    required this.photos,
    required this.onAddPhoto,
    required this.onDeletePhoto,
    required this.onReorderPhotos,
    required this.onSetCover,
    this.maxPhotos = 4,
    this.syncStates = const {},
  });

  final List<PhotoGridItem> photos;
  final VoidCallback onAddPhoto;
  final void Function(int index) onDeletePhoto;
  final void Function(List<PhotoGridItem> newOrder) onReorderPhotos;
  final void Function(int index) onSetCover;
  final int maxPhotos;
  final Map<int, SyncState> syncStates;

  @override
  ConsumerState<PhotoGridEditor> createState() => _PhotoGridEditorState();
}

class PhotoGridItem {
  const PhotoGridItem({
    required this.id,
    required this.thumb,
    required this.full,
    this.isCover = false,
  });

  final String id;
  final Uint8List thumb;
  final Uint8List full;
  final bool isCover;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PhotoGridItem &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          isCover == other.isCover;

  @override
  int get hashCode => id.hashCode ^ isCover.hashCode;
}

class _PhotoGridEditorState extends ConsumerState<PhotoGridEditor> {
  late List<PhotoGridItem> _photos;

  @override
  void initState() {
    super.initState();
    _photos = List.from(widget.photos);
  }

  @override
  void didUpdateWidget(covariant PhotoGridEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listEquals(widget.photos, oldWidget.photos)) {
      _photos = List.from(widget.photos);
    }
  }

  void _handleReorder(int oldIndex, int newIndex) {
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }
    final item = _photos.removeAt(oldIndex);
    _photos.insert(newIndex, item);

    final updatedPhotos = _photos.asMap().entries.map((entry) {
      final index = entry.key;
      final photo = entry.value;
      return PhotoGridItem(
        id: photo.id,
        thumb: photo.thumb,
        full: photo.full,
        isCover: index == 0,
      );
    }).toList();

    setState(() {
      _photos = updatedPhotos;
    });

    widget.onReorderPhotos(updatedPhotos);
  }

  void _handleDelete(int index) {
    if (_photos.length <= 1) return;

    final isCover = index == 0;
    _photos.removeAt(index);

    final updatedPhotos = _photos.asMap().entries.map((entry) {
      final newIndex = entry.key;
      final photo = entry.value;
      return PhotoGridItem(
        id: photo.id,
        thumb: photo.thumb,
        full: photo.full,
        isCover: newIndex == 0,
      );
    }).toList();

    setState(() {
      _photos = updatedPhotos;
    });

    widget.onDeletePhoto(index);
    if (isCover && updatedPhotos.isNotEmpty) {
      widget.onSetCover(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: List.generate(widget.maxPhotos, (index) {
            if (index < _photos.length) {
              return _PhotoSlot(
                key: ValueKey(_photos[index].id),
                index: index,
                photo: _photos[index],
                syncState: widget.syncStates[index] ?? SyncState.synced,
                onDelete: () => _handleDelete(index),
                onSetCover: () => widget.onSetCover(index),
                onReorder: _handleReorder,
              );
            } else if (_photos.length < widget.maxPhotos && index == _photos.length) {
              return _AddPhotoSlot(
                key: const ValueKey('add_slot'),
                onTap: widget.onAddPhoto,
                label: l10n.photoAdd,
              );
            } else {
              return const SizedBox.shrink();
            }
          }),
        ),
        if (_photos.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              l10n.photoMaxLimit,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}

class _PhotoSlot extends StatefulWidget {
  const _PhotoSlot({
    super.key,
    required this.index,
    required this.photo,
    required this.syncState,
    required this.onDelete,
    required this.onSetCover,
    required this.onReorder,
  });

  final int index;
  final PhotoGridItem photo;
  final SyncState syncState;
  final VoidCallback onDelete;
  final VoidCallback onSetCover;
  final void Function(int oldIndex, int newIndex) onReorder;

  @override
  State<_PhotoSlot> createState() => _PhotoSlotState();
}

class _PhotoSlotState extends State<_PhotoSlot> {
  bool _isDragging = false;

  @override
  Widget build(BuildContext context) {
    return LongPressDraggable<_PhotoSlotState>(
      data: this,
      onDragStarted: () => setState(() => _isDragging = true),
      onDraggableCanceled: (_, _) => setState(() => _isDragging = false),
      onDragEnd: (_) => setState(() => _isDragging = false),
      feedback: _buildPhotoCard(isDragging: true),
      childWhenDragging: Opacity(
        opacity: 0.3,
        child: _buildPhotoCard(isDragging: false),
      ),
      child: DragTarget<_PhotoSlotState>(
        onAcceptWithDetails: (details) {
          if (details.data != this) {
            widget.onReorder(details.data.widget.index, widget.index);
          }
        },
        builder: (context, candidateData, rejectedData) {
          final isTarget = candidateData.isNotEmpty;
          final transform = isTarget
              ? (Matrix4.identity()..scaleByVector3(Vector3(1.05, 1.05, 1.05)))
              : Matrix4.identity();
          return Container(
            transform: transform,
            child: _buildPhotoCard(isDragging: _isDragging),
          );
        },
      ),
    );
  }

  Widget _buildPhotoCard({required bool isDragging}) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    final image = widget.photo.thumb.isNotEmpty
        ? Image.memory(
            widget.photo.thumb,
            width: 96,
            height: 96,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            errorBuilder: (_, __, ___) => Container(
              width: 96,
              height: 96,
              color: theme.colorScheme.surfaceContainerHighest,
              child: const Icon(Icons.image),
            ),
          )
        : Container(
            width: 96,
            height: 96,
            color: theme.colorScheme.surfaceContainerHighest,
            child: const Icon(Icons.image),
          );

    return Material(
      elevation: isDragging ? 8 : 2,
      borderRadius: BorderRadius.circular(12),
      color: theme.colorScheme.surfaceContainerHighest,
      child: Container(
        width: 96,
        height: 120,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: widget.photo.isCover
                ? theme.colorScheme.primary
                : theme.colorScheme.outlineVariant,
            width: widget.photo.isCover ? 2 : 1,
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(11),
              child: image,
            ),
            Positioned(
              top: 4,
              left: 4,
              child: DragHandle(
                onDragStarted: () => setState(() => _isDragging = true),
                onDragEnd: () => setState(() => _isDragging = false),
              ),
            ),
            if (widget.photo.isCover)
              Positioned(
                top: 4,
                right: 4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    l10n.photoCover,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            Positioned(
              bottom: 4,
              left: 4,
              right: 4,
              child: SyncChip(state: widget.syncState),
            ),
            Positioned(
              bottom: 4,
              right: 4,
              child: InkWell(
                onTap: widget.onDelete,
                borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.errorContainer.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  child: Icon(
                    Icons.delete_outline,
                    size: 16,
                    color: theme.colorScheme.onErrorContainer,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DragHandle extends StatelessWidget {
  const DragHandle({
    super.key,
    required this.onDragStarted,
    required this.onDragEnd,
  });

  final VoidCallback onDragStarted;
  final VoidCallback onDragEnd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: () {},
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          Icons.drag_indicator,
          size: 18,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _AddPhotoSlot extends StatelessWidget {
  const _AddPhotoSlot({
    super.key,
    required this.onTap,
    required this.label,
  });

  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 96,
        height: 120,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: theme.colorScheme.outlineVariant,
            width: 2,
            strokeAlign: BorderSide.strokeAlignInside,
          ),
          color: theme.colorScheme.surfaceContainerHighest,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_photo_alternate_outlined,
              size: 32,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
