import 'package:nfc_manager/nfc_manager.dart';
import 'package:nfc_manager/platform_tags.dart';
import '../../utils/logger.dart';

/// Service to handle NFC operations
class NfcService {
  /// Check if NFC is available on the device
  Future<bool> isAvailable() async {
    try {
      return await NfcManager.instance.isAvailable();
    } catch (e) {
      AppLogger.error('Error checking NFC availability', e);
      return false;
    }
  }

  /// Start NFC session to read tags
  /// Returns the NFC data as a string
  Future<String?> startSession({
    required Function(String) onTagDetected,
    required Function(String) onError,
  }) async {
    try {
      AppLogger.info('Starting NFC session');

      await NfcManager.instance.startSession(
        onDiscovered: (NfcTag tag) async {
          try {
            AppLogger.info('NFC tag discovered');
            
            // Try to read NDEF data
            final ndef = Ndef.from(tag);
            if (ndef != null && ndef.cachedMessage != null) {
              final message = ndef.cachedMessage!;
              final records = message.records;
              
              AppLogger.info('NDEF records found: ${records.length}');
              
              for (var record in records) {
                final payload = String.fromCharCodes(record.payload);
                AppLogger.info('NDEF Payload: $payload');
                onTagDetected(payload);
              }
            }
            
            // Try to read NfcA data (generic)
            final nfcA = NfcA.from(tag);
            if (nfcA != null) {
              AppLogger.info('NfcA tag detected: ${nfcA.identifier}');
              final id = nfcA.identifier.map((e) => e.toRadixString(16).padLeft(2, '0')).join(':');
              onTagDetected('NFC ID: $id');
            }
            
            // Try to read NfcB data
            final nfcB = NfcB.from(tag);
            if (nfcB != null) {
              AppLogger.info('NfcB tag detected: ${nfcB.identifier}');
              final id = nfcB.identifier.map((e) => e.toRadixString(16).padLeft(2, '0')).join(':');
              onTagDetected('NFC ID: $id');
            }
            
            // Try to read ISO15693 data
            final iso15693 = Iso15693.from(tag);
            if (iso15693 != null) {
              AppLogger.info('ISO15693 tag detected: ${iso15693.identifier}');
              final id = iso15693.identifier.map((e) => e.toRadixString(16).padLeft(2, '0')).join(':');
              onTagDetected('NFC ID: $id');
            }
            
            // Try to read MiFare data
            final miFare = MiFare.from(tag);
            if (miFare != null) {
              AppLogger.info('MiFare tag detected: ${miFare.identifier}');
              final id = miFare.identifier.map((e) => e.toRadixString(16).padLeft(2, '0')).join(':');
              onTagDetected('NFC ID: $id');
            }
            
            // Stop session after reading
            await NfcManager.instance.stopSession();
          } catch (e) {
            AppLogger.error('Error processing NFC tag', e);
            onError(e.toString());
            await NfcManager.instance.stopSession(errorMessage: e.toString());
          }
        },
      );
    } catch (e) {
      AppLogger.error('Error starting NFC session', e);
      onError(e.toString());
      return null;
    }
    return null;
  }

  /// Stop NFC session
  Future<void> stopSession({String? message, String? errorMessage}) async {
    try {
      await NfcManager.instance.stopSession(
        alertMessage: message,
        errorMessage: errorMessage,
      );
      AppLogger.info('NFC session stopped');
    } catch (e) {
      AppLogger.error('Error stopping NFC session', e);
    }
  }

  /// Write NDEF data to NFC tag
  Future<bool> writeNdefTag(String text) async {
    try {
      bool writeSuccessful = false;
      
      await NfcManager.instance.startSession(
        onDiscovered: (NfcTag tag) async {
          try {
            final ndef = Ndef.from(tag);
            
            if (ndef == null) {
              AppLogger.error('Tag is not NDEF compatible');
              await NfcManager.instance.stopSession(
                errorMessage: 'Tag is not NDEF compatible',
              );
              return;
            }
            
            if (!ndef.isWritable) {
              AppLogger.error('Tag is not writable');
              await NfcManager.instance.stopSession(
                errorMessage: 'Tag is not writable',
              );
              return;
            }
            
            // Create NDEF message
            final ndefMessage = NdefMessage([
              NdefRecord.createText(text),
            ]);
            
            // Write to tag
            await ndef.write(ndefMessage);
            writeSuccessful = true;
            
            AppLogger.info('Successfully wrote to NFC tag');
            await NfcManager.instance.stopSession(
              alertMessage: 'Write successful!',
            );
          } catch (e) {
            AppLogger.error('Error writing to NFC tag', e);
            await NfcManager.instance.stopSession(
              errorMessage: e.toString(),
            );
          }
        },
      );
      
      return writeSuccessful;
    } catch (e) {
      AppLogger.error('Error in writeNdefTag', e);
      return false;
    }
  }

  /// Get tag information
  Future<Map<String, dynamic>?> getTagInfo(NfcTag tag) async {
    final Map<String, dynamic> info = {};
    
    try {
      // Check for NDEF
      final ndef = Ndef.from(tag);
      if (ndef != null) {
        info['type'] = 'NDEF';
        info['isWritable'] = ndef.isWritable;
        info['maxSize'] = ndef.maxSize;
        info['cachedMessage'] = ndef.cachedMessage?.records.length ?? 0;
      }
      
      // Check for NfcA
      final nfcA = NfcA.from(tag);
      if (nfcA != null) {
        info['technology'] = 'NfcA';
        info['identifier'] = nfcA.identifier.map((e) => e.toRadixString(16).padLeft(2, '0')).join(':');
        info['atqa'] = nfcA.atqa;
        info['sak'] = nfcA.sak;
      }
      
      // Check for NfcB
      final nfcB = NfcB.from(tag);
      if (nfcB != null) {
        info['technology'] = 'NfcB';
        info['identifier'] = nfcB.identifier.map((e) => e.toRadixString(16).padLeft(2, '0')).join(':');
      }
      
      // Check for ISO15693
      final iso15693 = Iso15693.from(tag);
      if (iso15693 != null) {
        info['technology'] = 'ISO15693';
        info['identifier'] = iso15693.identifier.map((e) => e.toRadixString(16).padLeft(2, '0')).join(':');
      }
      
      // Check for MiFare
      final miFare = MiFare.from(tag);
      if (miFare != null) {
        info['technology'] = 'MiFare';
        info['identifier'] = miFare.identifier.map((e) => e.toRadixString(16).padLeft(2, '0')).join(':');
      }
      
      return info;
    } catch (e) {
      AppLogger.error('Error getting tag info', e);
      return null;
    }
  }
}
