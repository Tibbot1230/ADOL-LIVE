import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const Color adolPurple = Color(0xFF35105E);
const Color adolDeepPurple = Color(0xFF170629);
const Color adolPink = Color(0xFFFF4FA3);
const Color adolLavender = Color(0xFFB98BFF);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  if (supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty) {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
    );
    runApp(const AdolLiveApp());
  } else {
    runApp(const ConfigurationApp());
  }
}

class ConfigurationApp extends StatelessWidget {
  const ConfigurationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ADOL LIVE',
      theme: appTheme(),
      home: const Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'ADOL LIVE সেটআপ সম্পূর্ণ হয়নি। GitHub Actions-এ SUPABASE_URL এবং SUPABASE_ANON_KEY Secrets যোগ করে APK Build করুন।',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 17, height: 1.5),
            ),
          ),
        ),
      ),
    );
  }
}

ThemeData appTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: const Color(0xFFF8F4FC),
    colorScheme: ColorScheme.fromSeed(
      seedColor: adolPurple,
      primary: adolPurple,
      secondary: adolPink,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: adolPurple,
      foregroundColor: Colors.white,
      elevation: 0,
    ),
    fontFamily: null,
  );
}

class AdolLiveApp extends StatelessWidget {
  const AdolLiveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ADOL LIVE',
      theme: appTheme(),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        final session = Supabase.instance.client.auth.currentSession;
        if (session != null) return const HomeScreen();
        return const LoginScreen();
      },
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isSignUp = false;
  bool _loading = false;
  bool _hidePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.length < 6) {
      _message('সঠিক ইমেইল এবং কমপক্ষে ৬ অক্ষরের পাসওয়ার্ড দিন।');
      return;
    }
    setState(() => _loading = true);
    try {
      if (_isSignUp) {
        final result = await Supabase.instance.client.auth.signUp(
          email: email,
          password: password,
        );
        if (result.session == null) {
          _message('রেজিস্ট্রেশন হয়েছে। ইমেইল যাচাই করে লগইন করুন।');
        }
      } else {
        await Supabase.instance.client.auth.signInWithPassword(
          email: email,
          password: password,
        );
      }
    } on AuthException catch (e) {
      _message(e.message);
    } catch (_) {
      _message('কাজটি সম্পন্ন হয়নি। ইন্টারনেট সংযোগ পরীক্ষা করুন।');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resetPassword() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      _message('আগে আপনার ইমেইল লিখুন।');
      return;
    }
    try {
      await Supabase.instance.client.auth.resetPasswordForEmail(email);
      _message('পাসওয়ার্ড পরিবর্তনের লিংক আপনার ইমেইলে পাঠানো হয়েছে।');
    } on AuthException catch (e) {
      _message(e.message);
    } catch (_) {
      _message('লিংক পাঠানো যায়নি। আবার চেষ্টা করুন।');
    }
  }

  void _message(String value) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(value), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [adolDeepPurple, adolPurple, Color(0xFF762B91)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 430),
                child: Column(
                  children: [
                    Container(
                      width: 86,
                      height: 86,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.13),
                        shape: BoxShape.circle,
                        border: Border.all(color: adolPink, width: 2),
                      ),
                      child: const Icon(Icons.mic_rounded,
                          color: Colors.white, size: 45),
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'ADOL LIVE',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 31,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 7),
                    const Text(
                      'Connect • Talk • Enjoy',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                    const SizedBox(height: 30),
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            _isSignUp ? 'নতুন অ্যাকাউন্ট খুলুন' : 'স্বাগতম',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: adolPurple,
                              fontSize: 23,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 20),
                          TextField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: _inputDecoration(
                              'ইমেইল ঠিকানা',
                              Icons.email_outlined,
                            ),
                          ),
                          const SizedBox(height: 13),
                          TextField(
                            controller: _passwordController,
                            obscureText: _hidePassword,
                            decoration: _inputDecoration(
                              'পাসওয়ার্ড',
                              Icons.lock_outline,
                            ).copyWith(
                              suffixIcon: IconButton(
                                onPressed: () => setState(
                                    () => _hidePassword = !_hidePassword),
                                icon: Icon(_hidePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            height: 50,
                            child: FilledButton(
                              onPressed: _loading ? null : _submit,
                              style: FilledButton.styleFrom(
                                backgroundColor: adolPurple,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: _loading
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(
                                      _isSignUp ? 'রেজিস্ট্রেশন করুন' : 'লগইন',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          ),
                          if (!_isSignUp)
                            TextButton(
                              onPressed: _resetPassword,
                              child: const Text('পাসওয়ার্ড ভুলে গেছেন?'),
                            ),
                          const Divider(height: 24),
                          TextButton(
                            onPressed: () =>
                                setState(() => _isSignUp = !_isSignUp),
                            child: Text(
                              _isSignUp
                                  ? 'আগে অ্যাকাউন্ট আছে? লগইন করুন'
                                  : 'নতুন অ্যাকাউন্ট তৈরি করুন',
                              style: const TextStyle(
                                color: adolPurple,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: adolPurple),
      filled: true,
      fillColor: const Color(0xFFF5F0FA),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide.none,
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;
  String _feed = 'Following';

  final List<Map<String, dynamic>> _rooms = [
    {
      'name': 'বন্ধুদের আড্ডা',
      'host': 'ADOL Host',
      'category': 'আড্ডা',
      'seats': 10,
      'online': 28,
      'private': false,
    },
    {
      'name': 'গানের আসর 🎵',
      'host': 'Music Lover',
      'category': 'গানের আসর',
      'seats': 12,
      'online': 46,
      'private': false,
    },
    {
      'name': 'চলো গল্প করি',
      'host': 'New Friends',
      'category': 'বন্ধুত্ব',
      'seats': 15,
      'online': 19,
      'private': false,
    },
  ];

  Future<void> _signOut() async {
    await Supabase.instance.client.auth.signOut();
  }

  void _createRoom() async {
    final room = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => const CreateRoomScreen()),
    );
    if (room != null) setState(() => _rooms.insert(0, room));
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _homeContent(),
      const SimplePage(title: 'Game Center', icon: Icons.sports_esports),
      const SimplePage(title: 'Discover', icon: Icons.explore),
      const SimplePage(title: 'Messages', icon: Icons.chat_bubble_outline),
      const ProfilePage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.graphic_eq_rounded, color: adolPink, size: 27),
            SizedBox(width: 8),
            Text('ADOL LIVE',
                style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1)),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.search_rounded),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none_rounded),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'logout') _signOut();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'logout',
                child: Text('লগআউট'),
              ),
            ],
          ),
        ],
      ),
      body: pages[_tab],
      floatingActionButton: _tab == 0
          ? FloatingActionButton(
              onPressed: _createRoom,
              backgroundColor: adolPink,
              foregroundColor: Colors.white,
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (value) => setState(() => _tab = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(
              icon: Icon(Icons.sports_esports_outlined), label: 'Game'),
          NavigationDestination(
              icon: Icon(Icons.explore_outlined), label: 'Discover'),
          NavigationDestination(
              icon: Icon(Icons.chat_bubble_outline), label: 'Message'),
          NavigationDestination(
              icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _homeContent() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(15, 14, 15, 90),
      children: [
        Row(
          children: ['Following', 'Party', 'Live', 'Discover'].map((item) {
            final selected = _feed == item;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _feed = item),
                child: Container(
                  margin: const EdgeInsets.only(right: 5),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: selected ? adolPurple : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    item,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: selected ? Colors.white : adolPurple,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 15),
        Container(
          height: 132,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              colors: [adolPurple, Color(0xFF8C3BAA), adolPink],
            ),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Welcome to ADOL LIVE',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.w900)),
              SizedBox(height: 7),
              Text('Meet new friends and enjoy voice chat.',
                  style: TextStyle(color: Colors.white, fontSize: 13)),
            ],
          ),
        ),
        const SizedBox(height: 17),
        Row(
          children: const [
            _Shortcut(icon: Icons.card_giftcard, label: 'Rewards'),
            _Shortcut(icon: Icons.favorite, label: 'CP Center'),
            _Shortcut(icon: Icons.emoji_events, label: 'Family Rank'),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Live Rooms',
                style: TextStyle(
                    fontSize: 19,
                    color: adolPurple,
                    fontWeight: FontWeight.w900)),
            Text('${_rooms.length} rooms',
                style: const TextStyle(color: Colors.black54)),
          ],
        ),
        const SizedBox(height: 10),
        ..._rooms.map((room) => _RoomCard(
              room: room,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => RoomScreen(room: room),
                ),
              ),
            )),
      ],
    );
  }
}

class _Shortcut extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Shortcut({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          children: [
            Icon(icon, color: adolPink, size: 25),
            const SizedBox(height: 6),
            Text(label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: adolPurple,
                    fontSize: 11,
                    fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

class _RoomCard extends StatelessWidget {
  final Map<String, dynamic> room;
  final VoidCallback onTap;
  const _RoomCard({required this.room, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 11),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 55,
                height: 55,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [adolPurple, adolPink]),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(Icons.mic, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(room['name'],
                        style: const TextStyle(
                            color: adolPurple,
                            fontWeight: FontWeight.bold,
                            fontSize: 15)),
                    const SizedBox(height: 5),
                    Text('${room['host']} • ${room['category']}',
                        style: const TextStyle(
                            color: Colors.black54, fontSize: 12)),
                    const SizedBox(height: 5),
                    Text('${room['online']} online  •  ${room['seats']} seats',
                        style: const TextStyle(
                            color: adolPink,
                            fontSize: 11,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: adolPurple),
            ],
          ),
        ),
      ),
    );
  }
}

class CreateRoomScreen extends StatefulWidget {
  const CreateRoomScreen({super.key});

  @override
  State<CreateRoomScreen> createState() => _CreateRoomScreenState();
}

class _CreateRoomScreenState extends State<CreateRoomScreen> {
  final _name = TextEditingController(text: 'ADOL LIVE Room');
  String _category = 'আড্ডা';
  int _seats = 12;
  bool _private = false;
  final _password = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _password.dispose();
    super.dispose();
  }

  void _create() {
    if (_name.text.trim().isEmpty) return;
    if (_private && _password.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('প্রাইভেট রুমের পাসওয়ার্ড দিন।')),
      );
      return;
    }
    Navigator.pop(context, {
      'name': _name.text.trim(),
      'host': Supabase.instance.client.auth.currentUser?.email ?? 'Host',
      'category': _category,
      'seats': _seats,
      'online': 1,
      'private': _private,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Room')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          TextField(
            controller: _name,
            decoration: const InputDecoration(
              labelText: 'Room name',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 17),
          DropdownButtonFormField<String>(
            value: _category,
            decoration: const InputDecoration(
                labelText: 'Category', border: OutlineInputBorder()),
            items: ['আড্ডা', 'গানের আসর', 'গেম', 'বন্ধুত্ব', 'অন্যান্য']
                .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                .toList(),
            onChanged: (v) => setState(() => _category = v ?? _category),
          ),
          const SizedBox(height: 17),
          const Text('Voice seats',
              style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 9,
            children: [10, 12, 15, 20, 30].map((value) {
              return ChoiceChip(
                label: Text('$value'),
                selected: _seats == value,
                onSelected: (_) => setState(() => _seats = value),
              );
            }).toList(),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Private room'),
            value: _private,
            onChanged: (v) => setState(() => _private = v),
          ),
          if (_private)
            TextField(
              controller: _password,
              decoration: const InputDecoration(
                labelText: 'Room password',
                border: OutlineInputBorder(),
              ),
            ),
          const SizedBox(height: 24),
          SizedBox(
            height: 50,
            child: FilledButton(
              onPressed: _create,
              style: FilledButton.styleFrom(backgroundColor: adolPurple),
              child: const Text('Create Room'),
            ),
          ),
        ],
      ),
    );
  }
}

class RoomScreen extends StatefulWidget {
  final Map<String, dynamic> room;
  const RoomScreen({super.key, required this.room});

  @override
  State<RoomScreen> createState() => _RoomScreenState();
}

class _RoomScreenState extends State<RoomScreen> {
  final Set<int> _takenSeats = {1, 4};
  int? _mySeat;

  @override
  Widget build(BuildContext context) {
    final count = widget.room['seats'] as int;
    return Scaffold(
      backgroundColor: adolDeepPurple,
      appBar: AppBar(
        backgroundColor: adolPurple,
        title: Text(widget.room['name']),
        actions: [
          IconButton(
              onPressed: () {},
              icon: const Icon(Icons.more_horiz_rounded)),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.mic, color: adolPink),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(widget.room['category'],
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                ),
                const Icon(Icons.people, color: Colors.white70, size: 18),
                const SizedBox(width: 5),
                Text('${widget.room['online']}',
                    style: const TextStyle(color: Colors.white)),
              ],
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: count,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 16,
                crossAxisSpacing: 12,
                childAspectRatio: 0.85,
              ),
              itemBuilder: (context, index) {
                final seat = index + 1;
                final occupied = _takenSeats.contains(seat);
                return GestureDetector(
                  onTap: () {
                    if (occupied && _mySeat != seat) return;
                    setState(() {
                      if (_mySeat == seat) {
                        _takenSeats.remove(seat);
                        _mySeat = null;
                      } else {
                        if (_mySeat != null) _takenSeats.remove(_mySeat);
                        _takenSeats.add(seat);
                        _mySeat = seat;
                      }
                    });
                  },
                  child: Column(
                    children: [
                      Container(
                        width: 57,
                        height: 57,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: occupied
                              ? adolPink.withValues(alpha: 0.25)
                              : Colors.white.withValues(alpha: 0.10),
                          border: Border.all(
                            color: _mySeat == seat
                                ? adolPink
                                : Colors.white38,
                            width: _mySeat == seat ? 2.5 : 1,
                          ),
                        ),
                        child: Icon(
                          occupied ? Icons.person : Icons.add,
                          color: Colors.white,
                          size: 25,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        occupied ? (seat == _mySeat ? 'You' : 'User') : 'Seat $seat',
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 10),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
            decoration: const BoxDecoration(
              color: Color(0xFF281044),
              borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _RoomAction(icon: Icons.chat_bubble_outline, label: 'Chat'),
                _RoomAction(icon: Icons.card_giftcard, label: 'Gift'),
                _RoomAction(icon: Icons.mic, label: 'Mic'),
                _RoomAction(icon: Icons.share_outlined, label: 'Share'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RoomAction extends StatelessWidget {
  final IconData icon;
  final String label;
  const _RoomAction({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          backgroundColor: Colors.white.withValues(alpha: 0.12),
          child: Icon(icon, color: Colors.white),
        ),
        const SizedBox(height: 5),
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 11)),
      ],
    );
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 20),
        const CircleAvatar(
          radius: 43,
          backgroundColor: adolPurple,
          child: Icon(Icons.person, color: Colors.white, size: 45),
        ),
        const SizedBox(height: 12),
        Text(
          user?.email ?? 'ADOL LIVE User',
          textAlign: TextAlign.center,
          style: const TextStyle(
              color: adolPurple, fontSize: 17, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),
        _profileTile(Icons.account_balance_wallet_outlined, 'My Wallet'),
        _profileTile(Icons.inventory_2_outlined, 'Item Bag'),
        _profileTile(Icons.workspace_premium_outlined, 'VIP Center'),
        _profileTile(Icons.people_outline, 'Friends'),
        _profileTile(Icons.settings_outlined, 'Settings'),
        const SizedBox(height: 15),
        FilledButton.icon(
          onPressed: () => Supabase.instance.client.auth.signOut(),
          icon: const Icon(Icons.logout),
          label: const Text('Logout'),
          style: FilledButton.styleFrom(backgroundColor: adolPurple),
        ),
      ],
    );
  }

  Widget _profileTile(IconData icon, String title) {
    return Card(
      elevation: 0,
      color: Colors.white,
      child: ListTile(
        leading: Icon(icon, color: adolPurple),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}

class SimplePage extends StatelessWidget {
  final String title;
  final IconData icon;
  const SimplePage({super.key, required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 58, color: adolPurple),
          const SizedBox(height: 12),
          Text(title,
              style: const TextStyle(
                  color: adolPurple,
                  fontSize: 22,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          const Text('এই অংশটি পরের ধাপে তৈরি করা হবে।',
              style: TextStyle(color: Colors.black54)),
        ],
      ),
    );
  }
}
