import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:idzo_lite/app/notification/notification_helper.dart';
import 'package:idzo_lite/app/screens/auth/view_model/splash_view_mdl.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _scaleController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    // Initialize animation controllers
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    // Create animations
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));

    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _scaleController,
      curve: Curves.elasticOut,
    ));

    // Start animations
    _startAnimations();

    // Fetch user details instead of hardcoded delay
    _fetchUserDetails();
  }

  void _startAnimations() {
    _fadeController.forward();
    Future.delayed(const Duration(milliseconds: 300), () {
      _scaleController.forward();
    });
  }

  void _fetchUserDetails() {
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        ref.read(splashViewMdlProvider.notifier).fetchUserDetails(
              context,
              onSuccessLogged: () {},
              onSuccessNotLogged: () {},
            );
      }
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final splashState = ref.watch(splashViewMdlProvider);

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              colorScheme.surface,
              colorScheme.surfaceContainerLowest,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Main content
              Expanded(
                child: Center(
                  child: AnimatedBuilder(
                    animation:
                        Listenable.merge([_fadeAnimation, _scaleAnimation]),
                    builder: (context, child) {
                      return FadeTransition(
                        opacity: _fadeAnimation,
                        child: Transform.scale(
                          scale: _scaleAnimation.value,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Logo container with Material 3 styling
                              Container(
                                width: 120,
                                height: 120,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(24),
                                  color: colorScheme.primaryContainer,
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          colorScheme.shadow.withOpacity(0.1),
                                      blurRadius: 20,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                padding: const EdgeInsets.all(20),
                                child: Image.asset(
                                  'asset/images/icons/IDZO logo without O.png',
                                  fit: BoxFit.contain,
                                ),
                              ),

                              const SizedBox(height: 32),

                              // App name
                              Text(
                                'IDZO',
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  color: colorScheme.onSurface,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1.2,
                                ),
                              ),

                              const SizedBox(height: 8),

                              // Tagline
                              Text(
                                'SHARE YOUR OFFERS',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              // Bottom section with loading indicator or error
              Padding(
                padding: const EdgeInsets.only(bottom: 48),
                child: _buildBottomSection(splashState, theme, colorScheme),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomSection(
    dynamic splashState,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    // If no user response yet, show loading
    if (splashState.userResponse == null) {
      return Column(
        children: [
          // Loading indicator
          SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              valueColor: AlwaysStoppedAnimation<Color>(
                colorScheme.primary,
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Loading text
          Text(
            'Loading...',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      );
    }

    // If user response failed, show error with reload button
    if (splashState.userResponse?.isSuccessful == false) {
      return Column(
        children: [
          // Error icon
          Icon(
            Icons.error_outline,
            size: 32,
            color: colorScheme.error,
          ),

          const SizedBox(height: 16),

          // Error title
          Text(
            'Error Fetching User Details',
            style: theme.textTheme.titleMedium?.copyWith(
              color: colorScheme.error,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 8),

          // Error message
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              splashState.userResponse?.message ??
                  'An unexpected error occurred',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ),

          const SizedBox(height: 24),

          // Reload button
          FilledButton.icon(
            onPressed: () {
              // Reset state to show loading again
              ref.read(splashViewMdlProvider.notifier).resetState();
              _fetchUserDetails();
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Reload'),
            style: FilledButton.styleFrom(
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 12,
              ),
            ),
          ),
        ],
      );
    }

    // If successful, continue showing loading (navigation happens in view model)
    return Column(
      children: [
        // Loading indicator
        SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            valueColor: AlwaysStoppedAnimation<Color>(
              colorScheme.primary,
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Loading text
        Text(
          'Loading...',
          style: theme.textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
