//
//  ServingsExportTests.swift
//  WaterBuddyTests
//
//  Created by Sardor Allaberganov on 01/11/26.
//

import Foundation
import Testing
@testable import WaterBuddy

/// The export's file, exactly (spec `2026-11-01-export-design.md`). Not `@MainActor`: a canary that
/// `ServingsExport` stays `nonisolated` and imports `Foundation` alone (rule `43-concurrency`).
struct ServingsExportTests {

    private func calendar(_ zone: String, locale: String = "en_US_POSIX") throws -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try #require(TimeZone(identifier: zone))
        calendar.locale = Locale(identifier: locale)
        return calendar
    }

    private func instant(_ calendar: Calendar, _ year: Int, _ month: Int, _ day: Int,
                         _ hour: Int = 12, _ minute: Int = 0, _ second: Int = 0) throws -> Date {
        try #require(calendar.date(from: DateComponents(year: year, month: month, day: day,
                                                        hour: hour, minute: minute, second: second)))
    }

    private func file(_ rows: [ServingsExport.Serving], today: Date, calendar: Calendar) throws -> ServingsExport {
        guard case .file(let export) = ServingsExport.outcome(of: rows, today: today, calendar: calendar) else {
            Issue.record("no file")
            throw CancellationError()
        }
        return export
    }

    private func text(_ export: ServingsExport) -> String {
        String(decoding: export.data, as: UTF8.self)
    }

    @Test func theWholeFileIsItsHeadingsAndItsRows() throws {
        let utc = try calendar("UTC")
        let rows = [
            ServingsExport.Serving(amount: 250, timestamp: try instant(utc, 2026, 3, 3, 9, 14)),
            ServingsExport.Serving(amount: 500, timestamp: try instant(utc, 2026, 3, 3, 13, 2)),
        ]
        let export = try file(rows, today: try instant(utc, 2026, 11, 1), calendar: utc)
        #expect(text(export) == "date,time,amount_ml,drink\r\n2026-03-03,09:14,250,water\r\n2026-03-03,13:02,500,water\r\n")
    }

    /// The fourth column names what was drunk, as a fixed English word in every language, like the headings
    /// (spec `2026-11-27-other-drinks-design.md` R6).
    @Test func eachRowNamesItsDrink() throws {
        let utc = try calendar("UTC")
        let start = try instant(utc, 2026, 3, 3, 8)
        let rows = Drink.allCases.enumerated().map { index, drink in
            ServingsExport.Serving(amount: 200, timestamp: start.addingTimeInterval(Double(index) * 3_600), drink: drink)
        }
        let lines = text(try file(rows, today: start, calendar: utc)).components(separatedBy: "\r\n")
        #expect(Array(lines[1...6]) == [
            "2026-03-03,08:00,200,water",
            "2026-03-03,09:00,200,tea",
            "2026-03-03,10:00,200,coffee",
            "2026-03-03,11:00,200,juice",
            "2026-03-03,12:00,200,milk",
            "2026-03-03,13:00,200,other",
        ])
    }

    /// `logs(since:)` answers newest first.
    @Test func rowsRunOldestFirst() throws {
        let utc = try calendar("UTC")
        let rows = [
            ServingsExport.Serving(amount: 500, timestamp: try instant(utc, 2026, 3, 4, 8)),
            ServingsExport.Serving(amount: 250, timestamp: try instant(utc, 2026, 3, 3, 8)),
        ]
        let lines = text(try file(rows, today: try instant(utc, 2026, 11, 1), calendar: utc))
            .components(separatedBy: "\r\n")
        #expect(lines[1] == "2026-03-03,08:00,250,water")
        #expect(lines[2] == "2026-03-04,08:00,500,water")
    }

    /// History's `+` logs an old instant after newer rows, so the order is the instant's, never the input's.
    @Test func aServingAddedLaterToAnEarlierDayStandsInItsPlace() throws {
        let utc = try calendar("UTC")
        let rows = [
            ServingsExport.Serving(amount: 200, timestamp: try instant(utc, 2026, 3, 5, 8)),
            ServingsExport.Serving(amount: 100, timestamp: try instant(utc, 2026, 3, 1, 8)),
            ServingsExport.Serving(amount: 300, timestamp: try instant(utc, 2026, 3, 9, 8)),
        ]
        let lines = text(try file(rows, today: try instant(utc, 2026, 11, 1), calendar: utc))
            .components(separatedBy: "\r\n")
        #expect(Array(lines[1...3]) == ["2026-03-01,08:00,100,water", "2026-03-05,08:00,200,water", "2026-03-09,08:00,300,water"])
    }

    /// As History reads it: the wall clock in the zone the phone is in now (D6).
    @Test func aRowReadsItsInstantInTheCalendarsZone() throws {
        let utc = try calendar("UTC")
        let moment = try instant(utc, 2026, 6, 15, 3, 30)
        let rows = [ServingsExport.Serving(amount: 250, timestamp: moment)]
        let paris = try calendar("Europe/Paris"), angeles = try calendar("America/Los_Angeles")
        #expect(text(try file(rows, today: moment, calendar: paris)).contains("2026-06-15,05:30,250"))
        #expect(text(try file(rows, today: moment, calendar: angeles)).contains("2026-06-14,20:30,250"))
    }

    /// The clocks go back on 1 November 2026 in Los Angeles: 01:30 happens twice, an hour apart.
    @Test func bothRowsOfARepeatedHourAreKept() throws {
        let utc = try calendar("UTC"), angeles = try calendar("America/Los_Angeles")
        let rows = [
            ServingsExport.Serving(amount: 250, timestamp: try instant(utc, 2026, 11, 1, 8, 30)),
            ServingsExport.Serving(amount: 500, timestamp: try instant(utc, 2026, 11, 1, 9, 30)),
        ]
        let lines = text(try file(rows, today: try instant(utc, 2026, 11, 1, 20), calendar: angeles))
            .components(separatedBy: "\r\n")
        #expect(lines[1] == "2026-11-01,01:30,250,water")
        #expect(lines[2] == "2026-11-01,01:30,500,water")
    }

    @Test func aServingAtMidnightBelongsToTheDayItStarts() throws {
        let utc = try calendar("UTC")
        let rows = [
            ServingsExport.Serving(amount: 100, timestamp: try instant(utc, 2026, 3, 3, 23, 59, 59)),
            ServingsExport.Serving(amount: 200, timestamp: try instant(utc, 2026, 3, 4, 0, 0, 0)),
        ]
        let lines = text(try file(rows, today: try instant(utc, 2026, 11, 1), calendar: utc))
            .components(separatedBy: "\r\n")
        #expect(lines[1] == "2026-03-03,23:59,100,water")
        #expect(lines[2] == "2026-03-04,00:00,200,water")
    }

    @Test func twoServingsInOneMinuteStayTwoRows() throws {
        let utc = try calendar("UTC")
        let moment = try instant(utc, 2026, 3, 3, 9, 14)
        let rows = [
            ServingsExport.Serving(amount: 250, timestamp: moment),
            ServingsExport.Serving(amount: 250, timestamp: moment.addingTimeInterval(20)),
        ]
        let export = try file(rows, today: moment, calendar: utc)
        #expect(export.count == 2)
        #expect(text(export).components(separatedBy: "\r\n").count == 4)
    }

    /// Never clamped and never grouped: the file is the record (D7). Nothing here sums, so nothing can overflow.
    @Test func anAmountIsWrittenAsStored() throws {
        let utc = try calendar("UTC")
        let moment = try instant(utc, 2026, 3, 3)
        let rows = [
            ServingsExport.Serving(amount: 100_000, timestamp: moment),
            ServingsExport.Serving(amount: Int.max, timestamp: moment.addingTimeInterval(60)),
        ]
        let body = text(try file(rows, today: moment, calendar: utc))
        #expect(body.contains(",100000,water\r\n"))
        #expect(body.contains(",\(Int.max),water\r\n"))
    }

    /// 02:00 UTC on the 1st is still the 31st in Los Angeles.
    @Test func theNameCarriesTodaysDayOnTheCalendar() throws {
        let utc = try calendar("UTC"), angeles = try calendar("America/Los_Angeles")
        let today = try instant(utc, 2026, 11, 1, 2)
        let rows = [ServingsExport.Serving(amount: 250, timestamp: today)]
        #expect(try file(rows, today: today, calendar: utc).name == "WaterBuddy-2026-11-01.csv")
        #expect(try file(rows, today: today, calendar: angeles).name == "WaterBuddy-2026-10-31.csv")
    }

    @Test func theSummaryCountsTheFile() throws {
        let utc = try calendar("UTC")
        let early = try instant(utc, 2026, 3, 3), middle = try instant(utc, 2026, 4, 4), late = try instant(utc, 2026, 5, 5)
        let rows = [late, early, middle].map { ServingsExport.Serving(amount: 250, timestamp: $0) }
        let export = try file(rows, today: late, calendar: utc)
        #expect(export.count == 3)
        #expect(export.first == early)
        #expect(export.last == late)
    }

    @Test func noRowsIsNothingToExport() throws {
        let utc = try calendar("UTC")
        #expect(ServingsExport.outcome(of: [], today: .distantPast, calendar: utc) == .nothing)
    }

    /// A failed read is never handed over as an empty history (rule `20-state`).
    @Test func aFailedReadIsNotNothing() throws {
        let utc = try calendar("UTC")
        #expect(ServingsExport.outcome(of: nil, today: .distantPast, calendar: utc) == .unreadable)
    }

    /// Fixed in every language: a format, not copy (D3).
    @Test func theFileDoesNotFollowACalendarsLocale() throws {
        let plain = try calendar("UTC")
        let moment = try instant(plain, 2026, 3, 3, 9, 14)
        let rows = [ServingsExport.Serving(amount: 1_250, timestamp: moment)]
        let expected = try file(rows, today: moment, calendar: plain)
        for locale in ["ru_RU", "uz_UZ", "ar_SA"] {
            #expect(try file(rows, today: moment, calendar: try calendar("UTC", locale: locale)).data == expected.data)
        }
    }

    /// Five years at eight a day.
    @Test func aLongHistoryLosesNoRow() throws {
        let utc = try calendar("UTC")
        let start = try instant(utc, 2021, 1, 1, 8)
        let rows = (0..<15_000).map {
            ServingsExport.Serving(amount: 250, timestamp: start.addingTimeInterval(Double($0) * 10_800))
        }
        let export = try file(rows.reversed(), today: start, calendar: utc)
        let lines = text(export).components(separatedBy: "\r\n")
        #expect(export.count == 15_000)
        #expect(lines.count == 15_002)
        #expect(lines[1] == "2021-01-01,08:00,250,water")
        #expect(lines[15_000] == "2026-02-19,05:00,250,water")
    }

    private func previewed(servings: Int) throws -> ServingsExport {
        let utc = try calendar("UTC")
        let start = try instant(utc, 2026, 6, 3, 8)
        let rows = (0..<servings).map {
            ServingsExport.Serving(amount: 250 + $0, timestamp: start.addingTimeInterval(Double($0) * 3_600))
        }
        return try file(rows, today: start, calendar: utc)
    }

    /// The sheet says it shows what will leave, so what it shows is cut from the bytes, not written beside them.
    @Test func thePreviewIsTheFilesOwnFirstLines() throws {
        let export = try previewed(servings: 40)
        let text = try #require(String(data: export.data, encoding: .utf8))
        #expect(export.preview == Array(text.components(separatedBy: "\r\n").prefix(6)))
        #expect(export.preview == [
            "date,time,amount_ml,drink",
            "2026-06-03,08:00,250,water",
            "2026-06-03,09:00,251,water",
            "2026-06-03,10:00,252,water",
            "2026-06-03,11:00,253,water",
            "2026-06-03,12:00,254,water"
        ])
    }

    @Test func aShortFileIsPreviewedWhole() throws {
        let export = try previewed(servings: 3)
        #expect(export.preview.count == 4)
        #expect(export.moreServings == 0)
    }

    @Test func theMoreCountIsWhatThePreviewLeavesOut() throws {
        #expect(try previewed(servings: 5).moreServings == 0)
        #expect(try previewed(servings: 6).moreServings == 1)
        #expect(try previewed(servings: 1_204).moreServings == 1_199)
    }
}
