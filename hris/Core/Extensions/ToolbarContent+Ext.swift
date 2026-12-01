import SwiftUI

extension ToolbarContent {
    /// `.sharedBackgroundVisibility(.hidden)` yang aman dipakai di bawah iOS 26.
    ///
    /// Kapsul Liquid Glass di balik item toolbar baru ada sejak iOS 26. Di
    /// bawahnya item toolbar memang sudah polos, jadi tidak ada yang perlu
    /// disembunyikan.
    @ToolbarContentBuilder
    func hidingSharedBackground() -> some ToolbarContent {
        if #available(iOS 26.0, *) {
            sharedBackgroundVisibility(.hidden)
        } else {
            self
        }
    }
}
