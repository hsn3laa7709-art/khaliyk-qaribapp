import Flutter
import UIKit
import google_mobile_ads

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    
    // Register Native Ad Factories
    let listTileSmallFactory = ListTileNativeAdFactory(isSmall: true)
    FLTGoogleMobileAdsPlugin.registerNativeAdFactory(
        self,
        factoryId: "listTileSmall",
        nativeAdFactory: listTileSmallFactory
    )
    
    let listTileMediumFactory = ListTileNativeAdFactory(isSmall: false)
    FLTGoogleMobileAdsPlugin.registerNativeAdFactory(
        self,
        factoryId: "listTileMedium",
        nativeAdFactory: listTileMediumFactory
    )
    
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}

// --- Native Factory Implementation ---

class ListTileNativeAdFactory: NSObject, FLTNativeAdFactory {
    private var isSmall: Bool

    init(isSmall: Bool) {
        self.isSmall = isSmall
        super.init()
    }

    func createNativeAd(_ nativeAd: NativeAd,
                        customOptions: [AnyHashable : Any]? = nil) -> NativeAdView? {
        
        // Create the Native Ad View
        let nativeAdView = NativeAdView()
        nativeAdView.translatesAutoresizingMaskIntoConstraints = false
        nativeAdView.backgroundColor = .systemBackground // Ensure background is not transparent
        
        // -- UI Components --
        
        // Icon
        let iconView = UIImageView()
        iconView.translatesAutoresizingMaskIntoConstraints = false
        iconView.contentMode = .scaleAspectFit
        iconView.layer.cornerRadius = 4.0
        iconView.clipsToBounds = true
        nativeAdView.addSubview(iconView)
        nativeAdView.iconView = iconView
        
        // Headline
        let headlineView = UILabel()
        headlineView.translatesAutoresizingMaskIntoConstraints = false
        headlineView.font = UIFont.boldSystemFont(ofSize: 16)
        headlineView.textColor = .label
        headlineView.numberOfLines = 1
        nativeAdView.addSubview(headlineView)
        nativeAdView.headlineView = headlineView
        
        // Body
        let bodyView = UILabel()
        bodyView.translatesAutoresizingMaskIntoConstraints = false
        bodyView.font = UIFont.systemFont(ofSize: 14)
        bodyView.textColor = .secondaryLabel
        bodyView.numberOfLines = 2
        nativeAdView.addSubview(bodyView)
        nativeAdView.bodyView = bodyView
        
        // Call To Action
        let callToActionView = UIButton()
        callToActionView.translatesAutoresizingMaskIntoConstraints = false
        callToActionView.backgroundColor = .systemBlue
        callToActionView.setTitleColor(.white, for: .normal)
        callToActionView.titleLabel?.font = UIFont.boldSystemFont(ofSize: 14)
        callToActionView.layer.cornerRadius = 18.0 // Pill shape
        callToActionView.contentEdgeInsets = UIEdgeInsets(top: 8, left: 16, bottom: 8, right: 16)
        nativeAdView.addSubview(callToActionView)
        nativeAdView.callToActionView = callToActionView
        
        // Advertiser (Optional)
        let advertiserView = UILabel()
        advertiserView.translatesAutoresizingMaskIntoConstraints = false
        advertiserView.font = UIFont.systemFont(ofSize: 12)
        advertiserView.textColor = .secondaryLabel
        nativeAdView.addSubview(advertiserView)
        nativeAdView.advertiserView = advertiserView
        
        // Media View (Medium only)
        var mediaView: MediaView?
        if !isSmall {
            mediaView = MediaView()
            mediaView?.translatesAutoresizingMaskIntoConstraints = false
            mediaView?.contentMode = .scaleAspectFill
            mediaView?.clipsToBounds = true
            mediaView?.layer.cornerRadius = 8.0
            if let mv = mediaView {
                nativeAdView.addSubview(mv)
                nativeAdView.mediaView = mv
            }
        }
        
        // -- Constraints --
        
        if isSmall {
            // Layout: [Icon] [Details] [CTA]
            
            NSLayoutConstraint.activate([
                // Icon
                iconView.leadingAnchor.constraint(equalTo: nativeAdView.leadingAnchor, constant: 10),
                iconView.centerYAnchor.constraint(equalTo: nativeAdView.centerYAnchor),
                iconView.widthAnchor.constraint(equalToConstant: 50),
                iconView.heightAnchor.constraint(equalToConstant: 50),
                
                // CTA
                callToActionView.trailingAnchor.constraint(equalTo: nativeAdView.trailingAnchor, constant: -10),
                callToActionView.centerYAnchor.constraint(equalTo: nativeAdView.centerYAnchor),
                callToActionView.heightAnchor.constraint(equalToConstant: 36),
                
                // Headline
                headlineView.leadingAnchor.constraint(equalTo: iconView.trailingAnchor, constant: 10),
                headlineView.trailingAnchor.constraint(equalTo: callToActionView.leadingAnchor, constant: -10),
                headlineView.topAnchor.constraint(equalTo: iconView.topAnchor),
                
                // Body
                bodyView.leadingAnchor.constraint(equalTo: headlineView.leadingAnchor),
                bodyView.trailingAnchor.constraint(equalTo: headlineView.trailingAnchor),
                bodyView.topAnchor.constraint(equalTo: headlineView.bottomAnchor, constant: 4),
                bodyView.bottomAnchor.constraint(lessThanOrEqualTo: nativeAdView.bottomAnchor, constant: -10)
            ])
            
        } else {
            // Layout (Medium):
            // [MediaView]
            // [Icon] [Headline]
            //       [Advertiser/Body]
            // [CTA] (Bottom Right)
            
            guard let mediaView = mediaView else { return nativeAdView }
            
            NSLayoutConstraint.activate([
                // Media View
                mediaView.topAnchor.constraint(equalTo: nativeAdView.topAnchor, constant: 10),
                mediaView.leadingAnchor.constraint(equalTo: nativeAdView.leadingAnchor, constant: 10),
                mediaView.trailingAnchor.constraint(equalTo: nativeAdView.trailingAnchor, constant: -10),
                mediaView.heightAnchor.constraint(equalToConstant: 150),
                
                // Icon
                iconView.topAnchor.constraint(equalTo: mediaView.bottomAnchor, constant: 10),
                iconView.leadingAnchor.constraint(equalTo: nativeAdView.leadingAnchor, constant: 10),
                iconView.widthAnchor.constraint(equalToConstant: 40),
                iconView.heightAnchor.constraint(equalToConstant: 40),
                
                // Headline
                headlineView.topAnchor.constraint(equalTo: iconView.topAnchor),
                headlineView.leadingAnchor.constraint(equalTo: iconView.trailingAnchor, constant: 10),
                headlineView.trailingAnchor.constraint(equalTo: nativeAdView.trailingAnchor, constant: -10),
                
                // Body / Advertiser
                bodyView.topAnchor.constraint(equalTo: headlineView.bottomAnchor, constant: 4),
                bodyView.leadingAnchor.constraint(equalTo: headlineView.leadingAnchor),
                bodyView.trailingAnchor.constraint(equalTo: nativeAdView.trailingAnchor, constant: -100), // Leave space for CTA
                bodyView.bottomAnchor.constraint(lessThanOrEqualTo: nativeAdView.bottomAnchor, constant: -10),
                
                // CTA
                callToActionView.bottomAnchor.constraint(equalTo: nativeAdView.bottomAnchor, constant: -10),
                callToActionView.trailingAnchor.constraint(equalTo: nativeAdView.trailingAnchor, constant: -10),
                callToActionView.heightAnchor.constraint(equalToConstant: 36)
            ])
        }
        
        // -- Populate Data --
        
        if let icon = nativeAd.icon {
            iconView.image = icon.image
            iconView.isHidden = false
        } else {
            iconView.isHidden = true
        }
        
        headlineView.text = nativeAd.headline
        bodyView.text = nativeAd.body
        advertiserView.text = nativeAd.advertiser
        callToActionView.setTitle(nativeAd.callToAction, for: .normal)
        
        if let mediaView = nativeAdView.mediaView {
            mediaView.mediaContent = nativeAd.mediaContent
        }
        
        nativeAdView.nativeAd = nativeAd
        
        return nativeAdView
    }
}
