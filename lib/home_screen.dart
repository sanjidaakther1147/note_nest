import 'package:flutter/material.dart';
import 'supabase_service.dart';
import 'main.dart'; // Import themeNotifier

class HomeScreen extends StatefulWidget {
  HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _supabaseService = SupabaseService();
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    // Determine if we are in dark mode for UI adjustments
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final userEmail = _supabaseService.currentUser?.email ?? 'Guest';

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        extendBodyBehindAppBar: true,
        drawer: Drawer(
          backgroundColor: isDark ? Color(0xFF1E1E1E) : Colors.white,
          child: Column(
            children: [
              UserAccountsDrawerHeader(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF8E2DE2), Color(0xFF4A00E0)],
                  ),
                ),
                currentAccountPicture: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person, size: 40, color: Colors.deepPurple),
                ),
                accountName: Text(
                  'StudyStack Student',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                accountEmail: Text(userEmail),
              ),
              ListTile(
                leading: Icon(
                  isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                  color: Colors.blueAccent,
                ),
                title: Text(isDark ? 'Light Mode' : 'Dark Mode'),
                trailing: Switch(
                  value: isDark,
                  onChanged: (value) {
                    themeNotifier.value = value
                        ? ThemeMode.dark
                        : ThemeMode.light;
                  },
                ),
              ),
              Divider(),
              ListTile(
                leading: Icon(Icons.logout_rounded, color: Colors.redAccent),
                title: Text('Sign Out'),
                onTap: () async {
                  await _supabaseService.logout();
                  if (!context.mounted) return;
                  Navigator.pushReplacementNamed(context, '/login');
                },
              ),
            ],
          ),
        ),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(
            'StudyStack',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          leading: Builder(
            builder: (context) => IconButton(
              icon: Icon(
                Icons.person_outline_rounded,
                color: Colors.white,
                size: 28,
              ),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          ),
        ),
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? [Color(0xFF1A1A2E), Color(0xFF16213E), Color(0xFF0F3460)]
                  : [Color(0xFF8E2DE2), Color(0xFF4A00E0), Color(0xFFF0F2FF)],
              stops: [0.0, 0.4, 1.0],
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: TextField(
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value.toLowerCase();
                      });
                    },
                    style: TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Search notes...',
                      hintStyle: TextStyle(color: Colors.white70),
                      prefixIcon: Icon(Icons.search, color: Colors.white70),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.15),
                      contentPadding: EdgeInsets.all(18),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide(color: Colors.white24),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide(color: Colors.white),
                      ),
                    ),
                  ),
                ),
                TabBar(
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white70,
                  indicatorColor: Colors.white,
                  indicatorWeight: 3,
                  labelStyle: TextStyle(fontWeight: FontWeight.bold),
                  tabs: [
                    Tab(text: 'All Notes'),
                    Tab(text: 'Favorites'),
                  ],
                ),
                Expanded(
                  child: Container(
                    padding: EdgeInsets.only(top: 10),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.black.withOpacity(0.3)
                          : Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                    ),
                    child: TabBarView(
                      children: [
                        NoteList(searchQuery: _searchQuery),
                        NoteList(
                          onlyFavorites: true,
                          searchQuery: _searchQuery,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => Navigator.pushNamed(context, '/add-note').then((_) {
            if (mounted) setState(() {});
          }),
          backgroundColor: isDark ? Colors.deepPurpleAccent : Colors.white,
          elevation: 10,
          child: Icon(
            Icons.add,
            color: isDark ? Colors.white : Colors.deepPurple,
            size: 30,
          ),
        ),
      ),
    );
  }
}

class NoteList extends StatefulWidget {
  final bool onlyFavorites;
  final String searchQuery;
  NoteList({super.key, this.onlyFavorites = false, this.searchQuery = ''});

  @override
  _NoteListState createState() => _NoteListState();
}

class _NoteListState extends State<NoteList> {
  final _supabaseService = SupabaseService();

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return FutureBuilder<List<dynamic>>(
      future: _supabaseService.fetchNotes(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator(color: Colors.white));
        }
        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Error: ${snapshot.error}',
              style: TextStyle(color: Colors.white),
            ),
          );
        }

        var notes = snapshot.data ?? [];

        if (widget.onlyFavorites) {
          notes = notes.where((note) => note['is_favorite'] == true).toList();
        }

        if (widget.searchQuery.isNotEmpty) {
          notes = notes.where((note) {
            final title = note['title'].toString().toLowerCase();
            final content = note['content'].toString().toLowerCase();
            final subject = note['subject'].toString().toLowerCase();
            return title.contains(widget.searchQuery) ||
                content.contains(widget.searchQuery) ||
                subject.contains(widget.searchQuery);
          }).toList();
        }

        if (notes.isEmpty) {
          return Center(
            child: Text(
              'No notes found',
              style: TextStyle(color: Colors.white70, fontSize: 18),
            ),
          );
        }

        return ListView.builder(
          padding: EdgeInsets.all(20),
          itemCount: notes.length,
          itemBuilder: (context, index) {
            final note = notes[index];
            return Card(
              margin: EdgeInsets.only(bottom: 20),
              color: isDark
                  ? Colors.white.withOpacity(0.08)
                  : Colors.white.withOpacity(0.7),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: Colors.white24, width: 0.5),
              ),
              elevation: 5,
              shadowColor: Colors.black12,
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.deepPurple.withOpacity(
                              isDark ? 0.3 : 0.1,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            note['subject'],
                            style: TextStyle(
                              color: isDark ? Colors.white : Colors.deepPurple,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            note['is_favorite']
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            color: Colors.orangeAccent,
                          ),
                          onPressed: () async {
                            await _supabaseService.toggleFavorite(
                              note['id'],
                              !note['is_favorite'],
                            );
                            if (mounted) setState(() {});
                          },
                        ),
                      ],
                    ),
                    SizedBox(height: 5),
                    Text(
                      note['title'],
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      note['content'] ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: isDark ? Colors.white60 : Colors.black54,
                      ),
                    ),
                    SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IconButton(
                          icon: Icon(
                            Icons.edit_outlined,
                            color: Colors.blueAccent,
                          ),
                          onPressed: () =>
                              Navigator.pushNamed(
                                context,
                                '/add-note',
                                arguments: note,
                              ).then((_) {
                                if (mounted) setState(() {});
                              }),
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.delete_outline,
                            color: Colors.redAccent,
                          ),
                          onPressed: () async {
                            await _supabaseService.deleteNote(note['id']);
                            if (mounted) setState(() {});
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
