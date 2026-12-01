class SnacksState {
  bool isSave;
  String snackName;
  int snackPrice;
  String snackImage;

  SnacksState({
    this.isSave = false,
    this.snackName = '',
    this.snackPrice = 0,
    this.snackImage = '',
  });

  SnacksState copyWith({
    bool? isSave,
    String? snackName,
    int? snackPrice,
    String? snackImage,
  }) {
    return SnacksState(
      isSave: isSave ?? this.isSave,
      snackName: snackName ?? this.snackName,
      snackPrice: snackPrice ?? this.snackPrice,
      snackImage: snackImage ?? this.snackImage,
    );
  }
}
