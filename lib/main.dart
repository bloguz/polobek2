// main.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  runApp(const MyNotesApp());
}

class UserProfile {
  String name;
  String email;
  String? imagePath;
  String bio;

  UserProfile({
    this.name = 'User Name',
    this.email = 'user@example.com',
    this.imagePath,
    this.bio = 'Add your bio here...',
  });
}

class Note {
  final String id;
  String title;
  String description;
  final DateTime date;
  bool isImportant;
  String category;
  String? time;
  String? repeat;
  bool isCompleted;
  String? imagePath;

  Note({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    this.isImportant = false,
    this.category = 'all',
    this.time,
    this.repeat,
    this.isCompleted = false,
    this.imagePath,
  });
}

class MyNotesApp extends StatefulWidget {
  const MyNotesApp({Key? key}) : super(key: key);

  @override
  State<MyNotesApp> createState() => _MyNotesAppState();
}

class _MyNotesAppState extends State<MyNotesApp> {
  UserProfile userProfile = UserProfile();

  void updateProfile(UserProfile newProfile) {
    setState(() {
      userProfile = newProfile;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Notes',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
        primaryColor: Colors.white,
        fontFamily: 'Roboto',
      ),
      home: SplashScreen(userProfile: userProfile),
    );
  }
}

// Splash Screen
class SplashScreen extends StatefulWidget {
  final UserProfile userProfile;
  const SplashScreen({Key? key, required this.userProfile}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.5)),
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    _controller.forward();

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => NotesHomePage(userProfile: widget.userProfile),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.black,
              Colors.grey[900]!,
              Colors.black,
            ],
          ),
        ),
        child: Center(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.amber[300]!, Colors.orange[400]!],
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.amber.withOpacity(0.5),
                          blurRadius: 30,
                          spreadRadius: 10,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.note_alt_outlined,
                      size: 60,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'My Notes',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your thoughts, organized',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[400],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class NotesHomePage extends StatefulWidget {
  final UserProfile userProfile;
  const NotesHomePage({Key? key, required this.userProfile}) : super(key: key);

  @override
  State<NotesHomePage> createState() => _NotesHomePageState();
}

class _NotesHomePageState extends State<NotesHomePage> with TickerProviderStateMixin {
  String activeTab = 'all';
  late AnimationController _fabController;
  late UserProfile userProfile;

  List<Note> notes = [
    Note(
      id: '1',
      title: 'Meeting Notes',
      description: 'Discuss project timeline and deliverables with the team',
      date: DateTime.now().subtract(const Duration(days: 2)),
      category: 'all',
    ),
    Note(
      id: '2',
      title: 'Go to office',
      description: 'Prepare documents',
      date: DateTime.now(),
      category: 'reminder',
      time: '10:15 PM',
      repeat: 'Daily',
      isCompleted: false,
    ),
    Note(
      id: '3',
      title: 'Team Meeting',
      description: '',
      date: DateTime.now(),
      category: 'reminder',
      time: '02:30 PM',
      repeat: 'Weekly',
      isCompleted: false,
    ),
    Note(
      id: '4',
      title: 'Important Task',
      description: 'Complete the project documentation before deadline',
      date: DateTime.now(),
      category: 'all',
      isImportant: true,
    ),
  ];

  @override
  void initState() {
    super.initState();
    userProfile = widget.userProfile;
    _fabController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _fabController.dispose();
    super.dispose();
  }

  void deleteNote(String id) {
    setState(() {
      notes.removeWhere((note) => note.id == id);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Note deleted'),
        backgroundColor: Colors.red[400],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void toggleImportant(String id) {
    setState(() {
      final index = notes.indexWhere((note) => note.id == id);
      if (index != -1) {
        notes[index].isImportant = !notes[index].isImportant;
      }
    });
  }

  void toggleComplete(String id) {
    setState(() {
      final index = notes.indexWhere((note) => note.id == id);
      if (index != -1) {
        notes[index].isCompleted = !notes[index].isCompleted;
      }
    });
  }

  void addNote(Note note) {
    setState(() {
      notes.insert(0, note);
    });
  }

  void updateNote(Note updatedNote) {
    setState(() {
      final index = notes.indexWhere((note) => note.id == updatedNote.id);
      if (index != -1) {
        notes[index] = updatedNote;
      }
    });
  }

  void updateUserProfile(UserProfile newProfile) {
    setState(() {
      userProfile = newProfile;
    });
  }

  List<Note> getFilteredNotes() {
    if (activeTab == 'all') {
      return notes.where((note) => note.category != 'reminder').toList();
    } else if (activeTab == 'reminder') {
      return notes.where((note) => note.category == 'reminder').toList();
    } else if (activeTab == 'important') {
      return notes.where((note) => note.isImportant).toList();
    }
    return notes;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      drawer: _buildDrawer(),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Builder(
                            builder: (context) => IconButton(
                              icon: const Icon(Icons.menu, color: Colors.white),
                              onPressed: () {
                                Scaffold.of(context).openDrawer();
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'My\nNotes',
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w300,
                              height: 1.2,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ProfilePage(
                                userProfile: userProfile,
                                onProfileUpdate: updateUserProfile,
                              ),
                            ),
                          );
                        },
                        child: Hero(
                          tag: 'profile_avatar',
                          child: Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              gradient: userProfile.imagePath == null
                                  ? LinearGradient(
                                colors: [Colors.amber[300]!, Colors.orange[400]!],
                              )
                                  : null,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.amber.withOpacity(0.3),
                                  blurRadius: 10,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: userProfile.imagePath != null
                                ? ClipOval(
                              child: Image.file(
                                File(userProfile.imagePath!),
                                fit: BoxFit.cover,
                              ),
                            )
                                : const Icon(
                              Icons.person,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Tabs
                  Row(
                    children: [
                      _buildTab('All', 'all', Icons.note),
                      const SizedBox(width: 16),
                      _buildTab('Reminder', 'reminder', Icons.alarm),
                      const SizedBox(width: 16),
                      _buildTab('Important', 'important', Icons.star),
                    ],
                  ),
                ],
              ),
            ),
            // Content
            Expanded(
              child: activeTab == 'reminder'
                  ? _buildReminderView()
                  : _buildNotesListView(),
            ),
          ],
        ),
      ),
      floatingActionButton: ScaleTransition(
        scale: Tween<double>(begin: 0.8, end: 1.0).animate(
          CurvedAnimation(parent: _fabController, curve: Curves.easeOut),
        ),
        child: FloatingActionButton.extended(
          onPressed: () {
            Navigator.push(
              context,
              PageRouteBuilder(
                pageBuilder: (context, animation, secondaryAnimation) =>
                    CreateNotePage(
                      onSave: addNote,
                      category: activeTab,
                    ),
                transitionsBuilder:
                    (context, animation, secondaryAnimation, child) {
                  return SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 1),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  );
                },
              ),
            );
          },
          backgroundColor: Colors.amber[400],
          icon: const Icon(Icons.add, color: Colors.black),
          label: const Text(
            'New Note',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: Colors.grey[900],
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.amber[300]!, Colors.orange[400]!],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ProfilePage(
                          userProfile: userProfile,
                          onProfileUpdate: updateUserProfile,
                        ),
                      ),
                    );
                  },
                  child: CircleAvatar(
                    radius: 35,
                    backgroundColor: Colors.white,
                    backgroundImage: userProfile.imagePath != null
                        ? FileImage(File(userProfile.imagePath!))
                        : null,
                    child: userProfile.imagePath == null
                        ? const Icon(Icons.person, size: 40, color: Colors.orange)
                        : null,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  userProfile.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${notes.length} notes',
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
          _buildDrawerItem(Icons.note_alt, 'All Notes', notes.length),
          _buildDrawerItem(
              Icons.alarm, 'Reminders', notes.where((n) => n.category == 'reminder').length),
          _buildDrawerItem(
              Icons.star, 'Important', notes.where((n) => n.isImportant).length),
          const Divider(color: Colors.grey),
          _buildDrawerItem(Icons.archive, 'Archive', 0),
          _buildDrawerItem(Icons.delete, 'Trash', 0),
          const Divider(color: Colors.grey),
          ListTile(
            leading: Icon(Icons.person, color: Colors.amber[300]),
            title: const Text('Profile', style: TextStyle(color: Colors.white)),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProfilePage(
                    userProfile: userProfile,
                    onProfileUpdate: updateUserProfile,
                  ),
                ),
              );
            },
          ),
          _buildDrawerItem(Icons.settings, 'Settings', null),
          _buildDrawerItem(Icons.info, 'About', null),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(IconData icon, String title, int? count) {
    return ListTile(
      leading: Icon(icon, color: Colors.amber[300]),
      title: Text(title, style: const TextStyle(color: Colors.white)),
      trailing: count != null
          ? Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.amber[400],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          count.toString(),
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      )
          : null,
      onTap: () {
        Navigator.pop(context);
      },
    );
  }

  Widget _buildTab(String label, String value, IconData icon) {
    final isActive = activeTab == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          activeTab = value;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? Colors.amber[400] : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: isActive ? Colors.black : Colors.grey,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                color: isActive ? Colors.black : Colors.grey,
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesListView() {
    final filteredNotes = getFilteredNotes();

    if (filteredNotes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.note_outlined, size: 80, color: Colors.grey[700]),
            const SizedBox(height: 16),
            Text(
              'No notes yet',
              style: TextStyle(color: Colors.grey[600], fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap + to create your first note',
              style: TextStyle(color: Colors.grey[700], fontSize: 14),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      itemCount: filteredNotes.length,
      itemBuilder: (context, index) {
        return TweenAnimationBuilder(
          tween: Tween<double>(begin: 0, end: 1),
          duration: Duration(milliseconds: 300 + (index * 100)),
          builder: (context, double value, child) {
            return Transform.translate(
              offset: Offset(0, 50 * (1 - value)),
              child: Opacity(
                opacity: value,
                child: child,
              ),
            );
          },
          child: _buildNoteCard(filteredNotes[index]),
        );
      },
    );
  }

  Widget _buildNoteCard(Note note) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                NoteDetailPage(
                  note: note,
                  onDelete: deleteNote,
                  onUpdate: updateNote,
                ),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.grey[900]!, Colors.grey[850]!],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: note.isImportant ? Colors.amber.withOpacity(0.5) : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.amber[300]!, Colors.orange[400]!],
                ),
                shape: BoxShape.circle,
              ),
              child: note.imagePath != null
                  ? ClipOval(
                child: Image.file(
                  File(note.imagePath!),
                  fit: BoxFit.cover,
                ),
              )
                  : const Icon(Icons.note, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    note.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                  if (note.description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      note.description,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[400],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    '${note.date.day} ${_getMonthName(note.date.month)}, ${note.date.year}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(
                note.isImportant ? Icons.star : Icons.star_border,
                color: note.isImportant ? Colors.amber : Colors.grey,
              ),
              onPressed: () => toggleImportant(note.id),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReminderView() {
    final upcoming = notes
        .where((n) => n.category == 'reminder' && !n.isCompleted)
        .toList();
    final done = notes
        .where((n) => n.category == 'reminder' && n.isCompleted)
        .toList();

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      children: [
        if (upcoming.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.upcoming, color: Colors.amber[400], size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Upcoming',
                    style: TextStyle(
                        color: Colors.grey[300],
                        fontSize: 16,
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              Text(
                '${upcoming.length}',
                style: TextStyle(color: Colors.amber[400], fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...upcoming.map((note) => _buildReminderCard(note)).toList(),
          const SizedBox(height: 24),
        ],
        if (done.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green[400], size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Done',
                    style: TextStyle(
                        color: Colors.grey[300],
                        fontSize: 16,
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              Text(
                '${done.length}',
                style: TextStyle(color: Colors.green[400], fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...done.map((note) => _buildReminderCard(note)).toList(),
        ],
      ],
    );
  }

  Widget _buildReminderCard(Note note) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: note.isCompleted
              ? [Colors.grey[850]!, Colors.grey[900]!]
              : [Colors.grey[900]!, Colors.grey[850]!],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => toggleComplete(note.id),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: note.isCompleted
                    ? LinearGradient(
                    colors: [Colors.green[400]!, Colors.green[600]!])
                    : LinearGradient(
                    colors: [Colors.grey[800]!, Colors.grey[700]!]),
                shape: BoxShape.circle,
              ),
              child: note.isCompleted
                  ? const Icon(Icons.check, color: Colors.white, size: 24)
                  : null,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  note.title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    decoration:
                    note.isCompleted ? TextDecoration.lineThrough : null,
                    color: note.isCompleted ? Colors.grey : Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.access_time, size: 14, color: Colors.grey[500]),
                    const SizedBox(width: 4),
                    Text(
                      note.time ?? '',
                      style: TextStyle(fontSize: 14, color: Colors.grey[400]),
                    ),
                    const SizedBox(width: 16),
                    Icon(Icons.repeat, size: 14, color: Colors.grey[500]),
                    const SizedBox(width: 4),
                    Text(
                      note.repeat ?? '',
                      style: TextStyle(fontSize: 14, color: Colors.grey[400]),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete, size: 20, color: Colors.redAccent),
            onPressed: () => deleteNote(note.id),
          ),
        ],
      ),
    );
  }

  String _getMonthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return months[month - 1];
  }
}

/// ===================== CreateNotePage =====================
class CreateNotePage extends StatefulWidget {
  final Function(Note) onSave;
  final String category;

  const CreateNotePage({
    Key? key,
    required this.onSave,
    required this.category,
  }) : super(key: key);

  @override
  State<CreateNotePage> createState() => _CreateNotePageState();
}

class _CreateNotePageState extends State<CreateNotePage> {
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImageFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red[400],
          ),
        );
      }
    }
  }

  Future<void> _takePhoto() async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (photo != null) {
        setState(() {
          _selectedImage = File(photo.path);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red[400],
          ),
        );
      }
    }
  }

  void _showImageOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900],
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library, color: Colors.amber),
                title: const Text('Choose from gallery', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.of(context).pop();
                  _pickImageFromGallery();
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Colors.amber),
                title: const Text('Take a photo', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.of(context).pop();
                  _takePhoto();
                },
              ),
              if (_selectedImage != null)
                ListTile(
                  leading: const Icon(Icons.delete_forever, color: Colors.redAccent),
                  title: const Text('Remove photo', style: TextStyle(color: Colors.white)),
                  onTap: () {
                    Navigator.of(context).pop();
                    setState(() {
                      _selectedImage = null;
                    });
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  void _saveNote() {
    final title = titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add a title')),
      );
      return;
    }
    final note = Note(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      description: descriptionController.text.trim(),
      date: DateTime.now(),
      category: widget.category == '' ? 'all' : widget.category,
      imagePath: _selectedImage?.path,
    );
    widget.onSave(note);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.yellow[100],
      appBar: AppBar(
        title: const Text('Create Note', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: BackButton(color: Colors.black),
        actions: [
          IconButton(
            icon: const Icon(Icons.image, color: Colors.black87),
            onPressed: _showImageOptions,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            GestureDetector(
              onTap: _showImageOptions,
              child: _selectedImage != null
                  ? ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(_selectedImage!, height: 180, width: double.infinity, fit: BoxFit.cover),
              )
                  : Container(
                height: 180,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[400]!),
                ),
                child: const Center(child: Icon(Icons.add_a_photo, color: Colors.grey, size: 36)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: titleController,
              style: const TextStyle(color: Colors.black),
              decoration: InputDecoration(
                hintText: 'Title',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descriptionController,
              maxLines: 6,
              style: const TextStyle(color: Colors.black87),
              decoration: InputDecoration(
                hintText: 'Description',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.amber[400], padding: const EdgeInsets.symmetric(vertical: 14)),
              onPressed: _saveNote,
              child: const Text('Save', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}

/// ===================== Profile Page =====================
class ProfilePage extends StatefulWidget {
  final UserProfile userProfile;
  final Function(UserProfile) onProfileUpdate;

  const ProfilePage({
    Key? key,
    required this.userProfile,
    required this.onProfileUpdate,
  }) : super(key: key);

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _bioController;
  File? _pickedImage;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.userProfile.name);
    _emailController = TextEditingController(text: widget.userProfile.email);
    _bioController = TextEditingController(text: widget.userProfile.bio);
    if (widget.userProfile.imagePath != null) {
      _pickedImage = File(widget.userProfile.imagePath!);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _pickFromGallery() async {
    try {
      final XFile? file = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 1024, maxHeight: 1024, imageQuality: 85);
      if (file != null) {
        setState(() {
          _pickedImage = File(file.path);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red[400]));
      }
    }
  }

  Future<void> _takePhoto() async {
    try {
      final XFile? file = await _picker.pickImage(source: ImageSource.camera, maxWidth: 1024, maxHeight: 1024, imageQuality: 85);
      if (file != null) {
        setState(() {
          _pickedImage = File(file.path);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red[400]));
      }
    }
  }

  void _saveProfile() {
    final updated = UserProfile(
      name: _nameController.text.trim().isEmpty ? 'User Name' : _nameController.text.trim(),
      email: _emailController.text.trim().isEmpty ? 'user@example.com' : _emailController.text.trim(),
      imagePath: _pickedImage?.path,
      bio: _bioController.text.trim().isEmpty ? 'Add your bio here...' : _bioController.text.trim(),
    );
    widget.onProfileUpdate(updated);
    Navigator.of(context).pop();
  }

  void _showImageOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900],
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library, color: Colors.amber),
                title: const Text('Choose from gallery', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  _pickFromGallery();
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Colors.amber),
                title: const Text('Take photo', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  _takePhoto();
                },
              ),
              if (_pickedImage != null)
                ListTile(
                  leading: const Icon(Icons.delete_forever, color: Colors.redAccent),
                  title: const Text('Remove photo', style: TextStyle(color: Colors.white)),
                  onTap: () {
                    Navigator.pop(context);
                    setState(() {
                      _pickedImage = null;
                    });
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('Profile', style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            icon: const Icon(Icons.save, color: Colors.amber),
            onPressed: _saveProfile,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            GestureDetector(
              onTap: _showImageOptions,
              child: Hero(
                tag: 'profile_avatar',
                child: CircleAvatar(
                  radius: 56,
                  backgroundColor: Colors.white,
                  backgroundImage: _pickedImage != null ? FileImage(_pickedImage!) : null,
                  child: _pickedImage == null
                      ? const Icon(Icons.person, size: 56, color: Colors.orange)
                      : null,
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Name',
                labelStyle: const TextStyle(color: Colors.grey),
                filled: true,
                fillColor: Colors.grey[850],
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _emailController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Email',
                labelStyle: const TextStyle(color: Colors.grey),
                filled: true,
                fillColor: Colors.grey[850],
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _bioController,
              style: const TextStyle(color: Colors.white),
              maxLines: 4,
              decoration: InputDecoration(
                labelText: 'Bio',
                labelStyle: const TextStyle(color: Colors.grey),
                filled: true,
                fillColor: Colors.grey[850],
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.amber[400], padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 14)),
              onPressed: _saveProfile,
              child: const Text('Save Profile', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}

/// ===================== Note Detail & Edit Page =====================
class NoteDetailPage extends StatelessWidget {
  final Note note;
  final Function(String) onDelete;
  final Function(Note) onUpdate;

  const NoteDetailPage({
    Key? key,
    required this.note,
    required this.onDelete,
    required this.onUpdate,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.yellow[100],
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: BackButton(color: Colors.black),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.black87),
            onPressed: () async {
              final updated = await Navigator.push<Note>(
                context,
                MaterialPageRoute(
                  builder: (context) => EditNotePage(note: note),
                ),
              );
              if (updated != null) {
                onUpdate(updated);
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.redAccent),
            onPressed: () {
              onDelete(note.id);
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            if (note.imagePath != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(File(note.imagePath!), height: 180, width: double.infinity, fit: BoxFit.cover),
              ),
            const SizedBox(height: 18),
            Text(
              note.title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              note.description,
              style: const TextStyle(fontSize: 16, color: Colors.black87),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text('${note.date.day} ${_getMonthNameStatic(note.date.month)}, ${note.date.year}', style: const TextStyle(color: Colors.black54)),
                const SizedBox(width: 12),
                if (note.time != null) Text('| ${note.time}', style: const TextStyle(color: Colors.black54)),
                if (note.repeat != null) ...[const SizedBox(width: 12), Text('| ${note.repeat}', style: const TextStyle(color: Colors.black54))],
              ],
            ),
          ],
        ),
      ),
    );
  }

  static String _getMonthNameStatic(int month) {
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return months[month-1];
  }
}

class EditNotePage extends StatefulWidget {
  final Note note;
  const EditNotePage({Key? key, required this.note}) : super(key: key);

  @override
  State<EditNotePage> createState() => _EditNotePageState();
}

class _EditNotePageState extends State<EditNotePage> {
  late TextEditingController _titleController;
  late TextEditingController _descController;
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note.title);
    _descController = TextEditingController(text: widget.note.description);
    if (widget.note.imagePath != null) {
      _selectedImage = File(widget.note.imagePath!);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickGallery() async {
    try {
      final XFile? file = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 1024, maxHeight: 1024, imageQuality: 85);
      if (file != null) {
        setState(() {
          _selectedImage = File(file.path);
        });
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red[400]));
    }
  }

  Future<void> _takePhoto() async {
    try {
      final XFile? file = await _picker.pickImage(source: ImageSource.camera, maxWidth: 1024, maxHeight: 1024, imageQuality: 85);
      if (file != null) {
        setState(() {
          _selectedImage = File(file.path);
        });
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red[400]));
    }
  }

  void _save() {
    final updated = Note(
      id: widget.note.id,
      title: _titleController.text.trim().isEmpty ? 'Untitled' : _titleController.text.trim(),
      description: _descController.text.trim(),
      date: widget.note.date,
      isImportant: widget.note.isImportant,
      category: widget.note.category,
      time: widget.note.time,
      repeat: widget.note.repeat,
      isCompleted: widget.note.isCompleted,
      imagePath: _selectedImage?.path,
    );
    Navigator.of(context).pop(updated);
  }

  void _showImageOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900],
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(12))),
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library, color: Colors.amber),
              title: const Text('Choose from gallery', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                _pickGallery();
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Colors.amber),
              title: const Text('Take photo', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                _takePhoto();
              },
            ),
            if (_selectedImage != null)
              ListTile(
                leading: const Icon(Icons.delete_forever, color: Colors.redAccent),
                title: const Text('Remove photo', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  setState(() {
                    _selectedImage = null;
                  });
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Note', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.black,
        actions: [
          IconButton(icon: const Icon(Icons.save, color: Colors.amber), onPressed: _save),
        ],
      ),
      backgroundColor: Colors.black,
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            GestureDetector(
              onTap: _showImageOptions,
              child: _selectedImage != null
                  ? ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.file(_selectedImage!, height: 180, width: double.infinity, fit: BoxFit.cover))
                  : Container(
                height: 180,
                decoration: BoxDecoration(
                  color: Colors.grey[850],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[700]!),
                ),
                child: const Center(child: Icon(Icons.add_a_photo, color: Colors.grey, size: 36)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Title',
                labelStyle: const TextStyle(color: Colors.grey),
                filled: true,
                fillColor: Colors.grey[900],
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descController,
              maxLines: 6,
              style: const TextStyle(color: Colors.white70),
              decoration: InputDecoration(
                labelText: 'Description',
                labelStyle: const TextStyle(color: Colors.grey),
                filled: true,
                fillColor: Colors.grey[900],
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
