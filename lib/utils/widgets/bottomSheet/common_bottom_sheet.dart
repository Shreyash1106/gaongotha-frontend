import 'package:flutter/material.dart';

import '../../constants/local_storage_key_strings.dart';

class CommonBottomSheet {
  static void show({
    required Widget body,
    bool isDismissible = true,
    bool enableDrag = true,
    BoxConstraints? constraints,
    VoidCallback? onClose,
    bool isBodyScroll = true,
  }) {
    showModalBottomSheet(
      context: LocalStorageKeyStrings.appNavKey.currentContext!,
      isDismissible: isDismissible,
      isScrollControlled: true,
      enableDrag: enableDrag,
      backgroundColor: Colors.transparent,
      constraints: constraints,
      builder: (BuildContext context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: isBodyScroll
              ? SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [body],
                  ),
                )
              : body,
        );
      },
    ).then((_) {
      if (onClose != null) {
        onClose();
      }
    });
  }

  static hideBottomSheet() {
    Navigator.pop(LocalStorageKeyStrings.appNavKey.currentContext!);
  }
}
