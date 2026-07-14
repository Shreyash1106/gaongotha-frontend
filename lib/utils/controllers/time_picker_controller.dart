import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TimePickerController extends GetxController {
  final TimeOfDay? initialTime;

  TimePickerController({this.initialTime});

  int selectedHour = 8;
  int selectedMinute = 0;
  int selectedPeriod = 0;
  String displayTime = 'HH:MM';
  bool isTimeSelected = false;
  Function? onTimeSelected;
  Timer? _closeTimer;

  FixedExtentScrollController? hourController;
  FixedExtentScrollController? minuteController;
  FixedExtentScrollController? periodController;

  @override
  void onInit() {
    super.onInit();
    if (initialTime != null) {
      selectedHour = initialTime!.hourOfPeriod == 0 ? 12 : initialTime!.hourOfPeriod;
      selectedMinute = initialTime!.minute;
      selectedPeriod = initialTime!.period == DayPeriod.am ? 0 : 1;
      isTimeSelected = true;
      _updateDisplayTime();
    }

    hourController = FixedExtentScrollController(initialItem: selectedHour - 1);
    minuteController = FixedExtentScrollController(initialItem: selectedMinute);
    periodController = FixedExtentScrollController(initialItem: selectedPeriod);
  }

  @override
  void onClose() {
    hourController?.dispose();
    minuteController?.dispose();
    periodController?.dispose();
    _closeTimer?.cancel();
    super.onClose();
  }

  void _updateDisplayTime() {
    final hourStr = selectedHour.toString().padLeft(2, '0');
    final minuteStr = selectedMinute.toString().padLeft(2, '0');
    final periodStr = selectedPeriod == 0 ? 'AM' : 'PM';
    displayTime = '$hourStr:$minuteStr $periodStr';
    isTimeSelected = true;
  }

  void updateTime() {
    _updateDisplayTime();
    update();

    _closeTimer?.cancel();
    _closeTimer = Timer(const Duration(seconds: 1), () {
      if (onTimeSelected != null) onTimeSelected!();
    });
  }

  void updateSelectedHour(int hour) {
    selectedHour = hour;
    updateTime();
  }

  void updateSelectedMinute(int minute) {
    selectedMinute = minute;
    updateTime();
  }

  void updateSelectedPeriod(int period) {
    selectedPeriod = period;
    updateTime();
  }

  void confirmTime() {
    updateTime();
  }
}