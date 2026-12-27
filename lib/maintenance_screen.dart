import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MaintenanceScreen extends StatefulWidget {
  const MaintenanceScreen({super.key});

  @override
  State<MaintenanceScreen> createState() => _MaintenanceScreenState();
}

class _MaintenanceScreenState extends State<MaintenanceScreen> {
  final description = TextEditingController();
  final hours = TextEditingController();
  final rate = TextEditingController();
  final parts = TextEditingController(text: '0');

  String? selectedAssetId;
  bool saving = false;

  String get userId => FirebaseAuth.instance.currentUser!.uid;

  final FirebaseFirestore database = FirebaseFirestore.instance;

  double? calculateTotal() {
    final h = double.tryParse(hours.text);
    final r = double.tryParse(rate.text);
    final p = double.tryParse(parts.text);

    if (h == null ||
        r == null ||
        p == null ||
        !h.isFinite ||
        !r.isFinite ||
        !p.isFinite ||
        h < 0 ||
        r < 0 ||
        p < 0) {
      return null;
    }

    final total = (h * r) + p;
    return total.isFinite ? total : null;
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void reset() {
    description.clear();
    hours.clear();
    rate.clear();
    parts.text = '0';

    setState(() {
      selectedAssetId = null;
    });
  }

  Future<void> saveMaintenance() async {
    final total = calculateTotal();

    if (selectedAssetId == null ||
        description.text.trim().isEmpty ||
        total == null) {
      showMessage('Select an asset and enter valid maintenance details');
      return;
    }

    setState(() => saving = true);

    try {
      final asset = await database
          .collection('assets')
          .doc(selectedAssetId)
          .get();

      if (!asset.exists || asset.data()?['ownerId'] != userId) {
        showMessage('Selected asset is unavailable');
        return;
      }

      await database.collection('maintenance').add({
        'ownerId': userId,
        'assetId': selectedAssetId,
        'assetTag': asset.data()?['assetTag'] ?? '',
        'description': description.text.trim(),
        'hoursWorked': double.parse(hours.text),
        'hourlyRate': double.parse(rate.text),
        'partsCost': double.parse(parts.text),
        'totalCost': total,
        'serviceDate': FieldValue.serverTimestamp(),
      });

      showMessage('Maintenance transaction saved successfully');
      reset();
    } catch (error) {
      showMessage('Unable to save maintenance: $error');
    } finally {
      if (mounted) {
        setState(() => saving = false);
      }
    }
  }

  @override
  void dispose() {
    description.dispose();
    hours.dispose();
    rate.dispose();
    parts.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Maintenance Management'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: database
            .collection('assets')
            .where('ownerId', isEqualTo: userId)
            .snapshots(),
        builder: (context, assetSnapshot) {
          if (assetSnapshot.hasError) {
            return Center(
              child: Text('Unable to load assets: ${assetSnapshot.error}'),
            );
          }

          if (!assetSnapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final assets = assetSnapshot.data!.docs;

          if (assets.isEmpty) {
            return const Center(
              child: Text(
                'No assets available.\nRegister an asset first.',
                textAlign: TextAlign.center,
              ),
            );
          }

          final availableIds = assets.map((asset) => asset.id).toSet();

          final currentSelection = availableIds.contains(selectedAssetId)
              ? selectedAssetId
              : null;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 700),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Record Maintenance',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),

                    const SizedBox(height: 16),

                    DropdownButtonFormField<String>(
                      key: ValueKey(currentSelection),
                      initialValue: currentSelection,
                      decoration: const InputDecoration(
                        labelText: 'Select Asset',
                        border: OutlineInputBorder(),
                      ),
                      items: assets.map((asset) {
                        final data = asset.data();

                        return DropdownMenuItem<String>(
                          value: asset.id,
                          child: Text(
                            '${data['assetTag']} - ${data['name']}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedAssetId = value;
                        });
                      },
                    ),

                    const SizedBox(height: 12),

                    TextField(
                      controller: description,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Maintenance Description',
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 12),

                    TextField(
                      controller: hours,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Hours Worked',
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 12),

                    TextField(
                      controller: rate,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Hourly Rate (OMR)',
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 12),

                    TextField(
                      controller: parts,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Parts Cost (OMR)',
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 16),

                    FilledButton.icon(
                      onPressed: saving
                          ? null
                          : () {
                              final total = calculateTotal();

                              showMessage(
                                total == null
                                    ? 'Enter valid non-negative amounts'
                                    : 'Total: ${total.toStringAsFixed(2)} OMR',
                              );
                            },
                      icon: const Icon(Icons.calculate),
                      label: const Text('Calculate'),
                    ),

                    const SizedBox(height: 8),

                    FilledButton.icon(
                      onPressed: saving ? null : saveMaintenance,
                      icon: const Icon(Icons.save),
                      label: Text(
                        saving ? 'Saving...' : 'Save Maintenance',
                      ),
                    ),

                    TextButton(
                      onPressed: saving ? null : reset,
                      child: const Text('Reset'),
                    ),

                    const Divider(height: 40),

                    Text(
                      'Maintenance History',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),

                    const SizedBox(height: 12),

                    StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                      stream: database
                          .collection('maintenance')
                          .where('ownerId', isEqualTo: userId)
                          .snapshots(),
                      builder: (context, historySnapshot) {
                        if (historySnapshot.hasError) {
                          return Text(
                            'Unable to load history: ${historySnapshot.error}',
                          );
                        }

                        if (!historySnapshot.hasData) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        final records = historySnapshot.data!.docs;

                        if (records.isEmpty) {
                          return const Text(
                            'No maintenance transactions recorded.',
                          );
                        }

                        return Column(
                          children: records.map((record) {
                            final data = record.data();

                            final total =
                                (data['totalCost'] as num?)?.toDouble() ?? 0;

                            return Card(
                              child: ListTile(
                                leading: const Icon(Icons.build_outlined),
                                title: Text(
                                  '${data['assetTag'] ?? 'Asset'} - '
                                  '${total.toStringAsFixed(2)} OMR',
                                ),
                                subtitle: Text(
                                  '${data['description'] ?? ''}\n'
                                  'Hours: ${data['hoursWorked'] ?? 0} | '
                                  'Rate: ${data['hourlyRate'] ?? 0} OMR',
                                ),
                                isThreeLine: true,
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}