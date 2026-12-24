import Cocoa
import FlutterMacOS
import ImageCaptureCore
import WebKit

class MainFlutterWindow: NSWindow {
  private var scannerBridge: ScannerBridge?

  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)
    self.title = "CSC SmartDesk"
    self.contentMinSize = NSSize(width: 1024, height: 680)
    self.setContentSize(NSSize(width: 1280, height: 800))
    self.center()

    RegisterGeneratedPlugins(registry: flutterViewController)
    scannerBridge = ScannerBridge(messenger: flutterViewController.engine.binaryMessenger)

    super.awakeFromNib()
  }

  /// Flutter's menu bar replaces the standard Edit menu, whose key
  /// equivalents are how WKWebView receives copy, paste and the rest. When a
  /// Smart Browser page has keyboard focus, send those actions to it here
  /// (the window sees key equivalents before the menu). Flutter's own text
  /// fields handle these keys themselves and are not affected.
  override func performKeyEquivalent(with event: NSEvent) -> Bool {
    if let action = Self.editAction(for: event), webViewHasFocus() {
      return NSApp.sendAction(action, to: nil, from: self)
    }
    return super.performKeyEquivalent(with: event)
  }

  private static func editAction(for event: NSEvent) -> Selector? {
    let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask).subtracting([.capsLock, .numericPad, .function])
    guard let key = event.charactersIgnoringModifiers?.lowercased() else { return nil }
    switch (flags, key) {
    case ([.command], "c"): return #selector(NSText.copy(_:))
    case ([.command], "v"): return #selector(NSText.paste(_:))
    case ([.command], "x"): return #selector(NSText.cut(_:))
    case ([.command], "a"): return #selector(NSText.selectAll(_:))
    case ([.command], "z"): return Selector(("undo:"))
    case ([.command, .shift], "z"): return Selector(("redo:"))
    default: return nil
    }
  }

  private func webViewHasFocus() -> Bool {
    var view = firstResponder as? NSView
    while let v = view {
      if v is WKWebView { return true }
      view = v.superview
    }
    return false
  }
}

/// Direct scanner access through Apple's ImageCaptureCore, exposed to Dart
/// on the "cscsmartdesk/scanner" channel.
///
/// listDevices → [{id, name}]
/// scan {id, source: flatbed|feeder, mode: color|grayscale|text, dpi, dir} → [file paths]
final class ScannerBridge: NSObject, ICDeviceBrowserDelegate, ICScannerDeviceDelegate {
  private let channel: FlutterMethodChannel
  private let browser = ICDeviceBrowser()
  private var scanners: [ICScannerDevice] = []
  private var browsing = false

  private var device: ICScannerDevice?
  private var pending: FlutterResult?
  private var files: [String] = []
  private var args: [String: Any] = [:]

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "cscsmartdesk/scanner", binaryMessenger: messenger)
    super.init()
    browser.delegate = self
    browser.browsedDeviceTypeMask = ICDeviceTypeMask(
      rawValue: ICDeviceTypeMask.scanner.rawValue
        | ICDeviceLocationTypeMask.local.rawValue
        | ICDeviceLocationTypeMask.shared.rawValue
        | ICDeviceLocationTypeMask.bonjour.rawValue)!  // imported C enum: accepts combined masks
    channel.setMethodCallHandler { [weak self] call, result in self?.handle(call, result) }
  }

  private func handle(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    switch call.method {
    case "listDevices":
      if !browsing {
        browsing = true
        browser.start()
      }
      // Devices arrive asynchronously; give discovery a moment.
      DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
        guard let self else { return }
        result(self.scanners.map { ["id": $0.uuidString ?? $0.name ?? "", "name": $0.name ?? "Scanner"] })
      }
    case "scan":
      guard pending == nil else {
        result(FlutterError(code: "busy", message: "A scan is already running", details: nil))
        return
      }
      args = call.arguments as? [String: Any] ?? [:]
      let id = args["id"] as? String
      guard let scanner = scanners.first(where: { ($0.uuidString ?? $0.name) == id }) ?? scanners.first else {
        result(FlutterError(code: "no_scanner", message: "No scanner found", details: nil))
        return
      }
      pending = result
      files = []
      device = scanner
      scanner.delegate = self
      scanner.requestOpenSession()
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func finish(error: String? = nil) {
    guard let result = pending else { return }
    pending = nil
    if let error, files.isEmpty {
      result(FlutterError(code: "scan_failed", message: error, details: nil))
    } else {
      result(files)
    }
    device?.requestCloseSession()
  }

  // MARK: ICDeviceBrowserDelegate

  func deviceBrowser(_ browser: ICDeviceBrowser, didAdd device: ICDevice, moreComing: Bool) {
    if let scanner = device as? ICScannerDevice, !scanners.contains(scanner) { scanners.append(scanner) }
  }

  func deviceBrowser(_ browser: ICDeviceBrowser, didRemove device: ICDevice, moreGoing: Bool) {
    scanners.removeAll { $0 == device }
    if device == self.device { finish(error: "The scanner was disconnected") }
  }

  // MARK: ICDeviceDelegate

  func device(_ device: ICDevice, didOpenSessionWithError error: (any Error)?) {
    if let error { return finish(error: error.localizedDescription) }
    guard let scanner = device as? ICScannerDevice else { return finish(error: "Not a scanner") }
    let feeder = (args["source"] as? String) == "feeder"
    let wanted: ICScannerFunctionalUnitType = feeder ? .documentFeeder : .flatbed
    let available = scanner.availableFunctionalUnitTypes.map { $0.uintValue }
    if !available.isEmpty && !available.contains(wanted.rawValue) {
      return finish(error: feeder ? "This scanner has no document feeder" : "This scanner has no flatbed")
    }
    scanner.requestSelect(wanted)
  }

  func device(_ device: ICDevice, didCloseSessionWithError error: (any Error)?) {}

  func didRemove(_ device: ICDevice) {
    if device == self.device { finish(error: "The scanner was disconnected") }
  }

  // MARK: ICScannerDeviceDelegate

  func scannerDevice(_ scanner: ICScannerDevice, didSelect functionalUnit: ICScannerFunctionalUnit, error: (any Error)?) {
    if let error { return finish(error: error.localizedDescription) }
    let dpi = (args["dpi"] as? Int) ?? 300
    // Closest supported resolution.
    let supported = Array(functionalUnit.supportedResolutions)
    if let best = supported.min(by: { abs($0 - dpi) < abs($1 - dpi) }) {
      functionalUnit.resolution = best
    }
    switch args["mode"] as? String {
    case "grayscale", "text":
      functionalUnit.pixelDataType = .gray
      functionalUnit.bitDepth = .depth8Bits
    default:
      functionalUnit.pixelDataType = .RGB
      functionalUnit.bitDepth = .depth8Bits
    }
    functionalUnit.scanArea = NSRect(origin: .zero, size: functionalUnit.physicalSize)

    scanner.transferMode = .fileBased
    scanner.downloadsDirectory = URL(fileURLWithPath: (args["dir"] as? String) ?? NSTemporaryDirectory())
    scanner.documentName = "scan_\(Int(Date().timeIntervalSince1970))"
    scanner.documentUTI = "public.jpeg"
    scanner.requestScan()
  }

  func scannerDevice(_ scanner: ICScannerDevice, didScanTo url: URL) {
    files.append(url.path)
  }

  func scannerDevice(_ scanner: ICScannerDevice, didCompleteScanWithError error: (any Error)?) {
    finish(error: error?.localizedDescription)
  }
}
