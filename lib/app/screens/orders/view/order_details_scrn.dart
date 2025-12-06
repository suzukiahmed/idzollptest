// ignore_for_file: no_leading_underscores_for_local_identifiers

import 'dart:developer';

import 'package:dynamic_height_grid_view/dynamic_height_grid_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:idzo_lite/app/core/constants/api_constants.dart';
import 'package:idzo_lite/app/core/utils/widgets/buildsnackbar.dart';
import 'package:idzo_lite/app/core/utils/helpers/format_date_time.dart';
import 'package:idzo_lite/app/core/utils/helpers/launch_url.dart';
import 'package:idzo_lite/app/screens/card_deals/model/carddeal_list_model.dart';
import 'package:idzo_lite/app/screens/orders/model/order_details_scrn_mdl.dart';
import 'package:idzo_lite/app/screens/orders/model/order_res_mdl.dart';
import 'package:idzo_lite/app/screens/orders/view_model/order_details_view_mdl.dart';
import 'package:idzo_lite/app/core/utils/app_colors.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_network_image.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_small_elevated_button.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_svg_picture.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_selectable_text.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_step_widget.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_text_widget.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_textform_field.dart';
import 'package:idzo_lite/app/core/utils/widgets/countown_timer.dart';
import 'package:idzo_lite/app/core/utils/widgets/custom_elevated_button.dart';
import 'package:idzo_lite/app/core/utils/widgets/custom_loading_widget.dart';
import 'package:gap/gap.dart';

import 'package:idzo_lite/app/core/utils/widgets/outlined_drop_down_button.dart';
import 'package:idzo_lite/app/shared/framework/framework.dart';
import 'package:url_launcher/url_launcher.dart';

class OrderDetailsScrn extends ConsumerStatefulWidget {
  const OrderDetailsScrn({
    required this.id,
    super.key,
  });
  final String id;

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _OrderDetailsScrnState();
}

class _OrderDetailsScrnState extends ConsumerState<OrderDetailsScrn> {
  final TextEditingController _orderIdController = TextEditingController();
  final TextEditingController _trackingIdController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _addressNumberController =
      TextEditingController();

  // State variables for auto-fill highlighting
  bool _isNameHighlighted = false;
  bool _isPhoneHighlighted = false;

  final TextEditingController _deliveryBoyDetailsController =
      TextEditingController();

  final TextEditingController _phoneNoController = TextEditingController();
  final TextEditingController _deliveryPinController = TextEditingController();
  final TextEditingController _deliveryOtp = TextEditingController();
  final TextEditingController _editTrackingIdController =
      TextEditingController();
  final TextEditingController _editCourierNameController =
      TextEditingController();
  GlobalKey<FormState> _confirmOrderFormKey = GlobalKey<FormState>();

  GlobalKey<FormState> _trackingIdFormKey = GlobalKey<FormState>();
  GlobalKey<FormState> _deliveryBoyFormKey = GlobalKey<FormState>();
  GlobalKey<FormState> _deliveryOtpFormKey = GlobalKey<FormState>();
  GlobalKey<FormState> _editTrackingIdFormKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    final read = ref.read(orderDetailsViewMdlProvider.notifier);
    read.fetchOrderDetails(
      widget.id,
    );
  }

  @override
  void dispose() {
    _orderIdController.dispose();
    _nameController.dispose();
    _phoneNoController.dispose();
    _deliveryBoyDetailsController.dispose();
    _deliveryPinController.dispose();
    _deliveryOtp.dispose();
    _editTrackingIdController.dispose();
    _editCourierNameController.dispose();

    _addressNumberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // final size = MediaQuery.sizeOf(context);
    final read = ref.read(orderDetailsViewMdlProvider.notifier);
    final watch = ref.watch(orderDetailsViewMdlProvider);

    final int statusIndex = watch.orderDetailsRes?.isSuccessful == true
        ? (watch.statuses.contains(watch.orderDetailsRes!.data!.status)
            ? watch.statuses.indexOf(watch.orderDetailsRes!.data!.status)
            : -1)
        : 12;
    // Color secondaryContainerColor = AppColors.textBlue;
    return FrameworkLayout(
      apiData: watch.orderDetailsRes,
      showAppbar: false,
      scrollableBody: false,
      // enablePullToRefresh: ,
      // customLoadingWidget: const CustomLoadingWidgetBranded(
      //   loadingText: "Loading order details...",
      // ),

      apiCall: () {
        read.fetchOrderDetails(
          widget.id,
          isRefresh: true,
        );
      },
      customAppBar: AppBar(
        actions: [
          if (statusIndex < 8)
            CustomElevatedButton(
              isLoading: watch.orderDeleting,
              text: "CANCEL",
              icon: const Icon(
                Icons.close,
                color: AppColors.red80,
              ),
              buttonColor: AppColors.red20,
              elevation: 0,
              borderRadius: 30,
              textColor: AppColors.red80,
              color: AppColors.red80,
              onPressed: () {
                read.deleteOrder(context, widget.id);
              },
            )
        ],
      ),
      body: (s, p) {
        if (watch.orderDetailsRes == null) {
          return const SizedBox();
        }

        final int statusIndex =
            watch.statuses.contains(watch.orderDetailsRes!.data!.status)
                ? watch.statuses.indexOf(watch.orderDetailsRes!.data!.status)
                : -1;
        // Safely parse the created time and handle timezone correctly
        final createdTimeString = watch.orderDetailsRes?.data?.createdTime;
        int timeLeft;

        // if (createdTimeString != null && createdTimeString.isNotEmpty) {
        // Parse ISO 8601 string like "2025-10-30T12:01:00.000000Z"
        final createdDate = DateTime.parse(createdTimeString!).toLocal();

        final currentDate = DateTime.now();
        final difference = currentDate.difference(createdDate);

        // 40 minutes = 40 * 60 seconds
        timeLeft = 40 * 60 - difference.inSeconds;

        if (timeLeft < 0) timeLeft = 0;
        return Scaffold(
          resizeToAvoidBottomInset: false,
          body: Column(
            children: [
              Expanded(
                  child: RefreshIndicator(
                onRefresh: () async {
                  read.fetchOrderDetails(
                    widget.id,
                    isRefresh: true,
                  );
                },
                child: ListView(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (statusIndex != 0)
                          earnCommissionCard(
                              watch.orderDetailsRes!.data!.commission ?? "0"),
                        const Gap(16),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          color: Colors.white,
                          child: Column(
                            children: [
                              const Gap(8),
                              Container(
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: AppColors.borderGrey,
                                  ),
                                  color: AppColors.light100,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: LayoutBuilder(
                                    builder: (context, constraints) {
                                  return Column(
                                    children: [
                                      productPrimaryDetailsCard(
                                          constraints.smallest,
                                          watch.orderDetailsRes!.data!,
                                          statusIndex: statusIndex,
                                          timeLeftInSeconds: timeLeft)
                                    ],
                                  );
                                }),
                              ),
                              const Gap(8),
                            ],
                          ),
                        ),
                        if (statusIndex == 3 || statusIndex == 4)
                          _buildTrackingIdConfirmationForm(
                              statusIndex: statusIndex,
                              couriers: watch.couriers),
                        if (statusIndex == 5 || statusIndex == 6)
                          _confirmOutForDeliveryCard(),
                        if (statusIndex == 7)
                          Column(
                            children: [
                              const Gap(8),
                              _productDeliveryCard(),
                              const Gap(8),
                              _deliveryBoyDetailsFieldCard(),
                            ],
                          ),
                        const Gap(8),
                        if (statusIndex == 1)
                          extraNoteCard(
                            watch.orderDetailsRes!.data!.deal
                                    ?.extraInstructions ??
                                "",
                          ),
                        if (statusIndex == 1)
                          productLinkArea(
                            watch.orderDetailsRes!.data!,
                          ),
                        if (statusIndex == 1 || statusIndex == 2)
                          buildOrderConfirmationForm(
                            orderIdController: _orderIdController,
                            nameController: _nameController,
                            addressNumberController: _addressNumberController,
                            timeLeftInSeconds: timeLeft,
                          ),
                        if (statusIndex == 1)
                          _gstDetailsCard(
                            watch.orderDetailsRes!.data!,
                          ),
                        if (statusIndex == 1)
                          _addressDetailsCard(
                            watch.orderDetailsRes!.data!,
                          ),
                        if (statusIndex == 0)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(8),
                            margin: const EdgeInsets.only(bottom: 20, top: 10),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: AppColors.borderGrey,
                                )),
                            child: const Row(
                              children: [
                                Icon(Icons.error_outline,
                                    color: AppColors.red100),
                                BuildTextWidget(
                                    "\tTimed out Delete order and place again"),
                              ],
                            ),
                          ),
                        if (watch.orderDetailsRes!.data!.status == 'Delivered')
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: CustomElevatedButton(
                                icon: const FaIcon(FontAwesomeIcons.whatsapp,
                                    color: AppColors.light100),
                                onPressed: () async {
                                  var urlString =
                                      "https://wa.me/9497260701?text=Delivery%20boy%20calling%0APincode%20%3A%20${watch.orderDetailsRes!.data!.pincode}%0AAddress%20name%20%3A%20${watch.orderDetailsRes!.data!.addressName}%0AIDZO%20ID%20%3A%20${watch.orderDetailsRes!.data!.id}%0AOrder%20Id%20%3A%20${watch.orderDetailsRes!.data!.orderId}%0Atracking%20id%20%3A%20${watch.orderDetailsRes!.data!.trackingId}%0AProduct%20name%20%3A%20${watch.orderDetailsRes!.data!.name}";
                                  await launcUrlFunc(urlString);
                                },
                                text: "Delivery Boy Calling"),
                          ),
                        if (statusIndex == 9)
                          _confirmPaymentReleasedCard(
                            watch.orderDetailsRes!.data!.commission ?? "0",
                          ),
                        if (statusIndex == 9 || statusIndex == 8)
                          _pdfUploadCard(),
                        _productPriceDetailsGrid(watch),
                        const Gap(16),
                        if (statusIndex == 1)
                          _disclaimerCard(
                            watch.orderDetailsRes!.data!,
                          ),
                        if (statusIndex >= 3)
                          _adddressDetails(
                            watch.orderDetailsRes!.data!,
                          ),
                        tdsDetailsCard(
                          watch.orderDetailsRes!.data!,
                        ),
                      ],
                    ),
                  ],
                ),
              ))
            ],
          ),
        );
      },
    );
  }

  bool isTrackingIdValid(String dropdownValue, String? value) {
    bool isNumeric(String val) {
      return double.tryParse(val) != null;
    }

    bool isFirst4alpha(String val) {
      var first4 = val.substring(0, 4);
      return (RegExp(r'^[A-Z]+$').hasMatch(first4));
    }

    bool isLast10num(String val) {
      var last10 = val.substring(val.length - 10);
      return (RegExp(r'^[0-9]+$').hasMatch(last10));
    }

    if (value == null || value.isEmpty) {
      return false;
    }

    if (dropdownValue == "Ekart") {
      // Ekart tracking ID validation criteria
      if (value.length != 14 ||
          !value.startsWith("FMPP") ||
          !isFirst4alpha(value) ||
          !isLast10num(value)) {
        return false;
      }
    } else if (dropdownValue == "Ecom Express") {
      // Ecom Express tracking ID validation criteria
      if (!isNumeric(value) || value.length < 9) {
        return false;
      }
    } else if (dropdownValue == "Delhivery") {
      // Delhivery tracking ID validation criteria
      if (!isNumeric(value) || value.length < 10) {
        return false;
      }
    } else if (dropdownValue == "Amazon Shipping") {
      // Amazon Shipping tracking ID validation criteria
      if (!isNumeric(value)) {
        return false;
      }
    } else if (dropdownValue == "Blue Dart") {
      // Blue Dart tracking ID validation criteria
      if (!isNumeric(value) || value.length != 11) {
        return false;
      }
    } else if (dropdownValue == "Other") {
      if (value == '') {
        return false;
      }
      // No specific validation for "Other" option
    }

    return true;
  }

  Widget _confirmPaymentReleasedCard(String earnedAmount) {
    final watch = ref.watch(orderDetailsViewMdlProvider);
    final read = ref.read(orderDetailsViewMdlProvider.notifier);

    return Container(
      padding: const EdgeInsets.all(16),
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.light100,
        border: Border.all(color: AppColors.borderGrey),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BuildTextWidget(
            "Confirm If Payment Released",
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
          const Gap(16),
          SizedBox(
            width: double.infinity,
            child: CustomElevatedButton(
              text: "CONFIRM",
              isLoading: watch.confirmOrderLoading,
              buttonColor: AppColors.primaryColor,
              textColor: Colors.white,
              onPressed: () {
                read.confirmPaymentRelease(context);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _pdfUploadCard() {
    final watch = ref.watch(orderDetailsViewMdlProvider);
    final read = ref.read(orderDetailsViewMdlProvider.notifier);

    // Only show for Amazon orders

    return Container(
      padding: const EdgeInsets.all(16),
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.light100,
        border: Border.all(color: AppColors.borderGrey),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BuildTextWidget(
            "Upload Documents",
            fontWeight: FontWeight.w500,
            fontSize: 16,
          ),
          const Gap(16),

          // Invoice PDF picker
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.borderGrey),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          if (watch.orderDetailsRes!.data!.invoicePdf != null &&
                              watch.invoicePdfFile == null) {
                            launcUrlFunc(ApiConstants.baseFileUrl +
                                watch.orderDetailsRes!.data!.invoicePdf
                                    .toString());
                          } else {
                            _pickPdfFile("invoice");
                          }
                        },
                        child: Row(
                          children: [
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16),
                              child: Icon(
                                FontAwesomeIcons.filePdf,
                                color: AppColors.red100,
                                size: 20,
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const BuildTextWidget(
                                    "Invoice PDF",
                                    fontWeight: FontWeight.w500,
                                  ),
                                  if (watch.invoicePdfFile == null &&
                                      watch.orderDetailsRes!.data!.invoicePdf !=
                                          null)
                                    const BuildTextWidget(
                                      'link',
                                      fontSize: 12,
                                      decoration: TextDecoration.underline,
                                      color: AppColors.blue100,
                                    )
                                  else
                                    BuildTextWidget(
                                      watch.invoicePdfFile != null
                                          ? watch.invoicePdfFile!.path
                                              .split('/')
                                              .last
                                          : "No file selected",
                                      fontSize: 12,
                                      color: AppColors.grey40,
                                    )
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => _pickPdfFile("invoice"),
                      icon: const Icon(
                        Icons.upload_file,
                        color: AppColors.primaryColor,
                      ),
                    ),
                  ],
                ),

                // Invoice validation fields
                Padding(
                  padding:
                      const EdgeInsets.only(left: 16.0, right: 16.0, top: 8.0),
                  child: Column(
                    children: [
                      // Order ID verification
                      if (watch.orderIdVerified != null)
                        watch.orderIdVerified == true
                            ? const Row(
                                children: [
                                  Icon(
                                    Icons.check_circle,
                                    color: AppColors.green,
                                    size: 16,
                                  ),
                                  SizedBox(width: 8),
                                  BuildTextWidget(
                                    "Order ID verified",
                                    fontSize: 12,
                                    color: AppColors.green,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ],
                              )
                            : const Row(
                                children: [
                                  Icon(
                                    Icons.error_outline,
                                    color: AppColors.red100,
                                    size: 16,
                                  ),
                                  SizedBox(width: 8),
                                  BuildTextWidget(
                                    "Order ID not verified",
                                    fontSize: 12,
                                    color: AppColors.red100,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ],
                              ),
                      if (watch.productNameVerified != null)
                        watch.productNameVerified == true
                            ? const Row(
                                children: [
                                  Icon(
                                    Icons.check_circle,
                                    color: AppColors.green,
                                    size: 16,
                                  ),
                                  SizedBox(width: 8),
                                  BuildTextWidget(
                                    "Product Name verified",
                                    fontSize: 12,
                                    color: AppColors.green,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ],
                              )
                            : const Row(
                                children: [
                                  Icon(
                                    Icons.error_outline,
                                    color: AppColors.red100,
                                    size: 16,
                                  ),
                                  SizedBox(width: 8),
                                  BuildTextWidget(
                                    "Product Name not verified",
                                    fontSize: 12,
                                    color: AppColors.red100,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ],
                              ),

                      // IMEI field
                      if (watch.imei != "")
                        watch.imei == "Not found"
                            ? const Column(
                                children: [
                                  SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.phonelink_off,
                                        color: AppColors.red100,
                                        size: 16,
                                      ),
                                      SizedBox(width: 8),
                                      BuildTextWidget(
                                        "IMEI: ",
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      BuildTextWidget(
                                        "Not found",
                                        fontSize: 12,
                                        color: AppColors.red100,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ],
                                  ),
                                ],
                              )
                            : Column(
                                children: [
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.phonelink_setup,
                                        color: AppColors.textBlue,
                                        size: 16,
                                      ),
                                      const SizedBox(width: 8),
                                      const BuildTextWidget(
                                        "IMEI: ",
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      BuildTextWidget(
                                        watch.imei ?? "No IMEI provided",
                                        fontSize: 12,
                                        color: AppColors.grey40,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (watch.orderDetailsRes!.data?.service.toLowerCase() == "amazon")
            Column(
              children: [
                const Gap(16),

                // Warranty PDF picker
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.borderGrey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            child: Icon(
                              FontAwesomeIcons.fileShield,
                              color: AppColors.textBlue,
                              size: 20,
                            ),
                          ),
                          Expanded(
                            child: InkWell(
                              onTap: () {
                                if (watch.orderDetailsRes!.data!.warrantyPdf !=
                                        null &&
                                    watch.warrantyPdfFile == null) {
                                  launcUrlFunc(ApiConstants.baseFileUrl +
                                      watch.orderDetailsRes!.data!.warrantyPdf
                                          .toString());
                                } else {
                                  _pickPdfFile("warranty");
                                }
                              },
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const BuildTextWidget(
                                    "Warranty PDF",
                                    fontWeight: FontWeight.w500,
                                  ),
                                  BuildTextWidget(
                                    watch.warrantyPdfFile != null
                                        ? watch.warrantyPdfFile!.path
                                            .split('/')
                                            .last
                                        : watch.orderDetailsRes!.data!
                                                    .warrantyPdf !=
                                                null
                                            ? 'link'
                                            : "No file selected",
                                    fontSize: 12,
                                    decoration: watch.warrantyPdfFile == null &&
                                            watch.orderDetailsRes!.data!
                                                    .warrantyPdf !=
                                                null
                                        ? TextDecoration.underline
                                        : null,
                                    color: watch.warrantyPdfFile == null &&
                                            watch.orderDetailsRes!.data!
                                                    .warrantyPdf !=
                                                null
                                        ? AppColors.blue100
                                        : AppColors.grey40,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => _pickPdfFile("warranty"),
                            icon: const Icon(
                              Icons.upload_file,
                              color: AppColors.primaryColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),

          const Gap(20),

          // Save button
          SizedBox(
            width: double.infinity,
            child: CustomElevatedButton(
              text: "SAVE DOCUMENTS",
              buttonColor: AppColors.primaryColor,
              textColor: Colors.white,
              elevation: 2,
              isLoading: watch.invoiceUploading,
              icon: const Icon(
                Icons.save_alt,
                color: Colors.white,
              ),
              onPressed: () {
                if (watch.orderDetailsRes!.data!.service.toLowerCase() ==
                    "amazon") {
                  if (watch.invoicePdfFile == null &&
                      watch.orderDetailsRes!.data!.invoicePdf == null) {
                    snackbar(context, 'Please upload invoice PDF');
                    return;
                  }
                  if (watch.warrantyPdfFile == null &&
                      watch.orderDetailsRes!.data!.warrantyPdf == null) {
                    snackbar(context, 'Please upload warranty PDF');
                    return;
                  }
                } else {
                  if (watch.invoicePdfFile == null &&
                      watch.orderDetailsRes!.data!.invoicePdf == null) {
                    snackbar(
                      context,
                      'Please upload invoice PDF',
                    );
                    return;
                  }
                }

                if (watch.invoicePdfFile != null ||
                    watch.warrantyPdfFile != null) {
                  read.saveInvoiceToServer(
                    context,
                  );
                } else {
                  snackbar(
                    context,
                    'No new documents to upload',
                  );
                }
              },
            ),
          ),

          const Gap(
            8,
          ),

          // Hint text
          const Center(
            child: BuildTextWidget(
              "⚠️ Documents required for warranty claims",
              fontSize: 12,
              color: AppColors.grey40,
            ),
          ),
          Gap(7),
          if (watch.orderDetailsRes!.data!.service.toLowerCase() == "amazon")
            Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.borderGrey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.phone_android,
                              color: AppColors.textBlue,
                              size: 20,
                            ),
                            const SizedBox(width: 16),
                            const BuildTextWidget(
                              "IMEI Number",
                              color: Colors.black,
                              fontWeight: FontWeight.w500,
                            ),
                            Gap(8),
                            InkWell(
                              borderRadius: BorderRadius.circular(100),
                              onTap: () {
                                showModalBottomSheet(
                                  isScrollControlled: true,
                                  shape: const RoundedRectangleBorder(
                                    borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(20),
                                    ),
                                  ),
                                  backgroundColor: Colors.white,
                                  elevation: 10,
                                  transitionAnimationController:
                                      AnimationController(
                                    vsync: Navigator.of(context),
                                    duration: const Duration(milliseconds: 300),
                                  ),
                                  context: context,
                                  builder: (context) => Container(
                                    height: MediaQuery.of(context).size.height *
                                        0.5,
                                    padding: EdgeInsets.only(
                                      bottom: MediaQuery.of(context)
                                          .viewInsets
                                          .bottom,
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        // Enhanced Header with close button
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 20, vertical: 16),
                                          decoration: BoxDecoration(
                                            color: AppColors.primaryColor
                                                .withOpacity(0.15),
                                            borderRadius:
                                                const BorderRadius.vertical(
                                              top: Radius.circular(20),
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black
                                                    .withOpacity(0.05),
                                                blurRadius: 4,
                                                offset: const Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                          child: Row(
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.all(8),
                                                decoration: BoxDecoration(
                                                  color: AppColors.primaryColor
                                                      .withOpacity(0.2),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: Icon(
                                                  Icons.info_outline,
                                                  color: AppColors.primaryColor,
                                                  size: 20,
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              BuildTextWidget(
                                                "Imei Input Guide",
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                                textAlign: TextAlign.start,
                                                color: AppColors.primaryColor,
                                              ),
                                              const Spacer(),
                                              Material(
                                                color: Colors.transparent,
                                                borderRadius:
                                                    BorderRadius.circular(50),
                                                child: InkWell(
                                                  borderRadius:
                                                      BorderRadius.circular(50),
                                                  onTap: () =>
                                                      Navigator.pop(context),
                                                  child: Padding(
                                                    padding:
                                                        const EdgeInsets.all(
                                                            8.0),
                                                    child: Icon(
                                                      Icons.close,
                                                      color: AppColors
                                                          .primaryColor,
                                                      size: 24,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),

                                        // Enhanced Scroll content with better spacing
                                        Expanded(
                                            child: SingleChildScrollView(
                                                physics:
                                                    const BouncingScrollPhysics(),
                                                child: Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 20,
                                                      vertical: 16),
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Container(
                                                        margin: const EdgeInsets
                                                            .only(bottom: 16),
                                                        decoration:
                                                            BoxDecoration(
                                                          color: Colors.white,
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(12),
                                                          boxShadow: [
                                                            BoxShadow(
                                                              color: Colors.grey
                                                                  .withOpacity(
                                                                      0.1),
                                                              blurRadius: 8,
                                                              offset:
                                                                  const Offset(
                                                                      0, 2),
                                                            ),
                                                          ],
                                                          border: Border.all(
                                                              color: AppColors
                                                                  .primaryColor
                                                                  .withOpacity(
                                                                      0.1)),
                                                        ),
                                                        child: ClipRRect(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(12),
                                                          child: Material(
                                                            color: Colors
                                                                .transparent,
                                                            child: InkWell(
                                                              onTap: () {},
                                                              splashColor: AppColors
                                                                  .primaryColor
                                                                  .withOpacity(
                                                                      0.05),
                                                              highlightColor:
                                                                  AppColors
                                                                      .primaryColor
                                                                      .withOpacity(
                                                                          0.05),
                                                              child: Padding(
                                                                padding:
                                                                    const EdgeInsets
                                                                        .all(
                                                                        16),
                                                                child: Row(
                                                                  children: [
                                                                    Container(
                                                                      padding: const EdgeInsets
                                                                          .all(
                                                                          10),
                                                                      decoration:
                                                                          BoxDecoration(
                                                                        color: AppColors
                                                                            .primaryColor
                                                                            .withOpacity(0.15),
                                                                        shape: BoxShape
                                                                            .circle,
                                                                      ),
                                                                      child:
                                                                          Icon(
                                                                        Icons
                                                                            .app_settings_alt_outlined,
                                                                        color: AppColors
                                                                            .primaryColor,
                                                                        size:
                                                                            22,
                                                                      ),
                                                                    ),
                                                                    const SizedBox(
                                                                        width:
                                                                            16),
                                                                    Expanded(
                                                                      child:
                                                                          Column(
                                                                        crossAxisAlignment:
                                                                            CrossAxisAlignment.start,
                                                                        children: [
                                                                          BuildTextWidget(
                                                                            "IMEI",
                                                                            fontSize:
                                                                                16,
                                                                            fontWeight:
                                                                                FontWeight.w600,
                                                                            textAlign:
                                                                                TextAlign.start,
                                                                            color:
                                                                                Colors.black,
                                                                          ),
                                                                          const SizedBox(
                                                                              height: 6),
                                                                          BuildTextWidget(
                                                                            "Enter 15 digits IMEI number mentioned in warranty slip",
                                                                            fontSize:
                                                                                13,
                                                                            textAlign:
                                                                                TextAlign.start,
                                                                            height:
                                                                                1.4,
                                                                            color:
                                                                                AppColors.grey40,
                                                                          ),
                                                                        ],
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ),

                                                      // Enhanced Product name verification Card
                                                      Container(
                                                        margin: const EdgeInsets
                                                            .only(bottom: 16),
                                                        decoration:
                                                            BoxDecoration(
                                                          color: Colors.white,
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(12),
                                                          boxShadow: [
                                                            BoxShadow(
                                                              color: Colors.grey
                                                                  .withOpacity(
                                                                      0.1),
                                                              blurRadius: 8,
                                                              offset:
                                                                  const Offset(
                                                                      0, 2),
                                                            ),
                                                          ],
                                                          border: Border.all(
                                                              color: AppColors
                                                                  .primaryColor
                                                                  .withOpacity(
                                                                      0.1)),
                                                        ),
                                                        child: ClipRRect(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(12),
                                                          child: Material(
                                                            color: Colors
                                                                .transparent,
                                                            child: InkWell(
                                                              onTap: () {},
                                                              splashColor: AppColors
                                                                  .primaryColor
                                                                  .withOpacity(
                                                                      0.05),
                                                              highlightColor:
                                                                  AppColors
                                                                      .primaryColor
                                                                      .withOpacity(
                                                                          0.05),
                                                              child: Padding(
                                                                padding:
                                                                    const EdgeInsets
                                                                        .all(
                                                                        16),
                                                                child: Row(
                                                                  children: [
                                                                    Container(
                                                                      padding: const EdgeInsets
                                                                          .all(
                                                                          10),
                                                                      decoration:
                                                                          BoxDecoration(
                                                                        color: Colors
                                                                            .blue
                                                                            .withOpacity(0.15),
                                                                        shape: BoxShape
                                                                            .circle,
                                                                      ),
                                                                      child:
                                                                          const Icon(
                                                                        Icons
                                                                            .receipt_long_outlined,
                                                                        color: Colors
                                                                            .blue,
                                                                        size:
                                                                            22,
                                                                      ),
                                                                    ),
                                                                    const SizedBox(
                                                                        width:
                                                                            16),
                                                                    Expanded(
                                                                      child:
                                                                          Column(
                                                                        crossAxisAlignment:
                                                                            CrossAxisAlignment.start,
                                                                        children: [
                                                                          BuildTextWidget(
                                                                            "Warranty Slip",
                                                                            fontSize:
                                                                                16,
                                                                            fontWeight:
                                                                                FontWeight.w600,
                                                                            textAlign:
                                                                                TextAlign.start,
                                                                            color:
                                                                                Colors.black,
                                                                          ),
                                                                          const SizedBox(
                                                                              height: 6),
                                                                          BuildTextWidget(
                                                                            'You can download both invoice and warranty slip from amazon.15 digits IMEI can be found in warranty slip',
                                                                            fontSize:
                                                                                13,
                                                                            textAlign:
                                                                                TextAlign.start,
                                                                            height:
                                                                                1.4,
                                                                            color:
                                                                                AppColors.grey40,
                                                                          ),
                                                                        ],
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ),

                                                      const Gap(16),
                                                      Center(
                                                        child: BuildTextWidget(
                                                          "⚠️ IMEI and warranty slip is reqiured for warranty claims and verification",
                                                          fontSize: 12,
                                                          color:
                                                              AppColors.grey40,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                )))
                                      ],
                                    ),
                                  ),
                                );
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.primaryColor,
                                    )),
                                child: Center(
                                  child: CircleAvatar(
                                    radius: 8,
                                    backgroundColor: AppColors.primaryColor
                                        .withOpacity(0.15),
                                    child: Padding(
                                      padding: const EdgeInsets.all(2),
                                      child: Center(
                                        child: const Icon(
                                            Icons.question_mark_outlined,
                                            size: 12,
                                            color: AppColors.primaryColor),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // watch.editImeiActive
                      watch.imeiActive
                          ? Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      decoration: InputDecoration(
                                        hintText: "Enter device IMEI number",
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          borderSide: BorderSide(
                                              color: AppColors.borderGrey),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          borderSide: BorderSide(
                                              color: AppColors.primaryColor),
                                        ),
                                      ),
                                      keyboardType: TextInputType.number,
                                      maxLength: 15,
                                      onChanged: (value) {
                                        read.updateImeiNumber(value);
                                      },
                                      initialValue: watch.imei != "Not found"
                                          ? watch.imei
                                          : null,
                                    ),
                                  ),
                                  Gap(30),
                                  Padding(
                                    padding:
                                        const EdgeInsets.only(bottom: 10.0),
                                    child: CustomElevatedButton(
                                      text: "Save",
                                      isLoading: watch.imeiSaving,
                                      onPressed: () {
                                        FocusScope.of(context).unfocus();
                                        watch.imei != null &&
                                                watch.imei!.isNotEmpty
                                            ? read.saveImeiToServer(context)
                                            : snackbar(
                                                context,
                                                "Please enter IMEI number",
                                                snackType: SnackbarType.error,
                                              );
                                      },
                                    ),
                                  )
                                ],
                              ),
                            )
                          : Row(
                              children: [
                                const SizedBox(width: 8),
                                const Icon(
                                  Icons.check_circle,
                                  color: Colors.green,
                                ),
                                const SizedBox(width: 8),
                                BuildTextWidget(
                                  watch.imei != null
                                      ? "IMEI : ${watch.imei}"
                                      : "IMEI not found",
                                  fontSize: 14,
                                  color: AppColors.grey40,
                                ),
                                Spacer(),
                                InkWell(
                                  onTap: () {
                                    read.imeiActivationToggle();
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryColor
                                          .withOpacity(0.15),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.edit,
                                      color: AppColors.primaryColor,
                                      size: 20,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 8)
                              ],
                            ),

                      // // IMEI Save button
                      // Padding(
                      //   padding: const EdgeInsets.symmetric(
                      //       horizontal: 16, vertical: 4),
                      //   child: SizedBox(
                      //     width: double.infinity,
                      //     child: ElevatedButton.icon(
                      //       onPressed: () {

                      //       },
                      //       icon: const Icon(
                      //         Icons.save,
                      //         color: Colors.white,
                      //       ),
                      //       label: const Text(
                      //         "SAVE IMEI",
                      //         style: TextStyle(color: Colors.white),
                      //       ),
                      //       style: ElevatedButton.styleFrom(
                      //         backgroundColor: AppColors.textBlue,
                      //         padding:
                      //             const EdgeInsets.symmetric(vertical: 12),
                      //         shape: RoundedRectangleBorder(
                      //           borderRadius: BorderRadius.circular(8),
                      //         ),
                      //       ),
                      //     ),
                      //   ),
                      // ),
                    ],
                  ),
                ),
                const Gap(20),
              ],
            ),
        ],
      ),
    );
  }

  void _pickPdfFile(String type) {
    final read = ref.read(orderDetailsViewMdlProvider.notifier);
    if (type == "invoice") {
      read.pickInvoice(
        context,
      );
    } else if (type == "warranty") {
      read.uploadWarranty(
        context,
      );
    }
  }

  Widget _confirmOutForDeliveryCard() {
    final read = ref.read(orderDetailsViewMdlProvider.notifier);
    final watch = ref.read(orderDetailsViewMdlProvider);
    return Container(
      padding: const EdgeInsets.all(16),
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.light100,
        border: Border.all(color: AppColors.borderGrey),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BuildTextWidget(
            "Confirm If Prouduct Is Out for Delivery",
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
          const Gap(16),
          SizedBox(
            width: double.infinity,
            child: CustomElevatedButton(
              text: "CONFIRM",
              buttonColor: AppColors.primaryColor,
              textColor: Colors.white,
              isLoading: watch.confirmOrderLoading,
              onPressed: () {
                read.markOutForDelivery(context);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrackingIdConfirmationForm(
      {required int statusIndex, required List<String> couriers}) {
    final read = ref.read(orderDetailsViewMdlProvider.notifier);
    final watch = ref.read(orderDetailsViewMdlProvider);
    return Visibility(
      visible: statusIndex == 3 || statusIndex == 4,
      child: Container(
        color: AppColors.light100,
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.light100,
            border: Border.all(color: AppColors.borderGrey),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Form(
            key: _trackingIdFormKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const BuildTextWidget(
                  "Enter Tracking ID (if shipped)",
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
                const Gap(16),
                _buildTextField(
                  controller: _trackingIdController,
                  validator: (value) {
                    if (!isTrackingIdValid(
                        watch.selectedCourier, _trackingIdController.text)) {
                      return 'Please enter valid tracking id';
                    }
                    return null;
                  },
                  hintText: "Enter tracking ID here",
                ),
                const Gap(16),
                OutlinedDropdownButton(
                    value: watch.selectedCourier,
                    items: couriers,
                    hintText: "Select ",
                    onChanged: (val) {
                      read.selectCourier(val.toString());
                    }),
                const Gap(16),
                if (watch.selectedCourier == 'Other')
                  Column(
                    children: [
                      _buildTextField(
                        controller: _editCourierNameController,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter courier name';
                          }
                          return null;
                        },
                        hintText: "Enter courier name here",
                      ),
                      const Gap(16),
                    ],
                  ),
                CustomElevatedButton(
                  text: "Share Details",
                  buttonColor: AppColors.primaryColor,
                  isLoading: watch.confirmOrderLoading,
                  textColor: Colors.white,
                  onPressed: () {
                    if (_trackingIdFormKey.currentState!.validate()) {
                      read.markShipped(
                        context,
                        trackingId: _trackingIdController.text,
                        courierName: watch.selectedCourier == "Other"
                            ? _editCourierNameController.text
                            : null,
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _deliveryBoyDetailsFieldCard() {
    final watch = ref.watch(orderDetailsViewMdlProvider);
    final read = ref.read(orderDetailsViewMdlProvider.notifier);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      color: AppColors.light100,
      width: double.infinity,
      child: Form(
        key: _deliveryBoyFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Gap(16),
            const BuildTextWidget(
              "Delivery Boy Details (Optional)",
            ),
            const Gap(10),
            _buildTextField(
                controller: _deliveryBoyDetailsController,
                hintText: "Delivery Boy Details",
                validator: (value) {
                  if (value == '') {
                    return null;
                  }
                  if (value!.length < 2) {
                    return "Enter valid details";
                  }

                  return null;
                }),
            const Gap(10),
            _buildTextField(
                controller: _phoneNoController,
                hintText: "Phone Number",
                validator: (value) {
                  if (value!.length > 9) {
                    return null;
                  }

                  return "Enter valid mobile number";
                }),
            const Gap(10),
            _buildTextField(
              controller: _deliveryPinController,
              hintText: "Delivery pin",
              validator: (value) {
                if (value == '') {
                  return null;
                }
                if (value!.length < 7 && value.length > 2) {
                  return null;
                }

                return "Enter valid pin";
              },
            ),
            const Gap(10),
            CustomElevatedButton(
              text: "Submit",
              buttonColor: AppColors.primaryColor,
              textColor: Colors.white,
              isLoading: watch.deliveryBoyDetailsUpdating,
              onPressed: () {
                if (_deliveryBoyFormKey.currentState!.validate()) {
                  read.updateDeliveryBoyDetails(
                    context,
                    deliveryBoyDetails: _deliveryBoyDetailsController.text,
                    deliveryBoyPhoneNumber: _phoneNoController.text,
                    pinCode: _deliveryPinController.text,
                  );
                }
              },
            ),
            const Gap(
              20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _productDeliveryCard() {
    final read = ref.read(orderDetailsViewMdlProvider.notifier);
    final watch = ref.watch(orderDetailsViewMdlProvider);
    return Container(
      color: AppColors.light100,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Form(
        key: _deliveryOtpFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const BuildTextWidget(
              "",
            ),
            const Gap(10),
            // _buildTextField(
            //     controller: _deliveryBoyDetailsController,
            //     hintText: "Product Delivery"),

            _buildTextField(
              controller: _deliveryOtp,
              hintText: "Enter OTP to update",
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter OTP';
                }
                return null;
              },
            ),
            const Gap(10),
            SizedBox(
              width: double.infinity,
              child: CustomElevatedButton(
                text: "Update",
                buttonColor: AppColors.primaryColor,
                textColor: Colors.white,
                isLoading: watch.otpUpdating,
                onPressed: () {
                  if (_deliveryOtpFormKey.currentState!.validate()) {
                    read.updateDeliveryOtp(context, otp: _deliveryOtp.text);
                  }
                },
              ),
            ),
            const Gap(20),
            const Row(
              children: [
                Expanded(child: Divider()),
                BuildTextWidget(
                  "\t\tOr\t\t",
                  fontSize: 16,
                ),
                Expanded(child: Divider())
              ],
            ),
            const Gap(20),
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Spacer(),
                BuildTextWidget("Click to mark product as delivered"),
                Spacer(),
              ],
            ),
            const Gap(16),
            SizedBox(
                width: double.infinity,
                child: CustomElevatedButton(
                  text: "MARK DELIVERED",
                  isLoading: watch.confirmOrderLoading,
                  onPressed: () {
                    read.markDelivered(
                      context,
                    );
                  },
                  elevation: 0,
                  buttonColor: AppColors.light60,
                  color: AppColors.primaryColor,
                )),
            const Gap(20),
          ],
        ),
      ),
    );
  }

  Widget _productPriceDetailsGrid(OrderDetailsScrnMdl watch) {
    return Container(
      color: AppColors.light100,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      width: double.infinity,
      child: Column(
        children: [
          const Gap(20),
          SizedBox(
            width: double.infinity,
            child: Builder(builder: (context) {
              final width = MediaQuery.sizeOf(context).width;
              OrderResMdl product = watch.orderDetailsRes!.data!;
              List<CardDealListModel> gridItems = [
                CardDealListModel(
                  operator: '-',
                  isActive:
                      product.type.toString() == 'cashback' ? null : false,
                  title: "you'll spend",
                  titleValue: product.orderPrice.toString(),
                  subtitle1: 'Actual price',
                  subtitle1Value: "₹${product.actualPrice}",
                  subtitle2: "discount",
                  subtitle2Value:
                      "₹${int.parse(product.actualPrice.toString()) - int.parse(product.orderPrice.toString())}",
                  icon: Icon(
                    Icons.arrow_circle_up,
                    color: Colors.red[700],
                    size: 32,
                  ),
                ),
                CardDealListModel(
                  operator: '+',
                  title: "You'll receive from IDZO",
                  titleValue: (int.parse(product.orderPrice.toString()) -
                          int.parse(product.cashback.toString()) +
                          int.parse(product.commission.toString()))
                      .toString(),
                  subtitle1: 'cashback',
                  subtitle1Value: "₹${product.cashback}",
                  subtitle2: "Commission",
                  subtitle2Value: "₹${product.commission}",
                  icon: Icon(
                    Icons.arrow_circle_down,
                    color: Colors.green[700],
                    size: 32,
                  ),
                ),
                CardDealListModel(
                  operator: '+',
                  title: "total you'll receive",
                  titleValue: (int.parse(product.orderPrice.toString()) -
                          int.parse(product.cashback.toString()) +
                          int.parse(product.commission.toString()) +
                          int.parse(product.cashback.toString()))
                      .toString(),
                  subtitle1: 'from IDZO',
                  subtitle1Value: (int.parse(product.orderPrice.toString()) -
                          int.parse(product.cashback.toString()) +
                          int.parse(product.commission.toString()))
                      .toString(),
                  subtitle2: "cashback",
                  subtitle2Value: "₹${product.cashback}",
                  icon: Icon(
                    Icons.arrow_circle_down,
                    color: Colors.green[700],
                    size: 32,
                  ),
                ),
                CardDealListModel(
                  operator: "",
                  title: "total earnings",
                  titleValue: product.commission.toString(),
                  subtitle1: 'Commission',
                  subtitle1Value: "₹${product.commission}",
                  icon: Icon(
                    Icons.account_balance_wallet_outlined,
                    color: Colors.blue[700],
                    size: 32,
                  ),
                ),
              ];
              List<CardDealListModel> activeGridItems = [
                CardDealListModel(
                  operator: '+',
                  title: "Total you'll receive ",
                  titleValue: (int.parse(product.orderPrice.toString()) +
                          int.parse(product.commission.toString()))
                      .toString(),
                  subtitle1: 'spend',
                  subtitle1Value: "₹${product.orderPrice}",
                  subtitle2: "Commission",
                  subtitle2Value: "₹${product.commission}",
                  icon: Icon(
                    Icons.arrow_circle_down,
                    color: Colors.green[700],
                    size: 32,
                  ),
                ),
                CardDealListModel(
                  operator: "",
                  title: "total earnings",
                  titleValue: product.commission.toString(),
                  subtitle1: 'Commission',
                  subtitle1Value: "₹${product.commission}",
                  icon: Icon(
                    Icons.account_balance_wallet_outlined,
                    color: Colors.blue[700],
                    size: 32,
                  ),
                ),
              ];

              return DynamicHeightGridView(
                shrinkWrap: true,
                itemCount: product.type == 'cashback'
                    ? gridItems.length
                    : activeGridItems.length,
                crossAxisCount: (width / 180).floor(),
                physics: const NeverScrollableScrollPhysics(),
                builder: (context, index) {
                  return Card(
                    color: AppColors.light100,
                    elevation: 1,
                    child: SizedBox(
                      // height: 180,
                      width: 160,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          //product['price']-product['cashback']+product['commission]
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                if (product.type == 'cashback' && index == 1)
                                  Row(
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          BuildTextWidget(
                                            "Spend",
                                            fontWeight: FontWeight.normal,
                                            color: AppColors.dark75,
                                            fontSize: 8,
                                          ),
                                          BuildTextWidget(
                                            product.orderPrice.toString(),
                                            fontWeight: FontWeight.normal,
                                            color: AppColors.dark75,
                                            fontSize: 8,
                                          ),
                                        ],
                                      ),
                                      Center(
                                        child: BuildTextWidget('-',
                                            // product['type'] ==
                                            //         'cashback'
                                            //     ? gridItems[index]
                                            //         .operator
                                            //     : activeGridItems[
                                            //             index]
                                            //         .operator,
                                            color: Colors.black,
                                            fontSize: 10),
                                      ),
                                    ],
                                  ),

                                // product['type'] ==
                                //         'cashback'?
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    BuildTextWidget(
                                      product.type == 'cashback'
                                          ? gridItems[index].subtitle1
                                          : activeGridItems[index].subtitle1,
                                      fontWeight: FontWeight.normal,
                                      color: AppColors.dark75,
                                      fontSize:
                                          product.type == 'cashback' ? 8 : 12,
                                    ),
                                    BuildTextWidget(
                                      product.type == 'cashback'
                                          ? gridItems[index].subtitle1Value
                                          : activeGridItems[index]
                                              .subtitle1Value,
                                      fontWeight: FontWeight.normal,
                                      color: AppColors.dark75,
                                      fontSize:
                                          product.type == 'cashback' ? 8 : 12,
                                    ),
                                  ],
                                ),
                                Center(
                                  child: BuildTextWidget(
                                      product.type == 'cashback'
                                          ? gridItems[index].operator
                                          : activeGridItems[index].operator,
                                      color: AppColors.dark75,
                                      fontSize:
                                          product.type == 'cashback' ? 8 : 12),
                                ),

                                if (product.type == 'cashback'
                                    ? gridItems[index].subtitle2 != null
                                    : activeGridItems[index].subtitle2 != null)
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      BuildTextWidget(
                                        product.type == 'cashback'
                                            ? gridItems[index].subtitle2!
                                            : activeGridItems[index].subtitle2!,
                                        fontWeight: FontWeight.normal,
                                        color: AppColors.dark75,
                                        fontSize:
                                            product.type == 'cashback' ? 8 : 12,
                                      ),
                                      BuildTextWidget(
                                        product.type == 'cashback'
                                            ? gridItems[index].subtitle2Value!
                                            : activeGridItems[index]
                                                .subtitle2Value!,
                                        fontWeight: FontWeight.normal,
                                        color: AppColors.dark75,
                                        fontSize:
                                            product.type == 'cashback' ? 8 : 12,
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.all(8),
                            child: const Divider(),
                          ),
                          Row(
                            children: [
                              SizedBox(
                                child: Column(
                                  children: [
                                    // Padding(
                                    //   padding: const EdgeInsets.only(
                                    //     top: 15,
                                    //     right: 8.0,
                                    //     bottom: 8.0,
                                    //   ),
                                    //   child:
                                    // ),
                                    Padding(
                                      padding: EdgeInsets.all(8),
                                      child: SizedBox(
                                        width: 100,
                                        height: 40,
                                        child: BuildTextWidget(
                                          product.type == 'cashback'
                                              ? gridItems[index].title
                                              : activeGridItems[index].title,
                                          fontWeight: FontWeight.normal,
                                          color: AppColors.dark75,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),

                                    // const SizedBox(height: 20),
                                    Padding(
                                      padding: EdgeInsets.all(8),
                                      child: BuildTextWidget(
                                        product.type == 'cashback'
                                            ? gridItems[index].titleValue
                                            : activeGridItems[index].titleValue,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                        fontSize: 26,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              product.type == 'cashback'
                                  ? gridItems[index].icon
                                  : activeGridItems[index].icon,
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            }),
          ),
          const Gap(20),
        ],
      ),
    );
  }

// Helper function to build each step
  Container productLinkArea(OrderResMdl orderData) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      color: Colors.white,
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16.0),
            child: BuildTextWidget(
              "Product Link",
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          Container(
            color: AppColors.light40,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 10,
              ),
              child: BuildSelectableText(
                orderData.links.toString(),
                textAlign: TextAlign.start,
                maxLines: 2,
                decoration: TextDecoration.underline,
                textOverflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          const Gap(12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: CustomElevatedButton(
                  text: "COPY LINK",
                  onPressed: () {
                    Clipboard.setData(
                      ClipboardData(text: orderData.links.toString()),
                    );
                  },
                  color: AppColors.primaryColor,
                  buttonColor: AppColors.lightBlue2,
                  elevation: 0,
                  icon: const Icon(
                    Icons.content_copy,
                    size: 22,
                    color: AppColors.primaryColor,
                  ),
                ),
              ),
              const Gap(12),
              Expanded(
                child: CustomElevatedButton(
                  text: "Check Stock",
                  onPressed: () {
                    launcUrlFunc(orderData.links.toString());
                  },
                  buttonColor: AppColors.primaryColor,
                  elevation: .5,
                  icon: const Icon(
                    Icons.open_in_new,
                    size: 22,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const Gap(12)
        ],
      ),
    );
  }

  Wrap productColorsWidgetList(List<String> colors) {
    log("Colors: $colors");
    return Wrap(
      spacing: 10,
      runSpacing: 8,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.end,
      runAlignment: WrapAlignment.start,
      children: colors.map((color) {
        return Container(
          decoration: BoxDecoration(
            border: Border.all(
              color: AppColors.borderGrey,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 28,
                  width: 28,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const Gap(8),
                BuildTextWidget(
                  color,
                  color: AppColors.blackText,
                )
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Container extraNoteCard(String extraNote) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      color: AppColors.light100,
      width: double.infinity,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: AppColors.infoYellow,
        ),
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 8.0,
            vertical: 16,
          ),
          child: Column(
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.sticky_note_2,
                  ),
                  Gap(8),
                  BuildTextWidget(
                    "Extra Note",
                    fontWeight: FontWeight.w500,
                  ),
                ],
              ),
              const Gap(8),
              BuildTextWidget(
                extraNote,
                textAlign: TextAlign.start,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEditAddressDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        final TextEditingController _phoneController = TextEditingController();
        final TextEditingController _addressNameController =
            TextEditingController();
        final FocusNode _nameFocusNode = FocusNode();
        final FocusNode _phoneFocusNode = FocusNode();

        // Initialize controllers with current values
        final watch = ref.watch(orderDetailsViewMdlProvider);
        if (watch.orderDetailsRes != null) {
          _addressNameController.text =
              watch.orderDetailsRes!.data!.addressName.toString();
          _phoneController.text =
              watch.orderDetailsRes!.data!.addressPhone.toString().trim();
        }

        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 8,
          backgroundColor: Colors.transparent,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Consumer(builder: (context, ref, _) {
              final read = ref.read(orderDetailsViewMdlProvider.notifier);
              final watch = ref.watch(orderDetailsViewMdlProvider);
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header with gradient
                  Container(
                    height: 70,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primaryColor,
                          AppColors.primaryColor.withOpacity(0.8)
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20),
                      ),
                    ),
                    child: Stack(
                      children: [
                        // Close button
                        Positioned(
                          right: 8,
                          top: 8,
                          child: InkWell(
                            onTap: () => Navigator.of(context).pop(),
                            borderRadius: BorderRadius.circular(30),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.close,
                                  color: Colors.white, size: 18),
                            ),
                          ),
                        ),
                        // Title
                        const Center(
                          child: Text(
                            "Edit Address Details",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Name Field
                        const Text(
                          "Customer Name",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.blackText,
                          ),
                        ),
                        const SizedBox(height: 8),
                        BuildTextFormField(
                          controller: _addressNameController,
                          hintText: "Enter full name",
                          onChanged: (_) {},
                          width: double.infinity,
                          prefixIcon: const Icon(Icons.person_outline,
                              color: AppColors.primaryColor),
                          focusNode: _nameFocusNode,
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          customDecoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _nameFocusNode.hasFocus
                                  ? AppColors.primaryColor
                                  : AppColors.borderGrey,
                              width: _nameFocusNode.hasFocus ? 1.5 : 1.0,
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Phone Field
                        const Text(
                          "Phone Number",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.blackText,
                          ),
                        ),
                        const SizedBox(height: 8),
                        BuildTextFormField(
                          controller: _phoneController,
                          hintText: "Enter 10-digit number",
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter phone number';
                            }
                            if (value.length != 10) {
                              return 'Enter a valid 10-digit phone number';
                            }
                            return null;
                          },
                          keyboardType: TextInputType.phone,
                          onChanged: (_) {},
                          width: double.infinity,
                          focusNode: _phoneFocusNode,
                          prefixIcon: const Icon(Icons.phone_android,
                              color: AppColors.primaryColor),
                          suffixIcon: const Icon(Icons.edit,
                              color: AppColors.primaryColor, size: 16),
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          customDecoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _phoneFocusNode.hasFocus
                                  ? AppColors.primaryColor
                                  : AppColors.borderGrey,
                              width: _phoneFocusNode.hasFocus ? 1.5 : 1.0,
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Address Preview Section
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Action Buttons
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.05),
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(20),
                        bottomRight: Radius.circular(20),
                      ),
                    ),
                    child: Row(
                      children: [
                        // Cancel Button
                        Expanded(
                          child: Container(
                            height: 48,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color: AppColors.grey40.withOpacity(0.3)),
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () => Navigator.of(context).pop(),
                                borderRadius: BorderRadius.circular(12),
                                child: const Center(
                                  child: Text(
                                    "CANCEL",
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.grey40,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        // Save Button
                        CustomElevatedButton(
                            text: "Save",
                            isLoading: watch.addressUpdating,
                            icon: const Icon(Icons.save),
                            onPressed: () {
                              FocusScope.of(context).unfocus();
                              // Validate fields
                              bool isValid = true;
                              String errorMessage = "";
                              if (_addressNameController.text.isEmpty) {
                                isValid = false;
                                errorMessage = "Name is required";
                              } else if (_phoneController.text.isEmpty) {
                                isValid = false;
                                errorMessage = "Phone number is required";
                              } else if (_phoneController.text.length != 10) {
                                isValid = false;
                                errorMessage =
                                    "Enter a valid 10-digit phone number";
                              }

                              if (isValid) {
                                read.updateAddress(context,
                                    addressName: _addressNameController.text,
                                    phone: _phoneController.text);
                              } else {
                                snackbar(context, errorMessage,
                                    snackType: SnackbarType.error);
                              }
                            })
                      ],
                    ),
                  ),
                ],
              );
            }),
          ),
        );
      },
    );
  }

  void _showEditOrderIdDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        final TextEditingController _editOrderIdController =
            TextEditingController();
        final FocusNode _orderIdFocusNode = FocusNode();

        // Initialize controller with current order ID value
        final watch = ref.watch(orderDetailsViewMdlProvider);
        if (watch.orderDetailsRes != null &&
            watch.orderDetailsRes!.data!.orderId != null) {
          _editOrderIdController.text =
              watch.orderDetailsRes!.data!.orderId.toString();
        }

        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 8,
          backgroundColor: Colors.transparent,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header with gradient
                Container(
                  height: 70,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.primaryColor,
                        AppColors.primaryColor.withOpacity(0.8)
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: Stack(
                    children: [
                      // Close button
                      Positioned(
                        right: 8,
                        top: 8,
                        child: InkWell(
                          onTap: () => Navigator.of(context).pop(),
                          borderRadius: BorderRadius.circular(30),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.close,
                                color: Colors.white, size: 18),
                          ),
                        ),
                      ),
                      // Title
                      const Center(
                        child: Text(
                          "Edit Order ID",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Order ID Field
                      const Text(
                        "Order ID",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.blackText,
                        ),
                      ),
                      const SizedBox(height: 8),
                      BuildTextFormField(
                        controller: _editOrderIdController,
                        validator: (value) {
                          if (watch.orderDetailsRes!.data!.service ==
                              'flipkart') {
                            if (value == null || value.isEmpty) {
                              return 'Please enter order id';
                            }
                            if (value.length < 20 ||
                                value.substring(0, 2) != 'OD') {
                              return 'Incorrect order id';
                            }
                          } else if (watch.orderDetailsRes!.data!.service ==
                              'amazon') {
                            if (value == null || value.isEmpty) {
                              return 'Please enter order id';
                            }
                            if (value.length < 17) {
                              return 'Incorrect order id';
                            }
                          } else if (watch.orderDetailsRes!.data!.service ==
                              'oneplus') {
                            if (value == null || value.isEmpty) {
                              return 'Please enter order id';
                            }
                            if (value.substring(0) != 'M') {
                              return 'Incorrect order id';
                            }
                          }
                          return null;
                        },
                        hintText:
                            "${watch.orderDetailsRes!.data!.service} order id",
                        onChanged: (_) {},
                        width: double.infinity,
                        prefixIcon: const Icon(Icons.receipt_long_outlined,
                            color: AppColors.primaryColor),
                        focusNode: _orderIdFocusNode,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        customDecoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          // border: Border.all(
                          //   color: _orderIdFocusNode.hasFocus
                          //       ? AppColors.primaryColor
                          //       : AppColors.borderGrey,
                          //   width: _orderIdFocusNode.hasFocus ? 1.5 : 1.0,
                          // ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Info text
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.primaryColor.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.primaryColor.withOpacity(0.2),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: AppColors.primaryColor,
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                "Please enter the correct order ID from your purchase confirmation.",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.primaryColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Action Buttons
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.05),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(20),
                      bottomRight: Radius.circular(20),
                    ),
                  ),
                  child: Row(
                    children: [
                      // Cancel Button
                      Expanded(
                        child: Container(
                          height: 48,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: AppColors.grey40.withOpacity(0.3)),
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () => Navigator.of(context).pop(),
                              borderRadius: BorderRadius.circular(12),
                              child: const Center(
                                child: Text(
                                  "CANCEL",
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.grey40,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Update Button
                      Expanded(
                        child: Consumer(
                          builder: (context, ref, child) {
                            final watch =
                                ref.watch(orderDetailsViewMdlProvider);
                            return Container(
                              height: 48,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                gradient: LinearGradient(
                                  colors: [
                                    AppColors.primaryColor,
                                    AppColors.primaryColor.withOpacity(0.8)
                                  ],
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color:
                                        AppColors.primaryColor.withOpacity(0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: watch.confirmOrderLoading == true
                                      ? null
                                      : () {
                                          // Validate field
                                          if (_editOrderIdController.text
                                              .trim()
                                              .isEmpty) {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                    "Order ID is required"),
                                                backgroundColor:
                                                    AppColors.red100,
                                              ),
                                            );
                                            return;
                                          }

                                          // Call the existing updateOrderId function from view model
                                          final read = ref.read(
                                              orderDetailsViewMdlProvider
                                                  .notifier);
                                          read.updateOrderId(
                                            context,
                                            orderId: _editOrderIdController.text
                                                .trim(),
                                          );

                                          Navigator.of(context).pop();
                                        },
                                  borderRadius: BorderRadius.circular(12),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      if (watch.confirmOrderLoading == true)
                                        const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2,
                                          ),
                                        )
                                      else
                                        const Icon(Icons.update,
                                            color: Colors.white, size: 18),
                                      const SizedBox(width: 8),
                                      Text(
                                        watch.confirmOrderLoading == true
                                            ? "UPDATING..."
                                            : "UPDATE",
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showEditOtpDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        final TextEditingController _editOtpController =
            TextEditingController();
        final FocusNode _otpFocusNode = FocusNode();

        // Initialize controller with current OTP value
        final watch = ref.watch(orderDetailsViewMdlProvider);
        if (watch.orderDetailsRes != null &&
            watch.orderDetailsRes!.data!.otp != null) {
          _editOtpController.text = watch.orderDetailsRes!.data!.otp.toString();
        }

        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 8,
          backgroundColor: Colors.transparent,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header with gradient
                Container(
                  height: 70,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.primaryColor,
                        AppColors.primaryColor.withOpacity(0.8)
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: const Row(
                    children: [
                      SizedBox(width: 20),
                      Icon(Icons.lock_outline, color: Colors.white, size: 24),
                      SizedBox(width: 12),
                      Text(
                        "Edit OTP",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),

                // Content
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Enter new OTP:",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.blackText,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // OTP Input Field
                      BuildTextFormField(
                        controller: _editOtpController,
                        focusNode: _otpFocusNode,
                        hintText: "Enter 4-6 digit OTP",
                        keyboardType: TextInputType.number,
                        onChanged: (value) {
                          // Optional: Add any real-time validation or formatting here
                        },
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return "OTP is required";
                          }
                          if (value.trim().length < 4) {
                            return "OTP must be at least 4 digits";
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 16),

                      // Info text
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.primaryColor.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.primaryColor.withOpacity(0.2),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: AppColors.primaryColor,
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                "This OTP will be used for delivery verification.",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.primaryColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Action Buttons
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.05),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(20),
                      bottomRight: Radius.circular(20),
                    ),
                  ),
                  child: Row(
                    children: [
                      // Cancel Button
                      Expanded(
                        child: Container(
                          height: 48,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: AppColors.grey40.withOpacity(0.3)),
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () => Navigator.of(context).pop(),
                              borderRadius: BorderRadius.circular(12),
                              child: const Center(
                                child: Text(
                                  "CANCEL",
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.grey40,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Update Button
                      Expanded(
                        child: Consumer(
                          builder: (context, ref, child) {
                            final watch =
                                ref.watch(orderDetailsViewMdlProvider);
                            return Container(
                              height: 48,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                gradient: LinearGradient(
                                  colors: [
                                    AppColors.primaryColor,
                                    AppColors.primaryColor.withOpacity(0.8)
                                  ],
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color:
                                        AppColors.primaryColor.withOpacity(0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: watch.otpUpdating == true
                                      ? null
                                      : () {
                                          // Validate field
                                          if (_editOtpController.text
                                              .trim()
                                              .isEmpty) {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              const SnackBar(
                                                content:
                                                    Text("OTP is required"),
                                                backgroundColor:
                                                    AppColors.red100,
                                              ),
                                            );
                                            return;
                                          }

                                          if (_editOtpController.text
                                                  .trim()
                                                  .length <
                                              4) {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                    "OTP must be at least 4 digits"),
                                                backgroundColor:
                                                    AppColors.red100,
                                              ),
                                            );
                                            return;
                                          }

                                          // Call the existing updateDeliveryOtp function from view model
                                          final read = ref.read(
                                              orderDetailsViewMdlProvider
                                                  .notifier);
                                          read.updateDeliveryOtp(
                                            context,
                                            otp: _editOtpController.text.trim(),
                                          );

                                          Navigator.of(context).pop();
                                        },
                                  borderRadius: BorderRadius.circular(12),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      if (watch.otpUpdating == true)
                                        const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2,
                                          ),
                                        )
                                      else
                                        const Icon(Icons.update,
                                            color: Colors.white, size: 18),
                                      const SizedBox(width: 8),
                                      Text(
                                        watch.otpUpdating == true
                                            ? "UPDATING..."
                                            : "UPDATE",
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showUpdateExpectedDeliveryDateDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        DateTime? selectedDate;
        final watch = ref.watch(orderDetailsViewMdlProvider);

        // Initialize with current expected delivery date if available
        if (watch.orderDetailsRes != null &&
            watch.orderDetailsRes!.data!.expectedDeliveryDate != null) {
          try {
            selectedDate = DateTime.parse(
                watch.orderDetailsRes!.data!.expectedDeliveryDate.toString());
          } catch (e) {
            selectedDate = DateTime.now().add(const Duration(days: 7));
          }
        } else {
          selectedDate = DateTime.now().add(const Duration(days: 7));
        }

        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              elevation: 8,
              backgroundColor: Colors.transparent,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      spreadRadius: 1,
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header with gradient
                    Container(
                      height: 70,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.primaryColor,
                            AppColors.primaryColor.withOpacity(0.8)
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(20),
                          topRight: Radius.circular(20),
                        ),
                      ),
                      child: const Row(
                        children: [
                          SizedBox(width: 20),
                          Icon(Icons.calendar_today,
                              color: Colors.white, size: 24),
                          SizedBox(width: 12),
                          Text(
                            "Update Expected Delivery Date",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Content
                    Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Select new expected delivery date:",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.blackText,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Date selection container
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.primaryColor.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.primaryColor.withOpacity(0.2),
                              ),
                            ),
                            child: InkWell(
                              onTap: () async {
                                final DateTime? pickedDate =
                                    await showDatePicker(
                                  context: context,
                                  initialDate: selectedDate ??
                                      DateTime.now()
                                          .add(const Duration(days: 7)),
                                  firstDate: DateTime.now(),
                                  lastDate: DateTime.now()
                                      .add(const Duration(days: 365)),
                                  builder: (context, child) {
                                    return Theme(
                                      data: Theme.of(context).copyWith(
                                        colorScheme: ColorScheme.light(
                                          primary: AppColors.primaryColor,
                                          onPrimary: Colors.white,
                                          surface: Colors.white,
                                          onSurface: Colors.black,
                                        ),
                                      ),
                                      child: child!,
                                    );
                                  },
                                );

                                if (pickedDate != null) {
                                  setState(() {
                                    selectedDate = pickedDate;
                                  });
                                }
                              },
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.calendar_month,
                                    color: AppColors.primaryColor,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      selectedDate != null
                                          ? "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}"
                                          : "Select Date",
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                        color: selectedDate != null
                                            ? AppColors.blackText
                                            : AppColors.grey40,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    Icons.arrow_drop_down,
                                    color: AppColors.primaryColor,
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 16),

                          // Info text
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Action Buttons
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 16),
                      decoration: BoxDecoration(
                        color: Colors.grey.withOpacity(0.05),
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(20),
                          bottomRight: Radius.circular(20),
                        ),
                      ),
                      child: Row(
                        children: [
                          // Cancel Button
                          Expanded(
                            child: Container(
                              height: 48,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: AppColors.grey40.withOpacity(0.3)),
                              ),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () => Navigator.of(context).pop(),
                                  borderRadius: BorderRadius.circular(12),
                                  child: const Center(
                                    child: Text(
                                      "CANCEL",
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.grey40,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          // Confirm Button
                          Expanded(
                            child: Consumer(
                              builder: (context, ref, child) {
                                final watch =
                                    ref.watch(orderDetailsViewMdlProvider);
                                return Container(
                                  height: 48,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    gradient: LinearGradient(
                                      colors: [
                                        AppColors.primaryColor,
                                        AppColors.primaryColor.withOpacity(0.8)
                                      ],
                                      begin: Alignment.centerLeft,
                                      end: Alignment.centerRight,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.primaryColor
                                            .withOpacity(0.3),
                                        blurRadius: 8,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      onTap:
                                          watch.confirmOrderLoading == true ||
                                                  selectedDate == null
                                              ? null
                                              : () {
                                                  // Call the existing updateExpectedDeliveryDate function from view model
                                                  final read = ref.read(
                                                      orderDetailsViewMdlProvider
                                                          .notifier);
                                                  read.updateExpectedDeliveryDate(
                                                    context,
                                                    expectedDeliveryTime:
                                                        selectedDate!,
                                                    idzoId: watch
                                                        .orderDetailsRes!
                                                        .data!
                                                        .id,
                                                  );

                                                  Navigator.of(context).pop();
                                                },
                                      borderRadius: BorderRadius.circular(12),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          if (watch.confirmOrderLoading == true)
                                            const SizedBox(
                                              width: 16,
                                              height: 16,
                                              child: CircularProgressIndicator(
                                                color: Colors.white,
                                                strokeWidth: 2,
                                              ),
                                            )
                                          else
                                            const Icon(Icons.check,
                                                color: Colors.white, size: 18),
                                          const SizedBox(width: 8),
                                          Text(
                                            watch.confirmOrderLoading == true
                                                ? "UPDATING..."
                                                : "CONFIRM",
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Container _adddressDetails(OrderResMdl data) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      width: double.infinity,
      color: AppColors.light100,
      child: Column(
        children: [
          const Gap(8),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              BuildTextWidget(
                "Address Details",
              ),
            ],
          ),
          const Gap(10),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              border: Border.all(
                color: AppColors.borderGrey,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                        child: BuildSelectableText(
                      data.addressName.toString(),
                      textAlign: TextAlign.start,
                    )),
                    InkWell(
                      onTap: () {
                        _showEditAddressDialog();
                      },
                      child: const BuildTextWidget(
                        "Edit",
                        fontWeight: FontWeight.w500,
                        color: AppColors.primaryColor,
                      ),
                    )
                  ],
                ),
                // SelectableText(p.addressName.text.replaceAll('name', '')),
                //       SelectableText(p.delBToPhone.text),
                //       SelectableText(order['addressLine1'].toString()),
                //       SelectableText(order['addressLine2'].toString()),
                //       SelectableText(order['addressLandmark'].toString()),
                //       SelectableText(order['pincode'].toString()),
                const Gap(8),

                BuildSelectableText(
                  '${data.addressLine1}\t'
                  '${data.addressLine2}\t'
                  '${data.addressLandmark}\t'
                  '${data.pincode}\n\n'
                  '${data.addressPhone}',
                  fontSize: 12,
                  textAlign: TextAlign.start,
                  color: AppColors.grey40,
                ),
              ],
            ),
          ),
          const Gap(8)
        ],
      ),
    );
  }

  Widget _addressDetailsCard(OrderResMdl orderDetails) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      width: double.infinity,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.light100,
          border: Border.all(color: AppColors.borderGrey),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(left: 10.0, top: 5),
              child: BuildTextWidget(
                "Address details",
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
            const Gap(16),
            Builder(builder: (context) {
              String userName = orderDetails.userName.toString();
              String addressName = orderDetails.addressName == 'your name '
                  ? 'name'
                  : orderDetails.addressName.toString().replaceAll(' ', '');

              bool? nameLeftPosition = addressName.contains('name') == false
                  ? null
                  : addressName.substring(0, 4).contains('name')
                      ? true
                      : false;

              String addressNameUi = nameLeftPosition == null
                  ? addressName
                  : nameLeftPosition == true
                      ? "$userName ${addressName.replaceAll('name', '')}"
                      : '$addressName $userName';

              String finalAddressName = addressNameUi.replaceAll('name', '');

              return BuildAddressRow("Name:", finalAddressName,
                  isHighlighted: _isNameHighlighted);
            }),
            const Gap(8),
            BuildAddressRow("Phone:", orderDetails.addressPhone,
                isHighlighted: _isPhoneHighlighted),
            const Gap(8),
            BuildAddressRow("Line 1:", orderDetails.addressLine1),
            const Gap(8),
            BuildAddressRow("Line 2:", orderDetails.addressLine2),
            const Gap(8),
            BuildAddressRow("Land Mark:", orderDetails.addressLandmark),
            const Gap(8),
            BuildAddressRow("Pin Code:", orderDetails.pincode,
                showDivider: false),
            const Gap(10)
          ],
        ),
      ),
    );
  }

  Widget buildOrderConfirmationForm({
    required TextEditingController orderIdController,
    required TextEditingController nameController,
    required TextEditingController addressNumberController,
    required int timeLeftInSeconds,
  }) {
    final watch = ref.watch(orderDetailsViewMdlProvider);
    final read = ref.read(orderDetailsViewMdlProvider.notifier);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: AppColors.light100,
      width: double.infinity,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.light100,
          border: Border.all(color: AppColors.borderGrey),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Form(
          key: _confirmOrderFormKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const BuildTextWidget(
                    "Enter Order Details",
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                  const Spacer(),
                  BuildSmallElevatedButton(
                    onPressed: () {
                      addressNumberController.text =
                          watch.orderDetailsRes!.data!.addressPhone.toString();
                      nameController.text =
                          watch.orderDetailsRes!.data!.addressName.toString();

                      // Trigger highlighting for 2 seconds
                      setState(() {
                        _isNameHighlighted = true;
                        _isPhoneHighlighted = true;
                      });

                      // Reset highlighting after 2 seconds
                      Future.delayed(const Duration(seconds: 2), () {
                        setState(() {
                          _isNameHighlighted = false;
                          _isPhoneHighlighted = false;
                        });
                      });
                    },
                    title: "Auto Fill",
                  )
                ],
              ),
              const SizedBox(height: 8),

              // Row(

              //   children: [
              //     Expanded(
              //       child: RadioListTile(
              //         value: "Own Account",

              //         groupValue: "Own Account", // Default selected value
              //         onChanged: (value) {},
              //         title: const BuildTextWidget(
              //           "Own Account",
              //           fontSize: 12,
              //         ),
              //       ),
              //     ),
              //     Expanded(
              //       child: RadioListTile(
              //         value: "Buyer Account",
              //         groupValue: "Own Account", // Default selected value
              //         onChanged: (value) {},
              //         title: const BuildTextWidget(
              //           "Buyer Account",
              //           fontSize: 12,
              //         ),
              //       ),
              //     ),
              //   ],
              // ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: orderIdController,
                validator: (value) {
                  if (watch.orderDetailsRes!.data!.service == 'flipkart') {
                    if (value == null || value.isEmpty) {
                      return 'Please enter order id';
                    }
                    if (value.length < 20 || value.substring(0, 2) != 'OD') {
                      return 'Incorrect order id';
                    }
                  } else if (watch.orderDetailsRes!.data!.service == 'amazon') {
                    if (value == null || value.isEmpty) {
                      return 'Please enter order id';
                    }
                    if (value.length < 17) {
                      return 'Incorrect order id';
                    }
                  } else if (watch.orderDetailsRes!.data!.service ==
                      'oneplus') {
                    if (value == null || value.isEmpty) {
                      return 'Please enter order id';
                    }
                    if (value.substring(0) != 'M') {
                      return 'Incorrect order id';
                    }
                  }
                  return null;
                },
                hintText: "${watch.orderDetailsRes!.data!.service} order id",
              ),
              const SizedBox(height: 12),
              _buildTextField(
                controller: nameController,
                hintText: "Name",
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter address name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              _buildTextField(
                controller: addressNumberController,
                hintText: "Number given in address",
                validator: (value) {
                  if (value == null || value.isEmpty || value.length < 10) {
                    return 'Please enter 10 digit phone number';
                  }
                  return null;
                },
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              CustomElevatedButton(
                text: "CONFIRM ORDER",
                buttonColor: AppColors.primaryColor,
                textColor: Colors.white,
                isLoading: watch.confirmOrderLoading,
                onPressed: () {
                  if (_confirmOrderFormKey.currentState!.validate()) {
                    read.confirmOrder(
                      context,
                      orderId: _orderIdController.text,
                      name: _nameController.text,
                      number: _addressNumberController.text,
                    );
                  }
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const BuildTextWidget(
                      "Time left:",
                      color: Colors.white,
                      fontWeight: FontWeight.w400,
                    ),
                    CountdownTimer(
                      initialSeconds: timeLeftInSeconds,
                      color: Colors.white,
                      fontWeight: FontWeight.w400,
                      fontSize: 14,
                      onTimerComplete: () {
                        read.timeOutOrder(context);
                      },
                    ),
                    const SizedBox(width: 8),
                    const BuildTextWidget(
                      "\t|",
                      color: Colors.white,
                      fontWeight: FontWeight.w400,
                    ),
                    const BuildTextWidget(
                      "\tCONFIRM ORDER",
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ],
                ),
              ),

              const Gap(10),
            ],
          ),
        ),
      ),
    );
  }

  Widget _disclaimerCard(OrderResMdl order) {
    double actualCashback5per = double.parse(order.commission ?? "0") * 2 / 100;

    double tdsFinalprice = ((double.parse(order.orderPrice ?? "0") -
            double.parse(order.cashback ?? "0") +
            double.parse(order.commission ?? "0"))) -
        actualCashback5per;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      color: AppColors.light100,
      width: double.infinity,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          color: AppColors.light100,
          border: Border.all(color: AppColors.borderGrey),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const BuildTextWidget(
                "Disclaimer",
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
              const Gap(10),
              BuildTextWidget(
                "2% TDS (Rs ${actualCashback5per.toInt()})(2% of commission) will be deducted on cash reward and rest amount will transferred to your bank account (Rs. ${tdsFinalprice.toInt()}) (Amount to pay - 2% of commission)",
                fontSize: 14,
                textAlign: TextAlign.start,
                color: AppColors.grey40,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _gstDetailsCard(OrderResMdl orderDetails) {
    return orderDetails.gst == true
        ? Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            color: AppColors.light100,
            width: double.infinity,
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 15),
              decoration: BoxDecoration(
                color: AppColors.light100,
                border: Border.all(color: AppColors.borderGrey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(left: 10.0, bottom: 15, top: 10),
                    child: BuildTextWidget(
                      "GST Details",
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  BuildAddressRow("GST Name:", orderDetails.gstName),
                  BuildAddressRow(
                    "GST Number",
                    orderDetails.gstNumber,
                    showDivider: false,
                  ),
                  const Gap(10),
                ],
              ),
            ),
          )
        : const SizedBox();
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        hintText: hintText,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
    );
  }

  Container cardDetailsAndPincodeCard(OrderResMdl orderDetails) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      color: AppColors.light100,
      width: double.infinity,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          border: Border.all(
            color: AppColors.borderGrey,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Row(
              children: [
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Icon(
                    Icons.credit_card,
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Gap(10),
                    const BuildTextWidget(
                      "Card To use",
                      fontSize: 12,
                    ),
                    const Gap(4),
                    BuildTextWidget(
                      orderDetails.card.toString(),
                      fontSize: 12,
                      color: AppColors.darkBlue,
                    ),
                  ],
                )
              ],
            ),
            const Divider(
              color: AppColors.borderGrey,
            ),
            Row(
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(
                    13.5,
                    13.5,
                    8,
                    13.5,
                  ),
                  child: BuildTextWidget(
                    "Pin Code:",
                  ),
                ),
                BuildTextWidget(
                  orderDetails.pincode.toString(),
                  color: AppColors.darkBlue,
                ),
                const Spacer(),
                const Icon(
                  Icons.content_copy,
                  size: 20,
                ),
                const Gap(16),
              ],
            )
          ],
        ),
      ),
    );
  }

  Row customPriceTagRow(
      Color primaryContainerColor,
      Color secondaryContainerColor,
      String title1,
      String price1,
      String title2,
      String price2) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 50,
            decoration: BoxDecoration(
              color: primaryContainerColor,
              borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(8), topLeft: Radius.circular(8)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                BuildTextWidget(
                  title1,
                  fontSize: 12,
                ),
                const Gap(2),
                BuildTextWidget(
                  "₹$price1",
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: 50,
            decoration: BoxDecoration(
              color: secondaryContainerColor,
              borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(8),
                  bottomRight: Radius.circular(8)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                BuildTextWidget(
                  title2,
                  fontSize: 12,
                  color: Colors.white,
                ),
                const Gap(2),
                BuildTextWidget(
                  '₹$price2',
                  fontSize: 14,
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget productPrimaryDetailsCard(
    Size size,
    OrderResMdl orderDetails, {
    required int statusIndex,
    required int timeLeftInSeconds,
  }) {
    var tag =
        "tag_${(orderDetails.service.toLowerCase()).replaceAll(' ', '_')}";
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Gap(8),
              SizedBox(
                height: 95,
                width: size.width - 77 - 40,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 18,
                      width: 73,
                      child: BuildSvgPicture(
                          assetPath: "asset/images/logos/$tag.svg",
                          placeholder: Text(
                            orderDetails.service.toString(),
                            style: const TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                                fontStyle: FontStyle.italic,
                                fontSize: 10),
                          )),
                    ),
                    const Gap(10),
                    BuildSelectableText(
                      orderDetails.name.toString(),
                      fontWeight: FontWeight.w400,
                      textAlign: TextAlign.start,
                    ),
                    const Gap(5),
                    BuildSelectableText("IDZO ID: ${orderDetails.id}",
                        fontSize: 10, color: AppColors.grey40),
                  ],
                ),
              ),
              Column(
                children: [
                  SizedBox(
                    height: 77,
                    width: 77,
                    child: BuildNetworkImage(
                      height: 77,
                      width: 77,
                      fit: BoxFit.contain,
                      imageUrl:
                          "https://idzo.in/app/uploads/deals/${orderDetails.dealId ?? ''}/photo.jpg",
                    ),
                  ),
                ],
              ),
            ],
          ),
          customPriceTagRow(
            AppColors.green20,
            AppColors.green100,
            "Order price",
            orderDetails.orderPrice.toString(),
            "Amount to recieve",
            orderDetails.toReceive.toString(),
          ),
          const Gap(20),
          Builder(builder: (context) {
            final watch = ref.watch(orderDetailsViewMdlProvider);
            return Column(
              children: [
                BuildStepWidget(
                  title: "Initiated",
                  date: formatDate(
                      date: watch.orderDetailsRes!.data!.createdTime,
                      format: "dd/MM/yyyy hh:mm a"),
                  isCompleted: statusIndex >= 1,
                  stepNumber: 1,
                  content: statusIndex == 1
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const BuildTextWidget("Time Left :",
                                fontSize: 12, color: AppColors.primaryColor),
                            const Gap(5),
                            CountdownTimer(
                              initialSeconds: timeLeftInSeconds,
                              color: AppColors.primaryColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ],
                        )
                      : null,
                ),
                BuildStepWidget(
                  title: "Ordered",
                  date: statusIndex >= 3
                      ? watch.orderDetailsRes!.data!.orderedTime.toString()
                      : "",
                  isCompleted: statusIndex >= 3,
                  stepNumber: 2,
                  content: statusIndex >= 3
                      ? InkWell(
                          onTap: () {
                            _showEditOrderIdDialog();
                          },
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              BuildTextWidget(
                                "Order Id : ${watch.orderDetailsRes!.data!.orderId}",
                                fontSize: 12,
                              ),
                              const Spacer(),
                              const BuildTextWidget(
                                "EDIT",
                                fontSize: 12,
                                color: AppColors.primaryColor,
                                fontWeight: FontWeight.w500,
                              ),
                              const Gap(10),
                            ],
                          ),
                        )
                      : null,
                ),
                BuildStepWidget(
                  title: "Shipped",
                  date: statusIndex >= 5
                      ? watch.orderDetailsRes!.data!.shippedTime.toString()
                      : "",
                  isCompleted: statusIndex >= 5,
                  stepNumber: 3,
                  content: statusIndex >= 5 &&
                          watch.orderDetailsRes!.data!.trackingId != "0"
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            InkWell(
                              onTap: () {
                                ref
                                    .read(orderDetailsViewMdlProvider.notifier)
                                    .trackOrderFunction(
                                      courier: watch
                                          .orderDetailsRes!.data!.courier
                                          .toString(),
                                      trackingId: watch
                                          .orderDetailsRes!.data!.trackingId
                                          .toString(),
                                    );
                              },
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 20.0),
                                child: Row(
                                  children: [
                                    BuildTextWidget(
                                      "${watch.orderDetailsRes!.data!.courier} :",
                                      color: Colors.blue,
                                      fontSize: 12,
                                      textAlign: TextAlign.start,
                                    ),
                                    const Gap(3),
                                    BuildTextWidget(
                                      "${watch.orderDetailsRes!.data!.trackingId}",
                                      color: Colors.blue,
                                      fontSize: 12,
                                      textAlign: TextAlign.start,
                                      decoration: TextDecoration.underline,
                                      // decorationColor: Colors.blue,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const Spacer(),
                            InkWell(
                              onTap: () {
                                _showEditTrackingIdDialog();
                              },
                              child: const Padding(
                                padding: EdgeInsets.only(left: 8.0, bottom: 30),
                                child: BuildTextWidget(
                                  "UPDATE",
                                  fontSize: 12,
                                  color: AppColors.primaryColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            const Gap(10),
                          ],
                        )
                      : null,
                ),
                BuildStepWidget(
                  title: "Out for delivery",
                  date: statusIndex >= 7
                      ? watch.orderDetailsRes!.data!.outForDeliveryTime
                          .toString()
                      : "",
                  isCompleted: statusIndex >= 7,
                  stepNumber: 4,
                  onTap: () {},
                  content: statusIndex >= 7
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            BuildTextWidget(
                              "OTP : ${watch.orderDetailsRes!.data!.otp}",
                              textAlign: TextAlign.start,
                              fontSize: 12,
                            ),
                            const Spacer(),
                            InkWell(
                              onTap: () {
                                _showEditOtpDialog();
                              },
                              child: const BuildTextWidget(
                                'EDIT',
                                textAlign: TextAlign.start,
                                fontSize: 12,
                                color: AppColors.primaryColor,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const Gap(10),
                          ],
                        )
                      : null,
                ),
                BuildStepWidget(
                  title: "Delivered",
                  date: watch.orderDetailsRes!.data!.deliveredTime.toString() !=
                          "null"
                      ? formatDate(
                          date: watch.orderDetailsRes!.data!.deliveredTime
                              .toString(),
                          format: "dd/MM/yyyy")
                      : "",
                  isCompleted: statusIndex >= 8 || statusIndex == 9,
                  stepNumber: 5,
                  onTap: () {
                    // Handle tap for the delivered step
                  },
                  content: statusIndex > 2
                      ? InkWell(
                          onTap: () {
                            _showUpdateExpectedDeliveryDateDialog();
                          },
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const BuildTextWidget(
                                "Expected Delivery : ",
                                fontSize: 12,
                                textAlign: TextAlign.start,
                              ),
                              BuildTextWidget(
                                watch
                                    .orderDetailsRes!.data!.expectedDeliveryDate
                                    .toString(),
                                fontSize: 12,
                                textAlign: TextAlign.start,
                                color: Colors.blue,
                              ),
                              const Spacer(),
                              const Icon(
                                Icons.calendar_month,
                                size: 20,
                                color: AppColors.primaryColor,
                              ),
                              const Gap(10),
                            ],
                          ),
                        )
                      : null,
                ),
                BuildStepWidget(
                  title: "Payment released",
                  date: statusIndex == 9
                      ? (watch.orderDetailsRes!.data!.paymentTime?.toString() ??
                          "")
                      : "",
                  isCompleted: statusIndex == 9,
                  stepNumber: 6,
                  isLast: true,
                ),
              ],
            );
          }),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Gap(10),
                const BuildTextWidget(
                  "Card:",
                  fontSize: 14,
                  color: AppColors.grey40,
                ),
                const Gap(4),
                BuildTextWidget(
                  orderDetails.deal?.card.toString() ?? "N/A",
                  fontSize: 14,
                  color: AppColors.blackText,
                ),
              ],
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Gap(10),
                const BuildTextWidget(
                  "Idzo Id :",
                  fontSize: 14,
                  color: AppColors.grey40,
                ),
                const Gap(4),
                BuildTextWidget(
                  orderDetails.id,
                  fontSize: 14,
                  color: AppColors.blackText,
                ),
              ],
            ),
          ),
          // if (statusIndex >= 3)
          //   Column(
          //     children: [
          //       const Divider(),
          //       Padding(
          //         padding: const EdgeInsets.all(8.0),
          //         child: Row(
          //           crossAxisAlignment: CrossAxisAlignment.start,
          //           children: [
          //             const Gap(10),
          //             const BuildTextWidget(
          //               "Order ID :",
          //               fontSize: 14,
          //               color: AppColors.grey40,
          //             ),
          //             const Gap(4),
          //             BuildTextWidget(
          //               orderDetails.orderId.toString(),
          //               fontSize: 14,
          //               color: AppColors.blackText,
          //             ),
          //             Spacer(),
          //             InkWell(
          //                 onTap: () {},
          //                 child: FaIcon(
          //                   FontAwesomeIcons.pencil,
          //                   size: 20,
          //                 ))
          //           ],
          //         ),
          //       ),
          //     ],
          //   ),

          if (statusIndex >= 5)
            Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: CustomElevatedButton(
                        text: "EDIT",
                        onPressed: () {
                          _showEditTrackingIdDialog();
                        },
                        elevation: 0,
                        color: AppColors.primaryColor,
                        buttonColor: AppColors.light60,
                      ),
                    ),
                    const Gap(20),
                    Expanded(
                      child: CustomElevatedButton(
                        text: "TRACK",
                        onPressed: () async {
                          await Clipboard.setData(ClipboardData(
                              text: orderDetails.trackingId.toString()));
                          var url = Uri.parse('https://www.bluedart.com/');
                          if (!await launchUrl(url,
                              mode: LaunchMode.inAppWebView)) {
                            throw 'link copied to clipboard';
                          }
                        },
                        elevation: 0,
                        color: AppColors.primaryColor,
                        buttonColor: AppColors.light60,
                      ),
                    )
                  ],
                )
              ],
            ),
        ],
      ),
    );
  }

  Widget tdsDetailsCard(
    OrderResMdl order,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.borderGrey.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with icon
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.info_outline,
                    color: Colors.amber.shade700,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const BuildTextWidget(
                  "TDS Information",
                  color: AppColors.blackText,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // TDS calculation details
            Builder(builder: (context) {
              double actualCashback5per =
                  double.parse(order.commission ?? "0") * 2 / 100;
              double tdsFinalprice = ((double.parse(order.orderPrice ?? "0") -
                      double.parse(order.cashback ?? "0") +
                      double.parse(order.commission ?? "0"))) -
                  actualCashback5per;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // TDS Amount highlight
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Colors.amber.shade200,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.account_balance_wallet_outlined,
                          color: Colors.amber.shade700,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        const BuildTextWidget(
                          "TDS Deduction: ",
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.blackText,
                        ),
                        BuildTextWidget(
                          "₹${actualCashback5per.toInt()}",
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Colors.amber.shade700,
                        ),
                        const BuildTextWidget(
                          " (2% of commission)",
                          fontSize: 12,
                          color: AppColors.grey40,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Final amount highlight
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Colors.green.shade200,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.payments_outlined,
                          color: Colors.green.shade700,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        const BuildTextWidget(
                          "Amount to Transfer: ",
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.blackText,
                        ),
                        BuildTextWidget(
                          "₹${tdsFinalprice.toInt()}",
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Colors.green.shade700,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Detailed explanation
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.receipt_long_outlined,
                              color: Colors.blue.shade600,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            const BuildTextWidget(
                              "Calculation Details:",
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.blackText,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const BuildTextWidget(
                          "2% TDS will be deducted from your commission as per tax regulations. The remaining amount will be transferred to your registered bank account.",
                          fontSize: 12,
                          color: AppColors.grey40,
                          textAlign: TextAlign.start,
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  Container earnCommissionCard(String commission) {
    return Container(
      color: AppColors.lightBlue,
      height: 36,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.account_balance_wallet,
            color: AppColors.textBlue,
            size: 18,
          ),
          const Gap(10),
          BuildTextWidget(
            "Earn ₹$commission commission.",
            color: AppColors.textBlue,
          )
        ],
      ),
    );
  }

  void _showEditTrackingIdDialog() async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        final FocusNode _trackingIdFocusNode = FocusNode();
        final FocusNode _courierNameFocusNode = FocusNode();

        // Initialize controllers with current values

        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 8,
          backgroundColor: Colors.transparent,
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.8,
              maxWidth: MediaQuery.of(context).size.width - 40,
            ),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    spreadRadius: 1,
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Consumer(builder: (context, reference, _) {
                final watch = reference.watch(orderDetailsViewMdlProvider);
                final read =
                    reference.read(orderDetailsViewMdlProvider.notifier);

                if (watch.orderDetailsRes != null &&
                    watch.orderDetailsRes!.data!.trackingId != null) {
                  _editTrackingIdController.text =
                      watch.orderDetailsRes!.data!.trackingId.toString();
                }

                // Set initial courier selection from the current order data

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header with gradient
                    Container(
                      height: 70,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.primaryColor,
                            AppColors.primaryColor.withOpacity(0.8)
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(20),
                          topRight: Radius.circular(20),
                        ),
                      ),
                      child: Stack(
                        children: [
                          // Close button
                          Positioned(
                            right: 8,
                            top: 8,
                            child: InkWell(
                              onTap: () => Navigator.of(context).pop(),
                              borderRadius: BorderRadius.circular(30),
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.close,
                                    color: Colors.white, size: 18),
                              ),
                            ),
                          ),
                          // Title
                          const Center(
                            child: Text(
                              "Edit Tracking Details",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    Flexible(
                      child: SingleChildScrollView(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
                          child: Form(
                            key: _editTrackingIdFormKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Courier Dropdown
                                const Text(
                                  "Select Courier",
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.blackText,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: AppColors.borderGrey,
                                      width: 1.0,
                                    ),
                                  ),
                                  child: OutlinedDropdownButton(
                                    value: watch.selectedCourier,
                                    items: watch.couriers,
                                    hintText: "Select Courier",
                                    onChanged: (val) {
                                      read.selectCourier(val.toString());
                                      // setState(() {
                                      //   watch.selectedCourier = val.toString();
                                      //   watch.cour =
                                      //       watch.selectedCourier == "Other";
                                      // });
                                    },
                                  ),
                                ),

                                const SizedBox(height: 20),

                                // Conditional Courier Name Field
                                if (watch.selectedCourier == "Other") ...[
                                  const Text(
                                    "Courier Name",
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.blackText,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  BuildTextFormField(
                                    controller: _editCourierNameController,
                                    hintText: "Enter courier name",
                                    onChanged: (_) {},
                                    width: double.infinity,
                                    prefixIcon: const Icon(Icons.local_shipping,
                                        color: AppColors.primaryColor),
                                    focusNode: _courierNameFocusNode,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 4),
                                    customDecoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: _courierNameFocusNode.hasFocus
                                            ? AppColors.primaryColor
                                            : AppColors.borderGrey,
                                        width: _courierNameFocusNode.hasFocus
                                            ? 1.5
                                            : 1.0,
                                      ),
                                    ),
                                    validator: (value) {
                                      if (watch.selectedCourier == "Other" &&
                                          (value == null || value.isEmpty)) {
                                        return 'Please enter courier name';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 20),
                                ],

                                // Tracking ID Field
                                const Text(
                                  "Tracking ID",
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.blackText,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                BuildTextFormField(
                                  controller: _editTrackingIdController,
                                  hintText: "Enter tracking ID",
                                  onChanged: (_) {},
                                  width: double.infinity,
                                  prefixIcon: const Icon(Icons.track_changes,
                                      color: AppColors.primaryColor),
                                  focusNode: _trackingIdFocusNode,
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 4),
                                  customDecoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: _trackingIdFocusNode.hasFocus
                                          ? AppColors.primaryColor
                                          : AppColors.borderGrey,
                                      width: _trackingIdFocusNode.hasFocus
                                          ? 1.5
                                          : 1.0,
                                    ),
                                  ),
                                  validator: (value) {
                                    if (!isTrackingIdValid(
                                        watch.selectedCourier,
                                        _editTrackingIdController.text)) {
                                      return 'Please enter valid tracking id';
                                    }
                                    return null;
                                  },
                                ),

                                const SizedBox(height: 24),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Action Buttons
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 16),
                      decoration: BoxDecoration(
                        color: Colors.grey.withOpacity(0.05),
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(20),
                          bottomRight: Radius.circular(20),
                        ),
                      ),
                      child: Row(
                        children: [
                          // Cancel Button
                          Expanded(
                            child: Container(
                              height: 48,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: AppColors.grey40.withOpacity(0.3)),
                              ),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () => Navigator.of(context).pop(),
                                  borderRadius: BorderRadius.circular(12),
                                  child: const Center(
                                    child: Text(
                                      "CANCEL",
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.grey40,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          // Update Button
                          Expanded(
                            child: Container(
                              height: 48,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                gradient: LinearGradient(
                                  colors: [
                                    AppColors.primaryColor,
                                    AppColors.primaryColor.withOpacity(0.8)
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                              ),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () {
                                    if (_editTrackingIdFormKey.currentState!
                                        .validate()) {
                                      // If the form is valid, proceed with update
                                      read.updateTrackingDetails(
                                        context,
                                        trackingId:
                                            _editTrackingIdController.text,
                                        courier: watch.selectedCourier,
                                        courierName: watch.selectedCourier ==
                                                "Other"
                                            ? _editCourierNameController.text
                                            : null,
                                      );
                                    }
                                  },
                                  borderRadius: BorderRadius.circular(12),
                                  child: Center(
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        if (watch.trackingIdDialogueUpdating ==
                                            true)
                                          const SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(
                                              color: Colors.white,
                                              strokeWidth: 2,
                                            ),
                                          )
                                        else
                                          const Icon(Icons.update,
                                              color: Colors.white, size: 18),
                                        const SizedBox(width: 8),
                                        Text(
                                          watch.trackingIdDialogueUpdating ==
                                                  true
                                              ? "UPDATING..."
                                              : "UPDATE",
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
        );
      },
    );
  }
}

class SpendContainer extends StatelessWidget {
  final String? spendText;
  final String? spendAmount;
  final Color? spendAmountColor;
  final String? fromText1;
  final String? fromAmount1;
  final Color? fromAmountColor1;
  final String? fromText2;
  final String? fromAmount2;
  final Color? fromAmountColor2;
  final String? fromText3;
  final String? fromAmount3;
  final Color? borderColor;

  // Customization for the icon and circle
  final Widget? icon;

  final Color? circleColor;
  final double? iconSize;

  const SpendContainer({
    super.key,
    this.spendText,
    this.spendAmount,
    this.spendAmountColor,
    this.fromText1,
    this.fromAmount1,
    this.fromAmountColor1,
    this.fromText2,
    this.fromAmount2,
    this.fromAmountColor2,
    this.fromText3,
    this.fromAmount3,
    this.borderColor,
    // Customizable icon and CircleAvatar
    this.icon,
    this.circleColor,
    this.iconSize,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 117,
      width: 158,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        border: Border.all(
          color: borderColor ??
              const Color(0xFFE0E0E0), // Default border color if not provided
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          const Spacer(),
          BuildTextWidget(
            spendText ?? "", // No default value, can be null
            fontSize: 12,
          ),
          const Gap(6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              BuildTextWidget(
                spendAmount ?? "", // No default value
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: spendAmountColor ??
                    Colors.red, // Default red color for spend amount
              ),
              const Gap(4),
              CircleAvatar(
                  backgroundColor: circleColor ??
                      const Color(
                          0xffFFEBEB), // Default background color for CircleAvatar
                  radius: 10,
                  child: icon),
            ],
          ),
          const Spacer(),
          const Divider(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    BuildTextWidget(
                      fromText1 ?? "", // No default value
                      color: AppColors.grey40, // Default grey40 color for text
                      fontSize: 10,
                    ),
                    BuildTextWidget(
                      fromAmount1 ?? "", // No default value
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ],
                ),
                const Divider(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    BuildTextWidget(
                      fromText2 ?? "", // No default value
                      fontSize: 10,
                      color: AppColors.grey40,
                    ),
                    BuildTextWidget(
                      fromAmount2 ?? "", // No default value
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: fromAmountColor2 ??
                          const Color(0xff0D8945), // Default green color
                    ),
                  ],
                ),
                if (fromText3 != null &&
                    fromAmount3 != null) // Check if not null
                  Column(
                    children: [
                      const Divider(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          BuildTextWidget(
                            fromText3 ?? "", // No default value
                            color: AppColors.grey40,
                            fontSize: 10,
                          ),
                          BuildTextWidget(
                            fromAmount3 ?? "", // No default value
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                          ),
                        ],
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class BuildAddressRow extends StatefulWidget {
  final String label;
  final String? value;
  final bool showDivider;
  final bool isHighlighted;

  const BuildAddressRow(
    this.label,
    this.value, {
    this.showDivider = true,
    this.isHighlighted = false,
    super.key,
  });

  @override
  State<BuildAddressRow> createState() => _BuildAddressRowState();
}

class _BuildAddressRowState extends State<BuildAddressRow> {
  Color _bgColor = Colors.transparent;

  void _onCopy() {
    Clipboard.setData(ClipboardData(text: widget.value.toString()));
    setState(() {
      _bgColor = AppColors.primaryColor.withAlpha((.1 * 255).toInt());
    });
    Future.delayed(const Duration(milliseconds: 500), () {
      setState(() {
        _bgColor = Colors.transparent;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    // Use light red color if highlighted, otherwise use the copy color or transparent
    Color currentBgColor = widget.isHighlighted
        ? Colors.green.withAlpha((.2 * 255).toInt())
        : _bgColor;

    return Column(
      children: [
        Container(
          color: currentBgColor,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  flex: 2,
                  child: BuildTextWidget(
                    widget.label,
                    textAlign: TextAlign.start,
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
                Expanded(
                  flex: 5,
                  child: BuildTextWidget(
                    widget.value.toString(),
                    fontSize: 14,
                    textAlign: TextAlign.start,
                    color: AppColors.grey40,
                  ),
                ),
                const Icon(
                  Icons.copy,
                  size: 18,
                ),
              ],
            ),
          ),
        ),
        if (widget.showDivider)
          const Divider(
            color: AppColors.borderGrey,
          ),
      ],
    );
  }
}
