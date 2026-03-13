// lib/screens/profile_screen.dart
// User profile/settings screen
// Shows user info, order history summary, and edit profile form
// Matches web app's UserDashboard component

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../utils/theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _editing = false;
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _companyCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    if (user != null) {
      _firstNameCtrl.text = user.firstName;
      _lastNameCtrl.text = user.lastName;
      _phoneCtrl.text = user.profile?.phone ?? '';
      _companyCtrl.text = user.profile?.company ?? '';
      _bioCtrl.text = user.profile?.bio ?? '';
    }
  }

  @override
  void dispose() {
    _firstNameCtrl.dispose(); _lastNameCtrl.dispose();
    _phoneCtrl.dispose(); _companyCtrl.dispose(); _bioCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    // If not logged in, show login prompt
    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.person_off, size: 80, color: AppTheme.textMuted),
          const SizedBox(height: 16),
          const Text('Please sign in to view your profile'),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: () => Navigator.pushNamed(context, '/login'),
            child: const Text('Sign In')),
        ])),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Profile'),
        actions: [
          // Edit toggle button
          IconButton(icon: Icon(_editing ? Icons.close : Icons.edit),
            onPressed: () => setState(() => _editing = !_editing)),
        ]),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          // ── Profile Avatar & Name ──────────────────────────
          Container(
            width: double.infinity, padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.borderColor)),
            child: Column(children: [
              // Avatar circle with initials
              CircleAvatar(radius: 40,
                backgroundColor: AppTheme.primaryLight,
                child: Text('${user.firstName[0]}${user.lastName[0]}',
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700,
                    color: AppTheme.primaryColor))),
              const SizedBox(height: 12),
              Text(user.fullName,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(user.email,
                style: const TextStyle(color: AppTheme.textSecondary)),
              const SizedBox(height: 8),
              // User type badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: user.isSupplier
                      ? AppTheme.infoColor.withAlpha(26)
                      : AppTheme.successColor.withAlpha(26),
                  borderRadius: BorderRadius.circular(20)),
                child: Text(user.isSupplier ? '🏪 Supplier' : '🛒 Buyer',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                    color: user.isSupplier ? AppTheme.infoColor : AppTheme.successColor))),
            ]),
          ),
          const SizedBox(height: 20),

          // ── Quick Actions ──────────────────────────────────
          Row(children: [
            _actionCard(Icons.receipt_long, 'Orders', () =>
                Navigator.pushNamed(context, '/order')),
            const SizedBox(width: 12),
            _actionCard(Icons.shopping_cart, 'Cart', () =>
                Navigator.pushNamed(context, '/cart')),
            if (user.isSupplier) ...[
              const SizedBox(width: 12),
              _actionCard(Icons.dashboard, 'Dashboard', () =>
                  Navigator.pushNamed(context, '/seller-dashboard')),
            ],
          ]),
          const SizedBox(height: 20),

          // ── Profile Edit Form / Info ───────────────────────
          Container(
            width: double.infinity, padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.borderColor)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Personal Information',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 16),
              if (_editing) ...[
                // Editable fields
                Row(children: [
                  Expanded(child: TextField(controller: _firstNameCtrl,
                    decoration: const InputDecoration(labelText: 'First Name'))),
                  const SizedBox(width: 12),
                  Expanded(child: TextField(controller: _lastNameCtrl,
                    decoration: const InputDecoration(labelText: 'Last Name'))),
                ]),
                const SizedBox(height: 12),
                TextField(controller: _phoneCtrl,
                  decoration: const InputDecoration(labelText: 'Phone')),
                const SizedBox(height: 12),
                TextField(controller: _companyCtrl,
                  decoration: const InputDecoration(labelText: 'Company')),
                const SizedBox(height: 12),
                TextField(controller: _bioCtrl, maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Bio')),
                const SizedBox(height: 16),
                ElevatedButton(onPressed: () {
                  // Update profile (API call would go here)
                  setState(() => _editing = false);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Profile updated!'),
                      backgroundColor: AppTheme.successColor));
                }, child: const Text('Save Changes')),
              ] else ...[
                // Read-only info rows
                _infoRow(Icons.email, 'Email', user.email),
                _infoRow(Icons.phone, 'Phone', user.profile?.phone ?? 'Not set'),
                _infoRow(Icons.business, 'Company', user.profile?.company ?? 'Not set'),
                _infoRow(Icons.info_outline, 'Bio', user.profile?.bio ?? 'Not set'),
                if (user.profile?.address != null) ...[
                  _infoRow(Icons.location_on, 'Location',
                    '${user.profile!.address!.city ?? ''}, ${user.profile!.address!.country ?? ''}'),
                ],
              ],
            ]),
          ),
          const SizedBox(height: 20),

          // ── Logout Button ──────────────────────────────────
          SizedBox(width: double.infinity,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.logout, color: AppTheme.errorColor),
              label: const Text('Logout',
                style: TextStyle(color: AppTheme.errorColor)),
              onPressed: () async {
                await auth.logout();
                if (mounted) Navigator.pushNamedAndRemoveUntil(
                    context, '/', (route) => false);
              },
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppTheme.errorColor),
                padding: const EdgeInsets.symmetric(vertical: 14)))),
        ]),
      ),
    );
  }

  // Quick action card widget
  Widget _actionCard(IconData icon, String label, VoidCallback onTap) {
    return Expanded(child: GestureDetector(onTap: onTap,
      child: Container(padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.borderColor)),
        child: Column(children: [
          Icon(icon, color: AppTheme.primaryColor, size: 28),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
        ]))));
  }

  // Read-only info row
  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(padding: const EdgeInsets.only(bottom: 12),
      child: Row(children: [
        Icon(icon, size: 18, color: AppTheme.textMuted),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ])),
      ]));
  }
}
