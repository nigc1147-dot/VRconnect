import SwiftUI

struct VRVideoView: UIViewControllerRepresentable {
    @ObservedObject var manager: VRConnectionManager
    
    func makeUIViewController(context: Context) -> VRVideoViewController {
        let controller = VRVideoViewController()
        controller.manager = manager
        return controller
    }
    
    func updateUIViewController(_ uiViewController: VRVideoViewController, context: Context) {
        uiViewController.updateImage(manager.videoFrame)
    }
}

class VRVideoViewController: UIViewController {
    var manager: VRConnectionManager?
    private let imageView = UIImageView()
    private let leftEyeView = UIView()
    private let rightEyeView = UIView()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = .black
        setupVRDisplay()
        startDeviceMotionListening()
    }
    
    private func setupVRDisplay() {
        // Create side-by-side stereoscopic view
        let screenWidth = UIScreen.main.bounds.width
        let screenHeight = UIScreen.main.bounds.height
        let eyeWidth = screenWidth / 2
        
        // Left eye view
        leftEyeView.frame = CGRect(x: 0, y: 0, width: eyeWidth, height: screenHeight)
        leftEyeView.backgroundColor = .black
        leftEyeView.clipsToBounds = true
        view.addSubview(leftEyeView)
        
        // Right eye view
        rightEyeView.frame = CGRect(x: eyeWidth, y: 0, width: eyeWidth, height: screenHeight)
        rightEyeView.backgroundColor = .black
        rightEyeView.clipsToBounds = true
        view.addSubview(rightEyeView)
        
        // Full image view (we'll crop it for each eye)
        imageView.frame = view.bounds
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        view.addSubview(imageView)
        
        // Lock orientation to landscape
        AppDelegate.orientationLock = .landscape
    }
    
    func updateImage(_ image: UIImage?) {
        DispatchQueue.main.async { [weak self] in
            self?.imageView.image = image
            self?.updateEyeViews()
        }
    }
    
    private func updateEyeViews() {
        guard let image = imageView.image else { return }
        
        let leftEyeView = UIImageView(image: image)
        leftEyeView.contentMode = .scaleAspectFill
        leftEyeView.frame = CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width / 2, height: UIScreen.main.bounds.height)
        
        let rightEyeView = UIImageView(image: image)
        rightEyeView.contentMode = .scaleAspectFill
        rightEyeView.frame = CGRect(x: UIScreen.main.bounds.width / 2, y: 0, width: UIScreen.main.bounds.width / 2, height: UIScreen.main.bounds.height)
        
        // Clear previous subviews
        self.leftEyeView.subviews.forEach { $0.removeFromSuperview() }
        self.rightEyeView.subviews.forEach { $0.removeFromSuperview() }
        
        self.leftEyeView.addSubview(leftEyeView)
        self.rightEyeView.addSubview(rightEyeView)
    }
    
    private func startDeviceMotionListening() {
        // Motion data is already being sent from VRConnectionManager
        // This is just for local visual feedback if needed
    }
    
    deinit {
        AppDelegate.orientationLock = .all
    }
}
