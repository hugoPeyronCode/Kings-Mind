//
//  ModeCardView.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 10/06/2026.
//

import SwiftUI

/// One big swipeable card on the home carousel. The card sells the mode:
/// what it feels like, how long it takes, what you'll play. Tap to begin.
struct ModeCardView: View {
  let mood: Mood
  let action: () -> Void

  var body: some View {
    // Each card gets its own GlassEffectContainer: inside the app root's
    // shared container, neighboring card glass merged into one blob while
    // scrolling — isolating per card keeps the shapes crisp.
    GlassEffectContainer {
      Button(action: action) {
        VStack(alignment: .leading, spacing: 0) {
          HStack(alignment: .top) {
            iconBadge
            Spacer()
            durationPill
          }

          Spacer(minLength: 12)

          Text(mood.name)
            .font(.largeTitle)
            .fontWeight(.bold)
            .fontDesign(.rounded)
            .foregroundStyle(.white)
            .minimumScaleFactor(0.7)
            .lineLimit(1)

          Text(mood.tagline)
            .font(.subheadline)
            .fontDesign(.rounded)
            .foregroundStyle(.white.opacity(0.75))
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 4)

          HStack {
            ForEach(mood.metaChips, id: \.self) { chip in
              metaChip(chip)
            }
            Spacer()
            Image(systemName: "play.circle.fill")
              .font(.system(size: 38))
              .foregroundStyle(.white.opacity(0.9))
          }
          .padding(.top, 16)
        }
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: 320)
        .contentShape(.rect(cornerRadius: 32, style: .continuous))
      }
      .buttonStyle(.plain)
      .glassEffect(
        .regular.tint(mood.tint.opacity(0.25)),
        in: .rect(cornerRadius: 32, style: .continuous)
      )
    }
  }

  private var iconBadge: some View {
    Image(systemName: mood.icon)
      .font(.title)
      .fontWeight(.semibold)
      .foregroundStyle(.white)
      .frame(width: 64, height: 64)
      .background(mood.tint.opacity(0.4), in: .circle)
      .overlay {
        Circle().strokeBorder(.white.opacity(0.25), lineWidth: 1)
      }
  }

  private var durationPill: some View {
    Text(mood.durationLabel)
      .font(.caption)
      .fontWeight(.black)
      .fontDesign(.rounded)
      .foregroundStyle(.white.opacity(0.85))
      .padding(.horizontal, 12)
      .padding(.vertical, 6)
      .background(.black.opacity(0.25), in: .capsule)
  }

  private func metaChip(_ text: String) -> some View {
    Text(text)
      .font(.caption)
      .fontWeight(.semibold)
      .fontDesign(.rounded)
      .lineLimit(1)
      .fixedSize()
      .foregroundStyle(.white.opacity(0.9))
      .padding(.horizontal, 10)
      .padding(.vertical, 5)
      .background(.white.opacity(0.14), in: .capsule)
  }
}

#Preview {
  ZStack {
    ThemeBackgroundView(theme: ThemeCatalog.mountain)
    HStack(spacing: 18) {
      ModeCardView(mood: MoodCatalog.morningBoost) {}
      ModeCardView(mood: MoodCatalog.sleep) {}
    }
    .padding(.horizontal, 32)
  }
}
