import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_small_elevated_button.dart';
import 'package:idzo_lite/app/core/utils/widgets/custom_elevated_button.dart';
import 'package:idzo_lite/app/screens/auth/view/email_verification_screen.dart';
import 'package:idzo_lite/app/screens/auth/view_model/user_view_mdl.dart';
import 'package:idzo_lite/app/screens/profile/view_model/profile_scrn_view_mdl.dart';
import 'package:idzo_lite/app/core/utils/app_colors.dart';

import 'package:idzo_lite/app/core/utils/widgets/build_text_widget.dart';
import 'package:idzo_lite/app/shared/framework/framework.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    final read = ref.read(profileScrnViewMdlProvider.notifier);
    read.fetchUserDetails(context);
  }

  @override
  Widget build(BuildContext context) {
    final read = ref.read(profileScrnViewMdlProvider.notifier);
    // final watch = ref.watch(profileScrnViewMdlProvider);
    return FrameworkLayout(
      screenApiCall: false,
      resizeToAvoidBottomInset: false,
      bgColor: AppColors.mainScaffoldBg,
      apiCall: () {},
      onRefresh: () {
        read.fetchUserDetails(context);
      },
      customAppBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.primaryColor,
        title: const BuildTextWidget(
          "Profile",
          color: AppColors.light100,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
        centerTitle: true,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: IconButton(
              onPressed: () {
                _showEditProfileDialog(context);
              },
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.edit_outlined,
                  color: AppColors.light100,
                  size: 20,
                ),
              ),
            ),
          )
        ],
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.arrow_back_ios_new,
              color: AppColors.light100,
              size: 18,
            ),
          ),
        ),
      ),
      body: (s, p) {
        final userWatch = ref.watch(profileScrnViewMdlProvider);
        return SingleChildScrollView(
          child: Column(
            children: [
              _userProfileHeader(),
              const Gap(24),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _buildModernProfileTile(
                      title: "Username",
                      subtitle:
                          userWatch.profileRes?.data!.data!.user!.username ??
                              "N/A",
                      icon: FontAwesomeIcons.user,
                      isFirst: true,
                    ),
                    _buildDivider(),
                    _buildModernProfileTile(
                      title: "Phone Number",
                      subtitle: userWatch.profileRes?.data!.data!.user!.phone ??
                          "N/A",
                      icon: FontAwesomeIcons.phone,
                      onTap: () =>
                          _showEditProfileDialog(context, field: 'phone'),
                      showEditIcon: true,
                    ),
                    _buildDivider(),
                    _buildModernProfileTile(
                        title: "Email Address",
                        subtitle:
                            userWatch.profileRes?.data!.data!.user!.email ??
                                "N/A",
                        icon: FontAwesomeIcons.envelope,
                        trailing: (userWatch.profileRes?.data!.data!.user!
                                    .emailVerification ==
                                "verified")
                            ? Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.lightGreen,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const BuildTextWidget(
                                  "Verified",
                                  color: AppColors.green,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              )
                            : CustomElevatedButton(
                                onPressed: () {
                                  // ref
                                  //     .read(userViewMdlProvider.notifier)
                                  //     .sendEmailVerification(context);
                                  Navigator.of(context).push(MaterialPageRoute(
                                      builder: (context) =>
                                          const EmailVerificationScreen()));
                                },
                                text: "Verify",
                              )),
                    _buildDivider(),
                    _buildModernProfileTile(
                      title: "PAN Verification",
                      subtitle:
                          userWatch.profileRes?.data!.data!.user!.buyerPan ==
                                  'verified'
                              ? "Verified"
                              : "Not Verified",
                      icon: FontAwesomeIcons.idCard,
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: userWatch
                                      .profileRes?.data!.data!.user!.buyerPan ==
                                  'verified'
                              ? AppColors.lightGreen
                              : AppColors.infoYellow,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: BuildTextWidget(
                          userWatch.profileRes?.data!.data!.user!.buyerPan ==
                                  'verified'
                              ? "Verified"
                              : "Pending",
                          color: userWatch
                                      .profileRes?.data!.data!.user!.buyerPan ==
                                  'verified'
                              ? AppColors.green
                              : Colors.orange.shade700,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      isLast: true,
                    ),
                  ],
                ),
              ),
              const Gap(24),
              _buildStatsCard(),
              const Gap(32),
            ],
          ),
        );
      },
    );
  }

  // Edit Profile Dialog
  void _showEditProfileDialog(BuildContext context, {String? field}) {
    final userWatch = ref.read(profileScrnViewMdlProvider);
    final _formKey = GlobalKey<FormState>();
    final firstNameController = TextEditingController(
      text:
          '${userWatch.profileRes?.data?.data?.user?.firstName ?? ''} ${userWatch.profileRes?.data?.data?.user?.lastName ?? ''}'
              .trim(),
    );
    final lastNameController = TextEditingController(
      text: userWatch.profileRes?.data?.data?.user?.lastName ?? '',
    );
    final phoneController = TextEditingController(
      text: userWatch.profileRes?.data?.data?.user?.phone ?? '',
    );

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          contentPadding: EdgeInsets.zero,
          content: Consumer(builder: (context1, refrence, child) {
            final read = refrence.read(profileScrnViewMdlProvider.notifier);
            final watch = refrence.watch(profileScrnViewMdlProvider);
            return Container(
              width: MediaQuery.of(context1).size.width * 0.9,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: const BoxDecoration(
                      color: AppColors.primaryColor,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.edit_outlined,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const Gap(12),
                        const BuildTextWidget(
                          "Edit Profile",
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: () => Navigator.of(context1).pop(),
                          icon: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.close,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Form Content
                  Form(
                    key: _formKey,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildDialogTextField(
                            controller: firstNameController,
                            label: "Name",
                            icon: Icons.person_outline,
                            validator: (value) =>
                                _validateName(value, 'firstName'),
                          ),
                          const Gap(16),
                          _buildDialogTextField(
                            controller: lastNameController,
                            label: "Last Name",
                            icon: Icons.person_outline,
                            validator: (value) =>
                                _validateName(value, 'Last name'),
                          ),
                          const Gap(16),
                          _buildDialogTextField(
                            controller: phoneController,
                            label: "Phone Number",
                            icon: Icons.phone_outlined,
                            keyboardType: TextInputType.phone,
                            validator: _validatePhone,
                          ),
                          const Gap(24),
                          // Action Buttons
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  height: 48,
                                  child: OutlinedButton(
                                    onPressed: () =>
                                        Navigator.of(context1).pop(),
                                    style: OutlinedButton.styleFrom(
                                      side: BorderSide(
                                          color: Colors.grey.shade300),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: const BuildTextWidget(
                                      "Cancel",
                                      color: AppColors.grey40,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                              const Gap(12),
                              Expanded(
                                child: Container(
                                    height: 48,
                                    child: CustomElevatedButton(
                                        text: "Update",
                                        isLoading: watch.userDetailsUpdating,
                                        onPressed: () {
                                          FocusScope.of(context1).unfocus();
                                          if (_formKey.currentState!
                                              .validate()) {
                                            // Handle update logic here
                                            read.updateUserDetails(context1,
                                                firstName: firstNameController
                                                    .text
                                                    .trim(),
                                                lastName: lastNameController
                                                    .text
                                                    .trim(),
                                                phone: phoneController.text
                                                    .trim(), onSuccess: () {
                                              phoneController.clear();
                                              firstNameController.clear();
                                            });
                                          }
                                        })),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildDialogTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BuildTextWidget(
          label,
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: AppColors.dark75,
        ),
        const Gap(8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          validator: validator,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          decoration: InputDecoration(
            prefixIcon: Icon(
              icon,
              color: AppColors.primaryColor,
              size: 20,
            ),
            filled: true,
            fillColor: AppColors.light40,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: AppColors.primaryColor, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.red, width: 1),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.red, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            hintText: "Enter $label",
            hintStyle: TextStyle(
              color: Colors.grey.shade500,
              fontSize: 14,
            ),
            errorStyle: const TextStyle(
              color: Colors.red,
              fontSize: 12,
              height: 1.2,
            ),
          ),
        ),
      ],
    );
  }

  // Validation helper methods
  String? _validateName(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    if (value.trim().length < 2) {
      return '$fieldName must be at least 2 characters';
    }
    if (value.trim().length > 50) {
      return '$fieldName must be at most 50 characters';
    }
    if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value.trim())) {
      return '$fieldName can only contain letters and spaces';
    }
    return null;
  }

  String? _validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required';
    }
    // Remove spaces and special characters for validation
    final cleanPhone = value.replaceAll(RegExp(r'[\s\-\(\)\+]'), '');
    if (cleanPhone.length != 10) {
      return 'Phone number must be exactly 10 digits';
    }
    if (!RegExp(r'^[0-9]+$').hasMatch(cleanPhone)) {
      return 'Phone number can only contain digits';
    }
    return null;
  }

  Widget _buildModernProfileTile({
    VoidCallback? onTap,
    required String title,
    required String subtitle,
    required IconData icon,
    Widget? trailing,
    bool showEditIcon = false,
    bool isFirst = false,
    bool isLast = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(isFirst ? 16 : 0),
          topRight: Radius.circular(isFirst ? 16 : 0),
          bottomLeft: Radius.circular(isLast ? 16 : 0),
          bottomRight: Radius.circular(isLast ? 16 : 0),
        ),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.lightBlue,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: AppColors.primaryColor,
            size: 20,
          ),
        ),
        title: BuildTextWidget(
          title,
          color: AppColors.grey40,
          fontSize: 12,
          fontWeight: FontWeight.w400,
          textAlign: TextAlign.start,
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: BuildTextWidget(
            subtitle,
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: AppColors.dark100,
            textAlign: TextAlign.start,
          ),
        ),
        trailing: trailing ??
            (showEditIcon
                ? Icon(
                    Icons.edit_outlined,
                    color: AppColors.primaryColor,
                    size: 18,
                  )
                : null),
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      height: 1,
      color: Colors.grey.shade100,
    );
  }

  Widget _buildStatsCard() {
    final userWatch = ref.watch(profileScrnViewMdlProvider);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.lightGreen,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_outlined,
                  color: AppColors.green,
                  size: 24,
                ),
              ),
              const Gap(12),
              const BuildTextWidget(
                "Earnings Summary",
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.dark100,
              ),
            ],
          ),
          const Gap(16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.lightBlue,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.currency_rupee,
                  color: AppColors.primaryColor,
                  size: 24,
                ),
                const Gap(8),
                BuildTextWidget(
                  "${userWatch.profileRes?.data!.data!.user!.totalEarnings ?? '0'}",
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryColor,
                ),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const BuildTextWidget(
                    "Total",
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Container _userProfileHeader() {
    final userWatch = ref.watch(profileScrnViewMdlProvider);

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.primaryColor,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      width: double.infinity,
      child: Column(
        children: [
          const Gap(16),
          Stack(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(60),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(56),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: SvgPicture.asset(
                    "asset/images/icons/profile_icon.svg",
                    height: 80,
                    width: 80,
                    colorFilter: const ColorFilter.mode(
                      AppColors.primaryColor,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.green,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(
                    Icons.verified,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
            ],
          ),
          const Gap(16),
          BuildTextWidget(
            "${userWatch.profileRes?.data!.data!.user!.firstName ?? ''} ${userWatch.profileRes?.data!.data!.user!.lastName ?? ''}"
                .trim(),
            color: AppColors.light100,
            fontSize: 22,
            fontWeight: FontWeight.w600,
          ),
          const Gap(8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: BuildTextWidget(
              "@${userWatch.profileRes?.data!.data!.user!.username ?? 'username'}",
              color: AppColors.light100,
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
          ),
          const Gap(24),
        ],
      ),
    );
  }
}
