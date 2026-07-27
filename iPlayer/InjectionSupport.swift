import SwiftUI
import Combine

#if DEBUG

final class InjectionObserver: ObservableObject {
    static let shared = InjectionObserver()
    @Published var injectionNumber = 0
    let publisher = PassthroughSubject<Void, Never>()

    private init() {
        _ = Self.bootInjection
        print("💉 InjectionObserver initialized")
        NotificationCenter.default.addObserver(
            forName: NSNotification.Name("INJECTION_BUNDLE_NOTIFICATION"),
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.injectionNumber += 1
            self?.publisher.send()
            print("💉 InjectionObserver: notification received, count = \(self?.injectionNumber ?? -1)")
        }
    }

    private static let bootInjection: Void = {
        let bundlePath = "/Applications/InjectionNext.app/Contents/Resources/macOSInjection.bundle"
        print("💉 Loading bundle from: \(bundlePath)")
        guard let bundle = Bundle(path: bundlePath) else {
            print("💉 Bundle not found")
            return
        }
        guard bundle.load() else {
            print("💉 Bundle failed to load")
            return
        }
        print("💉 Bundle loaded, triggering initialization...")
        if let cls = objc_getClass("SimpleSocket") as? AnyClass {
            _ = cls.self
            print("💉 SimpleSocket initialized: \(cls)")
        } else {
            print("💉 SimpleSocket class not found")
        }
    }()
}

@propertyWrapper
struct ObserveInjection: DynamicProperty {
    @ObservedObject private var observer = InjectionObserver.shared

    init() {}

    var wrappedValue: Int {
        observer.injectionNumber
    }
}

extension View {
    func enableInjection() -> some View {
        self.onReceive(InjectionObserver.shared.publisher) { _ in
            // Force view update
        }
    }
}

#else

@propertyWrapper
struct ObserveInjection {
    init() {}
    var wrappedValue: Int { 0 }
}

extension View {
    func enableInjection() -> some View { self }
}

#endif
