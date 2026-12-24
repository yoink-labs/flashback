#if DEBUG
import AVFoundation
import SwiftUI
import UIKit

/// Screenshot fixtures: `-uiRoute <name>` renders a room screen with sample
/// players and a generated bunch, with no server and no photo library.
///
/// Routes: lobby, lobbyMix, lobbyVideos, lobbyEmpty, lobbyGuest, settings,
/// settingsEffects, lobbyChips, countdown, countdownReveal, shuffling, reveal,
/// revealLocked, revealPaused, pausedGuest, revealGreyscale, revealBlur,
/// revealFocus, revealZoom, revealPanorama, revealTall, revealFiftyFifty,
/// revealVideoBlur, results, resultsOwner, resultsSaveDenied, resultsShop,
/// podium.
///
/// App Store shots: storeLobby, storeReveal, storeZoom, storeResults,
/// storePodium show a full six-player room. `-uiPhotos <folder>` swaps the drawn
/// photos for `0.jpg`, `1.jpg`, … from a folder on the Mac (Simulator only).
@MainActor enum DebugFixtures {
    static func apply(to room: RoomStore) {
        guard let route = TipDebugLaunch.value("uiRoute") else { return }
        let now = Date().timeIntervalSince1970 * 1000
        switch route {
        case "lobby", "settings":
            room.debugLoad(lobby(now: now, mode: .photos, host: true))
            fill(room.deck, photos: 12, videos: 0)
        case "lobbyMix":
            room.debugLoad(lobby(now: now, mode: .both, host: true))
            fill(room.deck, photos: 12, videos: 0)
        case "lobbyVideos":
            room.debugLoad(lobby(now: now, mode: .both, host: true))
            fill(room.deck, photos: 12, videos: 6)
            room.deck.step = .video
        case "lobbyEmpty":
            room.debugLoad(lobby(now: now, mode: .photos, host: true, blocker: "Deal 12 photos"))
        case "lobbyGuest":
            var view = lobby(now: now, mode: .photos, host: false, blocker: "Waiting for Robo")
            view.players[1].ready = true
            room.debugLoad(view)
            fill(room.deck, photos: 12, videos: 0, swapsLeft: 0)
        case "lobbyChips", "settingsEffects":
            var view = lobby(now: now, mode: .both, host: true)
            view.settings = arcadeSettings(mode: .both)
            view.settings.effects = arcadeEffects()
            view.settings.powerups = PowerupSettings(
                fiftyFifty: FiftyFiftySettings(enabled: true, after: 3),
                shop: ShopSettings(enabled: true)
            )
            view.players[1].items = PlayerItems(fiftyFifty: 2)
            view.players[2].items = PlayerItems(doubleDown: 1, shield: 1)
            room.debugLoad(view)
            fill(room.deck, photos: 12, videos: 6)
        case "countdown":
            var view = base(now: now, phase: .countdown)
            view.phaseEndsAt = now + 2400
            view.round = RoundView(index: 3, total: 10, waiting: false)
            room.debugLoad(view)
        case "countdownReveal":
            // Milestone 5 §3: a fixed countdown whose reveal time has passed.
            // The store flips to the reveal itself, without a reveal message.
            var view = base(now: now, phase: .countdown)
            view.phaseEndsAt = now - 100
            view.round = RoundView(
                index: 4,
                total: 10,
                kind: .photo,
                revealAt: now - 400,
                yourEffect: YourEffect(kind: .blur, strength: .medium, trigger: .wrong, streak: 4),
                effect: RoundEffect(kind: .zoom, spanMs: 20_000, scale: 3, originX: 0.6, originY: 0.45)
            )
            room.debugLoad(view, media: MediaBlob(kind: .photo, bytes: photo(index: 9, size: CGSize(width: 2400, height: 600))))
        case "shuffling":
            var view = base(now: now, phase: .countdown)
            view.round = RoundView(index: 3, total: 10, waiting: true)
            room.debugLoad(view)
        case "reveal", "revealLocked", "revealPaused", "pausedGuest":
            var view = reveal(now: now, locked: route == "revealLocked")
            if route == "revealPaused" || route == "pausedGuest" {
                view.paused = true
                view.pausedRemainingMs = 12_000
            }
            if route == "pausedGuest" { view.you = YouView(id: "p2") }
            room.debugLoad(view, media: MediaBlob(kind: .photo, bytes: photo(index: 4, size: CGSize(width: 900, height: 1200))))
        case "revealGreyscale":
            var view = revealWithEffect(now: now, yourEffect: YourEffect(kind: .greyscale, trigger: .right, streak: 3))
            view.players[1].items = PlayerItems(fiftyFifty: 1)
            room.debugLoad(view, media: MediaBlob(kind: .photo, bytes: photo(index: 2, size: CGSize(width: 900, height: 1200))))
        case "revealBlur":
            var view = revealWithEffect(now: now, yourEffect: YourEffect(kind: .blur, strength: .heavy, trigger: .wrong, streak: 5))
            view.players[2].items = PlayerItems(shield: 1)
            room.debugLoad(view, media: MediaBlob(kind: .photo, bytes: photo(index: 3, size: CGSize(width: 900, height: 1200))))
        case "revealFocus":
            let effect = RoundEffect(kind: .focus, spanMs: 20_000)
            let view = revealWithEffect(now: now, effect: effect, revealAt: now - 500)
            room.debugLoad(view, media: MediaBlob(kind: .photo, bytes: photo(index: 5, size: CGSize(width: 900, height: 1200))))
        case "revealZoom":
            let effect = RoundEffect(kind: .zoom, spanMs: 20_000, scale: 3, originX: 0.35, originY: 0.45)
            let view = revealWithEffect(now: now, effect: effect, revealAt: now - 500)
            room.debugLoad(view, media: MediaBlob(kind: .photo, bytes: photo(index: 6, size: CGSize(width: 900, height: 1200))))
        case "revealPanorama", "revealTall":
            // Milestone 5 §6: an extreme shape is shown whole, with the effects
            // attached to the media's own box (not the screen). The long timer
            // keeps the zoom and the clearing blur visible in screenshots taken
            // a few seconds after launch.
            let panorama = route == "revealPanorama"
            let effect = RoundEffect(kind: .zoom, spanMs: 60_000, scale: 3, originX: panorama ? 0.72 : 0.45, originY: panorama ? 0.5 : 0.3)
            var view = revealWithEffect(
                now: now,
                yourEffect: YourEffect(kind: .blur, strength: .medium, trigger: .wrong, streak: 4),
                effect: effect,
                revealAt: now - 500
            )
            view.settings.timerSeconds = 60
            view.phaseEndsAt = now + 60_000
            view.round?.endsAt = now + 60_000
            let size = panorama ? CGSize(width: 2400, height: 600) : CGSize(width: 900, height: 2400)
            room.debugLoad(view, media: MediaBlob(kind: .photo, bytes: photo(index: panorama ? 10 : 1, size: size)))
        case "revealFiftyFifty":
            var view = revealWithEffect(now: now, eliminated: ["p3", "p4"], items: PlayerItems(doubleDown: 1, shield: 1))
            view.players[1].items = PlayerItems(fiftyFifty: 2)
            view.players[2].items = PlayerItems(shield: 1)
            room.debugLoad(view, media: MediaBlob(kind: .photo, bytes: photo(index: 7, size: CGSize(width: 900, height: 1200))))
        case "revealVideoBlur":
            // A generated clip proves streak blur/desaturation reach the shared
            // player's layer too, not only photos.
            var view = revealWithEffect(now: now, yourEffect: YourEffect(kind: .blur, strength: .heavy, trigger: .wrong, streak: 5))
            view.round?.kind = .video
            Task { @MainActor in
                guard let clip = await makeVideo() else { return }
                room.debugLoad(view, media: MediaBlob(kind: .video, bytes: clip))
            }
        case "results", "resultsOwner", "resultsSaveDenied":
            let media = MediaBlob(kind: .photo, bytes: photo(index: 4, size: CGSize(width: 900, height: 1200)))
            room.debugLoad(reveal(now: now, locked: true), media: media)
            room.apply(results(now: now, owner: route == "resultsOwner"))
            if route == "resultsSaveDenied" {
                room.show(Toast(text: MediaSaver.SaveError.denied.localizedDescription, symbol: "exclamationmark.triangle.fill", isError: true, action: .openSettings))
            }
        case "resultsShop":
            let media = MediaBlob(kind: .photo, bytes: photo(index: 8, size: CGSize(width: 900, height: 1200)))
            room.debugLoad(reveal(now: now, locked: true), media: media)
            room.apply(resultsShop(now: now))
        case "podium":
            var view = base(now: now, phase: .podium)
            view.players[0].score = 2140
            view.players[1].score = 2610
            view.players[2].score = 1380
            view.players[3].score = 640
            view.podium = [
                PodiumEntry(playerID: "p2", rank: 1, score: 2610, bestStreak: 4, correctCount: 7),
                PodiumEntry(playerID: "p1", rank: 2, score: 2140, bestStreak: 3, correctCount: 6),
                PodiumEntry(playerID: "p3", rank: 3, score: 1380, bestStreak: 2, correctCount: 4),
                PodiumEntry(playerID: "p4", rank: 4, score: 640, bestStreak: 1, correctCount: 2),
            ]
            room.debugLoad(view)
        case "storeLobby":
            var view = storeBase(now: now, phase: .lobby)
            view.settings.mediaMode = .photos
            view.players = view.players.map { var p = $0; p.score = 0; return p }
            room.debugLoad(view)
            fill(room.deck, photos: 12, videos: 0)
        case "storeReveal", "storeZoom":
            // A long timer keeps the bar and the zoom still while the shot is taken.
            var view = storeBase(now: now, phase: .reveal)
            let zoom = route == "storeZoom"
            view.settings.timerSeconds = 60
            view.phaseEndsAt = now + 45_000
            view.round = RoundView(
                index: zoom ? 7 : 4, total: 10, kind: .photo,
                revealAt: now - 15_000, endsAt: now + 45_000,
                canGuess: true, guessedCount: 3, guesserCount: 6,
                effect: zoom ? RoundEffect(kind: .zoom, spanMs: 60_000, scale: 3, originX: 0.5, originY: 0.45) : nil
            )
            room.debugLoad(view, media: MediaBlob(kind: .photo, bytes: photo(index: zoom ? 6 : 4, size: CGSize(width: 1080, height: 1440))))
        case "storeResults":
            let media = MediaBlob(kind: .photo, bytes: photo(index: 4, size: CGSize(width: 1080, height: 1440)))
            var guessing = storeBase(now: now, phase: .reveal)
            guessing.phaseEndsAt = now + 13_000
            guessing.round = RoundView(index: 4, total: 10, kind: .photo, revealAt: now - 7000, endsAt: now + 13_000, canGuess: false, yourGuess: "p2", guessedCount: 6, guesserCount: 6)
            room.debugLoad(guessing, media: media)
            room.apply(storeResults(now: now))
        case "storePodium":
            var view = storeBase(now: now, phase: .podium)
            let ranking = [("p1", 6240, 5, 8), ("p5", 5710, 4, 7), ("p2", 4980, 3, 6), ("p3", 4120, 3, 5), ("p6", 3460, 2, 5), ("p4", 2890, 2, 4)]
            view.podium = ranking.enumerated().map { PodiumEntry(playerID: $1.0, rank: $0 + 1, score: $1.1, bestStreak: $1.2, correctCount: $1.3) }
            for (id, score, _, _) in ranking {
                if let index = view.players.firstIndex(where: { $0.id == id }) { view.players[index].score = score }
            }
            room.debugLoad(view)
        default:
            break
        }
    }

    // MARK: - App Store room

    private static func storeBase(now: Double, phase: Phase) -> RoomView {
        var view = base(now: now, phase: phase)
        let deck = DeckCount(photos: 12, videos: 6)
        view.players += [
            PlayerView(id: "p5", nickname: "Mia", ready: true, score: 1380, deck: deck),
            PlayerView(id: "p6", nickname: "Jules", ready: true, score: 960, deck: deck),
        ]
        return view
    }

    private static func storeResults(now: Double) -> RoomView {
        var view = storeBase(now: now, phase: .results)
        view.phaseEndsAt = now + 60_000
        view.settings.breakSeconds = 60
        view.round = RoundView(index: 4, total: 10)
        // Robo owns the pug; points follow worker/src/scoring.ts (500 + speed + streak).
        let rows: [(id: String, target: String, speed: Int, streak: Int)] = [
            ("p1", "p2", 420, 2), ("p2", "p4", 0, 0), ("p3", "p2", 310, 1),
            ("p4", "p6", 0, 0), ("p5", "p2", 260, 1), ("p6", "p1", 0, 0),
        ]
        view.lastResult = RoundResult(index: 4, ownerID: "p2", kind: .photo, rows: rows.map { row in
            let correct = row.target == "p2"
            let bonus = max(0, row.streak - 1) * 100
            let points = correct ? 500 + row.speed + bonus : 0
            let index = view.players.firstIndex { $0.id == row.id } ?? 0
            view.players[index].score += points
            return ResultRow(
                playerID: row.id, targetID: row.target, correct: correct, points: points,
                accuracy: correct ? 500 : 0, speed: row.speed, streakBonus: bonus, streak: row.streak,
                elapsedMs: 20_000 - Double(row.speed) * 40, total: view.players[index].score
            )
        })
        return view
    }

    // MARK: - Views

    private static func base(now: Double, phase: Phase) -> RoomView {
        RoomView(
            code: "GV82W5",
            phase: phase,
            game: 1,
            hostID: "p1",
            capacity: 12,
            settings: RoomSettings(rounds: 10, timerSeconds: 20, mediaMode: .both, breakSeconds: 7, swaps: 3),
            serverNow: now,
            phaseEndsAt: nil,
            startBlocker: nil,
            players: [
                PlayerView(id: "p1", nickname: "Sam", isHost: true, ready: true, score: 1240, deck: DeckCount(photos: 12, videos: 6)),
                PlayerView(id: "p2", nickname: "Robo", ready: true, score: 1610, deck: DeckCount(photos: 12, videos: 6)),
                PlayerView(id: "p3", nickname: "Uma", ready: true, score: 880, deck: DeckCount(photos: 12, videos: 6)),
                PlayerView(id: "p4", nickname: "Theo", ready: true, connected: true, score: 410, deck: DeckCount(photos: 12, videos: 6)),
            ],
            you: YouView(id: "p1"),
            round: nil,
            lastResult: nil,
            podium: []
        )
    }

    private static func lobby(now: Double, mode: MediaMode, host: Bool, blocker: String? = "Waiting for Robo") -> RoomView {
        var view = base(now: now, phase: .lobby)
        view.settings.mediaMode = mode
        view.players = Array(view.players.prefix(3)).map { var p = $0; p.score = 0; p.ready = false; return p }
        view.players[2].ready = true
        view.startBlocker = blocker
        if !host { view.you = YouView(id: "p3") }
        return view
    }

    private static func reveal(now: Double, locked: Bool) -> RoomView {
        var view = base(now: now, phase: .reveal)
        view.phaseEndsAt = now + 13_000
        view.round = RoundView(index: 3, total: 10, kind: .photo, revealAt: now - 7000, endsAt: now + 13_000, canGuess: !locked, yourGuess: locked ? "p2" : nil, guessedCount: locked ? 2 : 1, guesserCount: 4)
        return view
    }

    private static func results(now: Double, owner: Bool) -> RoomView {
        var view = base(now: now, phase: .results)
        view.phaseEndsAt = now + 5200
        view.round = RoundView(index: 3, total: 10)
        let ownerID = owner ? "p1" : "p2"
        let rows = [
            ResultRow(playerID: "p1", targetID: "p2", correct: !owner, points: owner ? 0 : 640, accuracy: 500, speed: 140, streakBonus: 0, streak: owner ? 0 : 2, elapsedMs: 4200, total: owner ? 1240 : 1880),
            ResultRow(playerID: "p2", targetID: "p3", correct: owner ? false : false, points: 0, accuracy: 0, speed: 0, streakBonus: 0, streak: 0, elapsedMs: 6000, total: 1610),
            ResultRow(playerID: "p3", targetID: ownerID, correct: true, points: 720, accuracy: 500, speed: 220, streakBonus: 0, streak: 1, elapsedMs: 3100, total: 1600),
            ResultRow(playerID: "p4", targetID: "p1", correct: owner, points: owner ? 410 : 0, accuracy: 0, speed: 0, streakBonus: 0, streak: 0, elapsedMs: 9000, total: owner ? 820 : 410),
        ]
        for row in rows {
            if let index = view.players.firstIndex(where: { $0.id == row.playerID }) { view.players[index].score = row.total }
        }
        view.lastResult = RoundResult(index: 3, ownerID: ownerID, kind: .photo, rows: rows)
        return view
    }

    // MARK: - Milestone 4 fixtures

    private static func arcadeEffects() -> EffectsSettings {
        EffectsSettings(
            greyscale: GreyscaleSettings(enabled: true, trigger: .right, after: 3),
            blur: BlurSettings(enabled: true, trigger: .wrong, after: 5, strength: .medium),
            focus: FocusSettings(enabled: true, frequency: .every, span: 50),
            zoom: ZoomSettings(enabled: true, frequency: .half, span: 75, scale: 3)
        )
    }

    private static func arcadeSettings(mode: MediaMode) -> RoomSettings {
        var settings = RoomSettings(rounds: 10, timerSeconds: 20, mediaMode: mode, breakSeconds: 7, swaps: 3)
        settings.evenSplit = true
        return settings
    }

    /// A reveal with the Milestone 4 viewer state: streak effect, round effect,
    /// 50/50 eliminations, and the viewer's held items.
    private static func revealWithEffect(
        now: Double,
        yourEffect: YourEffect? = nil,
        effect: RoundEffect? = nil,
        eliminated: [String] = [],
        items: PlayerItems = .none,
        revealAt: Double? = nil
    ) -> RoomView {
        var view = base(now: now, phase: .reveal)
        view.phaseEndsAt = now + 13_000
        view.round = RoundView(
            index: 3,
            total: 10,
            kind: .photo,
            revealAt: revealAt ?? now - 1200,
            endsAt: now + 13_000,
            canGuess: true,
            guessedCount: 1,
            guesserCount: 4,
            yourEffect: yourEffect,
            effect: effect,
            eliminated: eliminated
        )
        if let index = view.players.firstIndex(where: { $0.id == view.you.id }) {
            view.players[index].items = items
        }
        return view
    }

    /// Results with the shop open, a breakdown in the "you" card, and a lost
    /// Double Down in the standings (a negative delta).
    private static func resultsShop(now: Double) -> RoomView {
        var view = results(now: now, owner: false)
        view.settings = arcadeSettings(mode: .both)
        view.settings.effects = arcadeEffects()
        view.settings.powerups = PowerupSettings(
            fiftyFifty: FiftyFiftySettings(enabled: true, after: 3),
            shop: ShopSettings(enabled: true)
        )
        view.phaseEndsAt = now + 12_000
        view.shop = ShopView(open: true, bought: false, prices: .defaults)
        view.players[0].items = PlayerItems(doubleDown: 1)
        view.players[0].score = 900
        view.players[1].items = PlayerItems(fiftyFifty: 2)
        view.players[2].items = PlayerItems(shield: 1)
        if let index = view.lastResult?.rows.firstIndex(where: { $0.playerID == "p1" }) {
            view.lastResult?.rows[index].points = 760
            view.lastResult?.rows[index].bonus = 120
            view.lastResult?.rows[index].earnedFiftyFifty = true
            view.lastResult?.rows[index].roundEffect = .focus
            view.lastResult?.rows[index].fiftyFifty = true
            view.lastResult?.rows[index].total = 900
        }
        if let index = view.lastResult?.rows.firstIndex(where: { $0.playerID == "p4" }) {
            view.lastResult?.rows[index].points = -300
            view.lastResult?.rows[index].doubleDown = .lost
            view.lastResult?.rows[index].total = 110
            view.players[3].score = 110
        }
        return view
    }

    // MARK: - Generated media

    /// A short generated clip for the video-effect fixture: a moving white dot
    /// on a colour wash, so blur and desaturation are visible.
    private static func makeVideo(size: CGSize = CGSize(width: 640, height: 480), seconds: Double = 3) async -> Data? {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("fixture-\(UUID().uuidString).mp4")
        guard let writer = try? AVAssetWriter(outputURL: url, fileType: .mp4) else { return nil }
        let input = AVAssetWriterInput(mediaType: .video, outputSettings: [
            AVVideoCodecKey: AVVideoCodecType.h264,
            AVVideoWidthKey: Int(size.width),
            AVVideoHeightKey: Int(size.height),
        ])
        input.expectsMediaDataInRealTime = false
        let adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: input, sourcePixelBufferAttributes: [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
            kCVPixelBufferWidthKey as String: Int(size.width),
            kCVPixelBufferHeightKey as String: Int(size.height),
        ])
        guard writer.canAdd(input) else { return nil }
        writer.add(input)
        guard writer.startWriting() else { return nil }
        writer.startSession(atSourceTime: .zero)

        let fps = 15
        for frame in 0..<max(1, Int(seconds * Double(fps))) {
            while !input.isReadyForMoreMediaData { try? await Task.sleep(for: .milliseconds(5)) }
            guard let pool = adaptor.pixelBufferPool else { break }
            var buffer: CVPixelBuffer?
            CVPixelBufferPoolCreatePixelBuffer(nil, pool, &buffer)
            guard let buffer else { break }
            CVPixelBufferLockBaseAddress(buffer, [])
            if let base = CVPixelBufferGetBaseAddress(buffer),
               let context = CGContext(
                   data: base,
                   width: Int(size.width),
                   height: Int(size.height),
                   bitsPerComponent: 8,
                   bytesPerRow: CVPixelBufferGetBytesPerRow(buffer),
                   space: CGColorSpaceCreateDeviceRGB(),
                   bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue
               ) {
                let t = CGFloat(frame) / CGFloat(max(1, Int(seconds * Double(fps)) - 1))
                context.setFillColor(UIColor.systemTeal.withAlphaComponent(0.9).cgColor)
                context.fill(CGRect(origin: .zero, size: size))
                context.setFillColor(UIColor.systemPink.withAlphaComponent(0.85).cgColor)
                context.fill(CGRect(x: 0, y: 0, width: size.width, height: size.height * 0.35))
                context.setFillColor(UIColor.white.cgColor)
                let dot = size.width * 0.22
                context.fillEllipse(in: CGRect(x: size.width * (0.12 + 0.5 * t), y: size.height * 0.5, width: dot, height: dot))
            }
            CVPixelBufferUnlockBaseAddress(buffer, [])
            adaptor.append(buffer, withPresentationTime: CMTime(value: CMTimeValue(frame), timescale: CMTimeScale(fps)))
        }
        input.markAsFinished()
        await withCheckedContinuation { continuation in
            writer.finishWriting { continuation.resume() }
        }
        guard writer.status == .completed else { return nil }
        let data = try? Data(contentsOf: url)
        try? FileManager.default.removeItem(at: url)
        return data
    }

    private static func fill(_ deck: DeckStore, photos: Int, videos: Int, swapsLeft: Int? = nil) {
        let photoItems = (0..<photos).map { index in
            DeckItem(id: "fixture-photo-\(index)", kind: .photo, assetID: nil, photoData: photo(index: index, size: CGSize(width: 360, height: 360)), videoFile: nil, duration: nil, origin: .picked)
        }
        let videoItems = (0..<videos).map { index in
            DeckItem(id: "fixture-video-\(index)", kind: .video, assetID: nil, photoData: photo(index: index + 20, size: CGSize(width: 360, height: 360)), videoFile: nil, duration: Double(4 + index % 5), origin: .picked)
        }
        deck.debugFill(photos: photoItems, videos: videoItems, swapsLeft: swapsLeft)
    }

    /// A soft two-colour "photo" with a sun and hills, so tiles read as pictures.
    static func photo(index: Int, size: CGSize) -> Data {
        if let folder = TipDebugLaunch.value("uiPhotos"),
           let picture = UIImage(contentsOfFile: "\(folder)/\(index).jpg") {
            let scale = max(size.width / picture.size.width, size.height / picture.size.height)
            let fitted = CGSize(width: picture.size.width * scale, height: picture.size.height * scale)
            let format = UIGraphicsImageRendererFormat()
            format.scale = 1
            return UIGraphicsImageRenderer(size: size, format: format).jpegData(withCompressionQuality: 0.92) { _ in
                picture.draw(in: CGRect(x: (size.width - fitted.width) / 2, y: (size.height - fitted.height) / 2, width: fitted.width, height: fitted.height))
            }
        }
        let palette: [(UIColor, UIColor)] = [
            (.systemOrange, .systemPink), (.systemTeal, .systemBlue), (.systemYellow, .systemOrange),
            (.systemMint, .systemGreen), (.systemPurple, .systemIndigo), (.systemRed, .systemOrange),
            (.systemCyan, .systemTeal), (.systemPink, .systemPurple), (.systemGreen, .systemTeal),
            (.systemBlue, .systemPurple), (.systemOrange, .systemYellow), (.systemIndigo, .systemCyan),
        ]
        let (top, bottom) = palette[index % palette.count]
        let image = UIGraphicsImageRenderer(size: size).image { ctx in
            let cg = ctx.cgContext
            let colors = [top.cgColor, bottom.cgColor] as CFArray
            if let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0, 1]) {
                cg.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: size.width * 0.3, y: size.height), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
            }
            UIColor.white.withAlphaComponent(0.85).setFill()
            let sun = min(size.width, size.height) * 0.18
            cg.fillEllipse(in: CGRect(x: size.width * (0.2 + 0.05 * CGFloat(index % 7)), y: size.height * 0.18, width: sun, height: sun))
            UIColor.black.withAlphaComponent(0.28).setFill()
            let hills = UIBezierPath()
            hills.move(to: CGPoint(x: 0, y: size.height * 0.72))
            hills.addQuadCurve(to: CGPoint(x: size.width * 0.55, y: size.height * 0.68), controlPoint: CGPoint(x: size.width * 0.25, y: size.height * (0.5 + 0.03 * CGFloat(index % 4))))
            hills.addQuadCurve(to: CGPoint(x: size.width, y: size.height * 0.62), controlPoint: CGPoint(x: size.width * 0.8, y: size.height * 0.8))
            hills.addLine(to: CGPoint(x: size.width, y: size.height))
            hills.addLine(to: CGPoint(x: 0, y: size.height))
            hills.close()
            hills.fill()
        }
        return image.jpegData(compressionQuality: 0.8) ?? Data()
    }
}
#endif
