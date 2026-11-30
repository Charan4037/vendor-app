import 'package:flutter/material.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/debouncer.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/styles.dart';

class SearchFieldWidget extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final IconData suffixIcon;
  final Function iconPressed;
  final Function? onSubmit;
  final ValueChanged<String>? onChanged;
  final bool fromReview;
  const SearchFieldWidget({super.key, required this.controller, required this.hint, required this.suffixIcon, required this.iconPressed, this.onSubmit,
    this.onChanged, this.fromReview = false});

  @override
  State<SearchFieldWidget> createState() => _SearchFieldWidgetState();
}

class _SearchFieldWidgetState extends State<SearchFieldWidget> {
  final Debouncer _debouncer = Debouncer(delay: const Duration(milliseconds: 500));

  @override
  void dispose() {
    _debouncer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final BorderRadius radius = BorderRadius.circular(widget.fromReview ? 50 : 14);

    return Container(
      decoration: BoxDecoration(borderRadius: radius, boxShadow: t.cardShadow),
      child: TextField(
        controller: widget.controller,
        textInputAction: TextInputAction.search,
        style: robotoRegular.copyWith(color: t.text),
        decoration: InputDecoration(
          hintText: widget.hint,
          hintStyle: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault, color: t.textMuted),
          border: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: t.cardBorder)),
          enabledBorder: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: t.cardBorder)),
          focusedBorder: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: t.brand, width: 1.4)),
          filled: true, fillColor: t.card,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          suffixIcon: IconButton(
            onPressed: widget.iconPressed as void Function()?,
            icon: Icon(widget.suffixIcon, color: t.textMuted),
          ),
        ),
        onSubmitted: widget.onSubmit as void Function(String)?,
        onChanged: widget.onChanged == null ? null : (value) => _debouncer.run(() => widget.onChanged!(value)),
      ),
    );
  }
}
