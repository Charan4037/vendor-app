import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sixam_mart_store/features/address/controllers/address_controller.dart';
import 'package:sixam_mart_store/features/address/domain/models/prediction_model.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/styles.dart';

class LocationSearchDialogWidget extends StatelessWidget {
  final GoogleMapController? mapController;
  const LocationSearchDialogWidget({super.key, required this.mapController});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final OutlineInputBorder fieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: t.neutralTileBorder),
    );

    return Scrollable(viewportBuilder: (context, viewPostOffset) => Container(
      margin: const EdgeInsets.only(top:  0),
      padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
      alignment: Alignment.topCenter,
      child: SafeArea(child: Material(
        color: t.card,
        elevation: 6, shadowColor: Colors.black.withValues(alpha: 0.2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: t.cardBorder)),
        child: SizedBox(width: context.width, child: TypeAheadField(
          hideOnEmpty: true,
          builder: (context, controller, focusNode) {
            return TextField(
              controller: controller,
              focusNode: focusNode,
              autofocus: true,
              textInputAction: TextInputAction.search,
              textCapitalization: TextCapitalization.words,
              keyboardType: TextInputType.streetAddress,
              decoration: InputDecoration(
                hintText: 'search_location'.tr,
                prefixIcon: Icon(Icons.search_rounded, color: t.textMuted),
                border: fieldBorder,
                enabledBorder: fieldBorder,
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: t.brand, width: 1.6)),
                hintStyle: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault + 1, color: Theme.of(context).disabledColor),
                filled: true, fillColor: t.card,
              ),
              style: robotoRegular.copyWith(color: t.text, fontSize: Dimensions.fontSizeLarge),
            );
          },
          suggestionsCallback: (pattern) async {
            return await Get.find<AddressController>().searchLocation(context, pattern);
          },
          itemBuilder: (context, PredictionModel suggestion) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(children: [
                Icon(Icons.location_on_rounded, color: t.brand, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(suggestion.description!, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(
                    color: t.text, fontSize: Dimensions.fontSizeDefault + 1, height: 1.3,
                  )),
                ),
              ]),
            );
          },
          onSelected: (PredictionModel suggestion) async {
            Position position = await Get.find<AddressController>().setSuggestedLocation(suggestion.placeId, suggestion.description, mapController);
            Get.back(result: position);
          },
        )),
      )),
    ));
  }
}
