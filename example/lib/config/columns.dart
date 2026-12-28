import 'package:flutter_data_grid/data_grid.dart';

import '../models/product_row.dart';
import '../renderers/cell_renderers.dart';

List<DataGridColumn<ProductRow>> createColumns(
  ActionsCellWidget actionsWidget,
) {
  return [
    DataGridColumn<ProductRow>(
      id: -2,
      title: '',
      width: 50,
      pinned: true,
      editable: false,
      sortable: false,
      filterable: false,
      resizable: false,
      cellWidget: actionsWidget,
    ),
    DataGridColumn<ProductRow>(
      id: 0,
      title: 'ID',
      width: 80,
      pinned: true,
      editable: false,
      valueAccessor: (row) => row.id.toInt().toString(),
    ),
    DataGridColumn<ProductRow>(
      id: 1,
      title: 'Name',
      width: 200,
      pinned: true,
      editable: true,
      valueAccessor: (row) =>
          row.name.isEmpty ? 'Item ${row.id.toInt()}' : row.name,
      cellValueSetter: (row, value) => row.name = value.toString(),
    ),
    DataGridColumn<ProductRow>(
      id: 2,
      title: 'Quantity',
      width: 100,
      editable: true,
      valueAccessor: (row) => row.quantity.toString(),
      cellValueSetter: (row, value) {
        row.quantity = int.tryParse(value.toString()) ?? 0;
        row.updateTotal();
      },
      validator: (oldValue, newValue) {
        final parsed = int.tryParse(newValue.toString());
        return parsed != null && parsed >= 0;
      },
    ),
    DataGridColumn<ProductRow>(
      id: 3,
      title: 'Price',
      width: 100,
      editable: true,
      cellWidget: const RedPriceCell(),
      valueAccessor: (row) => '\$${row.price.toStringAsFixed(2)}',
      cellValueSetter: (row, value) {
        final cleanValue = value.toString().replaceAll('\$', '').trim();
        row.price = double.tryParse(cleanValue) ?? 0.0;
        row.updateTotal();
      },
      validator: (oldValue, newValue) {
        final cleanValue = newValue.toString().replaceAll('\$', '').trim();
        final parsed = double.tryParse(cleanValue);
        return parsed != null && parsed >= 0;
      },
    ),
    DataGridColumn<ProductRow>(
      id: 4,
      title: 'Total',
      width: 100,
      editable: false,
      valueAccessor: (row) => '\$${row.total.toStringAsFixed(2)}',
    ),
    DataGridColumn<ProductRow>(
      id: 90,
      title: 'Photo',
      width: 90,
      editable: false,
      filterable: false,
      sortable: false,
      cellWidget: const PhotoThumbnailCell(),
      valueAccessor: (row) => row.hasPhoto ? 'photo' : '',
    ),
    DataGridColumn<ProductRow>(
      id: 91,
      title: 'Notes',
      width: 260,
      editable: false,
      sortable: false,
      cellWidget: const NotesCell(),
      valueAccessor: (row) => row.notes,
    ),
    ...List.generate(50, (index) {
      final columnId = index + 5;
      return DataGridColumn<ProductRow>(
        id: columnId,
        title: 'Extra ${index + 1}',
        width: 120,
        pinned: false,
        editable: true,
        valueAccessor: (row) =>
            row.extraData[columnId]?.toString() ?? 'Data ${row.id.toInt()}',
        cellValueSetter: (row, value) => row.extraData[columnId] = value,
      );
    }),
  ];
}
