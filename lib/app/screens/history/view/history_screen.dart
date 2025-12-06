import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:idzo_lite/app/core/constants/api_constants.dart';
import 'package:idzo_lite/app/core/utils/helpers/launch_url.dart';
import 'package:idzo_lite/app/screens/history/view_model/history_view_mdl.dart';
import 'package:idzo_lite/app/core/utils/app_colors.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_text_widget.dart';
import 'package:idzo_lite/app/core/utils/widgets/custom_elevated_button.dart';
import 'package:idzo_lite/app/shared/framework/api_response_widget.dart';
import 'package:idzo_lite/app/shared/framework/framework.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  @override
  void initState() {
    super.initState();
    final read = ref.read(historyViewMdlProvider.notifier);
    read.fetchUserHistory();
  }

  @override
  Widget build(BuildContext context) {
    final watch = ref.watch(historyViewMdlProvider);
    final read = ref.read(historyViewMdlProvider.notifier);
    return FrameworkLayout(
      appbarTitle: "History",
      bgColor: AppColors.mainScaffoldBg,
      onRefresh: () => read.fetchUserHistory(),
      apiData: watch.userHistoryRes,
      scrollableBody: false,
      body: (s, p) {
        if (watch.userHistoryRes == null) {
          return const SizedBox();
        }
        return SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(
                height: 200,
                child: Column(
                  children: [
                    const Gap(10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        CustomElevatedButton(
                          text: "Export",
                          onPressed: () async {
                            await launcUrlFunc(
                              "${ApiConstants.baseFileUrl}${watch.userHistoryRes!.data!.data!.sheet!.filePath}",
                            );
                          },
                          borderRadius: 14,
                          buttonColor: AppColors.lightBlue,
                          color: AppColors.primaryColor,
                          elevation: 0,
                          icon: SvgPicture.asset(
                            'asset/images/icons/file_export.svg',
                            height: 24,
                            width: 24,
                            colorFilter: const ColorFilter.mode(
                                AppColors.primaryColor, BlendMode.srcIn),
                          ),
                        ),
                      ],
                    ),
                    const Gap(10),
                    Container(
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.borderGrey,
                          )),
                      margin: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          //users table
                          _buildHistoryRow(
                              title: 'Total earnings from IDZO:',
                              value: watch.userHistoryRes!.data!.data!.summary!
                                  .totalEarningsFromIdzo
                                  .toString()
                                  .toString()),
                          _buildHistoryRow(
                            title: 'Total earnings in this FY:',
                            value: watch.userHistoryRes!.data!.data!.summary!
                                .totalEarningsFromFy
                                .toString(),
                            showDivider: false,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Gap(20),
              const Row(
                children: [
                  Gap(12),
                  BuildTextWidget(
                    "Completed Orders",
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ],
              ),
              const Gap(10),
              watch.userHistoryRes!.data!.data!.orders.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.history,
                            size: 150,
                          ),
                          Gap(10),
                          BuildTextWidget(
                            "No completed orders found.",
                            fontSize: 16,
                            color: AppColors.grey40,
                          ),
                        ],
                      ),
                    )
                  : Container(
                      color: Colors.white,
                      child: ListView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          itemCount:
                              watch.userHistoryRes!.data!.data!.orders.length,
                          itemBuilder: (context, index) {
                            return _productListTile(
                              id: watch.userHistoryRes!.data!.data!
                                  .orders[index].idzoId
                                  .toString(),
                              productName: watch.userHistoryRes!.data!.data!
                                  .orders[index].productName
                                  .toString(),
                              price: watch.userHistoryRes!.data!.data!
                                  .orders[index].commission
                                  .toString(),
                            );
                          }),
                    ),

              const Gap(20),
              // Gap(100)
            ],
          ),
        );
      },
    );
  }

  Widget _productListTile({
    required String id,
    required String productName,
    required String price,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          title: BuildTextWidget(
            'Idzo Id: $id',
            fontSize: 16,
            textAlign: TextAlign.start,
            maxLines: 1,
            fontWeight: FontWeight.w500,
          ),
          subtitle: BuildTextWidget(
            productName,
            textAlign: TextAlign.start,
            color: AppColors.grey40,
          ),
          trailing: BuildTextWidget(
            "₹ $price",
            fontWeight: FontWeight.bold,
            color: AppColors.green,
          ),
        ),
        const Divider(
          color: AppColors.borderGrey,
          height: 1,
        ),
      ],
    );
  }

  Widget _buildHistoryRow(
      {bool showDivider = true, required String title, required String value}) {
    return Column(
      children: [
        const Gap(10),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              BuildTextWidget(
                title,
                color: AppColors.grey40,
              ),
              BuildTextWidget(value),
            ],
          ),
        ),
        const Gap(10),
        if (showDivider)
          const Divider(
            color: AppColors.borderGrey,
            height: 1,
          ),
      ],
    );
  }
}
