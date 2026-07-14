class WidgetDescription {
  final String usage;

  final String? figmaUrl;

  final String uniqueKey;

  const WidgetDescription({
    required this.usage,
    required this.uniqueKey,
    this.figmaUrl,
  });
}
