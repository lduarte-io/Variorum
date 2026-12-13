//
//  WingChoiceActs.swift
//  Variorum (shared: Mac + Mobile)
//
//  The wings' brain's acts on HER CHOICES (VX-1088 — Settings ▸ Wings): the
//  order, a wing's colour, its two switches and the Starred choice. The same
//  brain and the same one tracked read as the switcher's acts
//  (`WingsModel`): each act runs its one operation
//  (`Operations+WingChoices.swift`), re-reads, and on a refusal speaks the
//  operations layer's own words through the one status seam. A choice that
//  lands says nothing — the face changing is the answer (a setting's
//  posture).
//

import Foundation
import VariorumCore

extension WingsModel {
    /// Puts a wing right before or right after another in her order.
    func place(_ id: String, _ placement: WingOrder.Placement) async {
        await choose { try $0.placeWing(id, placement) }
    }

    /// The keyboard road of the drag: one place up in her order (nothing at
    /// the top).
    func moveUp(_ id: String) async {
        let ids = rows.map(\.id)
        guard let index = ids.firstIndex(of: id), index > 0 else { return }
        await place(id, .before(ids[index - 1]))
    }

    /// One place down in her order (nothing at the bottom).
    func moveDown(_ id: String) async {
        let ids = rows.map(\.id)
        guard let index = ids.firstIndex(of: id), index + 1 < ids.count else { return }
        await place(id, .after(ids[index + 1]))
    }

    /// Whether Move Up / Move Down can act on a wing (P-2: a door that
    /// cannot act is not offered).
    func canMove(_ id: String, up: Bool) -> Bool {
        let ids = rows.map(\.id)
        guard let index = ids.firstIndex(of: id) else { return false }
        return up ? index > 0 : index + 1 < ids.count
    }

    /// A wing's colour (nil returns it to its default).
    func setColor(_ id: String, _ color: TagColorChoice?) async {
        await choose { try $0.setWingColor(id, color) }
    }

    /// Whether a wing takes part in all-wings search and the All Wings Library.
    func setTakesPartInAll(_ id: String, _ on: Bool) async {
        await choose { try $0.setWingTakesPartInAll(id, on) }
    }

    /// Whether a wing's stars show in all-wings Starred.
    func setShownInAllStarred(_ id: String, _ on: Bool) async {
        await choose { try $0.setWingShownInAllStarred(id, on) }
    }

    /// What Starred in the sidebar lists.
    func setStarredScope(_ scope: StarredScope) async {
        await choose { try $0.setStarredScope(scope) }
    }

    /// The one road: the operation, then the re-read (a window whose read is
    /// not held still shows the change), a refusal said in the operations
    /// layer's words.
    private func choose(_ act: @escaping @Sendable (Operations) throws -> Void) async {
        do {
            try await session.runner.run { ops in try act(ops) }
            await load()
        } catch {
            session.status.refuse(refusalWords(error))
        }
    }
}
