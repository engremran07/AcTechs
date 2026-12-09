// The platform boundary is supplied transitively by share_plus.
// ignore: depend_on_referenced_packages
import 'package:share_plus_platform_interface/share_plus_platform_interface.dart';

class ExportShareFake extends SharePlatform {
  final calls = <ShareParams>[];
  Object? failure;

  @override
  Future<ShareResult> share(ShareParams params) async {
    calls.add(params);
    if (failure case final Object error) throw error;
    return const ShareResult('test-target', ShareResultStatus.success);
  }

  void reset() {
    calls.clear();
    failure = null;
  }

  void install() => SharePlatform.instance = this;
}
