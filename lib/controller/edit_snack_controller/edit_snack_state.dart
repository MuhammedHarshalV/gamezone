class EditSnacksState {
  bool isSave;
  String key;
  String snackName;
  int snackPrice;
  String snackImage;

  EditSnacksState({
    this.isSave = false,
    this.snackName = '',
    this.key = '',
    this.snackPrice = 0,
    this.snackImage = '',
  });

  EditSnacksState copyWith({
    bool? isSave,
    String? snackName,
    int? snackPrice,
    String? snackImage,
    String? key,
  }) {
    return EditSnacksState(
      isSave: isSave ?? this.isSave,
      snackName: snackName ?? this.snackName,
      snackPrice: snackPrice ?? this.snackPrice,
      snackImage: snackImage ?? this.snackImage,
      key: key ?? this.key,
    );
  }
}
