import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:idzo_lite/app/core/models/api_response.dart';
import 'package:idzo_lite/app/screens/card_deals/model/card_deal_res_mdl.dart';
part 'card_deal_scrn_mdl.freezed.dart';

@freezed
class CardDealScrnMdl with _$CardDealScrnMdl {
  factory CardDealScrnMdl({
    required NetworkResponse<CardDealResponseModel>? cardDeal,
    NetworkResponse<CardDealResponseModel>? originalDeals,
    @Default([]) List<String> cards,
    @Default([]) List<String> stores,
    @Default([]) List<String> sortOptions,
    @Default([]) List<bool> isCheckedCard,
    @Default([]) List<bool> isCheckedStore,
    @Default(0) int checkedSort,
    @Default("Newest") String currentSort,
    @Default("bank") String filterScreen,
    Color? filter1Color,
    Color? filter2Color,
    Color? filter3Color,
    @Default(1) int currentPage,
    @Default(10) int perPage,
    @Default(false) bool isLoadingMore,
    @Default(false) bool hasMoreData,
  }) = _CardDealScrnMdl;
}
