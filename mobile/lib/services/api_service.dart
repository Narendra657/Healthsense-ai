import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import '../models/models.dart';

class ApiService {
  final String baseUrl;
  late final Dio _dio;
  final Logger _logger = Logger();

  // Replace with your PC's local IP address (run `ipconfig` / `ifconfig`)
  ApiService({this.baseUrl = 'http://YOUR_LOCAL_IP:5000'}) {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      contentType: 'application/json',
    ));
    _dio.interceptors.add(LoggingInterceptor(_logger));
  }

  Future<Map<String, dynamic>> getHealth() async {
    try {
      final response = await _dio.get('/health');
      return response.data;
    } on DioException catch (e) {
      _logger.e('Health check failed: ${e.message}');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getStatus() async {
    try {
      final response = await _dio.get('/status');
      return response.data;
    } on DioException catch (e) {
      _logger.e('Status check failed: ${e.message}');
      rethrow;
    }
  }

  Future<PredictionResult> predictRisk(HealthData healthData) async {
    try {
      final response = await _dio.post('/predict', data: healthData.toJson());
      return PredictionResult.fromJson(response.data);
    } on DioException catch (e) {
      _logger.e('Prediction failed: ${e.message}');
      rethrow;
    }
  }

  Future<Explanation> explainPrediction(HealthData healthData) async {
    try {
      final response = await _dio.post('/explain', data: healthData.toJson());
      return Explanation.fromJson(response.data);
    } on DioException catch (e) {
      _logger.e('Explanation failed: ${e.message}');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> predictAndExplain(HealthData healthData) async {
    try {
      final response = await _dio.post('/predict', data: healthData.toJson());
      return response.data;
    } on DioException catch (e) {
      _logger.e('Predict and explain failed: ${e.message}');
      rethrow;
    }
  }

  Future<ImageAnalysisResult> analyzeImage(String imagePath) async {
    try {
      final formData = FormData.fromMap({
        'image': await MultipartFile.fromFile(imagePath),
      });
      final response = await _dio.post('/analyze-image', data: formData);
      return ImageAnalysisResult.fromJson(response.data);
    } on DioException catch (e) {
      _logger.e('Image analysis failed: ${e.message}');
      rethrow;
    }
  }

  void setBaseUrl(String url) {
    _dio.options.baseUrl = url;
  }
}

class LoggingInterceptor extends Interceptor {
  final Logger logger;

  LoggingInterceptor(this.logger);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    logger.d('→ ${options.method} ${options.path}');
    if (options.data != null) {
      logger.d('Data: ${options.data}');
    }
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    logger.d('← ${response.statusCode} ${response.requestOptions.path}');
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    logger.e('✗ Error: ${err.message}');
    super.onError(err, handler);
  }
}
