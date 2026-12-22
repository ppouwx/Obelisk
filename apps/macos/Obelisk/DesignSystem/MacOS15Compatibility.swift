import AppKit
import SwiftUI

/// macOS 15 (Sequoia) compatibility wrappers for macOS 26 Liquid Glass APIs.
/// Keeps native Liquid Glass on macOS 26+ while providing clean Material
/// equivalents on macOS 15.

struct ObeliskGlassContainer<Content: View>: View {
    let spacing: CGFloat
    @ViewBuilder let content: Content

    init(spacing: CGFloat = 6, @ViewBuilder content: () -> Content) {
        self.spacing = spacing
        self.content = content()
    }

    var body: some View {
        if #available(macOS 26, *) {
            GlassEffectContainer(spacing: spacing) {
                content
            }
        } else {
            content
        }
    }
}

extension View {
    @ViewBuilder
    func obeliskGlassEffect<S: InsettableShape>(
        clear: Bool = false,
        interactive: Bool = false,
        tint: Color? = nil,
        in shape: S
    ) -> some View {
        if #available(macOS 26, *) {
            if clear {
                self.glassEffect(.clear, in: shape)
            } else if let tint {
                self.glassEffect(.regular.tint(tint), in: shape)
            } else if interactive {
                self.glassEffect(.regular.interactive(), in: shape)
            } else {
                self.glassEffect(.regular, in: shape)
            }
        } else {
            self
                .background {
                    shape
                        .fill(clear ? AnyShapeStyle(.ultraThinMaterial.opacity(0.75)) : AnyShapeStyle(.ultraThinMaterial))
                        .overlay {
                            if let tint {
                                shape.fill(tint.opacity(0.18))
                            }
                        }
                        .overlay {
                            shape.strokeBorder(Color.white.opacity(0.16), lineWidth: 0.75)
                        }
                }
                .clipShape(shape)
        }
    }

    @ViewBuilder
    func obeliskBackgroundExtension() -> some View {
        if #available(macOS 26, *) {
            self.backgroundExtensionEffect()
        } else {
            self
        }
    }

    @ViewBuilder
    func obeliskGlassButton(prominent: Bool = false) -> some View {
        if #available(macOS 26, *) {
            if prominent {
                self.obeliskButtonStyle(.glassProminent)
            } else {
                self.obeliskButtonStyle(.glass)
            }
        } else {
            if prominent {
                self.obeliskButtonStyle(.borderedProminent)
                    .tint(ObeliskStyle.accent)
            } else {
                self.obeliskButtonStyle(.bordered)
            }
        }
    }
}
