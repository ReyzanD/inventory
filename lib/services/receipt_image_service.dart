import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Gambar struk yang dipilih tidak bisa dipakai.
class ReceiptImageException implements Exception {
  final String code;

  const ReceiptImageException(this.code);

  @override
  String toString() => 'ReceiptImageException($code)';
}

/// Memilih logo struk atau gambar QRIS lalu menyalinnya ke dokumen aplikasi.
///
/// Berkas asli tidak dipakai langsung karena bisa dipindahkan atau dihapus
/// pengguna. Isi gambar juga diperiksa supaya berkas rusak tidak tersimpan.
class ReceiptImageService {
  final Future<String?> Function() _pickFile;
  final Future<Directory> Function() _documentsDirectory;

  ReceiptImageService({
    Future<String?> Function()? pickFile,
    Future<Directory> Function()? documentsDirectory,
  }) : _pickFile = pickFile ?? _pickFromFiles,
       _documentsDirectory =
           documentsDirectory ?? getApplicationDocumentsDirectory;

  static Future<String?> _pickFromFiles() async {
    final result = await FilePicker.pickFiles(type: FileType.image);
    if (result.isEmpty) return null;
    return result.single.path;
  }

  Future<String?> pickLogo() => _pickAndStore('receipt_logo');

  Future<String?> pickQris() => _pickAndStore('qris_logo');

  Future<String?> _pickAndStore(String baseName) async {
    final source = await _pickFile();
    if (source == null || source.isEmpty) return null;

    final bytes = await File(source).readAsBytes();
    if (img.decodeImage(bytes) == null) {
      throw const ReceiptImageException('not-an-image');
    }

    final extension = p.extension(source).toLowerCase();
    final target = p.join(
      (await _documentsDirectory()).path,
      '$baseName${extension.isEmpty ? '.png' : extension}',
    );
    await Directory(p.dirname(target)).create(recursive: true);
    await File(target).writeAsBytes(bytes, flush: true);
    return target;
  }
}
