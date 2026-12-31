class Category {
  final String id;
  final String name;
  final String subtitle;

  const Category({
    required this.id,
    required this.name,
    required this.subtitle,
  });

  factory Category.fromJson(Map<String, dynamic> json) => Category(
    id: json['id'] as String,
    name: (json['name'] as String?) ?? 'Untitled',
    subtitle: (json['subtitle'] as String?) ?? '',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'subtitle': subtitle,
  };
}
