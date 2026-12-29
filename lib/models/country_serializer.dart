import 'package:flutter/material.dart';
import 'country.dart';
import 'postcard.dart';

/// Safe icon lookup table so release builds keep --tree-shake-icons working
/// and Firestore stores clean string keys instead of raw IconData objects.
class CultureIcons {
  static const Map<String, IconData> _byKey = {
    'info': Icons.info_outline_rounded,
    'thumb_up': Icons.thumb_up_alt_rounded,
    'clean_hands': Icons.clean_hands_rounded,
    'temple': Icons.temple_buddhist_rounded,
    'restaurant': Icons.restaurant_rounded,
    'local_cafe': Icons.local_cafe_rounded,
    'handshake': Icons.handshake_rounded,
    'auto_awesome': Icons.auto_awesome_rounded,
    'celebration': Icons.celebration_rounded,
    'favorite': Icons.favorite_rounded,
    'music_note': Icons.music_note_rounded,
    'mosque': Icons.mosque_rounded,
    'public': Icons.public_rounded,
    'hiking': Icons.hiking_rounded,
    'water': Icons.water_drop_rounded,
    'star': Icons.star_rounded,
    'groups': Icons.groups_rounded,
    'directions_walk': Icons.directions_walk_rounded,
    'spa': Icons.spa_rounded,
    'local_dining': Icons.local_dining_rounded,
    'nightlife': Icons.nightlife_rounded,
    'park': Icons.park_rounded,
    'waves': Icons.waves_rounded,
    'castle': Icons.castle_rounded,
    'menu_book': Icons.menu_book_rounded,
    'photo_camera': Icons.photo_camera_rounded,
    'volunteer_activism': Icons.volunteer_activism_rounded,
    'wb_sunny': Icons.wb_sunny_rounded,
    'emoji_people': Icons.emoji_people_rounded,
    'schedule': Icons.schedule_rounded,
    'do_not_disturb': Icons.do_not_disturb_on_rounded,
    'shoes': Icons.do_not_step_rounded,
  };

  static String toKey(IconData icon) {
    for (final entry in _byKey.entries) {
      if (entry.value.codePoint == icon.codePoint) {
        return entry.key;
      }
    }
    return 'info';
  }

  static IconData fromKey(dynamic key) {
    if (key is String && _byKey.containsKey(key)) {
      return _byKey[key]!;
    }
    return Icons.info_outline_rounded;
  }
}

/// Converts [Country] and all nested models to/from Firestore-compatible Maps.
class CountrySerializer {
  static Map<String, dynamic> toMap(Country country) {
    return {
      'id': country.id,
      'name': country.name,
      'nativeName': country.nativeName,
      'flagEmoji': country.flagEmoji,
      'continent': country.continent,
      'capital': country.capital,
      'currency': country.currency,
      'motto': country.motto,
      'shortDescription': country.shortDescription,
      'fullDescription': country.fullDescription,
      'bannerImageUrl': country.bannerImageUrl,
      'primaryColor': country.primaryColor.toARGB32(),
      'accentColor': country.accentColor.toARGB32(),
      'budgetInfo': {
        'currencyCode': country.budgetInfo.currencyCode,
        'currencySymbol': country.budgetInfo.currencySymbol,
        'exchangeRateToUsd': country.budgetInfo.exchangeRateToUsd,
        'exchangeRateToPkr': country.budgetInfo.exchangeRateToPkr,
        'dailyBackpackerUsd': country.budgetInfo.dailyBackpackerUsd,
        'dailyComfortUsd': country.budgetInfo.dailyComfortUsd,
        'dailyLuxuryUsd': country.budgetInfo.dailyLuxuryUsd,
        'tippingGuideline': country.budgetInfo.tippingGuideline,
        'cashOrCardAdvice': country.budgetInfo.cashOrCardAdvice,
        'bargainingTip': country.budgetInfo.bargainingTip,
      },
      'emergencyInfo': {
        'police': country.emergencyInfo.police,
        'ambulance': country.emergencyInfo.ambulance,
        'touristHotline': country.emergencyInfo.touristHotline,
        'tapWaterSafety': country.emergencyInfo.tapWaterSafety,
        'plugType': country.emergencyInfo.plugType,
        'simCardAdvice': country.emergencyInfo.simCardAdvice,
      },
      'cities': country.cities.map(_cityToMap).toList(),
      'foods': country.foods.map(_foodToMap).toList(),
      'tracks': country.tracks.map(_trackToMap).toList(),
      'clothes': country.clothes.map(_clothingToMap).toList(),
      'phrases': country.phrases.map(_phraseToMap).toList(),
      'traditions': country.traditions.map(_traditionToMap).toList(),
      'etiquette': country.etiquette.map(_etiquetteToMap).toList(),
      'festivals': country.festivals.map(_festivalToMap).toList(),
      'quiz': country.quiz.map(_quizToMap).toList(),
    };
  }

  static Country fromMap(
    Map<String, dynamic> map, {
    bool isBookmarked = false,
    bool isStampCollected = false,
    Set<String> favoriteFoodNames = const {},
  }) {
    final budgetMap = (map['budgetInfo'] as Map<String, dynamic>?) ?? {};
    final emergencyMap = (map['emergencyInfo'] as Map<String, dynamic>?) ?? {};

    return Country(
      id: (map['id'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      nativeName: (map['nativeName'] ?? '').toString(),
      flagEmoji: (map['flagEmoji'] ?? '🌍').toString(),
      continent: (map['continent'] ?? 'World').toString(),
      capital: (map['capital'] ?? '').toString(),
      currency: (map['currency'] ?? 'USD').toString(),
      motto: (map['motto'] ?? '').toString(),
      shortDescription: (map['shortDescription'] ?? '').toString(),
      fullDescription: (map['fullDescription'] ?? '').toString(),
      bannerImageUrl: (map['bannerImageUrl'] ?? '').toString(),
      primaryColor: _parseColor(map['primaryColor'], const Color(0xFFE76F51)),
      accentColor: _parseColor(map['accentColor'], const Color(0xFFF4A261)),
      budgetInfo: budgetMap.isEmpty
          ? Country.defaultBudgetInfo
          : TravelBudgetInfo(
              currencyCode: (budgetMap['currencyCode'] ?? 'USD').toString(),
              currencySymbol: (budgetMap['currencySymbol'] ?? '\$').toString(),
              exchangeRateToUsd: _parseDouble(budgetMap['exchangeRateToUsd'], 1.0),
              exchangeRateToPkr: _parseDouble(budgetMap['exchangeRateToPkr'], 278.0),
              dailyBackpackerUsd: _parseDouble(budgetMap['dailyBackpackerUsd'], 45.0),
              dailyComfortUsd: _parseDouble(budgetMap['dailyComfortUsd'], 120.0),
              dailyLuxuryUsd: _parseDouble(budgetMap['dailyLuxuryUsd'], 350.0),
              tippingGuideline: (budgetMap['tippingGuideline'] ?? '').toString(),
              cashOrCardAdvice: (budgetMap['cashOrCardAdvice'] ?? '').toString(),
              bargainingTip: (budgetMap['bargainingTip'] ?? '').toString(),
            ),
      emergencyInfo: emergencyMap.isEmpty
          ? Country.defaultEmergencyInfo
          : TravelEmergencyInfo(
              police: (emergencyMap['police'] ?? '112').toString(),
              ambulance: (emergencyMap['ambulance'] ?? '112').toString(),
              touristHotline: (emergencyMap['touristHotline'] ?? '112').toString(),
              tapWaterSafety: (emergencyMap['tapWaterSafety'] ?? '').toString(),
              plugType: (emergencyMap['plugType'] ?? '').toString(),
              simCardAdvice: (emergencyMap['simCardAdvice'] ?? '').toString(),
            ),
      cities: _listOfMaps(map['cities']).map(_cityFromMap).toList(),
      foods: _listOfMaps(map['foods'])
          .map((m) => _foodFromMap(m, favoriteFoodNames))
          .toList(),
      tracks: _listOfMaps(map['tracks']).map(_trackFromMap).toList(),
      clothes: _listOfMaps(map['clothes']).map(_clothingFromMap).toList(),
      phrases: _listOfMaps(map['phrases']).map(_phraseFromMap).toList(),
      traditions: _listOfMaps(map['traditions']).map(_traditionFromMap).toList(),
      etiquette: _listOfMaps(map['etiquette']).map(_etiquetteFromMap).toList(),
      festivals: _listOfMaps(map['festivals']).map(_festivalFromMap).toList(),
      quiz: _listOfMaps(map['quiz']).map(_quizFromMap).toList(),
      isBookmarked: isBookmarked,
      isStampCollected: isStampCollected,
    );
  }

  static Map<String, dynamic> _cityToMap(City c) => {
        'name': c.name,
        'landmark': c.landmark,
        'imageUrl': c.imageUrl,
        'description': c.description,
        'bestTimeToVisit': c.bestTimeToVisit,
        'famousFor': c.famousFor,
        'rating': c.rating,
        'isPopular': c.isPopular,
        'keySights': c.keySights,
        'popularPlaces': c.popularPlaces
            .map((p) => {
                  'name': p.name,
                  'category': p.category,
                  'imageUrl': p.imageUrl,
                  'description': p.description,
                  'whyVisit': p.whyVisit,
                  'bestTimeToVisit': p.bestTimeToVisit,
                  'entryTip': p.entryTip,
                  'rating': p.rating,
                })
            .toList(),
        'localSecret': c.localSecret,
        'gettingAround': c.gettingAround,
        'neighborhoodVibe': c.neighborhoodVibe,
        'topDishes': c.topDishes,
        'travelTip': c.travelTip,
      };

  static City _cityFromMap(Map<String, dynamic> m) => City(
        name: (m['name'] ?? '').toString(),
        landmark: (m['landmark'] ?? '').toString(),
        imageUrl: (m['imageUrl'] ?? '').toString(),
        description: (m['description'] ?? '').toString(),
        bestTimeToVisit: (m['bestTimeToVisit'] ?? '').toString(),
        famousFor: (m['famousFor'] ?? '').toString(),
        rating: _parseDouble(m['rating'], 4.9),
        isPopular: m['isPopular'] == true,
        keySights: _listOfStrings(m['keySights']),
        popularPlaces: _listOfMaps(m['popularPlaces'])
            .map((p) => FamousPlace(
                  name: (p['name'] ?? '').toString(),
                  category: (p['category'] ?? '').toString(),
                  imageUrl: (p['imageUrl'] ?? '').toString(),
                  description: (p['description'] ?? '').toString(),
                  whyVisit: (p['whyVisit'] ?? '').toString(),
                  bestTimeToVisit: (p['bestTimeToVisit'] ?? '').toString(),
                  entryTip: (p['entryTip'] ?? '').toString(),
                  rating: _parseDouble(p['rating'], 4.9),
                ))
            .toList(),
        localSecret: (m['localSecret'] ?? '').toString(),
        gettingAround: (m['gettingAround'] ??
                'Walkable center with comprehensive transit network.')
            .toString(),
        neighborhoodVibe: (m['neighborhoodVibe'] ??
                'Vibrant, historic and pedestrian friendly.')
            .toString(),
        topDishes: _listOfStrings(m['topDishes']),
        travelTip: (m['travelTip'] ??
                'Get a contactless transit pass on arrival.')
            .toString(),
      );

  static Map<String, dynamic> _foodToMap(FoodItem f) => {
        'name': f.name,
        'localName': f.localName,
        'category': f.category,
        'imageUrl': f.imageUrl,
        'description': f.description,
        'ingredients': f.ingredients,
        'tasteProfile': f.tasteProfile,
        'tableEtiquette': f.tableEtiquette,
        'priceRange': f.priceRange,
      };

  static FoodItem _foodFromMap(
    Map<String, dynamic> m,
    Set<String> favoriteFoodNames,
  ) {
    final name = (m['name'] ?? '').toString();
    return FoodItem(
      name: name,
      localName: (m['localName'] ?? '').toString(),
      category: (m['category'] ?? 'Savory').toString(),
      imageUrl: (m['imageUrl'] ?? '').toString(),
      description: (m['description'] ?? '').toString(),
      ingredients: _listOfStrings(m['ingredients']),
      tasteProfile: (m['tasteProfile'] ?? '').toString(),
      tableEtiquette: (m['tableEtiquette'] ?? '').toString(),
      priceRange: (m['priceRange'] ?? '\$\$').toString(),
      isFavorite: favoriteFoodNames.contains(name),
    );
  }

  static Map<String, dynamic> _trackToMap(AudioTrack t) => {
        'title': t.title,
        'subtitle': t.subtitle,
        'genre': t.genre,
        'duration': t.duration,
        'instrument': t.instrument,
        'description': t.description,
        'bpm': t.bpm,
      };

  static AudioTrack _trackFromMap(Map<String, dynamic> m) => AudioTrack(
        title: (m['title'] ?? '').toString(),
        subtitle: (m['subtitle'] ?? '').toString(),
        genre: (m['genre'] ?? '').toString(),
        duration: (m['duration'] ?? '3:00').toString(),
        instrument: (m['instrument'] ?? '').toString(),
        description: (m['description'] ?? '').toString(),
        bpm: _parseInt(m['bpm'], 95),
      );

  static Map<String, dynamic> _clothingToMap(ClothingItem c) => {
        'name': c.name,
        'localName': c.localName,
        'whenItsWorn': c.whenItsWorn,
        'imageUrl': c.imageUrl,
        'description': c.description,
        'fabricDetails': c.fabricDetails,
        'culturalMeaning': c.culturalMeaning,
      };

  static ClothingItem _clothingFromMap(Map<String, dynamic> m) => ClothingItem(
        name: (m['name'] ?? '').toString(),
        localName: (m['localName'] ?? '').toString(),
        whenItsWorn: (m['whenItsWorn'] ?? '').toString(),
        imageUrl: (m['imageUrl'] ?? '').toString(),
        description: (m['description'] ?? '').toString(),
        fabricDetails: (m['fabricDetails'] ?? '').toString(),
        culturalMeaning: (m['culturalMeaning'] ?? '').toString(),
      );

  static Map<String, dynamic> _phraseToMap(Phrase p) => {
        'english': p.english,
        'nativeScript': p.nativeScript,
        'phonetic': p.phonetic,
        'description': p.description,
        'politenessTip': p.politenessTip,
        'category': p.category.name,
      };

  static Phrase _phraseFromMap(Map<String, dynamic> m) => Phrase(
        english: (m['english'] ?? '').toString(),
        nativeScript: (m['nativeScript'] ?? '').toString(),
        phonetic: (m['phonetic'] ?? '').toString(),
        description: (m['description'] ?? '').toString(),
        politenessTip: (m['politenessTip'] ?? '').toString(),
        category: PhraseCategory.values.firstWhere(
          (e) => e.name == m['category'],
          orElse: () => PhraseCategory.greetings,
        ),
      );

  static Map<String, dynamic> _traditionToMap(Tradition t) => {
        'title': t.title,
        'subtitle': t.subtitle,
        'description': t.description,
        'didYouKnow': t.didYouKnow,
        'iconKey': CultureIcons.toKey(t.icon),
        'dosAndDonts': t.dosAndDonts,
      };

  static Tradition _traditionFromMap(Map<String, dynamic> m) => Tradition(
        title: (m['title'] ?? '').toString(),
        subtitle: (m['subtitle'] ?? '').toString(),
        description: (m['description'] ?? '').toString(),
        didYouKnow: (m['didYouKnow'] ?? '').toString(),
        icon: CultureIcons.fromKey(m['iconKey']),
        dosAndDonts: (m['dosAndDonts'] ??
                'Observe respectfully and follow the lead of local elders.')
            .toString(),
      );

  static Map<String, dynamic> _etiquetteToMap(EtiquetteItem e) => {
        'title': e.title,
        'category': e.category,
        'doRule': e.doRule,
        'dontRule': e.dontRule,
        'whyItMatters': e.whyItMatters,
        'iconKey': CultureIcons.toKey(e.icon),
      };

  static EtiquetteItem _etiquetteFromMap(Map<String, dynamic> m) => EtiquetteItem(
        title: (m['title'] ?? '').toString(),
        category: (m['category'] ?? 'General').toString(),
        doRule: (m['doRule'] ?? '').toString(),
        dontRule: (m['dontRule'] ?? '').toString(),
        whyItMatters: (m['whyItMatters'] ?? '').toString(),
        icon: CultureIcons.fromKey(m['iconKey']),
      );

  static Map<String, dynamic> _festivalToMap(FestivalItem f) => {
        'name': f.name,
        'month': f.month,
        'duration': f.duration,
        'imageUrl': f.imageUrl,
        'description': f.description,
        'celebrationRitual': f.celebrationRitual,
        'touristTip': f.touristTip,
      };

  static FestivalItem _festivalFromMap(Map<String, dynamic> m) => FestivalItem(
        name: (m['name'] ?? '').toString(),
        month: (m['month'] ?? '').toString(),
        duration: (m['duration'] ?? '').toString(),
        imageUrl: (m['imageUrl'] ?? '').toString(),
        description: (m['description'] ?? '').toString(),
        celebrationRitual: (m['celebrationRitual'] ?? '').toString(),
        touristTip: (m['touristTip'] ?? '').toString(),
      );

  static Map<String, dynamic> _quizToMap(QuizQuestion q) => {
        'question': q.question,
        'options': q.options,
        'correctIndex': q.correctIndex,
        'explanation': q.explanation,
      };

  static QuizQuestion _quizFromMap(Map<String, dynamic> m) => QuizQuestion(
        question: (m['question'] ?? '').toString(),
        options: _listOfStrings(m['options']),
        correctIndex: _parseInt(m['correctIndex'], 0),
        explanation: (m['explanation'] ?? '').toString(),
      );

  static Color _parseColor(dynamic value, Color fallback) {
    if (value is int) return Color(value);
    if (value is num) return Color(value.toInt());
    return fallback;
  }

  static double _parseDouble(dynamic value, double fallback) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? fallback;
  }

  static int _parseInt(dynamic value, int fallback) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }

  static List<String> _listOfStrings(dynamic value) {
    if (value is List) {
      return value.map((e) => e.toString()).toList();
    }
    return const [];
  }

  static List<Map<String, dynamic>> _listOfMaps(dynamic value) {
    if (value is List) {
      return value
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    return const [];
  }
}

/// Converts [Postcard] to/from Firestore Map.
class PostcardSerializer {
  static Map<String, dynamic> toMap(Postcard card) {
    return {
      'id': card.id,
      'countryName': card.countryName,
      'countryEmoji': card.countryEmoji,
      'imageUrl': card.imageUrl,
      'stampTitle': card.stampTitle,
      'stickerIcon': card.stickerIcon,
      'message': card.message,
      'sender': card.sender,
      'recipient': card.recipient,
      'filterIndex': card.filterIndex,
      'frameStyle': card.frameStyle,
      'dateIso': card.date.toIso8601String(),
    };
  }

  static Postcard fromMap(String docId, Map<String, dynamic> map) {
    return Postcard(
      id: (map['id'] ?? docId).toString(),
      countryName: (map['countryName'] ?? '').toString(),
      countryEmoji: (map['countryEmoji'] ?? '🌍').toString(),
      imageUrl: (map['imageUrl'] ?? '').toString(),
      stampTitle: (map['stampTitle'] ?? '').toString(),
      stickerIcon: (map['stickerIcon'] ?? '🌸').toString(),
      message: (map['message'] ?? '').toString(),
      sender: (map['sender'] ?? 'Explorer').toString(),
      recipient: (map['recipient'] ?? '').toString(),
      filterIndex: _parseInt(map['filterIndex'], 0),
      frameStyle: _parseInt(map['frameStyle'], 0),
      date: DateTime.tryParse((map['dateIso'] ?? '').toString()) ?? DateTime.now(),
    );
  }

  static int _parseInt(dynamic value, int fallback) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }
}
