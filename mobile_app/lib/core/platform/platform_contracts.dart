import 'package:sqflite_common/sqlite_api.dart';

abstract class MediaService {
  Future<String?> pickFromCamera();
  Future<String?> pickFromGallery();
  Future<List<String>> pickMediaFiles();
}

abstract class PermissionService {
  Future<bool> ensureCameraAndPhotosPermission();
}

abstract class StorageService {
  Future<String> saveBytes(String fileName, List<int> bytes);
  Future<void> shareFile(String filePath);
}

abstract class NotificationService {
  Future<void> initialize();
  Future<void> showLocal({required String title, required String body});
}

abstract class LocalDbService {
  Future<Database> openLocalDb();
}
