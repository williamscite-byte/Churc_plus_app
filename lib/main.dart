import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:livekit_client/livekit_client.dart';
import 'package:permission_handler/permission_handler.dart';

void main() { runApp(ChurchPlus()); }

class ChurchPlus extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Church+ - Life Restoration Church',
      theme: ThemeData(primarySwatch: Colors.deepPurple, scaffoldBackgroundColor: Color(0xFFF6F1FB)),
      home: MainNav(),
    );
  }
}

// ===== MAIN NAV =====
class MainNav extends StatefulWidget {
  @override
  _MainNavState createState() => _MainNavState();
}
class _MainNavState extends State<MainNav> {
  int idx = 0;
  @override
  Widget build(BuildContext context) {
    List<Widget> pages = [
      HomeScreen(),
      HomeScreen(),
      LiveScreen(churchName: 'Life Restoration Church'),
      ProfileScreen(),
      ProfileScreen(),
    ];
    return Scaffold(
      body: pages[idx],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: idx,
        selectedItemColor: Colors.deepPurple,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: (v) { setState(() { idx = v; }); },
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.explore), label: 'Explore'),
          BottomNavigationBarItem(icon: Icon(Icons.live_tv, color: Colors.red), label: 'Live'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite), label: 'Favorites'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

// ===== HOME =====
class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
  String selectedChip = 'All';
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white, elevation: 0,
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Churches Live', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 22)),
          Text('Live sermons, prayer, and worship from churches around the world', style: TextStyle(color: Colors.grey, fontSize: 11)),
        ]),
        actions: [IconButton(icon: Icon(Icons.notifications, color: Colors.black), onPressed: () {}), CircleAvatar(child: Icon(Icons.person))],
      ),
      body: SingleChildScrollView(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(padding: EdgeInsets.all(12), child: TextField(decoration: InputDecoration(hintText: 'Search churches, pastors, sermons...', prefixIcon: Icon(Icons.search), filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none)))),
          SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: ['All', 'Live Now', 'Prayer', 'Worship', 'Bible Study'].map((c) => Padding(padding: EdgeInsets.only(left: 8), child: ChoiceChip(label: Text(c), selected: selectedChip == c, selectedColor: Colors.deepPurple, labelStyle: TextStyle(color: selectedChip == c ? Colors.white : Colors.black), onSelected: (_) { setState(() { selectedChip = c; }); }))).toList())),
          Padding(padding: EdgeInsets.all(12), child: Text('Live Now • 1,000+ Churches Streaming', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
          _liveCard(context, 'Life Restoration Church', 'Pastor • Kawanda, Wakiso', 'LIVE NOW', 'Sunday Service - Healing & Hope', Colors.deepPurple, 'L'),
          _liveCard(context, 'City Light Church', 'Pastor Sarah • Austin, TX', '1.8k watching', 'Worship & Word', Colors.orange, 'C'),
          _liveCard(context, 'New Hope Chapel', 'Pastor David • Charlotte, NC', '950 watching', 'Evening Worship', Colors.teal, 'N'),
          Padding(padding: EdgeInsets.all(12), child: Text('Featured Live Streams', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
          _featuredCard(context, 'Life Restoration Church', 'LIVE • Kawanda', 'Healing & Hope'),
          _featuredCard(context, 'Riverside Fellowship', '1.1k watching • LIVE', 'Sunday Worship'),
          SizedBox(height: 20),
        ]),
      ),
    );
  }
  Widget _liveCard(BuildContext ctx, String name, String pastor, String viewers, String title, Color col, String letter) {
    return Card(margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), child: ListTile(
      leading: CircleAvatar(backgroundColor: col, child: Text(letter, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
      title: Text(name, style: TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text('$pastor\n$title • $viewers'),
      isThreeLine: true,
      trailing: Container(padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(10)), child: Text('LIVE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11))),
      onTap: () { Navigator.push(ctx, MaterialPageRoute(builder: (_) => ProfileScreen())); },
    ));
  }
  Widget _featuredCard(BuildContext ctx, String name, String meta, String title) {
    return Card(margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6), color: Colors.black87, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), child: ListTile(
      title: Text(name, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      subtitle: Text('$title • $meta', style: TextStyle(color: Colors.white70)),
      trailing: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: () { Navigator.push(ctx, MaterialPageRoute(builder: (_) => LiveScreen(churchName: name))); }, child: Text('Join Live')),
    ));
  }
}

// ===== PROFILE =====
class ProfileScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(child: Column(children: [
        Container(height: 180, color: Colors.deepPurple, child: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.church, color: Colors.white, size: 50), Text('Life Restoration Church', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)), Text('Kawanda, Wakiso • Uganda', style: TextStyle(color: Colors.white70))]))),
        Padding(padding: EdgeInsets.all(12), child: Row(children: [Text('12.4k Followers', style: TextStyle(fontWeight: FontWeight.bold)), Spacer(), ElevatedButton(onPressed: () {}, child: Text('Follow')), SizedBox(width: 8), ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: () { Navigator.push(context, MaterialPageRoute(builder: (_) => LiveScreen(churchName: 'Life Restoration Church'))); }, child: Text('Join Live • LIVE'))])),
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [Text('About'), Text('Lives', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.deepPurple)), Text('Schedule')]),
        Divider(),
        Padding(padding: EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Upcoming Lives', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ListTile(title: Text('Sunday • 10:00 AM — Sunday Service & Healing'), subtitle: Text('Join us for worship, prayer, and message'), trailing: Icon(Icons.notifications)),
          SizedBox(height: 10),
          Text('Past Prayer Sessions', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ListTile(title: Text('Prayer for Healing & Hope'), subtitle: Text('2 days ago • 1.2k views • 42:18')),
          ListTile(title: Text('Midweek Prayer Meeting'), subtitle: Text('5 days ago • 876 views • 35:04')),
        ])),
      ])),
    );
  }
}

// ===== LIVE SCREEN - FIXED VIDEO =====
class LiveScreen extends StatefulWidget {
  final String churchName;
  LiveScreen({required this.churchName});
  @override
  _LiveScreenState createState() => _LiveScreenState();
}
class _LiveScreenState extends State<LiveScreen> {
  bool isPastorMode = false;
  bool isMutedAll = false;
  bool showChat = false;
  bool isLive = false;
  int stageCount = 9;
  int totalOffering = 0;
  String selectedMethod = 'MTN MoMo';
  String status = 'Tap GO LIVE (Pastor) or JOIN LIVE (Member)';
  String tokenServer = 'https://church-plus-token.onrender.com/get-token';
  Room? liveRoom;
  List<Participant> remoteParticipants = [];

  List<Map<String, String>> queue = [
    {'name': 'Sarah Chen', 'topic': 'Prayer for healing for my father'},
    {'name': 'Marcus Johnson', 'topic': 'Guidance for new job interview'},
    {'name': 'Elena Rodriguez', 'topic': 'Peace for family during difficult time'},
  ];
  List<String> chat = ['Sarah M.: Praying for your sister...', 'James K. (MOD): Welcome everyone! We are praying together now...', 'Maria L.: Joining in prayer for healing...', 'David L.: Amen! Praying together...'];
  TextEditingController chatCtrl = TextEditingController();
  TextEditingController topicCtrl = TextEditingController();
  TextEditingController nameCtrl = TextEditingController(text: 'Pastor Michael');

  @override
  void dispose() {
    chatCtrl.dispose(); topicCtrl.dispose(); nameCtrl.dispose();
    liveRoom?.disconnect();
    super.dispose();
  }

  // FIX 1: Permissions + Unique name + Listen for remote participants
  Future<void> connectLive(String role) async {
    try {
      await [Permission.camera, Permission.microphone].request();
      setState(() { status = 'Connecting... Wait 30s, server waking up...'; });
      // FIX: unique name so 2 phones don't kick each other
      String uniqueName = '${nameCtrl.text.isEmpty ? "Guest" : nameCtrl.text}-${DateTime.now().millisecondsSinceEpoch % 10000}';
      final res = await http.post(Uri.parse(tokenServer),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'room': 'sunday-service', 'username': uniqueName, 'role': role}),
      );
      if (res.statusCode != 200) throw Exception('Server error ${res.statusCode}');
      final data = jsonDecode(res.body);
      liveRoom = Room();
      // FIX: Update UI when anyone joins/leaves or publishes
      liveRoom!.addListener(() {
        if (!mounted) return;
        setState(() { remoteParticipants = liveRoom?.remoteParticipants.values.toList() ?? []; });
      });
      await liveRoom!.connect(data['url'], data['token']);
      if (role == 'pastor') {
        await liveRoom!.localParticipant?.setMicrophoneEnabled(true);
        await liveRoom!.localParticipant?.setCameraEnabled(true);
      }
      setState(() {
        isLive = true;
        remoteParticipants = liveRoom?.remoteParticipants.values.toList() ?? [];
        status = role == 'pastor' ? '🔴 YOU ARE LIVE NOW!' : '✅ Joined Live! Watching Pastor';
      });
    } catch (e) {
      setState(() { status = 'Error: $e - Try again'; });
    }
  }

  Future<void> leaveLive() async {
    await liveRoom?.disconnect();
    setState(() { isLive = false; remoteParticipants = []; status = 'Left Live'; });
  }

  // FIX 2: Helper to get video track to show
  VideoTrack? _getVideoToShow() {
    if (liveRoom == null) return null;
    // If I am pastor, show MY camera
    if (isPastorMode || liveRoom!.localParticipant?.videoTrackPublications.isNotEmpty == true) {
      for (var pub in liveRoom!.localParticipant!.videoTrackPublications) {
        if (pub.track is VideoTrack) return pub.track as VideoTrack;
      }
    }
    // If I am member, show PASTOR's camera (first remote)
    for (var p in remoteParticipants) {
      for (var pub in p.videoTrackPublications) {
        if (pub.track is VideoTrack) return pub.track as VideoTrack;
      }
    }
    // Fallback: if pastor mode off but I published, show mine
    for (var pub in liveRoom!.localParticipant!.videoTrackPublications) {
      if (pub.track is VideoTrack) return pub.track as VideoTrack;
    }
    return null;
  }

  void showRequestSeat() {
    showModalBottomSheet(context: context, isScrollControlled: true, shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))), builder: (ctx) {
      return Padding(padding: EdgeInsets.all(16), child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('Request a Stage Seat', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        SizedBox(height: 10),
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [Chip(label: Text('Seat 132 of 150')), Chip(label: Text('Queue 4'))]),
        SizedBox(height: 10),
        TextField(controller: topicCtrl, decoration: InputDecoration(labelText: 'Prayer Topic', hintText: 'e.g. Prayer for my family', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
        SizedBox(height: 10),
        ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple, minimumSize: Size(double.infinity, 50)), onPressed: () { Navigator.pop(context); setState(() { status = 'Request sent! You are #4 in queue.'; }); }, child: Text('Request Seat')),
        SizedBox(height: 8),
        Text('Pastor and Moderators will review your request.', style: TextStyle(fontSize: 11, color: Colors.grey)),
      ]));
    });
  }

  void showOffering() {
    String temp = selectedMethod;
    showDialog(context: context, builder: (ctx) {
      return StatefulBuilder(builder: (ctx2, setD) {
        return AlertDialog(title: Text('Give Offering'), content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Choose Payment Method:', style: TextStyle(fontWeight: FontWeight.bold)),
          ...['MTN MoMo', 'Airtel Money', 'PayPal', 'Stripe / Card', 'WorldRemit', 'Bank Transfer'].map((m) => ListTile(title: Text(m), trailing: temp == m ? Icon(Icons.check_circle, color: Colors.green) : null, onTap: () { setD(() { temp = m; }); })).toList(),
          SizedBox(height: 10),
          Wrap(spacing: 8, children: [5000, 10000, 20000, 50000, 100000].map((amt) => ElevatedButton(onPressed: () { selectedMethod = temp; Navigator.pop(context); setState(() { totalOffering += amt; status = 'God bless you! Gave UGX $amt via $selectedMethod'; }); }, child: Text('${amt ~/ 1000}k'))).toList()),
        ])), actions: [TextButton(onPressed: () { Navigator.pop(ctx); }, child: Text('Cancel'))]);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final videoTrack = _getVideoToShow();
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: Colors.black, title: Text('${widget.churchName} • ${isLive ? "🔴 LIVE" : "LIVE"}', style: TextStyle(color: Colors.white)), actions: [
        Switch(value: isPastorMode, onChanged: (v) { setState(() { isPastorMode = v; }); }),
        IconButton(icon: Icon(Icons.share, color: Colors.white), onPressed: () {}),
      ]),
      body: Column(children: [
        // FIX 3: REAL VIDEO HERE - was just avatar before
        Container(
          height: 220, width: double.infinity, color: Colors.deepPurple.shade900,
          child: videoTrack != null
            ? VideoTrackRenderer(videoTrack)
            : Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                CircleAvatar(radius: 30, child: Icon(Icons.person, size: 30)),
                SizedBox(height: 6),
                Text(nameCtrl.text, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                Text(isLive ? '🔴 LIVE NOW - Audio only, waiting for video...' : 'Not live yet - Tap GO LIVE below', style: TextStyle(color: Colors.white70, fontSize: 12)),
                SizedBox(height: 6),
                Container(padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: isLive ? Colors.red : Colors.green, borderRadius: BorderRadius.circular(10)), child: Text(isLive ? 'LIVE • ${remoteParticipants.length + 1} watching' : 'OFFLINE • Ready', style: TextStyle(color: Colors.white, fontSize: 11))),
              ])),
        ),
        Padding(padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6), child: TextField(controller: nameCtrl, style: TextStyle(color: Colors.white), decoration: InputDecoration(hintText: 'Your Name', hintStyle: TextStyle(color: Colors.grey), filled: true, fillColor: Color(0xFF2A2A2A), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none)))),
        Padding(padding: EdgeInsets.symmetric(horizontal: 10), child: Row(children: [
          Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: () => connectLive('pastor'), child: Text('🔴 GO LIVE'))),
          SizedBox(width: 8),
          Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.green), onPressed: () => connectLive('member'), child: Text('▶️ JOIN LIVE'))),
          SizedBox(width: 8),
          Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.grey), onPressed: leaveLive, child: Text('Leave'))),
        ])),
        Container(color: Color(0xFF1A1A1A), padding: EdgeInsets.all(10), child: Row(children: [Text('STAGE — $stageCount/150', style: TextStyle(color: Color(0xFFE8D5B5), fontWeight: FontWeight.bold)), Spacer(), Text('Prayer Requests: 23', style: TextStyle(color: Colors.grey))])),
        Container(height: 110, color: Color(0xFF1A1A1A), child: GridView.count(crossAxisCount: 3, children: ['Sarah K. Seat 12', 'Daniel P. Seat 45', 'Grace L. Seat 23', 'Marcus T. Seat 67', 'Amina R. Seat 89', 'James W. Seat 34'].map((n) => Card(color: Color(0xFF2A2A2A), child: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [CircleAvatar(radius: 16, child: Icon(Icons.person, size: 16)), SizedBox(height: 4), Text(n, style: TextStyle(color: Colors.white, fontSize: 11), textAlign: TextAlign.center)])))).toList())),
        Expanded(child: showChat ? _chatView() : (isPastorMode ? _pastorPanel() : _viewerInfo())),
        Padding(padding: EdgeInsets.all(8), child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black), onPressed: showOffering, child: Text('Give')),
          ElevatedButton(onPressed: showRequestSeat, child: Text('Request Seat')),
          ElevatedButton(onPressed: () { setState(() { showChat = !showChat; }); }, child: Text(showChat ? 'Hide Chat' : 'Chat')),
          ElevatedButton(onPressed: () { setState(() { status = 'Hand Raised 🙋'; }); }, child: Text('Raise Hand')),
          ElevatedButton(onPressed: () { setState(() { status = 'You liked ❤️'; }); }, child: Text('Like')),
        ])),
        Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text(status, style: TextStyle(color: Colors.white), textAlign: TextAlign.center)),
        Text('Offering: UGX $totalOffering • MoMo • Airtel • PayPal • Stripe • WorldRemit • Bank', style: TextStyle(color: Colors.grey, fontSize: 10)),
        SizedBox(height: 10),
      ]),
    );
  }

  Widget _viewerInfo() {
    return Container(color: Colors.black, padding: EdgeInsets.all(12), child: Center(child: Text('You are watching as Viewer\nTap JOIN LIVE to join\nTap Request Seat to join Stage\nTap Chat to see prayers', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70))));
  }

  Widget _chatView() {
    return Container(color: Colors.black, padding: EdgeInsets.all(10), child: Column(children: [
      Container(padding: EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.deepPurple, borderRadius: BorderRadius.circular(12)), child: Text('📌 Pinned Prayer: Please pray for healing for my sister undergoing surgery today. We trust in God\'s strength 🙏', style: TextStyle(color: Colors.white, fontSize: 12))),
      SizedBox(height: 8),
      Expanded(child: ListView(children: chat.map((c) => Card(color: Color(0xFF2A2A2A), child: ListTile(title: Text(c, style: TextStyle(color: Colors.white, fontSize: 13))))).toList())),
      Row(children: [Expanded(child: TextField(controller: chatCtrl, style: TextStyle(color: Colors.white), decoration: InputDecoration(hintText: 'Type a prayer...', hintStyle: TextStyle(color: Colors.grey), filled: true, fillColor: Color(0xFF2A2A2A), border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none)))), IconButton(icon: Icon(Icons.favorite, color: Colors.red), onPressed: () {}), IconButton(icon: Icon(Icons.card_giftcard, color: Colors.amber), onPressed: () {}), IconButton(icon: Icon(Icons.send, color: Colors.deepPurple), onPressed: () { if (chatCtrl.text.isNotEmpty) { setState(() { chat.add('You: ${chatCtrl.text}'); chatCtrl.clear(); }); } })]),
    ]));
  }

  Widget _pastorPanel() {
    return Container(color: Color(0xFFF6F1FB), padding: EdgeInsets.all(10), child: SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Text('On Stage: $stageCount/150', style: TextStyle(fontWeight: FontWeight.bold)), Spacer(), Text('Viewers: ${remoteParticipants.length}', style: TextStyle(fontWeight: FontWeight.bold))]),
      SizedBox(height: 8),
      Wrap(spacing: 8, children: [ElevatedButton(onPressed: () {}, child: Text('Spotlight')), ElevatedButton(onPressed: () {}, child: Text('End Turn')), ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.orange), onPressed: () { setState(() { isMutedAll = !isMutedAll; }); }, child: Text(isMutedAll ? 'Unmute All' : 'Mute All Stage')), ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: () {}, child: Text('Remove from Stage'))]),
      SizedBox(height: 10),
      Text('Queue — ${queue.length} waiting', style: TextStyle(fontWeight: FontWeight.bold)),
      ...queue.map((q) => Card(child: ListTile(title: Text(q['name']!), subtitle: Text(q['topic']!), trailing: Row(mainAxisSize: MainAxisSize.min, children: [TextButton(onPressed: () { setState(() { queue.remove(q); stageCount++; status = 'Accepted ${q['name']} to Stage'; }); }, child: Text('Accept', style: TextStyle(color: Colors.green))), TextButton(onPressed: () { setState(() { queue.remove(q); }); }, child: Text('Reject', style: TextStyle(color: Colors.red)))])))).toList(),
      SizedBox(height: 8),
      Row(children: [Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple), onPressed: () {}, child: Text('Mute All Stage'))), SizedBox(width: 8), Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black), onPressed: () {}, child: Text('Next Speaker')))]),
      Text('Open Full Queue (${queue.length})', textAlign: TextAlign.center, style: TextStyle(color: Colors.deepPurple)),
    ])));
  }
}
