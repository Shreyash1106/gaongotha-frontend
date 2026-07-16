class CategoryModel {
  final String id;
  final String name;

  CategoryModel({
    required this.id,
    required this.name,
  });

  factory CategoryModel.fromDynamic(dynamic item) {
    if (item is String) {
      return CategoryModel(id: item, name: item);
    } else if (item is Map<String, dynamic>) {
      final idVal = item['id']?.toString() ??
          item['_id']?.toString() ??
          item['category_id']?.toString() ??
          item['name']?.toString() ??
          '';
      final nameVal = item['name']?.toString() ??
          item['title']?.toString() ??
          item['category_name']?.toString() ??
          item['farm_type']?.toString() ??
          idVal;
      return CategoryModel(id: idVal, name: nameVal);
    }
    return CategoryModel(
      id: item?.toString() ?? '',
      name: item?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
      };
}
