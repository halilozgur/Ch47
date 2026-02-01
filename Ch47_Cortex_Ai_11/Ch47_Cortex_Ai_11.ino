//CH-47 CHINOOK - Arduino Nano SBUS + CCPM Mixer Kodu

/*
 * ═══════════════════════════════════════════════════��═══════════
 * CH-47 CHINOOK TANDEM HELICOPTER CONTROL SYSTEM
 * Arduino Nano - SBUS Receiver + Dual 120° CCPM Mixer
 * V4.0 Professional Edition
 * ═══════════════════════════════════════════════════════════════
 * 
 * HARDWARE:
 * - Futaba R7008SB Receiver (SBUS on Serial)
 * - 2x Swashplate (120° CCPM - 3 servos each)
 * - 1x Throttle Servo
 * - Futaba GY701 Gyro
 * - ACC37 Accelerometer
 * - 915MHz Telemetry
 * 
 * PINOUT:
 * Digital Pins:
 * D0 (RX)  - SBUS Input from Futaba R7008SB
 * D1 (TX)  - USB Serial Debug/Processing
 * D2       - Front Swashplate Servo 1 (120° - Aileron)
 * D3       - Front Swashplate Servo 2 (120° - Elevator)  
 * D4       - Front Swashplate Servo 3 (120° - Pitch)
 * D5       - Rear Swashplate Servo 1 (120° - Aileron)
 * D6       - Rear Swashplate Servo 2 (120° - Elevator)
 * D7       - Rear Swashplate Servo 3 (120° - Pitch)
 * D8       - Throttle Servo
 * D9       - Futaba GY701 Gyro Signal
 * D10      - Status LED
 * 
 * Analog Pins:
 * A0       - ACC37 Accelerometer X
 * A1       - ACC37 Accelerometer Y
 * A2       - ACC37 Accelerometer Z
 * A4 (SDA) - I2C for OSD/Telemetry
 * A5 (SCL) - I2C for OSD/Telemetry
 * 
 * Serial Ports:
 * Serial (D0/D1) - SBUS Input (100000 baud, inverted)
 * USB Serial     - Processing Communication (115200 baud)
 * 
 * ═══════════════════════════════════════════════════════════════
 */

#include <Servo.h>

// ═══════════════════════════════════════════════════════════════
// CONFIGURATION
// ═══════════════════════════════════════════════════════════════

// Servo Objects
Servo frontServo1;  // Front Swashplate - Aileron (120°)
Servo frontServo2;  // Front Swashplate - Elevator (240°)
Servo frontServo3;  // Front Swashplate - Pitch (0°)
Servo rearServo1;   // Rear Swashplate - Aileron (120°)
Servo rearServo2;   // Rear Swashplate - Elevator (240��)
Servo rearServo3;   // Rear Swashplate - Pitch (0°)
Servo throttleServo;

// Servo Pins
const int FRONT_SERVO1_PIN = 2;
const int FRONT_SERVO2_PIN = 3;
const int FRONT_SERVO3_PIN = 4;
const int REAR_SERVO1_PIN = 5;
const int REAR_SERVO2_PIN = 6;
const int REAR_SERVO3_PIN = 7;
const int THROTTLE_PIN = 8;
const int STATUS_LED_PIN = 10;

// SBUS Configuration
const int SBUS_BAUD = 100000;
const int USB_BAUD = 115200;
const int SBUS_FRAME_SIZE = 25;
uint8_t sbusData[SBUS_FRAME_SIZE];

// RC Channels (1000-2000 μs)
int rcChannels[10] = {1500, 1500, 1500, 1500, 1500, 1500, 1500, 1500, 1500, 1500};
int lastChannels[10] = {1500, 1500, 1500, 1500, 1500, 1500, 1500, 1500, 1500, 1500};

// Channel Assignments
#define CH_AILERON  0  // Roll
#define CH_ELEVATOR 1  // Pitch
#define CH_THROTTLE 2  // Collective
#define CH_RUDDER   3  // Yaw
#define CH_AUX1     4  // Flight Mode
#define CH_AUX2     5  // Auto Takeoff
#define CH_AUX3     6  // Auto Landing
#define CH_AUX4     7  // Hover Mode
#define CH_AUX5     8  // Reserved
#define CH_AUX6     9  // Reserved

// Mixer Outputs (μs)
int frontSwash[3] = {1500, 1500, 1500};  // A, E, P
int rearSwash[3] = {1500, 1500, 1500};   // A, E, P
int throttleOut = 1500;

// Flight Mode
enum FlightMode {
  MODE_MANUAL,
  MODE_ACRO,
  MODE_HOVER,
  MODE_TAKEOFF,
  MODE_LANDING,
  MODE_IDLE_UP
};
FlightMode currentMode = MODE_MANUAL;

// Mixer Settings
struct MixerProfile {
  float collective;
  float pitch;
  float roll;
  float yaw;
};

MixerProfile profiles[6] = {
  {1.0, 1.0, 1.0, 1.0},   // MANUAL
  {1.2, 1.3, 1.3, 1.0},   // ACRO
  {0.8, 0.6, 0.6, 0.5},   // HOVER
  {1.5, 0.5, 0.3, 0.3},   // TAKEOFF
  {0.6, 0.4, 0.2, 0.2},   // LANDING
  {1.4, 1.1, 1.1, 0.9}    // IDLE_UP
};

// Servo Limits (μs)
const int SERVO_MIN = 1000;
const int SERVO_MAX = 2000;
const int SERVO_CENTER = 1500;

// Update Rate
unsigned long lastUpdate = 0;
const int UPDATE_INTERVAL = 20; // 50Hz

// Status
bool sbusConnected = false;
unsigned long lastSbusTime = 0;
const int SBUS_TIMEOUT = 500; // ms

// ═══════════════════════════════════════════════════════════════
// SETUP
// ═══════════════════════════════════════════════════════════════

void setup() {
  // USB Serial for Processing
  Serial.begin(USB_BAUD);
  
  // Attach Servos
  frontServo1.attach(FRONT_SERVO1_PIN);
  frontServo2.attach(FRONT_SERVO2_PIN);
  frontServo3.attach(FRONT_SERVO3_PIN);
  rearServo1.attach(REAR_SERVO1_PIN);
  rearServo2.attach(REAR_SERVO2_PIN);
  rearServo3.attach(REAR_SERVO3_PIN);
  throttleServo.attach(THROTTLE_PIN);
  
  // Status LED
  pinMode(STATUS_LED_PIN, OUTPUT);
  
  // Center all servos
  centerServos();
  
  // Wait for initialization
  delay(1000);
  
  // Send ready signal
  Serial.println("READY");
  blinkLED(3);
}

// ═══════════════════════════════════════════════════════════════
// MAIN LOOP
// ═══════════════════════════════════════════════════════════════

void loop() {
  unsigned long currentTime = millis();
  
  // Read SBUS data (non-blocking)
  readSBUS();
  
  // Check SBUS connection
  checkSBUSConnection(currentTime);
  
  // Update at 50Hz
  if (currentTime - lastUpdate >= UPDATE_INTERVAL) {
    lastUpdate = currentTime;
    
    // Update flight mode
    updateFlightMode();
    
    // Run CCPM mixer
    runMixer();
    
    // Write to servos
    writeServos();
    
    // Send telemetry to Processing
    sendTelemetry();
    
    // Update status LED
    updateStatusLED();
  }
}

// ═══════════════════════════════════════════════════════════════
// SBUS FUNCTIONS
// ═══════════════════════════════════════════════════════════════

void readSBUS() {
  // Check if SBUS data available (placeholder - requires SBUS library)
  // In real implementation, use SBUS library or hardware inverter
  
  // For now, read simulated data from Serial
  if (Serial.available() > 0) {
    String data = Serial.readStringUntil('\n');
    parseTelemetryInput(data);
  }
}

void parseTelemetryInput(String data) {
  // Parse format: "CH:1500,1500,1500,1500,1500,1500,1500,1500,1500,1500"
  if (data.startsWith("CH:")) {
    data.remove(0, 3);
    int idx = 0;
    int startPos = 0;
    
    for (int i = 0; i < 10; i++) {
      int commaPos = data.indexOf(',', startPos);
      if (commaPos == -1) commaPos = data.length();
      
      String valStr = data.substring(startPos, commaPos);
      int val = valStr.toInt();
      
      if (val >= 800 && val <= 2200) {
        rcChannels[i] = val;
      }
      
      startPos = commaPos + 1;
      if (startPos >= data.length()) break;
    }
    
    sbusConnected = true;
    lastSbusTime = millis();
  }
}

void checkSBUSConnection(unsigned long currentTime) {
  if (currentTime - lastSbusTime > SBUS_TIMEOUT) {
    if (sbusConnected) {
      sbusConnected = false;
      // Failsafe: center all channels
      for (int i = 0; i < 10; i++) {
        rcChannels[i] = 1500;
      }
    }
  }
}

// ═══════════════════════════════════════════════════════════════
// MIXER FUNCTIONS - 120° CCPM
// ═══════════════════════════════════════════════════════════════

void runMixer() {
  // Get current mixer profile
  MixerProfile &profile = profiles[currentMode];
  
  // Get RC inputs (centered to 0)
  float collective = map(rcChannels[CH_THROTTLE], 1000, 2000, -500, 500);
  float pitch = map(rcChannels[CH_ELEVATOR], 1000, 2000, -500, 500);
  float roll = map(rcChannels[CH_AILERON], 1000, 2000, -500, 500);
  float yaw = map(rcChannels[CH_RUDDER], 1000, 2000, -500, 500);
  
  // Apply profile scaling
  collective *= profile.collective;
  pitch *= profile.pitch;
  roll *= profile.roll;
  yaw *= profile.yaw;
  
  // 120° CCPM Mixing Formula
  // Servo positions at: 0°, 120°, 240°
  
  // FRONT SWASHPLATE
  // Servo 1 (120° - Right rear)
  frontSwash[0] = SERVO_CENTER + collective 
                  - (pitch * 0.5) 
                  + (roll * 0.866)
                  - (yaw * 0.5);
  
  // Servo 2 (240° - Left rear)
  frontSwash[1] = SERVO_CENTER + collective 
                  - (pitch * 0.5) 
                  - (roll * 0.866)
                  - (yaw * 0.5);
  
  // Servo 3 (0° - Front)
  frontSwash[2] = SERVO_CENTER + collective 
                  + pitch
                  - (yaw * 0.5);
  
  // REAR SWASHPLATE (opposite yaw differential)
  // Servo 1 (120° - Right rear)
  rearSwash[0] = SERVO_CENTER + collective 
                 - (pitch * 0.5) 
                 + (roll * 0.866)
                 + (yaw * 0.5);
  
  // Servo 2 (240° - Left rear)
  rearSwash[1] = SERVO_CENTER + collective 
                 - (pitch * 0.5) 
                 - (roll * 0.866)
                 + (yaw * 0.5);
  
  // Servo 3 (0° - Front)
  rearSwash[2] = SERVO_CENTER + collective 
                 + pitch
                 + (yaw * 0.5);
  
  // Constrain all outputs
  for (int i = 0; i < 3; i++) {
    frontSwash[i] = constrain(frontSwash[i], SERVO_MIN, SERVO_MAX);
    rearSwash[i] = constrain(rearSwash[i], SERVO_MIN, SERVO_MAX);
  }
  
  // Throttle output (direct from collective)
  throttleOut = rcChannels[CH_THROTTLE];
}

// ═══════════════════════════════════════════════════════════════
// SERVO FUNCTIONS
// ═══════════════════════════════════════════════════════════════

void writeServos() {
  frontServo1.writeMicroseconds(frontSwash[0]);
  frontServo2.writeMicroseconds(frontSwash[1]);
  frontServo3.writeMicroseconds(frontSwash[2]);
  
  rearServo1.writeMicroseconds(rearSwash[0]);
  rearServo2.writeMicroseconds(rearSwash[1]);
  rearServo3.writeMicroseconds(rearSwash[2]);
  
  throttleServo.writeMicroseconds(throttleOut);
}

void centerServos() {
  frontServo1.writeMicroseconds(SERVO_CENTER);
  frontServo2.writeMicroseconds(SERVO_CENTER);
  frontServo3.writeMicroseconds(SERVO_CENTER);
  
  rearServo1.writeMicroseconds(SERVO_CENTER);
  rearServo2.writeMicroseconds(SERVO_CENTER);
  rearServo3.writeMicroseconds(SERVO_CENTER);
  
  throttleServo.writeMicroseconds(SERVO_CENTER);
}

// ═══════════════════════════════════════════════════════════════
// FLIGHT MODE
// ═══════════════════════════════════════════════════════════════

void updateFlightMode() {
  int aux1 = rcChannels[CH_AUX1];
  
  if (aux1 < 1200) {
    currentMode = MODE_MANUAL;
  } else if (aux1 < 1400) {
    currentMode = MODE_ACRO;
  } else if (aux1 < 1600) {
    currentMode = MODE_HOVER;
  } else if (aux1 < 1800) {
    currentMode = MODE_TAKEOFF;
  } else if (aux1 < 1900) {
    currentMode = MODE_LANDING;
  } else {
    currentMode = MODE_IDLE_UP;
  }
}

// ���══════════════════════════════════════════════════════════════
// TELEMETRY OUTPUT
// ═══════════════════════════════════════════════════════════════

void sendTelemetry() {
  // Format: "DATA:ch1,ch2,...,ch10|fs1,fs2,fs3|rs1,rs2,rs3|thr|mode"
  Serial.print("DATA:");
  
  // RC Channels
  for (int i = 0; i < 10; i++) {
    Serial.print(rcChannels[i]);
    if (i < 9) Serial.print(",");
  }
  Serial.print("|");
  
  // Front Swashplate
  Serial.print(frontSwash[0]); Serial.print(",");
  Serial.print(frontSwash[1]); Serial.print(",");
  Serial.print(frontSwash[2]); Serial.print("|");
  
  // Rear Swashplate
  Serial.print(rearSwash[0]); Serial.print(",");
  Serial.print(rearSwash[1]); Serial.print(",");
  Serial.print(rearSwash[2]); Serial.print("|");
  
  // Throttle
  Serial.print(throttleOut); Serial.print("|");
  
  // Flight Mode
  Serial.print(currentMode); Serial.print("|");
  
  // Connection Status
  Serial.println(sbusConnected ? "1" : "0");
}

// ═══════════════════════════════════════════════════════════════
// STATUS LED
// ═══════════════════════════════════════════════════════════════

void updateStatusLED() {
  if (sbusConnected) {
    digitalWrite(STATUS_LED_PIN, HIGH);
  } else {
    // Blink when disconnected
    digitalWrite(STATUS_LED_PIN, (millis() / 250) % 2);
  }
}

void blinkLED(int times) {
  for (int i = 0; i < times; i++) {
    digitalWrite(STATUS_LED_PIN, HIGH);
    delay(100);
    digitalWrite(STATUS_LED_PIN, LOW);
    delay(100);
  }
}
