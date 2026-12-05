import SwiftUI

/// Ask SwiftUI for the space left after the HUD has taken its actual Dynamic Type height.
struct GameBoardLayout: Layout {
    let geometry: BoardGeometry

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        geometry.size(for: geometry.tileSide(width: proposal.width, height: proposal.height))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let side = geometry.tileSide(width: bounds.width, height: bounds.height)
        let boardSize = geometry.size(for: side)
        let left = bounds.midX - boardSize.width / 2 + geometry.inset
        let top = bounds.midY - boardSize.height / 2 + geometry.inset
        let step = side + geometry.gap
        for (index, tile) in subviews.enumerated() {
            let point = CGPoint(x: left + CGFloat(index % geometry.columns) * step,
                                y: top + CGFloat(index / geometry.columns) * step)
            tile.place(at: point, anchor: .topLeading, proposal: ProposedViewSize(width: side, height: side))
        }
    }
}
