import 'package:flutter/foundation.dart';
import '../models/country.dart';

/// MVVM ViewModel for ExploreScreen search & continent/favorites filtering.
class ExploreViewModel extends ChangeNotifier {
  static const List<String> filters = [
    'All',
    'Asia',
    'Europe',
    'Africa',
    'Americas',
    'Oceania',
    'Favorites',
  ];

  String _searchQuery = '';
  int _selectedFilterIndex = 0;

  String get searchQuery => _searchQuery;
  int get selectedFilterIndex => _selectedFilterIndex;

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void setFilterIndex(int index) {
    if (_selectedFilterIndex == index) return;
    _selectedFilterIndex = index;
    notifyListeners();
  }

  List<Country> filterCountries(List<Country> countries) {
    final q = _searchQuery.trim().toLowerCase();
    return countries.where((c) {
      final matchesSearch = q.isEmpty ||
          c.name.toLowerCase().contains(q) ||
          c.motto.toLowerCase().contains(q) ||
          c.cities.any((city) => city.name.toLowerCase().contains(q)) ||
          c.foods.any((food) => food.name.toLowerCase().contains(q));

      if (!matchesSearch) return false;
      if (_selectedFilterIndex == 0) return true;
      if (_selectedFilterIndex == filters.length - 1) return c.isBookmarked;
      final selectedContinent = filters[_selectedFilterIndex].toLowerCase();
      return c.continent.toLowerCase() == selectedContinent;
    }).toList();
  }
}
