import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:idzo_lite/app/core/models/api_response.dart';
import 'package:idzo_lite/app/core/services/api_service.dart';
import 'package:idzo_lite/app/screens/card_deals/model/card_deal_res_mdl.dart';
import 'package:idzo_lite/app/screens/card_deals/model/card_deal_scrn_mdl.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'card_deal_view_mdl.g.dart';

@riverpod
class CardDealViewMdl extends _$CardDealViewMdl {
  @override
  CardDealScrnMdl build() {
    return CardDealScrnMdl(
      cardDeal: null,
      originalDeals: null,
      cards: [],
      stores: [],
      sortOptions: [
        'Newest',
        'Oldest',
        'Price High to Low',
        'Price Low to High',
        'Commission High to Low',
        'Commission Low to High',
      ],
      isCheckedCard: [],
      isCheckedStore: [],
      checkedSort: 0,
      currentSort: "Newest",
      filterScreen: "bank",
      filter1Color: Colors.grey.shade200,
      filter2Color: Colors.grey.shade300,
      filter3Color: Colors.grey.shade300,
      currentPage: 1,
      perPage: 10,
      isLoadingMore: false,
      hasMoreData: true,
    );
  }

  fetchDeals({
    bool refresh = false,
    bool loadMore = false,
  }) async {
    if (refresh) {
      state = state.copyWith(
        cardDeal: null,
        originalDeals: null,
        currentPage: 1,
        hasMoreData: true,
      );
    }

    try {
      final newData = await ApiService.get(
        endpoint: "api/available-deals",
        queryParameters: {
          'per_page': 500,
        },
        fromJson: CardDealResponseModel.fromJson,
      );

      // Store original data and extract filter options
      if (newData.data != null) {
        final deals = newData.data!.data;

        // Extract unique cards and stores
        final uniqueCards = deals.map((deal) => deal.card).toSet().toList();
        final uniqueStores = deals.map((deal) => deal.service).toSet().toList();

        // Sort them alphabetically
        uniqueCards.sort();
        uniqueStores.sort();

        state = state.copyWith(
          originalDeals: newData,
          cardDeal: newData,
          cards: uniqueCards,
          stores: uniqueStores,
          isCheckedCard: List<bool>.filled(uniqueCards.length, false),
          isCheckedStore: List<bool>.filled(uniqueStores.length, false),
          isLoadingMore: false,
          hasMoreData: false, // No pagination needed
        );
      }
    } catch (e) {
      if (loadMore) {
        state = state.copyWith(isLoadingMore: false);
      }
    }
  }

  void updateCardCheckbox(int index, bool value) {
    List<bool> newCheckedCard = List.from(state.isCheckedCard);
    newCheckedCard[index] = value;
    state = state.copyWith(isCheckedCard: newCheckedCard);
    _applyFilters();
  }

  void updateStoreCheckbox(int index, bool value) {
    List<bool> newCheckedStore = List.from(state.isCheckedStore);
    newCheckedStore[index] = value;
    state = state.copyWith(isCheckedStore: newCheckedStore);
    _applyFilters();
  }

  void updateSortOption(int index) {
    state = state.copyWith(
      checkedSort: index,
      currentSort: state.sortOptions[index],
    );
    _applyFilters();
  }

  void _applyFilters() {
    if (state.originalDeals?.data == null) return;

    var filteredDeals =
        List<CardDealModel>.from(state.originalDeals!.data!.data);

    // Apply card filter
    final selectedCards = <String>[];
    for (int i = 0; i < state.isCheckedCard.length; i++) {
      if (state.isCheckedCard[i]) {
        selectedCards.add(state.cards[i]);
      }
    }
    if (selectedCards.isNotEmpty) {
      filteredDeals = filteredDeals
          .where((deal) => selectedCards.contains(deal.card))
          .toList();
    }

    // Apply store filter
    final selectedStores = <String>[];
    for (int i = 0; i < state.isCheckedStore.length; i++) {
      if (state.isCheckedStore[i]) {
        selectedStores.add(state.stores[i]);
      }
    }
    if (selectedStores.isNotEmpty) {
      filteredDeals = filteredDeals
          .where((deal) => selectedStores.contains(deal.service))
          .toList();
    }

    // Apply sorting
    switch (state.currentSort) {
      case 'Newest':
        filteredDeals.sort((a, b) {
          final dateA = DateTime.tryParse(a.timeStamp);
          final dateB = DateTime.tryParse(b.timeStamp);
          if (dateA == null || dateB == null) return 0;
          return dateB.compareTo(dateA);
        });
        break;
      case 'Oldest':
        filteredDeals.sort((a, b) {
          final dateA = DateTime.tryParse(a.timeStamp);
          final dateB = DateTime.tryParse(b.timeStamp);
          if (dateA == null || dateB == null) return 0;
          return dateA.compareTo(dateB);
        });
        break;
      case 'Price High to Low':
        filteredDeals.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'Price Low to High':
        filteredDeals.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'Commission High to Low':
        filteredDeals.sort((a, b) => b.commission.compareTo(a.commission));
        break;
      case 'Commission Low to High':
        filteredDeals.sort((a, b) => a.commission.compareTo(b.commission));
        break;
    }

    // Create new response with filtered data
    final filteredResponse = CardDealResponseModel(
      success: state.originalDeals!.data!.success,
      message: state.originalDeals!.data!.message,
      data: filteredDeals,
      pagination: state.originalDeals!.data!.pagination,
    );

    final newNetworkResponse = NetworkResponse.success(
      filteredResponse,
      message: state.originalDeals!.message,
      statusCode: state.originalDeals!.statusCode,
      rawResponse: state.originalDeals!.rawResponse,
      metadata: state.originalDeals!.metadata,
    );

    state = state.copyWith(cardDeal: newNetworkResponse);
  }

  void changeFilterScreen(String screenName) {
    state = state.copyWith(filterScreen: screenName);
    changeContainerColor(
      screenName == "bank"
          ? 1
          : screenName == "store"
              ? 2
              : 3,
    );
  }

  void changeContainerColor(int tappedContainer) {
    state = state.copyWith(
      filter1Color:
          tappedContainer == 1 ? Colors.grey.shade200 : Colors.grey.shade300,
      filter2Color:
          tappedContainer == 2 ? Colors.grey.shade200 : Colors.grey.shade300,
      filter3Color:
          tappedContainer == 3 ? Colors.grey.shade200 : Colors.grey.shade300,
    );
  }

  void clearFilters() {
    state = state.copyWith(
      isCheckedCard: List<bool>.filled(state.isCheckedCard.length, false),
      isCheckedStore: List<bool>.filled(state.isCheckedStore.length, false),
      currentSort: "Newest",
      checkedSort: 0,
    );
    // Reset to original data
    if (state.originalDeals != null) {
      state = state.copyWith(cardDeal: state.originalDeals);
    }
    _applyFilters();
  }
}
