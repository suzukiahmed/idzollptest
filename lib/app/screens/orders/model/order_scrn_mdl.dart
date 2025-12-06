import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:idzo_lite/app/core/models/api_response.dart';

import 'package:idzo_lite/app/screens/orders/model/bulk_move_to_archive_res_mdl.dart';
import 'package:idzo_lite/app/screens/orders/model/order_listing_res_mdl.dart';
import 'package:idzo_lite/app/screens/orders/model/order_res_mdl.dart';

part 'order_scrn_mdl.freezed.dart';

@freezed
abstract class OrderScrnMdl with _$OrderScrnMdl {
  factory OrderScrnMdl({
    required bool orderUpdating,
    required List<String> statuses,
    required List<OrderResMdl> ordersList,
    required bool sortActive,
    required List<String> sortOptions,
    required List<String> selectedSortOption,
    required NetworkResponse<OrderListingResMdl>? orderListingResponse,
    required List<String> couriers,
    required int currentPage,
    required int perPage,
    required bool isLoadingMore,
    required bool hasMoreData,
    required String currentSort,
    required String sortDirection,
    @Default(false) bool bulkMoveToArchiveLoading,
    NetworkResponse<BulkMoveToArchiveResMdl>? bulkMoveToArchiveResponse,
  }) = _OrderScrnMdl;
}
