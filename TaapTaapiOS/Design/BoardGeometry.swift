import Foundation

/// Measurements are in points. An unspecified height requests the smallest playable board.
struct BoardGeometry {
    let columns: Int
    let rows: Int
    let gap: CGFloat
    let inset: CGFloat

    private let minimumSide: CGFloat = 44
    private let maximumSide: CGFloat = 120

    func tileSide(width: CGFloat?, height: CGFloat?) -> CGFloat {
        let horizontalSpace = 2 * inset + CGFloat(columns - 1) * gap
        let verticalSpace = 2 * inset + CGFloat(rows - 1) * gap
        let byWidth = width.map { ($0 - horizontalSpace) / CGFloat(columns) } ?? maximumSide
        let byHeight = height.map { ($0 - verticalSpace) / CGFloat(rows) } ?? minimumSide
        return max(minimumSide, min(maximumSide, byWidth, byHeight)).rounded(.down)
    }

    func size(for side: CGFloat) -> CGSize {
        CGSize(width: 2 * inset + CGFloat(columns) * side + CGFloat(columns - 1) * gap,
               height: 2 * inset + CGFloat(rows) * side + CGFloat(rows - 1) * gap)
    }
}
