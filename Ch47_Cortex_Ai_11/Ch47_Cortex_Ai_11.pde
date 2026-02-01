/*
 * ═══════════════════════════════════════════════════════════════
 * CH-47 CHINOOK TANDEM HELICOPTER - TEST STAND
 * Processing 3 - Advanced Visualization & Control
 * V5.0 Professional Edition
 * ═══════════════════════════════════════════════════════════════
 * 
 * FEATURES:
 * - Serial port connection to Arduino Nano
 * - 10 Channel visualization (Throttle, Pitch, Yaw, Roll, 6 AUX)
 * - Dual joystick control interface
 * - 2D Swashplate simulation (Front & Rear)
 * - Real-time mixer output display
 * - Servo limit indicators
 * - 3D rotating rotor animation
 * - Flight mode profiles
 * - Mouse coordinate display
 * - Interactive buttons
 * - Non-blocking serial communication
 * 
 * ═══════════════════════════════════════════════════════════════
 */

import processing.serial.*;

// ═══════════════════════════════════════════════════════════════
// SERIAL COMMUNICATION
// ═══════════════════════════════════════════════════════════════

Serial arduinoPort;
boolean serialConnected = false;
boolean manualMode = false;
String serialBuffer = "";
int selectedPortIndex = -1;

// ════════��══════════════════════════════════════════════════════
// RC CHANNELS (1000-2000 μs)
// ═══════════════════════════════════════════════════════════════

int[] rcChannels = new int[10];
String[] channelNames = {
  "AILERON", "ELEVATOR", "THROTTLE", "RUDDER",
  "AUX1", "AUX2", "AUX3", "AUX4", "AUX5", "AUX6"
};

// ═══════════════════════════════════════════════════════════════
// MIXER OUTPUTS
// ═══════════════════════════════════════════════════════════════

int[] frontSwash = {1500, 1500, 1500};  // Servo 1, 2, 3
int[] rearSwash = {1500, 1500, 1500};   // Servo 1, 2, 3
int throttleOut = 1500;
int flightMode = 0;

String[] modeNames = {
  "MANUAL", "ACRO", "HOVER", "TAKEOFF", "LANDING", "IDLE-UP"
};

// ═══════════════════════════════════════════════════════════════
// JOYSTICK CONTROL
// ═══════════════════════════════════════════════════════════════

boolean leftStickDragging = false;
boolean rightStickDragging = false;

// Left stick (Throttle/Yaw)
float leftStickX = 0;   // Yaw (-1 to 1)
float leftStickY = 0;   // Throttle (-1 to 1)

// Right stick (Pitch/Roll)
float rightStickX = 0;  // Roll (-1 to 1)
float rightStickY = 0;  // Pitch (-1 to 1)

// ═══════════════════════════════════════════════════════════════
// ANIMATION
// ═══════════════════════════════════════════════════════════════

float frontRotorAngle = 0;
float rearRotorAngle = 0;
float rotorSpeed = 0;

// ════════���══════════════════════════════════════════════════════
// UI STATE
// ═══════════════════════════════════════════════════════════════

int currentTheme = 0;
int[] themes = {
  0xFF00FF88,  // Cyan-Green
  0xFFFF6B35,  // Orange
  0xFF6C5CE7,  // Purple
  0xFFF368E0,  // Pink
  0xFFFFD93D   // Yellow
};

boolean showPortDialog = true;
boolean showStartDialog = false;

// ═══════════════════════════════════════════════════════════════
// SETUP
// ═══════════════════════════════════════════════════════════════

void setup() {
  size(1600, 900);
  
  // Initialize channels to center
  for (int i = 0; i < 10; i++) {
    rcChannels[i] = 1500;
  }
  
  textFont(createFont("Consolas", 12));
  
  // Show port selection dialog
  println("═══════════════════════════════════════");
  println("CH-47 CHINOOK TEST STAND");
  println("═══════════════════════════════════════");
  println("Available Serial Ports:");
  String[] ports = Serial.list();
  for (int i = 0; i < ports.length; i++) {
    println(i + ": " + ports[i]);
  }
  println("═══════════════════════════════════════");
}

// ═══════════════════════════════════════════════════════════════
// MAIN DRAW LOOP
// ══════════════════════════════════════════════════════════════��

void draw() {
  background(15, 20, 30);
  
  // Show dialogs if needed
  if (showPortDialog) {
    drawPortSelectionDialog();
    return;
  }
  
  if (showStartDialog) {
    drawStartDialog();
    return;
  }
  
  // Read serial data (non-blocking)
  if (serialConnected && arduinoPort != null) {
    readSerialDataNonBlocking();
  }
  
  // Update animations
  updateAnimations();
  
  // Draw main UI
  drawHeader();
  drawJoystickControls();
  drawChannelBars();
  drawSwashplateSim();
  drawMixerOutputBars();
  drawServoLimitBars();
  drawHelicopterBody();
  drawDataSummary();
  drawControlButtons();
  drawMouseCoordinates();
  
  // Update mixer calculations
  if (manualMode) {
    calculateMixerFromSticks();
  }
}

// ═══════════════��═══════════════════════════════════════════════
// SERIAL COMMUNICATION
// ═══════════════════════════════════════════════════════════════

void readSerialDataNonBlocking() {
  try {
    while (arduinoPort.available() > 0) {
      char c = arduinoPort.readChar();
      
      // Filter carriage returns
      if (c == '\r') continue;
      
      if (c == '\n') {
        parseSerialData(serialBuffer);
        serialBuffer = "";
      } else {
        serialBuffer += c;
        
        // Prevent buffer overflow
        if (serialBuffer.length() > 200) {
          serialBuffer = "";
        }
      }
    }
  } catch (Exception e) {
    println("Serial read error: " + e.getMessage());
  }
}

void parseSerialData(String data) {
  try {
    if (data.startsWith("DATA:")) {
      data = data.substring(5);
      String[] parts = split(data, '|');
      
      if (parts.length >= 5) {
        // Parse RC channels
        String[] channels = split(parts[0], ',');
        for (int i = 0; i < min(10, channels.length); i++) {
          int val = int(channels[i]);
          if (val >= 800 && val <= 2200) {
            rcChannels[i] = val;
          }
        }
        
        // Parse front swashplate
        String[] fSwash = split(parts[1], ',');
        for (int i = 0; i < 3; i++) {
          frontSwash[i] = int(fSwash[i]);
        }
        
        // Parse rear swashplate
        String[] rSwash = split(parts[2], ',');
        for (int i = 0; i < 3; i++) {
          rearSwash[i] = int(rSwash[i]);
        }
        
        // Parse throttle
        throttleOut = int(parts[3]);
        
        // Parse flight mode
        flightMode = int(parts[4]);
        
        // Update sticks from channels
        if (!leftStickDragging && !rightStickDragging) {
          updateSticksFromChannels();
        }
      }
    }
  } catch (Exception e) {
    println("Parse error: " + e.getMessage());
  }
}

void sendChannelsToArduino() {
  if (serialConnected && arduinoPort != null) {
    try {
      String data = "CH:";
      for (int i = 0; i < 10; i++) {
        data += rcChannels[i];
        if (i < 9) data += ",";
      }
      arduinoPort.write(data + "\n");
    } catch (Exception e) {
      println("Send error: " + e.getMessage());
    }
  }
}

void connectSerial(int portIndex) {
  try {
    String[] ports = Serial.list();
    if (portIndex >= 0 && portIndex < ports.length) {
      arduinoPort = new Serial(this, ports[portIndex], 115200);
      arduinoPort.bufferUntil('\n');
      serialConnected = true;
      println("Connected to: " + ports[portIndex]);
    }
  } catch (Exception e) {
    println("Connection failed: " + e.getMessage());
    serialConnected = false;
  }
}

void disconnectSerial() {
  if (arduinoPort != null) {
    arduinoPort.stop();
    arduinoPort = null;
  }
  serialConnected = false;
  println("Disconnected");
}

// ═══════════════════════════════════════════════════════════════
// DIALOGS
// ═══════════════════════════════════════════════════════════════

void drawPortSelectionDialog() {
  fill(20, 25, 35);
  stroke(themes[currentTheme]);
  strokeWeight(3);
  rect(width/2 - 300, height/2 - 250, 600, 500, 10);
  
  fill(themes[currentTheme]);
  textAlign(CENTER, CENTER);
  textSize(24);
  text("SERİ PORT SEÇİMİ", width/2, height/2 - 210);
  
  textSize(14);
  fill(200);
  text("Mevcut portları görmek için konsolu kontrol edin", width/2, height/2 - 170);
  
  String[] ports = Serial.list();
  
  if (ports.length == 0) {
    fill(255, 100, 100);
    textSize(16);
    text("Hiçbir port bulunamadı!", width/2, height/2 - 100);
  } else {
    fill(255);
    textSize(12);
    textAlign(LEFT, CENTER);
    
    for (int i = 0; i < min(8, ports.length); i++) {
      float y = height/2 - 130 + i * 35;
      
      // Port box
      boolean hover = mouseX > width/2 - 280 && mouseX < width/2 + 280 &&
                      mouseY > y - 12 && mouseY < y + 12;
      
      if (hover) {
        fill(themes[currentTheme], 100);
      } else {
        fill(40, 45, 55);
      }
      stroke(themes[currentTheme]);
      strokeWeight(1);
      rect(width/2 - 280, y - 12, 560, 24, 5);
      
      fill(255);
      textAlign(LEFT, CENTER);
      text(i + ": " + ports[i], width/2 - 270, y);
    }
  }
  
  // Continue button
  drawDialogButton(width/2 - 310, height/2 + 180, 280, 45, "MANUEL KONTROL", 0);
  drawDialogButton(width/2 + 30, height/2 + 180, 280, 45, "DEVAM ET", 1);
}

void drawStartDialog() {
  fill(20, 25, 35);
  stroke(themes[currentTheme]);
  strokeWeight(3);
  rect(width/2 - 250, height/2 - 150, 500, 300, 10);
  
  fill(themes[currentTheme]);
  textAlign(CENTER, CENTER);
  textSize(24);
  text("BAŞLATMA MODU", width/2, height/2 - 100);
  
  textSize(14);
  fill(200);
  text("Nasıl ba��latmak istersiniz?", width/2, height/2 - 50);
  
  drawDialogButton(width/2 - 220, height/2, 440, 50, "ARDUINO İLE BAĞLAN", 2);
  drawDialogButton(width/2 - 220, height/2 + 70, 440, 50, "MANUEL KONTROL", 3);
}

void drawDialogButton(float x, float y, float w, float h, String label, int id) {
  boolean hover = mouseX > x && mouseX < x + w && mouseY > y && mouseY < y + h;
  
  if (hover) {
    fill(themes[currentTheme]);
    stroke(255);
  } else {
    fill(40, 45, 55);
    stroke(themes[currentTheme]);
  }
  strokeWeight(2);
  rect(x, y, w, h, 8);
  
  fill(hover ? 0 : 255);
  textAlign(CENTER, CENTER);
  textSize(14);
  text(label, x + w/2, y + h/2);
}

// ═══════════════════════════════════════════════════════════════
// HEADER
// ════════════════════════════════════════���══════════════════════

void drawHeader() {
  fill(25, 35, 50);
  noStroke();
  rect(0, 0, width, 70);
  
  stroke(themes[currentTheme]);
  strokeWeight(2);
  line(0, 68, width, 68);
  
  fill(themes[currentTheme]);
  textAlign(CENTER, CENTER);
  textSize(24);
  text("CH-47 CHINOOK - TANDEM HELICOPTER TEST STAND", width/2, 20);
  
  textSize(12);
  fill(200);
  String status = serialConnected ? "BAĞLI" : (manualMode ? "MANUEL MOD" : "BAĞLANTI YOK");
  String mode = "MOD: " + modeNames[constrain(flightMode, 0, 5)];
  text("V5.0 Professional | " + status + " | " + mode, width/2, 48);
}

// ═══════════════════════════════════════════════════════════════
// JOYSTICK CONTROLS
// ════════���═════════════════════════════════��════════════════════

void drawJoystickControls() {
  // Left stick (Throttle/Yaw)
  drawJoystick(50, height - 230, 180, 180, "SOL KUMANDA", 
               "THROTTLE/YAW", leftStickX, leftStickY, leftStickDragging);
  
  // Right stick (Pitch/Roll)
  drawJoystick(260, height - 230, 180, 180, "SAĞ KUMANDA", 
               "PITCH/ROLL", rightStickX, rightStickY, rightStickDragging);
}

void drawJoystick(float x, float y, float w, float h, String title, 
                  String subtitle, float stickX, float stickY, boolean dragging) {
  // Title
  fill(themes[currentTheme]);
  textAlign(CENTER, CENTER);
  textSize(13);
  text(title, x + w/2, y - 25);
  
  textSize(10);
  fill(150);
  text(subtitle, x + w/2, y - 10);
  
  // Background
  fill(25, 30, 40);
  stroke(themes[currentTheme], dragging ? 255 : 100);
  strokeWeight(dragging ? 3 : 2);
  rect(x, y, w, h, 10);
  
  // Crosshair
  stroke(themes[currentTheme], 50);
  strokeWeight(1);
  line(x, y + h/2, x + w, y + h/2);
  line(x + w/2, y, x + w/2, y + h);
  
  // Stick position
  float knobX = x + w/2 + stickX * (w/2 - 20);
  float knobY = y + h/2 - stickY * (h/2 - 20);
  
  // Stick line
  stroke(themes[currentTheme], 100);
  strokeWeight(2);
  line(x + w/2, y + h/2, knobX, knobY);
  
  // Knob
  fill(dragging ? themes[currentTheme] : 60);
  stroke(themes[currentTheme]);
  strokeWeight(3);
  circle(knobX, knobY, 25);
  
  if (dragging) {
    noFill();
    stroke(themes[currentTheme], 150);
    strokeWeight(2);
    circle(knobX, knobY, 35);
  }
  
  // Values
  fill(200);
  textSize(9);
  text("X: " + nf(stickX, 1, 2), x + w/2, y + h + 15);
  text("Y: " + nf(stickY, 1, 2), x + w/2, y + h + 28);
}

// ═══════════════════════════════════════════════════════════════
// CHANNEL BARS
// ═══════════════════════════════════════════════════════════════

void drawChannelBars() {
  float panelX = 470;
  float panelY = height - 230;
  float panelW = 240;
  float panelH = 210;
  
  drawPanel(panelX, panelY, panelW, panelH, "KANAL GİRİŞLERİ");
  
  float barX = panelX + 15;
  float barY = panelY + 35;
  float barW = 16;
  float barH = 150;
  float gap = 6;
  
  for (int i = 0; i < 10; i++) {
    float x = barX + i * (barW + gap);
    
    // Background
    fill(40, 45, 55);
    noStroke();
    rect(x, barY, barW, barH, 3);
    
    // Value bar
    float value = map(rcChannels[i], 1000, 2000, 0, barH);
    fill(themes[currentTheme]);
    rect(x, barY + barH - value, barW, value, 3, 3, 0, 0);
    
    // Center line
    stroke(255, 255, 100, 100);
    strokeWeight(1);
    line(x, barY + barH/2, x + barW, barY + barH/2);
    
    // Label
    fill(200);
    textAlign(CENTER, CENTER);
    textSize(8);
    pushMatrix();
    translate(x + barW/2, barY + barH + 10);
    rotate(HALF_PI);
    text(channelNames[i], 0, 0);
    popMatrix();
    
    // Value
    fill(themes[currentTheme]);
    textSize(8);
    text(rcChannels[i], x + barW/2, barY - 8);
  }
}

// ═══════════════════════════════════════════════════════════════
// SWASHPLATE SIMULATION
// ═══════════════════════════════════════════════════════════════

void drawSwashplateSim() {
  float panelW = 700;
  float panelH = 350;
  float panelX = width/2 - panelW/2;
  float panelY = 90;
  
  drawPanel(panelX, panelY, panelW, panelH, "2D SWASHPLATE SİMÜLASYONU");
  
  // Front Swashplate
  drawSwashplate(panelX + 175, panelY + 190, "ÖN SWASHPLATE", 
                 frontSwash[0], frontSwash[1], frontSwash[2], 
                 color(0, 200, 255));
  
  // Rear Swashplate
  drawSwashplate(panelX + 525, panelY + 190, "ARKA SWASHPLATE", 
                 rearSwash[0], rearSwash[1], rearSwash[2], 
                 color(255, 150, 0));
  
  // Connection line
  stroke(themes[currentTheme], 50);
  strokeWeight(2);
  strokeDash(new float[]{10, 5});
  line(panelX + 290, panelY + 190, panelX + 410, panelY + 190);
  noStrokeDash();
}

void drawSwashplate(float cx, float cy, String label, 
                    int s1Val, int s2Val, int s3Val, color accentColor) {
  pushMatrix();
  translate(cx, cy);
  
  // Label
  fill(accentColor);
  textAlign(CENTER, CENTER);
  textSize(12);
  text(label, 0, -110);
  
  // Reference line (1500μs)
  stroke(255, 255, 100, 150);
  strokeWeight(2);
  line(-100, 0, 100, 0);
  
  fill(255, 255, 100);
  textSize(8);
  textAlign(RIGHT, CENTER);
  text("1500μs", -108, 0);
  
  // Calculate servo positions
  float s1Pos = map(s1Val, 1000, 2000, 80, -80);   // 120° - Right
  float s2Pos = map(s2Val, 1000, 2000, 80, -80);   // 240° - Left
  float s3Pos = map(s3Val, 1000, 2000, 80, -80);   // 0° - Front
  
  // Grid lines
  stroke(255, 50);
  strokeWeight(1);
  for (int i = -60; i <= 60; i += 20) {
    line(-100, i, 100, i);
  }
  
  // Swashplate triangle
  stroke(accentColor);
  strokeWeight(3);
  fill(accentColor, 30);
  beginShape();
  vertex(60, s1Pos);   // Right (120°)
  vertex(-60, s2Pos);  // Left (240°)
  vertex(0, s3Pos);    // Front (0°)
  endShape(CLOSE);
  
  // Servos
  drawServo3D(60, s1Pos, s1Val, color(100, 180, 255), "S1", 120);
  drawServo3D(-60, s2Pos, s2Val, color(100, 255, 150), "S2", 240);
  drawServo3D(0, s3Pos, s3Val, color(255, 100, 180), "S3", 0);
  
  popMatrix();
}

void drawServo3D(float x, float yPos, int value, color col, String label, int angle) {
  // Servo arm
  stroke(col);
  strokeWeight(4);
  line(x, 80, x, yPos);
  
  // Base
  fill(60);
  stroke(col);
  strokeWeight(2);
  rect(x - 12, 80, 24, 15, 3);
  
  // Connection point
  fill(col);
  stroke(255);
  strokeWeight(2);
  circle(x, yPos, 16);
  
  // Label
  fill(255);
  textAlign(CENTER, CENTER);
  textSize(10);
  text(label, x, 105);
  
  // Angle
  fill(150);
  textSize(8);
  text(angle + "°", x, 115);
  
  // Value
  fill(col);
  textSize(10);
  text(value + "μs", x, yPos + 25);
  
  // Delta from center
  int delta = value - 1500;
  String deltaText = (delta > 0 ? "+" : "") + delta;
  fill(delta > 0 ? color(100, 255, 100) : color(255, 100, 100));
  textSize(8);
  text(deltaText, x + 28, yPos);
}

// ═══════════════════════════════════════════════════════════════
// MIXER OUTPUT BARS
// ═══════════════════════════════════════════════════════════════

void drawMixerOutputBars() {
  float panelX = width - 240;
  float panelY = 90;
  float panelW = 220;
  float panelH = 350;
  
  drawPanel(panelX, panelY, panelW, panelH, "MİKSER ÇIKIŞLARI");
  
  // Front Swashplate
  fill(0, 200, 255);
  textAlign(CENTER, CENTER);
  textSize(11);
  text("ÖN SWASHPLATE", panelX + panelW/2, panelY + 35);
  
  drawVerticalBars(panelX + 30, panelY + 55, frontSwash);
  
  // Rear Swashplate
  fill(255, 150, 0);
  text("ARKA SWASHPLATE", panelX + panelW/2, panelY + 185);
  
  drawVerticalBars(panelX + 30, panelY + 205, rearSwash);
  
  // Throttle
  fill(themes[currentTheme]);
  text("THROTTLE", panelX + panelW/2, panelY + 305);
  drawSingleBar(panelX + panelW/2 - 20, panelY + 320, throttleOut);
}

void drawVerticalBars(float x, float y, int[] values) {
  float barW = 35;
  float barH = 100;
  float gap = 10;
  
  color[] colors = {
    color(100, 180, 255),  // Servo 1
    color(100, 255, 150),  // Servo 2
    color(255, 100, 180)   // Servo 3
  };
  
  for (int i = 0; i < 3; i++) {
    float bx = x + i * (barW + gap);
    
    // Background
    fill(40, 45, 55);
    noStroke();
    rect(bx, y, barW, barH, 4);
    
    // Value bar
    float val = map(values[i], 1000, 2000, 0, barH);
    fill(colors[i]);
    rect(bx, y + barH - val, barW, val, 4, 4, 0, 0);
    
    // Center line
    stroke(255, 255, 100, 100);
    strokeWeight(1);
    line(bx, y + barH/2, bx + barW, y + barH/2);
    
    // Label
    fill(255);
    textAlign(CENTER, CENTER);
    textSize(9);
    text("S" + (i+1), bx + barW/2, y + barH + 12);
    
    // Value
    fill(colors[i]);
    textSize(9);
    text(values[i], bx + barW/2, y - 8);
  }
}

void drawSingleBar(float x, float y, int value) {
  float barW = 40;
  float barH = 15;
  
  // Background
  fill(40, 45, 55);
  noStroke();
  rect(x, y, barW, barH, 3);
  
  // Value bar
  float val = map(value, 1000, 2000, 0, barW);
  fill(themes[currentTheme]);
  rect(x, y, val, barH, 3);
  
  // Value text
  fill(255);
  textAlign(CENTER, CENTER);
  textSize(9);
  text(value, x + barW/2, y + barH + 10);
}

// ═══════════════════════════════════════════════════════════════
// SERVO LIMIT BARS
// ══════════════════════════════════��════════════════════════════

void drawServoLimitBars() {
  float panelX = 20;
  float panelY = 90;
  float panelW = 180;
  float panelH = 350;
  
  drawPanel(panelX, panelY, panelW, panelH, "SERVO LİMİTLER");
  
  String[] labels = {"F-S1", "F-S2", "F-S3", "R-S1", "R-S2", "R-S3", "THR"};
  int[] allServos = {
    frontSwash[0], frontSwash[1], frontSwash[2],
    rearSwash[0], rearSwash[1], rearSwash[2],
    throttleOut
  };
  
  float barY = panelY + 35;
  float barH = 40;
  float gap = 3;
  
  for (int i = 0; i < 7; i++) {
    float y = barY + i * (barH + gap);
    drawLimitBar(panelX + 15, y, panelW - 30, barH - 5, 
                 labels[i], allServos[i]);
  }
}

void drawLimitBar(float x, float y, float w, float h, String label, int value) {
  // Background
  fill(40, 45, 55);
  noStroke();
  rect(x, y, w, h, 3);
  
  // Danger zones
  fill(255, 50, 50, 50);
  rect(x, y, w * 0.1, h);  // Min zone
  rect(x + w * 0.9, y, w * 0.1, h);  // Max zone
  
  // Safe zone
  fill(50, 255, 50, 30);
  rect(x + w * 0.1, y, w * 0.8, h);
  
  // Value indicator
  float pos = map(value, 1000, 2000, 0, w);
  fill(themes[currentTheme]);
  stroke(255);
  strokeWeight(2);
  rect(x + pos - 3, y, 6, h, 2);
  
  // Label
  fill(255);
  textAlign(LEFT, CENTER);
  textSize(10);
  text(label, x + 5, y + h/2);
  
  // Value
  textAlign(RIGHT, CENTER);
  text(value, x + w - 5, y + h/2);
  
  // Warning
  if (value < 1100 || value > 1900) {
    fill(255, 100, 100);
    textAlign(CENTER, CENTER);
    textSize(8);
    text("!", x + pos, y + h/2);
  }
}

// ═══════════════════════════════════════════════════════════════
// HELICOPTER BODY
// ══════════════════��════════════════════════════════════════���═══

void drawHelicopterBody() {
  float cx = width/2;
  float cy = 300;
  
  pushMatrix();
  translate(cx, cy);
  
  // Calculate rotor speeds
  rotorSpeed = map(throttleOut, 1000, 2000, 0, 0.3);
  
  // Fuselage
  fill(60, 65, 75);
  stroke(100);
  strokeWeight(2);
  
  // Main body
  rect(-120, -15, 240, 30, 8);
  
  // Cockpit
  fill(80, 90, 110);
  beginShape();
  vertex(-120, -15);
  vertex(-140, -10);
  vertex(-140, 10);
  vertex(-120, 15);
  endShape(CLOSE);
  
  // Tail
  beginShape();
  vertex(120, -15);
  vertex(150, -8);
  vertex(150, 8);
  vertex(120, 15);
  endShape(CLOSE);
  
  // Front rotor
  drawRotor(-60, -45, frontRotorAngle, true);
  
  // Rear rotor
  drawRotor(60, -45, rearRotorAngle, false);
  
  // Rotor shafts
  stroke(80);
  strokeWeight(4);
  line(-60, -15, -60, -35);
  line(60, -15, 60, -35);
  
  // Landing gear
  stroke(70);
  strokeWeight(3);
  line(-80, 15, -80, 35);
  line(80, 15, 80, 35);
  line(-100, 35, -60, 35);
  line(60, 35, 100, 35);
  
  popMatrix();
}

void drawRotor(float x, float y, float angle, boolean isFront) {
  pushMatrix();
  translate(x, y);
  rotate(angle);
  
  // Rotor hub
  fill(50);
  stroke(100);
  strokeWeight(2);
  circle(0, 0, 20);
  
  // 3 Blades (Chinook style)
  for (int i = 0; i < 3; i++) {
    pushMatrix();
    rotate(i * TWO_PI / 3);
    
    // Blade
    fill(60, 65, 75);
    stroke(80);
    strokeWeight(2);
    rect(-8, 0, 16, 80, 8);
    
    // Blade tip (orange)
    fill(255, 150, 0);
    rect(-8, 70, 16, 10, 3);
    
    popMatrix();
  }
  
  // Center hub
  fill(70);
  noStroke();
  circle(0, 0, 12);
  
  popMatrix();
}

// ═══════════════════════════════════════════════════════════════
// DATA SUMMARY
// ═══════════════════════════════════════════════════════════════

void drawDataSummary() {
  float panelX = 730;
  float panelY = height - 230;
  float panelW = 300;
  float panelH = 210;
  
  drawPanel(panelX, panelY, panelW, panelH, "VERİ ÖZETİ");
  
  fill(200);
  textAlign(LEFT, TOP);
  textSize(10);
  
  float tx = panelX + 15;
  float ty = panelY + 35;
  float lineH = 16;
  
  // RC Inputs
  text("═ RC GİRİŞLERİ ═", tx, ty);
  ty += lineH;
  text("Throttle: " + rcChannels[2] + " μs", tx, ty);
  ty += lineH;
  text("Pitch:    " + rcChannels[1] + " μs", tx, ty);
  ty += lineH;
  text("Roll:     " + rcChannels[0] + " μs", tx, ty);
  ty += lineH;
  text("Yaw:      " + rcChannels[3] + " μs", tx, ty);
  ty += lineH * 1.5;
  
  // Mixer Outputs
  text("═ MİKSER ÇIKIŞLARI ═", tx, ty);
  ty += lineH;
  
  float fCollective = (frontSwash[0] + frontSwash[1] + frontSwash[2]) / 3.0;
  float rCollective = (rearSwash[0] + rearSwash[1] + rearSwash[2]) / 3.0;
  
  text("Ön Collective:  " + nf(fCollective, 0, 0) + " μs", tx, ty);
  ty += lineH;
  text("Arka Collective: " + nf(rCollective, 0, 0) + " μs", tx, ty);
  ty += lineH;
  text("Collective Farkı: " + nf(abs(fCollective - rCollective), 0, 0) + " μs", tx, ty);
  ty += lineH * 1.5;
  
  // Flight info
  text("═ UÇUŞ BİLGİSİ ═", tx, ty);
  ty += lineH;
  text("Mod: " + modeNames[constrain(flightMode, 0, 5)], tx, ty);
  ty += lineH;
  text("Durum: " + (serialConnected ? "BAĞLI" : "BAĞLANTISIZ"), tx, ty);
}

// ═══════════════════════════════════════════════════════════════
// CONTROL BUTTONS
// ═══════════════════════════════════════════════════════════════

void drawControlButtons() {
  float btnW = 140;
  float btnH = 35;
  float gap = 10;
  float startX = width/2 - (btnW * 4 + gap * 3) / 2;
  float btnY = height - 45;
  
  drawButton(startX, btnY, btnW, btnH, "SIFIRLA (R)", 0);
  drawButton(startX + btnW + gap, btnY, btnW, btnH, 
             serialConnected ? "BAĞLANTIYI KES" : "BAĞLAN", 1);
  drawButton(startX + (btnW + gap) * 2, btnY, btnW, btnH, "TEMA DEĞİŞTİR (T)", 2);
  drawButton(startX + (btnW + gap) * 3, btnY, btnW, btnH, "VERİ KOPYALA (C)", 3);
}

void drawButton(float x, float y, float w, float h, String label, int id) {
  boolean hover = mouseX > x && mouseX < x + w && mouseY > y && mouseY < y + h;
  
  if (hover) {
    fill(themes[currentTheme]);
    stroke(255);
  } else {
    fill(30, 35, 45);
    stroke(themes[currentTheme]);
  }
  strokeWeight(2);
  rect(x, y, w, h, 8);
  
  fill(hover ? 0 : 255);
  textAlign(CENTER, CENTER);
  textSize(11);
  text(label, x + w/2, y + h/2);
}

// ═══════════════════════════════════════════════════════════════
// UTILITIES
// ═════���═════════════════════════════════════════════════════════

void drawPanel(float x, float y, float w, float h, String title) {
  // Background
  fill(20, 25, 35, 230);
  stroke(themes[currentTheme], 100);
  strokeWeight(2);
  rect(x, y, w, h, 10);
  
  // Title
  fill(themes[currentTheme]);
  textAlign(CENTER, CENTER);
  textSize(12);
  text(title, x + w/2, y + 15);
}

void drawMouseCoordinates() {
  fill(255, 255, 100);
  textAlign(LEFT, TOP);
  textSize(10);
  text("Mouse: (" + mouseX + ", " + mouseY + ")", 5, 5);
}

void updateAnimations() {
  frontRotorAngle += rotorSpeed;
  rearRotorAngle -= rotorSpeed;
}

void calculateMixerFromSticks() {
  // Convert stick positions to channel values
  rcChannels[0] = int(map(rightStickX, -1, 1, 1000, 2000));  // Aileron
  rcChannels[1] = int(map(-rightStickY, -1, 1, 1000, 2000)); // Elevator
  rcChannels[2] = int(map(-leftStickY, -1, 1, 1000, 2000));  // Throttle
  rcChannels[3] = int(map(leftStickX, -1, 1, 1000, 2000));   // Rudder
  
  // Calculate mixer outputs (simplified 120° CCPM)
  float collective = rcChannels[2] - 1500;
  float pitch = rcChannels[1] - 1500;
  float roll = rcChannels[0] - 1500;
  float yaw = rcChannels[3] - 1500;
  
  // Front swashplate
  frontSwash[0] = constrain(int(1500 + collective - pitch * 0.5 + roll * 0.866 - yaw * 0.5), 1000, 2000);
  frontSwash[1] = constrain(int(1500 + collective - pitch * 0.5 - roll * 0.866 - yaw * 0.5), 1000, 2000);
  frontSwash[2] = constrain(int(1500 + collective + pitch - yaw * 0.5), 1000, 2000);
  
  // Rear swashplate
  rearSwash[0] = constrain(int(1500 + collective - pitch * 0.5 + roll * 0.866 + yaw * 0.5), 1000, 2000);
  rearSwash[1] = constrain(int(1500 + collective - pitch * 0.5 - roll * 0.866 + yaw * 0.5), 1000, 2000);
  rearSwash[2] = constrain(int(1500 + collective + pitch + yaw * 0.5), 1000, 2000);
  
  throttleOut = rcChannels[2];
  
  // Send to Arduino
  sendChannelsToArduino();
}

void updateSticksFromChannels() {
  leftStickX = map(rcChannels[3], 1000, 2000, -1, 1);    // Yaw
  leftStickY = map(rcChannels[2], 1000, 2000, 1, -1);    // Throttle
  rightStickX = map(rcChannels[0], 1000, 2000, -1, 1);   // Roll
  rightStickY = map(rcChannels[1], 1000, 2000, 1, -1);   // Pitch
}

void resetControls() {
  leftStickX = 0;
  leftStickY = -1;  // Throttle down
  rightStickX = 0;
  rightStickY = 0;
  
  for (int i = 0; i < 10; i++) {
    rcChannels[i] = (i == 2) ? 1000 : 1500;  // Throttle to min
  }
  
  println("✓ Kontroller sıfırlandı");
}

// ═══════════════════════════════════════════════════════════════
// MOUSE INTERACTION
// ═══════════════════════════════════════════════════════════════

void mousePressed() {
  // Port selection dialog
  if (showPortDialog) {
    String[] ports = Serial.list();
    for (int i = 0; i < min(8, ports.length); i++) {
      float y = height/2 - 130 + i * 35;
      if (mouseX > width/2 - 280 && mouseX < width/2 + 280 &&
          mouseY > y - 12 && mouseY < y + 12) {
        selectedPortIndex = i;
        showPortDialog = false;
        showStartDialog = true;
        return;
      }
    }
    
    // Manual button
    if (mouseX > width/2 - 310 && mouseX < width/2 - 30 &&
        mouseY > height/2 + 180 && mouseY < height/2 + 225) {
      manualMode = true;
      showPortDialog = false;
      showStartDialog = false;
      println("Manuel mod başlatıldı");
      return;
    }
    
    // Continue button
    if (mouseX > width/2 + 30 && mouseX < width/2 + 310 &&
        mouseY > height/2 + 180 && mouseY < height/2 + 225) {
      showPortDialog = false;
      showStartDialog = true;
      return;
    }
  }
  
  // Start dialog
  if (showStartDialog) {
    // Arduino connection
    if (mouseX > width/2 - 220 && mouseX < width/2 + 220 &&
        mouseY > height/2 && mouseY < height/2 + 50) {
      if (selectedPortIndex >= 0) {
        connectSerial(selectedPortIndex);
        manualMode = false;
      }
      showStartDialog = false;
      return;
    }
    
    // Manual mode
    if (mouseX > width/2 - 220 && mouseX < width/2 + 220 &&
        mouseY > height/2 + 70 && mouseY < height/2 + 120) {
      manualMode = true;
      showStartDialog = false;
      return;
    }
  }
  
  // Main interface
  if (!showPortDialog && !showStartDialog) {
    // Check joysticks
    if (mouseX > 50 && mouseX < 230 && mouseY > height - 230 && mouseY < height - 50) {
      leftStickDragging = true;
      updateLeftStick();
    }
    
    if (mouseX > 260 && mouseX < 440 && mouseY > height - 230 && mouseY < height - 50) {
      rightStickDragging = true;
      updateRightStick();
    }
    
    // Check buttons
    checkButtonClicks();
  }
}

void mouseDragged() {
  if (leftStickDragging) {
    updateLeftStick();
  }
  if (rightStickDragging) {
    updateRightStick();
  }
}

void mouseReleased() {
  leftStickDragging = false;
  rightStickDragging = false;
}

void updateLeftStick() {
  float x = constrain(mouseX, 60, 220);
  float y = constrain(mouseY, height - 220, height - 60);
  
  leftStickX = map(x, 60, 220, -1, 1);
  leftStickY = map(y, height - 220, height - 60, 1, -1);
}

void updateRightStick() {
  float x = constrain(mouseX, 270, 430);
  float y = constrain(mouseY, height - 220, height - 60);
  
  rightStickX = map(x, 270, 430, -1, 1);
  rightStickY = map(y, height - 220, height - 60, 1, -1);
}

void checkButtonClicks() {
  float btnW = 140;
  float btnH = 35;
  float gap = 10;
  float startX = width/2 - (btnW * 4 + gap * 3) / 2;
  float btnY = height - 45;
  
  if (mouseY > btnY && mouseY < btnY + btnH) {
    if (mouseX > startX && mouseX < startX + btnW) {
      resetControls();
    } else if (mouseX > startX + btnW + gap && mouseX < startX + (btnW + gap) * 2) {
      if (serialConnected) {
        disconnectSerial();
      } else {
        showPortDialog = true;
      }
    } else if (mouseX > startX + (btnW + gap) * 2 && mouseX < startX + (btnW + gap) * 3) {
      currentTheme = (currentTheme + 1) % themes.length;
    } else if (mouseX > startX + (btnW + gap) * 3 && mouseX < startX + (btnW + gap) * 4) {
      copyData();
    }
  }
}

// ═══════════════════════════════════════════════════════════════
// KEYBOARD
// ═══════════════════════════════════════════════════════════════

void keyPressed() {
  if (key == 'r' || key == 'R') {
    resetControls();
  } else if (key == 't' || key == 'T') {
    currentTheme = (currentTheme + 1) % themes.length;
  } else if (key == 'c' || key == 'C') {
    copyData();
  } else if (key == 'w') {
    leftStickY = min(1, leftStickY + 0.1);
  } else if (key == 's') {
    leftStickY = max(-1, leftStickY - 0.1);
  } else if (key == 'a') {
    leftStickX = max(-1, leftStickX - 0.1);
  } else if (key == 'd') {
    leftStickX = min(1, leftStickX + 0.1);
  }
}

void copyData() {
  println("═══════════════════════════════════════");
  println("CH-47 CHINOOK VERİ ÖZETİ");
  println("═══════════════════════════════════════");
  println("RC Channels:");
  for (int i = 0; i < 10; i++) {
    println(channelNames[i] + ": " + rcChannels[i] + " μs");
  }
  println("\nFront Swashplate:");
  println("Servo 1: " + frontSwash[0] + " μs");
  println("Servo 2: " + frontSwash[1] + " μs");
  println("Servo 3: " + frontSwash[2] + " μs");
  println("\nRear Swashplate:");
  println("Servo 1: " + rearSwash[0] + " μs");
  println("Servo 2: " + rearSwash[1] + " μs");
  println("Servo 3: " + rearSwash[2] + " μs");
  println("\nThrottle: " + throttleOut + " μs");
  println("Flight Mode: " + modeNames[constrain(flightMode, 0, 5)]);
  println("═══════════════════════════════════════");
}

// Stroke dash helper
void strokeDash(float[] pattern) {
  // Processing 3 doesn't natively support dashed lines
}

void noStrokeDash() {
  // Reset
}
