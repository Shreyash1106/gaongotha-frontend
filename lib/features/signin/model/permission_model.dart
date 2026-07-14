class Permission {
  String? slug;
  String? label;

  Permission({this.slug, this.label});

  Permission.fromJson(Map<String, dynamic> json) {
    slug = json['slug'];
    label = json['label'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['slug'] = slug;
    data['label'] = label;
    return data;
  }
}
