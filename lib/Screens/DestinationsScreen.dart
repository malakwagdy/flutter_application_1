import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_application_1/Screens/BucketListScreen.dart';
import 'package:flutter_application_1/Screens/BuddiesScreen.dart';
import 'package:flutter_application_1/Screens/CafesScreen.dart';
import 'package:flutter_application_1/calibration_store.dart';
import 'package:flutter_application_1/state/favorites_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sensors_plus/sensors_plus.dart';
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
  StreamSubscription<AccelerometerEvent>? _shakeSub;
  List<double> _offsets = [0, 0, 0];
  static const double _shakeThreshold = 8.0;
  bool _dialogOpen = false;
  DateTime _lastShake = DateTime.now();

  @override
  void initState() {
    super.initState();
    viewModel.load();
    _loadOffsets();
    _shakeSub = accelerometerEventStream().listen(
      _onAccelerometer,
      onError: (e) => debugPrint('No accelerometer: $e'),
    );
  }

  @override
  void dispose() {
    viewModel.dispose();
    _shakeSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Explore Restaurants"),
        actions: [
          IconButton(
            onPressed: () {
              final saved = context.read<FavoritesCubit>().state;
              final list = viewModel.destinations
                  .where((d) => saved.contains(d.name))
                  .toList();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      Bucketlistscreen(savedDestinations: list),
                ),
              );
            },
            icon: Icon(Icons.bookmark),
          ),
          IconButton(
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
              _loadOffsets();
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
          IconButton(
            icon: const Icon(Icons.local_cafe),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CafesScreen()),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<FavoritesCubit, Set<String>>(
        builder: (context, favoriteNames) {
          if (viewModel.destinations.isNotEmpty) {
            return ListView.builder(
              itemCount: viewModel.destinations.length,
              itemBuilder: (context, index) {
                final d = viewModel.destinations[index];
                final isFav = favoriteNames.contains(d.name);
                return Card(
                  child: ListTile(
                    leading: FlagImage(url: d.flagUrl),
                    title: Text(d.name),
                    subtitle: Text(
                      '${d.capital}, ${d.region}, ${d.population}',
                    ),
                    trailing: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      transitionBuilder: (child, animation) =>
                          ScaleTransition(scale: animation, child: child),
                      child: IconButton(
                        icon: isFav
                            ? Icon(Icons.favorite, color: Colors.blueAccent)
                            : Icon(Icons.favorite_border),
                        iconSize: 20,
                        onPressed: () =>
                            context.read<FavoritesCubit>().toggle(d.name),
                        key: ValueKey(isFav),
                      ),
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

  Future<void> _loadOffsets() async {
    _offsets = await CalibrationStore.load();
  }

  void _onAccelerometer(AccelerometerEvent e) {
    final x = e.x - _offsets[0];
    final y = e.y - _offsets[1];
    final z = e.z - _offsets[2];
    final force = sqrt(x * x + y * y + z * z);
    if (!((force - 9.81).abs() > _shakeThreshold)) return;
    final now = DateTime.now();
    if (now.difference(_lastShake) < const Duration(seconds: 1)) return;
    _lastShake = now;
    if (!mounted || _dialogOpen) return;
    if (ModalRoute.of(context)?.isCurrent != true) return;
    _showSurprise();
  }

  Future<void> _showSurprise() async {
    final favorites = context.read<FavoritesCubit>();
    final d =
        viewModel.destinations[Random().nextInt(viewModel.destinations.length)];
    _dialogOpen = true;
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Surprise!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FlagImage(url: d.flagUrl),
            Text(d.name),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Shake again'),
          ),
          ElevatedButton(
            onPressed: () {
              if (!favorites.state.contains(d.name)) {
                favorites.toggle(d.name);
              }
              Navigator.pop(context);
            },
            child: const Text('Save to Bucket List'),
          ),
        ],
      ),
    );
    _dialogOpen = false;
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
