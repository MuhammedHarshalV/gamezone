import 'package:gamezone/models/hive_snack_model.dart';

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

class GameDailyModel {
  String id;
  String gameName;
  String customerName;
  int phoneNumber;
  String standardTime;
  int standardAmount;
  String extensionTime;
  int extensionAmount;
  String startingTime;
  String gameImage;
  String psName;
  List<SnackSelectionModel> snackList;

  GameDailyModel({
    required this.id,
    required this.gameName,
    required this.customerName,
    required this.phoneNumber,
    required this.standardTime,
    required this.standardAmount,
    required this.extensionTime,
    required this.extensionAmount,
    required this.startingTime,
    required this.snackList,
    required this.gameImage,
    required this.psName,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'gameName': gameName,
      'customerName': customerName,
      'phoneNumber': phoneNumber,
      'standardTime': standardTime,
      'standardAmount': standardAmount,
      'extensionTime': extensionTime,
      'extensionAmount': extensionAmount,
      'startingTime': startingTime,
      'gameImage': gameImage,
      'snackList': snackList.map((snack) => snack.toMap()).toList(),
      'psName': psName,
    };
  }

  factory GameDailyModel.fromMap(Map<dynamic, dynamic> map) {
    return GameDailyModel(
      id: map['id'] ?? '',
      gameName: map['gameName'] ?? '',
      customerName: map['customerName'] ?? '',
      phoneNumber: map['phoneNumber'] ?? 0,
      standardTime: map['standardTime'] ?? '',
      standardAmount: map['standardAmount'] ?? 0,
      extensionTime: map['extensionTime'] ?? '',
      extensionAmount: map['extensionAmount'] ?? 0,
      startingTime: map['startingTime'] ?? '',
      gameImage: map['gameImage'] ?? '',
      snackList: (map['snackList'] as List? ?? [])
          .map((snack) => SnackSelectionModel.fromMap(snack))
          .toList(),
      psName: map['psName'],
    );
  }
}
