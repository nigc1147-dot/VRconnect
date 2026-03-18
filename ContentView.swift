import SwiftUI
import ARKit
import CoreMotion

struct ContentView: View {
    @StateObject var vrManager = VRConnectionManager()
    @State var isConnected = false
    @State var serverIP: String = ""
    @State var serverPort: String = "5000"
    @State var showError = false
    @State var errorMessage = ""
    
    var body: some View {
        ZStack {
            if isConnected {
                VRVideoView(manager: vrManager)
                    .edgesIgnoringSafeArea(.all)
            } else {
                VStack(spacing: 30) {
                    VStack(spacing: 12) {
                        Image(systemName: "vr.glasses")
                            .font(.system(size: 60))
                            .foregroundColor(.blue)
                        
                        Text("VR Phone Connect")
                            .font(.title)
                            .fontWeight(.bold)
                        
                        Text("Connect your PC for VR gaming")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    .padding(.top, 40)
                    
                    VStack(spacing: 16) {
                        VStack(alignment: .leading) {
                            Text("PC IP Address")
                                .font(.caption)
                                .foregroundColor(.gray)
                            
                            TextField("192.168.1.100", text: $serverIP)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .keyboardType(.decimalPad)
                        }
                        
                        VStack(alignment: .leading) {
                            Text("Port")
                                .font(.caption)
                                .foregroundColor(.gray)
                            
                            TextField("5000", text: $serverPort)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .keyboardType(.numberPad)
                        }
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    
                    Button(action: {
                        if serverIP.isEmpty {
                            errorMessage = "Please enter a PC IP address"
                            showError = true
                            return
                        }
                        
                        vrManager.connect(to: serverIP, port: Int(serverPort) ?? 5000)
                        isConnected = true
                    }) {
                        Text("Connect to VR")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .cornerRadius(10)
                    }
                    
                    Spacer()
                }
                .padding()
            }
            
            if isConnected {
                VStack {
                    HStack {
                        Button(action: {
                            isConnected = false
                            vrManager.disconnect()
                        }) {
                            Text("✕")
                                .font(.headline)
                                .padding(12)
                                .background(Color.red.opacity(0.8))
                                .foregroundColor(.white)
                                .clipShape(Circle())
                        }
                        
                        Spacer()
                        
                        Text(vrManager.connectionStatus)
                            .font(.caption)
                            .foregroundColor(.white)
                            .padding(8)
                            .background(Color.black.opacity(0.5))
                            .cornerRadius(4)
                    }
                    .padding()
                    
                    Spacer()
                }
            }
        }
        .alert("Connection Error", isPresented: $showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
    }
}

#Preview {
    ContentView()
}
