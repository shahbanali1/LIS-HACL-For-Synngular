import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/constant/lis_styles.dart';
import 'package:lis_desktop_app/models/inventory_models/stock_details_models.dart';
import 'package:lis_desktop_app/models/inventory_models/stock_in_hand_list_model.dart';
import 'package:lis_desktop_app/models/inventory_models/stock_in_list_model.dart';
import 'package:lis_desktop_app/models/inventory_models/stock_in_model.dart';
import 'package:lis_desktop_app/models/inventory_models/stock_out_list_model.dart';
import 'package:lis_desktop_app/models/inventory_models/stock_out_model.dart';
import 'package:lis_desktop_app/models/inventory_models/vendor_model.dart';
import 'package:lis_desktop_app/models/inventory_models/warehoue_model.dart';
import 'package:lis_desktop_app/network/api_manager.dart';
import 'package:lis_desktop_app/screens/inventory/material_in_screen.dart';
import 'package:lis_desktop_app/screens/inventory/material_out_screen.dart';
import 'package:lis_desktop_app/storage/master_test_store.dart';
import 'package:lis_desktop_app/storage/shared_preference_data.dart';
import 'package:lis_desktop_app/utils/ui_helper.dart';
import 'package:toggle_switch/toggle_switch.dart';

class InventoryLandingScreen extends StatefulWidget {
  const InventoryLandingScreen({super.key});

  @override
  State<InventoryLandingScreen> createState() => _InventoryLandingScreenState();
}

class _InventoryLandingScreenState extends State<InventoryLandingScreen>
    with SingleTickerProviderStateMixin {
  int initialTabIndex = 0;
  WarehouseModel? _selectedWarehouse;
  String _selectedFilter = "Received By";
  VendorModel? _selectedVendor;
  List<String> filterOptions = ['Received By', 'Date Wise', 'Vendor Wise'];
  String fromDate = "Select From Date";
  String toDate = "Select To Date";
  DateTime? fromDateLong;
  DateTime? toDateLong;
  PaginatorController? _controller;

  List<WarehouseModel> _warehouseList = [];
  List<VendorModel> _vendorList = [];

  @override
  void initState() {
    super.initState();
    fetchWarehouseList();
    fetchVendorList();
    _controller = PaginatorController();
  }

  Future<void> fetchWarehouseList() async {
    try {
      final value = await APIManager().getWarehouseList();
      if (value.statusCode == 1) {
        if (value.warehouseList != null) {
          setState(() {
            var allWarehouseList = value.warehouseList!;
            WarehouseModel warehouseModel = WarehouseModel(
              warehouseId: "",
              warehouseName: "All Testing Facility",
            );

            _selectedWarehouse = warehouseModel;

            allWarehouseList.add(warehouseModel);

            allWarehouseList.sort((a, b) => a.warehouseName!
                .toLowerCase()
                .compareTo(b.warehouseName!.toLowerCase()));

            _warehouseList = allWarehouseList;
          });
        }
      }
    } catch (e) {
      // Handle error
    }
  }

  Future<void> fetchVendorList() async {
    try {
      final value = await APIManager().getVendorList();
      if (value.statusCode == 1) {
        if (value.vendorsList != null) {
          setState(() {
            var allVendorList = value.vendorsList!;
            VendorModel vendorModel = VendorModel(
              vendorId: "",
              vendorName: "All Vendors",
            );

            _selectedVendor = vendorModel;

            allVendorList.add(vendorModel);

            allVendorList.sort((a, b) => a.vendorName!
                .toLowerCase()
                .compareTo(b.vendorName!.toLowerCase()));

            _vendorList = allVendorList;
          });
        }
      }
    } catch (e) {
      // Handle error
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 9.0, bottom: 9, right: 9),
      child: Container(
          height: UIHelper.getInnerScreenHeight(context),
          decoration: const BoxDecoration(
            color: Color.fromARGB(128, 33, 47, 60),
            borderRadius: BorderRadius.all(
              Radius.circular(9),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(9.0),
            child: buildScreen(),
          )),
    );
  }

  Widget buildScreen() {
    return Column(
      children: [
        headerView(),
        const SizedBox(
          height: 9,
        ),
        getTabTables(),
        //initialTabIndex == 0 ? getStockInHandTable() : getStockInTable(),
      ],
    );
  }

  Widget getTabTables() {
    if (initialTabIndex == 0) {
      return getStockInHandTable();
    } else if (initialTabIndex == 1) {
      return getStockInTable();
    } else {
      return getStockOutTable();
    }
  }

  Widget headerView() {
    return Container(
      decoration: const BoxDecoration(
        color: Color.fromARGB(128, 33, 47, 60),
        borderRadius: BorderRadius.all(
          Radius.circular(9),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ToggleSwitch(
                  radiusStyle: true,
                  cornerRadius: 9,
                  minHeight: 40,
                  totalSwitches: 3,
                  borderWidth: 0,
                  borderColor: const [LisColor.secondaryColor],
                  initialLabelIndex: initialTabIndex,
                  minWidth: 150,
                  labels: const ["STOCK IN HAND", "STOCK IN", "STOCK OUT"],
                  activeBgColor: const [LisColor.secondaryColor],
                  inactiveBgColor: LisColor.activeSwitchBackgroundColor,
                  activeFgColor: LisColor.colorWhite,
                  inactiveFgColor: LisColor.colorWhite,
                  onToggle: (index) => {changeType(index!)},
                ),
                const Spacer(),
                Row(
                  children: [
                    SizedBox(
                      height: 35,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          // Handle button press
                          showDialog(
                              context: context,
                              builder: (context) => const Dialog(
                                    child: MaterialInScreen(),
                                  )).then((value) {
                            setState(() {});
                          });
                        },
                        icon: const Icon(
                          Icons.arrow_circle_down,
                          color: LisColor.colorWhite,
                          size: 16,
                        ),
                        label: const Text(
                          'MATERIAL IN',
                          style: TextStyle(color: LisColor.colorWhite),
                        ),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: LisColor.infoColor,
                            minimumSize: const Size(150, 35)),
                      ),
                    ),
                    const SizedBox(
                      width: 9,
                    ),
                    SizedBox(
                      height: 35,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          showDialog(
                              context: context,
                              builder: (context) => const Dialog(
                                    child: MaterialOutScreen(),
                                  )).then((value) {
                            setState(() {});
                          });
                        },
                        icon: const Icon(
                          Icons.arrow_circle_up,
                          color: LisColor.colorWhite,
                          size: 16,
                        ),
                        label: const Text(
                          'MATERIAL OUT',
                          style: TextStyle(color: LisColor.colorWhite),
                        ),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: LisColor.infoColor,
                            minimumSize: const Size(150, 35)),
                      ),
                    ),
                  ],
                )
              ],
            ),
            const SizedBox(
              height: 9,
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Visibility(
                    visible: initialTabIndex == 0,
                    child: getWareHouseDropDownWidget()),
                const SizedBox(
                  width: 9,
                ),
                Visibility(
                    visible: initialTabIndex == 1 || initialTabIndex == 2,
                    child: getFilterDropDownWidget()),
                const SizedBox(width: 9),
                Visibility(
                  visible: _selectedFilter == "Date Wise" &&
                      (initialTabIndex == 1 || initialTabIndex == 2),
                  child: getFromDateToDateWidget(),
                ),
                //const SizedBox(width: 9),
                Visibility(
                  visible: _selectedFilter == "Vendor Wise" ||
                      _selectedFilter == "Received By" &&
                          (initialTabIndex == 1 || initialTabIndex == 2),
                  child: getVendorDropdownWidget(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void changeType(int index) {
    initialTabIndex = index;
    setState(() {});
  }

  List<WarehouseModel> getWarehouse() {
    var departments =
        WarehouseModel.decode(SharedPreferenceData().getDepartment());
    departments.add(WarehouseModel(
        warehouseId: "-1", warehouseName: "All Testing Facility"));

    departments.sort((a, b) => a.warehouseName!
        .toLowerCase()
        .compareTo(b.warehouseName!.toLowerCase()));

    return departments;
  }

  Widget getFromDateToDateWidget() {
    return Row(
      children: [
        SizedBox(
          width: 145,
          height: 38,
          child: ElevatedButton.icon(
            icon: const Icon(
              Icons.calendar_month,
              color: Colors.white,
            ),
            label: Text(fromDate),
            onPressed: () {
              showDatePicker(
                context: context,
                initialDate: fromDateLong ?? DateTime.now(),
                firstDate: DateTime(1900),
                lastDate: DateTime.now(),
                useRootNavigator: false,
              ).then((date) {
                if (date != null) {
                  fromDate = "${date.day} - ${date.month} - ${date.year}";
                  final fromDateWithoutTime =
                      DateTime(date.year, date.month, date.day);
                  fromDateLong = fromDateWithoutTime;

                  setState(() {});
                }
              });
            },
          ),
        ),
        const SizedBox(
          width: 10,
        ),
        SizedBox(
          width: 145,
          height: 38,
          child: ElevatedButton.icon(
            icon: const Icon(
              Icons.calendar_month,
              color: Colors.white,
            ),
            label: Text(toDate),
            onPressed: () {
              showDatePicker(
                      context: context,
                      initialDate: toDateLong ?? DateTime.now(),
                      firstDate: DateTime(1900),
                      lastDate: DateTime.now())
                  .then((date) {
                if (date != null) {
                  toDate = "${date.day} - ${date.month} - ${date.year}";
                  final toDateWithoutTime =
                      DateTime(date.year, date.month, date.day, 23, 59, 59);
                  toDateLong = toDateWithoutTime;

                  setState(() {});
                }
              });
            },
          ),
        ),
      ],
    );
  }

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
          width: 255,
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
                if (value!.warehouseId.toString().isEmpty) {
                  _selectedWarehouse = null;
                } else {
                  _selectedWarehouse = value;
                }
              });
            },
          ),
        ),
      ],
    );
  }

  Widget getFilterDropDownWidget() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Filter By",
          style: TextStyle(color: Colors.white70),
        ),
        const SizedBox(
          height: 5,
        ),
        SizedBox(
          width: 255,
          height: 40,
          child: DropdownButtonFormField<String>(
            value: _selectedFilter,
            decoration: LisStyles.dropDownButtonDecoration,
            style: LisStyles.dropDownButtonTextStyle,
            iconEnabledColor: Colors.white,
            isExpanded: true,
            dropdownColor: LisColor.backgroundColorDark,
            hint: const Text(
              "Select filters",
              style: TextStyle(color: Colors.white70),
            ),
            items: filterOptions.map<DropdownMenuItem<String>>((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(
                  value.toString(),
                  style: LisStyles.dropDownButtonMenuItemsTextStyle,
                ),
              );
            }).toList(),
            onChanged: (String? value) {
              setState(() {
                _selectedFilter = value!;
              });
            },
          ),
        ),
      ],
    );
  }

  Widget getVendorDropdownWidget() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Vendors",
          style: TextStyle(color: Colors.white70),
        ),
        const SizedBox(
          height: 5,
        ),
        SizedBox(
          width: 255,
          height: 40,
          child: DropdownButtonFormField<VendorModel>(
            value: _selectedVendor,
            decoration: LisStyles.dropDownButtonDecoration,
            style: LisStyles.dropDownButtonTextStyle,
            iconEnabledColor: Colors.white,
            isExpanded: true,
            dropdownColor: LisColor.backgroundColorDark,
            hint: const Text(
              "Select vendor",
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
                if (value!.vendorId!.isEmpty) {
                  _selectedVendor = null;
                } else {
                  _selectedVendor = value;
                }
              });
            },
          ),
        ),
      ],
    );
  }

  String getWarehouseId() {
    String selectedWareHouseId = "";
    if (_selectedWarehouse == null) {
      selectedWareHouseId = "";
    } else {
      selectedWareHouseId = _selectedWarehouse!.warehouseId.toString();
    }
    return selectedWareHouseId;
  }

  Widget getStockInHandTable() {
    return FutureBuilder<StockInHandListModel>(
        future: APIManager().getStockInHandList(getWarehouseId()),
        builder: (BuildContext context,
            AsyncSnapshot<StockInHandListModel> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(
              color: LisColor.infoColor,
            ));
          } else {
            if (snapshot.hasError) {
              return const Text(
                "Unable to stock please try again later",
                style: TextStyle(color: LisColor.errorColor),
              );
            } else {
              if (snapshot.data!.stackDetails!.isEmpty) {
                return const Center(
                  child: Text(
                    "No stock found",
                    style: TextStyle(color: LisColor.errorColor),
                  ),
                );
              }
              if (snapshot.data!.statusCode == -1) {
                return const Center(
                  child: Text(
                    "No stock found",
                    style: TextStyle(color: LisColor.errorColor),
                  ),
                );
              }
              return getStockInHandDataTable(snapshot.data!.stackDetails!);
            }
          }
        });
  }

  //  fromDateLong!.millisecondsSinceEpoch,
  //           toDateLong!.millisecondsSinceEpoch,
  //           _selectedVendor!.vendorId.toString(),

  Widget getStockInTable() {
    return FutureBuilder<StockInListModel>(
        future: APIManager().getStockInList(0, 0, "", 0, 20),
        builder:
            (BuildContext context, AsyncSnapshot<StockInListModel> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(
              color: LisColor.infoColor,
            ));
          } else {
            if (snapshot.hasError) {
              return const Text(
                "Unable to get stock please try again later",
                style: TextStyle(color: LisColor.errorColor),
              );
            } else {
              if (snapshot.data!.purchaseList!.isEmpty) {
                return const Center(
                  child: Text(
                    "No stock found",
                    style: TextStyle(color: LisColor.errorColor),
                  ),
                );
              }
              return getStockInDataTable(snapshot.data!.purchaseList!);
            }
          }
        });
  }

  //   {
//   "fromDate": 0,
//"toDate": 0,//
//   "issueBy": "string",
//   "pageNo": 0,
//   "pageSize": 0,
//
//   "warehouseId": "string"
// }

  Widget getStockOutTable() {
    return FutureBuilder<StockOutListModel>(
        future: APIManager().getStockOutList(0, 0, "", 0, 20, ""),
        builder:
            (BuildContext context, AsyncSnapshot<StockOutListModel> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(
              color: LisColor.infoColor,
            ));
          } else {
            if (snapshot.hasError) {
              return const Text(
                "Unable to get stock please try again later",
                style: TextStyle(color: LisColor.errorColor),
              );
            } else {
              if (snapshot.data!.materialIssueList!.isEmpty) {
                return const Center(
                  child: Text(
                    "No stock found",
                    style: TextStyle(color: LisColor.errorColor),
                  ),
                );
              }
              return getStockOutDataTable(snapshot.data!.materialIssueList!);
            }
          }
        });
  }

  List<StockOutTableModel> getStockOutTableData(List<StockOutModel> stockIn) {
    List<StockOutTableModel> model = [];
    for (StockOutModel som in stockIn) {
      for (ImsMaterialIssueItemList pil in som.imsMaterialIssueItemList!) {
        StockOutTableModel stockOutTableModel = StockOutTableModel();
        stockOutTableModel.issueDate = som.issuedAt!;
        stockOutTableModel.issueName = som.issuedName.toString();
        stockOutTableModel.itemName = pil.itemName.toString();
        stockOutTableModel.quantity = pil.quantity.toString();
        stockOutTableModel.testingFacility = som.warehouseName.toString();

        model.add(stockOutTableModel);
      }
    }
    return model;
  }

  Widget getStockOutDataTable(List<StockOutModel> stockOutList) {
    return Expanded(
      child: ValueListenableBuilder(
        valueListenable: MasterTestStore().getBox().listenable(),
        builder: (context, box, child) {
          var stockoutData = getStockOutTableData(stockOutList);
          var datasource = StockOutDataSource(context, stockoutData);

          return PaginatedDataTable2(
            headingRowColor: MaterialStateColor.resolveWith(
                (states) => const Color.fromARGB(255, 90, 111, 144)),
            horizontalMargin: 20,
            checkboxHorizontalMargin: 12,
            columnSpacing: 1,
            headingRowHeight: 40,
            wrapInCard: false,
            columns: _columnsStockOut,
            source: datasource,
            controller: _controller,
            rowsPerPage: 15,
            hidePaginator: true,
            renderEmptyRowsInTheEnd: true,
          );
        },
      ),
    );
  }

  List<StockInTableModel> getStockInTableData(List<StockInModel> stockIn) {
    List<StockInTableModel> model = [];
    for (StockInModel sim in stockIn) {
      for (PurchaseItemList pil in sim.purchaseItemList!) {
        StockInTableModel stockInTableModel = StockInTableModel();
        stockInTableModel.poNumber = sim.poNumber.toString();
        stockInTableModel.date = sim.poDate!;
        stockInTableModel.vendor = sim.vendorName.toString();
        stockInTableModel.itemName = pil.itemName.toString();
        stockInTableModel.quantity = pil.quantity.toString();
        stockInTableModel.testinFacility = pil.warehouseName.toString();
        stockInTableModel.receivedBy = sim.receivedBy.toString();
        model.add(stockInTableModel);
      }
    }
    return model;
  }

  Widget getStockInDataTable(List<StockInModel> stockInList) {
    return Expanded(
      child: ValueListenableBuilder(
        valueListenable: MasterTestStore().getBox().listenable(),
        builder: (context, box, child) {
          var stockInData = getStockInTableData(stockInList);
          var datasource = StockInDataSource(context, stockInData);

          return PaginatedDataTable2(
            headingRowColor: MaterialStateColor.resolveWith(
                (states) => const Color.fromARGB(255, 90, 111, 144)),
            horizontalMargin: 20,
            checkboxHorizontalMargin: 12,
            columnSpacing: 1,
            headingRowHeight: 40,
            wrapInCard: false,
            columns: _columnsStockIn,
            source: datasource,
            controller: _controller,
            rowsPerPage: 15,
            hidePaginator: true,
            renderEmptyRowsInTheEnd: true,
          );
        },
      ),
    );
  }

  Widget getStockInHandDataTable(List<StackDetails> stockInHandList) {
    return Expanded(
      child: ValueListenableBuilder(
        valueListenable: MasterTestStore().getBox().listenable(),
        builder: (context, box, child) {
          var datasource = StockInHandDataSource(context, stockInHandList);

          return PaginatedDataTable2(
            headingRowColor: MaterialStateColor.resolveWith(
                (states) => const Color.fromARGB(255, 90, 111, 144)),
            horizontalMargin: 20,
            checkboxHorizontalMargin: 12,
            columnSpacing: 1,
            headingRowHeight: 40,
            wrapInCard: false,
            columns: _columnsStockInHand,
            source: datasource,
            controller: _controller,
            rowsPerPage: 15,
            hidePaginator: true,
            renderEmptyRowsInTheEnd: true,
          );
        },
      ),
    );
  }

  List<DataColumn> get _columnsStockInHand {
    return [
      const DataColumn2(
        numeric: false,
        //size: ColumnSize.S,
        fixedWidth: 80,
        label: Text(
          'S. No.',
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Item Name',
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Item Code',
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Testing Facility',
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Stock In Hand',
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
    ];
  }

  List<DataColumn> get _columnsStockIn {
    return [
      const DataColumn2(
        numeric: false,
        //size: ColumnSize.S,
        fixedWidth: 80,
        label: Text(
          'S. No.',
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'PO Number',
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Date',
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Vendor',
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Item Name',
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Quantity',
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Testing Facility',
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Received By',
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
    ];
  }

  List<DataColumn> get _columnsStockOut {
    return [
      const DataColumn2(
        numeric: false,
        //size: ColumnSize.S,
        fixedWidth: 80,
        label: Text(
          'S. No.',
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Issue Date',
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Issue Name',
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Item Name',
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Quantity',
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Testing Facility',
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
    ];
  }
}

class StockInHandDataSource extends DataTableSource {
  final BuildContext context;
  final List<StackDetails> dataHolder;
  // Add row tap handlers and show snackbar
  bool hasRowTaps = false;
  // Override height values for certain rows
  bool hasRowHeightOverrides = false;
  // Color each Row by index's parity
  bool hasZebraStripes = true;

  StockInHandDataSource(this.context, this.dataHolder);

  void sort<T>(
      Comparable<T> Function(StackDetails d) getField, bool ascending) {
    dataHolder.sort((a, b) {
      final aValue = getField(a);
      final bValue = getField(b);
      return ascending
          ? Comparable.compare(aValue, bValue)
          : Comparable.compare(bValue, aValue);
    });
    notifyListeners();
  }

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
        DataCell(SizedBox(
          width: 50,
          child: Text(
            (index + 1).toString(),
            style: const TextStyle(color: Colors.white70),
          ),
        )),
        DataCell(Text(
          dh.itemName.toString(),
          style: const TextStyle(color: Colors.white70),
        )),
        DataCell(
          Text(
            dh.itemCode == null ? "" : dh.itemCode.toString(),
            style: const TextStyle(
              color: Colors.white70,
            ),
          ),
        ),
        DataCell(Text(
          dh.warehouseName.toString(),
          style: const TextStyle(color: Colors.white70),
        )),
        DataCell(Text(
          "${dh.quantityAvailable.toString()} - ${dh.itemUnit.toString()}",
          style: const TextStyle(color: Colors.white70),
        )),
      ],
    );
  }

  @override
  int get rowCount => dataHolder.length;

  @override
  bool get isRowCountApproximate => false;

  @override
  int get selectedRowCount => 0;
}

class StockInTableModel {
  String sNo = "";
  String poNumber = "";
  int date = 0;
  String vendor = "";
  String itemName = "";
  String quantity = "";
  String testinFacility = "";
  String receivedBy = "";
}

class StockInDataSource extends DataTableSource {
  final BuildContext context;
  final List<StockInTableModel> dataHolder;
  // Add row tap handlers and show snackbar
  bool hasRowTaps = false;
  // Override height values for certain rows
  bool hasRowHeightOverrides = false;
  // Color each Row by index's parity
  bool hasZebraStripes = true;

  StockInDataSource(this.context, this.dataHolder);

  void sort<T>(
      Comparable<T> Function(StockInTableModel d) getField, bool ascending) {
    dataHolder.sort((a, b) {
      final aValue = getField(a);
      final bValue = getField(b);
      return ascending
          ? Comparable.compare(aValue, bValue)
          : Comparable.compare(bValue, aValue);
    });
    notifyListeners();
  }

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
        DataCell(SizedBox(
          width: 50,
          child: Text(
            (index + 1).toString(),
            style: const TextStyle(color: Colors.white70),
          ),
        )),
        DataCell(Text(
          dh.poNumber.toString(),
          style: const TextStyle(color: Colors.white70),
        )),
        DataCell(
          Text(
            getSelectdDateString(dh.date),
            style: const TextStyle(
              color: Colors.white70,
            ),
          ),
        ),
        DataCell(Text(
          dh.vendor.toString(),
          style: const TextStyle(color: Colors.white70),
        )),
        DataCell(Text(
          dh.itemName.toString(),
          style: const TextStyle(color: Colors.white70),
        )),
        DataCell(Text(
          dh.quantity.toString(),
          style: const TextStyle(color: Colors.white70),
        )),
        DataCell(Text(
          dh.testinFacility.toString(),
          style: const TextStyle(color: Colors.white70),
        )),
        DataCell(Text(
          dh.receivedBy.toString(),
          style: const TextStyle(color: Colors.white70),
        )),
      ],
    );
  }

  @override
  int get rowCount => dataHolder.length;

  @override
  bool get isRowCountApproximate => false;

  @override
  int get selectedRowCount => 0;

  String getSelectdDateString(int timestamp) {
    var date = DateTime.fromMillisecondsSinceEpoch(timestamp);
    return "${date.day} - ${date.month} - ${date.year}";
  }
}

class StockOutTableModel {
  String sNo = "";
  int issueDate = 0;
  String issueName = "";
  String itemName = "";
  String quantity = "";
  String testingFacility = "";
}

class StockOutDataSource extends DataTableSource {
  final BuildContext context;
  final List<StockOutTableModel> dataHolder;
  // Add row tap handlers and show snackbar
  bool hasRowTaps = false;
  // Override height values for certain rows
  bool hasRowHeightOverrides = false;
  // Color each Row by index's parity
  bool hasZebraStripes = true;

  StockOutDataSource(this.context, this.dataHolder);

  void sort<T>(
      Comparable<T> Function(StockOutTableModel d) getField, bool ascending) {
    dataHolder.sort((a, b) {
      final aValue = getField(a);
      final bValue = getField(b);
      return ascending
          ? Comparable.compare(aValue, bValue)
          : Comparable.compare(bValue, aValue);
    });
    notifyListeners();
  }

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
        DataCell(SizedBox(
          width: 50,
          child: Text(
            (index + 1).toString(),
            style: const TextStyle(color: Colors.white70),
          ),
        )),
        DataCell(Text(
          getSelectdDateString(dh.issueDate),
          style: const TextStyle(color: Colors.white70),
        )),
        DataCell(
          Text(
            dh.issueName.toString(),
            style: const TextStyle(
              color: Colors.white70,
            ),
          ),
        ),
        DataCell(Text(
          dh.itemName.toString(),
          style: const TextStyle(color: Colors.white70),
        )),
        DataCell(Text(
          dh.quantity.toString(),
          style: const TextStyle(color: Colors.white70),
        )),
        DataCell(Text(
          dh.testingFacility.toString(),
          style: const TextStyle(color: Colors.white70),
        )),
      ],
    );
  }

  @override
  int get rowCount => dataHolder.length;

  @override
  bool get isRowCountApproximate => false;

  @override
  int get selectedRowCount => 0;

  String getSelectdDateString(int timestamp) {
    var date = DateTime.fromMillisecondsSinceEpoch(timestamp);
    return "${date.day} - ${date.month} - ${date.year}";
  }
}
