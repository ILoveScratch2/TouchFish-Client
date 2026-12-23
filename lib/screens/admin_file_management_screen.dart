import 'package:flutter/material.dart';
import '../services/auth_state.dart';
import '../services/api/tf_api_client.dart';
import '../services/snackbar_service.dart';
import '../utils/format.dart';
import '../utils/talker.dart';
import '../widgets/admin_ui.dart';
import '../l10n/app_localizations.dart';
import '../models/file_attachment.dart';
import '../widgets/file_attachment_view.dart';
import '../widgets/sheet_scaffold.dart';
import '../widgets/ui/loading_indicator.dart';

class AdminFileManagementScreen extends StatefulWidget {
  const AdminFileManagementScreen({super.key});

  @override
  State<AdminFileManagementScreen> createState() =>
      _AdminFileManagementScreenState();
}

class _AdminFileManagementScreenState extends State<AdminFileManagementScreen> {
  List<Map<String, dynamic>> _allFiles = [];
  List<Map<String, dynamic>> _filteredFiles = [];
  bool _isLoading = true;
  String? _error;
  final TextEditingController _uidFilterController = TextEditingController();
  int? _filterUid;

  @override
  void initState() {
    super.initState();
    _loadAllFiles();
  }

  @override
  void dispose() {
    _uidFilterController.dispose();
    super.dispose();
  }

  Future<void> _loadAllFiles() async {
    final uid = AuthState.instance.uid;
    final password = AuthState.instance.password;
    if (uid == null || password == null) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final files = await TfApiClient.instance.adminGetAllFiles(
        uid,
        password,
        targetUid: _filterUid,
      );
      if (!mounted) return;
      setState(() {
        _allFiles = files;
        _filteredFiles = files;
        _isLoading = false;
      });
    } catch (e, stack) {
      talker.error('AdminFileManagementScreen: load failed', e, stack);
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = 'loadFailed';
      });
    }
  }

  void _applyUidFilter() {
    final text = _uidFilterController.text.trim();
    if (text.isEmpty) {
      setState(() {
        _filterUid = null;
        _filteredFiles = _allFiles;
      });
    } else {
      final uid = int.tryParse(text);
      setState(() {
        _filterUid = uid;
        if (uid != null) {
          _filteredFiles = _allFiles.where((f) => f['uid'] == uid).toList();
        }
      });
    }
  }

  void _clearUidFilter() {
    _uidFilterController.clear();
    _applyUidFilter();
    _loadAllFiles();
  }

  Future<void> _forceDeleteFile(Map<String, dynamic> file) async {
    final uid = AuthState.instance.uid;
    final password = AuthState.instance.password;
    if (uid == null || password == null) return;

    final l10n = AppLocalizations.of(context)!;
    final hash = file['hash'] as String? ?? '';
    final fileName = file['file_name'] as String? ?? l10n.adminFileUnknown;
    final fileOwner =
        file['username'] as String? ??
        file['uid']?.toString() ??
        l10n.adminFileUnknown;

    final confirmed = await showAdminConfirmDialog(
      context,
      title: l10n.adminFileForceDeleteTitle,
      message: l10n.adminFileForceDeleteConfirm(fileName, fileOwner),
      confirmLabel: l10n.adminFileForceDelete,
      icon: Icons.warning_amber_rounded,
      destructive: true,
    );
    if (!confirmed || !mounted) return;

    final ok = await TfApiClient.instance.adminForceDeleteFile(
      uid,
      password,
      hash,
    );
    if (!mounted) return;
    if (ok) {
      TouchFishSnackbarService.instance.show(l10n.adminFileForceDeleted(fileName));
      await _loadAllFiles();
    } else {
      TouchFishSnackbarService.instance.show(l10n.adminFileForceDeleteFailed);
    }
  }

  String _formatSize(int bytes) => formatBytes(bytes);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;

    return AdminPageScaffold(
      title: l10n.adminFileManagement,
      maxWidth: 960,
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh),
          tooltip: l10n.storageRefresh,
          onPressed: _isLoading ? null : _loadAllFiles,
        ),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildFilterBar(l10n),
          const Divider(height: 1),
          _buildSummaryBar(l10n, colorScheme),
          const Divider(height: 1),
          Expanded(child: _buildBody(l10n)),
        ],
      ),
    );
  }

  Widget _buildFilterBar(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: AdminSearchField(
              controller: _uidFilterController,
              hintText: l10n.adminFileFilterUid,
              keyboardType: TextInputType.number,
              onChanged: (value) {
                if (value.trim().isEmpty && _filterUid != null) {
                  _clearUidFilter();
                }
              },
              onSubmitted: (_) => _applyUidFilter(),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton.tonal(
            onPressed: _applyUidFilter,
            child: Text(l10n.adminFileFilter),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryBar(AppLocalizations l10n, ColorScheme colorScheme) {
    final totalSize = _filteredFiles.fold<int>(
      0,
      (sum, f) => sum + ((f['size'] as num?)?.toInt() ?? 0),
    );
    final uniqueUsers = _filteredFiles.map((f) => f['uid']).toSet().length;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: colorScheme.surfaceContainerLow,
      child: Text(
        l10n.adminFileSummaryStats(
          _filteredFiles.length,
          uniqueUsers,
          _formatSize(totalSize),
        ),
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    if (_isLoading) return const LoadingIndicator();

    return RefreshIndicator(
      onRefresh: _loadAllFiles,
      child: _error != null
          ? AdminErrorState(
              message: l10n.adminFileLoadFailed,
              onRetry: _loadAllFiles,
            )
          : _filteredFiles.isEmpty
          ? AdminEmptyState(
              message: _filterUid != null
                  ? l10n.adminFileNoFilesForUid('$_filterUid')
                  : l10n.adminFileNoFiles,
              icon: Icons.inventory_2_outlined,
            )
          : ListView.builder(
              itemCount: _filteredFiles.length,
              itemBuilder: (context, index) =>
                  _buildFileTile(_filteredFiles[index], l10n),
            ),
    );
  }

  Widget _buildFileTile(Map<String, dynamic> file, AppLocalizations l10n) {
    final colorScheme = Theme.of(context).colorScheme;
    final fileName = file['file_name'] as String? ?? l10n.adminFileUnknown;
    final fileOwner =
        file['username'] as String? ?? l10n.adminFileUnknown;
    final fileUid = file['uid']?.toString() ?? '?';
    final size = (file['size'] as num?)?.toInt() ?? 0;
    final refCount = (file['ref_count'] as num?)?.toInt() ?? 0;
    final uploadCount = (file['upload_user_count'] as num?)?.toInt() ?? 0;

    return ListTile(
      leading: const Icon(Icons.insert_drive_file),
      title: Text(fileName, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        l10n.adminFileTileMeta(
          fileOwner,
          fileUid,
          _formatSize(size),
          refCount,
          uploadCount,
        ),
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
      ),
      onTap: () => _showFileActions(file),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.visibility_outlined),
            onPressed: () => _showFileActions(file),
            tooltip: l10n.filePreview,
          ),
          IconButton(
            icon: const Icon(Icons.delete_forever),
            color: colorScheme.error,
            onPressed: () => _forceDeleteFile(file),
            tooltip: l10n.adminFileForceDelete,
          ),
        ],
      ),
    );
  }

  Future<void> _showFileActions(Map<String, dynamic> file) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _FileDetailsSheet(file: file),
    );
  }
}

class _FileDetailsSheet extends StatefulWidget {
  const _FileDetailsSheet({required this.file});

  final Map<String, dynamic> file;

  @override
  State<_FileDetailsSheet> createState() => _FileDetailsSheetState();
}

class _FileDetailsSheetState extends State<_FileDetailsSheet> {
  bool _isLoading = true;
  bool _failed = false;
  Map<String, dynamic>? _details;

  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  Future<void> _loadDetails() async {
    final uid = AuthState.instance.uid;
    final password = AuthState.instance.password;
    final hash = widget.file['hash'] as String? ?? '';
    if (uid == null || password == null || hash.isEmpty) {
      setState(() {
        _isLoading = false;
        _failed = true;
      });
      return;
    }
    setState(() {
      _isLoading = true;
      _failed = false;
    });
    final details = await TfApiClient.instance.adminGetFileDetails(
      uid,
      password,
      hash,
    );
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _details = details;
      _failed = details == null;
    });
  }

  List<Map<String, dynamic>> _detailList(String key) {
    final raw = _details?[key];
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  String _referenceTypeLabel(AppLocalizations l10n, String type) {
    switch (type) {
      case 'message':
        return l10n.adminFileRefTypeMessage;
      case 'forum_post':
        return l10n.adminFileRefTypeForumPost;
      case 'sticker':
        return l10n.adminFileRefTypeSticker;
      default:
        return l10n.adminFileRefTypeUnknown;
    }
  }

  IconData _referenceIcon(String type) {
    switch (type) {
      case 'message':
        return Icons.chat_bubble_outline;
      case 'forum_post':
        return Icons.forum_outlined;
      case 'sticker':
        return Icons.emoji_emotions_outlined;
      default:
        return Icons.link_outlined;
    }
  }

  String _userDisplay(
    AppLocalizations l10n,
    Object? uid,
    String? username,
  ) {
    final name = (username ?? '').trim();
    if (name.isEmpty) {
      return uid == null ? l10n.adminFileUnknown : 'UID $uid';
    }
    return l10n.adminFileUserDisplay(name, '${uid ?? ''}');
  }

  Widget _sectionHeader(
    AppLocalizations l10n,
    ColorScheme colorScheme,
    IconData icon,
    String title,
  ) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUploaders(
    AppLocalizations l10n,
    ColorScheme colorScheme,
    List<Map<String, dynamic>> uploaders,
    int totalCount,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionHeader(
          l10n,
          colorScheme,
          Icons.group_outlined,
          l10n.adminFileUploadersTitle(totalCount),
        ),
        if (uploaders.isEmpty)
          Text(
            l10n.adminFileNoUploaders,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          )
        else
          ...uploaders.map((uploader) {
            final uid = uploader['uid'];
            final username = uploader['username'] as String? ?? '';
            final createdAt = uploader['created_at'] as num?;
            return ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              leading: const Icon(Icons.person_outline),
              title: Text(
                username.trim().isEmpty ? 'UID $uid' : username,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(l10n.adminFileUploaderMeta('$uid', formatTimestamp(createdAt))),
            );
          }),
      ],
    );
  }

  Widget _buildReferences(
    AppLocalizations l10n,
    ColorScheme colorScheme,
    List<Map<String, dynamic>> references,
    int totalCount,
  ) {
    final truncated = _details?['references_truncated'] == true;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionHeader(
          l10n,
          colorScheme,
          Icons.link_outlined,
          l10n.adminFileReferencesTitle(totalCount),
        ),
        if (references.isEmpty)
          Text(
            l10n.adminFileNoReferences,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          )
        else
          ...references.map((reference) {
            final sourceType = reference['source_type'] as String? ?? '';
            final sourceId = reference['source_id']?.toString() ?? '';
            final referrerUid = reference['referrer_uid'];
            final referrerName = reference['referrer_username'] as String? ?? '';
            final time = reference['last_referenced_at'] as num? ??
                reference['created_at'] as num?;
            return ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              leading: Icon(_referenceIcon(sourceType)),
              title: Text(
                '${_referenceTypeLabel(l10n, sourceType)} · #$sourceId',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                l10n.adminFileReferenceMeta(
                  _userDisplay(l10n, referrerUid, referrerName),
                  formatTimestamp(time),
                ),
              ),
            );
          }),
        if (truncated)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              l10n.adminFileReferencesTruncated(references.length, totalCount),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final attachment = FileAttachment.fromMap(widget.file);
    final uploaders = _detailList('uploaders');
    final references = _detailList('references');
    final uploaderTotal = (_details?['upload_user_count'] as num?)?.toInt() ??
        uploaders.length;
    final referenceTotal = (_details?['content_ref_count'] as num?)?.toInt() ??
        references.length;

    return SheetScaffold(
      titleText: attachment.fileName,
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          FileAttachmentView(
            attachment: attachment,
            allowAutomaticPreview: false,
          ),
          const SizedBox(height: 8),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: LinearProgressIndicator(),
            ),
          if (_failed && !_isLoading)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                l10n.adminFileDetailsLoadFailed,
                style: TextStyle(color: colorScheme.error),
              ),
            ),
          if (_details != null && !_isLoading) ...[
            _buildUploaders(l10n, colorScheme, uploaders, uploaderTotal),
            _buildReferences(l10n, colorScheme, references, referenceTotal),
          ],
        ],
      ),
    );
  }
}
