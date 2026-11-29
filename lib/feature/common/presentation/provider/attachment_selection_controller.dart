import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../../data/model/picked_attachment.dart';
import '../../data/repository/attachment_repository.dart';

class AttachmentSelectionController extends ChangeNotifier {
  AttachmentSelectionController(
    this._repository, {
    this.multiple = true,
    this.maxCount = 10,
  });
  final AttachmentRepository _repository;
  final bool multiple;
  final int maxCount;
  static const maxFileBytes = 10 * 1024 * 1024;
  final List<PickedAttachment> _items = [];
  bool _busy = false, _disposed = false;
  String? _errorKey;
  List<PickedAttachment> get items => List.unmodifiable(_items);
  bool get busy => _busy;
  String? get errorKey => _errorKey;

  Future<void> pick(AttachmentSource source) => _run(
    () => _repository.pick(
      source,
      multiple: multiple,
      limit: multiple ? maxCount - _items.length : 1,
    ),
  );
  Future<void> recover() => _run(_repository.recoverLost);

  Future<void> _run(Future<List<PickedAttachment>> Function() action) async {
    if (_busy || _disposed) return;
    _busy = true;
    _errorKey = null;
    notifyListeners();
    try {
      if (multiple && _items.length >= maxCount) {
        _errorKey = 'attachments.error_count';
        return;
      }
      final selected = await action();
      if (_disposed || selected.isEmpty) return;
      if (selected.any((item) => item.size > maxFileBytes)) {
        _errorKey = 'attachments.error_size';
        return;
      }
      final existing = multiple ? [..._items] : <PickedAttachment>[];
      final ids = existing.map((item) => item.identity).toSet();
      existing.addAll(selected.where((item) => ids.add(item.identity)));
      if (existing.length > (multiple ? maxCount : 1)) {
        _errorKey = 'attachments.error_count';
        return;
      }
      _items
        ..clear()
        ..addAll(existing);
    } catch (error) {
      if (!_disposed) {
        _errorKey =
            error is PlatformException &&
                (error.code.contains('denied') ||
                    error.code.contains('restricted'))
            ? 'attachments.error_permission'
            : 'attachments.error_pick';
      }
    } finally {
      _busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  void remove(PickedAttachment item) {
    if (_disposed || _busy) return;
    _items.remove(item);
    _errorKey = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
