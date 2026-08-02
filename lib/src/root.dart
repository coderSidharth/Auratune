import 'package:flutter/material.dart';
import 'package:auratune/src/blocs/global.dart';
import 'package:auratune/src/ui/music_homepage/music_homepage.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

class AuratuneApp extends StatelessWidget {
  final GlobalBloc _globalBloc = GlobalBloc();

  AuratuneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Provider<GlobalBloc>(
      create: (BuildContext context) {
        _globalBloc.permissionsBloc.storagePermissionStatus$.listen(
          (data) {
            if (data == PermissionStatus.granted) {
              _globalBloc.musicPlayerBloc.fetchSongs().then(
                (_) {
                  _globalBloc.musicPlayerBloc.retrieveFavorites();
                },
              );
            }
          },
        );
        return _globalBloc;
      },
      dispose: (BuildContext context, GlobalBloc value) => value.dispose(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: const Color(0xFF0D0D1A),
          canvasColor: const Color(0xFF1A1A2E),
          primaryColor: const Color(0xFF00D4FF),
          sliderTheme: SliderThemeData(
            trackHeight: 2,
            activeTrackColor: const Color(0xFF00D4FF),
            inactiveTrackColor: const Color(0xFF2A2A4A),
            thumbColor: const Color(0xFF00D4FF),
            overlayColor: const Color(0xFF00D4FF).withOpacity(0.2),
          ),
          appBarTheme: const AppBarTheme(
            color: Colors.transparent,
            elevation: 0,
            iconTheme: IconThemeData(color: Colors.white),
          ),
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFF00D4FF),
            secondary: Color(0xFF9B59FF),
          ),
        ),
        home: SafeArea(
          child: StreamBuilder<PermissionStatus>(
            stream: _globalBloc.permissionsBloc.storagePermissionStatus$,
            builder: (BuildContext context,
                AsyncSnapshot<PermissionStatus> snapshot) {
              if (!snapshot.hasData) {
                return Container(
                  height: double.infinity,
                  width: double.infinity,
                  color: const Color(0xFF0D0D1A),
                  child: const Center(
                    child: CircularProgressIndicator(
                      valueColor:
                          AlwaysStoppedAnimation<Color>(Color(0xFF00D4FF)),
                    ),
                  ),
                );
              }
              final PermissionStatus status = snapshot.data!;
              if (status == PermissionStatus.denied) {
                _globalBloc.permissionsBloc.requestStoragePermission();
                return Container(
                  height: double.infinity,
                  width: double.infinity,
                  color: const Color(0xFF0D0D1A),
                  child: const Center(
                    child: CircularProgressIndicator(
                      valueColor:
                          AlwaysStoppedAnimation<Color>(Color(0xFF00D4FF)),
                    ),
                  ),
                );
              } else {
                return MusicHomepage();
              }
            },
          ),
        ),
      ),
    );
  }
}
