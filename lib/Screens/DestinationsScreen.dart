import 'package:flutter/material.dart';
import 'package:flutter_application_1/Screens/BucketListScreen.dart';
import 'package:flutter_application_1/Screens/BuddiesScreen.dart';
import '../destination_view_model.dart';
import 'ProfileScreen.dart';

class Destination {
  final String name;
  final String capital;
  final String region;
  final int population;
  final String flagUrl;
  bool isFavorite = false;

  Destination({
    required this.name,
    required this.capital,
    required this.region,
    required this.population,
    required this.flagUrl,
  });

  factory Destination.fromJson(Map<String, dynamic> json) {
    String? capital = json['capital'];
    if (capital == null || capital.isEmpty) {
      capital = 'N/A';
    }
    final String code = json['alpha2Code'];

    return Destination(
      name: json['name'],
      capital: capital,
      region: json['region'],
      population: json['population'],
      flagUrl: 'https://flagcdn.com/w80/${code.toLowerCase()}.png',
    );
  }

  Map<String, Object?> toMap() => {
    'name': name,
    'capital': capital,
    'region': region,
    'population': population,
    'flagUrl': flagUrl,
  };

  factory Destination.fromMap(Map<String, Object?> map) => Destination(
    name: map['name'] as String,
    capital: map['capital'] as String,
    region: map['region'] as String,
    population: map['population'] as int,
    flagUrl: map['flagUrl'] as String,
  );
}

class Destinationsscreen extends StatefulWidget {
  const Destinationsscreen({super.key});
  @override
  State<StatefulWidget> createState() => _DestinationState();
}

class _DestinationState extends State<Destinationsscreen> {
  final viewModel = DestinationsViewModel();

  @override
  void initState() {
    super.initState();
    viewModel.load();
  }

  @override
  void dispose() {
    viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Explore Restaurants"),
        actions: [
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => Bucketlistscreen(
                  savedDestinations: viewModel.destinations
                      .where((d) => viewModel.favoriteNames.contains(d.name))
                      .toList(),
                ),
              ),
            ),
            icon: Icon(Icons.bookmark),
          ),
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
            },
            icon: Icon(Icons.person),
          ),
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => BuddiesScreen()),
              );
            },
            icon: Icon(Icons.groups),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, child) {
          if (viewModel.destinations.isNotEmpty) {
            return ListView.builder(
              itemCount: viewModel.destinations.length,
              itemBuilder: (context, index) {
                final d = viewModel.destinations[index];
                return Card(
                  child: ListTile(
                    leading: FlagImage(url: d.flagUrl),
                    title: Text(d.name),
                    subtitle: Text(
                      '${d.capital}, ${d.region}, ${d.population}',
                    ),
                    trailing: IconButton(
                      icon: viewModel.favoriteNames.contains(d.name)
                          ? Icon(Icons.favorite, color: Colors.blueAccent)
                          : Icon(Icons.favorite_border),
                      iconSize: 20,
                      onPressed: () => viewModel.toggleFavorite(d.name),
                    ),
                  ),
                );
              },
            );
          } else if (viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          } else {
            return Center(child: Text(viewModel.error ?? 'No Destinations'));
          }
        },
      ),
    );
  }
}

class FlagImage extends StatelessWidget {
  final String url;
  final double width;
  FlagImage({super.key, required this.url, this.width = 40});

  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      width: width,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) {
          return child;
        }
        return SizedBox(
          width: width,
          height: width,
          child: const CircularProgressIndicator(strokeWidth: 2),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return const Icon(Icons.flag_outlined);
      },
    );
  }
}
