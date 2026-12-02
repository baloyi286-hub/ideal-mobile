import 'package:supabase_flutter/supabase_flutter.dart';
import 'store_backend.dart';
import 'admin_page.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> main() async {
 WidgetsFlutterBinding.ensureInitialized();
 if(StoreBackend.configured) {
  await Supabase.initialize(
   url:const String.fromEnvironment('SUPABASE_URL'),
   publishableKey:const String.fromEnvironment('SUPABASE_ANON_KEY'),
  );
 }
 runApp(const IdealMobileApp());
}

const whatsappNumber = '27XXXXXXXXX'; // Replace with actual business WhatsApp number.
const catalog = <String, List<String>>{
  'Premium': ['iPhone 17 Pro Max','iPhone 17 Pro','iPhone 16 Pro Max','iPhone 16 Pro','iPhone 15 Pro Max','iPhone 15 Pro'],
  'Popular': ['iPhone 17','iPhone 16 Plus','iPhone 16','iPhone 15 Plus','iPhone 15','iPhone 14 Plus','iPhone 14'],
  'Affordable': ['iPhone 13','iPhone 13 mini','iPhone 12','iPhone 12 mini','iPhone 11','iPhone SE','iPhone XR'],
};
const storageOptions = ['128GB','256GB','512GB','1TB'];
const conditions = ['Brand New','Pre-owned'];
const colors = ['Black','White','Silver','Grey','Blue','Natural Titanium','Other'];

class Phone {
  final String name, range;
  String storage = '128GB', color = 'Black', condition = 'Brand New';
  String? batteryHealth, imageUrl;
  int? price;
  bool? inStock;
  Phone(this.name, this.range);
}

class IdealMobileApp extends StatelessWidget {
  const IdealMobileApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'iDeal Mobile SA',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: Colors.grey, brightness: Brightness.light), scaffoldBackgroundColor: const Color(0xFFF5F5F5)),
    // Vercel serves index.html for every path; choose the page from the browser URL.
    home: Uri.base.path.replaceAll(RegExp(r'/+
  );
}

class StorePage extends StatefulWidget {
  const StorePage({super.key});
  @override
  State<StorePage> createState() => _StorePageState();
}
class _StorePageState extends State<StorePage> {
  late final List<Phone> phones = [
    for (final entry in catalog.entries)
      for (final name in entry.value) Phone(name, entry.key),
  ];
  String query = '', range = 'All', condition = 'All';
  bool stockOnly = false;
  bool loading = true;
  @override void initState(){super.initState();loadInventory();}
  Future<void> loadInventory() async {
    if(StoreBackend.configured){
      try {
        final rows=await StoreBackend.products();
        phones.clear();
        for(final row in rows){
          final p=Phone(row['model'] as String,row['range'] as String);
          p.storage=row['storage'] as String;
          p.color=row['colour'] as String;
          p.condition=row['condition'] as String;
          p.batteryHealth=row['battery_health']?.toString();
          p.price=(row['price'] as num?)?.round();
          p.inStock=row['in_stock'] as bool?;
          p.imageUrl=row['image_url'] as String?;
          phones.add(p);
        }
      }catch(e){debugPrint('Inventory load failed: $e');}
    }
    if(mounted)setState(()=>loading=false);
  }
  List<Phone> get visible => phones.where((p) =>
    (range == 'All' || p.range == range) &&
    (condition == 'All' || p.condition == condition) &&
    (!stockOnly || p.inStock == true) &&
    p.name.toLowerCase().contains(query.toLowerCase())).toList();

  Future<void> enquire(Phone p) async {
    if (whatsappNumber.contains('X')) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Business WhatsApp number must be configured before enquiries can be sent.')));
      return;
    }
    final message = Uri.encodeComponent('Hi iDeal Mobile SA, I would like to enquire about the ${p.name} (${p.storage}, ${p.color}, ${p.condition}). Is it available?');
    final url = Uri.parse('https://wa.me/$whatsappNumber?text=$message');
    if (!await launchUrl(url, mode: LaunchMode.externalApplication) && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Unable to open WhatsApp.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final columns = width >= 1200 ? 4 : width >= 760 ? 3 : width >= 490 ? 2 : 1;
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white, title: const Text('iDeal Mobile SA', style: TextStyle(fontWeight: FontWeight.w800)), actions: [
        if (width > 600) const Padding(padding: EdgeInsets.only(right: 20), child: Center(child: Text('Trusted iPhone Deals. Quality You Can Trust.'))),
        IconButton(tooltip: 'Admin dashboard', icon: const Icon(Icons.admin_panel_settings_outlined), onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AdminPage()))),
      ]),
      body: RefreshIndicator(onRefresh:loadInventory,child: CustomScrollView(slivers: [
        SliverToBoxAdapter(child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 64),
          color: const Color(0xFF161616),
          child: Column(children: [
            const Text('YOUR NEXT iPHONE STARTS HERE', textAlign: TextAlign.center, style: TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 1.5)),
            const SizedBox(height: 12),
            const Text('New & pre-owned iPhones in South Africa 🇿🇦', textAlign: TextAlign.center, style: TextStyle(fontSize: 18, color: Colors.white70)),
            const SizedBox(height: 20),
            const Text('Trusted iPhone Deals. Quality You Can Trust.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)),
          ]),
        )),
        SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(20, 26, 20, 12), child: Wrap(spacing: 12, runSpacing: 12, crossAxisAlignment: WrapCrossAlignment.center, children: [
          SizedBox(width: width > 600 ? 280 : width - 40, child: TextField(onChanged: (v) => setState(() => query = v), decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search iPhone models', border: OutlineInputBorder(), filled: true, fillColor: Colors.white))),
          DropdownButton<String>(value: range, items: ['All', ...catalog.keys].map((v) => DropdownMenuItem(value: v, child: Text(v == 'All' ? 'All ranges' : v))).toList(), onChanged: (v) => setState(() => range = v!)),
          DropdownButton<String>(value: condition, items: ['All', ...conditions].map((v) => DropdownMenuItem(value: v, child: Text(v == 'All' ? 'All conditions' : v))).toList(), onChanged: (v) => setState(() => condition = v!)),
          FilterChip(label: const Text('In stock only'), selected: stockOnly, onSelected: (v) => setState(() => stockOnly = v)),
        ]))),
        SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10), child: Text('${visible.length} iPhone models', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 19)))),
        SliverPadding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 40), sliver: SliverGrid.builder(
          itemCount: visible.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: columns, crossAxisSpacing: 16, mainAxisSpacing: 16, mainAxisExtent: 420),
          itemBuilder: (context, index) {
            final p = visible[index];
            return Card(clipBehavior: Clip.antiAlias, color: Colors.white, child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Expanded(child: Container(color: const Color(0xFFF0F0F0), child: p.imageUrl == null
                ? const Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.smartphone, size: 80, color: Colors.black54), SizedBox(height: 8), Text('Photo coming soon', style: TextStyle(color: Colors.black54))])
                : Image.network(p.imageUrl!, fit: BoxFit.contain, errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.broken_image_outlined, size: 60))))),
              const SizedBox(height: 12),
              Text(p.name, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800), maxLines: 1, overflow: TextOverflow.ellipsis),
              Text('${p.storage} • ${p.color} • ${p.condition}', style: const TextStyle(color: Colors.black54), maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(p.condition == 'Pre-owned' ? 'Battery health: ${p.batteryHealth ?? 'Not provided'}' : 'Brand new', style: const TextStyle(fontSize: 12)),
              const SizedBox(height: 8),
              Text(p.price == null ? 'Price on enquiry' : 'R ${p.price}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text(p.inStock == null ? 'Availability to confirm' : p.inStock! ? 'In Stock' : 'Sold Out', style: TextStyle(color: p.inStock == true ? Colors.green.shade700 : Colors.black54)),
              const SizedBox(height: 8),
              FilledButton.icon(onPressed: () => enquire(p), style: FilledButton.styleFrom(backgroundColor: Colors.black), icon: const Icon(Icons.chat_outlined), label: const Text('WhatsApp enquiry')),
            ])));
          },
        )),
        const SliverToBoxAdapter(child: ColoredBox(color: Colors.black, child: Padding(padding: EdgeInsets.all(30), child: Column(children: [
          Text('iDeal Mobile SA', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Text('Trusted iPhone Deals. Quality You Can Trust.', style: TextStyle(color: Colors.white70)),
          SizedBox(height: 8),
          Text('South Africa 🇿🇦 • New & pre-owned iPhones', style: TextStyle(color: Colors.white70)),
        ])))),
      ])),
    );
  }
}
), '') == '/admin'
        ? const AdminPage()
        : const StorePage(),
  );
}

class StorePage extends StatefulWidget {
  const StorePage({super.key});
  @override
  State<StorePage> createState() => _StorePageState();
}
class _StorePageState extends State<StorePage> {
  late final List<Phone> phones = [
    for (final entry in catalog.entries)
      for (final name in entry.value) Phone(name, entry.key),
  ];
  String query = '', range = 'All', condition = 'All';
  bool stockOnly = false;
  bool loading = true;
  @override void initState(){super.initState();loadInventory();}
  Future<void> loadInventory() async {
    if(StoreBackend.configured){
      try {
        final rows=await StoreBackend.products();
        phones.clear();
        for(final row in rows){
          final p=Phone(row['model'] as String,row['range'] as String);
          p.storage=row['storage'] as String;
          p.color=row['colour'] as String;
          p.condition=row['condition'] as String;
          p.batteryHealth=row['battery_health']?.toString();
          p.price=(row['price'] as num?)?.round();
          p.inStock=row['in_stock'] as bool?;
          p.imageUrl=row['image_url'] as String?;
          phones.add(p);
        }
      }catch(e){debugPrint('Inventory load failed: $e');}
    }
    if(mounted)setState(()=>loading=false);
  }
  List<Phone> get visible => phones.where((p) =>
    (range == 'All' || p.range == range) &&
    (condition == 'All' || p.condition == condition) &&
    (!stockOnly || p.inStock == true) &&
    p.name.toLowerCase().contains(query.toLowerCase())).toList();

  Future<void> enquire(Phone p) async {
    if (whatsappNumber.contains('X')) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Business WhatsApp number must be configured before enquiries can be sent.')));
      return;
    }
    final message = Uri.encodeComponent('Hi iDeal Mobile SA, I would like to enquire about the ${p.name} (${p.storage}, ${p.color}, ${p.condition}). Is it available?');
    final url = Uri.parse('https://wa.me/$whatsappNumber?text=$message');
    if (!await launchUrl(url, mode: LaunchMode.externalApplication) && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Unable to open WhatsApp.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final columns = width >= 1200 ? 4 : width >= 760 ? 3 : width >= 490 ? 2 : 1;
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white, title: const Text('iDeal Mobile SA', style: TextStyle(fontWeight: FontWeight.w800)), actions: [
        if (width > 600) const Padding(padding: EdgeInsets.only(right: 20), child: Center(child: Text('Trusted iPhone Deals. Quality You Can Trust.'))),
      ]),
      body: RefreshIndicator(onRefresh:loadInventory,child: CustomScrollView(slivers: [
        SliverToBoxAdapter(child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 64),
          color: const Color(0xFF161616),
          child: Column(children: [
            const Text('YOUR NEXT iPHONE STARTS HERE', textAlign: TextAlign.center, style: TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 1.5)),
            const SizedBox(height: 12),
            const Text('New & pre-owned iPhones in South Africa 🇿🇦', textAlign: TextAlign.center, style: TextStyle(fontSize: 18, color: Colors.white70)),
            const SizedBox(height: 20),
            const Text('Trusted iPhone Deals. Quality You Can Trust.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)),
          ]),
        )),
        SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(20, 26, 20, 12), child: Wrap(spacing: 12, runSpacing: 12, crossAxisAlignment: WrapCrossAlignment.center, children: [
          SizedBox(width: width > 600 ? 280 : width - 40, child: TextField(onChanged: (v) => setState(() => query = v), decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search iPhone models', border: OutlineInputBorder(), filled: true, fillColor: Colors.white))),
          DropdownButton<String>(value: range, items: ['All', ...catalog.keys].map((v) => DropdownMenuItem(value: v, child: Text(v == 'All' ? 'All ranges' : v))).toList(), onChanged: (v) => setState(() => range = v!)),
          DropdownButton<String>(value: condition, items: ['All', ...conditions].map((v) => DropdownMenuItem(value: v, child: Text(v == 'All' ? 'All conditions' : v))).toList(), onChanged: (v) => setState(() => condition = v!)),
          FilterChip(label: const Text('In stock only'), selected: stockOnly, onSelected: (v) => setState(() => stockOnly = v)),
        ]))),
        SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10), child: Text('${visible.length} iPhone models', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 19)))),
        SliverPadding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 40), sliver: SliverGrid.builder(
          itemCount: visible.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: columns, crossAxisSpacing: 16, mainAxisSpacing: 16, mainAxisExtent: 420),
          itemBuilder: (context, index) {
            final p = visible[index];
            return Card(clipBehavior: Clip.antiAlias, color: Colors.white, child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Expanded(child: Container(color: const Color(0xFFF0F0F0), child: p.imageUrl == null
                ? const Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.smartphone, size: 80, color: Colors.black54), SizedBox(height: 8), Text('Photo coming soon', style: TextStyle(color: Colors.black54))])
                : Image.network(p.imageUrl!, fit: BoxFit.contain, errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.broken_image_outlined, size: 60))))),
              const SizedBox(height: 12),
              Text(p.name, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800), maxLines: 1, overflow: TextOverflow.ellipsis),
              Text('${p.storage} • ${p.color} • ${p.condition}', style: const TextStyle(color: Colors.black54), maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(p.condition == 'Pre-owned' ? 'Battery health: ${p.batteryHealth ?? 'Not provided'}' : 'Brand new', style: const TextStyle(fontSize: 12)),
              const SizedBox(height: 8),
              Text(p.price == null ? 'Price on enquiry' : 'R ${p.price}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text(p.inStock == null ? 'Availability to confirm' : p.inStock! ? 'In Stock' : 'Sold Out', style: TextStyle(color: p.inStock == true ? Colors.green.shade700 : Colors.black54)),
              const SizedBox(height: 8),
              FilledButton.icon(onPressed: () => enquire(p), style: FilledButton.styleFrom(backgroundColor: Colors.black), icon: const Icon(Icons.chat_outlined), label: const Text('WhatsApp enquiry')),
            ])));
          },
        )),
        const SliverToBoxAdapter(child: ColoredBox(color: Colors.black, child: Padding(padding: EdgeInsets.all(30), child: Column(children: [
          Text('iDeal Mobile SA', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Text('Trusted iPhone Deals. Quality You Can Trust.', style: TextStyle(color: Colors.white70)),
          SizedBox(height: 8),
          Text('South Africa 🇿🇦 • New & pre-owned iPhones', style: TextStyle(color: Colors.white70)),
        ])))),
      ])),
    );
  }
}
