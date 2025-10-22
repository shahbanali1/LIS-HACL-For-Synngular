import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/constant/lis_styles.dart';
import 'package:lis_desktop_app/models/inventory_models/item_model.dart';
import 'package:lis_desktop_app/models/inventory_models/material_issue_model.dart';
import 'package:lis_desktop_app/models/inventory_models/material_item_out_model.dart';
import 'package:lis_desktop_app/models/inventory_models/warehoue_model.dart';
import 'package:lis_desktop_app/network/api_manager.dart';
import 'package:lis_desktop_app/utils/common_functions.dart';

class MaterialOutScreen extends StatefulWidget {
  const MaterialOutScreen({super.key});

  @override
  State<MaterialOutScreen> createState() => _MaterialOutScreenState();
}

class _MaterialOutScreenState extends State<MaterialOutScreen> {
  final TextEditingController _issuedByController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();

  List<MaterialItemOutModel> listMaterialItem = [];

  String issueDate = "Issued Date";
  DateTime? issueDateLong;

  ItemModel? _selectedItem;
  List<ItemModel> _itemList = [];

  WarehouseModel? _selectedWarehouse;
  List<WarehouseModel> _warehouseList = [];

  @override
  void initState() {
    super.initState();
    fetchWarehouseList();
    fetchItemList();
  }

  Future<void> fetchItemList() async {
    try {
      final value = await APIManager().getItemList("");
      if (value.statusCode == 1) {
        if (value.itemList != null) {
          setState(() {
            _itemList = value.itemList!;
          });
        }
      }
    } catch (e) {
      // Handle error
    }
  }

  Future<void> fetchWarehouseList() async {
    try {
      final value = await APIManager().getWarehouseList();
      if (value.statusCode == 1) {
        if (value.warehouseList != null) {
          setState(() {
            _warehouseList = value.warehouseList!;
          });
        }
      }
    } catch (e) {
      // Handle error
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LisColor.backgroundColorDark,
      body: Container(
        decoration: const BoxDecoration(
          color: LisColor.backgroundColorLight,
        ),
        child: buildScreen(),
      ),
    );
  }

  Widget buildScreen() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                "Material Out",
                style: TextStyle(
                  color: Colors.white,
                ),
              ),
              const Spacer(),
              IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(
                    Icons.close,
                    color: LisColor.colorRed,
                    size: 24,
                  ))
            ],
          ),
          const SizedBox(
            height: 10,
          ),
          const Divider(
            color: Colors.white30,
          ),
          getMaterialInWidget(),
          const SizedBox(
            height: 10,
          ),
          const Divider(
            color: Colors.white30,
          ),
          getItemWidget(),
          const SizedBox(
            height: 10,
          ),
          getTable(),
          const SizedBox(
            height: 10,
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                SizedBox(
                  height: 35,
                  child: ElevatedButton(
                    style: LisStyles.cancelButtonStyle,
                    child: const Text(
                      'Cancel',
                      style: TextStyle(color: LisColor.colorWhite),
                    ),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                ),
                const SizedBox(
                  width: 10,
                ),
                SizedBox(
                  height: 35,
                  child: ElevatedButton(
                    style: LisStyles.submitButtonStyle,
                    child: const Text(
                      'Issue Material',
                      style: TextStyle(color: LisColor.colorWhite),
                    ),
                    onPressed: () {
                      formValidation();
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  formValidation() {
    if (issueDateLong == null) {
      Commonfunctions.instance
          .showDialogOk(context, "Please select Issue date");
    } else if (_issuedByController.text.isEmpty) {
      Commonfunctions.instance.showDialogOk(context, "Please enter issue by");
    } else if (_selectedWarehouse == null) {
      Commonfunctions.instance.showDialogOk(
          context, "Please select testing facility from dropdown");
    } else {
      saveIssueMaterial();
    }
  }

  void saveIssueMaterial() {
//     {
//     "issuedAt": 0,
//     "issuedBy": "string",
//     "materialIssueItems": [
//         {
//             "itemId": "string",
//             "quantity": 0
//         }
//     ],
//     "warehouseId": "string"
// }
    MaterialIssueModel materialIssueModel = MaterialIssueModel();

    materialIssueModel.issuedAt = issueDateLong!.millisecondsSinceEpoch;
    materialIssueModel.issuedBy = _issuedByController.text;
    materialIssueModel.materialIssueItems = listMaterialItem;
    materialIssueModel.warehouseId = _selectedWarehouse!.warehouseId.toString();

    APIManager().materialIssueAPICall(materialIssueModel).then((value) {
      //Navigator.pop(context);
      if (value.statusCode == 1) {
        Commonfunctions.instance.showDialogOk(
            context, "Material Issued Successfully", onOkClick: () {
          Navigator.pop(context);
        });
      } else {
        Commonfunctions.instance
            .showDialogOk(context, value.message.toString());
      }
    }).catchError((error) {
      //Navigator.pop(context);
    }).onError((error, stackTrace) {
      //Navigator.pop(context);
    });
  }

  Widget getItemWidget() {
    return Row(
      children: [
        getItemDropDownWidget(),
        const SizedBox(
          width: 10,
        ),
        getTextFieldWidget("Quantity", controller: _quantityController),
        const SizedBox(
          width: 10,
        ),
        const SizedBox(
          width: 10,
        ),
        SizedBox(
          width: 100,
          height: 30,
          child: ElevatedButton(
            style: LisStyles.submitButtonStyle,
            child: const Text(
              'Add Item',
              style: TextStyle(color: LisColor.colorWhite),
            ),
            onPressed: () {
              validateItem();
            },
          ),
        ),
      ],
    );
  }

  validateItem() {
    if (_selectedItem == null) {
      Commonfunctions.instance
          .showDialogOk(context, "Please select item from dropdown");
    } else if (_quantityController.text.isEmpty) {
      Commonfunctions.instance.showDialogOk(context, "Please enter quantity");
    } else {
      addItemsToTable();
    }
  }

  //     {
//       "amount": 0,
//       "itemId": "string",
//       "quantity": 0,
//       "rate": "string",
//       "tax": 0,
//       "warehouseId": "string"
//     }

  Widget getWareHouseDropDownWidget() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Testing Facility",
          style: TextStyle(color: Colors.white70),
        ),
        const SizedBox(
          height: 5,
        ),
        SizedBox(
          width: 200,
          height: 40,
          child: DropdownButtonFormField<WarehouseModel>(
            value: _selectedWarehouse,
            decoration: LisStyles.dropDownButtonDecoration,
            style: LisStyles.dropDownButtonTextStyle,
            iconEnabledColor: Colors.white,
            isExpanded: true,
            dropdownColor: LisColor.backgroundColorDark,
            hint: const Text(
              "Select Testing Facility",
              style: TextStyle(color: Colors.white70),
            ),
            items: _warehouseList
                .map<DropdownMenuItem<WarehouseModel>>((WarehouseModel value) {
              return DropdownMenuItem<WarehouseModel>(
                value: value,
                child: Text(
                  value.warehouseName.toString(),
                  style: LisStyles.dropDownButtonMenuItemsTextStyle,
                ),
              );
            }).toList(),
            onChanged: (WarehouseModel? value) {
              setState(() {
                _selectedWarehouse = value!;
              });
            },
          ),
        ),
      ],
    );
  }

  Widget getItemDropDownWidget() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Items",
          style: TextStyle(color: Colors.white70),
        ),
        const SizedBox(
          height: 5,
        ),
        SizedBox(
          width: 200,
          height: 40,
          child: DropdownButtonFormField<ItemModel>(
            value: _selectedItem,
            decoration: LisStyles.dropDownButtonDecoration,
            style: LisStyles.dropDownButtonTextStyle,
            iconEnabledColor: Colors.white,
            isExpanded: true,
            dropdownColor: LisColor.backgroundColorDark,
            hint: const Text(
              "Select Item",
              style: TextStyle(color: Colors.white70),
            ),
            items:
                _itemList.map<DropdownMenuItem<ItemModel>>((ItemModel value) {
              return DropdownMenuItem<ItemModel>(
                value: value,
                child: Text(
                  value.itemName.toString(),
                  style: LisStyles.dropDownButtonMenuItemsTextStyle,
                ),
              );
            }).toList(),
            onChanged: (ItemModel? value) {
              setState(() {
                _selectedItem = value!;
              });
            },
          ),
        ),
      ],
    );
  }

//   {
//   "issuedAt": 0,
//   "issuedBy": "string",
//   "materialIssueItems": [
//     {
//       "itemId": "string",
//       "quantity": 0
//     }
//   ],
//   "warehouseId": "string"
// }

  Widget getMaterialInWidget() {
    return Row(
      children: [
        getFromDateToDateWidget(),
        const SizedBox(
          width: 10,
        ),
        getTextFieldWidget("Issued By", controller: _issuedByController),
        const SizedBox(
          width: 10,
        ),
        getWareHouseDropDownWidget(),
      ],
    );
  }

  Widget getFromDateToDateWidget() {
    return SizedBox(
      width: 145,
      height: 38,
      child: ElevatedButton.icon(
        icon: const Icon(
          Icons.calendar_month,
          color: Colors.white,
        ),
        label: Text(issueDate),
        onPressed: () {
          showDatePicker(
            context: context,
            initialDate: issueDateLong ?? DateTime.now(),
            firstDate: DateTime(1900),
            lastDate: DateTime.now(),
            useRootNavigator: false,
          ).then((date) {
            if (date != null) {
              issueDate = "${date.day} - ${date.month} - ${date.year}";
              final fromDateWithoutTime =
                  DateTime(date.year, date.month, date.day);
              issueDateLong = fromDateWithoutTime;

              setState(() {});
            }
          });
        },
      ),
    );
  }

  Widget getTextFieldWidget(String label,
      {TextEditingController? controller,
      double? width = 160,
      TextInputType? textInputType,
      List<TextInputFormatter>? textInputFormatter}) {
    return SizedBox(
      width: width,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(
            height: 5,
          ),
          TextField(
            cursorColor: Colors.white,
            style: const TextStyle(color: Colors.white),
            controller: controller,
            keyboardType: textInputType,
            inputFormatters: textInputFormatter,
            decoration: const InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(
                  Radius.circular(10),
                ),
              ),
              filled: true,
              fillColor: Colors.white10,
              isDense: true,
              contentPadding: EdgeInsets.all(15),
            ),
          ),
        ],
      ),
    );
  }

  void addItemsToTable() {
    //"amount": 0,
//       "itemId": "string",
//       "quantity": 0,
//       "rate": "string",
//       "tax": 0,
//       "warehouseId": "string"

    var materialItems = MaterialItemOutModel();
    materialItems.itemId = _selectedItem!.itemId.toString();
    materialItems.itemName = _selectedItem!.itemName.toString();

    materialItems.quantity = int.tryParse(_quantityController.text);

    setState(() {
      listMaterialItem.add(materialItems);
      clearText();
    });
  }

  void clearText() {
    _quantityController.text = "";
    _selectedItem = null;
  }

  onDeleteClick(int index, MaterialItemOutModel valueRange) {
    Commonfunctions.instance.confirmationDialogYesNo(
        context, "Are you sure to delete the item?", () {
      listMaterialItem.remove(valueRange);
      setState(() {});
    }, null);
  }

  Widget getTable() {
    var datasource = MaterialInItemDataSource(
      context,
      listMaterialItem,
      onDelete: (index, value) {
        onDeleteClick(index, value);
      },
    );
    return Expanded(
      child: PaginatedDataTable2(
        headingRowColor: MaterialStateColor.resolveWith(
            (states) => const Color.fromARGB(255, 37, 50, 66)),
        horizontalMargin: 20,
        checkboxHorizontalMargin: 12,
        columnSpacing: 0,
        headingRowHeight: 40,
        wrapInCard: false,
        columns: _columns,
        source: datasource,
        rowsPerPage: 99,
        hidePaginator: true,
        renderEmptyRowsInTheEnd: false,
      ),
    );
  }

  List<DataColumn> get _columns {
    //"amount": 0,
//       "itemId": "string",
//       "quantity": 0,
//       "rate": "string",
//       "tax": 0,
//       "warehouseId": "string"
    return [
      const DataColumn(
        label: Text(
          'S. No',
          style: TextStyle(color: Colors.white70, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Item Name',
          style: TextStyle(color: Colors.white70, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Quantity',
          style: TextStyle(color: Colors.white70, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Action',
          style: TextStyle(color: Colors.white70, fontSize: 14),
        ),
      ),
    ];
  }
}

class MaterialInItemDataSource extends DataTableSource {
  final BuildContext context;
  final List<MaterialItemOutModel> dataHolder;
  // Add row tap handlers and show snackbar
  bool hasRowTaps = false;
  // Override height values for certain rows
  bool hasRowHeightOverrides = false;
  // Color each Row by index's parity
  bool hasZebraStripes = true;
  final Function(int index, MaterialItemOutModel value)? onDelete;

  MaterialInItemDataSource(this.context, this.dataHolder, {this.onDelete});

  void sort<T>(
      Comparable<T> Function(MaterialItemOutModel d) getField, bool ascending) {
    dataHolder.sort((a, b) {
      final aValue = getField(a);
      final bValue = getField(b);
      return ascending
          ? Comparable.compare(aValue, bValue)
          : Comparable.compare(bValue, aValue);
    });
    notifyListeners();
  }

  //"amount": 0,
//       "itemId": "string",
//       "quantity": 0,
//       "rate": "string",
//       "tax": 0,
//       "warehouseId": "string"

  @override
  DataRow getRow(int index, [Color? color]) {
    final dh = dataHolder[index];
    return DataRow2.byIndex(
      index: index,
      color: color != null
          ? MaterialStateProperty.all(color)
          : (hasZebraStripes && index.isEven
              ? MaterialStateProperty.all(LisColor.backgroundColorLight)
              : null),
      cells: [
        DataCell(
          Text(
            (index + 1).toString(),
            style: const TextStyle(color: Colors.white70),
          ),
        ),
        DataCell(
          Text(
            stringNullCheck(dh.itemName.toString()),
            style: const TextStyle(color: Colors.white70),
          ),
        ),
        DataCell(
          Text(
            stringNullCheck(dh.quantity.toString()),
            style: const TextStyle(color: Colors.white70),
          ),
        ),
        DataCell(IconButton(
            onPressed: () {
              if (onDelete != null) {
                onDelete!(index, dh);
              }
            },
            icon: const Icon(
              Icons.remove_circle,
              color: LisColor.errorColor,
            ))),
      ],
    );
  }

  String stringNullCheck(String? input) {
    if (input == null) {
      return "";
    }

    return input;
  }

  @override
  int get rowCount => dataHolder.length;

  @override
  bool get isRowCountApproximate => false;

  @override
  int get selectedRowCount => 0;
}
