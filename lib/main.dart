import 'package:flutter/material.dart';

void main() {
  runApp(const AdolLiveApp());
}

const purple = Color(0xFF7200C8);
const darkPurple = Color(0xFF19002E);
const pink = Color(0xFFFF3FA4);
const gold = Color(0xFFFFD36A);

class AdolLiveApp extends StatelessWidget {
  const AdolLiveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ADOL LIVE',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF8F3FF),
        colorScheme: ColorScheme.fromSeed(seedColor: purple),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedTab = 0;
  String category = 'Following';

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
                  _sectionTitle('Live Rooms', 'See All'),
                  const SizedBox(height: 12),
                  _roomCard(
                    'Music Party',
                    'Live Music & Friends',
                    '🎵',
                    '2.5K',
                  ),
                  _roomCard(
                    'Friends Hangout',
                    'Meet New Friends',
                    '💜',
                    '1.8K',
                  ),
                  _roomCard(
                    'Game Zone',
                    'Play and Enjoy',
                    '🎮',
                    '980',
                  ),
                  _roomCard(
                    'Love Chat',
                    'Talk Together',
                    '❤️',
                    '750',
                  ),
                ],
              ),
            ),
          ],
        ),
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
      height: 155,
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
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: pink,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Explore Rooms',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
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

  Widget _sectionTitle(String title, String action) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w900,
            color: darkPurple,
          ),
        ),
        const Spacer(),
        Text(
          action,
          style: const TextStyle(
            color: purple,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _roomCard(
    String title,
    String subtitle,
    String emoji,
    String viewers,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            height: 58,
            width: 58,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(
                colors: [purple, pink],
              ),
            ),
            child: Text(emoji, style: const TextStyle(fontSize: 29)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.people, color: purple, size: 17),
          const SizedBox(width: 4),
          Text(viewers, style: const TextStyle(fontSize: 12)),
          const SizedBox(width: 8),
          const Icon(Icons.circle, color: Colors.red, size: 9),
        ],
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
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 12,
          ),
        ],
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
