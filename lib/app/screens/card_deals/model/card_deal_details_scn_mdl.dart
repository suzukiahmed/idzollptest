import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:idzo_lite/app/core/models/api_response.dart';
import 'package:idzo_lite/app/screens/card_deals/model/deal_accept_res_mdl.dart';
import 'package:idzo_lite/app/screens/card_deals/model/deal_accept_status_enum.dart';

part 'card_deal_details_scn_mdl.freezed.dart';

@freezed
class CardDealDetailsScnMdl with _$CardDealDetailsScnMdl {
  factory CardDealDetailsScnMdl({
    required bool gstNameCopied,
    required bool gstNumberCopied,
    required bool linksExpanded,
    required NetworkResponse<DealAcceptData>? dealAcceptResponse,
    required DealAcceptStatusEnum dealAcceptStatus,
  }) = _CardDealDetailsScnMdl;
}
