class RestaurantTypeModel {
  final String value;
  final String label;

  RestaurantTypeModel({
    required this.value,
    required this.label,
  });

  factory RestaurantTypeModel.fromJson(Map<String, dynamic> json) {
    return RestaurantTypeModel(
      value: json['value'] ?? '',
      label: json['label'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'value': value,
      'label': label,
    };
  }
}
