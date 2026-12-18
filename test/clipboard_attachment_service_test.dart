import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:touchfish_client/services/clipboard_attachment_service.dart';

void main() {
  group('ClipboardAttachmentService', () {
    test('isAvailable returns a boolean', () {
      final service = ClipboardAttachmentService.instance;
      expect(service.isAvailable, isA<bool>());
    });

    test('instance is a singleton', () {
      final a = ClipboardAttachmentService.instance;
      final b = ClipboardAttachmentService.instance;
      expect(identical(a, b), true);
    });

    test('hasFiles returns false when clipboard is unavailable', () async {
      // In test environment SystemClipboard.instance is null on desktop,
      // so hasFiles should return false gracefully.
      final service = ClipboardAttachmentService.instance;
      final result = await service.hasFiles();
      expect(result, false);
    });

    test('checkAndReadFiles returns empty list gracefully', () async {
      final service = ClipboardAttachmentService.instance;
      final files = await service.checkAndReadFiles();
      expect(files, isEmpty);
    });

    test('readClipboardFiles returns empty list gracefully', () async {
      final service = ClipboardAttachmentService.instance;
      final files = await service.readClipboardFiles();
      expect(files, isEmpty);
    });

    test('ClipboardFileData can be constructed', () {
      final data = ClipboardFileData(
        fileName: 'test.png',
        fileSize: 1024,
        bytes: Uint8List.fromList([1, 2, 3]),
      );
      expect(data.fileName, 'test.png');
      expect(data.fileSize, 1024);
      expect(data.bytes, [1, 2, 3]);
    });

    test('filterTextSynthesizedFiles drops unnamed text and keeps real or binary files', () {
      final service = ClipboardAttachmentService.instance;
      final unnamedText = ClipboardFileData(
        fileName: 'clipboard_file',
        fileSize: 11,
        bytes: Uint8List.fromList(utf8.encode('hello world')),
        isSyntheticName: true,
      );
      final realNamedFile = ClipboardFileData(
        fileName: 'clipboard_file.txt',
        fileSize: 11,
        bytes: Uint8List.fromList(utf8.encode('hello world')),
        isSyntheticName: false,
      );
      final unnamedBinary = ClipboardFileData(
        fileName: 'clipboard_file',
        fileSize: 4,
        bytes: Uint8List.fromList([0x00, 0xFF, 0x10, 0x20]),
        isSyntheticName: true,
      );
      final detectedPng = ClipboardFileData(
        fileName: 'clipboard_file.png',
        fileSize: 8,
        bytes: Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]),
        isSyntheticName: true,
      );

      final filtered = service.filterTextSynthesizedFiles(
        [unnamedText, realNamedFile, unnamedBinary, detectedPng],
        'hello world',
      );
      expect(filtered, [realNamedFile, unnamedBinary, detectedPng]);
    });
  });
}
