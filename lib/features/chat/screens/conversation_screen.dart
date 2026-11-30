import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/features/chat/controllers/chat_controller.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/notification/domain/models/notification_body_model.dart';
import 'package:sixam_mart_store/features/chat/domain/models/conversation_model.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/util/app_constants.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_store/common/widgets/paginated_list_widget.dart';
import 'package:sixam_mart_store/features/chat/widgets/conversation_tile_widget.dart';
import 'package:sixam_mart_store/features/chat/widgets/search_field_widget.dart';

class ConversationScreen extends StatefulWidget {
  const ConversationScreen({super.key});

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();

    Get.find<ChatController>().getConversationList(1);
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return GetBuilder<ChatController>(builder: (chatController) {
      ConversationsModel? conversation0;
      if(chatController.searchConversationModel != null) {
        conversation0 = chatController.searchConversationModel;
      }else {
        conversation0 = chatController.conversationModel;
      }
        return Scaffold(
          backgroundColor: t.page,
          appBar: CustomAppBarWidget(title: 'conversation_list'.tr),
          body: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(children: [

              (conversation0 != null && conversation0.conversations != null) ? SearchFieldWidget(
                controller: _searchController,
                hint: 'search'.tr,
                suffixIcon: chatController.searchConversationModel != null ? Icons.close : Icons.search,
                onSubmit: (String text) {
                  if(_searchController.text.trim().isNotEmpty) {
                    chatController.searchConversation(_searchController.text.trim());
                  }else {
                    showCustomSnackBar('write_somethings'.tr);
                  }
                },
                iconPressed: () {
                  if(chatController.searchConversationModel != null) {
                    _searchController.text = '';
                    chatController.removeSearchMode();
                  }else {
                    if(_searchController.text.trim().isNotEmpty) {
                      chatController.searchConversation(_searchController.text.trim());
                    }else {
                      showCustomSnackBar('write_somethings'.tr);
                    }
                  }
                },
              ) : const SizedBox(),

              SizedBox(height: (conversation0 != null && conversation0.conversations != null
                  && chatController.conversationModel!.conversations!.isNotEmpty) ? 12 : 0),

              Expanded(child: (conversation0 != null && conversation0.conversations != null)
                  ? conversation0.conversations!.isNotEmpty  ? RefreshIndicator(
                    onRefresh: () async {
                      Get.find<ChatController>().getConversationList(1);
                    },
                    child: SingleChildScrollView(controller: _scrollController, physics: const AlwaysScrollableScrollPhysics(),
                        child: Center(child: SizedBox(width: 1170,
                        child:  PaginatedListWidget(
                          scrollController: _scrollController,
                          onPaginate: (int? offset) => chatController.getConversationList(offset!),
                          totalSize: conversation0.totalSize,
                          offset: conversation0.offset,
                          enabledPagination: chatController.searchConversationModel == null,
                          productView: ListView.builder(
                              itemCount: conversation0.conversations!.length,
                              padding: const EdgeInsets.only(bottom: 16),
                              physics: const NeverScrollableScrollPhysics(),
                              shrinkWrap: true,
                              itemBuilder: (context, index) {

                                Conversation conversation = conversation0!.conversations![index];

                                User? user;
                                String? type;
                                if(conversation.senderType == AppConstants.vendor) {
                                  user = conversation.receiver;
                                  type = conversation.receiverType;
                                }else {
                                  user = conversation.sender;
                                  type = conversation.senderType;
                                }

                                final String message = (conversation.lastMessage?.message ?? '').trim();
                                final int unread = user != null ? (conversation.unreadMessageCount ?? 0) : 0;
                                /// a number only when the other person wrote last; otherwise just a dot
                                final bool showNumber = conversation.lastMessage == null || user == null || conversation.lastMessage!.senderId == user.id;

                                return ConversationTile(
                                  name: user != null ? '${user.fName ?? ''} ${user.lName ?? ''}'.trim() : '${type!.tr} ${'deleted'.tr}',
                                  imageUrl: user?.imageFullUrl,
                                  roleLabel: user != null ? type!.tr : '',
                                  preview: message.isNotEmpty ? message : (conversation.lastMessage != null ? 'image'.tr : ''),
                                  previewIsImage: message.isEmpty && conversation.lastMessage != null,
                                  timeLabel: user != null ? conversationTimeLabel(conversation.lastMessageTime) : '',
                                  unreadCount: unread,
                                  showUnreadNumber: showNumber,
                                  onTap: () {
                                    if(user != null){
                                      Get.toNamed(RouteHelper.getChatRoute(
                                        /// The chat is with the OTHER person, so it is labelled with that person's type (when the store
                                        /// itself sent the last message the sender type is "vendor", which opened an empty page that never loaded).
                                        notificationBody: NotificationBodyModel(
                                          type: type == AppConstants.user ? AppConstants.customer : type,
                                          notificationType: NotificationType.message,
                                          customerId: (type == AppConstants.customer || type == AppConstants.user) ? (user.userId ?? user.id) : null,
                                          deliveryManId: type == AppConstants.deliveryMan ? (user.deliveryManId ?? user.id) : null,
                                        ),
                                        conversationId: conversation.id,
                                      ))!.then((value) => Get.find<ChatController>().getConversationList(1));
                                    }else{
                                      showCustomSnackBar('${'sorry_cannot_view_this_conversation'.tr} ${type!.tr} ${'may_have_been_removed_from'.tr} ${AppConstants.appName}');
                                    }
                                  },
                                );
                              },
                          ),
                        )))),
                  ) : Center(child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Container(
                        height: 84, width: 84,
                        decoration: BoxDecoration(color: t.tileBg, shape: BoxShape.circle, border: Border.all(color: t.tileBorder, width: 1.5)),
                        child: Icon(Icons.chat_bubble_outline_rounded, size: 38, color: t.brandDark),
                      ),
                      const SizedBox(height: 18),
                      Text('no_conversation_found'.tr, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 17, color: t.text)),
                    ]),
                  ))  :  const Center(child: CircularProgressIndicator()),
              ),

            ]),
          ),
        );
      }
    );
  }
}
