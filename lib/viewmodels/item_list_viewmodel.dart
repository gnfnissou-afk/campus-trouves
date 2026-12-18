import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';
import '../core/utils/auth_error_mapper.dart';
import '../models/item_status.dart';
import '../models/lost_found_item.dart';
import '../repositories/item_repository.dart';

class ItemListViewModel extends ChangeNotifier {
  ItemListViewModel({
    required this._repository,
    required this.ownerId,
  }) {
    _subscription = _repository.watchMine(ownerId).listen((value) {
      _items = value;
      loading = false;
      error = null;
      notifyListeners();
    }, onError: (Object exception) {
      loading = false;
      error = AuthErrorMapper.from(exception).message;
      notifyListeners();
    });
  }

  final ItemRepository _repository;
  final String ownerId;
  late final StreamSubscription<List<LostFoundItem>> _subscription;

  List<LostFoundItem> _items = [];
  ItemStatus? filter;
  String query = '';
  bool loading = true;
  String? error;
  bool deleting = false;

  List<LostFoundItem> get items {
    return _items.where((item) {
      final matchesFilter = filter == null || item.status == filter;
      final text = query.trim().toLowerCase();
      final matchesQuery = text.isEmpty ||
          item.title.toLowerCase().contains(text) ||
          item.location.toLowerCase().contains(text);
      return matchesFilter && matchesQuery;
    }).toList();
  }

  void setFilter(ItemStatus? value) {
    filter = value;
    notifyListeners();
  }

  void setQuery(String value) {
    query = value;
    notifyListeners();
  }

  Future<bool> update(LostFoundItem item) async {
    deleting = true;
    error = null;
    notifyListeners();
    try {
      await _repository.update(item);
      return true;
    } catch (exception) {
      error = AuthErrorMapper.from(exception).message;
      return false;
    } finally {
      deleting = false;
      notifyListeners();
    }
  }

  Future<bool> remove(String id) async {
    deleting = true;
    error = null;
    notifyListeners();
    try {
      await _repository.delete(id);
      return true;
    } on AppException catch (exception) {
      error = exception.message;
      return false;
    } catch (exception) {
      error = AuthErrorMapper.from(exception).message;
      return false;
    } finally {
      deleting = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
