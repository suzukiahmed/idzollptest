import 'package:flutter/material.dart';
import 'package:idzo_lite/app/core/utils/app_colors.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_text_widget.dart';
import 'package:idzo_lite/app/screens/orders/model/bulk_move_to_archive_res_mdl.dart';

class BulkArchiveResultDialog extends StatelessWidget {
  final BulkMoveToArchiveResMdl response;

  const BulkArchiveResultDialog({
    super.key,
    required this.response,
  });

  static void show({
    required BuildContext context,
    required BulkMoveToArchiveResMdl response,
  }) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return BulkArchiveResultDialog(response: response);
      },
    );
  }

  static void showError({
    required BuildContext context,
    required String title,
    required String message,
  }) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            padding: const EdgeInsets.all(20),
            constraints: const BoxConstraints(
              maxWidth: 400,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline,
                  color: Colors.red,
                  size: 48,
                ),
                const SizedBox(height: 16),
                BuildTextWidget(
                  title,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                BuildTextWidget(
                  message,
                  fontSize: 14,
                  color: Colors.grey.shade700,
                  textAlign: TextAlign.center,
                  maxLines: 5,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const BuildTextWidget(
                      "OK",
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = response.data;
    final hasSuccessfulItems = data?.archived?.isNotEmpty ?? false;
    final hasFailedItems = data?.failed?.isNotEmpty ?? false;
    final totalProcessed = data?.totalProcessed ?? 0;
    final successful = data?.successful ?? 0;
    final failedCount = data?.failedCount ?? 0;

    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        padding: const EdgeInsets.all(20),
        constraints: const BoxConstraints(
          maxWidth: 400,
          maxHeight: 600,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const BuildTextWidget(
                  "Archive Results",
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryColor,
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Summary
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const BuildTextWidget(
                        "Total Processed:",
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                      BuildTextWidget(
                        totalProcessed.toString(),
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const BuildTextWidget(
                        "Successful:",
                        fontSize: 14,
                        color: Colors.green,
                        fontWeight: FontWeight.w500,
                      ),
                      BuildTextWidget(
                        successful.toString(),
                        fontSize: 14,
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ],
                  ),
                  if (failedCount > 0) ...[
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const BuildTextWidget(
                          "Failed:",
                          fontSize: 14,
                          color: Colors.red,
                          fontWeight: FontWeight.w500,
                        ),
                        BuildTextWidget(
                          failedCount.toString(),
                          fontSize: 14,
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Content based on results
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Successful items
                    if (hasSuccessfulItems) ...[
                      const BuildTextWidget(
                        "Successfully Archived:",
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.green,
                      ),
                      const SizedBox(height: 8),
                      ...data!.archived!.map((item) => _buildProductCard(item)),
                      const SizedBox(height: 16),
                    ],

                    // Failed items
                    if (hasFailedItems) ...[
                      const BuildTextWidget(
                        "Failed to Archive:",
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.red,
                      ),
                      const SizedBox(height: 8),
                      ...data!.failed!
                          .map((item) => _buildFailedItemCard(item)),
                    ],

                    // No items case
                    if (!hasSuccessfulItems && !hasFailedItems) ...[
                      Center(
                        child: Column(
                          children: [
                            Icon(
                              totalProcessed > 0
                                  ? Icons.check_circle_outline
                                  : Icons.info_outline,
                              size: 48,
                              color: totalProcessed > 0
                                  ? Colors.green
                                  : Colors.grey[400],
                            ),
                            const SizedBox(height: 12),
                            BuildTextWidget(
                              totalProcessed > 0
                                  ? "Archive operation completed successfully"
                                  : "No items to display",
                              fontSize: 16,
                              color: totalProcessed > 0
                                  ? Colors.green
                                  : Colors.grey.shade600,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Action button
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const BuildTextWidget(
                  "OK",
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(Archived item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.05),
        border: Border.all(color: Colors.green.withOpacity(0.2)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product name
          if (item.name != null) ...[
            BuildTextWidget(
              item.name!,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              maxLines: 2,
            ),
            const SizedBox(height: 4),
          ],

          // IDZO ID
          if (item.id != null) ...[
            Row(
              children: [
                const BuildTextWidget(
                  "IDZO ID: ",
                  fontSize: 12,
                  color: Colors.grey,
                ),
                BuildTextWidget(
                  item.id!,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ],
            ),
            const SizedBox(height: 2),
          ],

          // Tracking ID (using orderId)
          if (item.orderId != null) ...[
            Row(
              children: [
                const BuildTextWidget(
                  "Tracking ID: ",
                  fontSize: 12,
                  color: Colors.grey,
                ),
                BuildTextWidget(
                  item.orderId.toString(),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ],
            ),
            const SizedBox(height: 2),
          ],

          // Service type
          if (item.service != null) ...[
            Row(
              children: [
                const BuildTextWidget(
                  "Service: ",
                  fontSize: 12,
                  color: Colors.grey,
                ),
                BuildTextWidget(
                  item.service!,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFailedItemCard(dynamic item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.05),
        border: Border.all(color: Colors.red.withOpacity(0.2)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline,
            color: Colors.red,
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: BuildTextWidget(
              item.toString(),
              fontSize: 12,
              color: Colors.red.shade700,
            ),
          ),
        ],
      ),
    );
  }
}
