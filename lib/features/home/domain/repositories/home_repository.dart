import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/product.dart';
import '../entities/room_design.dart';

abstract class HomeRepository {
  Future<Either<Failure, List<Product>>> getTrendingProducts({
    String? category,
  });

  Future<Either<Failure, List<RoomDesign>>> getFeaturedRooms();

  Future<Either<Failure, List<Product>>> searchProducts({
    required String query,
    String? category,
    double? maxPrice,
    String? style,
  });

  Future<Either<Failure, List<String>>> getCategories();
}
