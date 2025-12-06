// ignore_for_file: unused_local_variable

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:idzo_lite/app/core/utils/app_colors.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_selectable_text.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_text_widget.dart';
import 'package:idzo_lite/app/core/utils/widgets/buildsnackbar.dart';
import 'package:idzo_lite/app/core/utils/widgets/copy_icon_widget.dart';
import 'package:idzo_lite/app/core/utils/widgets/custom_elevated_button.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:idzo_lite/app/screens/orders/view_model/order_details_view_mdl.dart';
import 'package:shimmer/shimmer.dart';

class AndroidWebViewScreen extends HookConsumerWidget {
  final String id;
  final String title;
  final Uri link;
  final String productTitle;
  final String? actualPrice;
  final String? orderPrice;
  final String? commission;
  final String? expectedDeliveryTime;
  final String? name;
  final String? line1;
  final String? line2;
  final String? phoneNumber;
  final String? pincode;
  final String? landMark;
  final String? cashBack;
  final bool gst;
  final String? gstName;
  final String? gstNo;

  const AndroidWebViewScreen(
      {super.key,
      required this.id,
      required this.gst,
      required this.title,
      required this.link,
      required this.productTitle,
      required this.actualPrice,
      required this.orderPrice,
      required this.commission,
      required this.gstName,
      required this.gstNo,
      required this.expectedDeliveryTime,
      required this.name,
      required this.line1,
      required this.line2,
      required this.phoneNumber,
      required this.pincode,
      required this.landMark,
      required this.cashBack});

  Future reqPermission() async {
    if (await Permission.locationWhenInUse.serviceStatus.isDisabled) {
      await Permission.location.request();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Using hooks for state management
    final webProgress = useState<double>(0.0);
    final confirmOrNextButton = useState<int>(0);
    final stopRepeating = useState<bool>(false);

    // Provide ticker for animations (fixes Tooltip ticker issue)
    useSingleTickerProvider();

    // Using hooks for controllers and focus nodes
    final pageController = usePageController(initialPage: 0);
    final pageController2 = usePageController(initialPage: 0);
    final adminAccountController = useTextEditingController();
    final addressNameController = useTextEditingController();
    final orderIdController = useTextEditingController();
    final delBToPhoneController = useTextEditingController();
    final formKey = useMemoized(() => GlobalKey<FormState>());
    final focusNodeOrderId = useFocusNode();
    final focusNodePhone = useFocusNode();
    final focusNodeName = useFocusNode();

    // Initialize order details on first build
    useEffect(() {
      reqPermission();

      WidgetsBinding.instance.addPostFrameCallback((_) {
        final read = ref.read(orderDetailsViewMdlProvider.notifier);
        read.fetchOrderDetails(id);

        if (gst) {
          snackbar(
            context,
            "Make sure to provide the given GST details while placing the order to get the commission. Invoice is necessary for this order.",
          );
        }
        confirmOrNextButton.value = 0;
      });

      return null;
    }, []);

    String? account;
    final width = MediaQuery.of(context).size.width;
    print("Gst value is : $gst");

    List<Widget> productTabBarItems = [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            // const SizedBox(
            //   height: 10,
            // ),
            BuildTextWidget(productTitle,
                fontSize: 15, color: AppColors.grey40),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                BuildTextWidget("Earn ", color: AppColors.grey40),
                const SizedBox(
                  width: 10,
                ),
                BuildTextWidget(
                  "$commission",
                ),
              ],
            ),
            // const SizedBox(
            //   height: 10,
            // ),

            // const SizedBox(
            //   height: 10,
            // ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                BuildTextWidget('Actual Price', color: AppColors.grey40),
                BuildTextWidget(actualPrice.toString()),
                const SizedBox(
                  width: 5,
                ),
                BuildTextWidget('Order Price', color: AppColors.grey40),
                BuildTextWidget(orderPrice.toString()),
              ],
            ),
            // const SizedBox(
            //   height: 10,
            // ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                BuildTextWidget('Cashback', color: Colors.green),
                BuildTextWidget(cashBack.toString(), color: AppColors.grey40),
                const SizedBox(
                  width: 5,
                ),
                InkWell(
                  onTap: () => {
                    pageController.nextPage(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.linear,
                    )
                  },
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      BuildTextWidget(
                          gst == false ? "Address details " : "Gst Details ",
                          color: AppColors.primaryColor),
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 16,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),

      //index 1

      if (gst == true)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
          child: Column(
            children: [
              BuildTextWidget("(Note: You can copy text by tapping)",
                  // color: lightBlack
                  // ,
                  fontSize: 10),
              BuildSelectableText(
                "GST details",
                fontSize: 15,
                // color: lightBlack,
                height: 3,
              ),
              InkWell(
                onTap: () async {
                  await Clipboard.setData(
                    ClipboardData(text: gstName.toString()),
                  );
                },
                child: Row(
                  children: [
                    BuildTextWidget(
                      "Gst Name",
                    ),
                    const SizedBox(
                      width: 25,
                    ),
                    BuildTextWidget(
                      gstName.toString(),
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    const Icon(Icons.copy, size: 16)
                  ],
                ),
              ),
              const SizedBox(
                height: 5,
              ),
              InkWell(
                onTap: () async {
                  await Clipboard.setData(
                    ClipboardData(text: gstNo.toString()),
                  );
                },
                child: Row(
                  children: [
                    BuildSelectableText(
                      "Gst Number",
                    ),
                    const SizedBox(
                      width: 25,
                    ),
                    BuildSelectableText(
                      gstNo.toString(),
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    // copyIcon()
                  ],
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  const Spacer(),
                  InkWell(
                    onTap: () => {
                      pageController.nextPage(
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.linear,
                      )
                    },
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        BuildTextWidget(
                          "Address details ",
                          color: AppColors.primaryColor,
                        ),
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(
                height: 10,
              )
            ],
          ),
        ),

      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: SingleChildScrollView(
          child: DefaultTextStyle(
            style: const TextStyle(color: AppColors.primaryColor),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                BuildTextWidget("(Note: You can copy text by tapping)",
                    color: AppColors.grey40, fontSize: 10),
                const SizedBox(
                  height: 8,
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    //phone and name
                    const SizedBox(
                      height: 5,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        InkWell(
                          onTap: () async {
                            await Clipboard.setData(
                                ClipboardData(text: name.toString()));
                          },
                          child: Row(
                            children: [
                              SizedBox(
                                width: 140,
                                child: Text.rich(
                                  TextSpan(
                                    text: 'Name:',
                                    style: const TextStyle(color: Colors.black),
                                    children: [
                                      TextSpan(
                                        text: name,
                                        style: const TextStyle(
                                            color: AppColors.primaryColor),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const CopyIconWidget()
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: () async {
                            await Clipboard.setData(
                                ClipboardData(text: phoneNumber ?? 'not set'));
                          },
                          child: Row(
                            children: [
                              SizedBox(
                                width: 140,
                                child: Text.rich(TextSpan(
                                    text: 'Phone:',
                                    style: const TextStyle(color: Colors.black),
                                    children: [
                                      TextSpan(
                                          text: phoneNumber ?? 'not set',
                                          style: const TextStyle(
                                              color: AppColors.primaryColor))
                                    ])),
                              ),
                              const CopyIconWidget()
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(
                      height: 5,
                    ),
                    //line 1 and 2
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        InkWell(
                          onTap: () async {
                            await Clipboard.setData(
                                ClipboardData(text: line1.toString()));
                          },
                          child: Row(
                            children: [
                              SizedBox(
                                width: 140,
                                child: Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Text.rich(TextSpan(
                                      text: 'Line1:',
                                      style:
                                          const TextStyle(color: Colors.black),
                                      children: [
                                        TextSpan(
                                            text: line1,
                                            style: const TextStyle(
                                                color: AppColors.primaryColor))
                                      ])),
                                ),
                              ),
                              const CopyIconWidget()
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: () async {
                            await Clipboard.setData(
                                ClipboardData(text: line2.toString()));
                          },
                          child: Row(
                            children: [
                              SizedBox(
                                width: 140,
                                child: Padding(
                                  padding: const EdgeInsets.only(
                                      right: 8, bottom: 8),
                                  child: Text.rich(TextSpan(
                                      text: 'Line2:',
                                      style:
                                          const TextStyle(color: Colors.black),
                                      children: [
                                        TextSpan(
                                            text: line2,
                                            style: const TextStyle(
                                                color: AppColors.primaryColor))
                                      ])),
                                ),
                              ),
                              const CopyIconWidget()
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(
                      height: 5,
                    ),
                    //pincode and landmark
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        InkWell(
                          onTap: () async {
                            await Clipboard.setData(
                                ClipboardData(text: pincode.toString()));
                          },
                          child: Row(
                            children: [
                              SizedBox(
                                width: 140,
                                child: Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: InkWell(
                                    child: Text.rich(TextSpan(
                                        text: 'Pin code:',
                                        style: const TextStyle(
                                            color: Colors.black),
                                        children: [
                                          TextSpan(
                                              text: pincode,
                                              style: const TextStyle(
                                                  color:
                                                      AppColors.primaryColor))
                                        ])),
                                  ),
                                ),
                              ),
                              const CopyIconWidget()
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: () async {
                            await Clipboard.setData(
                                ClipboardData(text: landMark.toString()));
                          },
                          child: Row(
                            children: [
                              SizedBox(
                                width: 140,
                                child: Text.rich(TextSpan(
                                    text: 'Landmark:',
                                    style: const TextStyle(color: Colors.black),
                                    children: [
                                      TextSpan(
                                          text: landMark.toString(),
                                          style: const TextStyle(
                                              color: AppColors.primaryColor))
                                    ])),
                              ),
                              const CopyIconWidget()
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(
                      height: 5,
                    ),
                  ],
                ),

                //name and phone number
                // Row(
                //   // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                //   children: [
                //     SizedBox(
                //       width: width / 2 - 10,
                //       child: Text.rich(
                //         onTap: () async {
                //           await Clipboard.setData(
                //               ClipboardData(text: widget.name.toString()));
                //         },
                //         TextSpan(
                //           text: 'Name:',
                //           style: const TextStyle(color: Colors.black),
                //           children: [
                //             TextSpan(
                //                 text: widget.name,
                //                 style: const TextStyle(color: blue2))
                //           ],
                //         ),
                //       ),
                //     ),
                //     SizedBox(
                //       width: width / 2 - 10,
                //       child: InkWell(
                //         child: Text.rich(onTap: () async {
                //           await Clipboard.setData(
                //               ClipboardData(text: widget.pincode.toString()));
                //         },
                //             TextSpan(
                //                 text: 'Pin code:',
                //                 style: const TextStyle(color: Colors.black),
                //                 children: [
                //                   TextSpan(
                //                       text: widget.pincode.toString(),
                //                       style: const TextStyle(color: blue2))
                //                 ])),
                //       ),
                //     ),
                //   ],
                // ),

                // const SizedBox(
                //   height: 8,
                // ), //line 1 AND line 2
                // Row(
                //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                //   children: [
                //     SizedBox(
                //       width: width / 2 - 10,
                //       child: Text.rich(onTap: () async {
                //         await Clipboard.setData(
                //             ClipboardData(text: widget.line1.toString()));
                //       },
                //           TextSpan(
                //               text: 'Line1:',
                //               style: const TextStyle(color: Colors.black),
                //               children: [
                //                 TextSpan(
                //                     text: widget.line1.toString(),
                //                     style: const TextStyle(color: blue2))
                //               ])),
                //     ),
                //     SizedBox(
                //       width: width / 2 - 10,
                //       child: Text.rich(onTap: () async {
                //         await Clipboard.setData(
                //             ClipboardData(text: widget.line2.toString()));
                //       },
                //           TextSpan(
                //               text: 'Line2:',
                //               style: const TextStyle(color: Colors.black),
                //               children: [
                //                 TextSpan(
                //                     text: widget.line2,
                //                     style: const TextStyle(color: blue2))
                //               ])),
                //     ),
                //   ],
                // ),
                // //pincode and Landmark

                // const SizedBox(
                //   height: 8,
                // ),
                // Row(
                //   children: [
                //     SizedBox(
                //       width: width / 2 - 10,
                //       child: Text.rich(onTap: () async {
                //         await Clipboard.setData(
                //             ClipboardData(text: widget.landMark.toString()));
                //       },
                //           TextSpan(
                //               text: 'Landmark:',
                //               style: const TextStyle(color: Colors.black),
                //               children: [
                //                 TextSpan(
                //                     text: widget.landMark.toString(),
                //                     style: const TextStyle(color: blue2))
                //               ])),
                //     ),
                //     Text.rich(onTap: () async {
                //       await Clipboard.setData(
                //           ClipboardData(text: widget.phoneNumber.toString()));
                //     },
                //         TextSpan(
                //             text: 'Phone:',
                //             style: const TextStyle(color: Colors.black),
                //             children: [
                //               TextSpan(
                //                   text: widget.phoneNumber.toString(),
                //                   style: const TextStyle(color: blue2))
                //             ])),
                //   ],
                // ),
              ],
            ),
          ),
        ),
      ),
    ];

    final read = ref.read(orderDetailsViewMdlProvider.notifier);
    final watch = ref.watch(orderDetailsViewMdlProvider);

    return Scaffold(
        resizeToAvoidBottomInset: false,
        body: Consumer(builder: (context, ref, child) {
          final orderWatch = ref.watch(orderDetailsViewMdlProvider);

          if (orderWatch.orderDetailsRes == null) {
            return SafeArea(
              child: Column(
                children: [
                  SafeArea(
                    child: Container(
                      width: double.infinity,
                      color: Colors.white,
                      height: 120,
                      child: Shimmer.fromColors(
                        baseColor: Colors.grey.shade300,
                        highlightColor: Colors.grey.shade100,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
                          child: Container(
                            decoration: const BoxDecoration(
                                borderRadius:
                                    BorderRadius.all(Radius.circular(10)),
                                color: Colors.white),
                            height: 40,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(), // Empty container while loading
                  ),
                ],
              ),
            );
          }

          final order = orderWatch.orderDetailsRes!.data!;

          // Initialize controllers with order data
          if (stopRepeating.value == false) {
            addressNameController.text = order.addressName ?? '';
            WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
              stopRepeating.value = true;
            });
          }

          String? trackingIdValid(String? value) {
            if (order.service == 'flipkart') {
              if (value == null || value.isEmpty) {
                return 'Order ID is required';
              }
              if (value.length < 20 || value.substring(0, 2) != 'OD') {
                return 'Invalid Flipkart order ID format';
              }
            } else if (order.service == 'amazon') {
              if (value == null || value.isEmpty) {
                return 'Order ID is required';
              }
              if (value.length < 17) {
                return 'Invalid Amazon order ID format';
              }
            } else if (order.service == 'oneplus') {
              if (value == null || value.isEmpty) {
                return 'Order ID is required';
              }
              if (value.length != 19 || !value.startsWith('M')) {
                return 'Invalid OnePlus order ID format';
              }
            }
            return null;
          }

          List<Widget> productDetailsUpdationWidgets = [
            SizedBox(
              child: TextFormField(
                focusNode: focusNodeOrderId,
                controller: orderIdController,
                style: const TextStyle(fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Enter ${order.service} order Id here',
                  hintStyle: const TextStyle(fontSize: 13),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                  // filled: true,
                  fillColor: Colors.grey.shade100,
                ),
                validator: trackingIdValid,
              ),
            ),
            SizedBox(
              child: TextFormField(
                focusNode: focusNodePhone,
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.digitsOnly
                ],
                style: const TextStyle(fontSize: 14),
                decoration: const InputDecoration(
                  hintText: 'Enter number given in address',
                  hintStyle: TextStyle(fontSize: 13),
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Color(0xFFF5F5F5),
                ),
                controller: delBToPhoneController,
                onChanged: (value) {
                  // Mobile validation logic can be handled here
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Phone number is required';
                  }
                  if (value.length < 10) {
                    return 'Phone number must be at least 10 digits';
                  }
                  return null;
                },
                keyboardType: TextInputType.number,
              ),
            ),
            SizedBox(
              child: TextFormField(
                focusNode: focusNodeName,
                style: const TextStyle(fontSize: 14),
                decoration: const InputDecoration(
                  hintText: 'Enter name given in address',
                  hintStyle: TextStyle(fontSize: 13),
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Color(0xFFF5F5F5),
                ),
                controller: addressNameController,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Name is required';
                  }
                  return null;
                },
              ),
            ),
          ];

          return SafeArea(
            child: Column(
              children: [
                // AppBar contents moved to body as a row
                SafeArea(
                  child: Container(
                    height: 120,
                    padding: EdgeInsets.only(top: 10),
                    color: Colors.white,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Back button
                        IconButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                          icon: const Icon(Icons.arrow_back, size: 22),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                        // Form content (previously title)
                        Expanded(
                          child: Form(
                            key: formKey,
                            child: SizedBox(
                              child: Column(
                                children: [
                                  SizedBox(
                                    height: 75,
                                    child: PageView.builder(
                                      controller: pageController2,
                                      onPageChanged: (value) {
                                        confirmOrNextButton.value = value;
                                        print("value is $value");
                                        switch (value) {
                                          case 0:
                                            focusNodePhone.unfocus();
                                            focusNodeOrderId.requestFocus();
                                            break;
                                          case 1:
                                            focusNodeOrderId.unfocus();
                                            focusNodePhone.unfocus();
                                            focusNodePhone.requestFocus();
                                            break;
                                          case 2:
                                            focusNodePhone.unfocus();
                                            focusNodeName.requestFocus();
                                            break;
                                          default:
                                        }
                                        print(
                                          "value is changed${confirmOrNextButton.value}",
                                        );
                                      },
                                      itemCount:
                                          productDetailsUpdationWidgets.length,
                                      itemBuilder: (context, index) => Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 16.0),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            productDetailsUpdationWidgets[
                                                index],
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(top: 10),
                                    child: Center(
                                      child: SizedBox(
                                        height: 15,
                                        child: ListView.builder(
                                          shrinkWrap: true,
                                          physics:
                                              const NeverScrollableScrollPhysics(),
                                          scrollDirection: Axis.horizontal,
                                          itemCount:
                                              productDetailsUpdationWidgets
                                                  .length,
                                          itemBuilder: (context, listIndex) =>
                                              Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 2),
                                            child: Center(
                                              child: Container(
                                                height: 3,
                                                width:
                                                    confirmOrNextButton.value ==
                                                            listIndex
                                                        ? 16
                                                        : 6,
                                                decoration: BoxDecoration(
                                                  color: confirmOrNextButton
                                                              .value ==
                                                          listIndex
                                                      ? AppColors.blackText
                                                      : Color(0xffD9D9D9),
                                                  borderRadius:
                                                      BorderRadius.circular(2),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                                ],
                              ),
                            ),
                          ),
                        ),
                        // Action button (previously actions)
                        Padding(
                          padding: const EdgeInsets.only(right: 8.0, top: 10),
                          child: SizedBox(
                            height: 36,
                            child: CustomElevatedButton(
                              isLoading: ref
                                  .watch(orderDetailsViewMdlProvider)
                                  .confirmOrderLoading,
                              text: () {
                                bool isOrderIdValid =
                                    trackingIdValid(orderIdController.text) ==
                                        null;
                                bool isPhoneValid =
                                    delBToPhoneController.text.length >= 10;
                                bool isNameValid =
                                    addressNameController.text.isNotEmpty;

                                if (isOrderIdValid &&
                                    isPhoneValid &&
                                    isNameValid) {
                                  return 'CONFIRM';
                                } else {
                                  return 'NEXT';
                                }
                              }(),
                              fontSize: 10,
                              onPressed: () {
                                if (confirmOrNextButton.value == 0) {
                                  // Index 0: Check if order ID is valid
                                  bool isOrderIdValid =
                                      trackingIdValid(orderIdController.text) ==
                                          null;

                                  if (isOrderIdValid) {
                                    // Order ID is valid, navigate to next page
                                    confirmOrNextButton.value = 1;
                                    focusNodeOrderId.unfocus();
                                    pageController2.animateToPage(
                                      1,
                                      duration:
                                          const Duration(milliseconds: 200),
                                      curve: Curves.linear,
                                    );
                                  } else {
                                    // Order ID is invalid, show validation message
                                    formKey.currentState!.validate();
                                  }
                                } else if (confirmOrNextButton.value == 1) {
                                  // Index 1: Check if phone number is valid
                                  bool isPhoneValid =
                                      delBToPhoneController.text.length >= 10;

                                  if (isPhoneValid) {
                                    // Phone is valid, navigate to index 2
                                    confirmOrNextButton.value = 2;
                                    focusNodePhone.unfocus();
                                    pageController2.animateToPage(
                                      2,
                                      duration:
                                          const Duration(milliseconds: 200),
                                      curve: Curves.linear,
                                    );
                                  } else {
                                    // Phone is invalid, show validation message
                                    formKey.currentState!.validate();
                                  }
                                } else if (confirmOrNextButton.value == 2) {
                                  // Index 2: Check if name is valid
                                  bool isNameValid =
                                      addressNameController.text.isNotEmpty;

                                  if (isNameValid) {
                                    // Name is valid, now check order ID and phone number
                                    bool isOrderIdValid = trackingIdValid(
                                            orderIdController.text) ==
                                        null;
                                    bool isPhoneValid =
                                        delBToPhoneController.text.length >= 10;

                                    if (!isOrderIdValid) {
                                      // Order ID is not valid, show snackbar
                                      snackbar(
                                        context,
                                        'Please enter a valid ${order.service} order ID',
                                        snackType: SnackbarType.error,
                                      );
                                    } else if (!isPhoneValid) {
                                      // Phone number is not valid, show snackbar
                                      snackbar(
                                        context,
                                        'Please enter a valid phone number (minimum 10 digits)',
                                        snackType: SnackbarType.error,
                                      );
                                    } else {
                                      // All fields are valid
                                      final orderUpdateRead = ref.read(
                                          orderDetailsViewMdlProvider.notifier);
                                      orderUpdateRead.confirmOrder(context,
                                          orderId: orderIdController.text,
                                          name: addressNameController.text,
                                          number: delBToPhoneController.text);
                                    }
                                  } else {
                                    // Name is invalid, show validation message
                                    formKey.currentState!.validate();
                                  }
                                }
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Progress indicator
                if (webProgress.value != 1)
                  LinearProgressIndicator(
                    minHeight: 6,
                    valueColor:
                        const AlwaysStoppedAnimation(AppColors.primaryColor),
                    value: webProgress.value,
                    semanticsLabel: webProgress.value.toInt().toString(),
                  ),
                // WebView
                Expanded(
                  flex: 4,
                  child: InAppWebView(
                    onProgressChanged: (controller, progress) {
                      webProgress.value = progress / 100;
                    },
                    initialUrlRequest: URLRequest(url: WebUri(link.toString())),
                    pullToRefreshController: PullToRefreshController(
                        // onRefresh: () => setState(() {}),
                        ),
                  ),
                ),
                // Bottom section
                Expanded(
                  child: Container(
                    color: AppColors.lightBlue,
                    child: PageView.builder(
                      itemCount: productTabBarItems.length,
                      controller: pageController,
                      itemBuilder: (context, index) =>
                          productTabBarItems[index],
                    ),
                  ),
                ),
              ],
            ),
          );
        }));
  }
}
