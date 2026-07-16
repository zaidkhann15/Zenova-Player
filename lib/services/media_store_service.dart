import 'package:permission_handler/permission_handler.dart';

class MediaStoreService {
  Future<bool> requestPermission() async {
    PermissionStatus status;

    status = await Permission.audio.request();

    if (status.isGranted) {
      return true;
    }

    return false;
  }
}