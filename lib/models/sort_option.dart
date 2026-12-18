enum SortOption {
  popular('По популярности'),
  priceLow('Сначала дешевле'),
  priceHigh('Сначала дороже'),
  rating('По рейтингу');

  const SortOption(this.label);

  final String label;
}
