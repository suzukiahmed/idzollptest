import 'package:dynamic_height_grid_view/dynamic_height_grid_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:idzo_lite/app/core/utils/widgets/buildsnackbar.dart';
import 'package:idzo_lite/app/screens/help/model/contact_us_list_tile_mdl.dart';
import 'package:idzo_lite/app/screens/help/view_mdl/contact_us_view_mdl.dart';
import 'package:idzo_lite/app/core/utils/app_colors.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_selectable_text.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_text_widget.dart';
import 'package:idzo_lite/app/shared/framework/framework.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactUsScrn extends ConsumerStatefulWidget {
  const ContactUsScrn({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _ContactUsScrnState();
}

class _ContactUsScrnState extends ConsumerState<ContactUsScrn>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // Standard phone numbers in E.164 format for proper handling

  @override
  void initState() {
    super.initState();
    final read = ref.read(contactUsViewMdlProvider.notifier);
    read.fetchContactUs();

    // Initialize animation controller
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    // Create fade animation
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeIn,
      ),
    );

    // Start the animation
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _launchUrl(Uri url, {String? fallbackText}) async {
    try {
      if (!await launchUrl(url)) {
        if (fallbackText != null) {
          await Clipboard.setData(ClipboardData(text: fallbackText));
        } else {
          snackbar(context, "Could not open $url",
              snackType: SnackbarType.error);
        }
      }
    } catch (e) {
      snackbar(context, "Error: ${e.toString()}",
          snackType: SnackbarType.error);
    }
  }

  // void _showSnackBar(String message) {
  //   ScaffoldMessenger.of(context).showSnackBar(
  //     SnackBar(
  //       content: Text(message),
  //       behavior: SnackBarBehavior.floating,
  //       width: MediaQuery.of(context).size.width * 0.9,
  //       duration: const Duration(seconds: 2),
  //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
  //     ),
  //   );
  // }

  // Generate contact list data
  @override
  Widget build(BuildContext context) {
    final watch = ref.watch(contactUsViewMdlProvider);
    final read = ref.read(contactUsViewMdlProvider.notifier);
    final width = MediaQuery.of(context).size.width;
    final bool isTablet = width > 600;

    return FrameworkLayout(
      apiData: watch.contactUsRes,
      appbarTitle: "Contact Us",
      scrollableBody: false,
      showAppbar: true,
      apiCall: () {
        read.fetchContactUs();
      },
      body: (s, p) {
        final contacts = watch.contactUsRes!.data;

        final String _deliveryContact = (contacts!['data'].firstWhere(
            (element) => element['id'] == 'delivery_contact'))['value'];
        final String _dealContact = (contacts['data']
            .firstWhere((element) => element['id'] == 'deal_contact'))['value'];
        final String _paymentContact = (contacts['data'].firstWhere(
            (element) => element['id'] == 'payment_contact'))['value'];
        final String _giftContact = (contacts['data'].firstWhere(
            (element) => element['id'] == 'giftcard_coupon_contact'))['value'];
        final String _otherContact1 = (contacts['data'].firstWhere(
            (element) => element['id'] == 'other1_contact'))['value'];
        final String _otherContact2 = (contacts['data'].firstWhere(
            (element) => element['id'] == 'other2_contact'))['value'];
        final String _otherContact3 = (contacts['data'].firstWhere(
            (element) => element['id'] == 'other3_contact'))['value'];
        final String _supportEmail = "support@idzo.in";
        Widget _buildEmailSection() {
          return Container(
            decoration: BoxDecoration(
              color: AppColors.light60,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.blue20,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.mail_outline,
                        color: AppColors.blue100,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: BuildTextWidget(
                        'Email Support',
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: AppColors.blackText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const BuildTextWidget(
                  'For detailed inquiries, feedback, or business proposals',
                  fontSize: 14,
                  color: AppColors.grey40,
                ),
                const SizedBox(height: 20),
                InkWell(
                  onTap: () => _launchUrl(
                    Uri.parse("mailto:$_supportEmail"),
                    fallbackText: _supportEmail,
                  ),
                  borderRadius: BorderRadius.circular(8),
                  child: Ink(
                    decoration: BoxDecoration(
                      color: AppColors.light100,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.borderGrey),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.green20,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.mail,
                            color: AppColors.green100,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 16),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              BuildTextWidget(
                                'Send us an email',
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.dark75,
                              ),
                              SizedBox(height: 4),
                              SelectableText(
                                'support@idzo.in',
                                style: TextStyle(
                                  color: AppColors.green100,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.green20,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.arrow_forward,
                            color: AppColors.green100,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        List<ContactTileListModel> getContactList() {
          return [
            ContactTileListModel(
              title: "Delivery related queries",
              number: _deliveryContact,
              icon: Icons.local_shipping,
              color: AppColors.blue80,
              description:
                  "For tracking orders, delivery issues, and pickup requests",
            ),
            ContactTileListModel(
              title: "Deal related queries",
              number: _dealContact,
              icon: Icons.handshake,
              color: AppColors.green80,
              description:
                  "For offer clarifications, deal availability, and promotions",
            ),
            ContactTileListModel(
              title: "Payment related queries",
              number: _paymentContact,
              icon: Icons.payment,
              color: AppColors.violet80,
              description:
                  "For refunds, payment failures, and transaction issues",
            ),
            ContactTileListModel(
              title: "GiftCard/Coupon related queries",
              number: _giftContact,
              icon: Icons.card_giftcard,
              color: AppColors.yellow80,
              description:
                  "For gift card redemption, coupon issues, and reward points",
            ),
          ];
        }

        final List<ContactTileListModel> contactTileList = getContactList();

        return SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isTablet ? 32.0 : 16.0,
                  vertical: 20.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header section
                    _buildHeaderSection(),
                    const SizedBox(height: 32),

                    // Contact cards
                    _buildContactCardsSection(contactTileList, width),
                    const SizedBox(height: 32),

                    // Email section
                    _buildEmailSection(),
                    const SizedBox(height: 32),

                    // Social Media section
                    _buildSocialMediaSection(),
                    const SizedBox(height: 32),

                    // Support hours section
                    _buildSupportHoursSection(),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeaderSection() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primaryColor, AppColors.blue60],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.contact_support,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const BuildTextWidget(
                      'Contact Support',
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 4),
                    BuildTextWidget(
                      'We\'re here to assist you',
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const BuildTextWidget(
            'Select your preferred contact method below for quick assistance with your queries.',
            fontSize: 14,
            color: Colors.white,
          ),
        ],
      ),
    );
  }

  Widget _buildContactCardsSection(
      List<ContactTileListModel> contactList, double width) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 4.0, bottom: 16.0),
          child: BuildTextWidget(
            'Contact Channels',
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.dark75,
          ),
        ),
        DynamicHeightGridView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount:
                (width / 400).floor() > 0 ? (width / 400).floor() : 1,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            itemCount: contactList.length,
            builder: (context, index) {
              return _buildContactCard(contactList[index]);
            }),
      ],
    );
  }

  Widget _buildContactCard(ContactTileListModel contact) {
    final String formattedNumber = contact.number.replaceFirst('+91', '');

    return Container(
      constraints: const BoxConstraints(maxWidth: 400, minHeight: 140),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: AppColors.borderGrey.withOpacity(0.5)),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with icon
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: contact.color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  contact.icon ?? Icons.phone,
                  color: contact.color,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: BuildTextWidget(
                  contact.title,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.dark75,
                ),
              ),
            ],
          ),

          if (contact.description != null) ...[
            const SizedBox(height: 12),
            BuildTextWidget(
              contact.description!,
              fontSize: 13,
              color: AppColors.grey40,
            ),
          ],

          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 16),

          // Contact number with action buttons
          Row(
            children: [
              Expanded(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                  decoration: BoxDecoration(
                    color: AppColors.light60,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.borderGrey),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.phone,
                        size: 16,
                        color: AppColors.dark75.withOpacity(0.6),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: BuildSelectableText(
                          formattedNumber,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              _buildContactButton(
                icon: FontAwesomeIcons.whatsapp,
                color: AppColors.green100,
                tooltip: 'WhatsApp',
                onTap: () => _launchUrl(
                  Uri.parse("whatsapp://send/?phone=${contact.number}"),
                  fallbackText: contact.number,
                ),
              ),
              const SizedBox(width: 12),
              _buildContactButton(
                icon: Icons.call_outlined,
                color: AppColors.primaryColor,
                tooltip: 'Call',
                onTap: () => _launchUrl(
                  Uri.parse("tel:${contact.number}"),
                  fallbackText: contact.number,
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildSocialMediaSection() {
    final socialMediaPlatforms = [
      {
        'name': 'Instagram',
        'icon': FontAwesomeIcons.instagram,
        'color': const Color(0xFFE1306C),
        'url': Uri.parse("https://www.instagram.com/idzo.in/"),
        'webUrl': Uri.parse("https://www.instagram.com/idzo.in/"),
      },
      {
        'name': 'YouTube',
        'icon': FontAwesomeIcons.youtube,
        'color': const Color(0xFFFF0000),
        'url': Uri.parse("https://www.youtube.com/@idzoin"),
        'webUrl': Uri.parse("https://youtu.be/d_LOctEC2No"),
      },
    ];

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.light80, AppColors.light60],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.violet20,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  FontAwesomeIcons.hashtag,
                  color: AppColors.violet100,
                  size: 20,
                ),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: BuildTextWidget(
                  'Connect with us',
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.dark75,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const BuildTextWidget(
            'Follow our social media for updates, promotions, and more',
            fontSize: 14,
            color: AppColors.grey40,
          ),
          const SizedBox(height: 24),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 2.5,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: socialMediaPlatforms.length,
            itemBuilder: (context, index) {
              final platform = socialMediaPlatforms[index];
              return InkWell(
                onTap: () => _launchUrl(
                  platform['url'] as Uri,
                  fallbackText: (platform['webUrl'] as Uri).toString(),
                ),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: (platform['color'] as Color).withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      FaIcon(
                        platform['icon'] as IconData,
                        color: platform['color'] as Color,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: BuildTextWidget(
                          platform['name'] as String,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.dark75,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSupportHoursSection() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.yellow20,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.yellow40,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.access_time_filled,
                  color: AppColors.yellow100,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: BuildTextWidget(
                  'Support Hours',
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.dark75,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildSupportTimeRow('Monday - Friday', '9:00 AM - 6:00 PM'),
          const SizedBox(height: 12),
          _buildSupportTimeRow('Saturday', '10:00 AM - 4:00 PM'),
          const SizedBox(height: 12),
          _buildSupportTimeRow('Sunday', 'Closed'),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderGrey),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline, color: AppColors.yellow80),
                SizedBox(width: 12),
                Expanded(
                  child: BuildTextWidget(
                    'Average response time: within 24 hours',
                    fontSize: 14,
                    color: AppColors.dark75,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSupportTimeRow(String day, String hours) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: BuildTextWidget(
            day,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.dark75,
          ),
        ),
        Expanded(
          flex: 3,
          child: BuildTextWidget(
            hours,
            fontSize: 16,
            color: AppColors.dark50,
          ),
        ),
      ],
    );
  }

  Widget _buildContactButton({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
    required String tooltip,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            color: color,
            size: 20,
          ),
        ),
      ),
    );
  }
}
