import 'package:rxdart/rxdart.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionsBloc {
  late BehaviorSubject<PermissionStatus> _storagePermissionStatus$;

  BehaviorSubject<PermissionStatus> get storagePermissionStatus$ =>
      _storagePermissionStatus$;

  PermissionsBloc() {
    _storagePermissionStatus$ = BehaviorSubject<PermissionStatus>();
    requestStoragePermission();
  }

  Future<void> requestStoragePermission() async {
    PermissionStatus status;

    // On Android 13+ (API 33+), use Permission.audio
    // On older versions, use Permission.storage
    if (await Permission.audio.status.isDenied) {
      status = await Permission.audio.request();
    } else if (await Permission.audio.status.isGranted) {
      status = PermissionStatus.granted;
    } else {
      // Fallback to storage for older Android
      status = await Permission.storage.request();
    }

    _storagePermissionStatus$.add(status);
  }

  void dispose() {
    _storagePermissionStatus$.close();
  }
}
