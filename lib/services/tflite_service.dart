import 'roboflow_service.dart';

class TFLiteService {
  static final TFLiteService _instance = TFLiteService._internal();
  factory TFLiteService() => _instance;
  TFLiteService._internal();

  bool _isLoaded = true;
  bool get isLoaded => _isLoaded;

  Future<void> loadModel() async {
    _isLoaded = true;
  }

  Future<Map<String, dynamic>> predictImage(
    String imagePath, {
    String fruitType = 'Auto',
  }) async {
    return RoboflowService().predictBananaRipeness(
      imagePath,
      fruitType: fruitType,
    );
  }

  void dispose() {
    _isLoaded = false;
  }
}
