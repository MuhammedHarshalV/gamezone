class GameState {
  String gameName;
  String gameImage;
  int standard30Price;
  int standard60Price;
  int extension30Price;
  int extension60Price;
  bool isSave;

  GameState({
    this.gameName = '',
    this.gameImage = '',
    this.standard30Price = 0,
    this.standard60Price = 0,
    this.extension30Price = 0,
    this.extension60Price = 0,
    this.isSave = false,
  });

  GameState copyWith({
    String? gameName,
    String? gameImage,
    int? standard30Price,
    int? standard60Price,
    int? extension30Price,
    int? extension60Price,
    bool? isSave,
  }) {
    return GameState(
      gameName: gameName ?? this.gameName,
      gameImage: gameImage ?? this.gameImage,
      standard30Price: standard30Price ?? this.standard30Price,
      standard60Price: standard60Price ?? this.standard60Price,
      extension30Price: extension30Price ?? this.extension30Price,
      extension60Price: extension60Price ?? this.extension60Price,
      isSave: isSave ?? this.isSave,
    );
  }
}
