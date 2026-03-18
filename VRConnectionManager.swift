import Foundation
import CoreMotion
import Network

class VRConnectionManager: NSObject, ObservableObject {
    @Published var isConnected = false
    @Published var videoFrame: UIImage?
    @Published var connectionStatus = "Disconnected"
    @Published var fps: Int = 0
    
    private var motionManager = CMMotionManager()
    private var connection: NWConnection?
    private var queue = DispatchQueue(label: "com.vr.connection")
    private var receiveBuffer = Data()
    private var frameCount = 0
    private var lastFPSTime = Date()
    
    override init() {
        super.init()
        setupMotionTracking()
    }
    
    // MARK: - Connection Management
    func connect(to host: String, port: Int) {
        print("[VR] Attempting connection to \(host):\(port)")
        
        let endpoint = NWEndpoint.hostPort(
            host: NWEndpoint.Host(host),
            port: NWEndpoint.Port(rawValue: UInt16(port)) ?? 5000
        )
        
        let parameters = NWParameters.tcp
        parameters.requiredLocalNetwork = true
        
        connection = NWConnection(to: endpoint, using: parameters)
        
        connection?.stateUpdateHandler = { [weak self] state in
            DispatchQueue.main.async {
                switch state {
                case .ready:
                    print("[VR] Connection established")
                    self?.isConnected = true
                    self?.connectionStatus = "Connected"
                    self?.sendMotionData()
                    self?.receiveVideoStream()
                    
                case .failed(let error):
                    print("[VR] Connection failed: \(error)")
                    self?.isConnected = false
                    self?.connectionStatus = "Connection Failed"
                    
                case .cancelled:
                    print("[VR] Connection cancelled")
                    self?.isConnected = false
                    self?.connectionStatus = "Disconnected"
                    
                case .waiting(let error):
                    print("[VR] Waiting: \(error)")
                    self?.connectionStatus = "Connecting..."
                    
                default:
                    break
                }
            }
        }
        
        connection?.start(queue: queue)
    }
    
    func disconnect() {
        print("[VR] Disconnecting")
        connection?.cancel()
        motionManager.stopDeviceMotionUpdates()
        isConnected = false
        connectionStatus = "Disconnected"
    }
    
    // MARK: - Motion Tracking
    private func setupMotionTracking() {
        if motionManager.isDeviceMotionAvailable {
            motionManager.deviceMotionUpdateInterval = 1.0 / 60.0 // 60 FPS
        }
    }
    
    private func sendMotionData() {
        guard isConnected else { return }
        
        motionManager.startDeviceMotionUpdates(to: .main) { [weak self] motion, error in
            guard let motion = motion, error == nil else { return }
            
            let pitch = motion.attitude.pitch
            let yaw = motion.attitude.yaw
            let roll = motion.attitude.roll
            
            self?.sendMotionPacket(pitch: pitch, yaw: yaw, roll: roll)
        }
    }
    
    private func sendMotionPacket(pitch: Double, yaw: Double, roll: Double) {
        guard isConnected else { return }
        
        var data = Data()
        
        // Packet format: [type:1][pitch:4][yaw:4][roll:4]
        data.append(0x01) // Motion packet type
        data.append(contentsOf: withUnsafeBytes(of: Float(pitch)) { Data($0) })
        data.append(contentsOf: withUnsafeBytes(of: Float(yaw)) { Data($0) })
        data.append(contentsOf: withUnsafeBytes(of: Float(roll)) { Data($0) })
        
        connection?.send(content: data, completion: .contentProcessed { [weak self] error in
            if let error = error {
                print("[VR] Motion send error: \(error)")
                self?.isConnected = false
            }
        })
    }
    
    // MARK: - Video Streaming
    private func receiveVideoStream() {
        receiveMessage()
    }
    
    private func receiveMessage() {
        guard isConnected else { return }
        
        connection?.receive(minimumIncompleteLength: 1, maximumLength: 65536) { [weak self] data, _, isComplete, error in
            if let data = data, !data.isEmpty {
                self?.receiveBuffer.append(data)
                self?.processVideoData()
            }
            
            if !isComplete && error == nil && self?.isConnected == true {
                self?.receiveMessage()
            } else if let error = error {
                print("[VR] Receive error: \(error)")
                DispatchQueue.main.async {
                    self?.isConnected = false
                    self?.connectionStatus = "Connection Lost"
                }
            }
        }
    }
    
    private func processVideoData() {
        // Expected format: [size:4][jpegData]
        guard receiveBuffer.count >= 4 else { return }
        
        let sizeBytes = receiveBuffer.subdata(in: 0..<4)
        let size = UInt32(littleEndian: sizeBytes.withUnsafeBytes { $0.load(as: UInt32.self) })
        
        guard size > 0 && size < 10_000_000 else { // Max 10MB per frame
            print("[VR] Invalid frame size: \(size)")
            receiveBuffer.removeFirst(4)
            return
        }
        
        guard receiveBuffer.count >= 4 + Int(size) else { return }
        
        let imageData = receiveBuffer.subdata(in: 4..<(4 + Int(size)))
        receiveBuffer.removeFirst(4 + Int(size))
        
        if let image = UIImage(data: imageData) {
            DispatchQueue.main.async { [weak self] in
                self?.videoFrame = image
                self?.updateFPS()
            }
        }
        
        // Process next frame if available
        if receiveBuffer.count >= 4 {
            processVideoData()
        }
    }
    
    private func updateFPS() {
        frameCount += 1
        let now = Date()
        let elapsed = now.timeIntervalSince(lastFPSTime)
        
        if elapsed >= 1.0 {
            fps = Int(Double(frameCount) / elapsed)
            frameCount = 0
            lastFPSTime = now
            print("[VR] FPS: \(fps)")
        }
    }
}
