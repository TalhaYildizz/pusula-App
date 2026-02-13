import 'package:flutter/material.dart';

class RatingProvider with ChangeNotifier {
  double _rating = 0.0;
  final double _maxRating = 5.0;
  final double _step = 0.5;

  double get rating => _rating;
  double get maxRating => _maxRating;
  double get step => _step;

  // Yarım yıldızları da içeren tüm olası değerleri döndürür
  List<double> get possibleRatings {
    List<double> ratings = [];
    for (double i = 0.0; i <= _maxRating; i += _step) {
      ratings.add(i);
    }
    return ratings;
  }

  // Yıldız sayısını hesaplar (tam ve yarım yıldızlar için)
  int get fullStars => _rating.floor();
  double get halfStar => _rating - fullStars >= 0.5 ? 1 : 0;
  int get emptyStars => _maxRating.floor() - fullStars - (halfStar > 0 ? 1 : 0);

  // Rating değerini günceller
  void setRating(double value) {
    if (value >= 0 && value <= _maxRating) {
      // En yakın yarım değere yuvarlar
      _rating = (value / _step).round() * _step;
      notifyListeners();
    }
  }

  // Rating değerini sıfırlar
  void resetRating() {
    _rating = 0.0;
    notifyListeners();
  }

  // Verilen değerin geçerli bir rating değeri olup olmadığını kontrol eder
  bool isValidRating(double value) {
    return value >= 0 && value <= _maxRating && (value % _step) == 0;
  }

  // Rating değerini string olarak döndürür (örn: "4.5")
  String get ratingAsString => _rating.toStringAsFixed(1);

  // Rating değerini yıldız sayısı olarak döndürür (örn: "4.5/5")
  String get ratingWithMax => "$ratingAsString/$_maxRating";
}
