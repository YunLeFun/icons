import Foundation
import SwiftUI

#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

private final class YunleIconCache: @unchecked Sendable {
    static let shared = YunleIconCache()

    #if canImport(UIKit)
    let uiImages = NSCache<NSString, UIImage>()
    #elseif canImport(AppKit)
    let nsImages = NSCache<NSString, NSImage>()
    #endif
}

/// Offline loader for canonical YunLeFun product app icons bundled in `YunleIcons`.
public enum YunleIconsBundle {
    /// Locate the bundled 256×256 PNG URL for a typed ``YunleProductIcon``.
    public static func pngURL(for icon: YunleProductIcon) -> URL? {
        Bundle.module.url(
            forResource: icon.rawValue,
            withExtension: "png",
            subdirectory: "AppIcons"
        )
    }

    #if canImport(UIKit)
    /// Load and cache a `UIImage` for a canonical icon key (accepts optional `ylf:` prefix).
    public static func uiImage(for iconKey: String) -> UIImage? {
        guard let icon = YunleProductIcon(iconKey: iconKey) else { return nil }
        let cacheKey = icon.rawValue as NSString
        if let cached = YunleIconCache.shared.uiImages.object(forKey: cacheKey) {
            return cached
        }
        guard let url = pngURL(for: icon),
              let data = try? Data(contentsOf: url),
              let image = UIImage(data: data)
        else {
            return nil
        }
        YunleIconCache.shared.uiImages.setObject(image, forKey: cacheKey)
        return image
    }
    #elseif canImport(AppKit)
    /// Load and cache an `NSImage` for a canonical icon key (accepts optional `ylf:` prefix).
    public static func nsImage(for iconKey: String) -> NSImage? {
        guard let icon = YunleProductIcon(iconKey: iconKey) else { return nil }
        let cacheKey = icon.rawValue as NSString
        if let cached = YunleIconCache.shared.nsImages.object(forKey: cacheKey) {
            return cached
        }
        guard let url = pngURL(for: icon),
              let image = NSImage(contentsOf: url)
        else {
            return nil
        }
        YunleIconCache.shared.nsImages.setObject(image, forKey: cacheKey)
        return image
    }
    #endif

    /// Load a SwiftUI `Image` from the bundled catalog when the icon key is registered.
    public static func image(for iconKey: String) -> Image? {
        #if canImport(UIKit)
        guard let uiImage = uiImage(for: iconKey) else { return nil }
        return Image(uiImage: uiImage)
        #elseif canImport(AppKit)
        guard let nsImage = nsImage(for: iconKey) else { return nil }
        return Image(nsImage: nsImage)
        #else
        return nil
        #endif
    }
}

/// Shared Apple Squircle app icon renderer backed by `YunleIcons` offline assets,
/// optional safe HTTPS URL fallback, and a tinted SF Symbol placeholder.
@MainActor
public struct YunleAppIconView: View {
    public let iconKey: String?
    public let iconURL: URL?
    public let fallbackSystemName: String
    public let fallbackTint: Color
    public let size: CGFloat
    public let cornerRadiusRatio: CGFloat

    public init(
        iconKey: String? = nil,
        iconURL: URL? = nil,
        fallbackSystemName: String = "app.fill",
        fallbackTint: Color = .accentColor,
        size: CGFloat = 40,
        cornerRadiusRatio: CGFloat = 0.225
    ) {
        self.iconKey = iconKey
        self.iconURL = iconURL
        self.fallbackSystemName = fallbackSystemName
        self.fallbackTint = fallbackTint
        self.size = size
        self.cornerRadiusRatio = cornerRadiusRatio
    }

    private var safeRemoteURL: URL? {
        guard let iconURL,
              iconURL.scheme?.lowercased() == "https",
              let host = iconURL.host,
              !host.isEmpty
        else {
            return nil
        }
        return iconURL
    }

    private var iconShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: size * cornerRadiusRatio, style: .continuous)
    }

    public var body: some View {
        Group {
            if let iconKey, let bundled = YunleIconsBundle.image(for: iconKey) {
                bundled
                    .resizable()
                    .scaledToFill()
                    .frame(width: size, height: size)
                    .clipShape(iconShape)
                    .overlay(
                        iconShape.strokeBorder(Color.primary.opacity(0.08), lineWidth: 0.5)
                    )
            } else if let remoteURL = safeRemoteURL {
                AsyncImage(url: remoteURL) { phase in
                    switch phase {
                    case let .success(loaded):
                        loaded
                            .resizable()
                            .scaledToFill()
                            .frame(width: size, height: size)
                            .clipShape(iconShape)
                            .overlay(
                                iconShape.strokeBorder(Color.primary.opacity(0.08), lineWidth: 0.5)
                            )
                    case .empty, .failure:
                        fallbackView
                    @unknown default:
                        fallbackView
                    }
                }
            } else {
                fallbackView
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }

    private var fallbackView: some View {
        ZStack {
            iconShape
                .fill(fallbackTint.opacity(0.14))
            Image(systemName: fallbackSystemName)
                .font(.system(size: size * 0.48, weight: .semibold))
                .foregroundStyle(fallbackTint)
        }
        .frame(width: size, height: size)
    }
}
