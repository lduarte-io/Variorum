//
//  QuietReceiptLine.swift
//  Variorum (Mac)
//
//  THE QUIET SLOT (R-Q5): the receipt line under the `.quiet` setting —
//  ONE view every bar composes, never a per-bar copy and never a second
//  `if setting` beside the centre's one routing rule. It renders
//  `StatusCenter.quietLine`; refusals and offers never reach it (they are
//  the shell toast's, under every setting), and under `.toast` or `.off`
//  it stays empty because the centre never writes it. One exception
//  (VX-676): a STANDING offer holds this line once its toast is gone, with
//  its door and its own small ✕ (`StatusCenter.lineItem` — under every
//  receipt style, since it is an offer, never a receipt).
//
//  ALWAYS MOUNTED, FADING RATHER THAN APPEARING: a `Text` that comes and
//  goes would change a bar's layout six seconds after every act — doors
//  moving under her cursor. The view is always in the row, carries the
//  empty string when there is nothing to say, and fades on the centre's
//  own clock.
//
//  WHAT "TAKES NO ROOM" MEANS — what the slot ASKS FOR: in the horizontal
//  bars (`CommitBar`'s three tiers, `TakesBottomBar`'s two arrangements) an
//  idle slot asks for ZERO WIDTH, so nothing in the row reflows for it; in
//  the VERTICAL composition (the book's sidebar note-box footer, its own
//  row) it asks for zero width but reserves ONE LINE'S HEIGHT (14 pt
//  measured), deliberately — the footer holds the word counts and the `?`
//  helper door, which must never move on a receipt.
//
//  ONE LINE, EVERYWHERE — no `lines` knob: a second line in the box's
//  ~200 pt column carries about one character (the receipt "Blocks joined —
//  ⌥⌘Z undoes it." measures 204 pt at `tokens.small`) and would shove the
//  counts row and the `?` door 14 pt on most receipts. The words truncate
//  at the column's edge and the whole sentence is one hover away (`help`).
//  Pinned, width-constrained:
//  `ConfirmationsSettingTests.theQuietSlotIsWeightlessUntilItSpeaks`.
//
//  IT YIELDS FIRST (`layoutPriority(-1)`): the counts, the doors and the `?`
//  take their ideal width first and the receipt takes what is left,
//  truncating to nothing at a narrow window rather than pushing anything
//  off the bar; `.toast` shows it whole. P-8's rule (a chrome text with
//  `fixedSize` carries a `lineLimit`) is met from its other side: a
//  `lineLimit` and no `fixedSize` at all.
//
//  IT IS SELECTABLE (`.textSelection(.enabled)`), as `StatusToast` and
//  `WriteTakesPanel`'s status slot are: a receipt naming an export path or
//  a block's name is worth copying. The hit-target is bounded — idle the
//  view has zero width, and speaking it sits at the bar's trailing end
//  where `layoutPriority(-1)` keeps it off every door.
//

import SwiftUI

struct QuietReceiptLine: View {
    /// The line's fade in and out (its arrival and leaving) — named so a bar
    /// that times something to it reads the one number (VX-409: the
    /// Bookcase's hint returns only after it).
    static let fade: Double = 0.18

    let status: StatusCenter
    let tokens: VoiceTokens
    /// A bar whose hint TEXT follows this slot (a reading bar's page line)
    /// asks for a hairline after a SPEAKING receipt, so its words — and its
    /// door's "Open ›" — never run into the hint's. Drawn only while it
    /// speaks: an idle slot still asks for zero width (the weightless
    /// claim). (The Bookcase's ⌘J · ⌘N hint asks for none: it yields while
    /// the line speaks — VX-409.)
    var separated = false
    /// Two notes side by side draw two bars, and a receipt is the app's
    /// sentence about ONE act: only the active pane's bar says it (`false`
    /// where the note's pane waits). The slot stays, asking for nothing.
    var speaks = true

    var body: some View {
        // VX-676: the line shows a quiet receipt while one speaks, else a
        // STANDING offer once its toast is gone (`StatusCenter.lineItem` — the
        // one rule; the AI's ask to show her something holds here).
        let item = speaks ? status.lineItem : nil
        HStack(spacing: 6) {
            Text(item?.text ?? "")
                .font(tokens.small)
                .foregroundStyle(tokens.muted)
                .lineLimit(1)
                // A receipt that carries a door (an AI write's "Open ›")
                // gives the door its width, so on a crowded bar it truncates
                // in the MIDDLE — the head says who, the tail keeps "⌥⌘Z
                // undoes" (the undo hint is never what the truncation eats).
                // Door-less receipts truncate at the tail.
                .truncationMode(item?.action == nil ? .tail : .middle)
                .multilineTextAlignment(.leading)
                .textSelection(.enabled)
                .help(item?.text ?? "")
            // A share receipt (VX-270) carries a SECOND
            // door — "Change…" beside "Revoke ›" — drawn before the act's own
            // door, the toast's order (`StatusToast`: secondary, then
            // action). Like the first, only while such a receipt speaks.
            if let secondary = item?.secondary {
                Button(secondary.label) {
                    status.clear()
                    secondary.perform()
                }
                .buttonStyle(.plain)
                .font(tokens.small)
                .foregroundStyle(tokens.accent)
                .lineLimit(1)
                .fixedSize()
                // Two doors side by side read as two in a mono voice too
                // (without it, Terminal's "Change… Revoke ›" runs together).
                .padding(.trailing, 4)
            }
            // A receipt may carry ONE action door (R-13nb-23) — an AI
            // write's "Open ›". Drawn only while such a receipt
            // speaks, so an idle slot still asks for zero width (the
            // weightless claim above holds); its keyboard road is ⌥⌘O.
            if let action = item?.action {
                Button(action.label) {
                    status.clear()
                    action.perform()
                }
                .buttonStyle(.plain)
                .font(tokens.small)
                .foregroundStyle(tokens.accent)
                .lineLimit(1)
                .fixedSize()
            }
            // VX-676: a STANDING offer's ✕, after its door, in the toast's
            // own face (muted, small). It ENDS the offer; nothing else here
            // draws one, so an idle or receipt line still asks for nothing more.
            if let dismiss = item?.dismiss {
                Button {
                    dismiss.perform()
                } label: {
                    Text("\u{2715}")
                }
                .buttonStyle(.plain)
                .font(tokens.small)
                .foregroundStyle(tokens.muted)
                .lineLimit(1)
                .fixedSize()
                .help(dismiss.label)
                .accessibilityLabel(dismiss.label)
            }
            if separated, item != nil {
                Rectangle()
                    .fill(tokens.line)
                    .frame(width: 1, height: 11)
                    .padding(.leading, 6)
                    .accessibilityHidden(true)
            }
        }
        .opacity(item == nil ? 0 : 1)
        .animation(.easeInOut(duration: Self.fade), value: item?.id)
        .accessibilityHidden(item == nil)
        .layoutPriority(-1)
    }
}
