import 'package:material_ui/material_ui.dart';
import '../services/shop_state.dart';
import '../theme/app_theme.dart';
import 'home_shell.dart';
import 'wishlist_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.state});

  final ShopState state;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: AnimatedBuilder(
        animation: state,
        builder: (context, _) {
          final profile = state.profile;
          final initials = profile.name
              .trim()
              .split(RegExp(r'\s+'))
              .where((e) => e.isNotEmpty)
              .take(2)
              .map((e) => e[0].toUpperCase())
              .join();

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 34,
                        backgroundColor: AppColors.softPink,
                        child: Text(
                          initials.isEmpty ? 'GB' : initials,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profile.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              profile.email,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              profile.phone,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Edit Profile',
                        onPressed: () => _showEditProfileDialog(context),
                        icon: const Icon(
                          Icons.edit_outlined,
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Column(
                  children: [
                    _ProfileTile(
                      icon: Icons.edit_note_outlined,
                      title: 'Edit Profile',
                      subtitle: 'Update name, email & phone number',
                      onTap: () => _showEditProfileDialog(context),
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    _ProfileTile(
                      icon: Icons.receipt_long_outlined,
                      title: 'My Orders',
                      subtitle: '${state.orders.length} placed orders',
                      onTap: () => Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (_) => HomeShell(state: state, startIndex: 3),
                        ),
                        (_) => false,
                      ),
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    _ProfileTile(
                      icon: Icons.favorite_border,
                      title: 'My Wishlist',
                      subtitle: '${state.wishlist.length} saved beauty items',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => WishlistScreen(state: state),
                        ),
                      ),
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    _ProfileTile(
                      icon: Icons.location_on_outlined,
                      title: 'Saved Addresses',
                      subtitle: profile.activeAddress,
                      onTap: () => _showAddressesSheet(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Column(
                  children: [
                    _ProfileTile(
                      icon: Icons.help_outline,
                      title: 'Help & Support',
                      subtitle: 'FAQs, delivery & returns',
                      onTap: () => _showInfoDialog(
                        context,
                        'Help & Support',
                        'Need help with your Glow Beauty order?\n\n'
                            '• Free delivery on orders above ₹999.\n'
                            '• Standard delivery: 2–4 business days.\n'
                            '• Support email: care@glowbeauty.in\n'
                            '• Toll-free: 1800-120-4569 (9 AM – 8 PM)',
                      ),
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    _ProfileTile(
                      icon: Icons.info_outline,
                      title: 'About Us',
                      subtitle: 'Glow Beauty — Clean & Cruelty-Free',
                      onTap: () => _showInfoDialog(
                        context,
                        'About Glow Beauty',
                        'Glow Beauty is a curated premium cosmetics destination '
                            'bringing dermatologist-tested skincare, velvet makeup, '
                            'and botanical hair & fragrance essentials to your doorstep.',
                      ),
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    _ProfileTile(
                      icon: Icons.privacy_tip_outlined,
                      title: 'Privacy Policy',
                      subtitle: 'How we protect your data',
                      onTap: () => _showInfoDialog(
                        context,
                        'Privacy Policy',
                        'Your profile, wishlist, bag, and order history are stored '
                            'locally on your device using secure app storage. No personal '
                            'payment credentials are collected in this demo app.',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.danger,
                  side: const BorderSide(color: AppColors.danger),
                ),
                onPressed: () => _confirmLogout(context),
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _showEditProfileDialog(BuildContext context) async {
    final nameCtrl = TextEditingController(text: state.profile.name);
    final emailCtrl = TextEditingController(text: state.profile.email);
    final phoneCtrl = TextEditingController(text: state.profile.phone);
    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Profile'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Full Name'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Enter name' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email Address'),
                  validator: (v) => (v == null || !v.contains('@'))
                      ? 'Enter valid email'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Phone Number'),
                  validator: (v) => (v == null || v.trim().length < 7)
                      ? 'Enter valid phone'
                      : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              await state.updateProfile(
                state.profile.copyWith(
                  name: nameCtrl.text.trim(),
                  email: emailCtrl.text.trim(),
                  phone: phoneCtrl.text.trim(),
                ),
              );
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Profile updated')),
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showAddressesSheet(BuildContext context) {
    final addressCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: AnimatedBuilder(
          animation: state,
          builder: (_, _) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Saved Addresses',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              ...List.generate(state.profile.savedAddresses.length, (i) {
                final addr = state.profile.savedAddresses[i];
                final isDefault = i == state.profile.defaultAddressIndex;
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: Icon(
                      isDefault
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      color: AppColors.primaryDark,
                    ),
                    title: Text(addr, style: const TextStyle(fontSize: 13)),
                    trailing: state.profile.savedAddresses.length > 1
                        ? IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: AppColors.danger,
                            ),
                            onPressed: () => state.removeAddress(i),
                          )
                        : null,
                    onTap: () => state.setDefaultAddress(i),
                  ),
                );
              }),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: addressCtrl,
                      decoration: const InputDecoration(
                        hintText: 'Add a new delivery address',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () async {
                      if (addressCtrl.text.trim().isEmpty) return;
                      await state.addAddress(addressCtrl.text);
                      addressCtrl.clear();
                    },
                    child: const Text('Add'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showInfoDialog(BuildContext context, String title, String content) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Logout'),
        content: const Text(
          'Reset your local demo profile, bag, and wishlist session? Your placed order history will remain saved.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await state.resetDemoSession();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Logged out of demo session')),
        );
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => HomeShell(state: state)),
          (_) => false,
        );
      }
    }
  }
}

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.softPink,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 20, color: AppColors.primaryDark),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
      ),
      subtitle: Text(
        subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
      ),
      trailing: const Icon(
        Icons.chevron_right,
        color: AppColors.textSecondary,
      ),
      onTap: onTap,
    );
  }
}
