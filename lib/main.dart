import 'package:flutter/material.dart';

void main() {
  runApp(const AdolLiveApp());
}

const purple = Color(0xFF7200C8);
const darkPurple = Color(0xFF19002E);
const pink = Color(0xFFFF3FA4);
const gold = Color(0xFFFFD36A);
const pageBg = Color(0xFFF8F3FF);

class AdolLiveApp extends StatelessWidget {
  const AdolLiveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ADOL LIVE',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: pageBg,
        colorScheme: ColorScheme.fromSeed(seedColor: purple),
      ),
      home: const HomeScreen(),
    );
  }
}

class LiveRoom {
  LiveRoom({
    required this.name,
    required this.owner,
    required this.seatCount,
    required this.password,
  });

  final String name;
  final String owner;
  final int seatCount;
  final String password;
  final Set<int> occupiedSeats = {};
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedTab = 0;
  String category = 'Following';
  final List<LiveRoom> rooms = [
    LiveRoom(name: 'Music Party', owner: 'ADOL Host', seatCount: 12, password: ''),
    LiveRoom(name: 'Friends Hangout', owner: 'Room Owner', seatCount: 10, password: ''),
    LiveRoom(name: 'Game Zone', owner: 'Game Lover', seatCount: 15, password: ''),
  ];

  Future<void> _createRoom() async {
    final nameController = TextEditingController(text: 'My Live Room');
    final passwordController = TextEditingController();
    int seatCount = 12;
    bool isPrivate = false;

    final room = await showDialog<LiveRoom>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Create Live Room'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Room name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 18),
                const Text('Choose Voice Seats',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [10, 12, 15, 20, 30].map((count) {
                    final active = seatCount == count;
                    return ChoiceChip(
                      label: Text('$count Seats'),
                      selected: active,
                      selectedColor: purple.withOpacity(.16),
                      onSelected: (_) =>
                          setDialogState(() => seatCount = count),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Private room'),
                  value: isPrivate,
                  onChanged: (value) =>
                      setDialogState(() => isPrivate = value),
                ),
                if (isPrivate) ...[
                  TextField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Room password',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: purple),
              onPressed: () {
                final roomName = nameController.text.trim();
                if (roomName.isEmpty ||
                    (isPrivate && passwordController.text.trim().isEmpty)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Enter room name and required password'),
                    ),
                  );
                  return;
                }
                Navigator.pop(
                  dialogContext,
                  LiveRoom(
                    name: roomName,
                    owner: 'You',
                    seatCount: seatCount,
                    password: isPrivate ? passwordController.text.trim() : '',
                  ),
                );
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );

    if (room != null && mounted) {
      setState(() => rooms.insert(0, room));
      _openRoom(room);
    }
  }

  Future<void> _openRoom(LiveRoom room) async {
    if (room.password.isNotEmpty) {
      final controller = TextEditingController();
      final accepted = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Private Room'),
          content: TextField(
            controller: controller,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Enter password'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(
                context,
                controller.text == room.password,
              ),
              child: const Text('Enter'),
            ),
          ],
        ),
      );
      if (accepted != true) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Incorrect password')),
          );
        }
        return;
      }
    }
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => RoomScreen(room: room)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _header(),
            _categories(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(14),
                children: [
                  _banner(),
                  const SizedBox(height: 18),
                  _shortcuts(),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Live Rooms',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            color: darkPurple,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: _createRoom,
                        child: const Text('Create Room'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ...rooms.map(
                    (room) => _roomCard(
                      room,
                      onTap: () => _openRoom(room),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createRoom,
        backgroundColor: purple,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Create Room'),
      ),
      bottomNavigationBar: _bottomBar(),
    );
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          const Icon(Icons.graphic_eq, color: purple, size: 34),
          const SizedBox(width: 8),
          const Text(
            'ADOL LIVE',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w900,
              color: purple,
              letterSpacing: 1,
            ),
          ),
          const Spacer(),
          _iconButton(Icons.search),
          const SizedBox(width: 8),
          _iconButton(Icons.notifications_none),
        ],
      ),
    );
  }

  Widget _iconButton(IconData icon) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: IconButton(
        onPressed: () {},
        icon: Icon(icon, color: purple),
      ),
    );
  }

  Widget _categories() {
    final items = ['Following', 'Party', 'Live', 'Discover'];
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        children: items.map((item) {
          final active = category == item;
          return GestureDetector(
            onTap: () => setState(() => category = item),
            child: Container(
              margin: const EdgeInsets.only(right: 22),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: active ? purple : Colors.transparent,
                    width: 3,
                  ),
                ),
              ),
              child: Text(
                item,
                style: TextStyle(
                  color: active ? purple : Colors.black54,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _banner() {
    return Container(
      height: 145,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [darkPurple, purple, Color(0xFFB000D9)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: 0,
            top: 8,
            child: Icon(
              Icons.headphones,
              size: 95,
              color: Colors.white.withOpacity(0.16),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'WELCOME TO',
                style: TextStyle(
                  color: gold,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                'ADOL LIVE',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 27,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Text(
                'Connect • Talk • Enjoy',
                style: TextStyle(color: Colors.white70),
              ),
              const Spacer(),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: pink,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                ),
                onPressed: _createRoom,
                child: const Text('Create a Room'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _shortcuts() {
    return Row(
      children: [
        _shortcut(Icons.card_giftcard, 'Rewards', pink),
        const SizedBox(width: 9),
        _shortcut(Icons.favorite, 'CP Center', purple),
        const SizedBox(width: 9),
        _shortcut(Icons.emoji_events, 'Family Rank', Colors.orange),
      ],
    );
  }

  Widget _shortcut(IconData icon, String title, Color color) {
    return Expanded(
      child: Container(
        height: 82,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 27),
            const SizedBox(height: 7),
            Text(
              title,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _roomCard(LiveRoom room, {required VoidCallback onTap}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                height: 58,
                width: 58,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: const LinearGradient(colors: [purple, pink]),
                ),
                child: const Text('🎙️', style: TextStyle(fontSize: 29)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      room.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${room.owner} • ${room.seatCount} Voice Seats',
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              if (room.password.isNotEmpty)
                const Icon(Icons.lock, color: purple, size: 17),
              const SizedBox(width: 8),
              const Icon(Icons.circle, color: Colors.red, size: 9),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bottomBar() {
    final icons = [
      Icons.home_rounded,
      Icons.sports_esports,
      Icons.explore,
      Icons.message,
      Icons.person,
    ];
    final labels = ['Home', 'Game', 'Discover', 'Message', 'Profile'];
    return Container(
      padding: const EdgeInsets.only(top: 9, bottom: 8),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 12)],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(icons.length, (index) {
          final active = selectedTab == index;
          return GestureDetector(
            onTap: () => setState(() => selectedTab = index),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icons[index],
                  color: active ? purple : Colors.grey,
                  size: 25,
                ),
                const SizedBox(height: 4),
                Text(
                  labels[index],
                  style: TextStyle(
                    fontSize: 10,
                    color: active ? purple : Colors.grey,
                    fontWeight: active ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class RoomScreen extends StatefulWidget {
  const RoomScreen({super.key, required this.room});

  final LiveRoom room;

  @override
  State<RoomScreen> createState() => _RoomScreenState();
}

class _RoomScreenState extends State<RoomScreen> {
  int? mySeat;

  @override
  void dispose() {
    if (mySeat != null) widget.room.occupiedSeats.remove(mySeat);
    super.dispose();
  }

  void _toggleSeat(int seat) {
    setState(() {
      if (mySeat == seat) {
        widget.room.occupiedSeats.remove(seat);
        mySeat = null;
      } else if (mySeat == null && !widget.room.occupiedSeats.contains(seat)) {
        widget.room.occupiedSeats.add(seat);
        mySeat = seat;
      } else if (mySeat != null &&
          !widget.room.occupiedSeats.contains(seat)) {
        widget.room.occupiedSeats.remove(mySeat);
        widget.room.occupiedSeats.add(seat);
        mySeat = seat;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.room.seatCount;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: darkPurple,
        foregroundColor: Colors.white,
        title: Text(widget.room.name),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.more_horiz),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [darkPurple, Color(0xFF3B075C), Color(0xFF19002E)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 16),
            Text(
              'HOST: ${widget.room.owner}',
              style: const TextStyle(
                color: gold,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 18,
                  crossAxisSpacing: 14,
                  childAspectRatio: .88,
                ),
                itemCount: count,
                itemBuilder: (context, index) {
                  final seat = index + 1;
                  final occupied = widget.room.occupiedSeats.contains(seat);
                  final mine = mySeat == seat;
                  return InkWell(
                    onTap: () => _toggleSeat(seat),
                    borderRadius: BorderRadius.circular(18),
                    child: Column(
                      children: [
                        Container(
                          width: 66,
                          height: 66,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: occupied
                                ? (mine ? pink : purple)
                                : Colors.white.withOpacity(.12),
                            border: Border.all(
                              color: mine ? gold : Colors.white38,
                              width: mine ? 3 : 1,
                            ),
                          ),
                          child: Icon(
                            occupied ? Icons.person : Icons.mic_none,
                            color: Colors.white,
                            size: 30,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          occupied ? (mine ? 'You' : 'Occupied') : 'Seat $seat',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(.22),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(22),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _roomAction(Icons.chat_bubble_outline, 'Chat'),
                  _roomAction(Icons.card_giftcard, 'Gift'),
                  _roomAction(
                    mySeat == null ? Icons.mic_off : Icons.mic,
                    mySeat == null ? 'Take Seat' : 'Leave Seat',
                    onTap: () {
                      if (mySeat == null) {
                        final firstFree = List.generate(count, (i) => i + 1)
                            .where((seat) =>
                                !widget.room.occupiedSeats.contains(seat))
                            .firstOrNull;
                        if (firstFree != null) _toggleSeat(firstFree);
                      } else {
                        _toggleSeat(mySeat!);
                      }
                    },
                  ),
                  _roomAction(Icons.share, 'Share'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _roomAction(IconData icon, String label, {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            backgroundColor: purple,
            foregroundColor: Colors.white,
            child: Icon(icon),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
