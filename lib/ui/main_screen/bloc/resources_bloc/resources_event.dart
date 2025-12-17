part of 'resources_bloc.dart';

@immutable
sealed class ResourcesEvent {}

final class LoadResources extends ResourcesEvent {}

final class AddResourceLink extends ResourcesEvent {
  final String category;
  final String url;
  AddResourceLink({required this.category, required this.url});
}

final class _ResourcesUpdated extends ResourcesEvent {
  final List<String> studyLinks;
  final List<String> musicLinks;
  _ResourcesUpdated(this.studyLinks, this.musicLinks);

  
}

final class DeleteResourceLink extends ResourcesEvent {
  final String category;
  final String url;
  DeleteResourceLink({required this.category, required this.url});
}