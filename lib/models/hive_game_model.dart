class HiveGameModel {
  String id;
  String gameName;
  int standard30Price;
  int standard60Price;
  int extension30Price;
  int extension60Price;
  String gameImage;

  HiveGameModel({
    required this.id,
    required this.gameName,
    required this.standard30Price,
    required this.standard60Price,
    required this.extension30Price,
    required this.extension60Price,
    required this.gameImage,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'gameName': gameName,
      'standard30Price': standard30Price,
      'standard60Price': standard60Price,
      'extension30Price': extension30Price,
      'extension60Price': extension60Price,
      'gameImage': gameImage,
    };
  }

  factory HiveGameModel.fromMap(Map<dynamic, dynamic> map) {
    return HiveGameModel(
      id: map['id'] ?? '',
      gameName: map['gameName'] ?? '',
      standard30Price: map['standard30Price'] ?? 0,
      standard60Price: map['standard60Price'] ?? 0,
      extension30Price: map['extension30Price'] ?? 0,
      extension60Price: map['extension60Price'] ?? 0,
      gameImage: map['gameImage'] ?? '',
    );
  }
}
