import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/screens/sign_up/widgets/signup_input.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';

class BankCard extends StatefulWidget {
  const BankCard({super.key});

  @override
  State<BankCard> createState() => _BankCardState();
}

class _BankCardState extends State<BankCard> with TickerProviderStateMixin {
  late TabController tabController;

  @override
  void initState() {
    super.initState();

    tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          child: _tabBar(
            controller: tabController,
            tabTitles: [
              Tab(
                text: AppLanguage.bank,
                height: 35,
              ),
              Tab(
                text: AppLanguage.card,
                height: 35,
              ),
              Tab(
                text: AppLanguage.others,
                height: 35,
              )
            ],
          ),
        ),
        Space(spacing: Spacing.normal),
        SizedBox(
          height: 150,
          child: TabBarView(
            controller: tabController,
            children: [
              Column(
                children: [
                  Row(
                    children: [
                      TextDisplay(
                        fontWeight: FontWeight.bold,
                        fontSize: FontSize.normalPlus,
                        text: AppLanguage.reEnterTheNumber,
                        textAlign: TextAlign.start,
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: SignupInput(
                          border: OutlineInputBorder(
                              borderSide: BorderSide(color: AppColors.white),
                              borderRadius: BorderRadius.horizontal(
                                  left: Radius.circular(
                                      Dimensions.CARD_ROUNDING))),
                          textAlign: TextAlign.start,
                          height: 40,
                          hintText: AppLanguage.accountHint,
                          onChanged: (value) {},
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: SignupInput(
                          borderRadius: BorderRadius.horizontal(
                              right: Radius.circular(Dimensions.CARD_ROUNDING)),
                          border: OutlineInputBorder(
                              borderSide: BorderSide(color: AppColors.white),
                              borderRadius: BorderRadius.horizontal(
                                  right: Radius.circular(
                                      Dimensions.CARD_ROUNDING))),
                          textAlign: TextAlign.start,
                          height: 40,
                          hintText: AppLanguage.routingHint,
                          onChanged: (value) {},
                        ),
                      )
                    ],
                  ),
                  Space(
                    spacing: Spacing.small,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: 3,
                        child: SizedBox(
                          height: 40,
                          child: _options(),
                        ),
                      ),
                      Space(
                        spacing: Spacing.normal,
                      ),
                      Expanded(
                        flex: 2,
                        child: SignupInput(
                          borderRadius: BorderRadius.horizontal(
                              right: Radius.circular(Dimensions.CARD_ROUNDING)),
                          border: OutlineInputBorder(
                              borderSide: BorderSide(color: AppColors.white),
                              borderRadius: BorderRadius.all(
                                   Radius.circular(
                                      Dimensions.CARD_ROUNDING))),
                          textAlign: TextAlign.start,
                          height: 40,
                          hintText: AppLanguage.nickNameThisBank,
                          onChanged: (value) {},
                        ),
                      )
                    ],
                  ),
                ],
              ),
              Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: SignupInput(
                          border: OutlineInputBorder(
                              borderSide: BorderSide(color: AppColors.white),
                              borderRadius: BorderRadius.horizontal(
                                  left: Radius.circular(
                                      Dimensions.CARD_ROUNDING))),
                          textAlign: TextAlign.start,
                          height: 40,
                          hintText: AppLanguage.cardHint,
                          onChanged: (value) {},
                        ),
                      ),
                      Expanded(
                        child: SignupInput(
                          borderRadius: BorderRadius.zero,
                          border: OutlineInputBorder(
                            borderSide: BorderSide(color: AppColors.white),
                            borderRadius: BorderRadius.zero,
                          ),
                          textAlign: TextAlign.start,
                          height: 40,
                          hintText: AppLanguage.dateHint,
                          onChanged: (value) {},
                        ),
                      ),
                      Expanded(
                        child: SignupInput(
                          borderRadius: BorderRadius.zero,
                          border: OutlineInputBorder(
                            borderSide: BorderSide(color: AppColors.white),
                            borderRadius: BorderRadius.zero,
                          ),
                          textAlign: TextAlign.start,
                          height: 40,
                          hintText: AppLanguage.cvv,
                          onChanged: (value) {},
                        ),
                      ),
                      Expanded(
                        child: SignupInput(
                          borderRadius: BorderRadius.horizontal(
                              right: Radius.circular(Dimensions.CARD_ROUNDING)),
                          border: OutlineInputBorder(
                              borderSide: BorderSide(color: AppColors.white),
                              borderRadius: BorderRadius.horizontal(
                                  right: Radius.circular(
                                      Dimensions.CARD_ROUNDING))),
                          textAlign: TextAlign.start,
                          height: 40,
                          hintText: AppLanguage.zipCode,
                          onChanged: (value) {},
                        ),
                      )
                    ],
                  ),
                  Space(
                    spacing: Spacing.small,
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: 3,
                        child: SizedBox(
                          height: 40,
                          child: _options(),
                        ),
                      ),
                      Space(
                        spacing: Spacing.normal,
                      ),
                      Expanded(
                        flex: 2,
                        child: SignupInput(
                          borderRadius: BorderRadius.all(
                               Radius.circular(Dimensions.CARD_ROUNDING)),
                          border: OutlineInputBorder(
                              borderSide: BorderSide(color: AppColors.white),
                              borderRadius: BorderRadius.all(
                                   Radius.circular(
                                      Dimensions.CARD_ROUNDING))),
                          textAlign: TextAlign.start,
                          height: 40,
                          hintText: AppLanguage.nickNameCard,
                          onChanged: (value) {},
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(),
            ],
          ),
        ),
        Space(spacing: Spacing.normal),
      ],
    );
  }

  Widget _options() {
    return CustomDropDown(
        selectedItemColor: FontColor.white,
        borderColor: AppColors.mainAccent,
        options: AppLanguage.paymentCardOptions,
        values: AppConstants.patmentCard,
        hintColor: FontColor.hintText,
        height: 34,
        width: double.infinity,
        hint: AppLanguage.makeThisMy,
        disabledValues: [],
        color: AppColors.mainAccent,
        iconColor: AppColors.white,
        onChanged: (value) {});
  }

  Widget _tabBar(
      {required List<Tab> tabTitles,
      double? labelPadding,
      required TabController controller}) {
    return Center(
        child: TabBar(
      padding: EdgeInsets.zero,
      indicator: BoxDecoration(),
      isScrollable: false,
      controller: controller,
      labelPadding: EdgeInsets.symmetric(
          horizontal: labelPadding ?? Dimensions.XXLARGE_MARGIN),
      labelColor: FontColor.appAccent.color,
      unselectedLabelColor: AppColors.feintDark,
      tabAlignment: TabAlignment.center,
      labelStyle: TextStyle(
        fontSize: FontSize.large.fontSize,
        fontWeight: FontWeight.bold,
      ),
      tabs: tabTitles,
    ));
  }
}
