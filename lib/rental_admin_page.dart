
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RentalAdminPage extends StatefulWidget {
  const RentalAdminPage({super.key});

  @override
  State<RentalAdminPage> createState() => _RentalAdminPageState();
}

class _RentalAdminPageState extends State<RentalAdminPage> {
  final supabase = Supabase.instance.client;

  static const gold = Color(0xFFD6A84F);
  static const black = Color(0xFF171717);
  static const card = Color(0xFF242424);

  bool loading = true;
  List<Map<String, dynamic>> providers = [];
  List<Map<String, dynamic>> listings = [];
  List<Map<String, dynamic>> requests = [];
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    if (!mounted) return;

    setState(() {
      loading = true;
      errorMessage = null;
    });

    try {
      final results = await Future.wait([
        supabase
            .from('rental_providers')
            .select()
            .order('created_at', ascending: false),
        supabase
            .from('rental_listings')
            .select()
            .order('created_at', ascending: false),
        supabase
            .from('rental_requests')
            .select()
            .order('created_at', ascending: false),
      ]);

      if (!mounted) return;

      setState(() {
        providers = List<Map<String, dynamic>>.from(results[0]);
        listings = List<Map<String, dynamic>>.from(results[1]);
        requests = List<Map<String, dynamic>>.from(results[2]);
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
        errorMessage = e.toString();
      });
    }
  }

  Future<void> updateProviderStatus(
    String id,
    String status,
  ) async {
    try {
      await supabase
          .from('rental_providers')
          .update({
            'status': status,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('دۆخی خاوەن ئامێر گۆڕدرا: $status'),
        ),
      );

      await loadData();
    } catch (e) {
      showError(e);
    }
  }

  Future<void> updateListingStatus(
    String id,
    bool active,
  ) async {
    try {
      await supabase
          .from('rental_listings')
          .update({
            'is_active': active,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            active
                ? 'ئامێر چالاک کرا'
                : 'ئامێر ناچالاک کرا',
          ),
        ),
      );

      await loadData();
    } catch (e) {
      showError(e);
    }
  }

  Future<void> deleteListing(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: card,
        title: const Text(
          'سڕینەوەی ئامێر',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'دڵنیایت لە سڕینەوەی ئەم ئامێرە؟',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('نەخێر'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'بەڵێ، بیسڕەوە',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await supabase
          .from('rental_listings')
          .delete()
          .eq('id', id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ئامێر سڕایەوە')),
      );

      await loadData();
    } catch (e) {
      showError(e);
    }
  }

  void showError(Object error) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('هەڵە: $error'),
        backgroundColor: Colors.red,
      ),
    );
  }

  Widget emptyMessage(String message) {
    return Center(
      child: Text(
        message,
        style: const TextStyle(color: Colors.white70),
      ),
    );
  }

  Widget providerCard(Map<String, dynamic> item) {
    final status = item['status']?.toString() ?? 'pending';

    return Card(
      color: card,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item['full_name']?.toString() ?? 'بێ ناو',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'ژمارە: ${item['phone'] ?? '-'}',
              style: const TextStyle(color: Colors.white70),
            ),
            Text(
              'شوێن: ${item['location'] ?? '-'}',
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 8),
            Text(
              'دۆخ: $status',
              style: const TextStyle(
                color: gold,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ElevatedButton(
                  onPressed: () => updateProviderStatus(
                    item['id'].toString(),
                    'approved',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('پەسەندکردن'),
                ),
                ElevatedButton(
                  onPressed: () => updateProviderStatus(
                    item['id'].toString(),
                    'rejected',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('ڕەتکردنەوە'),
                ),
                OutlinedButton(
                  onPressed: () => updateProviderStatus(
                    item['id'].toString(),
                    'suspended',
                  ),
                  child: const Text(
                    'ڕاگرتن',
                    style: TextStyle(color: gold),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget listingCard(Map<String, dynamic> item) {
    final active = item['is_active'] == true;

    return Card(
      color: card,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item['equipment_name']?.toString() ?? 'بێ ناو',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              'جۆر: ${item['equipment_type'] ?? '-'}',
              style: const TextStyle(color: Colors.white70),
            ),
            Text(
              'شوێن: ${item['location'] ?? '-'}',
              style: const TextStyle(color: Colors.white70),
            ),
            Text(
              'نرخ: ${item['rental_price'] ?? '-'} / ${item['price_unit'] ?? '-'}',
              style: const TextStyle(color: gold),
            ),
            const SizedBox(height: 8),
            Text(
              active ? 'چالاکە' : 'چالاک نییە',
              style: TextStyle(
                color: active ? Colors.green : Colors.orange,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => updateListingStatus(
                      item['id'].toString(),
                      !active,
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: active
                          ? Colors.orange
                          : Colors.green,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(
                      active ? 'ناچالاککردن' : 'چالاککردن',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () => deleteListing(
                    item['id'].toString(),
                  ),
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget requestCard(Map<String, dynamic> item) {
    return Card(
      color: card,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item['customer_name']?.toString() ?? 'بێ ناو',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'مۆبایل: ${item['customer_phone'] ?? '-'}',
              style: const TextStyle(color: Colors.white70),
            ),
            Text(
              'شوێنی داواکراو: ${item['needed_location'] ?? '-'}',
              style: const TextStyle(color: Colors.white70),
            ),
            Text(
              'بەرواری کرێ: ${item['rental_date'] ?? '-'}',
              style: const TextStyle(color: Colors.white70),
            ),
            Text(
              'ماوە: ${item['duration_days'] ?? '-'} ڕۆژ',
              style: const TextStyle(color: Colors.white70),
            ),
            Text(
              'دۆخ: ${item['status'] ?? 'pending'}',
              style: const TextStyle(
                color: gold,
                fontWeight: FontWeight.bold,
              ),
            ),
            if ((item['customer_note'] ?? '').toString().isNotEmpty)
              Text(
                'تێبینی: ${item['customer_note']}',
                style: const TextStyle(color: Colors.white70),
              ),
          ],
        ),
      ),
    );
  }

  Widget buildList<T>(
    List<T> items,
    Widget Function(T) itemBuilder,
    String emptyText,
  ) {
    if (items.isEmpty) return emptyMessage(emptyText);

    return RefreshIndicator(
      onRefresh: loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: items.length,
        itemBuilder: (context, index) {
          return itemBuilder(items[index]);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: DefaultTabController(
        length: 3,
        child: Scaffold(
          backgroundColor: black,
          appBar: AppBar(
            backgroundColor: black,
            foregroundColor: Colors.white,
            title: const Text(
              'بەڕێوەبردنی کرێدانی ئامێر',
              style: TextStyle(color: gold),
            ),
            actions: [
              IconButton(
                onPressed: loadData,
                icon: const Icon(Icons.refresh, color: gold),
              ),
            ],
            bottom: const TabBar(
              labelColor: gold,
              unselectedLabelColor: Colors.white70,
              indicatorColor: gold,
              tabs: [
                Tab(text: 'خاوەن ئامێر'),
                Tab(text: 'ئامێرەکان'),
                Tab(text: 'داواکارییەکان'),
              ],
            ),
          ),
          body: loading
              ? const Center(
                  child: CircularProgressIndicator(color: gold),
                )
              : errorMessage != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.error_outline,
                              color: Colors.red,
                              size: 40,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              errorMessage!,
                              style: const TextStyle(color: Colors.white),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: loadData,
                              child: const Text('دووبارە هەوڵبدەوە'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : TabBarView(
                      children: [
                        buildList(
                          providers,
                          providerCard,
                          'هیچ خاوەن ئامێرێک نییە',
                        ),
                        buildList(
                          listings,
                          listingCard,
                          'هیچ ئامێرێک نییە',
                        ),
                        buildList(
                          requests,
                          requestCard,
                          'هیچ داواکارییەک نییە',
                        ),
                      ],
                    ),
        ),
      ),
    );
  }
}
