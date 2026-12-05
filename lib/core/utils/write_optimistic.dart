import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:dhulia/core/errors/app_error.dart';
import 'package:dhulia/core/utils/id_generator.dart';

class OptimisticWriteResult<T> {
  OptimisticWriteResult({
    required this.id,
    required this.future,
    required this.onSuccess,
    required this.onError,
  });

  final String id;
  final Future<void> future;
  final void Function(T) onSuccess;
  final void Function(AppError) onError;
}

OptimisticWriteResult<T> writeOptimistic<T>({
  required FirebaseFirestore firestore,
  required String collection,
  required String id,
  required Map<String, Object?> data,
  required T Function() createLocalModel,
  void Function(T)? onSuccess,
  void Function(AppError)? onError,
}) {
  final localModel = createLocalModel();

  final future = firestore.collection(collection).doc(id).set(data).then(
    (_) => onSuccess?.call(localModel),
    onError: (error) => onError?.call(mapFirebaseException(error)),
  );

  return OptimisticWriteResult<T>(
    id: id,
    future: future,
    onSuccess: onSuccess ?? (_) {},
    onError: onError ?? (_) {},
  );
}

OptimisticWriteResult<T> writeOptimisticUpdate<T>({
  required FirebaseFirestore firestore,
  required String collection,
  required String id,
  required Map<String, Object?> data,
  required T Function() createLocalModel,
  void Function(T)? onSuccess,
  void Function(AppError)? onError,
}) {
  final localModel = createLocalModel();

  final future = firestore.collection(collection).doc(id).update(data).then(
    (_) => onSuccess?.call(localModel),
    onError: (error) => onError?.call(mapFirebaseException(error)),
  );

  return OptimisticWriteResult<T>(
    id: id,
    future: future,
    onSuccess: onSuccess ?? (_) {},
    onError: onError ?? (_) {},
  );
}

OptimisticWriteResult<T> writeOptimisticWithId<T>({
  required FirebaseFirestore firestore,
  required String collection,
  required IdGenerator idGenerator,
  required Map<String, Object?> Function(String id) dataBuilder,
  required T Function(String id) createLocalModel,
  void Function(T)? onSuccess,
  void Function(AppError)? onError,
}) {
  final id = idGenerator.generate();
  final data = dataBuilder(id);
  final localModel = createLocalModel(id);

  final future = firestore.collection(collection).doc(id).set(data).then(
    (_) => onSuccess?.call(localModel),
    onError: (error) => onError?.call(mapFirebaseException(error)),
  );

  return OptimisticWriteResult<T>(
    id: id,
    future: future,
    onSuccess: onSuccess ?? (_) {},
    onError: onError ?? (_) {},
  );
}