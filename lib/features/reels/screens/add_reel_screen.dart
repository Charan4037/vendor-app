import 'dart:io';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sixam_mart_store/common/models/config_model.dart';
import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_asset_image_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_text_field_widget.dart';
import 'package:sixam_mart_store/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/reels/controllers/reels_controller.dart';
import 'package:sixam_mart_store/features/reels/domain/models/reel_model.dart';
import 'package:sixam_mart_store/features/reels/widgets/reel_item_selector_widget.dart';
import 'package:sixam_mart_store/features/reels/widgets/reel_preview_dialog_widget.dart';
import 'package:sixam_mart_store/features/rental_module/provider/domain/models/vehicle_list_model.dart' as vehicle_model;
import 'package:sixam_mart_store/features/service_module/store/domain/models/service_list_model.dart' as service_model;
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/features/store/domain/models/item_model.dart';
import 'package:sixam_mart_store/helper/date_converter_helper.dart';
import 'package:sixam_mart_store/helper/image_size_checker.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';

class AddReelScreen extends StatefulWidget {
  final Reel? reel;
  const AddReelScreen({super.key, this.reel});

  @override
  State<AddReelScreen> createState() => _AddReelScreenState();
}

class _AddReelScreenState extends State<AddReelScreen> with TickerProviderStateMixin {
  final List<TextEditingController> _descriptionController = [];
  final List<FocusNode> _descriptionFocusNode = [];
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final List<Language>? _languageList = Get.find<SplashController>().configModel!.language;
  TabController? _tabController;
  final List<Tab> _tabs = [];

  int _scheduleType = 0; // 0 = All Time, 1 = Custom Schedule
  final TextEditingController _dateRangeController = TextEditingController();
  DateTimeRange? _selectedDateRange;

  XFile? _thumbnailImage;
  XFile? _mediaFile;
  bool _isVideoFile = false;
  
  bool _orderNowButton = false;
  int? _selectedProductId;

  String? _networkThumbnailUrl;
  String? _networkVideoUrl;

  late bool _isUpdate;

  String get _maxFileSizeText {
    final double maxFileSize = Get.find<SplashController>().configModel!.validationConfig!.maxFileSize;
    if(maxFileSize % 1 == 0) {
      return maxFileSize.toInt().toString();
    }
    return maxFileSize.toString();
  }

  String get _imageSizeErrorText => 'image_size_exceeds'.trParams({'size' : _maxFileSizeText});

  @override
  void initState() {
    super.initState();

    _isUpdate = widget.reel != null;

    _tabController = TabController(length: _languageList!.length, vsync: this);
    for (var language in _languageList) {
      _tabs.add(Tab(text: language.value));
      _descriptionController.add(TextEditingController());
      _descriptionFocusNode.add(FocusNode());
    }

    if (_isUpdate) {
      _prefillForm();
    }

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (_isUpdate && widget.reel != null) {
        // Fetch full reel details with product_id
        final Reel? reelDetails = await Get.find<ReelsController>().getReelDetails(widget.reel!.id!);
        if (reelDetails != null) {
          _selectedProductId = reelDetails.productId;
        }
      }

      // Load items/vehicles for the selector
      await Get.find<ReelsController>().getReelItemList();

      if (_isUpdate) {
        setState(() {});
      }
    });
  }

  void _prefillForm() {
    final reel = widget.reel!;

    // Debug: Print reel data
    print('========== EDIT REEL DATA ==========');
    print('Reel ID: ${reel.id}');
    print('Description: ${reel.description}');
    print('Order Now Button: ${reel.orderNowButton}');
    print('Selected Product ID (itemId): ${reel.itemId}');
    print('Thumbnail URL: ${reel.thumbnailFullUrl}');
    print('Video URL: ${reel.videoFullUrl}');
    print('Is Always Visible: ${reel.isAlwaysVisible}');
    print('Start Date: ${reel.startDate}');
    print('End Date: ${reel.endDate}');
    print('===================================');

    _descriptionController[0].text = reel.description ?? '';

    _networkThumbnailUrl = reel.thumbnailFullUrl;
    _networkVideoUrl = reel.videoFullUrl;
    if (_networkVideoUrl != null && _networkVideoUrl!.isNotEmpty) {
      _isVideoFile = true;
    }

    _orderNowButton = reel.orderNowButton ?? false;
    _selectedProductId = reel.itemId;

    if (reel.isAlwaysVisible == true) {
      _scheduleType = 0;
    } else {
      _scheduleType = 1;
      if (reel.startDate != null && reel.endDate != null) {
        try {
          DateTime start = DateTime.parse(reel.startDate!);
          DateTime end = DateTime.parse(reel.endDate!);
          _selectedDateRange = DateTimeRange(start: start, end: end);
          String firstDate = DateConverterHelper.stringToMDY(start.toString());
          String lastDate = DateConverterHelper.stringToMDY(end.toString());
          _dateRangeController.text = '$firstDate - $lastDate';
        } catch (_) {}
      }
    }
  }

  @override
  void dispose() {
    for (var controller in _descriptionController) {
      controller.dispose();
    }
    for (var node in _descriptionFocusNode) {
      node.dispose();
    }
    _dateRangeController.dispose();
    _tabController?.dispose();
    super.dispose();
  }

  List<Item> _convertToItems(dynamic data) {
    if (data == null) return [];

    if (data is List<vehicle_model.Vehicles>) {
      return data.map((vehicle) => Item(id: vehicle.id, name: vehicle.name)).toList();
    } else if (data is List<service_model.Service>) {
      return data.map((service) => Item(id: service.id, name: service.name)).toList();
    } else if (data is List<Item>) {
      return data;
    }
    return [];
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    return Scaffold(
      backgroundColor: t.page,
      appBar: CustomAppBarWidget(title: _isUpdate ? 'update_reel'.tr : 'create_reel'.tr),
      body: Column(
        children: [
          Expanded(
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                  _buildReelInfoSection(),
                  const SizedBox(height: 16),

                  _buildReelValidationSection(),
                  const SizedBox(height: 16),

                  _buildThumbnailUploadSection(),
                  const SizedBox(height: 16),

                  _buildFileUploadSection(),
                  const SizedBox(height: 16),

                  _buildCallToActionSection(),
                  const SizedBox(height: 24),
                ]),
              ),
            ),
          ),

          _buildBottomButtons(),
        ],
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 80),
        child: FloatingActionButton(
          heroTag: 'add_reel_fab',
          backgroundColor: Colors.transparent,
          elevation: 0,
          onPressed: _showPreviewDialog,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              const CustomAssetImageWidget(Images.reelPreview, height: 100, width: 100),
              Positioned(
                bottom: -15, left: -3, right: -3,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    color: t.brand,
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.18), blurRadius: 6, offset: const Offset(0, 2))],
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  child: Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Icon(Icons.remove_red_eye_outlined, size: 14, color: Colors.white),
                    const SizedBox(width: 3),
                    Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: Text('preview'.tr, maxLines: 1, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeExtraSmall, color: Colors.white)))),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// A white rounded card with a soft green icon tile, a bold title and a muted line of help, then the [child].
  Widget _sectionCard({required IconData icon, required String title, required String subtitle, bool required = false, required Widget child}) {
    final ProfileTokens t = ProfileTokens.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: t.cardBorder),
        boxShadow: t.cardShadow,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            height: 38, width: 38,
            decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: t.tileBorder)),
            child: Icon(icon, size: 20, color: t.brandDark),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text.rich(
              TextSpan(text: title, children: required ? [
                TextSpan(text: ' *', style: robotoBold.copyWith(color: Theme.of(context).colorScheme.error)),
              ] : null),
              style: robotoBold.copyWith(fontSize: 16.5, height: 1.25, color: t.text),
            ),
            const SizedBox(height: 3),
            Text(subtitle, style: robotoRegular.copyWith(color: t.textMuted, fontSize: 12.5, height: 1.35)),
          ])),
        ]),
        const SizedBox(height: 16),
        child,
      ]),
    );
  }

  Widget _buildReelInfoSection() {
    final ProfileTokens t = ProfileTokens.of(context);
    return _sectionCard(
      icon: Icons.movie_creation_outlined,
      title: 'reel_info'.tr,
      subtitle: 'upload_a_video_and_add_details_to_create_a_new_reel_for_your_store'.tr,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        /// one pill per language
        SizedBox(
          height: 38,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _tabs.length,
            itemBuilder: (context, index) {
              final bool selected = _tabController!.index == index;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () {
                    _tabController!.index = index;
                    setState(() {});
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: selected ? t.brand : t.neutralTileBg,
                      border: Border.all(color: selected ? t.brand : t.neutralTileBorder),
                    ),
                    child: Text(
                      _languageList![index].value ?? '', maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: (selected ? robotoBold : robotoMedium).copyWith(fontSize: 13.5, color: selected ? Colors.white : t.textSecondary),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 14),

        CustomTextFieldWidget(
          hintText: 'short_description'.tr,
          labelText: '${'short_description'.tr} (${_tabController!.index == 0 ? 'default'.tr : _languageList![_tabController!.index].value ?? ''})',
          controller: _descriptionController[_tabController!.index],
          focusNode: _descriptionFocusNode[_tabController!.index],
          capitalization: TextCapitalization.sentences,
          maxLines: 3,
          showTitle: false,
          required: _tabController!.index == 0,
          maxLength: 100,
          validator: (value) {
            if (_tabController!.index == 0 && (value == null || value.trim().isEmpty)) {
              return 'enter_short_description'.tr;
            }
            return null;
          },
        ),
      ]),
    );
  }

  Widget _buildReelValidationSection() {
    final ProfileTokens t = ProfileTokens.of(context);
    return _sectionCard(
      icon: Icons.event_available_outlined,
      title: 'reel_validation'.tr,
      subtitle: 'here_you_can_setup_the_food_information'.tr,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        /// two choice cards side by side (stacked when the screen is narrow)
        LayoutBuilder(builder: (context, constraints) {
          final Widget all = _buildRadioOption(
            title: 'all_time'.tr,
            subtitle: 'this_reel_will_always_be_visible_to_customers'.tr,
            value: 0,
          );
          final Widget custom = _buildRadioOption(
            title: 'custom_schedule'.tr,
            subtitle: 'specify_the_start_and_end_dates_for_the_reel'.tr,
            value: 1,
          );
          if (constraints.maxWidth < 300) {
            return Column(children: [all, const SizedBox(height: 10), custom]);
          }
          return IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Expanded(child: all),
            const SizedBox(width: 10),
            Expanded(child: custom),
          ]));
        }),

        if (_scheduleType == 1) ...[
          const SizedBox(height: 14),

          InkWell(
            onTap: () async {
              DateTimeRange? dateTimeRange = await showDateRangePicker(
                initialEntryMode: DatePickerEntryMode.calendar,
                context: context,
                firstDate: DateTime.now(),
                lastDate: DateTime(3000),
                currentDate: DateTime.now(),
                initialDateRange: _selectedDateRange,
              );

              if (dateTimeRange != null) {
                _selectedDateRange = dateTimeRange;
                String firstDate = DateConverterHelper.stringToMDY(dateTimeRange.start.toString());
                String lastDate = DateConverterHelper.stringToMDY(dateTimeRange.end.toString());
                _dateRangeController.text = '$firstDate - $lastDate';
                setState(() {});
              }
            },
            child: CustomTextFieldWidget(
              controller: _dateRangeController,
              hintText: 'select_date'.tr,
              labelText: 'select_date'.tr,
              showTitle: false,
              isEnabled: false,
              suffixChild: Icon(Icons.date_range_rounded, color: t.brandDark),
            ),
          ),
        ],
      ]),
    );
  }

  /// One schedule choice: a rounded card, the chosen one tinted green with a green outline.
  Widget _buildRadioOption({required String title, required String subtitle, required int value}) {
    final ProfileTokens t = ProfileTokens.of(context);
    final bool isSelected = _scheduleType == value;
    final BorderRadius radius = BorderRadius.circular(14);
    return Container(
      decoration: BoxDecoration(
        color: isSelected ? t.tileBg : t.card,
        borderRadius: radius,
        border: Border.all(color: isSelected ? t.brand : t.cardBorder, width: isSelected ? 1.6 : 1),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () {
            setState(() {
              _scheduleType = value;
            });
          },
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded, size: 22, color: isSelected ? t.brand : t.chevron),
              const SizedBox(width: 8),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 14, color: t.text)),
                  const SizedBox(height: 3),
                  Text(subtitle, style: robotoRegular.copyWith(fontSize: 12, height: 1.3, color: t.textMuted), maxLines: 4, overflow: TextOverflow.ellipsis),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  /// The dotted rounded box to tap when adding a picture or video.
  Widget _dottedBox({required VoidCallback onTap, required double height, double? width, required Widget child}) {
    final ProfileTokens t = ProfileTokens.of(context);
    return DottedBorder(
      options: RoundedRectDottedBorderOptions(
        color: t.tileBorder,
        strokeWidth: 1.4,
        dashPattern: const [6, 4],
        radius: const Radius.circular(16),
      ),
      child: Material(
        color: t.tileBg,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(height: height, width: width ?? double.infinity, child: child),
        ),
      ),
    );
  }

  /// "Click to add": a soft cloud tile and a green label.
  Widget _addPrompt() {
    final ProfileTokens t = ProfileTokens.of(context);
    return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(
        height: 44, width: 44,
        decoration: BoxDecoration(color: t.card, shape: BoxShape.circle, border: Border.all(color: t.tileBorder)),
        child: Icon(Icons.cloud_upload_outlined, color: t.brandDark, size: 24),
      ),
      const SizedBox(height: 8),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Text('click_to_add'.tr, maxLines: 2, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(color: t.brandDark, fontSize: 13)),
      ),
    ]);
  }

  Widget _buildThumbnailUploadSection() {
    return _sectionCard(
      icon: Icons.image_outlined,
      title: 'upload_thumbnail_image'.tr,
      required: true,
      subtitle: 'thumbnail_image_format'.trParams({'size' : _maxFileSizeText}),
      child: Center(
        child: _dottedBox(
          onTap: _pickThumbnailImage,
          height: 132, width: 132,
          child: _thumbnailImage != null
              ? Image.file(File(_thumbnailImage!.path), height: 132, width: 132, fit: BoxFit.cover)
              : _networkThumbnailUrl != null && _networkThumbnailUrl!.isNotEmpty
              ? CustomImageWidget(image: _networkThumbnailUrl!, height: 132, width: 132, fit: BoxFit.cover)
              : _addPrompt(),
        ),
      ),
    );
  }

  Widget _buildFileUploadSection() {
    final ProfileTokens t = ProfileTokens.of(context);
    final reelsModule = Get.find<SplashController>().configModel!.reelsModule;
    final int maxSizeMb = reelsModule?.reelsMaxUploadSizeMb ?? 50;
    final int maxDuration = reelsModule?.reelsMaxDuration ?? 50;
    final String durationUnit = reelsModule?.reelsMaxDurationUnit ?? 'min';

    /// a picked or uploaded video: green video tile, its name, and "tap to change"
    Widget videoChosen(String name, {bool showChange = false}) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(
          height: 48, width: 48,
          decoration: BoxDecoration(color: t.card, shape: BoxShape.circle, border: Border.all(color: t.tileBorder)),
          child: Icon(Icons.videocam_rounded, color: t.brandDark, size: 26),
        ),
        const SizedBox(width: 12),
        Flexible(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(name, style: robotoBold.copyWith(fontSize: 13.5, color: t.text), maxLines: 1, overflow: TextOverflow.ellipsis),
          if(showChange) Text('tap_to_change'.tr, style: robotoMedium.copyWith(fontSize: 12, color: t.brandDark), maxLines: 1, overflow: TextOverflow.ellipsis),
        ])),
      ]),
    );

    return _sectionCard(
      icon: Icons.videocam_outlined,
      title: 'upload_a_file'.tr,
      required: true,
      subtitle: 'mp4_mov_jpg_png'.tr,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(color: t.neutralTileBg, borderRadius: BorderRadius.circular(12)),
          child: Text(
            '${'max_size'.tr}: $maxSizeMb MB · ${'max_duration'.tr}: $maxDuration $durationUnit (9:16 ${'recommended'.tr})',
            style: robotoMedium.copyWith(color: t.textSecondary, fontSize: 12, height: 1.35),
          ),
        ),
        const SizedBox(height: 14),

        _dottedBox(
          onTap: _pickMediaFile,
          height: 132,
          child: _mediaFile != null
              ? videoChosen(_mediaFile!.name)
              : _networkVideoUrl != null && _networkVideoUrl!.isNotEmpty
                  ? videoChosen('video_uploaded'.tr, showChange: true)
                  : _addPrompt(),
        ),
      ]),
    );
  }

  Widget _buildCallToActionSection() {
    final ProfileTokens t = ProfileTokens.of(context);
    final String moduleType = Get.find<AuthController>().getModuleType();
    bool isRental = moduleType == 'rental';
    bool isService = moduleType == 'service';
    bool isBooking = isRental || isService;
    return _sectionCard(
      icon: Icons.touch_app_outlined,
      title: 'call_to_action'.tr,
      subtitle: 'call_to_action_desc'.tr,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        Container(
          decoration: BoxDecoration(
            color: t.neutralTileBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: t.neutralTileBorder),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(isBooking? 'book_now_button'.tr : 'order_now_button'.tr, style: robotoBold.copyWith(fontSize: 14.5, color: t.text)),
                const SizedBox(height: 2),
                Text(
                  isBooking? 'show_book_now_button_on_reel'.tr : 'show_order_now_button_on_reel'.tr,
                  style: robotoRegular.copyWith(fontSize: 12, height: 1.3, color: t.textMuted),
                ),
              ]),
            ),
            const SizedBox(width: 10),
            CustomToggleButtonWidget(
              isActive: _orderNowButton,
              onTap: () {
                setState(() {
                  _orderNowButton = !_orderNowButton;
                });
              },
            ),
          ]),
        ),

        if (_orderNowButton) ...[
          const SizedBox(height: 14),
        ],
        GetBuilder<ReelsController>(builder: (reelsController) {
          final String moduleType = Get.find<AuthController>().getModuleType();
          final bool isRental = moduleType == 'rental';
          final bool isService = moduleType == 'service';
          final dynamic sourceData = isRental
              ? reelsController.reelVehicleList
              : isService ? reelsController.reelServiceList : reelsController.reelItemList;
          final List<Item> itemsToDisplay = _convertToItems(sourceData);

          return _orderNowButton
              ? ReelItemSelectorWidget(
                  items: itemsToDisplay,
                  selectedItemId: _selectedProductId,
                  isLoading: reelsController.isReelItemLoading,
                  onSelected: (value) => setState(() => _selectedProductId = value),
                )
              : const SizedBox.shrink();
        }),
      ]),
    );
  }


  Widget _buildBottomButtons() {
    final ProfileTokens t = ProfileTokens.of(context);
    return Container(
      decoration: BoxDecoration(
        color: t.card,
        border: Border(top: BorderSide(color: t.cardBorder)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(children: [
            Expanded(
              child: CustomButtonWidget(
                buttonText: 'reset'.tr,
                color: t.neutralTileBg, isBorder: true, borderColor: t.neutralTileBorder,
                textColor: t.text,
                onPressed: _resetForm,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: GetBuilder<ReelsController>(builder: (reelsController) {
                return CustomButtonWidget(
                  isLoading: reelsController.isSubmitting,
                  buttonText: _isUpdate ? 'update'.tr : 'save'.tr,
                  onPressed: reelsController.isSubmitting ? null : _submitForm,
                );
              }),
            ),
          ]),
        ),
      ),
    );
  }

  Future<void> _pickThumbnailImage() async {
    final ImagePicker picker = ImagePicker();
    XFile? image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (image != null) {
      final double imageSize = await ImageSize.getImageSizeFromXFile(image);
      final SplashController splashController = Get.find<SplashController>();
      if (imageSize > splashController.configModel!.validationConfig!.maxFileSize) {
        showCustomSnackBar(_imageSizeErrorText);
        return;
      }

      setState(() {
        _thumbnailImage = image;
      });
    }
  }

  Future<void> _pickMediaFile() async {
    final ImagePicker picker = ImagePicker();
    XFile? video = await picker.pickVideo(source: ImageSource.gallery);
    if (video != null) {
      final reelsModule = Get.find<SplashController>().configModel!.reelsModule;
      final int maxSizeMb = reelsModule?.reelsMaxUploadSizeMb ?? 50;
      final int fileSizeInBytes = await File(video.path).length();
      final double fileSizeInMb = fileSizeInBytes / (1024 * 1024);

      if (fileSizeInMb > maxSizeMb) {
        showCustomSnackBar('${'video_size_exceeds'.tr} $maxSizeMb MB');
        return;
      }

      setState(() {
        _mediaFile = video;
        _isVideoFile = true;
      });
    }
  }

  void _showPreviewDialog() {
    Get.dialog(
      ReelPreviewDialogWidget(
        description: _descriptionController[0].text,
        thumbnailImage: _thumbnailImage,
        mediaFile: _isVideoFile ? _mediaFile : null,
        isVideoFile: _isVideoFile && _mediaFile != null,
        networkThumbnailUrl: _thumbnailImage == null ? _networkThumbnailUrl : null,
        networkVideoUrl: _mediaFile == null ? _networkVideoUrl : null,
        orderNowButton: _orderNowButton,
      ),
      barrierDismissible: true,
      useSafeArea: true,
    );
  }

  void _resetForm() {
    setState(() {
      for (var controller in _descriptionController) {
        controller.clear();
      }
      _dateRangeController.clear();
      _selectedDateRange = null;
      _scheduleType = 0;
      _thumbnailImage = null;
      _mediaFile = null;
      _isVideoFile = false;
      _orderNowButton = false;
      _selectedProductId = null;
    });
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      if (!_isUpdate && _thumbnailImage == null) {
        showCustomSnackBar('upload_thumbnail_image'.tr);
        return;
      }
      if (!_isUpdate && _mediaFile == null) {
        showCustomSnackBar('upload_a_file'.tr);
        return;
      }
      if (_scheduleType == 1 && _selectedDateRange == null) {
        showCustomSnackBar('select_date'.tr);
        return;
      }
      if (_orderNowButton && _selectedProductId == null) {
        final bool isService = Get.find<AuthController>().getModuleType() == 'service';
        showCustomSnackBar(isService ? 'please_select_service'.tr : 'please_select_item'.tr);
        return;
      }

      Get.find<ReelsController>().submitReel(
        descriptionControllers: _descriptionController,
        languageList: _languageList!,
        thumbnail: _thumbnailImage,
        video: _mediaFile,
        isAlwaysVisible: _scheduleType == 0,
        dateRange: _selectedDateRange,
        reelId: _isUpdate ? widget.reel!.id : null,
        orderNowButton: _orderNowButton,
        productId: _orderNowButton ? _selectedProductId : null,
      );
    }
  }
}

class CustomToggleButtonWidget extends StatelessWidget {
  final bool isActive;
  final VoidCallback? onTap;

  const CustomToggleButtonWidget({super.key, required this.isActive, this.onTap});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final Widget toggle = AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: 46, height: 26,
      decoration: BoxDecoration(
        color: isActive ? t.brand : t.switchOff,
        borderRadius: BorderRadius.circular(999),
      ),
      padding: const EdgeInsets.all(3),
      child: AnimatedAlign(
        duration: const Duration(milliseconds: 180),
        alignment: isActive ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          height: 20, width: 20,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            boxShadow: [BoxShadow(color: Color(0x33000000), blurRadius: 3, offset: Offset(0, 1))],
          ),
        ),
      ),
    );

    return onTap == null ? toggle : InkWell(onTap: onTap, borderRadius: BorderRadius.circular(999), child: toggle);
  }
}
