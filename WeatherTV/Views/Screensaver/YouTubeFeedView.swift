import SwiftUI
import WebKit

/// Full-screen YouTube player embedding the Weather Nation channel.
/// Third screensaver phase.
struct YouTubeFeedView: View {
    // Weather Nation channel — recent uploads playlist
    // Channel ID: UCx3FcItiMWuGYkMR7RuSVyg
    private let channelUsername = "WeatherNation"

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            YouTubeWebView(channelUsername: channelUsername)
                .ignoresSafeArea()

            // Top overlay with channel info
            VStack {
                HStack {
                    HStack(spacing: 10) {
                        Image(systemName: "play.tv.fill")
                            .font(.title2)
                            .foregroundStyle(.white)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Weather Nation")
                                .font(.headline)
                                .foregroundStyle(.white)
                            Text("Live Weather Coverage")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.7))
                        }
                    }
                    .padding(14)
                    .background(.ultraThinMaterial)
                    .cornerRadius(14)

                    Spacer()
                }
                .padding(30)

                Spacer()
            }
        }
    }
}

// MARK: - WKWebView Wrapper

private struct YouTubeWebView: UIViewRepresentable {
    let channelUsername: String

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = context.coordinator
        webView.scrollView.isScrollEnabled = false
        webView.backgroundColor = .black
        webView.isOpaque = true

        loadYouTube(in: webView)
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator() }

    private func loadYouTube(in webView: WKWebView) {
        // Embed the channel's user_uploads playlist with autoplay
        // Using an HTML wrapper for better autoplay support on tvOS
        let embedURL = "https://www.youtube.com/embed?listType=user_uploads&list=\(channelUsername)&autoplay=1&mute=0&controls=1&modestbranding=1&rel=0"

        let html = """
        <!DOCTYPE html>
        <html>
        <head>
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <style>
          * { margin: 0; padding: 0; background: black; }
          body { background: black; width: 100vw; height: 100vh; overflow: hidden; }
          iframe {
            position: fixed;
            top: 0; left: 0;
            width: 100vw; height: 100vh;
            border: none;
          }
        </style>
        </head>
        <body>
        <iframe
          src="\(embedURL)"
          allow="autoplay; fullscreen"
          allowfullscreen>
        </iframe>
        </body>
        </html>
        """

        webView.loadHTMLString(html, baseURL: URL(string: "https://www.youtube.com"))
    }

    // MARK: - Coordinator

    final class Coordinator: NSObject, WKNavigationDelegate {
        func webView(
            _ webView: WKWebView,
            decidePolicyFor navigationAction: WKNavigationAction,
            decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
        ) {
            // Allow YouTube and Google domains
            if let host = navigationAction.request.url?.host,
               host.contains("youtube") || host.contains("google") || host.contains("ytimg") || host.contains("googlevideo") {
                decisionHandler(.allow)
            } else if navigationAction.navigationType == .other {
                // Allow initial load and iframes
                decisionHandler(.allow)
            } else {
                decisionHandler(.allow)
            }
        }
    }
}
