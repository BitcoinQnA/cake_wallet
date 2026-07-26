# Passport Prime QuantumLink Monero Integration

This branch adds the Cake Wallet side of Passport Prime support as a Monero-only
Android hardware wallet.

## Current Shape

- Passport Prime is exposed as a hardware wallet manufacturer in Cake's existing
  connect-device flow.
- The connection type is Android BLE only.
- Cake can pair, disconnect, reconnect, unpair, and forget Passport Prime.
- Monero watch-wallet restore, key-image sync, and transaction signing all use
  request/response messages over QuantumLink.
- The Android bridge is adapted from the Passport Tether WDK QuantumLink module:
  - persistent phone QuantumLink identity
  - Passport identity UR scan
  - BLE connect, bond, notify, write, heartbeat, pair, unpair
  - auto-reconnect before Monero requests when a paired Prime is available
  - local pending-request cleanup on disconnect, cancel, timeout, or peer reject
- Monero uses Cake's existing CupCake/offline-wallet artifacts over Bluetooth:
  - watch wallet restore asks Prime for address, private view key, and restore height
  - key-image sync sends Cake's newline-delimited `xmr-output` UR frames to Prime
  - Prime returns newline-delimited `xmr-keyimage` UR frames for Cake to import
  - transaction signing sends Cake's newline-delimited `xmr-txunsigned` UR frames
  - Prime returns newline-delimited `xmr-txsigned` UR frames for Cake to import and broadcast

The important design decision is that Passport Prime mimics CupCake over
QuantumLink rather than implementing Cake's Trezor JSON signing protocol. This
lets Prime reuse the Monero wallet2 signer and key-image logic already proven in
the QR app.

## Shared Protocol Additions

The branch vendors a Foundation API copy into the QuantumLink plugin and adds
append-only Monero WDK messages:

- `WdkMoneroWatchCredentialsRequest`
  - `protocol_version: u8`
  - `request_id: Vec<u8>`
- `WdkMoneroWatchCredentialsResponse`
  - `protocol_version: u8`
  - `request_id: Vec<u8>`
  - `address: String`
  - `watch_key: String`
  - `restore_height: Option<u64>`
- `WdkMoneroKeyImageSyncRequest`
  - `protocol_version: u8`
  - `request_id: Vec<u8>`
  - `outputs_ur: String`
- `WdkMoneroKeyImageSyncResponse`
  - `protocol_version: u8`
  - `request_id: Vec<u8>`
  - `key_images_ur: String`
- `WdkMoneroSignTransactionRequest`
  - `protocol_version: u8`
  - `request_id: Vec<u8>`
  - `unsigned_tx_ur: String`
- `WdkMoneroSignTransactionResponse`
  - `protocol_version: u8`
  - `request_id: Vec<u8>`
  - `signed_tx_ur: String`

## Cake Flow

1. The user chooses Passport Prime from Cake's hardware wallet flow.
2. Cake pairs to the Prime over QuantumLink BLE.
3. Cake requests Monero watch credentials and restores a watch-only wallet.
4. Before sending, Cake checks whether outputs/key images need sync.
5. If needed, Cake exports `Outputs (all)` as CupCake `xmr-output` UR text and
   sends it over QuantumLink.
6. Cake imports Prime's `xmr-keyimage` UR response.
7. Cake builds the pending transaction as usual.
8. For Passport, Cake asks wallet2 for the offline `xmr-txunsigned` UR text,
   sends it over QuantumLink, imports Prime's `xmr-txsigned` UR response, and
   broadcasts.

## KeyOS Flow

The matching KeyOS branch extends `os/quantum-link` with Monero subscriptions
and response publishers. `apps/gui-app-cake-signer` subscribes to those requests
on launch:

- watch credentials come from the currently selected active Prime wallet
- key-image sync decodes the incoming `xmr-output` UR, matches it against active
  Prime wallets, computes key images, and returns `xmr-keyimage` UR text
- signing decodes the incoming `xmr-txunsigned` UR, matches it against active
  Prime wallets, signs the wallet2 unsigned transaction set, and returns
  `xmr-txsigned` UR text

If Prime cannot parse or match a request, it returns `WdkRequestRejected` so the
phone does not sit on a long timeout.

Cake can also send `WdkRequestCancelled` when the user leaves or replaces an
in-flight request. Prime subscribes to that cancellation and suppresses stale
worker responses instead of publishing a late key-image or signed-transaction
reply.

## Validation

Local validation run for this branch:

- `dart analyze` inside `scripts/passport_quantumlink`
- focused `flutter analyze --no-pub --no-fatal-infos` over the Passport/Cake
  integration files
- `cargo test --manifest-path scripts/passport_quantumlink/native/Cargo.toml`
- `cargo clippy --manifest-path scripts/passport_quantumlink/native/Cargo.toml --all-targets -- -D warnings`
- Android debug APK build with `/Users/admin/Documents/AI/flutter-3.41.9/bin/flutter build apk --debug`

Built APK:

- `build/app/outputs/flutter-apk/app-debug.apk`
- SHA-256: `5caff2edb10ad562fb87a5accf00f943f9a1e970b325c3c13c47c9c7aa2cba3e`

## Upstreaming Notes

Keep Cake changes small and reviewable:

- no new Monero transaction format
- no direct KeyOS or signer logic inside Cake's Monero wallet code
- Passport is treated as a Monero hardware wallet transport
- Foundation-specific BLE/GSTP details stay behind `passport_quantumlink`
