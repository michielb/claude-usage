import SwiftUI

struct MenuBarView: View {
    let service: UsageService
    var settings: AppSettings? = nil

    var body: some View {
        if settings?.isCompactMode == true {
            Image(nsImage: ProgressBarRenderer.renderCompact())
        } else {
            switch service.state {
            case .needsSignIn, .authExpired:
                Image(systemName: "questionmark.circle")
            case .noSession:
                Image(nsImage: ProgressBarRenderer.renderCompact())
            case .ready, .loading, .reconnecting:
                // Keep showing the last-known bar during a quiet refresh/retry;
                // only fall back to "…" when we genuinely have nothing yet.
                if service.usage != nil {
                    // The 5-hour limit is gone for most accounts; show the
                    // 7-day total and the model-scoped weekly limit (e.g. Fable).
                    let segments = [
                        BarSegment(
                            utilization: service.sevenDayUtilization,
                            target: service.sevenDayTarget,
                            label: "7d"
                        )
                    ] + service.modelLimitRows.prefix(1).map {
                        BarSegment(utilization: $0.utilization, target: $0.target, label: $0.name)
                    }
                    Image(nsImage: ProgressBarRenderer.render(segments: segments))
                } else {
                    Text("C:…")
                }
            }
        }
    }
}
