class EditGameState {
  String key;
  String gameName;
  String gameImage;
  int standard30Price;
  int standard60Price;
  int extension30Price;
  int extension60Price;
  bool isSave;

  EditGameState({
    this.key = '',
    this.gameName = '',
    this.gameImage = '',
    this.standard30Price = 0,
    this.standard60Price = 0,
    this.extension30Price = 0,
    this.extension60Price = 0,
    this.isSave = false,
  });

  EditGameState copyWith({
    String? key,
    String? gameName,
    String? gameImage,
    int? standard30Price,
    int? standard60Price,
    int? extension30Price,
    int? extension60Price,
    bool? isSave,
  }) {
    return EditGameState(
      key: key ?? this.key,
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
