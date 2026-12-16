// SPDX-License-Identifier: GPL-3.0-or-later
import CoreGraphics

/// Position the island inside the menu-bar screen's usable rectangle.
enum IslandPlacement {
    static func frame(in visible: CGRect, preferred: CGSize = CGSize(width: 420, height: 155)) -> CGRect? {
        guard visible.origin.x.isFinite, visible.origin.y.isFinite,
              visible.width.isFinite, visible.height.isFinite,
              preferred.width.isFinite, preferred.height.isFinite,
              visible.width > 0, visible.height > 0, preferred.width > 0, preferred.height > 0 else { return nil }
        let width = min(preferred.width, visible.width)
        let height = min(preferred.height, visible.height)
        return CGRect(x: visible.midX - width / 2, y: visible.maxY - height, width: width, height: height)
    }

    /// A moved island returns to its home position when dropped close to it.
    static func shouldSnap(_ frame: CGRect, home: CGRect, horizontal: CGFloat = 80, vertical: CGFloat = 48) -> Bool {
        abs(frame.midX - home.midX) <= horizontal && abs(frame.maxY - home.maxY) <= vertical
    }

    /// Keeps the top edge of a moved island where the user put it while its
    /// height changes, and keeps the whole island on the screen.
    static func floating(_ current: CGRect, size: CGSize, in visible: CGRect) -> CGRect? {
        guard current.origin.x.isFinite, current.origin.y.isFinite, current.width.isFinite, current.height.isFinite,
              visible.width > 0, visible.height > 0, size.width > 0, size.height > 0,
              size.width.isFinite, size.height.isFinite else { return nil }
        let width = min(size.width, visible.width)
        let height = min(size.height, visible.height)
        let x = min(max(current.minX, visible.minX), visible.maxX - width)
        let top = min(max(current.maxY, visible.minY + height), visible.maxY)
        return CGRect(x: x, y: top - height, width: width, height: height)
    }
}

/// Moving the island by its top bar. The app moves the window itself, so it
/// knows when a drag starts and ends.
enum IslandDragRules {
    /// Smaller movements count as a click, not as a drag.
    static let threshold: CGFloat = 3

    static func isDrag(from start: CGPoint, to point: CGPoint) -> Bool {
        hypot(point.x - start.x, point.y - start.y) >= threshold
    }

    /// The window follows the pointer by the distance it moved since the press.
    static func origin(_ origin: CGPoint, pressedAt start: CGPoint, pointer: CGPoint) -> CGPoint {
        CGPoint(x: origin.x + pointer.x - start.x, y: origin.y + pointer.y - start.y)
    }
}
