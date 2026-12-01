class HiveSnackModel {
  String id;
  String snackname;
  int snackPrice;
  String snackPhoto;

  HiveSnackModel({
    required this.id,
    required this.snackname,
    required this.snackPrice,
    required this.snackPhoto,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'snackname': snackname,
    'snackPrice': snackPrice,
    'snackPhoto': snackPhoto,
  };

  factory HiveSnackModel.fromMap(Map<dynamic, dynamic> map) {
    return HiveSnackModel(
      id: map['id'] ?? '',
      snackname: map['snackname'] ?? '',
      snackPrice: map['snackPrice'] ?? 0,
      snackPhoto: map['snackPhoto'] ?? '',
    );
  }
}
