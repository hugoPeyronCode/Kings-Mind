//
//  KingsCellView.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 11/06/2026.
//

import SwiftUI

/// One board cell: flat region color underneath, content glyph on top.
/// Deliberately cheap — a 10×10 board is 100 of these. No .glassEffect,
/// no per-cell shadows beyond the king's: translucent fills over the
/// scrimmed background read the same at a fraction of the GPU cost.
struct KingsCellView: View {
  let state: CellDisplayState
  let size: CGFloat
  let row: Int
  let col: Int
  let regionIndex: Int
  let regionLetter: String
  var showsLetter = false
  var isShaking = false
  var isSwept = false
  /// The final king pulses while the board takes its crown beat.
  var isCrowning = false

  @Environment(\.appTheme) private var theme

  var body: some View {
    ZStack {
      regionFill
      letterOverlay
      content
    }
    .frame(width: size, height: size)
    .animation(.smooth(duration: 0.18), value: state)
    // The placement pop lives on the persistent cell container — the glyph
    // itself is recreated on every state change, so a trigger there never fires.
    .keyframeAnimator(initialValue: 1.0, trigger: state == .king) { view, scale in
      view.scaleEffect(scale)
    } keyframes: { _ in
      KeyframeTrack {
        SpringKeyframe(1.07, duration: 0.12)
        SpringKeyframe(1.0, duration: 0.22)
      }
    }
    .keyframeAnimator(initialValue: 0.0, trigger: isSwept) { view, flash in
      view
        .overlay {
          Rectangle()
            .fill(.white.opacity(flash * 0.4))
            .allowsHitTesting(false)
        }
        .scaleEffect(1 + flash * 0.07)
    } keyframes: { _ in
      KeyframeTrack {
        LinearKeyframe(0.0, duration: 0.001)
        SpringKeyframe(1.0, duration: 0.1)
        SpringKeyframe(0.0, duration: 0.5)
      }
    }
    .modifier(ShakeEffect(travel: isShaking ? 1 : 0))
    .animation(isShaking ? .linear(duration: 0.45) : nil, value: isShaking)
    .accessibilityElement()
    .accessibilityLabel("Row \(row + 1), column \(col + 1), region \(regionLetter)")
    .accessibilityValue(accessibilityState)
  }

  // MARK: - Layers

  private var regionFill: some View {
    Rectangle()
      .fill(.black.opacity(theme.hasPhotoBackground ? 0.28 : 0.22))
      .overlay {
        Rectangle()
          .fill(RegionPalette.color(forRegion: regionIndex).opacity(0.62))
      }
      .overlay {
        // Wrong-placement flash: a truthful red wince while the cell shakes.
        Rectangle()
          .fill(.red.opacity(isShaking ? 0.38 : 0))
          .animation(Motion.snappy, value: isShaking)
      }
  }

  @ViewBuilder
  private var letterOverlay: some View {
    if showsLetter {
      Text(regionLetter)
        .font(.system(size: size * 0.26, weight: .black, design: .rounded))
        .foregroundStyle(.white.opacity(0.25))
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(size * 0.07)
    }
  }

  @ViewBuilder
  private var content: some View {
    switch state {
    case .empty:
      EmptyView()

    case .marked(let auto):
      Image(systemName: "xmark")
        .font(.system(size: size * 0.3, weight: .bold))
        .foregroundStyle(.white.opacity(auto ? 0.38 : 0.55))
        .transition(.opacity)

    case .king:
      Image(systemName: "crown.fill")
        .font(.system(size: size * 0.42, weight: .semibold))
        .foregroundStyle(.white)
        .shadow(color: .black.opacity(0.45), radius: 2, y: 1)
        .transition(.scale(scale: 0.5).combined(with: .opacity))
        .phaseAnimator(isCrowning ? [1.0, 1.18] : [1.0]) { view, scale in
          view.scaleEffect(scale)
        } animation: { _ in
          .easeInOut(duration: 0.3)
        }

    case .wrongCross:
      Image(systemName: "xmark")
        .font(.system(size: size * 0.34, weight: .heavy))
        .foregroundStyle(.red)
        .shadow(color: .black.opacity(0.4), radius: 1.5)
    }
  }

  // MARK: - Accessibility

  private var accessibilityState: String {
    switch state {
    case .empty: "empty"
    case .marked(let auto): auto ? "crossed out automatically" : "crossed out"
    case .king: "king"
    case .wrongCross: "eliminated, not the king"
    }
  }
}

/// A horizontal wiggle whose ends sit at zero offset, so snapping the
/// travel back without animation never jumps.
private struct ShakeEffect: GeometryEffect {
  var travel: Double

  var animatableData: Double {
    get { travel }
    set { travel = newValue }
  }

  func effectValue(size: CGSize) -> ProjectionTransform {
    ProjectionTransform(CGAffineTransform(translationX: sin(travel * .pi * 5) * 5, y: 0))
  }
}

#Preview {
  ZStack {
    Color.black.ignoresSafeArea()
    HStack(spacing: 2) {
      KingsCellView(state: .empty, size: 52, row: 0, col: 0, regionIndex: 0, regionLetter: "A", showsLetter: true)
      KingsCellView(state: .marked(auto: false), size: 52, row: 0, col: 1, regionIndex: 2, regionLetter: "C")
      KingsCellView(state: .marked(auto: true), size: 52, row: 0, col: 2, regionIndex: 3, regionLetter: "D")
      KingsCellView(state: .king, size: 52, row: 0, col: 3, regionIndex: 4, regionLetter: "E")
      KingsCellView(state: .wrongCross, size: 52, row: 0, col: 4, regionIndex: 7, regionLetter: "H")
    }
  }
}
