// AOS26: a view model of a page that shows one LoadedList. LoadedView draws it.

import 'package:flutter/foundation.dart';

import '../../data/repositories/loaded_list.dart';
import '../../domain/models/freshness.dart';
import '../../utils/command.dart';
import '../../utils/result.dart';
import 'view_model.dart';

abstract class LoadedViewModel<T> extends ViewModel {
  /// [repository] owns [list] and says when it changed.
  LoadedViewModel(Listenable repository, this._list) {
    follow(repository);
    load.execute();
  }

  final LoadedList<T> _list;

  /// On opening, pulling down and Try again.
  late final Command0<void> load = command(Command0<void>(loadPage));

  @protected
  Future<Result<void>> loadPage() => _list.load();

  /// Null before the first load.
  T? get value => _list.value;

  /// When [value] came from the server.
  DateTime? get loadedAt => _list.loadedAt;
  Freshness get freshness => _list.freshness;
}
