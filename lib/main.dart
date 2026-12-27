import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'firebase_options.dart';
import 'maintenance_screen.dart';
import 'audit_screen.dart';
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const AssetTrackApp());
}

class AssetTrackApp extends StatelessWidget {
  const AssetTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AssetTrack Pro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF123C69),
        ),
        useMaterial3: true,
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (snapshot.hasData) {
            return const DashboardScreen();
          }

          return const LoginScreen();
        },
      ),
    );
  }
}

// ---------------- LOGIN SCREEN ----------------

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController();
  final password = TextEditingController();

  bool loading = false;

  Future<void> login() async {
    if (email.text.trim().isEmpty || password.text.isEmpty) {
      showMessage('Please enter email and password');
      return;
    }

    setState(() => loading = true);

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.text.trim(),
        password: password.text,
      );
    } on FirebaseAuthException catch (e) {
      showMessage(e.message ?? 'Login failed');
    } catch (e) {
      showMessage('Unable to sign in. Please try again.');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AssetTrack Pro')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.inventory_2_outlined,
                  size: 85,
                  color: Color(0xFF123C69),
                ),
                const SizedBox(height: 16),
                const Text(
                  'AssetTrack Pro',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  'Enterprise IT Asset & Audit Management',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 25),
                TextField(
                  controller: email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: password,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: loading ? null : login,
                    child: loading
                        ? const CircularProgressIndicator()
                        : const Text('Login'),
                  ),
                ),
                TextButton(
                  onPressed: loading
                      ? null
                      : () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const RegisterScreen(),
                            ),
                          );
                        },
                  child: const Text('Create an Account'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------- REGISTRATION SCREEN ----------------

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final name = TextEditingController();
  final email = TextEditingController();
  final department = TextEditingController();
  final password = TextEditingController();

  bool loading = false;

  Future<void> register() async {
    if (name.text.trim().isEmpty ||
        department.text.trim().isEmpty ||
        email.text.trim().isEmpty ||
        password.text.length < 6) {
      showMessage('Complete all fields. Password must be 6+ characters.');
      return;
    }

    setState(() => loading = true);

    try {
      final credential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email.text.trim(),
        password: password.text,
      );

      final user = credential.user;

      if (user != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .set({
          'name': name.text.trim(),
          'email': email.text.trim(),
          'department': department.text.trim(),
          'role': 'user',
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      if (!mounted) return;

      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      showMessage(e.message ?? 'Registration failed');
    } catch (e) {
      showMessage('Unable to complete registration.');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    department.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Employee Registration')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              children: [
                TextField(
                  controller: name,
                  decoration: const InputDecoration(
                    labelText: 'Employee Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: department,
                  decoration: const InputDecoration(
                    labelText: 'Department',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: password,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: loading ? null : register,
                  child: Text(loading ? 'Creating account...' : 'Register'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------- DASHBOARD ----------------

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final search = TextEditingController();

  String get userId => FirebaseAuth.instance.currentUser!.uid;

  CollectionReference<Map<String, dynamic>> get assetCollection =>
      FirebaseFirestore.instance.collection('assets');

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> assetForm({
    DocumentSnapshot<Map<String, dynamic>>? existing,
  }) async {
    final data = existing?.data();

    final tag = TextEditingController(text: data?['assetTag'] ?? '');
    final name = TextEditingController(text: data?['name'] ?? '');
    final department =
        TextEditingController(text: data?['department'] ?? '');
    final cost = TextEditingController(
      text: data?['purchaseCost']?.toString() ?? '',
    );

    String status = data?['status'] ?? 'Available';

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, updateDialog) {
            return AlertDialog(
              title: Text(existing == null ? 'Register Asset' : 'Update Asset'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: tag,
                      enabled: existing == null,
                      decoration:
                          const InputDecoration(labelText: 'Asset Tag'),
                    ),
                    TextField(
                      controller: name,
                      decoration:
                          const InputDecoration(labelText: 'Asset Name'),
                    ),
                    TextField(
                      controller: department,
                      decoration:
                          const InputDecoration(labelText: 'Department'),
                    ),
                    TextField(
                      controller: cost,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Purchase Cost (OMR)',
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: status,
                      items: [
                        'Available',
                        'Assigned',
                        'Maintenance',
                        'Retired',
                      ].map((value) {
                        return DropdownMenuItem(
                          value: value,
                          child: Text(value),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          updateDialog(() => status = value);
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    tag.clear();
                    name.clear();
                    department.clear();
                    cost.clear();
                    updateDialog(() => status = 'Available');
                  },
                  child: const Text('Reset'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () async {
                    final amount = double.tryParse(cost.text);

                    if (tag.text.trim().isEmpty ||
                        name.text.trim().isEmpty ||
                        department.text.trim().isEmpty ||
                        amount == null ||
                        !amount.isFinite ||
                        amount < 0) {
                      showMessage('Enter valid asset details');
                      return;
                    }

                    try {
                      if (existing == null) {
                        await assetCollection.add({
                          'ownerId': userId,
                          'assetTag': tag.text.trim(),
                          'name': name.text.trim(),
                          'department': department.text.trim(),
                          'purchaseCost': amount,
                          'status': status,
                          'createdAt': FieldValue.serverTimestamp(),
                        });
                      } else {
                        await assetCollection.doc(existing.id).update({
                          'name': name.text.trim(),
                          'department': department.text.trim(),
                          'purchaseCost': amount,
                          'status': status,
                        });
                      }

                      if (!context.mounted) return;

                      Navigator.pop(dialogContext);
                      showMessage('Asset saved successfully');
                    } catch (e) {
                      showMessage('Database error: $e');
                    }
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> deleteAsset(String documentId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Asset?'),
        content: const Text('This record will be removed permanently.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await assetCollection.doc(documentId).delete();
      showMessage('Asset deleted');
    } catch (e) {
      showMessage('Delete failed: $e');
    }
  }

  void calculateMaintenance() {
    final hours = TextEditingController();
    final rate = TextEditingController();
    final parts = TextEditingController(text: '0');

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Maintenance Cost Calculator'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: hours,
              keyboardType: TextInputType.number,
              decoration:
                  const InputDecoration(labelText: 'Hours Worked'),
            ),
            TextField(
              controller: rate,
              keyboardType: TextInputType.number,
              decoration:
                  const InputDecoration(labelText: 'Hourly Rate (OMR)'),
            ),
            TextField(
              controller: parts,
              keyboardType: TextInputType.number,
              decoration:
                  const InputDecoration(labelText: 'Parts Cost (OMR)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
          FilledButton(
            onPressed: () {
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
                showMessage('Enter valid cost values');
                return;
              }

              final total = h * r + p;

              if (!total.isFinite) {
                showMessage('Calculated amount is too large');
                return;
              }

              Navigator.pop(dialogContext);

              showDialog(
                context: context,
                builder: (resultContext) => AlertDialog(
                  title: const Text('Maintenance Estimate'),
                  content: Text('${total.toStringAsFixed(2)} OMR'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(resultContext),
                      child: const Text('OK'),
                    ),
                  ],
                ),
              );
            },
            child: const Text('Calculate'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('OITS | AssetTrack Pro'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Asset Management Dashboard',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: search,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Search assets',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: () => assetForm(),
                  icon: const Icon(Icons.add),
                  label: const Text('Register Asset'),
                ),

                // NEW: Maintenance Management navigation
                FilledButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const MaintenanceScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.build_outlined),
                  label: const Text('Maintenance Management'),
                ),

                OutlinedButton.icon(
                  onPressed: calculateMaintenance,
                  icon: const Icon(Icons.calculate),
                  label: const Text('Cost Calculator'),
                ),
              ],
            ),
            FilledButton.icon(
              onPressed: () {
                 Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AuditScreen(),
                    ),
                    );
                    },
                    icon: const Icon(Icons.fact_check_outlined),
                    label: const Text('Audit Verification'),
                    ),
            const SizedBox(height: 15),
            Expanded(
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: assetCollection
                    .where('ownerId', isEqualTo: userId)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(
                      child: Text('Unable to load assets: ${snapshot.error}'),
                    );
                  }

                  if (!snapshot.hasData) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  final documents = snapshot.data!.docs.where((doc) {
                    final data = doc.data();
                    final query = search.text.toLowerCase();

                    return (data['assetTag'] ?? '')
                            .toString()
                            .toLowerCase()
                            .contains(query) ||
                        (data['name'] ?? '')
                            .toString()
                            .toLowerCase()
                            .contains(query);
                  }).toList();

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Card(
                        child: ListTile(
                          title: const Text('Total Registered Assets'),
                          trailing: Text(
                            '${snapshot.data!.docs.length}',
                            style: const TextStyle(fontSize: 24),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Asset Report View',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: documents.isEmpty
                            ? const Center(
                                child: Text('No matching assets found'),
                              )
                            : ListView.builder(
                                itemCount: documents.length,
                                itemBuilder: (context, index) {
                                  final doc = documents[index];
                                  final data = doc.data();

                                  return Card(
                                    child: ListTile(
                                      title: Text(
                                        '${data['assetTag']} | ${data['name']}',
                                      ),
                                      subtitle: Text(
                                        '${data['department']}\n'
                                        '${data['status']} | '
                                        '${data['purchaseCost']} OMR',
                                      ),
                                      isThreeLine: true,
                                      trailing: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            icon: const Icon(Icons.edit),
                                            onPressed: () =>
                                                assetForm(existing: doc),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.delete),
                                            onPressed: () =>
                                                deleteAsset(doc.id),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}