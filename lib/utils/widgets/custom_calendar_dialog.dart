import 'package:mw_clothing_app/utils/constants/app_colors.dart';
import 'package:mw_clothing_app/utils/constants/local_storage_key_strings.dart';
import 'package:mw_clothing_app/utils/extension/sized_box_extension.dart';
import 'package:mw_clothing_app/utils/widgets/buttons/primary_elevated_button.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

class CustomCalendarDialog extends StatefulWidget {
  final DateTime? initialDate;

  const CustomCalendarDialog({super.key, this.initialDate});

  @override
  State<CustomCalendarDialog> createState() => _CustomCalendarDialogState();
}

class _CustomCalendarDialogState extends State<CustomCalendarDialog> {
  late DateTime _focusedDate;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate;
    _focusedDate = widget.initialDate ?? DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(),
            20.height,
            _buildCalendarGrid(),
            20.height,
            _buildActions(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final now = DateTime.now();
    final isNextMonthDisabled =
        _focusedDate.year > now.year ||
        (_focusedDate.year == now.year && _focusedDate.month >= now.month);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          DateFormat('MMMM yyyy').format(_focusedDate),
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.textColor,
          ),
        ),
        Row(
          children: [
            IconButton(
              icon: const Icon(
                Icons.chevron_left,
                color: AppColors.textGreyColor,
              ),
              onPressed: () {
                setState(() {
                  _focusedDate = DateTime(
                    _focusedDate.year,
                    _focusedDate.month - 1,
                  );
                });
              },
            ),
            IconButton(
              icon: Icon(
                Icons.chevron_right,
                color: isNextMonthDisabled
                    ? AppColors.textGreyColor.withValues(alpha: 0.3)
                    : AppColors.textGreyColor,
              ),
              onPressed: isNextMonthDisabled
                  ? null
                  : () {
                      setState(() {
                        _focusedDate = DateTime(
                          _focusedDate.year,
                          _focusedDate.month + 1,
                        );
                      });
                    },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCalendarGrid() {
    final daysInMonth = DateUtils.getDaysInMonth(
      _focusedDate.year,
      _focusedDate.month,
    );
    final firstDayOffset =
        DateTime(_focusedDate.year, _focusedDate.month, 1).weekday % 7;

    final List<String> weekdays = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: weekdays
              .map(
                (day) => Expanded(
                  child: Center(
                    child: Text(
                      day,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textGreyColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        10.height,
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
          ),
          itemCount: daysInMonth + firstDayOffset,
          itemBuilder: (context, index) {
            if (index < firstDayOffset) {
              return const SizedBox();
            }

            final day = index - firstDayOffset + 1;
            final date = DateTime(_focusedDate.year, _focusedDate.month, day);
            final isFuture = date.isAfter(today);
            final isSelected =
                _selectedDate != null &&
                _selectedDate!.year == date.year &&
                _selectedDate!.month == date.month &&
                _selectedDate!.day == date.day;
            final isToday =
                today.year == date.year &&
                today.month == date.month &&
                today.day == date.day;

            return InkWell(
              onTap: isFuture
                  ? null
                  : () {
                      setState(() {
                        _selectedDate = date;
                      });
                    },
              child: Container(
                margin: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.bottomNavColor
                      : Colors.transparent,
                  shape: BoxShape.circle,
                  border: isToday && !isSelected
                      ? Border.all(color: AppColors.bottomNavColor)
                      : null,
                ),
                child: Center(
                  child: Text(
                    day.toString(),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: isFuture
                          ? AppColors.textGreyColor.withValues(alpha: 0.4)
                          : isSelected
                          ? AppColors.white
                          : AppColors.textColor,
                      fontWeight: isSelected || isToday
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildActions() {
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: () {
              LocalStorageKeyStrings.appNavKey.currentContext?.pop(DateTime(0));
            },
            child: Container(
              height: 45,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.bottomNavColor),
              ),
              child: Center(
                child: Text(
                  'Clear',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.bottomNavColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
        16.width,
        Expanded(
          child: PrimaryElevatedButton(
            height: 45,
            label: "Apply",
            fontSize: 14,
            borderRadius: 8,
            buttonColor: AppColors.tealBlue,
            onPressed: () {
              LocalStorageKeyStrings.appNavKey.currentContext?.pop(
                _selectedDate,
              );
            },
          ),
        ),
      ],
    );
  }
}
