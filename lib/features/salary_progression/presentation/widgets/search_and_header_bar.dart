import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/glass_surface.dart';
import '../../../history/presentation/cubit/history_cubit.dart';
import '../../../history/presentation/cubit/history_state.dart';
import '../../../history/presentation/widgets/history_section.dart';
import '../cubit/salary_progression_cubit.dart';
import '../cubit/salary_progression_state.dart';
import 'about_developer_dialog.dart';

class SearchAndHeaderBar extends StatefulWidget {
  final TextEditingController sapController;
  final FocusNode sapFocusNode;

  const SearchAndHeaderBar({
    super.key,
    required this.sapController,
    required this.sapFocusNode,
  });

  @override
  State<SearchAndHeaderBar> createState() => _SearchAndHeaderBarState();
}

class _SearchAndHeaderBarState extends State<SearchAndHeaderBar> {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SalaryProgressionCubit, SalaryProgressionState>(
      builder: (context, state) {
        return GlassSurface(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          borderRadius: BorderRadius.circular(20),
          child: Row(
            children: [
              // 1. Ø­Ù‚Ù„ Ø¥Ø¯Ø®Ø§Ù„ Ø±Ù‚Ù… Ø§Ù„Ø³Ø§Ø¨ (SAP ID)
              SizedBox(
                width: 230,
                height: 44,
                child: TextField(
                  controller: widget.sapController,
                  focusNode: widget.sapFocusNode,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (val) =>
                      context.read<SalaryProgressionCubit>().searchBySap(val),
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    labelText: 'رقم الساب (SAP ID)',
                    labelStyle: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                    floatingLabelBehavior: FloatingLabelBehavior.auto,
                    prefixIcon: const Icon(
                      Icons.badge_outlined,
                      size: 19,
                      color: AppColors.primary,
                    ),
                    suffixIcon: IconButton(
                      icon: const Icon(
                        Icons.search_rounded,
                        color: AppColors.primary,
                        size: 20,
                      ),
                      tooltip: 'بحث برقم الساب',
                      onPressed: () => context
                          .read<SalaryProgressionCubit>()
                          .searchBySap(widget.sapController.text),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    filled: true,
                    fillColor: AppColors.glassSurfaceSoft,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: AppColors.primary,
                        width: 1.8,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 10),

              // 2. Ø²Ø± Ø§Ù„Ø¨Ø­Ø« Ø¨Ø§Ù„Ø§Ø³Ù…
              InkWell(
                onTap: () => _showNameSearchDialog(context),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.25),
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.person_search_rounded,
                        size: 19,
                        color: AppColors.primary,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'بحث بالاسم',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(width: 12),

              // 3. Ø´Ø§Ø±Ø© Ø¹Ø¯Ø¯ Ø§Ù„Ù…ÙˆØ¸ÙÙŠÙ† Ø§Ù„Ù…Ø³Ø¬Ù„ÙŠÙ† ÙÙŠ Ø§Ù„Ù‚Ø§Ø¹Ø¯Ø©
              Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(
                        Icons.people_alt_rounded,
                        size: 15,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'الموظفين: ${state.totalEmployeesCount}',
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // 5. Ø²Ø± Ø³Ø¬Ù„ Ø§Ù„Ø¹Ù…Ù„ÙŠØ§Øª ÙˆØ§Ù„ØªØ¯Ø±Ø¬Ø§Øª Ø§Ù„Ø³Ø§Ø¨Ù‚Ø©
              BlocBuilder<HistoryCubit, HistoryState>(
                builder: (context, historyState) {
                  final count = historyState.items.length;
                  return InkWell(
                    onTap: () => _showHistoryDialog(context),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      height: 44,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.history_rounded,
                            size: 18,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            'سجل العمليات',
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 12.5,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          if (count > 0) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                count.toString(),
                                style: const TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(width: 10),

              // 6. Ø²Ø± Ø¨Ø·Ø§Ù‚Ø© Ø§Ù„Ù…Ø·ÙˆØ± ÙˆØ§Ù„Ù…Ù†Ø¸ÙˆÙ…Ø©
              InkWell(
                onTap: () => showAboutDeveloperDialog(context),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 44,
                  width: 44,
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Tooltip(
                    message: 'Developer & System Showcase',
                    child: Icon(
                      Icons.verified_user_rounded,
                      size: 20,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showHistoryDialog(BuildContext parentContext) {
    showDialog(
      context: parentContext,
      builder: (ctx) {
        return MultiBlocProvider(
          providers: [
            BlocProvider.value(
              value: parentContext.read<SalaryProgressionCubit>(),
            ),
            BlocProvider.value(value: parentContext.read<HistoryCubit>()),
          ],
          child: Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 580, maxHeight: 650),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.history_rounded,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'سجل التدرجات السابقة',
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.close_rounded, size: 20),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Divider(height: 1),
                    const SizedBox(height: 12),
                    Expanded(
                      child: SingleChildScrollView(
                        child: HistorySection(
                          onSelectHistoryItem: (item) async {
                            Navigator.pop(ctx);
                            widget.sapController.text = item.sapId.toString();
                            final cubit = parentContext
                                .read<SalaryProgressionCubit>();
                            await cubit.searchBySap(item.sapId.toString());
                            if (cubit.state.employee != null) {
                              cubit.loadEmployeeProgression(
                                employee: cubit.state.employee!,
                                initialBasic: item.initialBasic,
                                specialEvents: item.specialEvents,
                              );
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showNameSearchDialog(BuildContext parentContext) {
    showDialog(
      context: parentContext,
      builder: (ctx) {
        return BlocProvider.value(
          value: parentContext.read<SalaryProgressionCubit>(),
          child: _NameSearchDialog(sapController: widget.sapController),
        );
      },
    );
  }
}

class _NameSearchDialog extends StatefulWidget {
  final TextEditingController sapController;
  const _NameSearchDialog({required this.sapController});

  @override
  State<_NameSearchDialog> createState() => _NameSearchDialogState();
}

class _NameSearchDialogState extends State<_NameSearchDialog> {
  late final TextEditingController _searchController;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) {
        context.read<SalaryProgressionCubit>().searchEmployeesByName(query);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: AppColors.glassSurfaceStrong,
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.person_search_rounded,
              color: AppColors.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 10),
          const Text(
            'البحث بالاسم عن موظف',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontWeight: FontWeight.bold,
              fontSize: 17,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 400),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            children: [
              TextField(
                controller: _searchController,
                autofocus: true,
                style: const TextStyle(fontFamily: 'Cairo', fontSize: 13.5),
                decoration: InputDecoration(
                  hintText: 'اكتب اسم الموظف للبحث في القاعدة...',
                  hintStyle: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12.5,
                    color: AppColors.textMuted,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.primary,
                  ),
                  suffixIcon: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _searchController,
                    builder: (_, val, _) {
                      return val.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                context
                                    .read<SalaryProgressionCubit>()
                                    .clearSearchResults();
                              },
                            )
                          : const SizedBox.shrink();
                    },
                  ),
                  filled: true,
                  fillColor: AppColors.glassSurfaceSoft,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 1.8,
                    ),
                  ),
                ),
                onChanged: _onSearchChanged,
              ),
              const SizedBox(height: 12),
              Expanded(
                child: BlocBuilder<SalaryProgressionCubit, SalaryProgressionState>(
                  builder: (context, state) {
                    if (state.isSearchingByName) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (_searchController.text.isEmpty) {
                      return const Center(
                        child: Text(
                          'يرجى كتابة اسم للبحث في القاعدة',
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      );
                    }
                    if (state.searchResults.isEmpty) {
                      return const Center(
                        child: Text(
                          'لم يتم العثور على موظف بهذا الاسم',
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      );
                    }

                    return ListView.separated(
                      itemCount: state.searchResults.length,
                      separatorBuilder: (_, _) => const Divider(
                        height: 1,
                        color: AppColors.borderSettlement,
                      ),
                      itemBuilder: (context, index) {
                        final emp = state.searchResults[index];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppColors.primaryLight,
                            child: Text(
                              '${index + 1}',
                              style: const TextStyle(
                                fontFamily: 'Cairo',
                                color: AppColors.primary,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(
                            emp.name,
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontWeight: FontWeight.bold,
                              fontSize: 13.5,
                            ),
                          ),
                          subtitle: Text(
                            'ساب: ${emp.sapId} | الوظيفة: ${emp.jobTitle ?? "-"}',
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          trailing: const Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 14,
                            color: AppColors.primary,
                          ),
                          onTap: () {
                            widget.sapController.text = emp.sapId.toString();
                            context
                                .read<SalaryProgressionCubit>()
                                .selectEmployee(emp);
                            Navigator.pop(context);
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            'إغلاق',
            style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
