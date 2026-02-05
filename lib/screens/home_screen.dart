import 'package:flutter/material.dart';
import '../models/data_model.dart';
import '../repositories/data_repository.dart';
import '../widgets/carousel_section.dart';
import '../widgets/category_section.dart';
import '../widgets/horizontal_list_section.dart';

class HomeScreen extends StatefulWidget {
  final List<Section>? data;
  const HomeScreen({super.key, this.data});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DataRepository _repository = DataRepository();
  late Future<ApiResponse> _dataFuture;

  @override
  void initState() {
    super.initState();
    if (widget.data == null) {
      _dataFuture = _repository.loadData();
    } else {
      _dataFuture = Future.value(ApiResponse(
        code: 200,
        message: 'SUCCESS',
        data: widget.data!,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    // Remove inner Scaffold since now in MainScreen
    return FutureBuilder<ApiResponse>(
      future: _dataFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        } else if (!snapshot.hasData) {
          return const Center(child: Text('No data found'));
        }

        final data = snapshot.data!.data;
        return ListView.builder(
          itemCount: data.length,
          itemBuilder: (context, index) {
            final section = data[index];
            if (section.lyt == 'CAROUSEL') {
              return CarouselSection(section: section);
            } else if (section.lyt == 'HP_CARDS' ||
                section.lyt == 'TOP_10' ||
                section.lyt == 'CONTINUE_WATCHING') {
              return HorizontalListSection(section: section);
            } else if (section.lyt == 'TOPIC_CARDS') {
              return CategorySection(section: section);
            }
            return ListTile(
              title: Text(section.lyt),
              subtitle: Text(section.txt ?? ''),
            );
          },
        );
      },
    );
  }
}
