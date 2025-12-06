// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:font_awesome_flutter/font_awesome_flutter.dart';
// import 'package:gap/gap.dart';
// import 'package:idzo_lite/app/core/utils/app_colors.dart';
// import 'package:idzo_lite/app/screens/auth/view/legacy_login_scrn.dart';
// import 'package:idzo_lite/app/screens/auth/view/register_screen.dart';
// import 'package:idzo_lite/app/screens/auth/view_model/login_view_mdl.dart';
// import 'package:idzo_lite/app/core/utils/widgets/appbar_with_title.dart';

// class MainLoginScreen extends ConsumerStatefulWidget {
//   const MainLoginScreen({super.key});

//   @override
//   ConsumerState<ConsumerStatefulWidget> createState() => MainLoginScreenState();
// }

// class MainLoginScreenState extends ConsumerState<MainLoginScreen> {
//   @override
//   Widget build(BuildContext context) {
//     final size = MediaQuery.of(context).size;
//     final theme = Theme.of(context);

//     return Scaffold(
//       appBar: buildAppBar(context, title: ""),
//       backgroundColor: AppColors.mainScaffoldBg,
//       body: Container(
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//             colors: [
//               AppColors.mainScaffoldBg,
//               AppColors.light80,
//             ],
//           ),
//         ),
//         child: SafeArea(
//           child: SingleChildScrollView(
//             padding: const EdgeInsets.symmetric(horizontal: 24.0),
//             child: Column(
//               children: [
//                 // Top spacing
//                 SizedBox(height: size.height * 0.08),

//                 // Logo and Branding Section
//                 Column(
//                   children: [
//                     // Logo with Material 3 styling using custom colors
//                     TweenAnimationBuilder<double>(
//                       tween: Tween(begin: 0.0, end: 1.0),
//                       duration: const Duration(milliseconds: 800),
//                       curve: Curves.elasticOut,
//                       builder: (context, value, child) {
//                         return Transform.scale(
//                           scale: value,
//                           child: Container(
//                             height: 120,
//                             width: 120,
//                             padding: const EdgeInsets.all(16),
//                             decoration: BoxDecoration(
//                               gradient: LinearGradient(
//                                 begin: Alignment.topLeft,
//                                 end: Alignment.bottomRight,
//                                 colors: [
//                                   AppColors.lightBlue,
//                                   AppColors.lightBlue2,
//                                 ],
//                               ),
//                               borderRadius: BorderRadius.circular(32),
//                               boxShadow: [
//                                 BoxShadow(
//                                   color:
//                                       AppColors.primaryColor.withOpacity(0.2),
//                                   blurRadius: 20,
//                                   offset: const Offset(0, 8),
//                                 ),
//                               ],
//                             ),
//                             child: Container(
//                               decoration: BoxDecoration(
//                                 borderRadius: BorderRadius.circular(24),
//                                 image: const DecorationImage(
//                                   image: AssetImage(
//                                       "asset/images/icons/IDZO logo without O.png"),
//                                   fit: BoxFit.cover,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         );
//                       },
//                     ),

//                     const Gap(24),

//                     // App name with custom colors
//                     TweenAnimationBuilder<double>(
//                       tween: Tween(begin: 0.0, end: 1.0),
//                       duration: const Duration(milliseconds: 600),
//                       builder: (context, value, child) {
//                         return Opacity(
//                           opacity: value,
//                           child: Transform.translate(
//                             offset: Offset(0, 30 * (1 - value)),
//                             child: Text(
//                               "IDZO",
//                               style: theme.textTheme.displaySmall?.copyWith(
//                                 fontWeight: FontWeight.bold,
//                                 color: AppColors.primaryColor,
//                                 letterSpacing: 2.0,
//                               ),
//                             ),
//                           ),
//                         );
//                       },
//                     ),

//                     const Gap(8),

//                     // Subtitle with custom colors
//                     TweenAnimationBuilder<double>(
//                       tween: Tween(begin: 0.0, end: 1.0),
//                       duration: const Duration(milliseconds: 700),
//                       builder: (context, value, child) {
//                         return Opacity(
//                           opacity: value,
//                           child: Transform.translate(
//                             offset: Offset(0, 20 * (1 - value)),
//                             child: Text(
//                               "Discover amazing deals and offers",
//                               style: theme.textTheme.bodyLarge?.copyWith(
//                                 color: AppColors.dark50,
//                                 height: 1.4,
//                               ),
//                               textAlign: TextAlign.center,
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                   ],
//                 ),

//                 const Gap(48),

//                 // Login Options Section with animations
//                 TweenAnimationBuilder<double>(
//                   tween: Tween(begin: 0.0, end: 1.0),
//                   duration: const Duration(milliseconds: 500),
//                   builder: (context, value, child) {
//                     return Opacity(
//                       opacity: value,
//                       child: Transform.translate(
//                         offset: Offset(0, 40 * (1 - value)),
//                         child: Column(
//                           children: [
//                             // Google Sign In Button with custom styling
//                             _buildMaterial3SocialButton(
//                               icon: FontAwesomeIcons.google,
//                               iconColor: AppColors.red100,
//                               text: "Continue with Google",
//                               onTap: ref
//                                       .watch(loginViewMdlProvider)
//                                       .googleAuthLoading
//                                   ? () {} // Disable button when loading
//                                   : () async {
//                                       HapticFeedback.lightImpact();
//                                       ref
//                                           .read(loginViewMdlProvider.notifier)
//                                           .signInWithGoogle(context);
//                                     },
//                               backgroundColor: AppColors.light100,
//                               borderColor: AppColors.borderGrey,
//                               textColor: AppColors.blackText,
//                               theme: theme,
//                               isLoading: ref
//                                   .watch(loginViewMdlProvider)
//                                   .googleAuthLoading,
//                             ),

//                             const Gap(16),

//                             // Divider with custom styling
//                             Row(
//                               children: [
//                                 Expanded(
//                                   child: Container(
//                                     height: 1,
//                                     decoration: BoxDecoration(
//                                       gradient: LinearGradient(
//                                         colors: [
//                                           AppColors.borderGrey.withOpacity(0.1),
//                                           AppColors.borderGrey,
//                                           AppColors.borderGrey.withOpacity(0.1),
//                                         ],
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                                 Padding(
//                                   padding: const EdgeInsets.symmetric(
//                                       horizontal: 16),
//                                   child: Container(
//                                     padding: const EdgeInsets.symmetric(
//                                         horizontal: 12, vertical: 4),
//                                     decoration: BoxDecoration(
//                                       color: AppColors.light40,
//                                       borderRadius: BorderRadius.circular(12),
//                                     ),
//                                     child: Text(
//                                       "Or",
//                                       style:
//                                           theme.textTheme.bodyMedium?.copyWith(
//                                         color: AppColors.dark50,
//                                         fontWeight: FontWeight.w500,
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                                 Expanded(
//                                   child: Container(
//                                     height: 1,
//                                     decoration: BoxDecoration(
//                                       gradient: LinearGradient(
//                                         colors: [
//                                           AppColors.borderGrey.withOpacity(0.1),
//                                           AppColors.borderGrey,
//                                           AppColors.borderGrey.withOpacity(0.1),
//                                         ],
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),

//                             const Gap(16),

//                             // Email Sign Up Button with custom styling
//                             _buildMaterial3SocialButton(
//                               icon: Icons.email_outlined,
//                               iconColor: AppColors.primaryColor,
//                               text: "Continue with Email",
//                               onTap: () {
//                                 HapticFeedback.lightImpact();
//                                 Navigator.of(context).push(
//                                   MaterialPageRoute(
//                                     builder: (context) =>
//                                         const RegisterScreen(),
//                                   ),
//                                 );
//                               },
//                               backgroundColor: AppColors.lightBlue,
//                               borderColor:
//                                   AppColors.primaryColor.withOpacity(0.3),
//                               textColor: AppColors.primaryColor,
//                               theme: theme,
//                             ),

//                             const Gap(32),

//                             // Already have account section with custom styling
//                             Column(
//                               children: [
//                                 Text(
//                                   "Already have an account?",
//                                   style: theme.textTheme.bodyMedium?.copyWith(
//                                     color: AppColors.dark50,
//                                     fontWeight: FontWeight.w500,
//                                   ),
//                                 ),

//                                 const Gap(16),

//                                 // Material 3 Text Button with custom colors
//                                 Container(
//                                   width: double.infinity,
//                                   height: 56,
//                                   decoration: BoxDecoration(
//                                     borderRadius: BorderRadius.circular(16),
//                                     boxShadow: [
//                                       BoxShadow(
//                                         color: AppColors.primaryColor
//                                             .withOpacity(0.1),
//                                         blurRadius: 8,
//                                         offset: const Offset(0, 2),
//                                       ),
//                                     ],
//                                   ),
//                                   child: TextButton(
//                                     onPressed: () {
//                                       HapticFeedback.mediumImpact();
//                                       Navigator.of(context).push(
//                                         MaterialPageRoute(
//                                           builder: (context) =>
//                                               const ScreenLegacyLogin(),
//                                         ),
//                                       );
//                                     },
//                                     style: TextButton.styleFrom(
//                                       foregroundColor: AppColors.light100,
//                                       backgroundColor: AppColors.primaryColor,
//                                       shape: RoundedRectangleBorder(
//                                         borderRadius: BorderRadius.circular(16),
//                                       ),
//                                     ),
//                                     child: Row(
//                                       mainAxisAlignment:
//                                           MainAxisAlignment.center,
//                                       children: [
//                                         Icon(
//                                           Icons.login_rounded,
//                                           size: 20,
//                                           color: AppColors.light100,
//                                         ),
//                                         const Gap(8),
//                                         Text(
//                                           "Sign In",
//                                           style: theme.textTheme.labelLarge
//                                               ?.copyWith(
//                                             fontWeight: FontWeight.w600,
//                                             color: AppColors.light100,
//                                             fontSize: 16,
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ],
//                         ),
//                       ),
//                     );
//                   },
//                 ),

//                 const Gap(40),

//                 // Terms and Privacy Section with custom colors
//                 TweenAnimationBuilder<double>(
//                   tween: Tween(begin: 0.0, end: 1.0),
//                   duration: const Duration(milliseconds: 800),
//                   builder: (context, value, child) {
//                     return Opacity(
//                       opacity: value,
//                       child: Padding(
//                         padding: const EdgeInsets.symmetric(horizontal: 20),
//                         child: Container(
//                           padding: const EdgeInsets.all(16),
//                           decoration: BoxDecoration(
//                             color: AppColors.light40.withOpacity(0.5),
//                             borderRadius: BorderRadius.circular(12),
//                             border: Border.all(
//                               color: AppColors.borderGrey.withOpacity(0.5),
//                             ),
//                           ),
//                           child: Text(
//                             "By continuing, you agree to our Terms of Service and Privacy Policy",
//                             style: theme.textTheme.bodySmall?.copyWith(
//                               color: AppColors.dark50,
//                               height: 1.4,
//                               fontWeight: FontWeight.w400,
//                             ),
//                             textAlign: TextAlign.center,
//                           ),
//                         ),
//                       ),
//                     );
//                   },
//                 ),

//                 const Gap(24),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildMaterial3SocialButton({
//     required IconData icon,
//     required Color iconColor,
//     required String text,
//     required VoidCallback onTap,
//     required Color backgroundColor,
//     required Color borderColor,
//     required Color textColor,
//     required ThemeData theme,
//     bool isLoading = false,
//   }) {
//     return Container(
//       width: double.infinity,
//       height: 56,
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.primaryColor.withOpacity(0.08),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: OutlinedButton(
//         onPressed: onTap,
//         style: OutlinedButton.styleFrom(
//           foregroundColor: textColor,
//           backgroundColor: backgroundColor,
//           side: BorderSide(
//             color: borderColor,
//             width: 1.5,
//           ),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(16),
//           ),
//           padding: const EdgeInsets.symmetric(horizontal: 20),
//         ),
//         child: isLoading
//             ? Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   SizedBox(
//                     width: 20,
//                     height: 20,
//                     child: CircularProgressIndicator(
//                       strokeWidth: 2,
//                       valueColor: AlwaysStoppedAnimation<Color>(iconColor),
//                     ),
//                   ),
//                   const Gap(12),
//                   Text(
//                     "Signing in...",
//                     style: theme.textTheme.labelLarge?.copyWith(
//                       fontWeight: FontWeight.w600,
//                       color: textColor,
//                     ),
//                   ),
//                 ],
//               )
//             : Row(
//                 children: [
//                   Container(
//                     padding: const EdgeInsets.all(8),
//                     decoration: BoxDecoration(
//                       color: iconColor.withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                     child: Icon(
//                       icon,
//                       color: iconColor,
//                       size: 20,
//                     ),
//                   ),
//                   const Gap(16),
//                   Expanded(
//                     child: Text(
//                       text,
//                       style: theme.textTheme.labelLarge?.copyWith(
//                         fontWeight: FontWeight.w600,
//                         color: textColor,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//       ),
//     );
//   }
// }
