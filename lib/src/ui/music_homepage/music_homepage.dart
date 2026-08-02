import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:auratune/src/blocs/global.dart';
import 'package:auratune/src/ui/albums/albums_screen.dart';
import 'package:auratune/src/ui/all_songs/all_songs_screen.dart';
import 'package:auratune/src/ui/favorites/favorites_screen.dart';
import 'package:auratune/src/ui/music_homepage/bottom_panel.dart';
import 'package:auratune/src/ui/now_playing/now_playing_screen.dart';
import 'package:auratune/src/ui/search/search_screen.dart';
import 'package:provider/provider.dart';
import 'package:sliding_up_panel/sliding_up_panel.dart';

class MusicHomepage extends StatefulWidget {
  const MusicHomepage({super.key});

  @override
  State<MusicHomepage> createState() => _MusicHomepageState();
}

class _MusicHomepageState extends State<MusicHomepage> {
  late PanelController _panelController;

  @override
  void initState() {
    _panelController = PanelController();
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const double radius = 25.0;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic result) {
        if (didPop) return;
        if (_panelController.isPanelOpen) {
          _panelController.close();
        } else {
          _showExitDialog();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF0D0D1A),
        body: SlidingUpPanel(
          panel: ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(radius),
              topRight: Radius.circular(radius),
            ),
            child: NowPlayingScreen(controller: _panelController),
          ),
          controller: _panelController,
          minHeight: 115,
          maxHeight: MediaQuery.of(context).size.height,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(radius),
            topRight: Radius.circular(radius),
          ),
          collapsed: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(radius),
                topRight: Radius.circular(radius),
              ),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                stops: [0.0, 0.7],
                colors: [
                  Color(0xFF00D4FF),
                  Color(0xFF9B59FF),
                ],
              ),
            ),
            child: BottomPanel(controller: _panelController),
          ),
          body: DefaultTabController(
            length: 3,
            initialIndex: 0,
            child: Scaffold(
              backgroundColor: const Color(0xFF0D0D1A),
              appBar: AppBar(
                automaticallyImplyLeading: false,
                title: const Text(
                  "Auratune",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 24,
                  ),
                ),
                bottom: TabBar(
                  indicatorColor: const Color(0xFF00D4FF),
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white.withOpacity(0.5),
                  tabs: const <Widget>[
                    Padding(
                      padding: EdgeInsets.only(bottom: 8.0),
                      child: Text(
                        "Songs",
                        style: TextStyle(fontSize: 20.0),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(bottom: 8.0),
                      child: Text(
                        "Albums",
                        style: TextStyle(fontSize: 20.0),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(bottom: 8.0),
                      child: Text(
                        "Favorites",
                        style: TextStyle(fontSize: 20.0),
                      ),
                    ),
                  ],
                ),
                actions: <Widget>[
                  Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: IconButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SearchScreen(),
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.search,
                        color: Colors.white,
                        size: 35,
                      ),
                    ),
                  )
                ],
                elevation: 0.0,
                backgroundColor: Colors.transparent,
              ),
              body: TabBarView(
                key: UniqueKey(),
                physics: const BouncingScrollPhysics(),
                children: const <Widget>[
                  AllSongsScreen(),
                  AlbumsScreen(),
                  FavoritesScreen(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showExitDialog() {
    final GlobalBloc globalBloc = Provider.of<GlobalBloc>(context, listen: false);
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1A1A2E),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            "Auratune",
            style: TextStyle(
              fontSize: 20,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            "Are you sure you want to close the app?",
            style: TextStyle(
              fontSize: 18,
              color: Color(0xFF8B8BA3),
            ),
          ),
          actions: <Widget>[
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF00D4FF),
              ),
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("NO"),
            ),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF9B59FF),
              ),
              onPressed: () {
                SystemChannels.platform.invokeMethod('SystemNavigator.pop');
                globalBloc.dispose();
              },
              child: const Text("YES"),
            ),
          ],
        );
      },
    );
  }
}
