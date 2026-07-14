class HomeModel {
  final String title;
  final String description;

  HomeModel({
    required this.title,
    required this.description,
  });

  factory HomeModel.initial() {
    return HomeModel(
      title: 'Welcome to Your Clean MVVM Project',
      description: 'You can start developing your features in lib/features/.',
    );
  }
}
