import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../models/supplier.dart';
import '../../services/local_database_service.dart';

/// Form tambah/ubah supplier yang langsung menyimpan ke database.
///
/// Versi lama hanya menampilkan SnackBar lalu menutup halaman tanpa menulis
/// apa pun, sehingga supplier hilang setelah aplikasi ditutup.
class SupplierFormDialog extends StatefulWidget {
  final Supplier? supplier;

  const SupplierFormDialog({super.key, this.supplier});

  /// Menampilkan dialog; mengembalikan true bila data tersimpan.
  static Future<bool> show(BuildContext context, {Supplier? supplier}) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => SupplierFormDialog(supplier: supplier),
    );
    return saved ?? false;
  }

  @override
  State<SupplierFormDialog> createState() => _SupplierFormDialogState();
}

class _SupplierFormDialogState extends State<SupplierFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _contactNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _cityController = TextEditingController();
  final _addressController = TextEditingController();
  bool _isActive = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final supplier = widget.supplier;
    if (supplier != null) {
      _nameController.text = supplier.name;
      _contactNameController.text = supplier.contactName;
      _phoneController.text = supplier.phone;
      _emailController.text = supplier.email;
      _cityController.text = supplier.city;
      _addressController.text = supplier.address;
      _isActive = supplier.isActive;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _contactNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _cityController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final existing = widget.supplier;
    final supplier = existing == null
        ? Supplier(
            name: _nameController.text.trim(),
            contactName: _contactNameController.text.trim(),
            email: _emailController.text.trim(),
            phone: _phoneController.text.trim(),
            address: _addressController.text.trim(),
            city: _cityController.text.trim(),
            country: '',
            taxId: '',
            isActive: _isActive,
          )
        : existing.copyWith(
            name: _nameController.text.trim(),
            contactName: _contactNameController.text.trim(),
            email: _emailController.text.trim(),
            phone: _phoneController.text.trim(),
            address: _addressController.text.trim(),
            city: _cityController.text.trim(),
            isActive: _isActive,
            dateUpdated: DateTime.now(),
          );

    try {
      final database = LocalDatabaseService.shared;
      if (existing == null) {
        await database.insertSupplier(supplier);
      } else {
        await database.updateSupplier(supplier);
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)?.saveSupplierFailed(e.toString()) ??
                'Gagal menyimpan supplier: $e',
          ),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isEditing = widget.supplier != null;

    return AlertDialog(
      title: Text(
        isEditing
            ? (l10n?.editSupplierTitle ?? 'Ubah Supplier')
            : (l10n?.addSupplierTitle ?? 'Tambah Supplier'),
      ),
      content: SizedBox(
        width: 520,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  key: const Key('supplier-form-name'),
                  controller: _nameController,
                  autofocus: true,
                  decoration: InputDecoration(
                    labelText:
                        l10n?.supplierNameLabel ?? 'Nama supplier',
                    border: const OutlineInputBorder(),
                  ),
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n?.supplierNameRequired ??
                          'Nama supplier wajib diisi';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        key: const Key('supplier-form-contact'),
                        controller: _contactNameController,
                        decoration: InputDecoration(
                          labelText:
                              l10n?.contactNameLabel ?? 'Nama kontak',
                          border: const OutlineInputBorder(),
                        ),
                        textInputAction: TextInputAction.next,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        key: const Key('supplier-form-phone'),
                        controller: _phoneController,
                        decoration: InputDecoration(
                          labelText: l10n?.phoneLabel ?? 'Telepon',
                          hintText:
                              l10n?.phoneHint ?? 'mis. 0812-3456-7890',
                          border: const OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('supplier-form-email'),
                  controller: _emailController,
                  decoration: InputDecoration(
                    labelText:
                        l10n?.emailOptionalLabel ?? 'Email (opsional)',
                    border: const OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    final email = value?.trim() ?? '';
                    if (email.isEmpty) return null;
                    final valid = RegExp(
                      r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,}$',
                    ).hasMatch(email);
                    return valid
                        ? null
                        : (l10n?.invalidEmailError ??
                              'Format email tidak valid');
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        key: const Key('supplier-form-address'),
                        controller: _addressController,
                        decoration: InputDecoration(
                          labelText: l10n?.addressLabel ?? 'Alamat',
                          border: const OutlineInputBorder(),
                        ),
                        textInputAction: TextInputAction.next,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        key: const Key('supplier-form-city'),
                        controller: _cityController,
                        decoration: InputDecoration(
                          labelText: l10n?.cityLabel ?? 'Kota',
                          hintText: l10n?.cityHint ?? 'mis. Bandung',
                          border: const OutlineInputBorder(),
                        ),
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _save(),
                      ),
                    ),
                  ],
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    l10n?.supplierActiveLabel ?? 'Supplier aktif',
                  ),
                  subtitle: Text(
                    l10n?.supplierActiveHint ??
                        'Supplier nonaktif tidak muncul saat memilih supplier.',
                  ),
                  value: _isActive,
                  onChanged: (value) => setState(() => _isActive = value),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(false),
          child: Text(l10n?.cancel ?? 'Batal'),
        ),
        FilledButton(
          key: const Key('supplier-form-save'),
          onPressed: _isSaving ? null : _save,
          child: _isSaving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(
                  isEditing
                      ? (l10n?.save ?? 'Simpan')
                      : (l10n?.add ?? 'Tambah'),
                ),
        ),
      ],
    );
  }
}
