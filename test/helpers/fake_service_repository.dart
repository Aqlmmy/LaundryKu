import 'dart:async';

import 'package:laundryku/data/models/laundry_service_model.dart';
import 'package:laundryku/data/repositories/service_repository.dart';

/// Fake [ServiceRepository] untuk pengujian unit dan widget tanpa Firestore nyata.
class FakeServiceRepository extends ServiceRepository {
  FakeServiceRepository({
    List<LaundryServiceModel>? initialServices,
    List<LaundryServiceModel>? cachedServices,
    this.emitError,
    this.delayEmission = false,
  })  : _items = List<LaundryServiceModel>.from(
          initialServices ??
              const [
                LaundryServiceModel(
                  id: 'srv_1',
                  name: 'Cuci Kering Lipat',
                  description: 'Cuci bersih, kering mesin, dan lipat rapi.',
                  pricePerKg: 6000,
                  estimatedDays: 2,
                  isActive: true,
                  iconKey: 'laundry',
                ),
                LaundryServiceModel(
                  id: 'srv_2',
                  name: 'Cuci Bed Cover',
                  description: 'Perawatan khusus bahan tebal.',
                  pricePerKg: 15000,
                  estimatedDays: 3,
                  isActive: false,
                  iconKey: 'bed',
                ),
              ],
        ),
        _cachedItems = List<LaundryServiceModel>.from(
          cachedServices ?? const [],
        );

  final List<LaundryServiceModel> _items;
  final List<LaundryServiceModel> _cachedItems;
  ServiceFailure? emitError;
  final bool delayEmission;

  final StreamController<List<LaundryServiceModel>> _allController =
      StreamController<List<LaundryServiceModel>>.broadcast();
  final StreamController<List<LaundryServiceModel>> _activeController =
      StreamController<List<LaundryServiceModel>>.broadcast();

  void _notify() {
    if (!_allController.isClosed) {
      _allController.add(List<LaundryServiceModel>.unmodifiable(_items));
    }
    if (!_activeController.isClosed) {
      _activeController.add(
        List<LaundryServiceModel>.unmodifiable(
          _items.where((s) => s.isActive),
        ),
      );
    }
  }

  @override
  Stream<List<LaundryServiceModel>> watchAllServices() {
    if (emitError != null) {
      return Stream.error(emitError!);
    }
    if (delayEmission) {
      return _allController.stream;
    }
    return Stream<List<LaundryServiceModel>>.multi((controller) {
      controller.add(List<LaundryServiceModel>.unmodifiable(_items));
      final sub = _allController.stream.listen(
        controller.add,
        onError: controller.addError,
      );
      controller.onCancel = sub.cancel;
    });
  }

  @override
  Stream<List<LaundryServiceModel>> watchActiveServices() {
    if (emitError != null) {
      return Stream.error(emitError!);
    }
    if (delayEmission) {
      return _activeController.stream;
    }
    return Stream<List<LaundryServiceModel>>.multi((controller) {
      controller.add(
        List<LaundryServiceModel>.unmodifiable(_items.where((s) => s.isActive)),
      );
      final sub = _activeController.stream.listen(
        controller.add,
        onError: controller.addError,
      );
      controller.onCancel = sub.cancel;
    });
  }

  @override
  Future<void> addService({
    required String name,
    required String description,
    required int pricePerKg,
    required int estimatedDays,
    String iconKey = 'laundry',
  }) async {
    _items.insert(
      0,
      LaundryServiceModel(
        id: 'srv_${DateTime.now().microsecondsSinceEpoch}',
        name: name.trim(),
        description: description.trim(),
        pricePerKg: pricePerKg,
        estimatedDays: estimatedDays,
        isActive: true,
        iconKey: iconKey,
      ),
    );
    _notify();
  }

  @override
  Future<void> updateService({
    required String id,
    required String name,
    required String description,
    required int pricePerKg,
    required int estimatedDays,
  }) async {
    final index = _items.indexWhere((s) => s.id == id);
    if (index == -1) return;
    _items[index] = _items[index].copyWith(
      name: name.trim(),
      description: description.trim(),
      pricePerKg: pricePerKg,
      estimatedDays: estimatedDays,
    );
    _notify();
  }

  @override
  Future<void> deleteService(String id) async {
    _items.removeWhere((s) => s.id == id);
    _notify();
  }

  @override
  Future<void> toggleServiceActive({
    required String id,
    required bool isActive,
  }) async {
    final index = _items.indexWhere((s) => s.id == id);
    if (index == -1) return;
    _items[index] = _items[index].copyWith(isActive: isActive);
    _notify();
  }

  @override
  Future<List<LaundryServiceModel>> getCachedServices({
    bool activeOnly = false,
  }) async {
    if (!activeOnly) {
      return List<LaundryServiceModel>.unmodifiable(_cachedItems);
    }
    return List<LaundryServiceModel>.unmodifiable(
      _cachedItems.where((s) => s.isActive),
    );
  }

  void dispose() {
    _allController.close();
    _activeController.close();
  }
}
