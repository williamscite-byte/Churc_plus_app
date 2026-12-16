import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

void main() => runApp(const ChurchPlusApp());

class ChurchPlusApp extends StatelessWidget {
  const ChurchPlusApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFFE53935),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFE53935)),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const SplashScreen(),
    );
  }
}

// ---------- COLORS ----------
const churchRed = Color(0xFFE53935);
const churchOrange = Color(0xFFFF6D00);

// ---------- MODELS ----------
class Church {
  final String name, pastor, location, service, viewers, initial;
  final Color color;
  bool isFollowing;
  Church({
    required this.name,
    required this.pastor,
    required this.location,
    required this.service,
    required this.viewers,
    required this.initial,
    required this.color,
    this.isFollowing = false,
  });
}

List<Church> churches = [
  Church(name: "Life Restoration Church", pastor: "Pastor • Kawanda, Wakiso", location: "Kawanda, Wakiso", service: "Sunday Service - Healing & Hope • LIVE NOW", viewers: "2.3k", initial: "L", color: Colors.deepPurple),
  Church(name: "City Light Church", pastor: "Pastor Sarah • Austin, TX", location: "Austin, TX", service: "Worship & Word • 1.8k watching", viewers: "1.8k", initial: "C", color: Colors.orange),
  Church(name: "New Hope Chapel", pastor: "Pastor David • Charlotte, NC", location: "Charlotte, NC", service: "Evening Worship • 950 watching", viewers: "950", initial: "N", color: Colors.green),
  Church(name: "Riverside Fellowship", pastor: "Pastor John • Kampala", location: "Kampala", service: "Sunday Worship • 1.1k watching • LIVE", viewers: "1.1k", initial: "R", color: Colors.blue),
  Church(name: "Grace Community Church", pastor: "Pastor Mary • Entebbe", location: "Entebbe", service: "Morning Glory • 860 watching", viewers: "860", initial: "G", color: Colors.pink),
];

List<Map<String, String>> eventsList = [
  {"title": "Healing & Hope Conference", "church": "Life Restoration Church • Sat 10AM • Kawanda"},
  {"title": "Worship Night 2026", "church": "City Light Church • Fri 6PM • Austin"},
  {"title": "Youth Crusade - Kampala", "church": "Riverside Fellowship • Sun 4PM • Kampala"},
];

// ---------- SPLASH - LOGO #5 + INSTAGRAM DOTS ----------
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _c;
  @override void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat();
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const SignUpScreen()));
    });
  }
  @override void dispose() { _c.dispose(); super.dispose(); }

  Widget dot(int index) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) {
        double t = (_c.value * 3 - index).clamp(0.0, 1.0);
        double bounce = t < 0.5 ? t * 2 : 2 - t * 2;
        return Transform.translate(
          offset: Offset(0, -bounce * 10),
          child: Container(width: 12, height: 12, decoration: BoxDecoration(color: Colors.white.withOpacity(0.4 + bounce * 0.6), shape: BoxShape.circle)),
        );
      },
    );
  }

  @override Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(gradient: LinearGradient(colors: [churchRed, churchOrange], begin: Alignment.topLeft, end: Alignment.bottomRight)),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(width: 120, height: 120, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.25), blurRadius: 20, offset: const Offset(0, 10))]), child: const Icon(Icons.add, size: 85, color: churchRed, weight: 900)),
          const SizedBox(height: 18),
          const Text("Church+", style: TextStyle(color: Colors.white, fontSize: 38, fontWeight: FontWeight.bold)),
          const Text("1,000+ Churches Live", style: TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 50),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [dot(0), const SizedBox(width: 8), dot(1), const SizedBox(width: 8), dot(2)]),
          const SizedBox(height: 60),
          const Text("from Church+", style: TextStyle(color: Colors.white70, fontSize: 12)),
        ]),
      ),
    );
  }
}

// ---------- 1. SIGN UP - WITH REAL PHOTO UPLOAD ----------
class SignUpScreen extends StatefulWidget { const SignUpScreen({super.key}); @override State<SignUpScreen> createState() => _SignUpScreenState(); }
class _SignUpScreenState extends State<SignUpScreen> {
  final nameCtrl = TextEditingController();
  final locCtrl = TextEditingController();
  String role = "User";
  File? _profileImage;

  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
      if (picked != null) {
        setState(() => _profileImage = File(picked.path));
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Photo uploaded ✅")));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Failed to pick photo: $e")));
    }
  }

  Future<void> _takePhoto() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: ImageSource.camera, imageQuality: 80);
      if (picked != null) setState(() => _profileImage = File(picked.path));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Camera failed: $e")));
    }
  }

  void _showPhotoOptions() {
    showModalBottomSheet(context: context, builder: (_) => SafeArea(child: Wrap(children: [
      ListTile(leading: const Icon(Icons.photo_library), title: const Text("Choose from Gallery"), onTap: () { Navigator.pop(context); _pickImage(); }),
      ListTile(leading: const Icon(Icons.camera_alt), title: const Text("Take Photo"), onTap: () { Navigator.pop(context); _takePhoto(); }),
      if (_profileImage != null) ListTile(leading: const Icon(Icons.delete, color: Colors.red), title: const Text("Remove Photo"), onTap: () { Navigator.pop(context); setState(() => _profileImage = null); }),
    ])));
  }

  @override Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SizedBox(height: 50),
          Row(children: [
            Container(width: 50, height: 50, decoration: BoxDecoration(gradient: const LinearGradient(colors: [churchRed, churchOrange]), borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.add, color: Colors.white, size: 32)),
            const SizedBox(width: 12),
            const Text("Church+", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
          ]),
          const SizedBox(height: 8),
          const Text("Live sermons, prayer, and worship from churches around the world", style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 30),
          // PHOTO - FIXED
          Center(child: Stack(children: [
            CircleAvatar(
              radius: 55,
              backgroundColor: churchRed,
              backgroundImage: _profileImage != null ? FileImage(_profileImage!) : null,
              child: _profileImage == null ? const Icon(Icons.person, size: 60, color: Colors.white) : null,
            ),
            Positioned(bottom: 0, right: 0, child: CircleAvatar(backgroundColor: Colors.white, child: IconButton(icon: const Icon(Icons.camera_alt, size: 20, color: churchRed), onPressed: _showPhotoOptions))),
          ])),
          const SizedBox(height: 10),
          Center(child: Text(_profileImage == null ? "Tap camera to add Photo" : "Photo added ✅ Tap camera to change", style: const TextStyle(color: Colors.grey))),
          const SizedBox(height: 20),
          TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: "Full Name / Church Name", border: OutlineInputBorder(), prefixIcon: Icon(Icons.person))),
          const SizedBox(height: 15),
          TextField(controller: locCtrl, decoration: const InputDecoration(labelText: "Location (e.g. Kawanda, Wakiso)", border: OutlineInputBorder(), prefixIcon: Icon(Icons.location_on))),
          const SizedBox(height: 20),
          const Text("I am signing up as:", style: TextStyle(fontWeight: FontWeight.bold)),
          Row(children: [
            Expanded(child: RadioListTile(value: "User", groupValue: role, activeColor: churchRed, title: const Text("User"), onChanged: (v) => setState(() => role = v!))),
            Expanded(child: RadioListTile(value: "Church", groupValue: role, activeColor: churchRed, title: const Text("Church"), onChanged: (v) => setState(() => role = v!))),
          ]),
          const SizedBox(height: 20),
          SizedBox(width: double.infinity, height: 55, child: ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: churchRed, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            onPressed: () {
              if (nameCtrl.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please enter your name")));
                return;
              }
              if (role == "Church") {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const PricePlansScreen()));
              } else {
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainNav()));
              }
            },
            child: const Text("Continue", style: TextStyle(fontSize: 18, color: Colors.white)),
          )),
          const SizedBox(height: 15),
          Center(child: TextButton(onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainNav())), child: const Text("Skip for now - Explore as Guest"))),
        ])),
    );
  }
}

// ---------- 2. PRICE PLANS ----------
class PricePlansScreen extends StatelessWidget {
  const PricePlansScreen({super.key});
  Widget plan(BuildContext context, String title, String price, String features, bool isPopular) {
    return Card(color: isPopular ? churchRed : Colors.white, elevation: 4, child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Text(title, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: isPopular ? Colors.white : Colors.black)), if (isPopular) Container(margin: const EdgeInsets.only(left: 8), padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: Colors.amber, borderRadius: BorderRadius.circular(10)), child: const Text("POPULAR", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)))]),
      const SizedBox(height: 8), Text(price, style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: isPopular ? Colors.white : churchRed)),
      const SizedBox(height: 8), Text(features, style: TextStyle(color: isPopular ? Colors.white70 : Colors.grey, height: 1.5)),
      const SizedBox(height: 15),
      SizedBox(width: double.infinity, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: isPopular ? Colors.white : churchRed), onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const CreateChurchScreen())), child: Text("Choose $title", style: TextStyle(color: isPopular ? churchRed : Colors.white)))),
    ])));
  }
  @override Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: const Text("Choose Your Plan"), backgroundColor: churchRed, foregroundColor: Colors.white), body: ListView(padding: const EdgeInsets.all(16), children: [
      const Text("Start streaming to 1,000+ users", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      plan(context, "Free", "\$0 / month", "• 1 Live / week\n• 100 viewers\n• Basic Chat", false),
      plan(context, "Pro", "\$19 / month", "• Unlimited Lives\n• 1,000 viewers\n• Recording + Events", true),
      plan(context, "Premium", "\$49 / month", "• Unlimited Lives\n• 10,000 viewers\n• Conferences + Events + Priority Support", false),
    ]));
  }
}

// ---------- 2b. CREATE CHURCH ----------
class CreateChurchScreen extends StatefulWidget { const CreateChurchScreen({super.key}); @override State<CreateChurchScreen> createState() => _CreateChurchScreenState(); }
class _CreateChurchScreenState extends State<CreateChurchScreen> {
  File? _churchImage;
  Future<void> _pickChurchImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked != null) setState(() => _churchImage = File(picked.path));
  }
  @override Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: const Text("Create Your Church"), backgroundColor: churchRed, foregroundColor: Colors.white), body: SingleChildScrollView(padding: const EdgeInsets.all(20), child: Column(children: [
      Stack(children: [
        CircleAvatar(radius: 50, backgroundColor: churchRed, backgroundImage: _churchImage != null ? FileImage(_churchImage!) : null, child: _churchImage == null ? const Icon(Icons.church, size: 50, color: Colors.white) : null),
        Positioned(bottom: 0, right: 0, child: CircleAvatar(backgroundColor: Colors.white, child: IconButton(icon: const Icon(Icons.camera_alt, size: 18, color: churchRed), onPressed: _pickChurchImage))),
      ]),
      const SizedBox(height: 10), const Text("Tap camera to add Church Logo / Photo", style: TextStyle(color: Colors.grey)),
      const SizedBox(height: 20),
      const TextField(decoration: InputDecoration(labelText: "Church Name", border: OutlineInputBorder())),
      const SizedBox(height: 15),
      const TextField(decoration: InputDecoration(labelText: "Pastor Name", border: OutlineInputBorder())),
      const SizedBox(height: 15),
      const TextField(decoration: InputDecoration(labelText: "Denomination", border: OutlineInputBorder())),
      const SizedBox(height: 25),
      SizedBox(width: double.infinity, height: 55, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: churchRed), onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainNav(isChurch: true))), child: const Text("Create Church & Go Live", style: TextStyle(color: Colors.white, fontSize: 16)))),
    ])));
  }
}

// ---------- 3. MAIN NAV ----------
class MainNav extends StatefulWidget { final bool isChurch; const MainNav({super.key, this.isChurch = false}); @override State<MainNav> createState() => _MainNavState(); }
class _MainNavState extends State<MainNav> {
  int idx = 0;
  @override Widget build(BuildContext context) {
    final pages = [const HomeFeedScreen(), const ExploreScreen(), const LiveScreen(), const FavoritesScreen(), const ProfileScreen()];
    return Scaffold(body: pages[idx], bottomNavigationBar: BottomNavigationBar(currentIndex: idx, type: BottomNavigationBarType.fixed, selectedItemColor: churchRed, onTap: (i) => setState(() => idx = i), items: const [
      BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
      BottomNavigationBarItem(icon: Icon(Icons.explore), label: "Explore"),
      BottomNavigationBarItem(icon: Icon(Icons.live_tv), label: "Live"),
      BottomNavigationBarItem(icon: Icon(Icons.favorite), label: "Favorites"),
      BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
    ]));
  }
}

// ---------- HOME FEED ----------
class HomeFeedScreen extends StatefulWidget { const HomeFeedScreen({super.key}); @override State<HomeFeedScreen> createState() => _HomeFeedScreenState(); }
class _HomeFeedScreenState extends State<HomeFeedScreen> {
  String filter = "All";
  @override Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text("Churches Live", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)), Text("Live sermons, prayer, and worship from churches around the world", style: TextStyle(fontSize: 11, color: Colors.grey))]), backgroundColor: Colors.white, elevation: 0, actions: const [Icon(Icons.notifications, color: Colors.black), SizedBox(width: 10), CircleAvatar(backgroundColor: churchRed, child: Icon(Icons.person, color: Colors.white)), SizedBox(width: 10)]),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        TextField(decoration: InputDecoration(hintText: "Search churches, pastors, sermons...", prefixIcon: const Icon(Icons.search), filled: true, fillColor: Colors.grey[100], border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none))),
        const SizedBox(height: 15),
        SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: ["All", "Live Now", "Prayer", "Worship", "Bible Study"].map((f) => Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(label: Text(f), selected: filter == f, selectedColor: churchRed, labelStyle: TextStyle(color: filter == f ? Colors.white : Colors.black), onSelected: (_) => setState(() => filter = f)))).toList())),
        const SizedBox(height: 15),
        const Text("Live Now • 1,000+ Churches Streaming", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 10),
        ...churches.map((ch) => Card(margin: const EdgeInsets.only(bottom: 12), child: ListTile(
          leading: CircleAvatar(backgroundColor: ch.color, child: Text(ch.initial, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
          title: Row(children: [Expanded(child: Text(ch.name, style: const TextStyle(fontWeight: FontWeight.bold))), Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(8)), child: const Text("LIVE", style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)))]),
          subtitle: Text("${ch.pastor}\n${ch.service}", style: const TextStyle(fontSize: 12)),
          trailing: IconButton(icon: Icon(ch.isFollowing ? Icons.favorite : Icons.favorite_border, color: Colors.red), onPressed: () => setState(() => ch.isFollowing = !ch.isFollowing)),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChurchLiveScreen(church: ch))),
        ))),
        const SizedBox(height: 10),
        const Text("Featured Live Streams", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 10),
        ...churches.take(2).map((ch) => Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(16), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Colors.black87, Colors.black]), borderRadius: BorderRadius.circular(15)), child: Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(ch.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)), Text("${ch.service.split('•')[0]} • ${ch.location}", style: const TextStyle(color: Colors.grey))])), ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: churchRed), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChurchLiveScreen(church: ch))), child: const Text("Join Live", style: TextStyle(color: Colors.white)))]))),
        const SizedBox(height: 10),
        const Text("Conferences & Events", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 8),
        ...eventsList.map((e) => Card(child: ListTile(leading: const Icon(Icons.event, color: churchRed), title: Text(e["title"]!), subtitle: Text(e["church"]!), trailing: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: churchRed), onPressed: () { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("RSVP'd to ${e["title"]} - You will get a notification!"))); }, child: const Text("RSVP", style: TextStyle(color: Colors.white)))))),
      ]));
  }
}

// ---------- LIVE SCREEN PER CHURCH ----------
class ChurchLiveScreen extends StatefulWidget {
  final Church church; const ChurchLiveScreen({super.key, required this.church});
  @override State<ChurchLiveScreen> createState() => _ChurchLiveScreenState();
}
class _ChurchLiveScreenState extends State<ChurchLiveScreen> {
  final chatCtrl = TextEditingController();
  List<String> chats = ["Welcome to the Live! 🙏", "Amen! Powerful sermon", "God bless you Pastor"];
  @override Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.church.name), backgroundColor: Colors.black, foregroundColor: Colors.white),
      body: Column(children: [
        Container(height: 260, width: double.infinity, color: Colors.black, child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [const Icon(Icons.live_tv, color: Colors.red, size: 50), const SizedBox(height: 8), Text(widget.church.service, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white)), Text("${widget.church.viewers} watching • ${widget.church.location}", style: const TextStyle(color: Colors.grey))])),
        Padding(padding: const EdgeInsets.all(12), child: Row(children: [
          Expanded(child: ElevatedButton.icon(icon: const Icon(Icons.favorite), label: Text(widget.church.isFollowing ? "Following" : "Follow"), onPressed: () => setState(() => widget.church.isFollowing = !widget.church.isFollowing), style: ElevatedButton.styleFrom(backgroundColor: churchRed, foregroundColor: Colors.white))),
          const SizedBox(width: 10),
          Expanded(child: ElevatedButton.icon(icon: const Icon(Icons.notifications), label: const Text("Notify Me"), onPressed: () { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Notifications ON - You will be notified when this church goes LIVE"))); }, style: ElevatedButton.styleFrom(backgroundColor: Colors.black, foregroundColor: Colors.white))),
        ])),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Row(children: [Expanded(child: ElevatedButton(onPressed: () {}, style: ElevatedButton.styleFrom(backgroundColor: churchRed, foregroundColor: Colors.white), child: const Text("Tithe"))), const SizedBox(width: 8), Expanded(child: ElevatedButton(onPressed: () {}, style: ElevatedButton.styleFrom(backgroundColor: churchOrange, foregroundColor: Colors.white), child: const Text("Offering"))), const SizedBox(width: 8), Expanded(child: ElevatedButton(onPressed: () {}, style: ElevatedButton.styleFrom(backgroundColor: Colors.black, foregroundColor: Colors.white), child: const Text("Seed")))])),
        Expanded(child: ListView(children: chats.map((c) => ListTile(leading: const CircleAvatar(backgroundColor: churchRed, child: Icon(Icons.person, color: Colors.white, size: 18)), title: Text(c))).toList())),
        Padding(padding: const EdgeInsets.all(8), child: Row(children: [Expanded(child: TextField(controller: chatCtrl, decoration: InputDecoration(hintText: "Say Amen...", border: OutlineInputBorder(borderRadius: BorderRadius.circular(25))))), IconButton(icon: const Icon(Icons.send, color: churchRed), onPressed: () { if (chatCtrl.text.isNotEmpty) { setState(() { chats.add(chatCtrl.text); chatCtrl.clear(); }); } })])),
      ]),
    );
  }
}

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text("Explore Churches")), body: ListView(children: churches.map((c) => ListTile(leading: CircleAvatar(backgroundColor: c.color, child: Text(c.initial, style: const TextStyle(color: Colors.white))), title: Text(c.name), subtitle: Text("${c.location} • ${c.viewers} watching"), trailing: const Icon(Icons.arrow_forward_ios, size: 16), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChurchLiveScreen(church: c))))).toList()));
}
class LiveScreen extends StatelessWidget {
  const LiveScreen({super.key});
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text("All Live")), body: ListView(children: churches.map((c) => Card(margin: const EdgeInsets.all(10), child: ListTile(title: Text(c.name), subtitle: Text(c.service), trailing: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: churchRed), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChurchLiveScreen(church: c))), child: const Text("Join", style: TextStyle(color: Colors.white)))))).toList()));
}
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});
  @override Widget build(BuildContext context) {
    final favs = churches.where((c) => c.isFollowing).toList();
    return Scaffold(appBar: AppBar(title: const Text("My Favorites")), body: favs.isEmpty ? const Center(child: Text("No favorites yet.\nTap heart ❤️ to follow a church.", textAlign: TextAlign.center)) : ListView(children: favs.map((c) => ListTile(leading: CircleAvatar(backgroundColor: c.color, child: Text(c.initial, style: const TextStyle(color: Colors.white))), title: Text(c.name), subtitle: Text(c.location))).toList()));
  }
}
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text("Profile")), body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [const CircleAvatar(radius: 50, backgroundColor: churchRed, child: Icon(Icons.person, size: 50, color: Colors.white)), const SizedBox(height: 10), const Text("My Profile", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)), const Text("Following: Churches you follow get notifications"), const SizedBox(height: 20), ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: churchRed), onPressed: () {}, child: const Text("Edit Profile", style: TextStyle(color: Colors.white)))])));
}
