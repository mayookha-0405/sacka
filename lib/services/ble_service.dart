// Service responsible for Bluetooth handshake between lender and borrower
// Ensures both devices are nearby before confirming item exchange
// Uses nearby_connections package for Bluetooth communication

import 'package:nearby_connections/nearby_connections.dart';

class BleService {
  final Strategy strategy = Strategy.P2P_CLUSTER;

  // Unique device/user ID
  final String userId = 'user_${DateTime.now().millisecondsSinceEpoch}';

  /// Start advertising so other devices can discover this device
  Future<void> startAdvertising() async {
    try {
      await Nearby().askLocationPermission();
      await Nearby().askBluetoothPermission();

      await Nearby().startAdvertising(
        userId,
        strategy,
        onConnectionInitiated: (String id, ConnectionInfo info) {
          // Accept incoming connection
          Nearby().acceptConnection(
            id,
            onPayLoadRecieved: (String endpointId, Payload payload) {
              _handlePayload(endpointId, payload);
            },
          );
        },
        onConnectionResult: (String id, Status status) {
          if (status == Status.CONNECTED) {
            print("BLE connection established with $id");
          }
        },
        onDisconnected: (String id) {
          print("Device disconnected: $id");
        },
      );
    } catch (e) {
      print("Error starting advertising: $e");
    }
  }

  /// Start discovering nearby devices
  Future<void> startDiscovery() async {
    try {
      await Nearby().askLocationPermission();
      await Nearby().askBluetoothPermission();

      await Nearby().startDiscovery(
        userId,
        strategy,
        onEndpointFound: (String id, String name, String serviceId) {
          print("Found endpoint: $id");

          // Request connection with discovered device
          Nearby().requestConnection(
            userId,
            id,
            onConnectionInitiated: (String endpointId, ConnectionInfo info) {
              Nearby().acceptConnection(
                endpointId,
                onPayLoadRecieved: (String endpointId, Payload payload) {
                  _handlePayload(endpointId, payload);
                },
              );
            },
            onConnectionResult: (String endpointId, Status status) {
              if (status == Status.CONNECTED) {
                print("Connected to device: $endpointId");
              }
            },
            onDisconnected: (String endpointId) {
              print("Disconnected from device: $endpointId");
            },
          );
        },
        onEndpointLost: (String id) {
          print("Lost endpoint: $id");
        },
      );
    } catch (e) {
      print("Error starting discovery: $e");
    }
  }

  /// Handle received payload messages
  void _handlePayload(String endpointId, Payload payload) {
    if (payload.type == PayloadType.BYTES) {
      final message = String.fromCharCodes(payload.bytes!);

      if (message == "HANDSHAKE_CONFIRMED") {
        print("Handshake confirmed between devices.");
      }
    }
  }

  /// Send handshake confirmation to connected device
  Future<void> sendHandshakeConfirmation(String endpointId) async {
    try {
      final payload = Payload.fromBytes(
        "HANDSHAKE_CONFIRMED".codeUnits,
      );

      await Nearby().sendPayload(endpointId, payload);
      print("Handshake confirmation sent to $endpointId");
    } catch (e) {
      print("Error sending handshake payload: $e");
    }
  }

  /// Stop advertising, discovery, and all connections
  Future<void> stopAllConnections() async {
    try {
      await Nearby().stopAdvertising();
      await Nearby().stopDiscovery();
      await Nearby().stopAllEndpoints();
      print("All BLE connections stopped");
    } catch (e) {
      print("Error stopping BLE services: $e");
    }
  }
}