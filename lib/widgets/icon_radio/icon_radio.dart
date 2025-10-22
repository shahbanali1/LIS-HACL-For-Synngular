import 'package:flutter/material.dart';
import 'package:lis_desktop_app/widgets/icon_radio/radio_model.dart';

class IconRadioButton extends StatelessWidget {
  final RadioModel _item;
  const IconRadioButton(this._item, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 16.0, bottom: 16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.max,
        children: <Widget>[
          Icon(
            _item.icon,
            color: _getTextColor(),
          ),
          Visibility(
            visible: _item.text != null,
            child: Text(
              _item.text!,
              style: TextStyle(color: _getTextColor()),
            ),
          )
        ],
      ),
    );
  }

  Color _getTextColor() {
    if (_item.isSelected) {
      return Colors.blueAccent;
    }

    return Colors.white;
  }
}
