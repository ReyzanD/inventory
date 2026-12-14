import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Foto produk disimpan sebagai salinan kecil di folder dokumen aplikasi.
///
/// Berkas asli tidak dipakai langsung: foto dari galeri bisa beberapa MB dan
/// bisa dihapus pengguna. Semua foto diperkecil dulu ke sisi terpanjang 800 px
/// dan disimpan sebagai JPEG, kira-kira 60-120 KB.
class ProductPhotoService {
  static const int maxEdge = 800;
  static const int jpegQuality = 82;
  static const String folderName = 'product_photos';

  final Future<String?> Function() _pickFile;
  final Future<Directory> Function() _documentsDirectory;

  ProductPhotoService({
    Future<String?> Function()? pickFile,
    Future<Directory> Function()? documentsDirectory,
  }) : _pickFile = pickFile ?? _pickFromGallery,
       _documentsDirectory =
           documentsDirectory ?? getApplicationDocumentsDirectory;

  static Future<String?> _pickFromGallery() async {
    final result = await FilePicker.pickFiles(type: FileType.image);
    if (result.isEmpty) return null;
    return result.single.path;
  }

  /// Pilih gambar lalu simpan sebagai foto produk. Null bila dibatalkan.
  Future<String?> pickAndStore(String productId) async {
    final source = await _pickFile();
    if (source == null || source.isEmpty) return null;

    final bytes = await File(source).readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) throw const ProductPhotoException('not-an-image');

    final needsResize = decoded.width > maxEdge || decoded.height > maxEdge;
    final photo = needsResize
        ? img.copyResize(
            decoded,
            width: decoded.width >= decoded.height ? maxEdge : null,
            height: decoded.height > decoded.width ? maxEdge : null,
            interpolation: img.Interpolation.average,
          )
        : decoded;

    final directory = Directory(
      p.join((await _documentsDirectory()).path, folderName),
    );
    await directory.create(recursive: true);
    final target = p.join(directory.path, '$productId.jpg');
    await File(target).writeAsBytes(
      img.encodeJpg(photo, quality: jpegQuality),
      flush: true,
    );
    return target;
  }

  /// Hapus berkas foto lama. Aman kalau berkas sudah tidak ada.
  Future<void> delete(String? path) async {
    if (path == null || path.isEmpty) return;
    final file = File(path);
    if (await file.exists()) await file.delete();
  }

  /// Foto hanya ditampilkan bila berkasnya benar-benar ada di perangkat ini.
  ///
  /// Path ikut di file serah-terima, tetapi berkasnya tidak. Jadi di HP kasir
  /// hasilnya null dan kartu produk memakai ikon biasa.
  static bool exists(String? path) {
    if (path == null || path.isEmpty) return false;
    return File(path).existsSync();
  }
}

class ProductPhotoException implements Exception {
  final String code;

  const ProductPhotoException(this.code);

  @override
  String toString() => 'ProductPhotoException($code)';
}
