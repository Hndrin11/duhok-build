
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'rental_admin_page.dart';

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  final supabase = Supabase.instance.client;

  bool loading = true;
  String? errorMessage;

  List<Map<String, dynamic>> companies = [];
  List<Map<String, dynamic>> advertisements = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    if (mounted) {
      setState(() {
        loading = true;
        errorMessage = null;
      });
    }

    try {
      final companyResult =
          await supabase.rpc('admin_list_companies');

      final adResult = await supabase
          .from('advertisements')
          .select('*, companies(name)')
          .order('created_at', ascending: false);

      companies =
          List<Map<String, dynamic>>.from(companyResult);

      advertisements =
          List<Map<String, dynamic>>.from(adResult);
    } catch (e) {
      errorMessage = e.toString();
    }

    if (mounted) {
      setState(() => loading = false);
    }
  }

  Future<void> loadCompanies() async {
    await loadData();
  }

  Future<void> changeStatus(
    String companyId,
    bool activate,
  ) async {
    try {
      await supabase.rpc(
        'admin_set_company_active',
        params: {
          'p_company_id': companyId,
          'p_active': activate,
        },
      );

      await loadData();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            activate
                ? 'Company activated successfully'
                : 'Company deactivated successfully',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<void> reviewAdvertisement(
    String advertisementId,
    bool approve,
  ) async {
    try {
      final user = supabase.auth.currentUser;

      if (user == null) {
        throw Exception('Admin login required');
      }

      final now = DateTime.now().toUtc().toIso8601String();

      await supabase
          .from('advertisements')
          .update({
            'status': approve ? 'approved' : 'rejected',
            'reviewed_at': now,
            'reviewed_by': user.id,
            'published_at': approve ? now : null,
          })
          .eq('id', advertisementId);

      await loadData();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            approve
                ? 'Advertisement approved successfully'
                : 'Advertisement rejected successfully',
          ),
          backgroundColor:
              approve ? Colors.green : Colors.red,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<void> changeAdvertisementActive(
    String advertisementId,
    bool activate,
  ) async {
    try {
      await supabase.rpc(
        'admin_set_advertisement_active',
        params: {
          'p_advertisement_id': advertisementId,
          'p_active': activate,
        },
      );

      await loadData();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            activate
                ? 'Advertisement activated successfully'
                : 'Advertisement deactivated successfully',
          ),
          backgroundColor:
              activate ? Colors.green : Colors.orange,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  // Open Rental Administration
  void openRentalAdmin() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const RentalAdminPage(),
      ),
    );
  }

  Widget companyCard(Map<String, dynamic> company) {
    final active = company['is_active'] == true;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              company['name'] ?? 'Unknown company',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text('Phone: ${company['phone'] ?? '-'}'),
            Text('Area: ${company['area'] ?? '-'}'),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  active ? Icons.check_circle : Icons.pending,
                  color: active ? Colors.green : Colors.orange,
                ),
                const SizedBox(width: 8),
                Text(
                  active ? 'Active' : 'Pending',
                  style: TextStyle(
                    color: active ? Colors.green : Colors.orange,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        active ? Colors.red : Colors.green,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => changeStatus(
                    company['id'].toString(),
                    !active,
                  ),
                  child: Text(
                    active ? 'Deactivate' : 'Activate',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget advertisementCard(
    Map<String, dynamic> advertisement,
  ) {
    final status =
        (advertisement['status'] ?? 'pending').toString();

    final isActive = advertisement['is_active'] == true;

    final companyData = advertisement['companies'];

    final companyName = companyData is Map
        ? (companyData['name'] ?? 'Unknown company').toString()
        : 'Unknown company';

    final title =
        (advertisement['title'] ?? '').toString();

    final message =
        (advertisement['message'] ?? '').toString();

    final imageUrl =
        (advertisement['image_url'] ?? '').toString();

    final isPending = status == 'pending';
    final isApproved = status == 'approved';

    Color statusColor;

    if (status == 'approved') {
      statusColor = Colors.green;
    } else if (status == 'rejected') {
      statusColor = Colors.red;
    } else {
      statusColor = Colors.orange;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (imageUrl.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  imageUrl,
                  width: double.infinity,
                  height: 180,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 120,
                      color: Colors.grey.shade200,
                      child: const Center(
                        child: Icon(
                          Icons.broken_image,
                          size: 40,
                        ),
                      ),
                    );
                  },
                ),
              ),

            const SizedBox(height: 12),

            Text(
              title,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              'Company: $companyName',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 8),

            Text(message),

            const SizedBox(height: 12),

            Row(
              children: [
                const Text(
                  'Review status: ',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  status.toUpperCase(),
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            if (isPending) ...[
              const SizedBox(height: 14),

              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => reviewAdvertisement(
                        advertisement['id'].toString(),
                        true,
                      ),
                      icon: const Icon(Icons.check),
                      label: const Text('Approve'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => reviewAdvertisement(
                        advertisement['id'].toString(),
                        false,
                      ),
                      icon: const Icon(Icons.close),
                      label: const Text('Reject'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ],

            if (isApproved) ...[
              const Divider(height: 25),

              Row(
                children: [
                  Icon(
                    isActive
                        ? Icons.visibility
                        : Icons.visibility_off,
                    color: isActive ? Colors.green : Colors.orange,
                  ),

                  const SizedBox(width: 8),

                  Expanded(
                    child: Text(
                      isActive
                          ? 'Advertisement is ACTIVE'
                          : 'Advertisement is INACTIVE',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color:
                            isActive ? Colors.green : Colors.orange,
                      ),
                    ),
                  ),

                  Switch(
                    value: isActive,
                    activeColor: Colors.green,
                    onChanged: (value) {
                      changeAdvertisementActive(
                        advertisement['id'].toString(),
                        value,
                      );
                    },
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pendingCompanies = companies
        .where((company) => company['is_active'] != true)
        .length;

    final pendingAdvertisements = advertisements
        .where((ad) => ad['status'] == 'pending')
        .length;

    final activeAdvertisements = advertisements
        .where((ad) =>
            ad['status'] == 'approved' &&
            ad['is_active'] == true)
        .length;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),

      appBar: AppBar(
        title: const Text(
          'Duhok Build Admin',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF183653),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Rental Admin',
            onPressed: openRentalAdmin,
            icon: const Icon(
              Icons.construction_rounded,
              color: Color(0xFFD6A84F),
            ),
          ),
          IconButton(
            tooltip: 'Refresh',
            onPressed: loadData,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(errorMessage!),
                        const SizedBox(height: 15),
                        ElevatedButton(
                          onPressed: loadData,
                          child: const Text('Try again'),
                        ),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: loadData,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      // Rental Admin entry
                      Card(
                        color: const Color(0xFF183653),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16),
                          leading: const CircleAvatar(
                            backgroundColor: Color(0xFFD6A84F),
                            child: Icon(
                              Icons.construction_rounded,
                              color: Color(0xFF183653),
                            ),
                          ),
                          title: const Text(
                            'Equipment Rental Administration',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: const Text(
                            'Manage rental providers, equipment and requests',
                            style: TextStyle(color: Colors.white70),
                          ),
                          trailing: const Icon(
                            Icons.arrow_forward_ios,
                            color: Color(0xFFD6A84F),
                          ),
                          onTap: openRentalAdmin,
                        ),
                      ),

                      const SizedBox(height: 20),

                      Card(
                        child: ListTile(
                          leading: const Icon(
                            Icons.business,
                            size: 35,
                            color: Color(0xFF183653),
                          ),
                          title: const Text('Total companies'),
                          trailing: Text(
                            '${companies.length}',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                      Card(
                        child: ListTile(
                          leading: const Icon(
                            Icons.pending_actions,
                            size: 35,
                            color: Colors.orange,
                          ),
                          title: const Text('Pending companies'),
                          trailing: Text(
                            '$pendingCompanies',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      const Text(
                        'Company requests',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 12),

                      if (companies.isEmpty)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.all(20),
                            child: Text('No companies found'),
                          ),
                        ),

                      ...companies.map(companyCard),

                      const SizedBox(height: 25),

                      const Divider(thickness: 1),

                      const SizedBox(height: 15),

                      Card(
                        child: ListTile(
                          leading: const Icon(
                            Icons.campaign,
                            size: 35,
                            color: Color(0xFF183653),
                          ),
                          title: const Text('Total advertisements'),
                          trailing: Text(
                            '${advertisements.length}',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                      Card(
                        child: ListTile(
                          leading: const Icon(
                            Icons.pending_actions,
                            size: 35,
                            color: Colors.orange,
                          ),
                          title: const Text(
                            'Pending advertisements',
                          ),
                          trailing: Text(
                            '$pendingAdvertisements',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                      Card(
                        child: ListTile(
                          leading: const Icon(
                            Icons.visibility,
                            size: 35,
                            color: Colors.green,
                          ),
                          title: const Text(
                            'Active advertisements',
                          ),
                          trailing: Text(
                            '$activeAdvertisements',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        'Advertisement requests',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 12),

                      if (advertisements.isEmpty)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.all(25),
                            child: Text(
                              'No advertisement requests found',
                            ),
                          ),
                        ),

                      ...advertisements.map(advertisementCard),
                    ],
                  ),
                ),
    );
  }
}
