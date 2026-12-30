import Foundation
import Orion
import UIKit
import ObjectiveC.runtime

// 9.2.10 exports provideStateObservable on Player_CommonImpl's service;
// addPlayerObserver: and seekTo: belong to the returned SPTEsperantoPlayer.
// Register once per player, not once per process: login can replace it.
@objc final class EeveeKaraokeObserver: NSObject {
    private static let lock = NSLock()
    private static var current: EeveeKaraokeObserver?
    private weak var observable: AnyObject?
    private let supportsPodcasts = EeveeSpotify.isSpotify91OrNewer

    static func attach(to player: AnyObject, register: (EeveeKaraokeObserver) -> Void) {
        lock.lock()
        let previous = current
        if previous?.observable === player {
            lock.unlock()
            return
        }
        let observer = EeveeKaraokeObserver()
        observer.observable = player
        current = observer
        lock.unlock()

        // Spotify may synchronously emit a state during registration.
        let remove = NSSelectorFromString("removePlayerObserver:")
        if let previous, let old = previous.observable, old.responds(to: remove) {
            _ = old.perform(remove, with: previous)
        }
        register(observer)
    }

    private func update(_ state: AnyObject, player: AnyObject?) {
        Self.lock.lock()
        let active = Self.current === self
        Self.lock.unlock()
        guard active else { return }
        KaraokePlaybackTracker.shared.processStateChange(state: state)
        if supportsPodcasts, let player {
            SponsorBlockSkipper.shared.processStateChange(player: player, state: state)
        }
        DispatchQueue.main.async { KaraokeGestureTrigger.shared.attachIfNeeded() }
    }

    @objc func didChangeState(_ newState: AnyObject) {
        update(newState, player: observable)
    }

    @objc func player(_ player: AnyObject, stateDidChange newState: AnyObject) {
        update(newState, player: player)
    }

    @objc func player(_ player: AnyObject, stateDidChange newState: AnyObject, fromState oldState: AnyObject) {
        update(newState, player: player)
    }

    @objc func player(_ player: AnyObject, didEncounterError error: AnyObject) {}
    @objc func player(_ player: AnyObject, didMoveToRelativeTrack relativeIndex: Int) {}
    @objc func player(_ player: AnyObject, queueDidChange queue: AnyObject) {}
}

struct KaraokeGroup: HookGroup {}
struct KaraokeLegacyGroup: HookGroup {}

class KaraokePlayerServiceObserverHook: ClassHook<NSObject> {
    typealias Group = KaraokeLegacyGroup
    static var targetName: String {
        let legacy = "SPTPlayerServiceImplementation"
        return NSClassFromString(legacy) != nil ? legacy : "_TtC17Player_CommonImpl30SPTPlayerServiceImplementation"
    }

    func addPlayerObserver(_ observer: AnyObject) {
        orig.addPlayerObserver(observer)
        EeveeKaraokeObserver.attach(to: target) { orig.addPlayerObserver($0) }
    }
}

class KaraokeStateObservableProbeHook: ClassHook<NSObject> {
    typealias Group = KaraokeGroup
    static var targetName: String { KaraokePlayerServiceObserverHook.targetName }

    func provideStateObservable() -> AnyObject {
        let observable = orig.provideStateObservable()
        let add = NSSelectorFromString("addPlayerObserver:")
        guard observable.responds(to: add) else { return observable }
        EeveeKaraokeObserver.attach(to: observable) { observer in
            karaokeDumpClassMethods("stateObservable", of: observable)
            _ = observable.perform(add, with: observer)
        }
        return observable
    }
}

func activateKaraokeHooks() {
    if let service = NSClassFromString(KaraokePlayerServiceObserverHook.targetName) {
        if class_getInstanceMethod(service, NSSelectorFromString("provideStateObservable")) != nil {
            KaraokeGroup().activate()
        } else if class_getInstanceMethod(service, NSSelectorFromString("addPlayerObserver:")) != nil {
            KaraokeLegacyGroup().activate()
        }
        karaokeDumpClassMethods("PlayerService", ofClass: service)
    }

    if #available(iOS 15.0, *) {
        _ = KaraokeButtonOverlay.shared
    }
}
