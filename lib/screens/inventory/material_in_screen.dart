import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/constant/lis_styles.dart';
import 'package:lis_desktop_app/models/inventory_models/item_model.dart';
import 'package:lis_desktop_app/models/inventory_models/material_add_model.dart';
import 'package:lis_desktop_app/models/inventory_models/material_item_in_model.dart';
import 'package:lis_desktop_app/models/inventory_models/vendor_model.dart';
import 'package:lis_desktop_app/models/inventory_models/warehoue_model.dart';
import 'package:lis_desktop_app/network/api_manager.dart';
import 'package:lis_desktop_app/utils/common_functions.dart';

class MaterialInScreen extends StatefulWidget {
  const MaterialInScreen({super.key});

  @override
  State<MaterialInScreen> createState() => _MaterialInScreenState();
}

class _MaterialInScreenState extends State<MaterialInScreen> {
  final TextEditingController _poNumberController = TextEditingController();
  final TextEditingController _receivedByController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _rateController = TextEditingController();
  final TextEditingController _taxController = TextEditingController();

  List<MaterialItemInModel> listMaterialItem = [];

  final List<TextInputFormatter> _digitOnlyFormatter = [
    FilteringTextInputFormatter.allow(RegExp(r'[0-9\.]'))
  ];

  VendorModel? _selectedVendor;
  WarehouseModel? _selectedWarehouse;
  ItemModel? _selectedItem;
  List<ItemModel> _itemList = [];
  List<VendorModel> _vendorList = [];
  List<WarehouseModel> _warehouseList = [];

  String poDate = "PO Date";
  String receivedDate = "Received Date";
  DateTime? poDateLong;
  DateTime? receivedDateLong;

  @override
  void initState() {
    super.initState();
    fetchWarehouseList();
    fetchVendorList();
    fetchItemList();
  }

  Future<void> fetchVendorList() async {
    try {
      final value = await APIManager().getVendorList();
      if (value.statusCode == 1) {
        if (value.vendorsList != null) {
          setState(() {
            _vendorList = value.vendorsList!;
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
                "Material In",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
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
          const Divider(
            color: Colors.white30,
          ),
          getTable(),
          const SizedBox(
            height: 10,
          ),
          actionButton(),
        ],
      ),
    );
  }

  Widget actionButton() {
    return Row(
      children: [
        Text(
          'PO Amount: ${getTotalPOAmount(listMaterialItem).toStringAsFixed(2)}',
          style: const TextStyle(color: LisColor.colorWhite),
        ),
        const SizedBox(
          width: 10,
        ),
        Text(
          'Tax Amount: ${getTotalTax(listMaterialItem).toStringAsFixed(2)}',
          style: const TextStyle(color: LisColor.colorWhite),
        ),
        const Spacer(),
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
                    'Add Material',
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
    );
  }

  formValidation() {
    if (_poNumberController.text.isEmpty) {
      Commonfunctions.instance.showDialogOk(context, "Please enter PO number");
    } else if (poDateLong == null) {
      Commonfunctions.instance.showDialogOk(context, "Please select PO date");
    } else if (receivedDateLong == null) {
      Commonfunctions.instance
          .showDialogOk(context, "Please select Receive Date");
    } else if (_receivedByController.text.isEmpty) {
      Commonfunctions.instance
          .showDialogOk(context, "Please enter receiver name");
    } else if (listMaterialItem.isEmpty) {
      Commonfunctions.instance.showDialogOk(context, "Please add items");
    } else if (_selectedVendor == null) {
      Commonfunctions.instance
          .showDialogOk(context, "Please Select vendor from dropdown");
    } else {
      saveMaterial();
    }
  }

  void saveMaterial() {
    //Commonfunctions.instance.showLoaderDialog(context, "Please wait...");
    MaterialAddModel materialAddModel = MaterialAddModel();

    materialAddModel.poAmount = getTotalPOAmount(listMaterialItem);
    materialAddModel.poDate = poDateLong!.millisecondsSinceEpoch;
    materialAddModel.poNumber = _poNumberController.text;
    materialAddModel.purchaseItems = listMaterialItem;
    materialAddModel.receiveDate = receivedDateLong!.millisecondsSinceEpoch;
    materialAddModel.receivedBy = _receivedByController.text;
    materialAddModel.taxAmount = double.tryParse(_taxController.text);
    materialAddModel.vendorId = _selectedVendor!.vendorId.toString();

    //     {
//   "poAmount": 0,
//   "poDate": 0,
//   "poNumber": "string",
//   "purchaseItems":
//     {
//       "amount": 0,
//       "itemId": "string",
//       "quantity": 0,
//       "rate": "string",
//       "tax": 0,
//       "warehouseId": "string"
//     }
//   ],
//   "receiveDate": 0,
//   "receivedBy": "string",
//   "taxAmount": 0,
//   "vendorId": "string"
// }

    APIManager().materialInAPICall(materialAddModel).then((value) {
      //Navigator.pop(context);
      if (value.statusCode == 1) {
        Commonfunctions.instance.showDialogOk(
            context, "Material Saved Successfully", onOkClick: () {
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
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            getItemDropDownWidget(),
            const SizedBox(
              width: 10,
            ),
            getWareHouseDropDownWidget(),
            const SizedBox(
              width: 10,
            ),
            getTextFieldWidget(
              "Quantity",
              controller: _quantityController,
              textInputFormatter: _digitOnlyFormatter,
            ),
            const SizedBox(
              width: 10,
            ),
            getTextFieldWidget(
              "Rate",
              controller: _rateController,
              textInputFormatter: _digitOnlyFormatter,
            ),
            const SizedBox(
              width: 10,
            ),
            // getTextFieldWidget(
            //   "Amount",
            //   controller: _amountController,
            //   textInputFormatter: _digitOnlyFormatter,
            // ),
            // const SizedBox(
            //   width: 10,
            // ),
            getTextFieldWidget(
              "Tax",
              controller: _taxController,
              textInputFormatter: _digitOnlyFormatter,
            ),
            const SizedBox(
              width: 10,
            ),
            Container(
              margin: const EdgeInsets.only(top: 18),
              child: SizedBox(
                height: 35,
                child: ElevatedButton(
                  style: LisStyles.submitButtonStyle,
                  child: const Text(
                    'Add Item',
                    style: TextStyle(color: LisColor.colorWhite),
                  ),
                  onPressed: () {
                    addItemValidation();
                  },
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  addItemValidation() {
    if (_selectedItem == null) {
      Commonfunctions.instance
          .showDialogOk(context, "Please select item from dropdown");
    } else if (_selectedWarehouse == null) {
      Commonfunctions.instance.showDialogOk(
          context, "Please select Testing Facility from dropdown");
    } else if (_quantityController.text.isEmpty) {
      Commonfunctions.instance.showDialogOk(context, "Please enter quantity");
    } else if (_rateController.text.isEmpty) {
      Commonfunctions.instance.showDialogOk(context, "Please enter rate");
    } else if (_taxController.text.isEmpty) {
      Commonfunctions.instance.showDialogOk(context, "Please enter tax amount");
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

  Widget getVenderDropDownWidget() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Vender",
          style: TextStyle(color: Colors.white70),
        ),
        const SizedBox(
          height: 5,
        ),
        SizedBox(
          width: 200,
          height: 40,
          child: DropdownButtonFormField<VendorModel>(
            value: _selectedVendor,
            decoration: LisStyles.dropDownButtonDecoration,
            style: LisStyles.dropDownButtonTextStyle,
            iconEnabledColor: Colors.white,
            isExpanded: true,
            dropdownColor: LisColor.backgroundColorDark,
            hint: const Text(
              "Select vender",
              style: TextStyle(color: Colors.white70),
            ),
            items: _vendorList
                .map<DropdownMenuItem<VendorModel>>((VendorModel value) {
              return DropdownMenuItem<VendorModel>(
                value: value,
                child: Text(
                  value.vendorName.toString(),
                  style: LisStyles.dropDownButtonMenuItemsTextStyle,
                ),
              );
            }).toList(),
            onChanged: (VendorModel? value) {
              setState(() {
                _selectedVendor = value!;
              });
            },
          ),
        ),
      ],
    );
  }

//   {
//   "poAmount": 0,
//   "poDate": 0,
//   "poNumber": "string",
//   "purchaseItems": [
//     {
//       "amount": 0,
//       "itemId": "string",
//       "quantity": 0,
//       "rate": "string",
//       "tax": 0,
//       "warehouseId": "string"
//     }
//   ],
//   "receiveDate": 0,
//   "receivedBy": "string",
//   "taxAmount": 0,
//   "vendorId": "string"
// }

  Widget getMaterialInWidget() {
    return Row(
      children: [
        getTextFieldWidget("PO Number", controller: _poNumberController),
        const SizedBox(
          width: 10,
        ),
        getFromDateToDateWidget(),
        const SizedBox(
          width: 10,
        ),
        // getTextFieldWidget("PO Amount", controller: _poAmountController),
        // const SizedBox(
        //   width: 10,
        // ),
        // getTextFieldWidget("Tax Amount", controller: _taxAmountController),
        // const SizedBox(
        //   width: 10,
        // ),
        getTextFieldWidget("Received By", controller: _receivedByController),
        const SizedBox(
          width: 10,
        ),
        getVenderDropDownWidget(),
      ],
    );
  }

  Widget getFromDateToDateWidget() {
    return Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Select PO Date",
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(
              height: 5,
            ),
            SizedBox(
              width: 150,
              height: 36,
              child: ElevatedButton.icon(
                icon: const Icon(
                  Icons.calendar_month,
                  color: Colors.white,
                ),
                label: Text(poDate),
                onPressed: () {
                  showDatePicker(
                    context: context,
                    initialDate: poDateLong ?? DateTime.now(),
                    firstDate: DateTime(1900),
                    lastDate: DateTime.now(),
                    useRootNavigator: false,
                  ).then((date) {
                    if (date != null) {
                      poDate = "${date.day} - ${date.month} - ${date.year}";
                      final fromDateWithoutTime =
                          DateTime(date.year, date.month, date.day);
                      poDateLong = fromDateWithoutTime;

                      setState(() {});
                    }
                  });
                },
              ),
            ),
          ],
        ),
        const SizedBox(
          width: 10,
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Select Received Date",
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(
              height: 5,
            ),
            SizedBox(
              width: 150,
              height: 36,
              child: ElevatedButton.icon(
                icon: const Icon(
                  Icons.calendar_month,
                  color: Colors.white,
                ),
                label: Text(receivedDate),
                onPressed: () {
                  showDatePicker(
                          context: context,
                          initialDate: receivedDateLong ?? DateTime.now(),
                          firstDate: DateTime(1900),
                          lastDate: DateTime.now())
                      .then((date) {
                    if (date != null) {
                      receivedDate =
                          "${date.day} - ${date.month} - ${date.year}";
                      final toDateWithoutTime =
                          DateTime(date.year, date.month, date.day, 23, 59, 59);
                      receivedDateLong = toDateWithoutTime;

                      setState(() {});
                    }
                  });
                },
              ),
            ),
          ],
        ),
      ],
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

    var materialItems = MaterialItemInModel();
    materialItems.amount = (double.tryParse(_quantityController.text)! *
        double.tryParse(_rateController.text)!);
    materialItems.itemId = _selectedItem!.itemId.toString();
    materialItems.itemName = _selectedItem!.itemName.toString();

    materialItems.quantity = double.tryParse(_quantityController.text);
    materialItems.rate = double.tryParse(_rateController.text);

    materialItems.tax = double.tryParse(_taxController.text);
    materialItems.warehouseId = _selectedWarehouse!.warehouseId.toString();
    materialItems.warehouseName = _selectedWarehouse!.warehouseName.toString();

    setState(() {
      listMaterialItem.add(materialItems);
      clearItemValue();
    });
  }

  void clearItemValue() {
    _quantityController.text = "";
    _selectedItem = null;
    _rateController.text = "";
    _taxController.text = "";
    _selectedWarehouse = null;
  }

  onDeleteClick(int index, MaterialItemInModel valueRange) {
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
      const DataColumn2(
        fixedWidth: 60,
        label: Text(
          'S. No',
          style: TextStyle(color: Colors.white70, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Testing Facility',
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
          'Rate',
          style: TextStyle(color: Colors.white70, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Amount',
          style: TextStyle(color: Colors.white70, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Tax',
          style: TextStyle(color: Colors.white70, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Total',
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

  double getTotalTax(List<MaterialItemInModel> listMaterialItem) {
    double totalTax = 0.0;
    for (MaterialItemInModel item in listMaterialItem) {
      if (item.tax != null) {
        totalTax += item.tax!;
      }
    }
    return totalTax;
  }

  double getTotalPOAmount(List<MaterialItemInModel> listMaterialItem) {
    double totalPOAmount = 0.0;
    for (MaterialItemInModel item in listMaterialItem) {
      if (item.amount != null) {
        totalPOAmount += item.amount!;
      }
    }
    return totalPOAmount;
  }
}

class MaterialInItemDataSource extends DataTableSource {
  final BuildContext context;
  final List<MaterialItemInModel> dataHolder;
  // Add row tap handlers and show snackbar
  bool hasRowTaps = false;
  // Override height values for certain rows
  bool hasRowHeightOverrides = false;
  // Color each Row by index's parity
  bool hasZebraStripes = true;
  final Function(int index, MaterialItemInModel value)? onDelete;

  MaterialInItemDataSource(this.context, this.dataHolder, {this.onDelete});

  void sort<T>(
      Comparable<T> Function(MaterialItemInModel d) getField, bool ascending) {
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
            stringNullCheck(dh.warehouseName.toString()),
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
            stringNullCheck(dh.quantity!.toStringAsFixed(2).toString()),
            style: const TextStyle(color: Colors.white70),
          ),
        ),
        DataCell(
          Text(
            stringNullCheck(dh.rate!.toStringAsFixed(2).toString()),
            style: const TextStyle(color: Colors.white70),
          ),
        ),
        DataCell(
          Text(
            stringNullCheck(dh.amount!.toStringAsFixed(2).toString()),
            style: const TextStyle(color: Colors.white70),
          ),
        ),
        DataCell(
          Text(
            stringNullCheck(dh.tax!.toStringAsFixed(2).toString()),
            style: const TextStyle(color: Colors.white70),
          ),
        ),
        DataCell(
          Text(
            (dh.amount! + dh.tax!).toStringAsFixed(2),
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
