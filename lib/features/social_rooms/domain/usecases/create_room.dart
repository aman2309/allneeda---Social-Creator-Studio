import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../data/models/create_room_request_model.dart';
import '../../data/models/create_room_response_model.dart';
import '../repositories/room_repository.dart';

/// Use case for creating a new room
class CreateRoom {
  const CreateRoom(this._repository);

  final RoomRepository _repository;

  Future<Either<Failure, CreateRoomResponseModel>> call(
    CreateRoomParams params,
  ) async {
    final request = CreateRoomRequestModel(
      roomCategoriesId: params.roomCategoriesId,
      roomSubCategoriesId: params.roomSubCategoriesId,
      roomName: params.roomName,
      roomType: params.roomType,
      title: params.title,
      description: params.description,
      coverImage: params.coverImage,
      url: params.url,
      emoji: params.emoji,
      status: params.status,
    );

    return _repository.createRoom(request);
  }
}

/// Parameters for CreateRoom use case
class CreateRoomParams extends Equatable {
  const CreateRoomParams({
    required this.roomCategoriesId,
    required this.roomSubCategoriesId,
    required this.roomName,
    required this.roomType,
    required this.title,
    required this.description,
    required this.coverImage,
    required this.url,
    required this.emoji,
    this.status = true,
  });

  final int roomCategoriesId;
  final int roomSubCategoriesId;
  final String roomName;
  final String roomType;
  final String title;
  final String description;
  final String coverImage;
  final String url;
  final String emoji;
  final bool status;

  @override
  List<Object?> get props => [
        roomCategoriesId,
        roomSubCategoriesId,
        roomName,
        roomType,
        title,
        description,
        coverImage,
        url,
        emoji,
        status,
      ];
}

