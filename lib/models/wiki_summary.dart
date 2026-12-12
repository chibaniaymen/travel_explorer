/// Short description of a country from the Wikipedia REST API.
class WikiSummary {
  const WikiSummary({
    required this.title,
    required this.extract,
    this.description,
    this.type,
  });

  final String title;
  final String extract; // a few sentences
  final String? description; // e.g. "Country in North Africa"
  final String? type; // "standard", "disambiguation"...

  factory WikiSummary.fromJson(Map<String, dynamic> json) => WikiSummary(
        title: json['title'] as String? ?? '',
        extract: json['extract'] as String? ?? '',
        description: json['description'] as String?,
        type: json['type'] as String?,
      );

  /// A "disambiguation" page ("Georgia may refer to...") is not a country.
  bool get isUsable => extract.isNotEmpty && type != 'disambiguation';
}
