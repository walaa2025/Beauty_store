import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:dartz/dartz.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/error/failures.dart';

abstract class StorageRemoteDataSource {
  Future<Either<Failure, String>> uploadImage(XFile file, String folder);
}

class StorageRemoteDataSourceImpl implements StorageRemoteDataSource {
  // ImgBB API Key provided by user: 24aad71f8e393f7bdc3d1551ec136f13
  final String _apiKey = '24aad71f8e393f7bdc3d1551ec136f13';
  final http.Client _client = http.Client();

  // No longer needs FirebaseStorage
  StorageRemoteDataSourceImpl(); 

  @override
  Future<Either<Failure, String>> uploadImage(XFile file, String folder) async {
    try {
      final uri = Uri.parse('https://api.imgbb.com/1/upload?key=$_apiKey');
      
      final request = http.MultipartRequest('POST', uri);
      
      // Read file bytes for web compatibility
      final bytes = await file.readAsBytes();
      
      final multipartFile = http.MultipartFile.fromBytes(
        'image',
        bytes,
        filename: file.name,
      );
      
      request.files.add(multipartFile);
      
      final streamedResponse = await _client.send(request);
      final response = await http.Response.fromStream(streamedResponse);
      
      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        final url = jsonResponse['data']['url'];
        return Right(url);
      } else {
        return Left(ServerFailure('ImgBB Upload Failed: ${response.statusCode} - ${response.body}'));
      }
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
