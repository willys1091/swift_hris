import SwiftUI

struct TeamStatusAvatar: View {
    enum Indicator {
        case dot
        case ring
    }

    let member: TeamMember
    var size: CGFloat = 44
    var indicator = Indicator.dot

    var body: some View {
        switch indicator {
        case .dot:
            InitialsAvatar(name: member.name, photo: member.photo, size: size)
                .overlay(alignment: .bottomTrailing) {
                    if member.onLeave {
                        Circle()
                            .fill(TeamLeave.color)
                            .frame(width: 12, height: 12)
                            .padding(2)
                            .background(AppColors.surface, in: Circle())
                            .offset(x: 2, y: 2)
                            .accessibilityHidden(true)
                    }
                }
        case .ring:
            InitialsAvatar(name: member.name, photo: member.photo, size: size)
                .padding(3)
                .overlay {
                    if member.onLeave {
                        Circle()
                            .strokeBorder(TeamLeave.color, lineWidth: 3)
                            .accessibilityHidden(true)
                    }
                }
        }
    }
}
