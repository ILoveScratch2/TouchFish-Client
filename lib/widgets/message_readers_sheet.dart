import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../services/api/tf_api_client.dart' show TfReadReceipt, TfReadReceiptReader;
import '../services/chat_data_service.dart';
import '../theme/tokens.dart';
import '../utils/talker.dart';
import 'account/profile_picture.dart';
import 'sheet_scaffold.dart';

/// 群聊消息已读
///
/// 不可缓存
Future<void> showMessageReadersSheet(
  BuildContext context, {
  required String roomId,
  required int mid,
}) {
  return showAppSheet<void>(
    context: context,
    builder: (sheetContext) =>
        _ReadersSheetBody(roomId: roomId, mid: mid),
  );
}

class _ReadersSheetBody extends StatefulWidget {
  const _ReadersSheetBody({required this.roomId, required this.mid});

  final String roomId;
  final int mid;

  @override
  State<_ReadersSheetBody> createState() => _ReadersSheetBodyState();
}

class _ReadersSheetBodyState extends State<_ReadersSheetBody> {
  TfReadReceipt? _receipt;
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final receipt = await ChatDataService.instance.fetchReadReceipt(
        widget.roomId,
        widget.mid,
      );
      if (!mounted) return;
      setState(() {
        _receipt = receipt;
        _loading = false;
        _failed = receipt == null;
      });
    } catch (error, stackTrace) {
      talker.error('Failed to load readers', error, stackTrace);
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final readers = _receipt?.readers ?? const <TfReadReceiptReader>[];
    return SheetScaffold(
      titleText: l10n?.chatReadersTitle(_receipt?.readCount ?? 0) ?? '',
      heightFactor: 0.5,
      child: _buildBody(context, readers),
    );
  }

  Widget _buildBody(
    BuildContext context,
    List<TfReadReceiptReader> readers,
  ) {
    final l10n = AppLocalizations.of(context);
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_failed) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n?.chatReadersEmpty ?? ''),
            const SizedBox(height: TFSpace.md),
            TextButton(
              onPressed: () {
                setState(() {
                  _loading = true;
                  _failed = false;
                });
                _load();
              },
              child: Text(l10n?.retry ?? 'Retry'),
            ),
          ],
        ),
      );
    }
    if (readers.isEmpty) {
      final count = _receipt?.readCount ?? 0;
      // 计数 > 0 却没有名单
      final message = count > 0
          ? (l10n?.chatReadersNoList(count) ?? '')
          : (l10n?.chatReadersEmpty ?? '');
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(TFSpace.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),

            ],
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: TFSpace.sm),
      itemCount: readers.length,
      itemBuilder: (context, index) {
        final reader = readers[index];
        final roomId = 'U${reader.uid}';
        final cached = ChatDataService.instance.getUser(roomId);
        final cachedName = cached?.username.trim() ?? '';
        final name = cachedName.isNotEmpty
            ? cachedName
            : (reader.name.isNotEmpty ? reader.name : 'UID ${reader.uid}');
        return ListTile(
          leading: ProfilePictureWidget(
            avatarUrl: cached?.avatar,
            radius: 20,
            fallbackText: name,
          ),
          title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
        );
      },
    );
  }
}
