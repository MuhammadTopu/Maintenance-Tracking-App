import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maintenance_genie/app/routes/route_names.dart';
import 'package:maintenance_genie/core/constants/app_colors.dart';
import 'package:maintenance_genie/core/services/role/role_service.dart';
import 'package:maintenance_genie/core/services/role/user_role.dart';
import 'package:maintenance_genie/data/models/item.dart';
import 'package:maintenance_genie/domain/entities/existing_item_flow_args.dart';
import 'package:maintenance_genie/presentation/view_models/item_task_list_by_item_id_provider.dart';
import 'package:maintenance_genie/shared/common_widgets.dart';
import 'package:provider/provider.dart';

class GenerateTasksSection extends StatefulWidget {
  const GenerateTasksSection({super.key, required this.item});

  final Item item;

  @override
  State<GenerateTasksSection> createState() => _GenerateTasksSectionState();
}

class _GenerateTasksSectionState extends State<GenerateTasksSection> {
  bool _opening = false;

  Future<void> _start() async {
    if (_opening) return;
    _opening = true;
    try {
      await Navigator.of(context).pushNamed(
        RouteName.itemAddQuestion,
        arguments: ExistingItemFlowArgs(
          itemId: widget.item.id,
          category: widget.item.category,
        ),
      );
    } finally {
      _opening = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;

    final canGenerate = context.select<RoleService, bool>(
      (role) => role.can(AppFeature.taskGeneration),
    );
    final hasNoTasks = context.select<ItemTaskListByItemIdProvider, bool>(
      (tasks) =>
          tasks.itemId == item.id &&
          !tasks.isLoading &&
          !tasks.hasError &&
          !tasks.hasTasks,
    );

    // Shown only when all three hold: the user is premium, the item was not
    // premium-generated yet, and it has no tasks.
    if (!canGenerate ||
        item.premiumGenerated ||
        !hasNoTasks ||
        item is UnknownItem ||
        item.id.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: EdgeInsets.only(top: 12.h),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: Colors.grey.shade400),
          color: AppColors.cardColor,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'No tasks yet',
                  style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
                ),
                Spacer(),
                SizedBox(
                  height: 20.w,
                  width: 20.w,
                  child: CircleAvatar(
                    backgroundColor: AppColors.primaryColor,
                    child: Image.asset(
                      'assets/icons/crown.png',
                      height: 12.w,
                      width: 12.w,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 4.h),
            Text(
              'Answer a few quick questions and we\'ll build a maintenance schedule for this asset.',
              style: TextStyle(
                fontSize: 13.sp,
                color: Colors.grey.shade700,
                height: 1.35,
              ),
            ),
            SizedBox(height: 14.h),
            SizedBox(
              width: double.infinity,
              child: PrimaryButton(text: 'Generate Tasks', onPressed: _start),
            ),
          ],
        ),
      ),
    );
  }
}
