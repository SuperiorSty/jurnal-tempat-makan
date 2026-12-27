import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/auth_dialog.dart';
import 'add_post_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final _homeKey = GlobalKey<HomeScreenState>();
  final _profileKey = GlobalKey<ProfileScreenState>();
  int _index = 0;
  late final StreamSubscription<AuthState> _authSub;

  @override
  void initState() {
    super.initState();
    _authSub = AuthService.authStateChanges.listen((state) {
      // Setelah logout, paksa kembali ke Beranda.
      if (state.event == AuthChangeEvent.signedOut && _index != 0) {
        setState(() => _index = 0);
      }
    });
  }

  @override
  void dispose() {
    _authSub.cancel();
    super.dispose();
  }

  Future<void> _onDestinationSelected(int index) async {
    if (index == 0) {
      setState(() => _index = 0);
      return;
    }
    // Beranda bebas diakses; + dan Profil wajib login.
    if (!AuthService.isLoggedIn) {
      final loggedIn = await showAuthDialog(context);
      if (!mounted || !loggedIn) return;
    }
    setState(() => _index = index);
  }

  void _handlePostCreated() {
    _homeKey.currentState?.refresh();
    _profileKey.currentState?.refresh();
    setState(() => _index = 0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(
            key: _homeKey,
            onOpenProfile: () => _onDestinationSelected(2),
            onAddPost: () => _onDestinationSelected(1),
          ),
          AddPostScreen(onPosted: _handlePostCreated),
          ProfileScreen(
            key: _profileKey,
            onAddPost: () => _onDestinationSelected(1),
            onPostsChanged: () => _homeKey.currentState?.refresh(),
          ),
        ],
      ),
      bottomNavigationBar: _BottomNav(
        selectedIndex: _index,
        onDestinationSelected: _onDestinationSelected,
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  static const _tabs = [
    (
      activeIcon: Icons.home_rounded,
      inactiveIcon: Icons.home_outlined,
      label: 'Beranda',
    ),
    (
      activeIcon: Icons.add_circle_rounded,
      inactiveIcon: Icons.add_circle_outline_rounded,
      label: 'Tambah',
    ),
    (
      activeIcon: Icons.person_rounded,
      inactiveIcon: Icons.person_outline_rounded,
      label: 'Profil',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      child: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 66,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  for (var index = 0; index < _tabs.length; index++)
                    Expanded(
                      child: _BottomNavTab(
                        activeIcon: _tabs[index].activeIcon,
                        inactiveIcon: _tabs[index].inactiveIcon,
                        label: _tabs[index].label,
                        selected: index == selectedIndex,
                        onPressed: () => onDestinationSelected(index),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomNavTab extends StatelessWidget {
  const _BottomNavTab({
    required this.activeIcon,
    required this.inactiveIcon,
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final IconData activeIcon;
  final IconData inactiveIcon;
  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.textPrimary : AppColors.textMuted;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 56,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? AppColors.navIndicator : null,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Icon(
                selected ? activeIcon : inactiveIcon,
                size: 20,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: selected
                  ? AppText.labelNav.copyWith(color: color)
                  : AppText.captionSmall.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
