import 'package:auratune/src/blocs/music_player.dart';
import 'package:auratune/src/blocs/permissions.dart';

class GlobalBloc {
  late MusicPlayerBloc _musicPlayerBloc;
  late PermissionsBloc _permissionsBloc;

  MusicPlayerBloc get musicPlayerBloc => _musicPlayerBloc;
  PermissionsBloc get permissionsBloc => _permissionsBloc;

  GlobalBloc() {
    _musicPlayerBloc = MusicPlayerBloc();
    _permissionsBloc = PermissionsBloc();
  }

  void dispose() {
    _musicPlayerBloc.dispose();
    _permissionsBloc.dispose();
  }
}
