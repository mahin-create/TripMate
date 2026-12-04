import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tripmate/core/theme/app_theme.dart';

import '../../../../shared/widgets/tripmate_bottom_nav.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

class ProfileScreen extends StatelessWidget {
  final bool showBottomNavigationBar;

  const ProfileScreen({super.key, this.showBottomNavigationBar = false});

  @override
  Widget build(BuildContext context) {
    final user = context.read<AuthBloc>().repository.currentUser;
    final name = user?.userMetadata?['full_name']?.toString() ?? 'Traveller';
    final email = user?.email ?? 'No email available';

    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is UnauthenticatedState) {
          context.go('/auth');
        } else if (state is AuthErrorState) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      builder: (context, state) {
        final isLoading = state is AuthLoadingState;

        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: !showBottomNavigationBar,
            title: const Text('My Profile'),
          ),
          body: Stack(
            fit: StackFit.expand,
            children: [
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            AppTheme.primaryColor,
                            AppTheme.blueAccentColor,
                            AppTheme.purpleAccentColor,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 42,
                            backgroundColor: Colors.white.withValues(
                              alpha: 0.94,
                            ),
                            child: const Icon(
                              Icons.person_rounded,
                              size: 42,
                              color: AppTheme.purpleAccentColor,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            name,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            email,
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Account details',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Card(
                      child: Column(
                        children: [
                          ListTile(
                            leading: const CircleAvatar(
                              backgroundColor: Color(0xFFE9EFFD),
                              child: Icon(
                                Icons.person_outline_rounded,
                                color: AppTheme.blueAccentColor,
                              ),
                            ),
                            title: const Text('Full name'),
                            subtitle: Text(name),
                          ),
                          const Divider(height: 1, indent: 72),
                          ListTile(
                            leading: const CircleAvatar(
                              backgroundColor: Color(0xFFFCEDE7),
                              child: Icon(
                                Icons.email_outlined,
                                color: AppTheme.orangeAccentColor,
                              ),
                            ),
                            title: const Text('Email'),
                            subtitle: Text(email),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.orangeAccentColor,
                          side: const BorderSide(
                            color: AppTheme.orangeAccentColor,
                          ),
                        ),
                        onPressed: isLoading
                            ? null
                            : () {
                                context.read<AuthBloc>().add(
                                  const LogOutEvent(),
                                );
                              },
                        icon: const Icon(Icons.logout),
                        label: Text(isLoading ? 'Signing out...' : 'Log Out'),
                      ),
                    ),
                  ],
                ),
              ),
              if (isLoading)
                const ColoredBox(
                  color: Colors.black26,
                  child: Center(child: CircularProgressIndicator()),
                ),
            ],
          ),
          bottomNavigationBar: showBottomNavigationBar
              ? TripMateBottomNav(
                  currentIndex: 3,
                  onTap: (index) {
                    if (index == 0) {
                      context.go('/home');
                    } else if (index == 2) {
                      context.push('/my-trips', extra: true);
                    } else if (index == 1) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Explore will be available in a future phase.',
                          ),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  },
                )
              : null,
        );
      },
    );
  }
}
