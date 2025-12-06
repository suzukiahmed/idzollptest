// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
// import 'package:idzo/framework/frameworklayout.dart';
// import 'package:idzo/screens/leaderboard/controller/leaderboard_controller.dart';
// import 'package:provider/provider.dart';

// import '../model/leaderboard_res_mdl.dart';

// class LeaderboardScreen extends StatefulWidget {
//   const LeaderboardScreen({super.key});

//   @override
//   State<LeaderboardScreen> createState() => _LeaderboardScreenState();
// }

// class _LeaderboardScreenState extends State<LeaderboardScreen> {
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       // Provider.of<LeaderboardController>(context, listen: false)
//       //     .fetchLeaderboard();
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Consumer<LeaderboardController>(
//       builder: (context, controller, child) {
//         return FrameworkLayout(
//           showAppbar: false,
//           onRefresh: () {
//             return controller.fetchLeaderboard();
//           },
//           apiData: controller.leaderboardResponse,
//           body: (s, p) {
//             if (controller.leaderboardResponse?.data == null) {
//               return const SizedBox();
//             }
//             return LeaderboardContent(
//               leaderboardData: controller.leaderboardResponse!.data!,
//             );
//           },
//         );
//       },
//     );
//   }
// }

// class LeaderboardContent extends StatelessWidget {
//   final LeaderboardResMdl leaderboardData;

//   const LeaderboardContent({super.key, required this.leaderboardData});

//   @override
//   Widget build(BuildContext context) {
//     return SingleChildScrollView(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Header Section
//           _buildHeaderSection(context),
//           const SizedBox(height: 28),

//           // Period Info
//           if (leaderboardData.periodStart != null &&
//               leaderboardData.periodEnd != null)
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 20),
//               child: _buildPeriodInfo(),
//             ),

//           const SizedBox(height: 28),

//           // Current User Record (if not in top rankings)
//           if (leaderboardData.currentUserRecord != null)
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 20),
//               child: _buildCurrentUserRecord(),
//             ),

//           if (leaderboardData.currentUserRecord != null)
//             const SizedBox(height: 28),

//           // Top 3 Featured Section
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 20),
//             child: _buildTopThreeSection(),
//           ),

//           const SizedBox(height: 28),

//           // Remaining Leaderboard List
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 20),
//             child: _buildLeaderboardList(),
//           ),

//           const SizedBox(height: 20),
//         ],
//       ),
//     );
//   }

//   Widget _buildHeaderSection(
//     BuildContext context,
//   ) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
//       decoration: BoxDecoration(
//         gradient: const LinearGradient(
//           colors: [Color(0xFF5097d1), Color(0xFF0879B5)],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         borderRadius: const BorderRadius.only(
//           bottomLeft: Radius.circular(32),
//           bottomRight: Radius.circular(32),
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: const Color(0xFF0879B5).withOpacity(0.3),
//             blurRadius: 20,
//             offset: const Offset(0, 10),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               // Back Icon
//               IconButton(
//                 icon: const Icon(Icons.arrow_back_ios_new_rounded,
//                     color: Colors.white, size: 24),
//                 onPressed: () {
//                   GoRouter.of(context).pop();
//                 },
//               ),
//               Container(
//                 padding: const EdgeInsets.all(10),
//                 decoration: BoxDecoration(
//                   color: Colors.white.withOpacity(0.2),
//                   shape: BoxShape.circle,
//                 ),
//                 child: const Icon(
//                   Icons.leaderboard_rounded,
//                   color: Colors.white,
//                   size: 28,
//                 ),
//               ),
//               const SizedBox(width: 12),
//               const Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'Sales Leaderboard',
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontSize: 26,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     Text(
//                       'Compete and climb the ranks',
//                       style: TextStyle(
//                         color: Colors.white70,
//                         fontSize: 13,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 20),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               // Row(
//               //   children: [
//               //     const Icon(
//               //       Icons.people_rounded,
//               //       color: Colors.white70,
//               //       size: 18,
//               //     ),
//               //     const SizedBox(width: 8),
//               //     Text(
//               //       '${leaderboardData.count ?? 0} Participants',
//               //       style: const TextStyle(
//               //         color: Colors.white,
//               //         fontSize: 15,
//               //         fontWeight: FontWeight.w600,
//               //       ),
//               //     ),
//               //   ],
//               // ),
//               SizedBox(),
//               Container(
//                 padding:
//                     const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
//                 decoration: BoxDecoration(
//                   color: Colors.white.withOpacity(0.15),
//                   borderRadius: BorderRadius.circular(20),
//                   border: Border.all(color: Colors.white.withOpacity(0.3)),
//                 ),
//                 child: const Row(
//                   children: [
//                     Icon(Icons.live_tv_rounded, color: Colors.white, size: 14),
//                     SizedBox(width: 6),
//                     Text(
//                       'Live',
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontSize: 12,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildPeriodInfo() {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [
//             const Color(0xFFE8F4F8),
//             const Color(0xFFF0FAFB),
//           ],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(color: const Color(0xFFB3E5FC).withOpacity(0.5)),
//       ),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           const Icon(Icons.calendar_today_rounded,
//               color: Color(0xFF0879B5), size: 18),
//           const SizedBox(width: 10),
//           Text(
//             'Period: ${_formatDate(leaderboardData.periodStart!)} - ${_formatDate(leaderboardData.periodEnd!)}',
//             style: const TextStyle(
//               color: Color(0xFF0879B5),
//               fontSize: 14,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildCurrentUserRecord() {
//     final currentUser = leaderboardData.currentUserRecord!;

//     return Container(
//       padding: const EdgeInsets.all(18),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [
//             const Color(0xFF0879B5).withOpacity(0.1),
//             const Color(0xFF5097d1).withOpacity(0.1),
//           ],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(
//           color: const Color(0xFF0879B5).withOpacity(0.3),
//           width: 2,
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: const Color(0xFF0879B5).withOpacity(0.1),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           // Avatar
//           Container(
//             width: 60,
//             height: 60,
//             decoration: BoxDecoration(
//               gradient: const LinearGradient(
//                 colors: [Color(0xFF0879B5), Color(0xFF5097d1)],
//                 begin: Alignment.topLeft,
//                 end: Alignment.bottomRight,
//               ),
//               shape: BoxShape.circle,
//               boxShadow: [
//                 BoxShadow(
//                   color: const Color(0xFF0879B5).withOpacity(0.3),
//                   blurRadius: 8,
//                   offset: const Offset(0, 3),
//                 ),
//               ],
//             ),
//             child: Center(
//               child: Text(
//                 (currentUser.name ?? 'U')[0].toUpperCase(),
//                 style: const TextStyle(
//                   color: Colors.white,
//                   fontSize: 26,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ),
//           ),
//           const SizedBox(width: 16),

//           // User Info
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   children: [
//                     const Text(
//                       'Your Performance',
//                       style: TextStyle(
//                         color: Color(0xFF666666),
//                         fontSize: 12,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                     const SizedBox(width: 6),
//                     // Container(
//                     //   padding: const EdgeInsets.symmetric(
//                     //       horizontal: 8, vertical: 3),
//                     //   decoration: BoxDecoration(
//                     //     color: const Color(0xFF0879B5),
//                     //     borderRadius: BorderRadius.circular(6),
//                     //   ),
//                     //   child: const Text(
//                     //     'You',
//                     //     style: TextStyle(
//                     //       color: Colors.white,
//                     //       fontSize: 9,
//                     //       fontWeight: FontWeight.bold,
//                     //     ),
//                     //   ),
//                     // ),
//                   ],
//                 ),
//                 const SizedBox(height: 6),
//                 Text(
//                   currentUser.name ?? 'Unknown',
//                   style: const TextStyle(
//                     color: Color(0xFF333333),
//                     fontSize: 14,
//                     fontWeight: FontWeight.bold,
//                   ),
//                   maxLines: 2,
//                   // overflow: TextOverflow.ellipsis,
//                 ),
//                 const SizedBox(height: 4),
//                 Row(
//                   children: [
//                     const Icon(
//                       Icons.shopping_bag_rounded,
//                       color: Color(0xFF0879B5),
//                       size: 14,
//                     ),
//                     const SizedBox(width: 4),
//                     Text(
//                       '${currentUser.ordersCount ?? 0} orders completed',
//                       style: const TextStyle(
//                         color: Color(0xFF999999),
//                         fontSize: 13,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),

//           // Orders Count Badge
//           Container(
//             padding: const EdgeInsets.all(12),
//             decoration: BoxDecoration(
//               color: const Color(0xFF0879B5),
//               borderRadius: BorderRadius.circular(12),
//               boxShadow: [
//                 BoxShadow(
//                   color: const Color(0xFF0879B5).withOpacity(0.3),
//                   blurRadius: 8,
//                   offset: const Offset(0, 3),
//                 ),
//               ],
//             ),
//             child: Column(
//               children: [
//                 Text(
//                   '${currentUser.ordersCount ?? 0}',
//                   style: const TextStyle(
//                     color: Colors.white,
//                     fontSize: 20,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 const Text(
//                   'Orders',
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontSize: 10,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildTopThreeSection() {
//     final data = leaderboardData.data ?? [];
//     if (data.isEmpty) return const SizedBox();

//     final topThree = data.take(3).toList();

//     return Column(
//       children: [
//         // Top 2 in a row
//         if (topThree.length >= 2)
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             crossAxisAlignment: CrossAxisAlignment.end,
//             children: [
//               // Second Place
//               Expanded(
//                 child: _buildTopThreeCard(
//                   rank: 2,
//                   user: topThree[1],
//                   size: 'small',
//                 ),
//               ),
//               const SizedBox(width: 12),
//               // First Place (Taller)
//               Expanded(
//                 child: _buildTopThreeCard(
//                   rank: 1,
//                   user: topThree[0],
//                   size: 'large',
//                 ),
//               ),
//               const SizedBox(width: 12),
//               // Third Place
//               if (topThree.length >= 3)
//                 Expanded(
//                   child: _buildTopThreeCard(
//                     rank: 3,
//                     user: topThree[2],
//                     size: 'small',
//                   ),
//                 ),
//             ],
//           ),
//       ],
//     );
//   }

//   Widget _buildTopThreeCard({
//     required int rank,
//     required LeaderboardRankingItem user,
//     required String size,
//   }) {
//     late Color bgColor, accentColor, textColor;
//     late String medal;

//     switch (rank) {
//       case 1:
//         bgColor = const Color(0xFFFFF8E1);
//         accentColor = const Color(0xFFFFD700);
//         textColor = const Color(0xFFF57F17);
//         medal = '🥇';
//         break;
//       case 2:
//         bgColor = const Color(0xFFF5F5F5);
//         accentColor = const Color(0xFFC0C0C0);
//         textColor = const Color(0xFF616161);
//         medal = '🥈';
//         break;
//       case 3:
//         bgColor = const Color(0xFFFFF3E0);
//         accentColor = const Color(0xFFCD7F32);
//         textColor = const Color(0xFFE65100);
//         medal = '🥉';
//         break;
//       default:
//         bgColor = Colors.white;
//         accentColor = Colors.grey;
//         textColor = Colors.black;
//         medal = '$rank';
//     }

//     bool isCurrentUser = user.own == true;
//     double cardHeight = size == 'large' ? 280 : 242;

//     return Container(
//       height: cardHeight,
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [bgColor, bgColor.withOpacity(0.7)],
//           begin: Alignment.topCenter,
//           end: Alignment.bottomCenter,
//         ),
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(
//           color: accentColor.withOpacity(0.4),
//           width: 2,
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: accentColor.withOpacity(0.15),
//             blurRadius: 15,
//             offset: const Offset(0, 8),
//           ),
//         ],
//       ),
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           // Medal at top
//           Padding(
//             padding: const EdgeInsets.only(top: 12),
//             child: Text(
//               medal,
//               style: const TextStyle(fontSize: 36),
//             ),
//           ),

//           // User info in middle
//           Expanded(
//             child: Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 12),
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   // Avatar/Initial
//                   Container(
//                     width: 56,
//                     height: 56,
//                     decoration: BoxDecoration(
//                       gradient: LinearGradient(
//                         colors: [accentColor, accentColor.withOpacity(0.7)],
//                         begin: Alignment.topLeft,
//                         end: Alignment.bottomRight,
//                       ),
//                       shape: BoxShape.circle,
//                     ),
//                     child: Center(
//                       child: Text(
//                         (user.name ?? 'U')[0].toUpperCase(),
//                         style: TextStyle(
//                           color: Colors.white,
//                           fontSize: 24,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 10),
//                   Text(
//                     user.name ?? 'Unknown',
//                     textAlign: TextAlign.center,
//                     maxLines: 2,
//                     overflow: TextOverflow.ellipsis,
//                     style: TextStyle(
//                       color: textColor,
//                       fontSize: 14,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),

//           // Orders count at bottom
//           Container(
//             width: double.infinity,
//             padding: const EdgeInsets.symmetric(vertical: 12),
//             decoration: BoxDecoration(
//               color: accentColor.withOpacity(0.1),
//               borderRadius: const BorderRadius.only(
//                 bottomLeft: Radius.circular(18),
//                 bottomRight: Radius.circular(18),
//               ),
//               border: Border(
//                 top: BorderSide(
//                   color: accentColor.withOpacity(0.2),
//                   width: 1,
//                 ),
//               ),
//             ),
//             child: Column(
//               children: [
//                 Text(
//                   '${user.ordersCount ?? 0}',
//                   style: TextStyle(
//                     color: accentColor,
//                     fontSize: 18,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 Text(
//                   'Orders',
//                   style: TextStyle(
//                     color: textColor.withOpacity(0.7),
//                     fontSize: 12,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           // Current user badge
//           if (isCurrentUser)
//             Positioned(
//               top: 8,
//               right: 8,
//               child: Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                 decoration: BoxDecoration(
//                   color: const Color(0xFF0879B5),
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: const Text(
//                   'You',
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontSize: 10,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ),
//             ),
//         ],
//       ),
//     );
//   }

//   Widget _buildLeaderboardList() {
//     final data = leaderboardData.data ?? [];
//     if (data.length <= 3) return const SizedBox();

//     final remainingData = data.skip(3).toList();

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Padding(
//           padding: EdgeInsets.only(bottom: 16),
//           child: Text(
//             'More Rankings',
//             style: TextStyle(
//               color: Color(0xFF666666),
//               fontSize: 18,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//         ),
//         ListView.separated(
//           physics: const NeverScrollableScrollPhysics(),
//           shrinkWrap: true,
//           itemCount: remainingData.length,
//           separatorBuilder: (context, index) => const SizedBox(height: 10),
//           itemBuilder: (context, index) {
//             final user = remainingData[index];
//             final isCurrentUser = user.own == true;

//             return _buildLeaderboardItem(
//               rank: index + 4,
//               user: user,
//               isCurrentUser: isCurrentUser,
//             );
//           },
//         ),
//       ],
//     );
//   }

//   Widget _buildLeaderboardItem({
//     required int rank,
//     required LeaderboardRankingItem user,
//     required bool isCurrentUser,
//   }) {
//     return Container(
//       padding: const EdgeInsets.all(14),
//       decoration: BoxDecoration(
//         color: isCurrentUser ? const Color(0xFFF0F7FB) : Colors.white,
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(
//           color: isCurrentUser
//               ? const Color(0xFF0879B5).withOpacity(0.3)
//               : const Color(0xFFE8E8E8),
//           width: isCurrentUser ? 1.5 : 1,
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.03),
//             blurRadius: 6,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           // Rank
//           Container(
//             width: 40,
//             height: 40,
//             decoration: BoxDecoration(
//               color: const Color(0xFF0879B5).withOpacity(0.08),
//               borderRadius: BorderRadius.circular(10),
//               border: Border.all(
//                 color: const Color(0xFF0879B5).withOpacity(0.2),
//               ),
//             ),
//             child: Center(
//               child: Text(
//                 '$rank',
//                 style: const TextStyle(
//                   color: Color(0xFF0879B5),
//                   fontSize: 16,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ),
//           ),
//           const SizedBox(width: 12),

//           // User Info
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   children: [
//                     Expanded(
//                       child: Text(
//                         user.name ?? 'Unknown User',
//                         style: TextStyle(
//                           color: const Color(0xFF333333),
//                           fontSize: 15,
//                           fontWeight:
//                               isCurrentUser ? FontWeight.bold : FontWeight.w600,
//                         ),
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                     ),
//                     if (isCurrentUser)
//                       Container(
//                         padding: const EdgeInsets.symmetric(
//                             horizontal: 8, vertical: 4),
//                         decoration: BoxDecoration(
//                           color: const Color(0xFF0879B5),
//                           borderRadius: BorderRadius.circular(6),
//                         ),
//                         child: const Text(
//                           'You',
//                           style: TextStyle(
//                             color: Colors.white,
//                             fontSize: 10,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                   ],
//                 ),
//                 const SizedBox(height: 2),
//                 Text(
//                   '${user.ordersCount ?? 0} orders',
//                   style: const TextStyle(
//                     color: Color(0xFF999999),
//                     fontSize: 13,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           // Orders Count Badge
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//             decoration: BoxDecoration(
//               color: const Color(0xFF0879B5).withOpacity(0.1),
//               borderRadius: BorderRadius.circular(10),
//               border: Border.all(
//                 color: const Color(0xFF0879B5).withOpacity(0.2),
//               ),
//             ),
//             child: Text(
//               '${user.ordersCount ?? 0}',
//               style: const TextStyle(
//                 color: Color(0xFF0879B5),
//                 fontSize: 14,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   String _formatDate(DateTime date) {
//     return '${date.day}/${date.month}/${date.year}';
//   }
// }
