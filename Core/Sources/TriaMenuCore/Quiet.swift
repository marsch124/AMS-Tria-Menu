import Foundation

/// "Open Triathlon quietly": Triathlon writes today's note only when it opens, so this app opens it in the
/// background (hidden, never in front) when the note is not today's, and again every half hour while a
/// session is still to do — and closes that hidden copy again once the note is written.
///
/// Since 0.4.1 it never touches a Triathlon that is already running, and does nothing while the Mac sleeps.
/// Why (27 Nov 2026): the Mac puts a hidden Triathlon (the iPad app) to sleep. The old "close it and open it
/// hidden again" sent a sleeping copy a quit it could not answer; the quit waited, and when Martin later
/// clicked Triathlon it woke up, carried out the waiting quit and closed at once ("not responding").
public enum QuietOpen {
    public enum Step: Equatable {
        case nothing
        /// Triathlon is not running: open it hidden (and close it again after `closeAfter` seconds).
        case open
    }

    /// After a try that did not bring today's note: wait this long before the next.
    public static let retry: Double = 20 * 60
    /// While a session is still to do: look again this often.
    public static let refresh: Double = 30 * 60
    /// After opening it hidden: close that copy again this many seconds later (it writes its note within seconds).
    public static let closeAfter: Double = 20

    /// `sinceLastTry`: seconds since this app last opened Triathlon quietly; nil = not yet since it started.
    /// `asked`: he pressed "Refresh now" or right-clicked (the waiting times do not count then).
    /// `macAwake`: false while the screens or the Mac sleep (a dark wake included).
    /// `freshUpdate`: TestFlight put a new Triathlon in place that has not started yet (`FreshUpdate`):
    /// never open it hidden then, not even at Refresh now — it would hang at its start (since 0.4.4).
    public static func step(on: Bool, installed: Bool, noteIsToday: Bool, hasToDo: Bool, running: Bool, macAwake: Bool,
                            sinceLastTry: Double?, asked: Bool = false, freshUpdate: Bool = false) -> Step {
        guard installed, on || asked, !freshUpdate else { return .nothing }
        // A running Triathlon is never touched: his own copy, or one that may be asleep.
        guard !running, macAwake else { return .nothing }
        if !asked {
            if noteIsToday {
                guard hasToDo, (sinceLastTry ?? .infinity) >= refresh else { return .nothing }
            } else {
                guard (sinceLastTry ?? .infinity) >= retry else { return .nothing }
            }
        }
        return .open
    }

    /// Whether the copy this app opened hidden is closed again: only while it is still hidden and not in front
    /// (he may have brought it forward in the meantime) and he did not open Triathlon himself since.
    public static func closeOwnCopy(stillRunning: Bool, hidden: Bool, active: Bool, openedByHimSince: Bool) -> Bool {
        stillRunning && hidden && !active && !openedByHimSince
    }
}

/// A Triathlon that started but never finished starting. Seen 29–30 Nov 2026: right after a TestFlight update
/// the Mac started Triathlon in the same second the new version was put in place; it stayed at its very first
/// step for 17 hours, and a click on it brought "You can't open the application Triathlon because it is not
/// responding". Such a copy holds nothing yet, so ending it loses nothing. Since 0.4.2.
public struct StuckStart: Equatable {
    /// Seconds a Triathlon may stay "starting" while the Mac is awake before it counts as stuck.
    /// A normal start takes a few seconds; this is far beyond that.
    public static let limit: Double = 5 * 60

    /// The copy being watched (its process number) and since when it was seen still starting.
    public private(set) var watched: Int32?
    public private(set) var since: Double?

    public init() {}

    /// Called about once a minute. `pid`: the running Triathlon, nil when none runs. `finishedStarting`: the Mac
    /// says it has finished starting. Time counts only while the Mac is awake: a sleep starts the count again.
    /// Returns true when that same copy has been starting for `limit` seconds: end it.
    public mutating func look(pid: Int32?, finishedStarting: Bool, macAwake: Bool, now: Double) -> Bool {
        guard let pid, !finishedStarting, macAwake else {
            watched = nil
            since = nil
            return false
        }
        guard watched == pid, let since else {
            watched = pid
            since = now
            return false
        }
        return now - since >= Self.limit
    }
}

/// A new Triathlon that TestFlight put in place and that has not yet started once. Seen 7 Dec 2026 (and very
/// likely 29 Nov): the FIRST start of a new TestFlight build shows TestFlight's own welcome page ("What to
/// Test") and holds the app at its very first step until that page is closed. Opened hidden, the page never
/// shows, so the copy hangs; a click on it brings "You can't open the application … because it is not
/// responding". So this app opens Triathlon hidden only once the build in place has started fully once;
/// until then he opens it himself (the panel says so). Since 0.4.4.
public enum FreshUpdate {
    /// `installed`: the build number of the Triathlon in place. `lastStarted`: the build this app last saw
    /// running and fully started. Unknown on either side → not fresh (never block for good).
    public static func isFresh(installed: String?, lastStarted: String?) -> Bool {
        guard let installed, let lastStarted, !installed.isEmpty, !lastStarted.isEmpty else { return false }
        return installed != lastStarted
    }
}
