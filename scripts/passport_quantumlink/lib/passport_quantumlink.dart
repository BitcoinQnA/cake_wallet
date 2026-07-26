import "package:flutter/services.dart";

class PassportQuantumLinkStatus {
  const PassportQuantumLinkStatus({
    required this.available,
    required this.paired,
    required this.connected,
    required this.state,
    this.deviceName,
    this.deviceAddress,
  });

  factory PassportQuantumLinkStatus.fromMap(Map<dynamic, dynamic> map) => PassportQuantumLinkStatus(
    available: map["available"] == true,
    paired: map["paired"] == true,
    connected: map["connected"] == true,
    state: map["state"] as String? ?? "unavailable",
    deviceName: map["deviceName"] as String?,
    deviceAddress: map["deviceAddress"] as String?,
  );

  final bool available;
  final bool paired;
  final bool connected;
  final String state;
  final String? deviceName;
  final String? deviceAddress;
}

class PassportMoneroWatchCredentials {
  const PassportMoneroWatchCredentials({
    required this.watchKey,
    required this.address,
    this.restoreHeight,
  });

  factory PassportMoneroWatchCredentials.fromMap(Map<dynamic, dynamic> map) =>
      PassportMoneroWatchCredentials(
        watchKey: map["watchKey"] as String,
        address: map["address"] as String,
        restoreHeight: (map["restoreHeight"] as num?)?.toInt(),
      );

  final String watchKey;
  final String address;
  final int? restoreHeight;
}

class PassportQuantumLink {
  PassportQuantumLink._();

  static const MethodChannel _channel = MethodChannel("foundation.devices/passport_quantumlink");

  static Future<bool> isAvailable() async =>
      await _channel.invokeMethod<bool>("isAvailable") ?? false;

  static Future<PassportQuantumLinkStatus> getStatus() async {
    final status = await _channel.invokeMapMethod<dynamic, dynamic>("getStatus");
    return PassportQuantumLinkStatus.fromMap(status ?? <String, dynamic>{});
  }

  static Future<String> getIdentityXid() async =>
      await _channel.invokeMethod<String>("getIdentityXid") ?? "";

  static Future<String> getDiagnostics() async =>
      await _channel.invokeMethod<String>("getDiagnostics") ?? "";

  static Future<void> connect(String deviceAddress) =>
      _channel.invokeMethod<void>("connect", deviceAddress);

  static Future<void> reconnect() => _channel.invokeMethod<void>("reconnect");

  static Future<String> pair({required String primeXidBase64, required String phoneName}) async =>
      await _channel.invokeMethod<String>("pair", <String, Object?>{
        "primeXidBase64": primeXidBase64,
        "phoneName": phoneName,
      }) ??
      "Passport Prime";

  static Future<void> disconnect() => _channel.invokeMethod<void>("disconnect");

  static Future<void> unpair() => _channel.invokeMethod<void>("unpair");

  static Future<void> forget() => _channel.invokeMethod<void>("forget");

  static Future<PassportMoneroWatchCredentials> getMoneroWatchCredentials({
    required String requestId,
  }) async {
    final response = await _channel.invokeMapMethod<dynamic, dynamic>(
      "getMoneroWatchCredentials",
      requestId,
    );
    return PassportMoneroWatchCredentials.fromMap(response ?? <String, dynamic>{});
  }

  static Future<String> syncMoneroKeyImages({
    required String requestId,
    required String outputsUr,
  }) async =>
      await _channel.invokeMethod<String>("syncMoneroKeyImages", <String, Object?>{
        "requestId": requestId,
        "outputsUr": outputsUr,
      }) ??
      "";

  static Future<String> signMoneroTransaction({
    required String requestId,
    required String unsignedTxUr,
  }) async =>
      await _channel.invokeMethod<String>("signMoneroTransaction", <String, Object?>{
        "requestId": requestId,
        "unsignedTxUr": unsignedTxUr,
      }) ??
      "";

  static Future<void> cancel(String requestId) => _channel.invokeMethod<void>("cancel", requestId);
}
