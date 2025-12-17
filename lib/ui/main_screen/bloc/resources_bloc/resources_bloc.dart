import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:meta/meta.dart';

part 'resources_event.dart';
part 'resources_state.dart';

class ResourcesBloc extends Bloc<ResourcesEvent, ResourcesState> {
  StreamSubscription? _subscription;
  final _db = FirebaseFirestore.instance;

  ResourcesBloc() : super(ResourcesInitial()) {
    on<LoadResources>(_onLoadResources);
    on<AddResourceLink>(_onAddResourceLink);
    on<_ResourcesUpdated>(_onResourcesUpdated);
    on<DeleteResourceLink>(_onDeleteResourceLink);
  }

  Future<void> _onDeleteResourceLink(DeleteResourceLink event, Emitter<ResourcesState> emit) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      await _db.collection('users').doc(uid).update({
        'resources.${event.category}': FieldValue.arrayRemove([event.url]),
      });
    }
  }

  void _onLoadResources(LoadResources event, Emitter<ResourcesState> emit) {
    emit(ResourcesLoading());
    _subscription?.cancel();
    
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      _subscription = _db.collection('users').doc(uid).snapshots().listen((doc) {
        if (doc.exists) {
          final data = doc.data() as Map<String, dynamic>;
          final resources = data['resources'] as Map<String, dynamic>? ?? {};
          
          add(_ResourcesUpdated(
            List<String>.from(resources['study'] ?? []),
            List<String>.from(resources['music'] ?? []),
          ));
        } else {
          add(_ResourcesUpdated(const [], const []));
        }
      });
    }
  }

  Future<void> _onAddResourceLink(AddResourceLink event, Emitter<ResourcesState> emit) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      await _db.collection('users').doc(uid).update({
        'resources.${event.category}': FieldValue.arrayUnion([event.url]),
      });
    }
  }

  void _onResourcesUpdated(_ResourcesUpdated event, Emitter<ResourcesState> emit) {
    emit(ResourcesLoaded(
      studyLinks: event.studyLinks,
      musicLinks: event.musicLinks,
    ));
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
