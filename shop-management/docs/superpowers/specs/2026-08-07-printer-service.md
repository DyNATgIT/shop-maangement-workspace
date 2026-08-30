# PrinterService Design

**Date**: 2026-08-07

## Abstract Interface

```dart
abstract class PrinterService {
  Future<bool> printReceipt(String text);
  Future<bool> saveAsImage(String text, String filename);
  Future<List<PrinterDevice>> getAvailablePrinters();
  Future<void> setDefaultPrinter(PrinterDevice device);
  Future<PrinterDevice?> getLastUsedPrinter();
}
```

## Platform Behavior

- **Android**: Primary = USB printing using `flutter_usb_printer`
- **iOS**: Primary = Image/PDF export + share sheet
- **Fallback (both)**: Always support image export

## Key Classes

- `PrinterDevice` (vendorId, productId, name)
- `PrintJob` (receiptText, status, timestamp, error)
- `PrinterServiceImpl` (implements PrinterService)

## Error Handling

- Clear messages
- Step-by-step guidance on failure
- Graceful fallback to image export

This module is designed to be testable and extensible.