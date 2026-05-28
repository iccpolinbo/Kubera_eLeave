import 'package:flutter/material.dart';
import 'config/flavor_config.dart';
import 'main.dart';

void main() {
  FlavorConfig.instance = FlavorConfig(
    flavor: Flavor.staging,
    name: 'Staging',
  );
  runApp(const MyApp());
}
