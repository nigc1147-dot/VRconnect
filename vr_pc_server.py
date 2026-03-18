import socket
import struct
import threading
import cv2
import numpy as np
from PIL import Image
import io
import time

class VRPCServer:
    def __init__(self, host='0.0.0.0', port=5000):
        self.host = host
        self.port = port
        self.server_socket = None
        self.client_socket = None
        self.running = False
        
    def start(self):
        self.server_socket = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
        self.server_socket.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
        self.server_socket.bind((self.host, self.port))
        self.server_socket.listen(1)
        self.running = True
        
        print(f"VR Server listening on {self.host}:{self.port}")
        
        try:
            while self.running:
                print("Waiting for client connection...")
                self.client_socket, address = self.server_socket.accept()
                print(f"Client connected from {address}")
                
                # Start sending video and receiving motion data
                threading.Thread(target=self.handle_client, daemon=True).start()
        except KeyboardInterrupt:
            self.stop()
    
    def handle_client(self):
        # Start video sender thread
        threading.Thread(target=self.send_video_stream, daemon=True).start()
        
        # Start motion data receiver
        self.receive_motion_data()
    
    def send_video_stream(self):
        """Capture and send video stream from screen to client"""
        import mss
        
        with mss.mss() as sct:
            monitor = sct.monitors[1]  # Primary monitor
            
            while self.running and self.client_socket:
                try:
                    # Capture screenshot
                    screenshot = sct.grab(monitor)
                    
                    # Convert to RGB and resize for better performance
                    frame = np.array(screenshot)
                    frame = cv2.cvtColor(frame, cv2.COLOR_BGRA2BGR)
                    frame = cv2.resize(frame, (1920, 1080))
                    
                    # Encode as JPEG
                    _, buffer = cv2.imencode('.jpg', frame, [cv2.IMWRITE_JPEG_QUALITY, 80])
                    jpeg_data = buffer.tobytes()
                    
                    # Send size + data
                    size = len(jpeg_data)
                    size_bytes = struct.pack('<I', size)
                    
                    self.client_socket.sendall(size_bytes + jpeg_data)
                    
                    time.sleep(0.033)  # ~30 FPS
                    
                except (BrokenPipeError, ConnectionResetError):
                    print("Client disconnected")
                    self.running = False
                    break
    
    def receive_motion_data(self):
        """Receive motion data from client"""
        buffer = b''
        
        while self.running and self.client_socket:
            try:
                data = self.client_socket.recv(4096)
                
                if not data:
                    break
                
                buffer += data
                
                # Process motion packets
                while len(buffer) >= 25:  # 1 (type) + 4 (pitch) + 4 (yaw) + 4 (roll) + padding
                    if buffer[0] == 0x01:  # Motion packet
                        pitch = struct.unpack('<f', buffer[1:5])[0]
                        yaw = struct.unpack('<f', buffer[5:9])[0]
                        roll = struct.unpack('<f', buffer[9:13])[0]
                        
                        print(f"Motion - Pitch: {pitch:.2f}, Yaw: {yaw:.2f}, Roll: {roll:.2f}")
                        
                        # Use this data to adjust game view, send to game via Windows API, etc.
                        self.apply_motion_to_game(pitch, yaw, roll)
                        
                        buffer = buffer[25:]
                    else:
                        buffer = buffer[1:]
            
            except (ConnectionResetError, BrokenPipeError):
                print("Connection lost")
                break
    
    def apply_motion_to_game(self, pitch, yaw, roll):
        """Send motion data to the game/VR application
        This example shows how to use PyAutoGUI to move mouse based on motion
        """
        try:
            import pyautogui
            
            # Convert phone motion to mouse movement
            # Adjust sensitivity as needed
            yaw_movement = int(yaw * 100)
            pitch_movement = int(pitch * 100)
            
            # Move mouse relatively
            pyautogui.move(yaw_movement, pitch_movement, duration=0)
            
        except ImportError:
            pass  # pyautogui not installed
    
    def stop(self):
        self.running = False
        if self.client_socket:
            self.client_socket.close()
        if self.server_socket:
            self.server_socket.close()
        print("Server stopped")

if __name__ == '__main__':
    import sys
    
    # Optional: Accept port as command line argument
    port = int(sys.argv[1]) if len(sys.argv) > 1 else 5000
    
    server = VRPCServer('0.0.0.0', port)
    try:
        server.start()
    except KeyboardInterrupt:
        server.stop()
