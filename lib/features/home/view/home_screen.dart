import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/home_controller.dart';
import '../widget/home_widget.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gaon Gotha Dashboard'),
        centerTitle: true,
      ),
      body: GetBuilder<HomeController>(
        init: HomeController(),
        builder: (controller) {
          if (controller.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = controller.homeData;
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: HomeInfoCard(
                title: data?.title ?? 'Welcome to Gaon Gotha',
                description: data?.description ?? 'Select an option to get started.',
              ),
            ),
          );
        },
      ),

    );
  }
}
