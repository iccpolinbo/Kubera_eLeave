// TODO: Define flavor/environment switching logic
enum Flavor { development, staging, production }

class FlavorConfig {
  final Flavor flavor;
  final String name;

  static late FlavorConfig instance;

  FlavorConfig({required this.flavor, required this.name});
}
