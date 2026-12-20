class PortfolioCollection {
  final String title;
  final String description;
  final String id;
  final List<String> ids;
  final bool published;

  const PortfolioCollection({required this.title, this.description = "", this.id="", this.ids=const [], this.published=false});
}
