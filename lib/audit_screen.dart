import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuditScreen extends StatefulWidget {
  const AuditScreen({super.key});

  @override
  State<AuditScreen> createState() => _AuditScreenState();
}

class _AuditScreenState extends State<AuditScreen> {
  final FirebaseFirestore database = FirebaseFirestore.instance;

  final TextEditingController remarks = TextEditingController();

  String? selectedAssetId;
  String condition = 'Good';
  String verificationStatus = 'Verified';

  DateTime auditDate = DateTime.now();

  bool saving = false;

  String get userId => FirebaseAuth.instance.currentUser!.uid;

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> selectDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: auditDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (selected != null) {
      setState(() {
        auditDate = selected;
      });
    }
  }

  void reset() {
    remarks.clear();

    setState(() {
      selectedAssetId = null;
      condition = 'Good';
      verificationStatus = 'Verified';
      auditDate = DateTime.now();
    });
  }

  Future<void> saveAudit() async {
    if (selectedAssetId == null) {
      showMessage('Please select an asset');
      return;
    }

    if (remarks.text.trim().isEmpty) {
      showMessage('Please enter audit remarks');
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

      await database.collection('audits').add({
        'ownerId': userId,
        'assetId': selectedAssetId,
        'assetTag': asset.data()?['assetTag'] ?? '',
        'condition': condition,
        'verificationStatus': verificationStatus,
        'remarks': remarks.text.trim(),
        'auditDate': Timestamp.fromDate(auditDate),
        'createdAt': FieldValue.serverTimestamp(),
      });

      showMessage('Audit verification saved successfully');
      reset();
    } catch (error) {
      showMessage('Unable to save audit: $error');
    } finally {
      if (mounted) {
        setState(() => saving = false);
      }
    }
  }

  @override
  void dispose() {
    remarks.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Asset Audit Verification'),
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
                      'New Asset Audit',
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

                    const SizedBox(height: 16),

                    DropdownButtonFormField<String>(
                      initialValue: condition,
                      decoration: const InputDecoration(
                        labelText: 'Asset Condition',
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        'Good',
                        'Needs Repair',
                        'Damaged',
                        'Missing',
                      ].map((value) {
                        return DropdownMenuItem(
                          value: value,
                          child: Text(value),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => condition = value);
                        }
                      },
                    ),

                    const SizedBox(height: 16),

                    DropdownButtonFormField<String>(
                      initialValue: verificationStatus,
                      decoration: const InputDecoration(
                        labelText: 'Verification Status',
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        'Verified',
                        'Pending',
                        'Not Verified',
                      ].map((value) {
                        return DropdownMenuItem(
                          value: value,
                          child: Text(value),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => verificationStatus = value);
                        }
                      },
                    ),

                    const SizedBox(height: 16),

                    OutlinedButton.icon(
                      onPressed: selectDate,
                      icon: const Icon(Icons.calendar_today),
                      label: Text(
                        'Audit Date: '
                        '${auditDate.day}/${auditDate.month}/${auditDate.year}',
                      ),
                    ),

                    const SizedBox(height: 16),

                    TextField(
                      controller: remarks,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Audit Remarks',
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 16),

                    FilledButton.icon(
                      onPressed: saving ? null : saveAudit,
                      icon: const Icon(Icons.verified_outlined),
                      label: Text(
                        saving ? 'Saving...' : 'Save Audit Verification',
                      ),
                    ),

                    TextButton(
                      onPressed: saving ? null : reset,
                      child: const Text('Reset'),
                    ),

                    const Divider(height: 40),

                    Text(
                      'Audit History',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),

                    const SizedBox(height: 12),

                    StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                      stream: database
                          .collection('audits')
                          .where('ownerId', isEqualTo: userId)
                          .snapshots(),
                      builder: (context, historySnapshot) {
                        if (historySnapshot.hasError) {
                          return Text(
                            'Unable to load audits: ${historySnapshot.error}',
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
                            'No audit verification records yet.',
                          );
                        }

                        return Column(
                          children: records.map((record) {
                            final data = record.data();

                            return Card(
                              child: ListTile(
                                leading: const Icon(
                                  Icons.fact_check_outlined,
                                ),
                                title: Text(
                                  '${data['assetTag'] ?? 'Asset'} - '
                                  '${data['verificationStatus'] ?? ''}',
                                ),
                                subtitle: Text(
                                  'Condition: ${data['condition'] ?? ''}\n'
                                  '${data['remarks'] ?? ''}',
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