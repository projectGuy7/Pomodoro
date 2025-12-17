part of 'resources_bloc.dart';

@immutable
sealed class ResourcesState {
  final List<String> studyLinks;
  final List<String> musicLinks;

  const ResourcesState({
    this.studyLinks = const [],
    this.musicLinks = const [],
  });
}

final class ResourcesInitial extends ResourcesState {}

final class ResourcesLoading extends ResourcesState {}

final class ResourcesLoaded extends ResourcesState {
  const ResourcesLoaded({
    required super.studyLinks,
    required super.musicLinks,
  });
}

final class ResourcesError extends ResourcesState {
  final String message;
  const ResourcesError(this.message);
}