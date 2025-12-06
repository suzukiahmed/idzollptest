import 'package:flutter/material.dart';

class CustomDataTable<T> extends StatelessWidget {
  final List<DataColumn> columns;
  final List<T> data;
  final List<DataCell> Function(T item, int index) rowBuilder;
  final void Function(T item)? onRowTap;
  final bool isLoading;
  final String emptyMessage;
  final bool showBorder;
  final Color? headerBackgroundColor;
  final bool horizontalScrollEnabled;

  const CustomDataTable({
    super.key,
    required this.columns,
    required this.data,
    required this.rowBuilder,
    this.onRowTap,
    this.isLoading = false,
    this.emptyMessage = 'No data available',
    this.showBorder = true,
    this.headerBackgroundColor,
    this.horizontalScrollEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget content;

    if (isLoading) {
      content = const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 24.0),
          child: CircularProgressIndicator(),
        ),
      );
    } else if (data.isEmpty) {
      content = Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24.0),
          child: Text(
            emptyMessage,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
        ),
      );
    } else {
      content = _buildDataTable(context);
    }

    return Card(
      margin: EdgeInsets.zero,
      shape:
          showBorder
              ? RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(color: theme.dividerColor, width: 1),
              )
              : null,
      child: ClipRRect(borderRadius: BorderRadius.circular(8), child: content),
    );
  }

  Widget _buildDataTable(BuildContext context) {
    final Widget tableWidget = DataTable(
      headingRowColor: MaterialStateProperty.resolveWith<Color?>(
        (Set<MaterialState> states) => headerBackgroundColor,
      ),
      dataRowMaxHeight: 65,
      dataRowMinHeight: 50,
      columns: columns,
      rows: List<DataRow>.generate(data.length, (index) {
        final item = data[index];
        return DataRow(
          cells: rowBuilder(item, index),
          onSelectChanged: onRowTap != null ? (_) => onRowTap!(item) : null,
        );
      }),
    );

    if (horizontalScrollEnabled) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: tableWidget,
      );
    }

    return tableWidget;
  }
}
