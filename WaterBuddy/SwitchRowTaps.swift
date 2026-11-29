//
//  SwitchRowTaps.swift
//  WaterBuddy
//
//  Created by Sardor Allaberganov on 28/11/26.
//

import SwiftUI

/// A switch row's taps, taken by a clear `Button` laid over the row (#229, #232). Settings' three switches —
/// *Smart reminders*, *Apple Health* and *Only when behind* — each carry one, and so does the caffeine sheet's
/// *Cut-off reminder*: a second screen wanted it, so it left `SettingsView.swift` for a file of its own (rule
/// `50-views`; spec `2026-11-28-caffeine-design.md` §6).
///
/// On iOS 27.0 a SwiftUI switch drops a quick tap its app reads only after the finger has lifted — a main thread
/// busy for some 140 ms — and a `Button` keeps one. On 2026-11-21 three such taps on *Only when behind*, read
/// 142–302 ms late, changed nothing; a 0.3 s press read at once opened the paywall; and in the same run a `Button`
/// kept a tap read 151 ms late. The two UI tests that tap that switch failed exactly so under load, and the tap was
/// a person's too, not only XCUITest's.
///
/// The overlay toggles the binding the `Toggle` draws, so the row runs one setter however it is reached, and it is
/// hidden from VoiceOver: the `Toggle` stays the row's one element, spoken and activated as before. The whole row
/// is the target now, the title included (rule `65-accessibility`).
struct SwitchRowTaps: ViewModifier {
    let isOn: Binding<Bool>

    func body(content: Content) -> some View {
        content.overlay {
            Button {
                isOn.wrappedValue.toggle()
            } label: {
                Color.clear
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHidden(true)
        }
    }
}

extension View {
    /// Lays ``SwitchRowTaps`` over a switch's row.
    func takesQuickTaps(_ isOn: Binding<Bool>) -> some View {
        modifier(SwitchRowTaps(isOn: isOn))
    }
}
