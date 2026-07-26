import "dart:math";

import "package:cw_core/hardware/hardware_wallet_service.dart";
import "package:cw_monero/trezor.dart";
import "package:passport_quantumlink/passport_quantumlink.dart";

class MoneroPassportPrimeService extends HardwareWalletService {}

class PassportPrime {
  PassportPrime(this.service);

  final MoneroPassportPrimeService service;

  Future<MoneroTrezorWatchCredentials> getWatchCredentials() async {
    final credentials = await PassportQuantumLink.getMoneroWatchCredentials(
      requestId: _requestId(),
    );

    return MoneroTrezorWatchCredentials(credentials.watchKey, credentials.address);
  }

  Future<String> keyImageSync(String outputsUr) => PassportQuantumLink.syncMoneroKeyImages(
        requestId: _requestId(),
        outputsUr: outputsUr,
      );

  Future<String> signTransaction(String unsignedTxUr) => PassportQuantumLink.signMoneroTransaction(
        requestId: _requestId(),
        unsignedTxUr: unsignedTxUr,
      );

  String _requestId() {
    final random = Random.secure();
    return List<int>.generate(16, (_) => random.nextInt(256))
        .map((byte) => byte.toRadixString(16).padLeft(2, "0"))
        .join();
  }
}
