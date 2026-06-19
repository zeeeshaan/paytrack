import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paytrack/core/business/business_settings_store.dart';
import 'package:paytrack/core/receipt_mode/receipt_mode_store.dart';
import 'package:paytrack/core/constants/app_strings.dart';
import 'package:paytrack/core/helper/display_text.dart';
import 'package:paytrack/core/helper/image_picker.dart';
import 'package:paytrack/core/responsive/app_responsive.dart';
import 'package:paytrack/features/authentication/presentation/page/login_screen/login_screen.dart';
import 'package:paytrack/features/home_screen/domain/home_bloc/home_bloc.dart';
import 'package:paytrack/features/home_screen/domain/home_bloc/home_event.dart';
import 'package:paytrack/features/setting_screen/domain/settings_bloc/settings_bloc.dart';
import 'package:paytrack/features/setting_screen/domain/settings_bloc/settings_event.dart';
import 'package:paytrack/features/setting_screen/domain/settings_bloc/settings_state.dart';
import 'package:paytrack/features/receipt_screen/presentation/widgets/receipt_mode_picker/receipt_mode_picker_dialog.dart';
import 'package:paytrack/features/setting_screen/presentation/page/receipt_design_screen.dart';
import 'package:paytrack/features/setting_screen/presentation/widgets/edit_sheets/settings_business_edit_sheet.dart';
import 'package:paytrack/features/setting_screen/presentation/widgets/edit_sheets/settings_edit_field_sheet.dart';
import 'package:paytrack/shared/app_widgets/app_button.dart';
import 'package:paytrack/shared/app_widgets/app_top_bar.dart';
import 'package:paytrack/shared/app_widgets/app_toast.dart';

import '../widgets/logo_picker/logo_picker.dart';
import '../widgets/profile_summary_card/profile_summary_card.dart';
import '../widgets/section_header/header.dart';
import '../widgets/section_list/list_tile.dart';

/// Settings screen — UI only. Business logic lives in [SettingsBloc].
class SettingScreen extends StatelessWidget {
  final VoidCallback? onBusinessUpdated;

  const SettingScreen({super.key, this.onBusinessUpdated});

  @override
  Widget build(BuildContext context) {
    return _SettingsView(onBusinessUpdated: onBusinessUpdated);
  }
}

class _SettingsView extends StatefulWidget {
  const _SettingsView({this.onBusinessUpdated});

  final VoidCallback? onBusinessUpdated;

  @override
  State<_SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<_SettingsView> {
  String? _pendingLogoPath;
  int _logoVersion = 0;

  Future<void> _editProfileName(BuildContext context) async {
    final bloc = context.read<SettingsBloc>();
    final data = bloc.state.data;
    if (data == null) return;

    final value = await SettingsEditFieldSheet.show(
      context: context,
      title: 'Edit Profile Name',
      label: 'Full Name',
      initialValue: data.profile.fullName,
    );

    if (!context.mounted || value == null || value.isEmpty) return;

    bloc.add(
      SettingsProfileUpdateSubmitted(
        fullName: value,
        phone: data.profile.phone,
      ),
    );
  }

  Future<void> _editPhone(BuildContext context) async {
    final bloc = context.read<SettingsBloc>();
    final data = bloc.state.data;
    if (data == null) return;

    final value = await SettingsEditFieldSheet.show(
      context: context,
      title: 'Edit Phone',
      label: 'Phone Number',
      initialValue: data.profile.phone,
      keyboardType: TextInputType.phone,
    );

    if (!context.mounted || value == null || value.isEmpty) return;

    bloc.add(
      SettingsProfileUpdateSubmitted(
        fullName: data.profile.fullName,
        phone: value,
      ),
    );
  }

  Future<void> _editBusiness(BuildContext context) async {
    final bloc = context.read<SettingsBloc>();
    final business = bloc.state.data?.business;

    if (business == null) {
      await AppToast.error(
        context,
        message: 'Business profile not found. Please complete business setup.',
      );
      return;
    }

    final result = await SettingsBusinessEditSheet.show(
      context: context,
      business: business,
    );

    if (!context.mounted || result == null) return;

    bloc.add(
      SettingsBusinessUpdateSubmitted(
        name: result.name,
        email: result.email,
        phone: result.phone,
        address: result.address,
        currency: result.currency,
      ),
    );
  }

  Future<void> _openReceiptType(BuildContext context) async {
    await ReceiptModeStore.instance.ensureLoaded();
    final picked = await ReceiptModePickerDialog.show(
      context,
      current: ReceiptModeStore.instance.mode,
    );
    if (!context.mounted || picked == null) return;

    try {
      await ReceiptModeStore.instance.save(picked);
      await AppToast.success(context, message: AppStrings.receiptTypeSaved);
    } catch (_) {
      ReceiptModeStore.instance.apply(picked);
      await AppToast.success(context, message: AppStrings.receiptTypeSaved);
    }
  }

  Future<void> _openReceiptDesign(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ReceiptDesignScreen()),
    );

    if (!context.mounted) return;
    context.read<SettingsBloc>().add(const SettingsReceiptDesignUpdated());
  }

  void _onLogout(BuildContext context) {
    context.read<SettingsBloc>().add(const SettingsLogoutSubmitted());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SettingsBloc, SettingsState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) async {
        if (state.status == SettingsStatus.updateSuccess) {
          if (_pendingLogoPath != null) {
            setState(() {
              _pendingLogoPath = null;
              _logoVersion++;
            });
          }
          final currency = state.data?.business?.currency;
          if (currency != null && currency.isNotEmpty) {
            BusinessSettingsStore.instance.setCurrency(currency);
            context.read<HomeBloc>().add(HomeCurrencyUpdated(currency));
          }
          context.read<HomeBloc>().add(const HomeRefresh());
          widget.onBusinessUpdated?.call();
          await AppToast.success(context, message: 'Settings updated successfully!');
          return;
        }

        if (state.status == SettingsStatus.logoutSuccess) {
          await AppToast.success(context, message: AppStrings.logoutSuccess);
          if (!context.mounted) return;

          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const LoginScreen()),
            (route) => false,
          );
          return;
        }

        if (state.status == SettingsStatus.failure) {
          await AppToast.error(
            context,
            message: state.failureMessage ?? 'Something went wrong. Please try again.',
          );
          return;
        }

        if (state.status == SettingsStatus.validationError) {
          await AppToast.error(
            context,
            message: 'Please fix errors before saving',
          );
        }
      },
      child: BlocBuilder<SettingsBloc, SettingsState>(
        buildWhen: (previous, current) =>
            previous.status != current.status ||
            previous.data != current.data ||
            previous.isLoading != current.isLoading,
        builder: (context, state) {
          final sizes = ResponsiveSizes(context);
          final data = state.data;

          if (state.status == SettingsStatus.loading && data == null) {
            return AppPage(
              appBar: AppTopBar(
                title: AppStrings.navSettings,
                useHeadingStyle: true,
              ),
              body: const Center(child: CircularProgressIndicator()),
            );
          }

          if (data == null) {
            return AppPage(
              appBar: AppTopBar(
                title: AppStrings.navSettings,
                useHeadingStyle: true,
              ),
              body: Center(
                child: Padding(
                  padding: EdgeInsets.all(sizes.paddingLarge),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        state.failureMessage ??
                            'Unable to load settings. Please try again.',
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: sizes.paddingMedium),
                      AppButton(
                        text: 'Retry',
                        onPressed: () {
                          context.read<SettingsBloc>().add(const SettingsStarted());
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          final business = data.business;
          final profile = data.profile;

          return AppPage(
            appBar: AppTopBar(
              title: AppStrings.navSettings,
              useHeadingStyle: true,
            ),
            body: Stack(
              children: [
                SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    sizes.paddingMedium,
                    sizes.paddingSmall,
                    sizes.paddingMedium,
                    sizes.paddingXLarge,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SettingsProfileSummaryCard(
                        name: DisplayText.valueOrPlaceholder(profile.fullName),
                        email: DisplayText.valueOrPlaceholder(profile.email),
                        initials: data.initials,
                        receiptsCount: data.receiptsCount,
                        clientsCount: data.clientsCount,
                        revenueAmount: data.revenueAmount,
                        businessName: DisplayText.valueOrPlaceholder(
                          business?.name,
                          placeholder: 'No business yet',
                        ),
                      ),
                      SizedBox(height: sizes.paddingLarge),
                      const SettingSectionHeader(title: 'Receipt'),
                      ListenableBuilder(
                        listenable: ReceiptModeStore.instance,
                        builder: (context, _) {
                          return SettingGroup(
                            children: [
                              SettingListTile(
                                title: AppStrings.receiptTypeMenuTitle,
                                value: ReceiptModeStore.instance.mode?.title ??
                                    'Not set',
                                leadingIcon: Icons.receipt_long_outlined,
                                onTap: state.isLoading
                                    ? null
                                    : () => _openReceiptType(context),
                              ),
                              SettingListTile(
                                title: AppStrings.receiptDesignMenuTitle,
                                value: data.receiptTemplate.name,
                                leadingIcon: Icons.palette_outlined,
                                onTap: () => _openReceiptDesign(context),
                              ),
                            ],
                          );
                        },
                      ),
                      SizedBox(height: sizes.paddingLarge),
                      const SettingSectionHeader(title: 'Account'),
                      SettingGroup(
                        children: [
                          SettingListTile(
                            title: 'Profile Name',
                            value: DisplayText.valueOrPlaceholder(profile.fullName),
                            leadingIcon: Icons.person_outline_rounded,
                            onTap: state.isLoading
                                ? null
                                : () => _editProfileName(context),
                          ),
                          SettingListTile(
                            title: 'Email',
                            value: DisplayText.valueOrPlaceholder(profile.email),
                            leadingIcon: Icons.email_outlined,
                            onTap: () {
                              AppToast.error(
                                context,
                                message: 'Email cannot be changed from settings.',
                              );
                            },
                          ),
                          SettingListTile(
                            title: 'Phone',
                            value: DisplayText.valueOrPlaceholder(profile.phone),
                            leadingIcon: Icons.phone_outlined,
                            onTap: state.isLoading
                                ? null
                                : () => _editPhone(context),
                          ),
                        ],
                      ),
                      SizedBox(height: sizes.paddingLarge),
                      const SettingSectionHeader(title: 'Business Info'),
                      SettingGroup(
                        children: [
                          SettingListTile(
                            title: 'Business Name',
                            value: DisplayText.valueOrPlaceholder(
                              business?.name,
                              placeholder: 'Not set',
                            ),
                            leadingIcon: Icons.business_outlined,
                            onTap: state.isLoading
                                ? null
                                : () => _editBusiness(context),
                          ),
                          if (business != null) ...[
                            SettingListTile(
                              title: 'Business Email',
                              value: DisplayText.valueOrPlaceholder(business.email),
                              leadingIcon: Icons.alternate_email_outlined,
                              onTap: state.isLoading
                                  ? null
                                  : () => _editBusiness(context),
                            ),
                            SettingListTile(
                              title: 'Business Phone',
                              value: DisplayText.valueOrPlaceholder(business.phone),
                              leadingIcon: Icons.phone_in_talk_outlined,
                              onTap: state.isLoading
                                  ? null
                                  : () => _editBusiness(context),
                            ),
                            SettingListTile(
                              title: 'Business Address',
                              value: DisplayText.valueOrPlaceholder(business.address),
                              leadingIcon: Icons.location_on_outlined,
                              onTap: state.isLoading
                                  ? null
                                  : () => _editBusiness(context),
                            ),
                            SettingListTile(
                              title: 'Currency',
                              value: DisplayText.valueOrPlaceholder(business.currency),
                              leadingIcon: Icons.payments_outlined,
                              onTap: state.isLoading
                                  ? null
                                  : () => _editBusiness(context),
                            ),
                          ],
                        ],
                      ),
                      SizedBox(height: sizes.paddingMedium),
                      BusinessLogoPicker(
                        localImagePath: _pendingLogoPath,
                        networkImageUrl: ImagePickerHelper.cacheBustedUrl(
                          business?.logoUrl,
                          version: _logoVersion,
                        ),
                        isLoading: state.isLoading,
                        onImageSelected: (file) {
                          setState(() => _pendingLogoPath = file.path);
                          context.read<SettingsBloc>().add(
                                SettingsBusinessLogoUpdateSubmitted(file),
                              );
                        },
                      ),
                      SizedBox(height: sizes.paddingXLarge),
                      AppButton(
                        text: 'Log out',
                        type: ButtonType.danger,
                        width: double.infinity,
                        isLoading: state.isLoading,
                        isEnabled: !state.isLoading,
                        onPressed: state.isLoading ? null : () => _onLogout(context),
                      ),
                    ],
                  ),
                ),
                if (state.isLoading)
                  const Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: LinearProgressIndicator(minHeight: 2),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
