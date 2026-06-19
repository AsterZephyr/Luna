import SwiftUI
import WebKit

struct AnimatedCanvasView: UIViewRepresentable {
    let animationName: String
    var phase: CyclePhase?

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.isOpaque = false
        webView.backgroundColor = .clear
        webView.scrollView.isScrollEnabled = false
        webView.scrollView.bounces = false
        webView.isUserInteractionEnabled = false

        if let url = Bundle.main.url(forResource: animationName, withExtension: "html", subdirectory: "Animations") {
            webView.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        }

        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        if let phase {
            let phaseName: String
            switch phase {
            case .menstrual: phaseName = "menstrual"
            case .follicular: phaseName = "follicular"
            case .ovulation: phaseName = "ovulation"
            case .luteal: phaseName = "luteal"
            }
            webView.evaluateJavaScript("window.setPhase && window.setPhase('\(phaseName)')")
        }
    }
}
