import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/services/notification_service.dart';
import 'firebase_options.dart';

import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
import 'core/localization/app_strings.dart';
import 'core/localization/language_provider.dart';
import 'features/auth/domain/entities/user_entity.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/admin/presentation/screens/admin_dashboard_screen.dart';
import 'features/chat/presentation/providers/chat_provider.dart';
import 'features/chat/presentation/screens/chats_list_screen.dart';
import 'features/requests/data/datasources/request_remote_datasource.dart';
import 'features/requests/data/repositories/request_repository_impl.dart';
import 'features/requests/presentation/providers/request_provider.dart';
import 'features/requests/presentation/screens/browse_requests_screen.dart';
import 'features/requests/presentation/screens/create_request_screen.dart';
import 'features/requests/presentation/screens/my_donations_screen.dart';
import 'features/requests/presentation/screens/my_requests_screen.dart';
import 'core/widgets/logout_confirmation_dialog.dart';

import 'features/home/presentation/widgets/live_impact_stats.dart';
import 'core/utils/haptic_utils.dart';
import 'core/widgets/animated_splash_screen.dart';
import 'features/donation/presentation/providers/donation_provider.dart';
import 'features/zakat/presentation/providers/zakat_provider.dart';
import 'features/zakat/presentation/screens/zakat_calculator_screen.dart';
import 'features/zakat/presentation/screens/zakat_application_screen.dart';
import 'features/blood_bank/data/datasources/blood_bank_remote_datasource.dart';
import 'features/blood_bank/data/repositories/blood_bank_repository_impl.dart';
import 'features/blood_bank/presentation/providers/blood_bank_provider.dart';
import 'features/blood_bank/presentation/screens/blood_bank_hub_screen.dart';
import 'features/map/presentation/screens/request_map_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  try {
    await NotificationService().initialize();
  } catch (e) {
    debugPrint('Notification initialization failed: $e');
  }

  runApp(const KhidmatApp());
}

class KhidmatApp extends StatelessWidget {
  const KhidmatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Theme Provider for dark mode
        ChangeNotifierProvider<ThemeProvider>(create: (_) => ThemeProvider()),
        // Language Provider for localization
        ChangeNotifierProvider<LanguageProvider>(
          create: (_) => LanguageProvider(),
        ),
        // Auth Provider for authentication state
        ChangeNotifierProvider<AuthProvider>(create: (_) => AuthProvider()),
        // Request Provider with repository injection
        ChangeNotifierProvider<RequestProvider>(
          create: (_) => RequestProvider(
            repository: RequestRepositoryImpl(
              remoteDataSource: RequestRemoteDataSourceImpl(),
            ),
          ),
        ),
        // Chat Provider for messaging
        ChangeNotifierProvider<ChatProvider>(create: (_) => ChatProvider()),
        // Donation Provider for donation management
        ChangeNotifierProvider<DonationProvider>(
          create: (_) => DonationProvider(),
        ),
        // Zakat Provider for calculator state
        ChangeNotifierProvider<ZakatProvider>(
          create: (_) => ZakatProvider(),
        ),
        // Blood Bank Provider
        ChangeNotifierProvider<BloodBankProvider>(
          create: (_) => BloodBankProvider(
            repository: BloodBankRepositoryImpl(
              remoteDataSource: BloodBankRemoteDataSourceImpl(),
            ),
          ),
        ),
      ],
      child: Consumer2<ThemeProvider, LanguageProvider>(
        builder: (context, themeProvider, languageProvider, child) {
          return MaterialApp(
            title: 'Khidmat - Dignified Donations',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            // Localization setup
            locale: languageProvider.locale,
            supportedLocales: const [
              Locale('en'), // English
              Locale('ur'), // Urdu
            ],
            localizationsDelegates: const [
              AppStringsDelegate(),
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: const AuthWrapper(),
          );
        },
      ),
    );
  }
}

/// Widget that handles navigation based on auth state
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        // Show animated splash while checking auth state
        if (authProvider.state == AuthState.initial ||
            authProvider.state == AuthState.loading) {
          return AnimatedSplashScreen(
            onComplete: () {
              // Splash completes naturally, auth state will handle navigation
            },
          );
        }

        // Show login if not authenticated

        if (authProvider.state == AuthState.unauthenticated ||
            authProvider.state == AuthState.error) {
          return const LoginScreen();
        }

        // Redirect admin users to admin dashboard
        if (authProvider.user?.role == UserRole.admin) {
          return const AdminDashboardScreen();
        }

        // Show home if authenticated (regular users)
        return const HomeScreen();
      },
    );
  }
}

/// Temporary Home Screen for testing
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      final userId = auth.user?.id;
      if (userId != null) {
        context.read<ChatProvider>().subscribeToChats(userId);
      }
      // Pick up server-side state changes (admin verification, zakat
      // approval) on every cold start of Home.
      auth.refreshUser();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final backgroundColor = isDark
        ? AppTheme.scaffoldBackgroundDark
        : AppTheme.scaffoldBackground;
    final textPrimary = isDark
        ? AppTheme.textPrimaryDark
        : AppTheme.textPrimary;
    final textSecondary = isDark
        ? AppTheme.textSecondaryDark
        : AppTheme.textSecondary;
    final textMuted = isDark ? AppTheme.textMutedDark : AppTheme.textMuted;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(
              Icons.more_vert_rounded,
              color: AppTheme.primaryColor,
            ),
            tooltip: 'Menu',
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            offset: const Offset(0, 50),
            onSelected: (value) {
              switch (value) {
                case 'share':
                  _showShareDialog(context);
                  break;
                case 'help':
                  _showHelpCenter(context);
                  break;
                case 'faq':
                  _showFAQ(context);
                  break;
                case 'feedback':
                  _showFeedback(context);
                  break;
                case 'darkmode':
                  context.read<ThemeProvider>().toggleTheme();
                  final isDark = context.read<ThemeProvider>().isDarkMode;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isDark ? 'Dark mode enabled' : 'Light mode enabled',
                      ),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  );
                  break;
                case 'logout':
                  showLogoutConfirmationDialog(
                    context,
                    onConfirm: () {
                      context.read<AuthProvider>().signOut();
                    },
                  );
                  break;
                case 'language':
                  context.read<LanguageProvider>().toggleLanguage();
                  break;
              }
            },
            itemBuilder: (context) {
              try {
                return [
                  _buildMenuItem(
                    Icons.share_rounded,
                    AppStrings.of(context).share,
                    'share',
                  ),
                  _buildMenuItem(
                    Icons.help_outline_rounded,
                    AppStrings.of(context).help,
                    'help',
                  ),
                  _buildMenuItem(
                    Icons.question_answer_rounded,
                    AppStrings.of(context).faq,
                    'faq',
                  ),
                  _buildMenuItem(
                    Icons.feedback_outlined,
                    AppStrings.of(context).feedback,
                    'feedback',
                  ),
                  const PopupMenuDivider(),
                  // Language Toggle in Menu
                  PopupMenuItem(
                    value: 'language',
                    child: Row(
                      children: [
                        Icon(
                          Icons.language,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? AppTheme.textSecondaryDark
                              : AppTheme.textSecondary,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Text(AppStrings.of(context).language)),
                        Text(
                          Provider.of<LanguageProvider>(
                                context,
                                listen: false,
                              ).isUrdu
                              ? 'اردو'
                              : 'EN',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildMenuItem(
                    Icons.dark_mode_rounded,
                    AppStrings.of(context).darkMode,
                    'darkmode',
                  ),
                  const PopupMenuDivider(),
                  _buildMenuItem(
                    Icons.logout_rounded,
                    AppStrings.of(context).logout,
                    'logout',
                    isDestructive: true,
                  ),
                ];
              } catch (e) {
                print('DEBUG: Error building menu items: $e');
                return [
                  PopupMenuItem(
                    value: 'error',
                    enabled: false,
                    child: Text('Error: $e'),
                  ),
                  const PopupMenuItem(
                    value: 'logout',
                    child: Row(
                      children: [
                        Icon(Icons.logout, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Logout (Fallback)'),
                      ],
                    ),
                  ),
                ];
              }
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // User Greeting + status badges (verified, zakat-eligible)
              Consumer<AuthProvider>(
                builder: (context, authProvider, child) {
                  final user = authProvider.user;
                  final userName = user?.displayName ?? 'User';
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${AppStrings.of(context).welcomeBack}, $userName!',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: textPrimary,
                        ),
                      ),
                      if (user != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              if (user.isVerified)
                                _StatusBadge(
                                  label: 'Verified',
                                  icon: Icons.verified_rounded,
                                  color: Colors.blue,
                                ),
                              if (user.zakatEligible)
                                _StatusBadge(
                                  label: 'Zakat Eligible',
                                  icon: Icons.stars_rounded,
                                  color: const Color(0xFFB8860B),
                                ),
                              if (!user.zakatEligible &&
                                  user.zakatApplicationStatus == 'pending')
                                _StatusBadge(
                                  label: 'Zakat: Pending',
                                  icon: Icons.hourglass_top_rounded,
                                  color: Colors.orange,
                                ),
                            ],
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),
              // Hero Header with Glow Effect
              Center(
                child: Column(
                  children: [
                    // Animated Logo Container with Enhanced Glow
                    Container(
                      width: 110,
                      height: 110,
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          // Primary glow
                          BoxShadow(
                            color: AppTheme.primaryColor.withValues(alpha: 0.4),
                            blurRadius: 30,
                            spreadRadius: 2,
                            offset: const Offset(0, 8),
                          ),
                          // Secondary ambient glow
                          BoxShadow(
                            color: AppTheme.primaryColor.withValues(alpha: 0.2),
                            blurRadius: 60,
                            spreadRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.volunteer_activism_rounded,
                        size: 52,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 28),
                    // App Name with gradient-like text effect
                    ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [Color(0xFF1E293B), Color(0xFF475569)],
                      ).createShader(bounds),
                      child: Text(
                        AppStrings.of(context).khidmat,
                        style: TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                          color: isDark ? textPrimary : Colors.white,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Tagline with accent color
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        AppStrings.of(context).appTagline,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primaryColor,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Connecting hearts with respect',
                      style: TextStyle(fontSize: 13, color: textMuted),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 48),

              // Live community-impact stats (real Firestore counts)
              const LiveImpactStats(),
              const SizedBox(height: 32),

              // Action Cards - Role Based
              Consumer<AuthProvider>(
                builder: (context, authProvider, child) {
                  final userRole =
                      authProvider.user?.role ?? UserRole.recipient;
                  final isRecipient = userRole == UserRole.recipient;
                  final isDonor = userRole == UserRole.donor;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.of(context).quickActions,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Recipient: Request Aid Card
                      if (isRecipient) ...[
                        _buildActionCard(
                          context: context,
                          icon: Icons.add_circle_rounded,
                          title: AppStrings.of(context).createRequest,
                          subtitle: AppStrings.of(context).createRequestDesc,
                          color: AppTheme.primaryColor,
                          onTap: () {
                            final user = authProvider.user;
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => CreateRequestScreen(
                                  recipientId: user?.id ?? 'unknown',
                                  lastAidReceivedDate:
                                      user?.lastAidReceivedDate,
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                        _buildActionCard(
                          context: context,
                          icon: Icons.list_alt_rounded,
                          title: AppStrings.of(context).myRequests,
                          subtitle: AppStrings.of(context).myRequestsDesc,
                          color: const Color(0xFF2196F3),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const MyRequestsScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                        _buildActionCard(
                          context: context,
                          icon: Icons.stars_rounded,
                          title: 'Zakat Eligibility',
                          subtitle: authProvider.user?.zakatEligible == true
                              ? 'You are approved as Zakat-eligible'
                              : authProvider.user?.zakatApplicationStatus ==
                                      'pending'
                                  ? 'Application pending admin review'
                                  : 'Apply to be marked Zakat-eligible',
                          color: const Color(0xFFB8860B),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const ZakatApplicationScreen(),
                              ),
                            ).then((_) {
                              context.read<AuthProvider>().refreshUser();
                            });
                          },
                        ),
                        const SizedBox(height: 16),
                        _buildActionCard(
                          context: context,
                          icon: Icons.bloodtype_rounded,
                          title: AppStrings.of(context).bloodBank,
                          subtitle: AppStrings.of(context).bloodBankDesc,
                          color: const Color(0xFFE53935),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const BloodBankHubScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                        // My Chats for Recipient
                        Consumer<ChatProvider>(
                          builder: (context, chatProvider, _) {
                            final userId = authProvider.user?.id ?? '';
                            final unreadCount = chatProvider
                                .getTotalUnreadCount(userId);

                            return _buildActionCard(
                              context: context,
                              icon: Icons.chat_rounded,
                              title: AppStrings.of(context).messages,
                              subtitle: AppStrings.of(context).messagesDesc,
                              color: const Color(0xFF9C27B0),
                              badgeCount: unreadCount,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const ChatsListScreen(),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ],

                      // Donor: Donate Card
                      if (isDonor) ...[
                        _buildActionCard(
                          context: context,
                          icon: Icons.volunteer_activism_rounded,
                          title: AppStrings.of(context).browseRequests,
                          subtitle: AppStrings.of(context).browseRequestsDesc,
                          color: const Color(0xFFFF9800),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const BrowseRequestsScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                        _buildActionCard(
                          context: context,
                          icon: Icons.calculate_rounded,
                          title: AppStrings.of(context).zakatCalculator,
                          subtitle: AppStrings.of(context).zakatCalculatorDesc,
                          color: const Color(0xFFB8860B),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const ZakatCalculatorScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                        _buildActionCard(
                          context: context,
                          icon: Icons.history_rounded,
                          title: AppStrings.of(context).myDonations,
                          subtitle: AppStrings.of(context).myDonationsDesc,
                          color: const Color(0xFF4CAF50),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const MyDonationsScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                        _buildActionCard(
                          context: context,
                          icon: Icons.bloodtype_rounded,
                          title: AppStrings.of(context).bloodBank,
                          subtitle: AppStrings.of(context).bloodBankDesc,
                          color: const Color(0xFFE53935),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const BloodBankHubScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                        _buildActionCard(
                          context: context,
                          icon: Icons.map_rounded,
                          title: AppStrings.of(context).mapView,
                          subtitle: AppStrings.of(context).mapViewDesc,
                          color: const Color(0xFF00897B),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const RequestMapScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                        // My Chats for Donor
                        Consumer<ChatProvider>(
                          builder: (context, chatProvider, _) {
                            final userId = authProvider.user?.id ?? '';
                            final unreadCount = chatProvider
                                .getTotalUnreadCount(userId);

                            return _buildActionCard(
                              context: context,
                              icon: Icons.chat_rounded,
                              title: AppStrings.of(context).messages,
                              subtitle: AppStrings.of(context).messagesDesc,
                              color: const Color(0xFF9C27B0),
                              badgeCount: unreadCount,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const ChatsListScreen(),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ],
                    ],
                  );
                },
              ),

              const SizedBox(height: 32),

              // Info Banner removed
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
    int? badgeCount,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardColor = isDark ? AppTheme.cardBackgroundDark : Colors.white;
    final textPrimary = isDark
        ? AppTheme.textPrimaryDark
        : AppTheme.textPrimary;
    final textSecondary = isDark
        ? AppTheme.textSecondaryDark
        : AppTheme.textSecondary;
    final textMuted = isDark ? AppTheme.textMutedDark : AppTheme.textMuted;

    return GestureDetector(
      onTap: () {
        HapticUtils.lightImpact();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.06)
                : Colors.black.withValues(alpha: 0.04),
            width: 1,
          ),
          boxShadow: [
            // Primary shadow
            BoxShadow(
              color: isDark
                  ? Colors.black.withValues(alpha: 0.4)
                  : color.withValues(alpha: 0.08),
              blurRadius: 24,
              spreadRadius: 0,
              offset: const Offset(0, 8),
            ),
            // Ambient light shadow
            if (!isDark)
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: Row(
          children: [
            // Icon with gradient background
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    color.withValues(alpha: 0.15),
                    color.withValues(alpha: 0.25),
                  ],
                ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: color.withValues(alpha: 0.2),
                  width: 1,
                ),
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Center(child: Icon(icon, color: color, size: 26)),
                  if (badgeCount != null && badgeCount > 0)
                    Positioned(
                      top: -6,
                      right: -6,
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFF6B6B), Color(0xFFEE5A5A)],
                          ),
                          shape: BoxShape.circle,
                          border: Border.all(color: cardColor, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.red.withValues(alpha: 0.3),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 18,
                          minHeight: 18,
                        ),
                        child: Text(
                          badgeCount > 9 ? '9+' : badgeCount.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: textPrimary,
                      letterSpacing: 0.2,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12, color: textSecondary),
                  ),
                ],
              ),
            ),
            // Arrow with subtle background
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.05)
                    : Colors.black.withValues(alpha: 0.03),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.arrow_forward_ios_rounded,
                color: textMuted,
                size: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  PopupMenuItem<String> _buildMenuItem(
    IconData icon,
    String title,
    String value, {
    bool isDestructive = false,
  }) {
    return PopupMenuItem<String>(
      value: value,
      child: Builder(
        builder: (context) {
          final theme = Theme.of(context);
          final isDark = theme.brightness == Brightness.dark;
          final textColor = isDark
              ? AppTheme.textPrimaryDark
              : AppTheme.textPrimary;
          final iconColor = isDark
              ? AppTheme.textSecondaryDark
              : AppTheme.textSecondary;

          return Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: isDestructive ? Colors.red : iconColor,
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  color: isDestructive ? Colors.red : textColor,
                  fontWeight: isDestructive
                      ? FontWeight.w600
                      : FontWeight.normal,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showShareDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.share_rounded, color: AppTheme.primaryColor),
            const SizedBox(width: 12),
            const Text('Share Khidmat'),
          ],
        ),
        content: const Text(
          'Share this app with friends and family to help more people in need.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Share.share(
                'Check out Khidmat - the app that connects donors with those in need while preserving dignity. Download now to help or get help! 🤝\n\n#Khidmat #DignifiedDonations',
                subject: 'Khidmat - Dignified Donations App',
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
            ),
            child: const Text('Share'),
          ),
        ],
      ),
    );
  }

  void _showHelpCenter(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.help_outline_rounded, color: AppTheme.primaryColor),
            const SizedBox(width: 12),
            const Text('Help Center'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Need assistance? We\'re here to help!'),
            const SizedBox(height: 16),
            _buildHelpItem(Icons.email_outlined, 'Email: support@khidmat.pk'),
            const SizedBox(height: 8),
            _buildHelpItem(Icons.phone_outlined, 'Phone: 0800-KHIDMAT'),
            const SizedBox(height: 8),
            _buildHelpItem(Icons.access_time_rounded, 'Available 24/7'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildHelpItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppTheme.textSecondary),
        const SizedBox(width: 8),
        Text(text, style: TextStyle(color: AppTheme.textSecondary)),
      ],
    );
  }

  void _showFAQ(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.question_answer_rounded, color: AppTheme.primaryColor),
            const SizedBox(width: 12),
            const Text('FAQ'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildFAQItem(
                'How does Khidmat work?',
                'Recipients post requests for help, and donors can browse and fulfill them anonymously.',
              ),
              const SizedBox(height: 16),
              _buildFAQItem(
                'Is my identity protected?',
                'Yes! All interactions are anonymous to preserve dignity.',
              ),
              const SizedBox(height: 16),
              _buildFAQItem(
                'How often can I request aid?',
                'Recipients can request aid once every 4 months.',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildFAQItem(String question, String answer) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(question, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text(
          answer,
          style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
        ),
      ],
    );
  }

  void _showFeedback(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.feedback_outlined, color: AppTheme.primaryColor),
            const SizedBox(width: 12),
            const Text('Feedback'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('How was your experience with Khidmat?'),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildFeedbackEmoji('😞', 'Poor'),
                _buildFeedbackEmoji('😐', 'Okay'),
                _buildFeedbackEmoji('😊', 'Good'),
                _buildFeedbackEmoji('😍', 'Great'),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedbackEmoji(String emoji, String label) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 32)),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 12, color: AppTheme.textMuted)),
      ],
    );
  }
}

/// Small pill shown on the home screen to surface user state — admin-verified
/// (`isVerified`), Zakat-eligible (`zakatEligible`), or Zakat-pending.
class _StatusBadge extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;

  const _StatusBadge({
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
