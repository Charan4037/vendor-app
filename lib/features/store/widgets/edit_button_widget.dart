import 'package:flutter/material.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';

class EditButtonWidget extends StatefulWidget {
  final Function onTap;
  const EditButtonWidget({super.key, required this.onTap});

  @override
  State<EditButtonWidget> createState() => _EditButtonWidgetState();
}

class _EditButtonWidgetState extends State<EditButtonWidget> {
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: isLoading ? null : () async{
        setState(() {
          isLoading = true;
        });
        await widget.onTap();
        setState(() {
          isLoading = false;
        });
      },
      child: Container(
        height: 36, width: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: t.tileBorder)),
        child: isLoading
            ? SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2.5, color: t.brand))
            : Icon(Icons.edit_outlined, color: t.brandDark, size: 19),
      ),
    );
  }
}
