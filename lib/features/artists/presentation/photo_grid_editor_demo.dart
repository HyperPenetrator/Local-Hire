import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:dhulia/core/sync/sync_state.dart';
import 'package:dhulia/features/artists/presentation/photo_grid_editor.dart';
import 'package:dhulia/l10n/app_localizations.dart';

class PhotoGridEditorDemoScreen extends ConsumerStatefulWidget {
  const PhotoGridEditorDemoScreen({super.key});

  @override
  ConsumerState<PhotoGridEditorDemoScreen> createState() => _PhotoGridEditorDemoScreenState();
}

class _PhotoGridEditorDemoScreenState extends ConsumerState<PhotoGridEditorDemoScreen> {
  final List<PhotoGridItem> _photos = [];
  final Map<int, SyncState> _syncStates = {};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.photoAdd),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _photos.length < 4 ? _addDemoPhoto : null,
            tooltip: l10n.photoAdd,
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: PhotoGridEditor(
            photos: _photos,
            syncStates: _syncStates,
            onAddPhoto: _addDemoPhoto,
            onDeletePhoto: _deletePhoto,
            onReorderPhotos: _reorderPhotos,
            onSetCover: _setCover,
          ),
        ),
      ),
    );
  }

  void _addDemoPhoto() {
    if (_photos.length >= 4) return;

    final colors = [
      Colors.red,
      Colors.blue,
      Colors.green,
      Colors.orange,
    ];

    final color = colors[_photos.length % colors.length];
    final thumb = _generateSolidColorImage(color, 320, 320);
    final full = _generateSolidColorImage(color, 1024, 1024);

    setState(() {
      final newPhoto = PhotoGridItem(
        id: 'demo-${DateTime.now().millisecondsSinceEpoch}',
        thumb: thumb,
        full: full,
        isCover: _photos.isEmpty,
      );
      _photos.add(newPhoto);
      _syncStates[_photos.length - 1] = SyncState.synced;
    });
  }

  void _deletePhoto(int index) {
    setState(() {
      _photos.removeAt(index);
      _syncStates.remove(index);
      _syncStates.clear();
      for (int i = 0; i < _photos.length; i++) {
        _syncStates[i] = SyncState.synced;
      }
    });
  }

  void _reorderPhotos(List<PhotoGridItem> newOrder) {
    setState(() {
      _photos.clear();
      _photos.addAll(newOrder);
      _syncStates.clear();
      for (int i = 0; i < _photos.length; i++) {
        _syncStates[i] = SyncState.synced;
      }
    });
  }

  void _setCover(int index) {
    setState(() {
      for (int i = 0; i < _photos.length; i++) {
        final photo = _photos[i];
        _photos[i] = PhotoGridItem(
          id: photo.id,
          thumb: photo.thumb,
          full: photo.full,
          isCover: i == index,
        );
      }
    });
  }

  Uint8List _generateSolidColorImage(Color color, int width, int height) {
    final buffer = Uint8List(width * height * 4);
    final r = (color.r * 255).toInt();
    final g = (color.g * 255).toInt();
    final b = (color.b * 255).toInt();
    final a = (color.a * 255).toInt();

    for (int i = 0; i < width * height; i++) {
      buffer[i * 4] = r;
      buffer[i * 4 + 1] = g;
      buffer[i * 4 + 2] = b;
      buffer[i * 4 + 3] = a;
    }

    return buffer;
  }
}
