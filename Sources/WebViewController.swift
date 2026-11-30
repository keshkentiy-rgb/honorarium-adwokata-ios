import UIKit
import WebKit

/// Оболонка навколо вебверсії калькулятора.
/// Логіка та розрахунки живуть на сайті, тому оновлення Методики
/// доходять до застосунку без нової збірки.
final class WebViewController: UIViewController {

    private enum Config {
        static let startURL = URL(string: "https://honorarium-adwokata.netlify.app/")!
        static let allowedHost = "honorarium-adwokata.netlify.app"
    }

    private var webView: WKWebView!
    private let refreshControl = UIRefreshControl()
    private let progressBar = UIProgressView(progressViewStyle: .bar)
    private var progressObservation: NSKeyValueObservation?

    private lazy var offlineView: OfflineView = {
        let view = OfflineView()
        view.onRetry = { [weak self] in self?.reload() }
        view.isHidden = true
        return view
    }()

    // MARK: - Життєвий цикл

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.navy
        setUpWebView()
        setUpProgressBar()
        setUpOfflineView()
        load()
    }

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        UIDevice.current.userInterfaceIdiom == .pad ? .all : .portrait
    }

    deinit { progressObservation?.invalidate() }

    // MARK: - Побудова інтерфейсу

    private func setUpWebView() {
        let configuration = WKWebViewConfiguration()
        // Постійне сховище: профіль адвоката і збережені розрахунки
        // переживають перезапуск застосунку.
        configuration.websiteDataStore = .default()
        configuration.allowsInlineMediaPlayback = true
        configuration.defaultWebpagePreferences.allowsContentJavaScript = true
        // Позначка застосунку в User-Agent: сторінка може відрізнити
        // запуск з AltStore від звичайного Safari.
        configuration.applicationNameForUserAgent = "KLFHonorariumIOS/1.0"

        webView = WKWebView(frame: .zero, configuration: configuration)
        webView.translatesAutoresizingMaskIntoConstraints = false
        webView.navigationDelegate = self
        webView.uiDelegate = self
        webView.allowsBackForwardNavigationGestures = true
        webView.backgroundColor = Theme.cream
        webView.scrollView.backgroundColor = Theme.cream
        webView.scrollView.contentInsetAdjustmentBehavior = .never

        refreshControl.tintColor = Theme.gold
        refreshControl.addTarget(self, action: #selector(handlePullToRefresh), for: .valueChanged)
        webView.scrollView.refreshControl = refreshControl

        view.addSubview(webView)
        NSLayoutConstraint.activate([
            webView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            webView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            webView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor)
        ])
    }

    private func setUpProgressBar() {
        progressBar.translatesAutoresizingMaskIntoConstraints = false
        progressBar.progressTintColor = Theme.gold
        progressBar.trackTintColor = .clear
        progressBar.alpha = 0
        view.addSubview(progressBar)
        NSLayoutConstraint.activate([
            progressBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            progressBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            progressBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            progressBar.heightAnchor.constraint(equalToConstant: 2)
        ])

        progressObservation = webView.observe(\.estimatedProgress, options: [.new]) { [weak self] webView, _ in
            let value = Float(webView.estimatedProgress)
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.progressBar.setProgress(value, animated: true)
                UIView.animate(withDuration: 0.2) {
                    self.progressBar.alpha = (value > 0 && value < 1) ? 1 : 0
                }
            }
        }
    }

    private func setUpOfflineView() {
        offlineView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(offlineView)
        NSLayoutConstraint.activate([
            offlineView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            offlineView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            offlineView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            offlineView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
    }

    // MARK: - Завантаження

    private func load() {
        webView.load(URLRequest(url: Config.startURL))
    }

    private func reload() {
        offlineView.isHidden = true
        if webView.url == nil {
            load()
        } else {
            webView.reload()
        }
    }

    @objc private func handlePullToRefresh() {
        webView.reload()
    }

    private func openExternally(_ url: URL) {
        UIApplication.shared.open(url, options: [:], completionHandler: nil)
    }
}

// MARK: - WKNavigationDelegate

extension WebViewController: WKNavigationDelegate {

    func webView(_ webView: WKWebView,
                 decidePolicyFor navigationAction: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {

        guard let url = navigationAction.request.url else {
            decisionHandler(.allow)
            return
        }

        let scheme = (url.scheme ?? "").lowercased()

        // Пошта, телефон, карти і таке інше - системним застосунком.
        if scheme != "http" && scheme != "https" {
            if UIApplication.shared.canOpenURL(url) {
                openExternally(url)
                decisionHandler(.cancel)
            } else {
                decisionHandler(.cancel)
            }
            return
        }

        // Усе поза межами калькулятора відкриваємо в Safari,
        // щоб застосунок не перетворювався на браузер.
        if let host = url.host, host != Config.allowedHost {
            openExternally(url)
            decisionHandler(.cancel)
            return
        }

        decisionHandler(.allow)
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        refreshControl.endRefreshing()
        offlineView.isHidden = true
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        handleFailure(error)
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        handleFailure(error)
    }

    private func handleFailure(_ error: Error) {
        refreshControl.endRefreshing()
        progressBar.alpha = 0

        let code = (error as NSError).code
        // -999 - навігацію скасовано нами ж, це не помилка.
        guard code != NSURLErrorCancelled else { return }

        // Якщо сторінка вже показана, не затуляємо її: сервісний
        // працівник міг віддати кешовану версію.
        if webView.url != nil && !webView.isLoading && webView.estimatedProgress > 0.9 { return }

        offlineView.isHidden = false
    }
}

// MARK: - WKUIDelegate

extension WebViewController: WKUIDelegate {

    /// Посилання з target="_blank" не створюють нового вікна,
    /// а відкриваються у тому самому вебпереглядачі.
    func webView(_ webView: WKWebView,
                 createWebViewWith configuration: WKWebViewConfiguration,
                 for navigationAction: WKNavigationAction,
                 windowFeatures: WKWindowFeatures) -> WKWebView? {
        if navigationAction.targetFrame == nil, let url = navigationAction.request.url {
            if url.host == Config.allowedHost {
                webView.load(URLRequest(url: url))
            } else {
                openExternally(url)
            }
        }
        return nil
    }

    func webView(_ webView: WKWebView,
                 runJavaScriptAlertPanelWithMessage message: String,
                 initiatedByFrame frame: WKFrameInfo,
                 completionHandler: @escaping () -> Void) {
        present(alert(message: message, actions: [
            UIAlertAction(title: "OK", style: .default) { _ in completionHandler() }
        ]), animated: true)
    }

    func webView(_ webView: WKWebView,
                 runJavaScriptConfirmPanelWithMessage message: String,
                 initiatedByFrame frame: WKFrameInfo,
                 completionHandler: @escaping (Bool) -> Void) {
        present(alert(message: message, actions: [
            UIAlertAction(title: "Anuluj", style: .cancel) { _ in completionHandler(false) },
            UIAlertAction(title: "OK", style: .default) { _ in completionHandler(true) }
        ]), animated: true)
    }

    private func alert(message: String, actions: [UIAlertAction]) -> UIAlertController {
        let controller = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        actions.forEach { controller.addAction($0) }
        return controller
    }
}
