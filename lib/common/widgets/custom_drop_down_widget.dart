import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/styles.dart';

class CustomDropDownWidget extends StatefulWidget {
  final String value;
  final String? title;
  final List<String?> dataList;
  final Function(String value) onChanged;
  const CustomDropDownWidget({super.key, required this.value, required this.title, required this.dataList, required this.onChanged});

  @override
  State<CustomDropDownWidget> createState() => _CustomDropDownWidgetState();
}

class _CustomDropDownWidgetState extends State<CustomDropDownWidget> {
  int? _value = 0;

  @override
  void initState() {
    super.initState();

    _value = (widget.dataList.isEmpty) ? 0 : (int.parse(widget.value));
  }

  @override
  Widget build(BuildContext context) {
    List<int> indexList = [];
    int length = 1;
    length = widget.dataList.length + 1;
    for(int index=0; index<length; index++) {
      indexList.add(index);
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      widget.title != null ? Text(
        widget.title!,
        style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor),
      ) : const SizedBox(),
      SizedBox(height: widget.title != null ? Dimensions.paddingSizeExtraSmall : 0),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Get.isDarkMode ? Colors.white.withValues(alpha: 0.18) : const Color(0xFFCBD3CE)),
        ),
        child: DropdownButton<int>(
          value: _value,
          borderRadius: BorderRadius.circular(14),
          icon: Icon(Icons.keyboard_arrow_down_rounded, color: Theme.of(context).hintColor),
          items: indexList.map((int value) {
            return DropdownMenuItem<int>(
              value: value,
              child: Text(value != 0 ? widget.dataList[value-1]!.tr : 'select'.tr),
            );
          }).toList(),
          onChanged: (int? value) {
            widget.onChanged(value.toString());
            setState(() {
              _value = value;
            });
          },
          isExpanded: true,
          underline: const SizedBox(),
        ),
      ),
    ]);
  }
}
