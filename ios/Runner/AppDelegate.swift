import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var fileArchiveChannel: FlutterMethodChannel?
  private var directoryPicker: ArchiveDirectoryPicker?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let channel = FlutterMethodChannel(
      name: "app.tomyself/file_archive",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    channel.setMethodCallHandler { [weak self] call, result in
      switch call.method {
      case "writeDocuments":
        FileArchiveWriter.write(arguments: call.arguments, result: result)
      case "chooseDirectory":
        guard let self, directoryPicker == nil else {
          result(
            FlutterError(
              code: "picker_active",
              message: "A folder picker is already open.",
              details: nil
            )
          )
          return
        }
        let picker = ArchiveDirectoryPicker(result: result)
        picker.onFinish = { [weak self] in self?.directoryPicker = nil }
        directoryPicker = picker
        picker.present()
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    fileArchiveChannel = channel
  }
}

private final class ArchiveDirectoryPicker: NSObject, UIDocumentPickerDelegate {
  private let result: FlutterResult
  private var completed = false
  var onFinish: (() -> Void)?

  init(result: @escaping FlutterResult) {
    self.result = result
  }

  func present() {
    guard let viewController = Self.topViewController() else {
      finish(
        FlutterError(
          code: "picker_unavailable",
          message: "The Files picker could not be opened.",
          details: nil
        )
      )
      return
    }
    let picker = UIDocumentPickerViewController(
      documentTypes: ["public.folder"],
      in: .open
    )
    picker.delegate = self
    picker.allowsMultipleSelection = false
    viewController.present(picker, animated: true)
  }

  func documentPicker(
    _ controller: UIDocumentPickerViewController,
    didPickDocumentsAt urls: [URL]
  ) {
    guard let url = urls.first else {
      finish(false)
      return
    }
    let accessing = url.startAccessingSecurityScopedResource()
    defer {
      if accessing { url.stopAccessingSecurityScopedResource() }
    }
    do {
      try FileArchiveWriter.saveDirectory(url)
      finish(true)
    } catch {
      finish(
        FlutterError(
          code: "folder_access_failed",
          message: error.localizedDescription,
          details: nil
        )
      )
    }
  }

  func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
    finish(false)
  }

  private func finish(_ value: Any?) {
    guard !completed else { return }
    completed = true
    result(value)
    onFinish?()
  }

  private static func topViewController() -> UIViewController? {
    let root = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .flatMap(\.windows)
      .first(where: \.isKeyWindow)?
      .rootViewController
    var current = root
    while let presented = current?.presentedViewController {
      current = presented
    }
    return current
  }
}

private enum FileArchiveWriter {
  private static let bookmarkKey = "ToMyselfArchiveDirectoryBookmark"

  private struct Destination {
    let rootURL: URL
    let location: String
    let displayPath: String
    let securityScopedURL: URL?
    let shouldStopAccessing: Bool
  }

  static func saveDirectory(_ url: URL) throws {
    let bookmark = try url.bookmarkData(
      options: .minimalBookmark,
      includingResourceValuesForKeys: [.localizedNameKey],
      relativeTo: nil
    )
    UserDefaults.standard.set(bookmark, forKey: bookmarkKey)
  }

  static func write(arguments: Any?, result: @escaping FlutterResult) {
    guard
      let arguments = arguments as? [String: Any],
      let documents = arguments["documents"] as? [[String: Any]]
    else {
      result(
        FlutterError(
          code: "invalid_archive",
          message: "The archive request was invalid.",
          details: nil
        )
      )
      return
    }

    DispatchQueue.global(qos: .utility).async {
      do {
        let destination = try destination()
        defer {
          if destination.shouldStopAccessing {
            destination.securityScopedURL?.stopAccessingSecurityScopedResource()
          }
        }
        try FileManager.default.createDirectory(
          at: destination.rootURL.appendingPathComponent("Letters", isDirectory: true),
          withIntermediateDirectories: true
        )
        for document in documents {
          try write(document: document, to: destination.rootURL)
        }
        DispatchQueue.main.async {
          result([
            "location": destination.location,
            "displayPath": destination.displayPath,
            "documentCount": documents.count,
          ])
        }
      } catch {
        DispatchQueue.main.async {
          result(
            FlutterError(
              code: "file_archive_failed",
              message: error.localizedDescription,
              details: nil
            )
          )
        }
      }
    }
  }

  private static func destination() throws -> Destination {
    let fileManager = FileManager.default
    if let bookmark = UserDefaults.standard.data(forKey: bookmarkKey) {
      var stale = false
      let url = try URL(
        resolvingBookmarkData: bookmark,
        options: [],
        relativeTo: nil,
        bookmarkDataIsStale: &stale
      )
      let accessing = url.startAccessingSecurityScopedResource()
      guard accessing else {
        throw CocoaError(.fileReadNoPermission)
      }
      if stale {
        try saveDirectory(url)
      }
      let name =
        (try? url.resourceValues(forKeys: [.localizedNameKey]).localizedName)
        ?? url.lastPathComponent
      let isICloud = fileManager.isUbiquitousItem(at: url)
      return Destination(
        rootURL: url,
        location: isICloud ? "icloud" : "selected",
        displayPath: isICloud
          ? "iCloud Drive/\(name)/Letters"
          : "文件/\(name)/Letters",
        securityScopedURL: url,
        shouldStopAccessing: true
      )
    }

    guard
      let documentsURL = fileManager.urls(
        for: .documentDirectory,
        in: .userDomainMask
      ).first
    else {
      throw CocoaError(.fileNoSuchFile)
    }
    return Destination(
      rootURL: documentsURL,
      location: "local",
      displayPath: "我的 iPhone/ToMyself/Letters",
      securityScopedURL: nil,
      shouldStopAccessing: false
    )
  }

  private static func write(document: [String: Any], to rootURL: URL) throws {
    guard
      let relativePath = document["relativePath"] as? String,
      let contents = document["contents"] as? String
    else {
      throw CocoaError(.fileWriteUnknown)
    }

    let components = relativePath.split(separator: "/").map(String.init)
    guard
      !components.isEmpty,
      !components.contains(".."),
      !relativePath.hasPrefix("/")
    else {
      throw CocoaError(.fileWriteInvalidFileName)
    }

    let fileURL = components.reduce(rootURL) { partialURL, component in
      partialURL.appendingPathComponent(component)
    }
    try FileManager.default.createDirectory(
      at: fileURL.deletingLastPathComponent(),
      withIntermediateDirectories: true
    )

    guard let data = contents.data(using: .utf8) else {
      throw CocoaError(.fileWriteInapplicableStringEncoding)
    }
    if let existing = try? Data(contentsOf: fileURL), existing == data {
      return
    }

    let coordinator = NSFileCoordinator(filePresenter: nil)
    var coordinationError: NSError?
    var writeError: Error?
    coordinator.coordinate(
      writingItemAt: fileURL,
      options: .forReplacing,
      error: &coordinationError
    ) { coordinatedURL in
      do {
        try data.write(to: coordinatedURL, options: .atomic)
      } catch {
        writeError = error
      }
    }
    if let coordinationError {
      throw coordinationError
    }
    if let writeError {
      throw writeError
    }
  }
}
