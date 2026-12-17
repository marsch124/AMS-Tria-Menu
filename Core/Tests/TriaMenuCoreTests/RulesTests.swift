import XCTest
@testable import TriaMenuCore

/// All values here are invented.
final class RulesTests: XCTestCase {
    private let sample = """
    {"v":1,"day":"2026-12-01","dayWords":"Tue 1 Dec","written":"2026-12-01T06:50:12Z","someNewField":7,
     "sessions":[
      {"key":"w12-tue-run","sport":"run","sportWord":"Run","title":"Easy run","minutes":45,"length":"45 min",
       "state":"todo","canDone":true,"open":"amsworkoutsync://session/w12-tue-run","done":"amsworkoutsync://done/w12-tue-run"},
      {"key":"w12-tue-swim","sport":"swim","sportWord":"Swim","title":"Drills","minutes":40,"length":"40 min",
       "state":"done","canDone":false,"open":"amsworkoutsync://session/w12-tue-swim"}],
     "tomorrow":"Bike, 1 h 10 min","week":"40 min done of 3 h 35 min planned","weekDoneMinutes":40,"weekPlannedMinutes":215}
    """

    private func note(_ text: String? = nil) -> TodayNote? {
        if case .note(let note) = TodayNote.read(Data((text ?? sample).utf8)) { return note }
        return nil
    }

    private func at(_ text: String) -> Date { ISO8601DateFormatter().date(from: text)! }

    func testReadsTheNoteAndIgnoresWhatItDoesNotKnow() {
        let note = note()
        XCTAssertEqual(note?.sessions.count, 2)
        XCTAssertEqual(note?.sessions.first?.state, .todo)
        XCTAssertEqual(note?.sessions.first?.open, "amsworkoutsync://session/w12-tue-run")
        XCTAssertEqual(note?.tomorrow, "Bike, 1 h 10 min")
        XCTAssertEqual(note?.weekPlannedMinutes, 215)
        XCTAssertEqual(note?.written, at("2026-12-01T06:50:12Z"))
        XCTAssertEqual(TodayNote.read(Data(#"{"v":2,"day":"2026-12-01"}"#.utf8)), .newer, "a newer format is not guessed at")
        XCTAssertEqual(TodayNote.read(Data("not a note".utf8)), .unreadable)
    }

    func testNeverYesterdaysSession() {
        let note = note()!
        XCTAssertTrue(note.counts(today: "2026-12-01", now: at("2026-12-01T18:00:00Z")))
        XCTAssertFalse(note.counts(today: "2026-12-02", now: at("2026-12-02T05:00:00Z")), "another day: nothing")
        XCTAssertFalse(note.counts(today: "2026-12-01", now: at("2026-12-03T00:00:00Z")), "older than 36 hours: nothing")
    }

    func testDayNames() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Stockholm")!
        XCTAssertEqual(DayKey.of(at("2026-12-01T23:30:00Z"), calendar: calendar), "2026-12-02", "the Mac's own day, not London's")
        XCTAssertEqual(DayKey.before("2026-12-01", calendar: calendar), "2026-11-30")
    }

    func testWords() {
        let note = note()!
        XCTAssertEqual(Words.session(note.sessions[0]), "Run 45 min")
        XCTAssertEqual(Words.session(.init(key: "x", sport: "rest", sportWord: "Rest", state: .rest)), "Rest")
        XCTAssertEqual(Words.number(44), "44")
        XCTAssertEqual(Words.number(nil), "\u{2013}")
        XCTAssertEqual(Words.hover(note: note, battery: 44), "Run 45 min, to do \u{00B7} Swim 40 min, done\nBody Battery 44")
        XCTAssertEqual(Words.hover(note: nil, battery: nil), "No note for today yet\nBody Battery not known")
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        XCTAssertEqual(Words.synced(at("2026-12-01T15:09:00Z"), now: at("2026-12-01T18:00:00Z"), calendar: calendar), "watch synced 15:09")
        XCTAssertEqual(Words.synced(at("2026-11-30T22:10:00Z"), now: at("2026-12-01T07:00:00Z"), calendar: calendar), "watch synced Mon 22:10")
        XCTAssertEqual(Week.share(done: 40, planned: 215)!, 40.0 / 215.0, accuracy: 0.0001)
        XCTAssertNil(Week.share(done: 40, planned: 0))
        XCTAssertEqual(Week.share(done: 300, planned: 215), 1)
    }

    func testPeekWords() {
        let note = note()!
        XCTAssertEqual(Words.peek(note: note, battery: 62), "Run 45 min \u{00B7} 62")
        XCTAssertEqual(Words.peek(note: nil, battery: nil), "No note yet \u{00B7} \u{2013}")
        var done = note
        done.sessions[0].state = .done
        XCTAssertEqual(Words.peekSession(done), "Done")
        var missed = note
        missed.sessions = [.init(key: "a", sport: "run", sportWord: "Run", state: .missed)]
        XCTAssertEqual(Words.peekSession(missed), "Missed")
        var rest = note
        rest.sessions = [.init(key: "r", sport: "rest", sportWord: "Rest", state: .rest)]
        XCTAssertEqual(Words.peekSession(rest), "Rest day")
        rest.sessions = []
        XCTAssertEqual(Words.peekSession(rest), "Rest day")
        XCTAssertTrue(Peek.refreshes(lastRefresh: nil, now: at("2026-12-01T10:00:00Z")))
        XCTAssertFalse(Peek.refreshes(lastRefresh: at("2026-12-01T09:59:30Z"), now: at("2026-12-01T10:00:00Z")))
        XCTAssertTrue(Peek.refreshes(lastRefresh: at("2026-12-01T09:59:00Z"), now: at("2026-12-01T10:00:00Z")))
    }

    func testReadsTheBoardAndTriathlonsOwnReading() {
        let board = BoardBody.read(Data("""
        {"ok":true,"date":"2026-12-01","today":{"bodyBattery":{"latest":44,"min":44,"max":77}},
         "bodyBatteryCurve":{"points":[[1796108400000,77],[1796097600000,60],[1796137200000,44]]},
         "updated":{"watchSyncedAt":"2026-12-01T15:09:00.000Z"}}
        """.utf8))
        XCTAssertEqual(board?.latest, 44)
        XCTAssertEqual(board?.points.map(\.value), [60, 77, 44], "sorted by time")
        XCTAssertEqual(board?.points.first?.time, 1_796_097_600, "thousandths become seconds")
        XCTAssertEqual(board?.watchSynced, at("2026-12-01T15:09:00Z"))
        let own = TriathlonBody.read(Data("""
        {"body":{"day":"2026-12-01","battery":{"points":[{"time":817790400,"value":60}],
         "yesterday":[{"time":817704000,"value":38},{"time":817742800,"value":70}]}},"lastTried":1.0}
        """.utf8))
        XCTAssertEqual(own?.points.first?.time, 1_796_097_600, "Triathlon counts from 2001; here it is from 1970 like the rest")
        XCTAssertEqual(own?.yesterday.map(\.value), [38, 70])
        XCTAssertNil(BoardBody.read(Data("{}".utf8)))
    }

    func testWhichBodyBatteryIsShown() {
        let board = BoardBody(day: "2026-12-01", latest: 44, points: [BodyPoint(time: 10, value: 44)], watchSynced: nil)
        let own = TriathlonBody(day: "2026-12-01", points: [BodyPoint(time: 5, value: 50)], yesterday: [BodyPoint(time: 1, value: 30)])
        var kept = BodyDays()
        kept.keep(day: "2026-11-30", points: [BodyPoint(time: 2, value: 33), BodyPoint(time: 3, value: 35)])

        let both = BodyShown.choose(board: board, triathlon: own, kept: kept, today: "2026-12-01", yesterday: "2026-11-30")
        XCTAssertEqual(both.source, .board)
        XCTAssertEqual(both.latest, 44)
        XCTAssertEqual(both.yesterday.map(\.value), [30], "Triathlon's yesterday, the same line as on its Body page")

        let noBoard = BodyShown.choose(board: nil, triathlon: own, kept: kept, today: "2026-12-01", yesterday: "2026-11-30")
        XCTAssertEqual(noBoard.source, .triathlon)
        XCTAssertEqual(noBoard.latest, 50)

        let oldBoard = BoardBody(day: "2026-11-30", latest: 61, points: [], watchSynced: nil)
        let mine = BodyShown.choose(board: oldBoard, triathlon: nil, kept: kept, today: "2026-12-01", yesterday: "2026-11-30")
        XCTAssertEqual(mine.source, .none, "the Board's answer for another day is not today's number")
        XCTAssertNil(mine.latest)
        XCTAssertEqual(mine.yesterday.map(\.value), [33, 35], "the app's own memory of yesterday")

        // Early morning: the Board answers for today, but the watch has not synced yet.
        let early = BoardBody(day: "2026-12-01", latest: nil, points: [], watchSynced: nil)
        let stale = TriathlonBody(day: "2026-11-30", points: [BodyPoint(time: 4, value: 61)], yesterday: [BodyPoint(time: 1, value: 20)])
        let morning = BodyShown.choose(board: early, triathlon: stale, kept: kept, today: "2026-12-01", yesterday: "2026-11-30")
        XCTAssertEqual(morning.source, .waiting)
        XCTAssertNil(morning.latest, "never yesterday's number as today's")
        XCTAssertEqual(morning.smallWords(now: Date()), "no reading yet today")
        XCTAssertEqual(morning.yesterday.map(\.value), [61], "what Triathlon still holds as today is yesterday's curve")
    }

    func testTheAppsMemoryOfDays() {
        var kept = BodyDays()
        for day in ["2026-11-27", "2026-11-28", "2026-11-29", "2026-11-30"] { kept.keep(day: day, points: [BodyPoint(time: 1, value: 1)]) }
        XCTAssertEqual(kept.days.keys.sorted(), ["2026-11-28", "2026-11-29", "2026-11-30"], "three days, the oldest goes")
        kept.keep(day: "2026-11-30", points: [])
        XCTAssertEqual(kept.days["2026-11-30"]?.count, 1, "an empty answer does not wipe a day")
        let spots = BodyCurve.spots([BodyPoint(time: 43_200, value: 50), BodyPoint(time: 200_000, value: 9)], dayStart: 0)
        XCTAssertEqual(spots, [BodyCurve.Spot(x: 0.5, y: 0.5)], "noon sits in the middle; another day's reading is left out")
    }

    func testOpeningTriathlonQuietly() {
        func step(on: Bool = true, installed: Bool = true, today: Bool, toDo: Bool = false, running: Bool = false, awake: Bool = true,
                  since: Double? = nil, asked: Bool = false) -> QuietOpen.Step {
            QuietOpen.step(on: on, installed: installed, noteIsToday: today, hasToDo: toDo, running: running, macAwake: awake,
                           sinceLastTry: since, asked: asked)
        }
        XCTAssertEqual(step(today: false), .open, "morning: no note for today, Triathlon closed")
        XCTAssertEqual(step(today: false, since: 60), .nothing, "a try a minute ago: wait")
        XCTAssertEqual(step(today: false, since: 21 * 60), .open)
        XCTAssertEqual(step(today: true, toDo: true, since: 10 * 60), .nothing)
        XCTAssertEqual(step(today: true, toDo: true, since: 31 * 60), .open, "a session to do: look again each half hour")
        XCTAssertEqual(step(today: true, toDo: false, since: 5 * 3600), .nothing, "all done: left in peace")
        XCTAssertEqual(step(on: false, today: false), .nothing, "switched off")
        XCTAssertEqual(step(on: false, today: true, since: 5, asked: true), .open, "Refresh now works even when switched off")
        XCTAssertEqual(step(installed: false, today: false, asked: true), .nothing)
    }

    /// 0.4.1 (27 Nov 2026): a running Triathlon may be asleep; a quit sent to it waited and closed it when he
    /// clicked it later. So a running copy is never touched, nothing opens while the Mac sleeps, and only the
    /// hidden copy this app opened is closed again.
    func testQuietOpeningLeavesARunningTriathlonAlone() {
        func step(running: Bool = false, awake: Bool = true, asked: Bool = false) -> QuietOpen.Step {
            QuietOpen.step(on: true, installed: true, noteIsToday: true, hasToDo: true, running: running, macAwake: awake,
                           sinceLastTry: 31 * 60, asked: asked)
        }
        XCTAssertEqual(step(running: true), .nothing, "his own or a sleeping copy: never closed and reopened")
        XCTAssertEqual(step(running: true, asked: true), .nothing, "not even at Refresh now or a right click")
        XCTAssertEqual(step(awake: false), .nothing, "lid closed or a dark wake: wait")
        XCTAssertEqual(step(awake: false, asked: true), .nothing)
        XCTAssertEqual(QuietOpen.closeAfter, 20)
        XCTAssertTrue(QuietOpen.closeOwnCopy(stillRunning: true, hidden: true, active: false, openedByHimSince: false), "its own hidden copy")
        XCTAssertFalse(QuietOpen.closeOwnCopy(stillRunning: true, hidden: false, active: false, openedByHimSince: false), "brought forward")
        XCTAssertFalse(QuietOpen.closeOwnCopy(stillRunning: true, hidden: true, active: true, openedByHimSince: false), "in front")
        XCTAssertFalse(QuietOpen.closeOwnCopy(stillRunning: true, hidden: true, active: false, openedByHimSince: true), "he opened it")
        XCTAssertFalse(QuietOpen.closeOwnCopy(stillRunning: false, hidden: true, active: false, openedByHimSince: false), "already gone")
    }

    /// 29–30 Nov 2026: a Triathlon started right after a TestFlight update stayed at its first step for 17 hours.
    /// Only the same copy, still starting after 5 awake minutes, is ended; a sleep starts the count again.
    func testStuckStartEndsOnlyACopyThatNeverFinishesStarting() {
        var watch = StuckStart()
        XCTAssertEqual(StuckStart.limit, 300)
        XCTAssertFalse(watch.look(pid: 7, finishedStarting: false, macAwake: true, now: 0), "first sight: start counting")
        XCTAssertFalse(watch.look(pid: 7, finishedStarting: false, macAwake: true, now: 240), "4 min: a slow start, wait")
        XCTAssertTrue(watch.look(pid: 7, finishedStarting: false, macAwake: true, now: 300), "5 min, same copy: stuck")
        XCTAssertFalse(watch.look(pid: 8, finishedStarting: false, macAwake: true, now: 400), "a new copy counts afresh")
        XCTAssertFalse(watch.look(pid: 8, finishedStarting: false, macAwake: false, now: 800), "Mac asleep: never")
        XCTAssertFalse(watch.look(pid: 8, finishedStarting: false, macAwake: true, now: 900), "after a sleep the count starts again")
        XCTAssertFalse(watch.look(pid: 8, finishedStarting: true, macAwake: true, now: 5000), "finished starting: never touched")
        XCTAssertFalse(watch.look(pid: nil, finishedStarting: false, macAwake: true, now: 9000), "none running")
    }

    /// 7 Dec 2026: the first start of a new TestFlight build shows TestFlight's welcome page and holds the app at
    /// its first step; opened hidden, nobody sees that page and the copy hangs. So no hidden start until the
    /// build in place has started once; the panel asks him to open it himself.
    func testNoHiddenStartRightAfterAnUpdate() {
        XCTAssertTrue(FreshUpdate.isFresh(installed: "116", lastStarted: "115"), "new build, not started yet")
        XCTAssertFalse(FreshUpdate.isFresh(installed: "116", lastStarted: "116"), "started once: allowed again")
        XCTAssertFalse(FreshUpdate.isFresh(installed: nil, lastStarted: "115"), "unknown: never block for good")
        XCTAssertFalse(FreshUpdate.isFresh(installed: "116", lastStarted: nil))
        XCTAssertEqual(QuietOpen.step(on: true, installed: true, noteIsToday: false, hasToDo: false, running: false, macAwake: true,
                                      sinceLastTry: nil, freshUpdate: true), .nothing, "morning, no note, but a fresh update: wait")
        XCTAssertEqual(QuietOpen.step(on: true, installed: true, noteIsToday: false, hasToDo: false, running: false, macAwake: true,
                                      sinceLastTry: nil, asked: true, freshUpdate: true), .nothing, "not even at Refresh now")
        XCTAssertEqual(NoNote.choose(.missing, freshUpdate: true), .updated)
        XCTAssertEqual(NoNote.choose(.notToday, freshUpdate: true), .updated)
        XCTAssertEqual(NoNote.choose(.notToday, freshUpdate: false), .notToday)
        XCTAssertEqual(NoNote.choose(.notAllowed, freshUpdate: true), .notAllowed, "other reasons stay")
        XCTAssertNil(NoNote.choose(nil, freshUpdate: true), "today's note is there: nothing to say")
    }

    func testKeeperAndPlace() {
        let order = Keeper.plist(executable: "/Applications/X.app/Contents/MacOS/X", bundleID: "com.schabbauer.AMSTriaMenu")
        XCTAssertEqual(order["ProgramArguments"] as? [String], ["/Applications/X.app/Contents/MacOS/X", "--keeper"])
        XCTAssertEqual((order["KeepAlive"] as? [String: Bool])?["SuccessfulExit"], false)
        XCTAssertTrue(Keeper.handsOver(wanted: true, openedByKeeper: false, plain: false, inApplications: true))
        XCTAssertFalse(Keeper.handsOver(wanted: true, openedByKeeper: true, plain: false, inApplications: true))
        XCTAssertTrue(BarPlace.needsRepair(saved: 8250, visible: false, unseenSeconds: 11))
        XCTAssertFalse(BarPlace.needsRepair(saved: 236, visible: false, unseenSeconds: 60))
        let me = OneCopy.Copy(started: 10, pid: 5)
        XCTAssertEqual(OneCopy.earlier(than: me, among: [.init(started: 9, pid: 9), .init(started: 11, pid: 1)]).count, 1)
    }

    func testWaveLookNeedsYou() {
        XCTAssertEqual(WaveLook.of(hasNote: true, noNote: .updated), .green)
        XCTAssertEqual(WaveLook.of(hasNote: false, noNote: .updated), .needsYou)
        XCTAssertEqual(WaveLook.of(hasNote: false, noNote: .notAllowed), .needsYou)
        XCTAssertEqual(WaveLook.of(hasNote: false, noNote: .newer), .needsYou)
        XCTAssertEqual(WaveLook.of(hasNote: false, noNote: .notToday), .grey)
        XCTAssertEqual(WaveLook.of(hasNote: false, noNote: .notInstalled), .grey)
        XCTAssertEqual(WaveLook.of(hasNote: false, noNote: nil), .grey)
        XCTAssertEqual(Words.hover(note: nil, battery: 50, noNote: .updated), "Triathlon was updated: open it once\nBody Battery 50")
    }
}
