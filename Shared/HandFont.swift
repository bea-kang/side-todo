import SwiftUI
import CoreText

/// Nanum Pen Script (SIL Open Font License), bundled in Resources/Fonts.
enum HandFont {
    static let postScriptName = "NanumPen-Regular"

    static func register() {
        guard let url = Bundle.main.url(forResource: "NanumPenScript-Regular", withExtension: "ttf") else { return }
        CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
    }
}

extension Font {
    static func hand(_ size: CGFloat) -> Font { .custom(HandFont.postScriptName, size: size) }
}
