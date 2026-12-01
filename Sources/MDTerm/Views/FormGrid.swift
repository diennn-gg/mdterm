import SwiftUI

/*
 * A two-column label/control layout that works on macOS 12, where SwiftUI's
 * Grid is unavailable. Every FormGridRow reports its label width and the
 * FormGrid sizes the label column to the widest one, so controls line up.
 */
struct FormGrid<Content: View>: View {
    var horizontalSpacing: CGFloat
    var verticalSpacing: CGFloat
    @ViewBuilder var content: Content

    @State private var labelWidth: CGFloat?

    var body: some View {
        VStack(alignment: .leading, spacing: verticalSpacing) {
            content
        }
        .environment(\.formGridLabelWidth, labelWidth)
        .environment(\.formGridHorizontalSpacing, horizontalSpacing)
        .onPreferenceChange(FormGridLabelWidthKey.self) { labelWidth = $0 }
    }
}

struct FormGridRow<Content: View>: View {
    private let label: String
    private let content: Content

    @Environment(\.formGridLabelWidth) private var labelWidth
    @Environment(\.formGridHorizontalSpacing) private var horizontalSpacing

    init(_ label: String, @ViewBuilder content: () -> Content) {
        self.label = label
        self.content = content()
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: horizontalSpacing) {
            Text(label)
                .fixedSize()
                .background(GeometryReader { proxy in
                    Color.clear.preference(key: FormGridLabelWidthKey.self, value: proxy.size.width)
                })
                .frame(width: labelWidth, alignment: .leading)
            content
        }
    }
}

private struct FormGridLabelWidthKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

private struct FormGridLabelWidthEnvironmentKey: EnvironmentKey {
    static let defaultValue: CGFloat? = nil
}

private struct FormGridHorizontalSpacingEnvironmentKey: EnvironmentKey {
    static let defaultValue: CGFloat = 14
}

extension EnvironmentValues {
    var formGridLabelWidth: CGFloat? {
        get { self[FormGridLabelWidthEnvironmentKey.self] }
        set { self[FormGridLabelWidthEnvironmentKey.self] = newValue }
    }

    var formGridHorizontalSpacing: CGFloat {
        get { self[FormGridHorizontalSpacingEnvironmentKey.self] }
        set { self[FormGridHorizontalSpacingEnvironmentKey.self] = newValue }
    }
}
