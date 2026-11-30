import 'dart:io';

import 'package:open_filex/open_filex.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../api/api_client.dart';

/// Downloads authenticated PDFs (invoice, service report) and opens or shares them.
class DocumentService {
  DocumentService(this._api);

  final ApiClient _api;

  /// Downloads [serverPath] (for example `/api/fsm/v1/orders/12/invoice.pdf`) to the temporary folder.
  Future<File> download(String serverPath, String fileName) async {
    final dir = await getTemporaryDirectory();
    return _api.download(serverPath, p.join(dir.path, fileName));
  }

  Future<bool> open(File file) async {
    final result = await OpenFilex.open(file.path, type: 'application/pdf');
    return result.type == ResultType.done;
  }

  Future<void> share(File file, {String? subject}) async {
    await SharePlus.instance.share(ShareParams(files: [XFile(file.path, mimeType: 'application/pdf')], subject: subject));
  }
}
