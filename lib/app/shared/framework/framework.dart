import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:gap/gap.dart';
import 'package:idzo_lite/app/core/models/api_response.dart';
import 'package:idzo_lite/app/core/utils/app_colors.dart';
import 'package:idzo_lite/app/core/utils/helpers/debouncer.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_text_widget.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_snackbar.dart';
import 'package:idzo_lite/app/core/utils/widgets/custom_button.dart';
import 'package:shimmer/shimmer.dart';

/// A comprehensive framework layout widget that provides common functionality
/// for screens including API state management, search, filtering, and pagination.
///
/// This widget handles:
/// - Loading states with shimmer animation
/// - Error states with retry functionality
/// - Empty states with customizable content
/// - Search functionality with debouncing
/// - Filter system with animated UI
/// - Pagination support
/// - Refresh functionality

class FrameworkLayout extends StatefulWidget {
  const FrameworkLayout({
    super.key,
    this.appbarTitle,
    this.customAppBar,
    this.bgColor,
    this.appbarBackIcon = false,
    this.scrollableBody = true,
    required this.body,
    this.apiData,
    this.screenApiCall = true,
    this.footer,
    this.showAppbar = true,
    this.error,
    this.onRefresh,
    this.apiCall,
    this.emptyApiListData = false,
    this.bodyPadding,
    this.backButtonDelayInMS = 100,
    this.emptyApiListAddContent,
    this.pagination,
    this.searchHint,
    this.floatingActionButton,
    this.floatingActionButtonLocation,
    this.appbarColor,
    this.filters,
    this.searchFunc,
    this.filterTop,
    this.parentContext,
    this.appbarActions,
    this.onSearchChanged,
    this.initialSearchText,
    this.refreshIndicatorColor,
    this.shimmerItemCount = 10,
    this.enablePullToRefresh = true,
    this.searchBarPadding,
    this.customEmptyWidget,
    this.customErrorWidget,
    this.scrollPhysics,
    this.resizeToAvoidBottomInset,
    this.customLoadingWidget,
  });

  /// The parent context for navigation and other operations
  final BuildContext? parentContext;

  /// Title displayed in the app bar
  final String? appbarTitle;

  /// List of filter widgets displayed when filters are active
  final List<Widget>? filters;

  /// Action widgets displayed in the app bar
  final List<Widget>? appbarActions;

  /// Delay in milliseconds for back button actions
  final int backButtonDelayInMS;

  /// Whether the screen requires API calls
  final bool screenApiCall;

  /// Whether the body content should be scrollable
  final bool scrollableBody;

  /// Whether to show a back icon in the app bar
  final bool appbarBackIcon;

  /// Whether to show the app bar
  final bool showAppbar;

  /// Custom app bar widget
  final AppBar? customAppBar;

  /// Main body content builder
  final Widget Function(ScreenModel screenModel, dynamic data) body;

  /// Callback for search functionality
  final void Function(String query)? searchFunc;

  /// Enhanced search callback with additional parameters
  final void Function(String query, {bool isInitial})? onSearchChanged;

  /// API response data
  final NetworkResponse? apiData;

  /// Footer widget displayed at the bottom
  final Widget? footer;

  /// Error message string
  final String? error;

  /// Widget displayed at the top of filters
  final Widget Function(ScreenModel screenModel, dynamic data)? filterTop;

  /// Placeholder text for search input
  final String? searchHint;

  /// Initial text for search field
  final String? initialSearchText;

  /// API call function
  final VoidCallback? apiCall;

  /// Refresh callback
  final VoidCallback? onRefresh;

  /// Whether the API returned empty list data
  final bool? emptyApiListData;

  /// Content displayed when API returns empty data
  final String? emptyApiListAddContent;

  /// Pagination callback
  final VoidCallback? pagination;

  /// Padding for the body content
  final EdgeInsetsGeometry? bodyPadding;

  /// Padding for the search bar
  final EdgeInsetsGeometry? searchBarPadding;

  /// Background color of the scaffold
  final Color? bgColor;

  /// Floating action button widget
  final Widget? floatingActionButton;

  /// App bar background color
  final Color? appbarColor;

  /// Position of the floating action button
  final FloatingActionButtonLocation? floatingActionButtonLocation;

  /// Color of the refresh indicator
  final Color? refreshIndicatorColor;

  /// Number of shimmer items to display during loading
  final int shimmerItemCount;

  /// Whether to enable pull-to-refresh functionality
  final bool enablePullToRefresh;

  /// Custom widget for empty states
  final Widget? customEmptyWidget;

  /// Custom widget for error states
  final Widget? customErrorWidget;

  /// Scroll physics for the main scroll view
  final ScrollPhysics? scrollPhysics;

  /// Whether to resize when keyboard appears
  final bool? resizeToAvoidBottomInset;

  //custom loading widget
  final Widget? customLoadingWidget;

  @override
  State<FrameworkLayout> createState() => _FrameworkLayoutState();
}

class _FrameworkLayoutState extends State<FrameworkLayout> {
  bool _showSearch = false;
  late final Debouncer _searchDebouncer;
  Timer? _scrollTimer;

  late final ScreenModel _screenModel;
  double _previousScrollOffset = 0.0;

  @override
  void initState() {
    super.initState();

    _searchDebouncer = Debouncer(milliseconds: 800);

    _screenModel = ScreenModel(
      refresh: _handleRefresh,
      snackbar: _showSnackbar,
      foldableHeaderVisible: false,
    );

    _screenModel.scroll = ScrollController();
    _screenModel.search = TextEditingController(text: widget.initialSearchText);
    _screenModel.searchFocus = FocusNode();

    // Set initial context
    if (widget.parentContext != null) {
      _screenModel.context = widget.parentContext!;
    }

    _screenModel.scroll!.addListener(_scrollListener);

    // Initialize search visibility
    if (widget.searchFunc != null || widget.onSearchChanged != null) {
      _showSearch = true;
    }

    // Trigger initial API call
    if (widget.apiCall != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.apiCall!();
      });
    }
  }

  void _scrollListener() {
    final currentOffset = _screenModel.scroll!.position.pixels;

    // Cancel previous timer to avoid rapid state changes
    _scrollTimer?.cancel();
    _scrollTimer = Timer(const Duration(milliseconds: 100), () {
      if (!mounted) return;

      final isScrollingDown = currentOffset > _previousScrollOffset;
      final isScrollingUp = currentOffset < _previousScrollOffset;

      if (isScrollingDown && _showSearch) {
        setState(() {
          _showSearch = false;
          _screenModel.filterActive = false;
        });
      } else if (isScrollingUp && !_showSearch && widget.searchFunc != null) {
        setState(() {
          _showSearch = true;
        });
      }

      _previousScrollOffset = currentOffset;
    });

    // Handle pagination
    if (_screenModel.scroll!.position.pixels >=
        _screenModel.scroll!.position.maxScrollExtent - 200) {
      _handlePagination();
    }
  }

  void _handlePagination() {
    if (widget.pagination != null &&
        widget.apiData?.isSuccessful == true &&
        !_screenModel.paginationLoading) {
      _screenModel.paginationLoading = true;
      widget.pagination!();
    }
  }

  Future<void> _handleRefresh({bool force = false}) async {
    if (widget.onRefresh != null) {
      widget.onRefresh!();
    }
    if (widget.apiCall != null) {
      widget.apiCall!();
    }
  }

  void _showSnackbar(String text) {
    if (mounted) {
      buildSnackbar(context, text);
    }
  }

  void _handleSearchChanged(String query) {
    _searchDebouncer.run(() {
      if (widget.searchFunc != null) {
        widget.searchFunc!(query);
      }
      if (widget.onSearchChanged != null) {
        widget.onSearchChanged!(query, isInitial: false);
      }
    });
  }

  @override
  void dispose() {
    _scrollTimer?.cancel();

    _screenModel.scroll?.dispose();
    _screenModel.search?.dispose();
    _screenModel.searchFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Update screen model context and screen size
    _screenModel.screenSize = MediaQuery.of(context).size;
    if (widget.parentContext == null) {
      _screenModel.context = context;
    }

    // Reset pagination loading when API state changes
    if (widget.apiData?.isSuccessful == true) {
      _screenModel.paginationLoading = false;
    }

    return Scaffold(
      resizeToAvoidBottomInset: widget.resizeToAvoidBottomInset,
      floatingActionButton: widget.floatingActionButton,
      backgroundColor: widget.bgColor ?? AppColors.mainScaffoldBg,
      floatingActionButtonLocation: widget.floatingActionButtonLocation,
      appBar: _buildAppBar(),
      body: _buildBody(context),
    );
  }

  PreferredSizeWidget? _buildAppBar() {
    if (widget.customAppBar != null) return widget.customAppBar;
    if (!widget.showAppbar) return null;

    return AppBar(
      backgroundColor: widget.appbarColor,
      title: Text(
        widget.appbarTitle ?? "",
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
      ),
      actions: widget.appbarActions,
      leading: widget.appbarBackIcon
          ? IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () async {
                await Future.delayed(
                  Duration(milliseconds: widget.backButtonDelayInMS),
                );
                if (mounted) Navigator.of(context).pop();
              },
            )
          : null,
    );
  }

  Widget _buildBody(BuildContext context) {
    if (!widget.screenApiCall) {
      return widget.body(_screenModel, null);
    }

    final mainContent = _buildMainContent();
    final searchOverlay = _buildSearchOverlay();

    return Stack(
      children: [
        if (widget.enablePullToRefresh && widget.onRefresh != null)
          RefreshIndicator(
            color: widget.refreshIndicatorColor,
            onRefresh: () => _handleRefresh(force: true),
            child: mainContent,
          )
        else
          mainContent,
        if (searchOverlay != null) searchOverlay,
      ],
    );
  }

  Widget _buildMainContent() {
    final apiData = widget.apiData;

    if (apiData == null) {
      return widget.customLoadingWidget ?? _buildShimmerLoading();
    }

    if (apiData.isSuccessful == true) {
      return _buildSuccessContent();
    }

    return _buildErrorContent(apiData);
  }

  Widget _buildSuccessContent() {
    final shouldShowEmpty = widget.emptyApiListData == true;

    if (shouldShowEmpty && widget.customEmptyWidget != null) {
      return widget.customEmptyWidget!;
    }

    if (shouldShowEmpty && widget.emptyApiListAddContent != null) {
      return _buildEmptyState();
    }

    return _buildScrollableContent();
  }

  Widget _buildScrollableContent() {
    return widget.scrollableBody == true
        ? SingleChildScrollView(
            physics: widget.scrollPhysics ??
                (widget.scrollableBody == true
                    ? const AlwaysScrollableScrollPhysics()
                    : const NeverScrollableScrollPhysics()),
            controller: _screenModel.scroll,
            padding: widget.bodyPadding ??
                const EdgeInsets.symmetric(horizontal: 10.0),
            child: Column(
              children: [
                if (_hasSearchFunctionality()) const Gap(70),
                SizedBox(
                    height: double.maxFinite,
                    width: double.maxFinite,
                    child: widget.body(_screenModel, widget.apiData?.data)),
                if (widget.footer != null) widget.footer!,
              ],
            ),
          )
        : widget.footer == null && _hasSearchFunctionality() == false
            ? SizedBox(
                height: double.maxFinite,
                width: double.maxFinite,
                child: widget.body(
                  _screenModel,
                  widget.apiData?.data,
                ),
              )
            : Column(
                children: [
                  if (_hasSearchFunctionality()) const Gap(70),
                  SizedBox(
                      height: double.maxFinite,
                      width: double.maxFinite,
                      child: widget.body(_screenModel, widget.apiData?.data)),
                  if (widget.footer != null) widget.footer!,
                ],
              );
    //           : const NeverScrollableScrollPhysics()),
    //   controller: _screenModel.scroll,
    //   padding:
    //       widget.bodyPadding ?? const EdgeInsets.symmetric(horizontal: 10.0),
    //   child: Column(
    //     children: [
    //       if (_hasSearchFunctionality()) const Gap(70),
    //       widget.body(_screenModel, widget.apiData?.data),
    //       if (widget.footer != null) widget.footer!,
    //     ],
    //   ),
    // );
  }

  Widget _buildEmptyState() {
    return SingleChildScrollView(
      physics: widget.scrollPhysics ??
          (widget.scrollableBody ? null : const NeverScrollableScrollPhysics()),
      controller: _screenModel.scroll,
      child: Column(
        children: [
          const Gap(150),
          const Center(
            child: Icon(Icons.search_off, size: 45, color: Colors.grey),
          ),
          const Gap(26),
          const BuildTextWidget(
            "Nothing Found",
            fontSize: 20,
            fontWeight: FontWeight.w500,
          ),
          const Gap(5),
          BuildTextWidget(
            widget.emptyApiListAddContent.toString(),
            fontSize: 16,
            fontWeight: FontWeight.normal,
            textAlign: TextAlign.center,
          ),
          const Gap(20),
          widget.body(_screenModel, null),
        ],
      ),
    );
  }

  Widget _buildErrorContent(NetworkResponse apiData) {
    if (widget.customErrorWidget != null) {
      return widget.customErrorWidget!;
    }

    final isNetworkError = apiData.message == "Network error";

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isNetworkError
                  ? Icons.wifi_off_sharp
                  : Icons.error_outline_rounded,
              size: 45,
              color: Colors.grey[600],
            ),
            const Gap(26),
            BuildTextWidget(
              isNetworkError
                  ? "No internet connection"
                  : "Something went wrong!",
              fontSize: 20,
              fontWeight: FontWeight.w500,
              textAlign: TextAlign.center,
            ),
            const Gap(5),
            BuildTextWidget(
              isNetworkError
                  ? "Connect to the internet and try again"
                  : apiData.message?.toString() ??
                      "An unexpected error occurred",
              fontSize: 16,
              fontWeight: FontWeight.normal,
              textAlign: TextAlign.center,
            ),
            const Gap(20),
            CustomButton(
              onPressed: () {
                _screenModel.search?.clear();
                _handleRefresh(force: true);
              },
              title: "Retry",
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerLoading() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: ListView.builder(
        itemCount: widget.shimmerItemCount,
        padding: const EdgeInsets.all(8.0),
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Container(
            height: 100,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ),
    );
  }

  Widget? _buildSearchOverlay() {
    if (!_hasSearchFunctionality()) return null;

    return AnimatedPositioned(
      left: 0,
      right: 0,
      top: _showSearch ? 8 : -120,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      child: Container(
        padding: widget.searchBarPadding ??
            const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: AppColors.light100.withOpacity(0.95),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(children: [_buildSearchField(), _buildFilterSection()]),
      ),
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextField(
        controller: _screenModel.search,
        focusNode: _screenModel.searchFocus,
        onChanged: _handleSearchChanged,
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search, color: Colors.grey),
          suffixIcon: _buildSearchSuffixIcon(),
          filled: true,
          fillColor: Colors.white,
          hintText: widget.searchHint ?? "Search...",
          hintStyle: TextStyle(color: Colors.grey[500]),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.0),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16.0,
            vertical: 12.0,
          ),
        ),
      ),
    );
  }

  Widget? _buildSearchSuffixIcon() {
    if (widget.filters == null) return null;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_screenModel.search?.text.isNotEmpty == true)
          IconButton(
            icon: const Icon(Icons.clear, color: Colors.grey),
            onPressed: () {
              _screenModel.search?.clear();
              _handleSearchChanged('');
            },
          ),
        IconButton(
          icon: Icon(
            _screenModel.filterActive
                ? Icons.filter_list
                : Icons.filter_list_outlined,
            color: _screenModel.filterActive
                ? Theme.of(context).primaryColor
                : Colors.grey,
          ),
          onPressed: () {
            setState(() {
              _screenModel.filterActive = !_screenModel.filterActive;
            });
          },
        ),
      ],
    );
  }

  Widget _buildFilterSection() {
    return AnimatedSize(
      duration: const Duration(milliseconds: 300),
      alignment: Alignment.topCenter,
      curve: Curves.easeInOut,
      child: _screenModel.filterActive && widget.filters != null
          ? Column(
              children: [
                if (widget.filterTop != null)
                  widget.filterTop!(_screenModel, widget.apiData?.data),
                const Gap(10),
                Wrap(
                  alignment: WrapAlignment.start,
                  spacing: 10,
                  runSpacing: 10,
                  children: widget.filters!,
                ),
                const Gap(10),
              ],
            )
          : const SizedBox.shrink(),
    );
  }

  bool _hasSearchFunctionality() {
    return widget.searchFunc != null || widget.onSearchChanged != null;
  }
}

/// Enhanced ScreenModel with better organization and new capabilities
class ScreenModel {
  late BuildContext context;

  // Navigation properties
  ScreenModel? parentScreen;
  ScreenModel? childScreen;
  String? screenId;

  // Form and input controllers
  TextEditingController? search;
  FocusNode? searchFocus;
  ScrollController? scroll;

  // State properties
  double scrollOffset = 0.0;
  bool showFloatingElements = true;
  bool showSorts = false;
  bool paginationLoading = false;
  bool forcedRefresh = true;
  bool filterActive = false;
  bool foldableHeaderVisible;

  // Screen dimensions and callbacks
  late Size screenSize;
  Future<void> Function({bool force}) refresh;
  void Function([void Function()? fn]) setState = ([fn]) {};
  void Function(String) snackbar;

  /// Shows an alert dialog with customizable content
  void showAlert({
    List<Widget>? actions,
    String? title,
    String? content,
    Widget? contentWidget,
    Widget? titleWidget,
    bool barrierDismissible = true,
  }) async {
    await showDialog(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (context) {
        return AlertDialog(
          title: titleWidget ??
              (title == null ? null : SelectableText(title.toString())),
          content: contentWidget ??
              (content == null ? null : SelectableText(content.toString())),
          actions: actions,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        );
      },
    );
  }

  /// Shows a confirmation dialog and returns user's choice
  Future<bool> showConfirmDialog({
    required String title,
    required String content,
    String confirmText = "Confirm",
    String cancelText = "Cancel",
    Color? confirmColor,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(title),
          content: Text(content),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(cancelText),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: confirmColor != null
                  ? TextButton.styleFrom(foregroundColor: confirmColor)
                  : null,
              child: Text(confirmText),
            ),
          ],
        );
      },
    );
    return result ?? false;
  }

  /// Builds and shows a bottom sheet with improved styling and options
  Future<T?> buildBottomsheet<T>(
    BuildContext context, {
    required Widget child,
    bool drag = true,
    Color? bgColor,
    double? height,
    double? width,
    bool showHandle = true,
    bool isScrollControlled = true,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      backgroundColor: bgColor ?? Colors.transparent,
      enableDrag: drag,
      useSafeArea: true,
      builder: (context) {
        return Container(
          height: height ?? screenSize.height * 0.5,
          width: width ?? screenSize.width,
          decoration: BoxDecoration(
            color: AppColors.mainScaffoldBg,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showHandle) ...[
                const Gap(10),
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xff3c3c434d).withOpacity(0.3),
                    borderRadius: BorderRadius.circular(36),
                  ),
                  height: 5,
                  width: 46,
                ),
                const Gap(10),
              ],
              Expanded(child: child),
            ],
          ),
        );
      },
    );
  }

  /// Shows a loading dialog
  void showLoadingDialog({String? message}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          content: Row(
            children: [
              const CircularProgressIndicator(),
              const Gap(20),
              Expanded(child: Text(message ?? "Loading...")),
            ],
          ),
        );
      },
    );
  }

  /// Hides the currently shown dialog
  void hideDialog() {
    Navigator.of(context, rootNavigator: true).pop();
  }

  ScreenModel({
    this.parentScreen,
    this.screenId,
    required this.refresh,
    required this.snackbar,
    this.foldableHeaderVisible = false,
  });
}
