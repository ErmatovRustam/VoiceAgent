import SwiftUI

struct InlineTransformButton: View {
    
    let title: String
    let color: Color
    let disabled: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 11, weight: .semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
                .background(
                    Capsule()
                        .fill(color.opacity(disabled ? 0.08 : 0.15))
                )
        }
        .buttonStyle(.plain)
        .foregroundColor(disabled ? .gray : color)
        .disabled(disabled)
    }
}
