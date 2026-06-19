import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paytrack/core/constants/app_color.dart';
import 'package:paytrack/core/constants/app_strings.dart';
import 'package:paytrack/core/constants/app_text.dart';
import 'package:paytrack/core/responsive/app_responsive.dart';
import 'package:paytrack/features/receipt_screen/domain/receipt_list_bloc/receipt_list_bloc.dart';
import 'package:paytrack/features/receipt_screen/domain/receipt_list_bloc/receipt_list_state.dart';
import 'package:paytrack/features/receipt_screen/presentation/page/receipt_preview_screen.dart';
import 'package:paytrack/features/receipt_screen/presentation/widgets/receipt_tile/receipt_tile.dart';
import 'package:paytrack/features/receipt_screen/presentation/widgets/search_bar/receipt_search_bar.dart';
import 'package:paytrack/shared/app_widgets/app_top_bar.dart';

class ReceiptScreen extends StatefulWidget {
  const ReceiptScreen({super.key, this.onReceiptSaved});

  final VoidCallback? onReceiptSaved;

  @override
  State<ReceiptScreen> createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends State<ReceiptScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return AppPage(
      appBar: AppTopBar(
        title: AppStrings.receiptsTitle,
        useHeadingStyle: true,
      ),
      body: BlocBuilder<ReceiptListBloc, ReceiptListState>(
        builder: (context, state) {
          final receipts = state.receipts
              .where((receipt) => receipt.matchesQuery(_query))
              .toList();

          if (state.status == ReceiptListStatus.loading &&
              state.receipts.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          return Padding(
            padding: EdgeInsets.fromLTRB(
              sizes.paddingMedium,
              sizes.paddingMedium,
              sizes.paddingMedium,
              sizes.paddingSmall,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ReceiptSearchBar(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                ),
                SizedBox(height: sizes.paddingMedium),
                Expanded(
                  child: receipts.isEmpty
                      ? Center(
                          child: AppText(
                            state.status == ReceiptListStatus.failure
                                ? state.failureMessage ?? 'No receipts found'
                                : 'No receipts found',
                            color: AppColors.darkGray,
                            textAlign: TextAlign.center,
                          ),
                        )
                      : Container(
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(
                              sizes.cardBorderRadius,
                            ),
                            border: Border.all(color: AppColors.mediumGray),
                            boxShadow: const [
                              BoxShadow(
                                color: AppColors.shadow,
                                blurRadius: 8,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: ListView.separated(
                            itemCount: receipts.length,
                            separatorBuilder: (_, __) => const Divider(
                              height: 1,
                              thickness: 1,
                              color: AppColors.mediumGray,
                              indent: 16,
                              endIndent: 16,
                            ),
                            itemBuilder: (context, index) {
                              final receipt = receipts[index];
                              return ReceiptTile(
                                receipt: receipt,
                                onTap: () async {
                                  final saved =
                                      await Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => ReceiptPreviewScreen(
                                        receipt: receipt,
                                        onReceiptSaved: widget.onReceiptSaved,
                                      ),
                                    ),
                                  );
                                  if (saved == true) {
                                    widget.onReceiptSaved?.call();
                                  }
                                },
                              );
                            },
                          ),
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
