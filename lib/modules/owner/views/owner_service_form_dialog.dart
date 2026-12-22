import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../../../data/models/laundry_service_model.dart';
import '../controllers/owner_services_controller.dart';

/// Dialog tambah/edit layanan laundry lokal sementara untuk Owner (Milestone 05).
class OwnerServiceFormDialog extends StatefulWidget {
  const OwnerServiceFormDialog({super.key, this.existingService});

  final LaundryServiceModel? existingService;

  static Future<void> show(
    BuildContext context, {
    LaundryServiceModel? existingService,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => OwnerServiceFormDialog(existingService: existingService),
    );
  }

  @override
  State<OwnerServiceFormDialog> createState() => _OwnerServiceFormDialogState();
}

class _OwnerServiceFormDialogState extends State<OwnerServiceFormDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _descController;
  late final TextEditingController _priceController;
  late final TextEditingController _durationController;
  String _errorText = '';

  bool get _isEdit => widget.existingService != null;

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.existingService?.name ?? '');
    _descController =
        TextEditingController(text: widget.existingService?.description ?? '');
    _priceController = TextEditingController(
      text: widget.existingService?.pricePerKg.toString() ?? '',
    );
    _durationController = TextEditingController(
      text: widget.existingService?.estimatedDuration ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _priceController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  void _submit() {
    final controller = Get.find<OwnerServicesController>();
    final error = controller.validateServiceForm(
      name: _nameController.text,
      rawPrice: _priceController.text,
      duration: _durationController.text,
    );
    if (error != null) {
      setState(() => _errorText = error);
      return;
    }

    final price = int.parse(_priceController.text.trim());
    if (_isEdit) {
      controller.updateService(
        id: widget.existingService!.id,
        name: _nameController.text,
        description: _descController.text,
        pricePerKg: price,
        estimatedDuration: _durationController.text,
      );
    } else {
      controller.addService(
        name: _nameController.text,
        description: _descController.text,
        pricePerKg: price,
        estimatedDuration: _durationController.text,
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        _isEdit ? 'Edit Layanan' : 'Tambah Layanan',
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nama Layanan',
                hintText: 'Contoh: Cuci Setrika',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Deskripsi',
                hintText: 'Deskripsi singkat layanan',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _priceController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Harga per kg (Rp)',
                hintText: 'Contoh: 8000',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _durationController,
              decoration: const InputDecoration(
                labelText: 'Estimasi Pengerjaan',
                hintText: 'Contoh: 2 hari',
              ),
            ),
            if (_errorText.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                _errorText,
                style: const TextStyle(fontSize: 12, color: AppColors.danger),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: _submit,
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(100, 44),
          ),
          child: Text(_isEdit ? 'Simpan' : 'Tambah'),
        ),
      ],
    );
  }
}
