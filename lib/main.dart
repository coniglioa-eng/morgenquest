import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'quests.dart';
import 'theme.dart';

// Deine bestehenden Supabase-Zugangsdaten aus der HTML-App
const String defaultSupabaseUrl = 'https://xgbxpcmcmxcieuozvipc.supabase.co';
const String defaultSupabaseAnonKey =
    'sb_publishable_CZ9QYq74q3tMYZ6OvnnoDA_G7Je2zU7';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('de_DE', null);
  QuestTime.init();

  await Supabase.initialize(
    url: defaultSupabaseUrl,
    anonKey: defaultSupabaseAnonKey,
  );

  runApp(const MorgenQuestApp());
}

final supabase = Supabase.instance.client;

class MorgenQuestApp extends StatefulWidget {
  const MorgenQuestApp({super.key});

  @override
  State<MorgenQuestApp> createState() => _MorgenQuestAppState();
}

class _MorgenQuestAppState extends State<MorgenQuestApp> {
  ThemeMode _themeMode = ThemeMode.system;

  @override
  void initState() {
    super.initState();
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getBool('mq_dark_mode');
    if (saved != null) {
      setState(() => _themeMode = saved ? ThemeMode.dark : ThemeMode.light);
    }
  }

  Future<void> _toggleTheme() async {
    final isDark = _themeMode == ThemeMode.dark ||
        (_themeMode == ThemeMode.system &&
            WidgetsBinding.instance.platformDispatcher.platformBrightness ==
                Brightness.dark);
    final next = !isDark;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('mq_dark_mode', next);
    setState(() => _themeMode = next ? ThemeMode.dark : ThemeMode.light);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MorgenQuest',
      debugShowCheckedModeBanner: false,
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      themeMode: _themeMode,
      home: RootGate(onToggleTheme: _toggleTheme),
    );
  }
}

class RootGate extends StatefulWidget {
  final VoidCallback onToggleTheme;
  const RootGate({super.key, required this.onToggleTheme});

  @override
  State<RootGate> createState() => _RootGateState();
}

class _RootGateState extends State<RootGate> {
  StreamSubscription<AuthState>? _authSub;
  User? _user;

  @override
  void initState() {
    super.initState();
    _user = supabase.auth.currentUser;
    _authSub = supabase.auth.onAuthStateChange.listen((data) {
      setState(() => _user = data.session?.user);
    });
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_user == null) {
      return LoginScreen(onToggleTheme: widget.onToggleTheme);
    }
    return HomeShell(onToggleTheme: widget.onToggleTheme);
  }
}

class LoginScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;
  const LoginScreen({super.key, required this.onToggleTheme});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _nameCtrl = TextEditingController();
  bool _loading = false;

  Future<void> _start() async {
    final name = _nameCtrl.text.trim();
    if (name.length < 2) {
      _showSnack('Bitte gib einen Spitznamen mit mindestens 2 Zeichen ein.');
      return;
    }
    setState(() => _loading = true);
    try {
      await supabase.auth.signInAnonymously(
        data: {'display_name': name},
      );
    } catch (e) {
      _showSnack('Start fehlgeschlagen: $e');
      setState(() => _loading = false);
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final q = QuestTime.getDeterministicQuest(QuestTime.getActiveQuestDate());
    return Scaffold(
      appBar: AppBar(
        title: Text('MorgenQuest', style: GoogleFonts.fraunces(fontWeight: FontWeight.w600)),
        actions: [
          IconButton(
            onPressed: widget.onToggleTheme,
            icon: const Icon(Icons.brightness_6_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: MorningColors.sageSoft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text(
                        'HEUTIGE QUEST',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: MorningColors.sage,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      '„${q.title}“',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.fraunces(fontSize: 22, fontWeight: FontWeight.w600, height: 1.3),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Jeden Morgen um 8:00 Uhr (Europe/Berlin). Ohne E-Mail, ohne Druck.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).brightness == Brightness.dark
                            ? MorningColors.darkMuted
                            : MorningColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _nameCtrl,
                      maxLength: 30,
                      decoration: InputDecoration(
                        hintText: 'Dein Spitzname',
                        counterText: '',
                        filled: true,
                        fillColor: Theme.of(context).scaffoldBackgroundColor,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _loading ? null : _start,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(50),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: _loading
                          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Text('Loslegen', style: TextStyle(fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HomeShell extends StatefulWidget {
  final VoidCallback onToggleTheme;
  const HomeShell({super.key, required this.onToggleTheme});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;
  String _feedSubTab = 'freunde';
  bool _isOnline = true;
  StreamSubscription<List<ConnectivityResult>>? _connSub;

  Map<String, dynamic>? _profile;
  late String _questDate;
  late ActiveQuest _todayQuest;
  Map<String, dynamic>? _todayPost;
  int _todayRank = 1;

  List<Map<String, dynamic>> _feedPosts = [];
  List<Map<String, dynamic>> _myPosts = [];
  List<Map<String, dynamic>> _friends = [];
  List<Map<String, dynamic>> _pendingRequests = [];
  Set<String> _followingIds = {};
  Set<String> _blockedIds = {};
  List<Map<String, dynamic>> _offlineQueue = [];

  DateTime _calendarMonth = DateTime(DateTime.now().year, DateTime.now().month);
  final _picker = ImagePicker();
  File? _pickedImage;
  String _visibility = 'friends';
  final _captionCtrl = TextEditingController();
  bool _submitting = false;

  Map<String, bool> _settings = {
    'notify_quest_8': true,
    'notify_remind_21': true,
    'notify_nudge': true,
    'notify_friend_req': true,
    'analytics_opt_in': false,
  };

  @override
  void initState() {
    super.initState();
    _questDate = QuestTime.getActiveQuestDate();
    _todayQuest = QuestTime.getDeterministicQuest(_questDate);
    _initConnectivity();
    _loadLocalPrefs();
    _bootstrap();
  }

  @override
  void dispose() {
    _connSub?.cancel();
    _captionCtrl.dispose();
    super.dispose();
  }

  void _initConnectivity() {
    _connSub = Connectivity().onConnectivityChanged.listen((results) {
      final online = !results.contains(ConnectivityResult.none);
      if (mounted && online != _isOnline) {
        setState(() => _isOnline = online);
        if (online) _processOfflineQueue();
      }
    });
  }

  Future<void> _loadLocalPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final qStr = prefs.getString('mq_offline_post_queue');
    if (qStr != null) {
      final list = jsonDecode(qStr) as List;
      _offlineQueue = list.cast<Map<String, dynamic>>();
    }
    final sStr = prefs.getString('mq_user_settings');
    if (sStr != null) {
      final map = jsonDecode(sStr) as Map<String, dynamic>;
      _settings = map.map((k, v) => MapEntry(k, v == true));
    }
    if (mounted) setState(() {});
  }

  Future<void> _saveOfflineQueue() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('mq_offline_post_queue', jsonEncode(_offlineQueue));
  }

  Future<void> _bootstrap() async {
    await _ensureProfileExists();
    await _refreshData();
    await _processOfflineQueue();
  }

  Future<void> _ensureProfileExists() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    final existing = await supabase
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    if (existing != null) {
      setState(() => _profile = existing);
      return;
    }

    final nickname = (user.userMetadata?['display_name'] as String?) ?? 'Morgenfreund';
    var clean = nickname
        .toLowerCase()
        .replaceAll('ä', 'ae')
        .replaceAll('ö', 'oe')
        .replaceAll('ü', 'ue')
        .replaceAll('ß', 'ss')
        .replaceAll(RegExp(r'[^a-z0-9_]'), '');
    if (clean.isEmpty) clean = 'morgenfreund';
    if (clean.length > 18) clean = clean.substring(0, 18);
    final username = '${clean}_${1000 + Random().nextInt(9000)}';

    final inserted = await supabase
        .from('profiles')
        .insert({
          'id': user.id,
          'username': username,
          'display_name': nickname.length > 30 ? nickname.substring(0, 30) : nickname,
          'is_public': true,
          'follow_policy': 'everyone',
          'friend_req_policy': 'everyone',
        })
        .select()
        .single();

    setState(() => _profile = inserted);
  }

  Future<void> _refreshData() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;
    _questDate = QuestTime.getActiveQuestDate();
    _todayQuest = QuestTime.getDeterministicQuest(_questDate);

    try {
      final tPost = await supabase
          .from('posts')
          .select()
          .eq('user_id', user.id)
          .eq('quest_date', _questDate)
          .maybeSingle();

      int rank = 1;
      if (tPost != null) {
        final countRes = await supabase
            .from('posts')
            .select('id')
            .eq('quest_date', _questDate)
            .lte('created_at', tPost['created_at']);
        rank = (countRes as List).length;
      }

      final myPostsRes = await supabase
          .from('posts')
          .select()
          .eq('user_id', user.id)
          .order('quest_date', ascending: false);

      setState(() {
        _todayPost = tPost;
        _todayRank = rank;
        _myPosts = List<Map<String, dynamic>>.from(myPostsRes as List);
      });

      await _loadSocialGraph();
      if (_todayPost != null) {
        await _loadFeed();
      } else {
        setState(() => _feedPosts = []);
      }
    } catch (e) {
      debugPrint('Reload Hinweis: $e');
    }
  }

  Future<void> _loadFeed() async {
    final res = await supabase
        .from('posts')
        .select('''
          *,
          profiles:user_id (id, username, display_name, avatar_url, is_public),
          likes (user_id),
          comments (id, user_id, body, parent_id, created_at, profiles:user_id (username, display_name))
        ''')
        .eq('quest_date', _questDate)
        .order('created_at', ascending: false);

    final list = List<Map<String, dynamic>>.from(res as List)
        .where((p) => !_blockedIds.contains(p['user_id']))
        .toList();

    setState(() => _feedPosts = list);
  }

  Future<void> _loadSocialGraph() async {
    final uid = supabase.auth.currentUser?.id;
    if (uid == null) return;

    final fs = await supabase
        .from('friendships')
        .select('*, requester:requester_id(id, username, display_name), addressee:addressee_id(id, username, display_name)')
        .or('requester_id.eq.$uid,addressee_id.eq.$uid');

    final accepted = <Map<String, dynamic>>[];
    final pending = <Map<String, dynamic>>[];
    for (final f in (fs as List)) {
      final isReq = f['requester_id'] == uid;
      final other = isReq ? f['addressee'] : f['requester'];
      if (other == null) continue;
      final item = Map<String, dynamic>.from(other as Map);
      item['friendship_id'] = f['id'];
      if (f['status'] == 'accepted') {
        accepted.add(item);
      } else if (f['status'] == 'pending' && !isReq) {
        pending.add(item);
      }
    }

    final follows = await supabase
        .from('follows')
        .select('following_id')
        .eq('follower_id', uid);
    final blocks = await supabase
        .from('blocks')
        .select('blocked_id')
        .eq('blocker_id', uid);

    setState(() {
      _friends = accepted;
      _pendingRequests = pending;
      _followingIds = (follows as List).map((e) => e['following_id'].toString()).toSet();
      _blockedIds = (blocks as List).map((e) => e['blocked_id'].toString()).toSet();
    });
  }

  Future<File?> _compress(File file) async {
    final dir = await getTemporaryDirectory();
    final target = '${dir.path}/mq_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final result = await FlutterImageCompress.compressAndGetFile(
      file.absolute.path,
      target,
      minWidth: 1080,
      quality: 78,
    );
    return result != null ? File(result.path) : file;
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final x = await _picker.pickImage(source: source, imageQuality: 85);
    if (x == null) return;
    final compressed = await _compress(File(x.path));
    setState(() => _pickedImage = compressed);
  }

  Future<void> _uploadAndCreatePost({
    required File file,
    required String caption,
    required String visibility,
    required String questDate,
    String? createdAt,
  }) async {
    final uid = supabase.auth.currentUser!.id;
    final path = '$uid/${questDate}_${DateTime.now().millisecondsSinceEpoch}.jpg';
    await supabase.storage.from('quest-photos').upload(path, file);
    final publicUrl = supabase.storage.from('quest-photos').getPublicUrl(path);

    await supabase.from('posts').insert({
      'user_id': uid,
      'quest_date': questDate,
      'image_url': publicUrl,
      'caption': caption.trim(),
      'visibility': visibility,
      'created_at': createdAt ?? DateTime.now().toUtc().toIso8601String(),
    });
  }

  Future<void> _submitPost() async {
    if (_pickedImage == null) {
      _snack('Bitte mache oder wähle zuerst ein Foto aus.');
      return;
    }
    final caption = _captionCtrl.text.trim();

    if (!_isOnline) {
      _offlineQueue.add({
        'filePath': _pickedImage!.path,
        'caption': caption,
        'visibility': _visibility,
        'questDate': _questDate,
        'createdAt': DateTime.now().toUtc().toIso8601String(),
      });
      await _saveOfflineQueue();
      setState(() {
        _pickedImage = null;
        _captionCtrl.clear();
      });
      _snack('Offline gespeichert! Wird gesendet, sobald du wieder online bist.');
      return;
    }

    setState(() => _submitting = true);
    try {
      await _uploadAndCreatePost(
        file: _pickedImage!,
        caption: caption,
        visibility: _visibility,
        questDate: _questDate,
      );
      setState(() {
        _pickedImage = null;
        _captionCtrl.clear();
      });
      _snack('Dein Morgenmoment ist geteilt! Der Feed ist jetzt freigeschaltet.');
      await _refreshData();
    } catch (e) {
      _snack('Fehler beim Posten: $e');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _processOfflineQueue() async {
    if (!_isOnline || _offlineQueue.isEmpty) return;
    final remaining = <Map<String, dynamic>>[];
    for (final item in _offlineQueue) {
      try {
        final f = File(item['filePath'] as String);
        if (await f.exists()) {
          await _uploadAndCreatePost(
            file: f,
            caption: item['caption'] as String,
            visibility: item['visibility'] as String,
            questDate: item['questDate'] as String,
            createdAt: item['createdAt'] as String,
          );
        }
      } catch (_) {
        remaining.add(item);
      }
    }
    _offlineQueue = remaining;
    await _saveOfflineQueue();
    if (remaining.isEmpty) {
      _snack('Alle Offline-Posts wurden gesendet!');
      await _refreshData();
    }
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildTodayTab(),
      _buildFeedTab(),
      _buildFriendsTab(),
      _buildProfileTab(),
      _buildMoreTab(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('MorgenQuest', style: GoogleFonts.fraunces(fontSize: 20, fontWeight: FontWeight.w600)),
            const Text('Europe/Berlin • Kein Druck', style: TextStyle(fontSize: 11)),
          ],
        ),
        actions: [
          if (_offlineQueue.isNotEmpty)
            TextButton.icon(
              onPressed: _processOfflineQueue,
              icon: const Icon(Icons.cloud_upload_outlined, size: 18),
              label: Text('${_offlineQueue.length}'),
            ),
          IconButton(
            onPressed: widget.onToggleTheme,
            icon: const Icon(Icons.brightness_6_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          if (!_isOnline)
            Container(
              width: double.infinity,
              color: Colors.amber.shade100,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: const Text(
                'Du bist offline. Neue Posts werden später automatisch gesendet.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.black87),
              ),
            ),
          Expanded(child: pages[_tab]),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.wb_sunny_outlined), label: 'Heute'),
          NavigationDestination(icon: Icon(Icons.grid_view_outlined), label: 'Feed'),
          NavigationDestination(icon: Icon(Icons.people_outline), label: 'Freunde'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profil'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), label: 'Mehr'),
        ],
      ),
    );
  }

  Widget _buildTodayTab() {
    final dateFmt = DateFormat('EEEE, d. MMMM', 'de_DE').format(DateTime.parse(_questDate));

    if (_todayPost != null) {
      return RefreshIndicator(
        onRefresh: _refreshData,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: MorningColors.sageSoft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text('✓ Erledigt', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: MorningColors.sage)),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Du bist heute die $_todayRank. Person.',
                      style: GoogleFonts.fraunces(fontSize: 22, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                    Text('„${_todayQuest.title}“', textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AspectRatio(
                    aspectRatio: 4 / 5,
                    child: Image.network(_todayPost!['image_url'], fit: BoxFit.cover),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_todayPost!['caption']?.toString().isNotEmpty == true
                            ? _todayPost!['caption']
                            : 'Ein ruhiger Morgenmoment.'),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Sichtbarkeit: ${_visLabel(_todayPost!['visibility'])}', style: const TextStyle(fontSize: 12)),
                            TextButton(
                              onPressed: () => setState(() => _tab = 1),
                              child: const Text('Zum Feed →'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(dateFmt, style: const TextStyle(fontSize: 12)),
                    Chip(label: Text(_todayQuest.category, style: const TextStyle(fontSize: 11))),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '„${_todayQuest.title}“',
                  style: GoogleFonts.fraunces(fontSize: 22, fontWeight: FontWeight.w600, height: 1.3),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Erst posten, dann sehen: Teile dein Foto, um die Morgenmomente der anderen freizuschalten.',
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_pickedImage != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Stack(
                      children: [
                        AspectRatio(aspectRatio: 4 / 3, child: Image.file(_pickedImage!, fit: BoxFit.cover)),
                        Positioned(
                          right: 8,
                          top: 8,
                          child: FilledButton.tonal(
                            onPressed: () => setState(() => _pickedImage = null),
                            child: const Text('Ändern'),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickPhoto(ImageSource.camera),
                          icon: const Icon(Icons.camera_alt_outlined),
                          label: const Text('Kamera'),
                          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(80)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickPhoto(ImageSource.gallery),
                          icon: const Icon(Icons.photo_library_outlined),
                          label: const Text('Galerie'),
                          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(80)),
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 14),
                TextField(
                  controller: _captionCtrl,
                  maxLines: 2,
                  maxLength: 240,
                  decoration: const InputDecoration(
                    hintText: 'Ein kurzer Satz dazu...',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                const Text('Wer darf diesen Post sehen?', style: TextStyle(fontSize: 12)),
                const SizedBox(height: 8),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'public', label: Text('Öffentlich')),
                    ButtonSegment(value: 'friends', label: Text('Freunde')),
                    ButtonSegment(value: 'private', label: Text('Nur ich')),
                  ],
                  selected: {_visibility},
                  onSelectionChanged: (s) => setState(() => _visibility = s.first),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _submitting ? null : _submitPost,
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                  child: Text(_submitting ? 'Wird geteilt...' : 'Morgenmoment teilen'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _visLabel(String v) => v == 'public' ? 'Öffentlich' : (v == 'friends' ? 'Freunde' : 'Nur ich');

  Widget _buildFeedTab() {
    if (_todayPost == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('🔒', style: TextStyle(fontSize: 40)),
                  const SizedBox(height: 10),
                  Text('Noch gesperrt', style: GoogleFonts.fraunces(fontSize: 22, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  const Text(
                    'Teile erst deinen eigenen Morgenmoment, um die Posts der anderen freizuschalten. („Nur ich“ zählt auch!)',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: () => setState(() => _tab = 0),
                    child: const Text('Zur heutigen Quest'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final uid = supabase.auth.currentUser!.id;
    final friendIds = _friends.map((f) => f['id'].toString()).toSet();
    var list = List<Map<String, dynamic>>.from(_feedPosts);

    if (_feedSubTab == 'freunde') {
      list = list.where((p) => p['user_id'] == uid || friendIds.contains(p['user_id'])).toList();
    } else if (_feedSubTab == 'folge') {
      list = list.where((p) => _followingIds.contains(p['user_id'])).toList();
    } else if (_feedSubTab == 'beliebt') {
      list.sort((a, b) => ((b['likes'] as List?)?.length ?? 0).compareTo((a['likes'] as List?)?.length ?? 0));
    }

    return RefreshIndicator(
      onRefresh: _loadFeed,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'freunde', label: Text('Freunde')),
              ButtonSegment(value: 'folge', label: Text('Folge ich')),
              ButtonSegment(value: 'beliebt', label: Text('Beliebt')),
            ],
            selected: {_feedSubTab},
            onSelectionChanged: (s) => setState(() => _feedSubTab = s.first),
          ),
          const SizedBox(height: 14),
          if (list.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text('Hier gibt es für heute noch keine Posts.', textAlign: TextAlign.center),
              ),
            )
          else
            ...list.map(_buildPostCard),
        ],
      ),
    );
  }

  Widget _buildPostCard(Map<String, dynamic> p) {
    final uid = supabase.auth.currentUser!.id;
    final likes = (p['likes'] as List?) ?? [];
    final hasLiked = likes.any((l) => l['user_id'] == uid);
    final comments = (p['comments'] as List?) ?? [];
    final author = (p['profiles'] as Map?) ?? {};
    final timeStr = DateFormat('HH:mm').format(DateTime.parse(p['created_at']).toLocal());

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            title: Text(author['display_name'] ?? 'Unbekannt', style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text('@${author['username'] ?? 'user'} • $timeStr Uhr', style: const TextStyle(fontSize: 12)),
          ),
          AspectRatio(
            aspectRatio: 4 / 5,
            child: Image.network(p['image_url'], fit: BoxFit.cover),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if ((p['caption'] ?? '').toString().isNotEmpty)
                  Text(p['caption']),
                const SizedBox(height: 8),
                Row(
                  children: [
                    TextButton.icon(
                      onPressed: () async {
                        if (hasLiked) {
                          await supabase.from('likes').delete().eq('post_id', p['id']).eq('user_id', uid);
                        } else {
                          await supabase.from('likes').insert({'post_id': p['id'], 'user_id': uid});
                        }
                        await _loadFeed();
                      },
                      icon: Icon(hasLiked ? Icons.favorite : Icons.favorite_border, color: hasLiked ? Colors.redAccent : null),
                      label: Text('${likes.length}'),
                    ),
                    TextButton.icon(
                      onPressed: () => _openComments(p),
                      icon: const Icon(Icons.chat_bubble_outline),
                      label: Text('${comments.length}'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openComments(Map<String, dynamic> post) {
    final ctrl = TextEditingController();
    final comments = (post['comments'] as List?) ?? [];
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Kommentare (${comments.length})', style: GoogleFonts.fraunces(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            if (comments.isEmpty)
              const Text('Noch keine Kommentare. Schreib den ersten!')
            else
              ...comments.map((c) => ListTile(
                    dense: true,
                    title: Text('@${c['profiles']?['username'] ?? 'freund'}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                    subtitle: Text(c['body'] ?? ''),
                  )),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: ctrl,
                    decoration: const InputDecoration(hintText: 'Schreib etwas Nettes...', border: OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () async {
                    final text = ctrl.text.trim();
                    if (text.isEmpty) return;
                    await supabase.from('comments').insert({
                      'post_id': post['id'],
                      'user_id': supabase.auth.currentUser!.id,
                      'body': text,
                    });
                    if (ctx.mounted) Navigator.pop(ctx);
                    await _loadFeed();
                  },
                  child: const Text('Senden'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFriendsTab() {
    final username = _profile?['username'] ?? '';
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Dein Profil-Link', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Text('https://morgenquest.app/?u=$username', style: const TextStyle(fontSize: 12)),
                const SizedBox(height: 10),
                FilledButton.tonalIcon(
                  onPressed: () => Share.share('Mach mit bei MorgenQuest! Mein Profil: @$username'),
                  icon: const Icon(Icons.share_outlined),
                  label: const Text('Link teilen'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        if (_pendingRequests.isNotEmpty) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('OFFENE ANFRAGEN', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                  ..._pendingRequests.map((r) => ListTile(
                        title: Text('@${r['username']}'),
                        trailing: Wrap(
                          spacing: 6,
                          children: [
                            FilledButton(
                              onPressed: () async {
                                await supabase.from('friendships').update({'status': 'accepted'}).eq('id', r['friendship_id']);
                                _snack('Ihr seid jetzt Freunde!');
                                await _loadSocialGraph();
                              },
                              child: const Text('Ja'),
                            ),
                            OutlinedButton(
                              onPressed: () async {
                                await supabase.from('friendships').delete().eq('id', r['friendship_id']);
                                await _loadSocialGraph();
                              },
                              child: const Text('Nein'),
                            ),
                          ],
                        ),
                      )),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('DEINE FREUNDE (${_friends.length})', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                if (_friends.isEmpty)
                  const Text('Noch keine Freunde hinzugefügt. Lade echte Freunde ein!')
                else
                  ..._friends.map((f) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(f['display_name'] ?? ''),
                        subtitle: Text('@${f['username'] ?? ''}'),
                        trailing: FilledButton.tonal(
                          onPressed: () async {
                            try {
                              await supabase.from('nudges').insert({
                                'sender_id': supabase.auth.currentUser!.id,
                                'receiver_id': f['id'],
                                'quest_date': _questDate,
                              });
                              _snack('Du hast ${f['display_name']} freundlich angestupst.');
                            } catch (_) {
                              _snack('Heute schon angestupst.');
                            }
                          },
                          child: const Text('👋 Anstupsen'),
                        ),
                      )),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProfileTab() {
    final name = (_profile?['display_name'] as String?) ?? 'Morgenfreund';
    final username = (_profile?['username'] as String?) ?? 'user';
    final daysInMonth = DateUtils.getDaysInMonth(_calendarMonth.year, _calendarMonth.month);
    final firstWeekday = DateTime(_calendarMonth.year, _calendarMonth.month, 1).weekday - 1;
    final postMap = {for (final p in _myPosts) p['quest_date'].toString(): p};

    final hasFirst = _myPosts.isNotEmpty;
    final hasFive = _myPosts.length >= 5;
    final hasEarly = _myPosts.any((p) {
      final h = QuestTime.berlinHourFromIso(p['created_at']);
      return h >= 4 && h < 9;
    });
    final hasNight = _myPosts.any((p) {
      final h = QuestTime.berlinHourFromIso(p['created_at']);
      return h >= 22 || h < 4;
    });
    final hasPrivate = _myPosts.any((p) => p['visibility'] == 'private');

    final badges = [
      ('🌱', 'Erster Schritt', 'Erste Quest geteilt', hasFirst),
      ('🌅', 'Frühaufsteher', 'Vor 9:00 Uhr gepostet', hasEarly),
      ('🌙', 'Nachteule', 'Nach 22:00 Uhr gepostet', hasNight),
      ('🍵', 'Stiller Genießer', '„Nur ich“ geteilt', hasPrivate),
      ('✨', 'Morgen-Sammler', '5 Quests erlebt', hasFive),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: MorningColors.accent.withValues(alpha: 0.15),
                  child: Text(name[0].toUpperCase(), style: GoogleFonts.fraunces(fontSize: 24, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(height: 8),
                Text(name, style: GoogleFonts.fraunces(fontSize: 20, fontWeight: FontWeight.w600)),
                Text('@$username', style: const TextStyle(fontSize: 12)),
                const Divider(height: 28),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _stat('${_myPosts.length}', 'Quests'),
                    _stat('${_friends.length}', 'Freunde'),
                    _stat('${_followingIds.length}', 'Folge ich'),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () => setState(() => _calendarMonth = DateTime(_calendarMonth.year, _calendarMonth.month - 1)),
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Text(DateFormat('MMMM yyyy', 'de_DE').format(_calendarMonth), style: const TextStyle(fontWeight: FontWeight.w600)),
                    IconButton(
                      onPressed: () => setState(() => _calendarMonth = DateTime(_calendarMonth.year, _calendarMonth.month + 1)),
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, crossAxisSpacing: 4, mainAxisSpacing: 4),
                  itemCount: firstWeekday + daysInMonth,
                  itemBuilder: (_, idx) {
                    if (idx < firstWeekday) return const SizedBox.shrink();
                    final day = idx - firstWeekday + 1;
                    final key = '${_calendarMonth.year}-${_calendarMonth.month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
                    final post = postMap[key];
                    if (post != null) {
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(post['image_url'], fit: BoxFit.cover),
                      );
                    }
                    return Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text('$day', style: const TextStyle(fontSize: 11)),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Deine Badges', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: badges.map((b) => Opacity(
                        opacity: b.$4 ? 1 : 0.45,
                        child: Chip(
                          avatar: Text(b.$1),
                          label: Text(b.$2, style: const TextStyle(fontSize: 12)),
                        ),
                      )).toList(),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _stat(String val, String label) => Column(
        children: [
          Text(val, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Text(label, style: const TextStyle(fontSize: 11)),
        ],
      );

  Widget _buildMoreTab() {
    Future<void> toggle(String key, bool val) async {
      setState(() => _settings[key] = val);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('mq_user_settings', jsonEncode(_settings));
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Column(
            children: [
              SwitchListTile(
                title: const Text('Quest um 8:00 Uhr'),
                value: _settings['notify_quest_8'] ?? true,
                onChanged: (v) => toggle('notify_quest_8', v),
              ),
              SwitchListTile(
                title: const Text('Erinnerung um 21:00 Uhr'),
                value: _settings['notify_remind_21'] ?? true,
                onChanged: (v) => toggle('notify_remind_21', v),
              ),
              SwitchListTile(
                title: const Text('Freundliche Anstupser'),
                value: _settings['notify_nudge'] ?? true,
                onChanged: (v) => toggle('notify_nudge', v),
              ),
              SwitchListTile(
                title: const Text('Absturzberichte (Opt-in)'),
                value: _settings['analytics_opt_in'] ?? false,
                onChanged: (v) => toggle('analytics_opt_in', v),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OutlinedButton(
                  onPressed: () async {
                    await supabase.auth.signOut();
                  },
                  child: const Text('Abmelden'),
                ),
                const SizedBox(height: 8),
                FilledButton.tonal(
                  onPressed: () async {
                    final uid = supabase.auth.currentUser?.id;
                    if (uid != null) {
                      await supabase.from('profiles').delete().eq('id', uid);
                    }
                    await supabase.auth.signOut();
                  },
                  style: FilledButton.styleFrom(foregroundColor: Colors.red.shade700),
                  child: const Text('Account & Daten löschen'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
