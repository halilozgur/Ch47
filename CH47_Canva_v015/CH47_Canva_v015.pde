// ═══════════════════════════════════════════════════════════════════════════
//        RC TANDEM HELICOPTER SIGNAL MONITOR - Processing 4 - V012 UPDATED
//        VERSION: V012 ✅ 8 PANEL LAYOUT + 2D SWASHPLATE SYSTEM
// ═══════════════════════════════════════════════════════════════════════════

// ├─ CHANNEL VALUES (1000-2000 microseconds)
float throttle = 1500;
float pitch = 1500;
float yaw = 1500;
float roll = 1500;
float aux1 = 1500;
float aux2 = 1500;
float aux3 = 1500;
float aux4 = 1500;

// ├─ SERVO BASE VALUES
float Ao1 = 1900;
float Eo1 = 1900;
float Po1 = 1900;

// ├─ CALCULATED CONTROL VALUES
float ss0, ss1, ss2, ss3;
float ss4 = 0, ss5 = 0, ss6 = 0, ss7 = 0;
float X1 = 0, Y1 = 0, Z1 = 0;

// ├─ MIXER OUTPUT SERVOS
float fAA1, fEE1, fPP1;
float rAA1, rEE1, rPP1;

// ├─ MOUSE CONTROL VARIABLES
boolean leftStickDragging = false;
boolean rightStickDragging = false;
float stickAreaSize = 150;

// ├─ 3-POSITION SWITCH STATES
int sw1_state = 1;
int sw2_state = 1;
int sw3_state = 1;
int sw4_state = 1;

// ├─ COLORS (Cyberpunk Theme)
color bgColor = color(10, 14, 26);
color panelColor = color(21, 27, 46);
color accentColor = color(0, 255, 136);
color textColor = color(224, 231, 255);
color warningColor = color(255, 107, 53);
color blueColor = color(11, 146, 255);
color greenColor = color(63, 169, 34);
color pinkColor = color(255, 15, 112);

// ├─ FONT VARIABLES
PFont headerFont, labelFont, monoFont;

// ├─ FIXED PANEL COORDINATES (8 PANELS)
float panelX1, panelY1, panelW1, panelH1;
float panelX2, panelY2, panelW2, panelH2;
float panelX3, panelY3, panelW3, panelH3;
float panelX4, panelY4, panelW4, panelH4;
float panelX5, panelY5, panelW5, panelH5;
float panelX6, panelY6, panelW6, panelH6;
float panelX7, panelY7, panelW7, panelH7;
float panelX8, panelY8, panelW8, panelH8;

// ═══════════════════════════════════════════════════════════════════════════
//                              SETUP
// ═══════════════════════════════════════════════════════════════════════════

void setup() {
  size(1900, 1024, P2D);
  smooth(8);

  headerFont = createFont("Arial Bold", 36);
  labelFont = createFont("Arial", 14);
  monoFont = createFont("Courier New", 13);

  println("RC TANDEM HELICOPTER SIGNAL MONITOR - V012 (8 PANELS + 2D SWASHPLATE)");
  println("Window: 1900x1100 - Fixed Layout\n");
  println("CONTROL INSTRUCTIONS:");
  println("  - Left Stick -> Throttle (Y axis) / Yaw (X axis)");
  println("  - Right Stick -> Pitch (Y axis) / Roll (X axis)");
  println("  - 3-Position Switches: Click to cycle through positions\n");
}

// ═══════════════════════════════════════════════════════════════════════════
//                      FIXED PANEL COORDINATES (8 PANELS)
// ═══════════════════════════════════════════════════════════════════════════

void calculatePanelCoordinates() {
  // PANEL 1: CHANNEL VALUES (Top Left)
  panelX1 = 20;
  panelY1 = 120;
  panelW1 = 230;
  panelH1 = 380;

  // PANEL 2: JOYSTICK POSITION (Bottom Left)
  panelX2 = 20;
  panelY2 = 510;
  panelW2 = 380;
  panelH2 = 500;

  // PANEL 3: HUD (Top Middle-Left)
  panelX3 = 260;
  panelY3 = 120;
  panelW3 = 600;
  panelH3 = 380;

  // PANEL 4: CONTROL VALUES 1 (Bottom Middle-Left)
  panelX4 = 410;
  panelY4 = 510;
  panelW4 = 220;
  panelH4 = 500;

  // PANEL 5: MIXER OUTPUT (Bottom Middle-Right)
  panelX5 = 870;
  panelY5 = 510;
  panelW5 = 720;
  panelH5 = 500;

  // PANEL 6: SWASHPLATES (Top Right - Full Height)
  panelX6 = 1600;
  panelY6 = 120;
  panelW6 = 250;
  panelH6 = 887;

  // PANEL 7: SERVO SIMULATOR (Top Center-Right)
  panelX7 = 870;
  panelY7 = 120;
  panelW7 = 720;
  panelH7 = 380;

  // PANEL 8: CONTROL VALUES 2 (Bottom Middle)
  panelX8 = 640;
  panelY8 = 510;
  panelW8 = 220;
  panelH8 = 500;
}

// ═══════════════════════════════════════════════════════════════════════════
//                           MAIN LOOP
// ═══════════════════════════════════════════════════════════════════════════

void draw() {
  background(bgColor);

  // Calculate fixed coordinates
  calculatePanelCoordinates();

  // Calculate values from RC inputs
  calculateValues();

  // Calculate mixer outputs
  calculateMixer();

  // Auto simulation (AUX channels)
  simulateAuxChannels();

  // UI Drawings
  drawHeader();
  drawChannelBars();
  drawControlSticks();
  drawHUDPanel();
  drawControlValuesPanel1();
  drawControlValuesPanel2();
  drawMixerOut();
  drawSwashplatesPanel();
  drawDebugPanel();
  drawServoPanel();
}

// ════════════════════════════════════════════════════════════════════════════
//                         CALCULATIONS
// ════════════════════════════════════════════════════════════════════════════

void calculateValues() {
  ss4 = floor(map(constrain(aux1, 1000, 2000), 1000, 2000, -50, 50));
  ss5 = floor(map(constrain(aux2, 1000, 2000), 1000, 2000, -50, 50));
  ss6 = floor(map(constrain(aux3, 1000, 2000), 1000, 2000, -50, 50));
  ss7 = floor(map(constrain(aux4, 1000, 2000), 1000, 2000, -50, 50));
  
  //ss6 = 0;

  ss0 = map(throttle, 1000, 2000, 0, 800);

  ss1 = map(roll, 1000, 2000, -0.9, 0.9);
  ss2 = map(pitch, 1000, 2000, -0.9, 0.9);
  ss3 = map(yaw, 1000, 2000, -1.8, 1.8);

  X1 = -(ss1 * 100);
  Y1 = +(ss2 * 100);
  Z1 = -(ss3 * 100);
}

void calculateMixer() {
  fAA1 = (Ao1 - ss0) + (-Z1) + (-X1) + (Y1);
  fEE1 = (Eo1 - ss0) + (-Y1);
  fPP1 = (Po1 - ss0) + (Z1) + (X1) + (Y1);

  rAA1 = (Ao1 - ss0) + (Z1) + (-X1) + (-Y1);
  rEE1 = (Eo1 - ss0) + (Y1);
  rPP1 = (Po1 - ss0) + (-Z1) + (X1) + (-Y1);

  fAA1 = constrain(fAA1, 1000, 2000);
  fEE1 = constrain(fEE1, 1000, 2000);
  fPP1 = constrain(fPP1, 1000, 2000);
  rAA1 = constrain(rAA1, 1000, 2000);
  rEE1 = constrain(rEE1, 1000, 2000);
  rPP1 = constrain(rPP1, 1000, 2000);
}

void simulateAuxChannels() {
  float t = millis() / 1000.0;
  aux1 = random(1) > 0.98 ? (aux1 == 2000 ? 1000 : 2000) : aux1;
  aux2 = 1000 + (sin(t * 0.3) + 1) * 500;
  aux3 = 1000 + (cos(t * 0.25) + 1) * 500;
  aux4 = 1000 + 500;
}

// ═════════════════════════════════════════════════════════════════════════════
//                            HEADER RENDER
// ═════════════════════════════════════════════════════════════════════════════

void drawHeader() {
  fill(accentColor);
  textAlign(CENTER);
  textFont(headerFont);
  textSize(36);
  text("RC TANDEM HELICOPTER SIGNAL MONITOR - V012", width/2, 50);

  fill(accentColor);
  circle(width/2 - 300, 80, 12);

  textFont(labelFont);
  textSize(18);
  textAlign(CENTER);
  text("MANUAL CONTROL MODE", width/2, 85);

  fill(255);
  textAlign(LEFT);
  textSize(14);
  text("X: " + mouseX + "  Y: " + mouseY, 10, 20);
}

// ═════════════════════════════════════════════════════════════════════════════
//                      CHANNEL BARS RENDER
// ═════════════════════════════════════════════════════════════════════════════

void drawChannelBars() {
  fill(panelColor);
  stroke(accentColor, 80);
  strokeWeight(2);
  rect(panelX1, panelY1, panelW1, panelH1, 10);

  fill(accentColor);
  textAlign(CENTER);
  textFont(headerFont);
  textSize(18);
  text("CHANNEL VALUES", panelX1 + panelW1/2, panelY1 + 25);

  float startX = panelX1 + 10;
  float startY = panelY1 + 45;
  float barWidth = panelW1 - 20;
  float barHeight = 12;
  float spacing = 35;

  drawChannelBar(startX, startY, barWidth, barHeight, "THR", throttle, accentColor);
  drawChannelBar(startX, startY + spacing, barWidth, barHeight, "PIT", pitch, accentColor);
  drawChannelBar(startX, startY + spacing*2, barWidth, barHeight, "YAW", yaw, accentColor);
  drawChannelBar(startX, startY + spacing*3, barWidth, barHeight, "ROL", roll, accentColor);
  drawChannelBar(startX, startY + spacing*4, barWidth, barHeight, "AUX1", aux1, warningColor);
  drawChannelBar(startX, startY + spacing*5, barWidth, barHeight, "AUX2", aux2, warningColor);
  drawChannelBar(startX, startY + spacing*6, barWidth, barHeight, "AUX3", aux3, warningColor);
  drawChannelBar(startX, startY + spacing*7, barWidth, barHeight, "AUX4", aux4, warningColor);
}

void drawChannelBar(float x, float y, float w, float h, String label, float value, color barColor) {
  fill(textColor);
  textAlign(LEFT);
  textFont(labelFont);
  textSize(13);
  text(label, x, y - 8);

  fill(barColor);
  textAlign(RIGHT);
  textFont(monoFont);
  textSize(13);
  text(int(value), x + w - 5, y - 8);

  fill(26, 31, 53);
  noStroke();
  rect(x, y, w, h, 10);

  float percentage = map(value, 1000, 2000, 0, 1);
  fill(barColor);
  rect(x, y, w * percentage, h, 10);
}

// ═════════════════════════════════════════════════════════════════════════════
//                     JOYSTİCK POSİTİON RENDER
// ═════════════════════════════════════════════════════════════════════════════

void drawControlSticks() {
  fill(panelColor);
  stroke(accentColor, 80);
  strokeWeight(2);
  rect(panelX2, panelY2, panelW2, panelH2-20, 10);

  fill(accentColor);
  textAlign(CENTER);
  textFont(headerFont);
  textSize(18);
  text("JOYSTICK POSITION", panelX2 + panelW2/2, panelY2 + 25);

  fill(50, 180, 190);
  textFont(labelFont);
  textSize(13);
  textAlign(CENTER);
  text("Drag sticks with mouse", panelX2 + panelW2/2, panelY2 + 42);

  float leftStickX = panelX2 + 100;
  float leftStickY = panelY2 + 150;
  float rightStickX = panelX2 + 280;
  float rightStickY = panelY2 + 150;

  drawInteractiveStick(leftStickX, leftStickY, stickAreaSize,
    "Left Stick", "Throttle / Yaw",
    yaw, throttle, accentColor, leftStickDragging);

  drawInteractiveStick(rightStickX, rightStickY, stickAreaSize,
    "Right Stick", "Pitch / Roll", roll, pitch, warningColor, rightStickDragging);

  // 3-Position Switches
  float switchY = panelY2 + 320;
  draw3PositionSwitch(panelX2 + 50, switchY, "SW1", sw1_state, 0);
  draw3PositionSwitch(panelX2 + 120, switchY, "SW2", sw2_state, 1);
  draw3PositionSwitch(panelX2 + 190, switchY, "SW3", sw3_state, 2);
  draw3PositionSwitch(panelX2 + 260, switchY, "SW4", sw4_state, 3);
}

void drawInteractiveStick(float cx, float cy, float size, String title, String subtitle,
  float xVal, float yVal, color stickColor, boolean isDragging) {

  fill(textColor);
  textAlign(CENTER);
  textFont(labelFont);
  textSize(13);
  text(title, cx, cy - size/2 - 20);

  if (isDragging) {
    fill(bgColor);
    stroke(150, 80, 90);
    strokeWeight(3);
  } else {
    fill(bgColor);
    stroke(accentColor);
    strokeWeight(2);
  }
  rect(cx - size/2, cy - size/2, size, size, 8);

  stroke(accentColor, 50);
  strokeWeight(1);
  line(cx, cy - size/2, cx, cy + size/2);
  line(cx - size/2, cy, cx + size/2, cy);

  float stickX = map(xVal, 1000, 2000, cx - size/2 + 15, cx + size/2 - 15);
  float stickY = map(yVal, 1000, 2000, cy + size/2 - 15, cy - size/2 + 15);

  fill(stickColor);
  noStroke();
  if (isDragging) {
    circle(stickX, stickY, 20);
  } else {
    circle(stickX, stickY, 16);
  }

  fill(textColor);
  textFont(labelFont);
  textSize(13);
  textAlign(CENTER);
  text(subtitle, cx, cy + size/2 + 18);
}

// ═════════════════════════════════════════════════════════════════════════════
//                    3-POSITION SWITCH RENDER
// ═════════════════════════════════════════════════════════════════════════════

void draw3PositionSwitch(float x, float y, String label, int state, int switchID) {
  float switchHeight = 70;
  float switchWidth = 40;

  fill(26, 31, 53);
  stroke(accentColor, 80);
  strokeWeight(2);
  rect(x - switchWidth/2, y, switchWidth, switchHeight, 5);

  float topY = y + 10;
  float midY = y + switchHeight/2 - 5;
  float botY = y + switchHeight - 15;

  for (int i = 0; i < 3; i++) {
    float posY = (i == 0) ? topY : (i == 1) ? midY : botY;

    if (i == state) {
      fill(accentColor);
      stroke(accentColor);
      strokeWeight(2);
    } else {
      fill(80, 100, 140);
      stroke(accentColor, 40);
      strokeWeight(1);
    }
    circle(x, posY, 8);
  }

  fill(textColor);
  textAlign(CENTER);
  textFont(labelFont);
  textSize(13);
  text(label, x, y + switchHeight + 15);
}

// ═════════════════════════════════════════════════════════════════════════════
//                     HUD PANEL RENDER
// ═════════════════════════════════════════════════════════════════════════════

void drawHUDPanel() {
  fill(panelColor);
  stroke(accentColor, 80);
  strokeWeight(2);
  rect(panelX3, panelY3, panelW3, panelH3, 10);

  fill(accentColor);
  textAlign(CENTER);
  textFont(headerFont);
  textSize(18);
  text("HUD", panelX3 + panelW3/2, panelY3 + 25);

  fill(10, 25, 35);
  stroke(accentColor, 40);
  strokeWeight(1);
  rect(panelX3 + 8, panelY3 + 45, panelW3 - 16, panelH3 - 60, 8);

  float altitude = ss0 * 10;
  float heading = map(yaw, 1000, 2000, 0, 360);
  float pitch_angle = map(pitch, 1000, 2000, -45, 45);
  float roll_angle = map(roll, 1000, 2000, -45, 45);
  float airspeed = ss0 * 2;
  float vvi = map(pitch, 1000, 2000, -5, 5);

  drawHUDElement(panelX3 + 15, panelY3 + 60, "ALT", int(altitude) + "m", blueColor);
  drawHUDElement(panelX3 + 15, panelY3 + 90, "HDG", int(heading) + "°", greenColor);
  drawHUDElement(panelX3 + 15, panelY3 + 120, "SPD", int(airspeed) + " km/h", greenColor);
   
  drawHUDElement(panelX3 + 15 , panelY3 + 150, "PIT", nf(pitch_angle, 0, 1) + "°", pinkColor);
  drawHUDElement(panelX3 + 15 , panelY3 + 180, "ROL", nf(roll_angle, 0, 1) + "°", blueColor);
  drawHUDElement(panelX3 + 15 , panelY3 + 210, "VVI", nf(vvi, 0, 1) + " m/s", warningColor); 
  
  
  //drawHUDElement(panelX3 + panelW3/2 - 20, panelY3 + 55, "PIT", nf(pitch_angle, 0, 1) + "°", pinkColor);
  //drawHUDElement(panelX3 + panelW3/2 - 20, panelY3 + 85, "ROL", nf(roll_angle, 0, 1) + "°", blueColor);
  //drawHUDElement(panelX3 + panelW3/2 - 20, panelY3 + 115, "VVI", nf(vvi, 0, 1) + " m/s", warningColor);

  drawCompassRose(panelX3 + panelW3/2, panelY3 + 270, 40, heading);
}

void drawHUDElement(float x, float y, String label, String value, color col) {
  fill(col);
  textAlign(LEFT);
  textFont(labelFont);
  textSize(13);
  text(label + ":", x, y);

  fill(textColor);
  textFont(monoFont);
  textSize(13);
  text(value, x + 45, y);
}

void drawCompassRose(float cx, float cy, float radius, float heading) {
  fill(26, 31, 53);
  stroke(accentColor, 150);
  strokeWeight(2);
  circle(cx, cy, radius * 3.2);

  fill(accentColor);
  textAlign(CENTER, CENTER);
  textFont(labelFont);
  textSize(13);

  pushMatrix();
  translate(cx, cy);
  rotate(-radians(heading));

  text(" N", 0, -radius - 15   );
  text(" S", 0,  radius + 15   );
  text(" E",     radius + 15, 0);
  text(" W",    -radius - 15, 0);

  stroke(warningColor);
  strokeWeight(3);
  line(0, 0, 0, -radius);

  popMatrix();

  fill(warningColor);
  textAlign(CENTER, CENTER);
  textFont(monoFont);
  textSize(13);
  text(int(heading) + "°", cx, cy + radius + 30);
}

// ═════════════════════════════════════════════════════════════════════════════
//                   CONTROL VALUES PANEL 1 RENDER
// ═════════════════════════════════════════════════════════════════════════════

void drawControlValuesPanel1() {
  fill(panelColor);
  stroke(accentColor, 80);
  strokeWeight(2);
  rect(panelX4, panelY4, panelW4, panelH4-20, 10);

  fill(accentColor);
  textAlign(CENTER);
  textFont(headerFont);
  textSize(14);
  text("CONTROL 1", panelX4 + panelW4/2, panelY4 + 25);

  float startX = panelX4 + 8;
  float startY = panelY4 + 50;
  float lineHeight = 28;

  fill(blueColor);
  textAlign(LEFT);
  textFont(monoFont);
  textSize(13);
  text("ss0:", startX, startY);
  fill(textColor);
  text(nf(ss0, 0, 1), startX + 50, startY);

  fill(greenColor);
  text("ss1:", startX, startY + lineHeight);
  fill(textColor);
  text(nf(ss1, 0, 3), startX + 50, startY + lineHeight);

  fill(pinkColor);
  text("ss2:", startX, startY + lineHeight*2);
  fill(textColor);
  text(nf(ss2, 0, 3), startX + 50, startY + lineHeight*2);

  fill(warningColor);
  text("ss3:", startX, startY + lineHeight*3);
  fill(textColor);
  text(nf(ss3, 0, 3), startX + 50, startY + lineHeight*3);

  fill(accentColor);
  text("X1:", startX, startY + lineHeight*5);
  fill(textColor);
  text(nf(X1, 0, 1), startX + 50, startY + lineHeight*5);

  fill(accentColor);
  text("Y1:", startX, startY + lineHeight*6);
  fill(textColor);
  text(nf(Y1, 0, 1), startX + 50, startY + lineHeight*6);
}

// ═════════════════════════════════════════════════════════════════════════════
//                   CONTROL VALUES PANEL 2 RENDER
// ═════════════════════════════════════════════════════════════════════════════

void drawControlValuesPanel2() {
  fill(panelColor);
  stroke(accentColor, 80);
  strokeWeight(2);
  rect(panelX8, panelY8, panelW8, panelH8-20, 10);

  fill(accentColor);
  textAlign(CENTER);
  textFont(headerFont);
  textSize(14);
  text("CONTROL 2", panelX8 + panelW8/2, panelY8 + 25);

  float startX = panelX8 + 8;
  float startY = panelY8 + 50;
  float lineHeight = 28;

  fill(accentColor);
  textAlign(LEFT);
  textFont(monoFont);
  textSize(13);
  text("Z1:", startX, startY);
  fill(textColor);
  text(nf(Z1, 0, 1), startX + 50, startY);

  fill(blueColor);
  text("ss4:", startX, startY + lineHeight);
  fill(textColor);
  text(nf(ss4, 0, 0), startX + 50, startY + lineHeight);

  fill(greenColor);
  text("ss5:", startX, startY + lineHeight*2);
  fill(textColor);
  text(nf(ss5, 0, 0), startX + 50, startY + lineHeight*2);

  fill(blueColor);
  text("Ao1:", startX, startY + lineHeight*4);
  fill(textColor);
  text(nf(Ao1, 0, 0), startX + 50, startY + lineHeight*4);

  fill(greenColor);
  text("Eo1:", startX, startY + lineHeight*5);
  fill(textColor);
  text(nf(Eo1, 0, 0), startX + 50, startY + lineHeight*5);

  fill(pinkColor);
  text("Po1:", startX, startY + lineHeight*6);
  fill(textColor);
  text(nf(Po1, 0, 0), startX + 50, startY + lineHeight*6);
}

// ═════════════════════════════════════════════════════════════════════════════
//                     MIXER OUTPUT RENDER
// ═════════════════════════════════════════════════════════════════════════════

void drawMixerOut() {
  fill(panelColor);
  stroke(accentColor, 80);
  strokeWeight(2);
  rect(panelX5, panelY5, panelW5, panelH5-20, 10);

  fill(accentColor);
  textAlign(CENTER);
  textFont(headerFont);
  textSize(16);
  text("MIXER OUTPUT", panelX5 + panelW5/2, panelY5 + 25);

  fill(50, 180, 190);
  textFont(labelFont);
  textSize(13);
  textAlign(CENTER);
  text("Front / Rear CCPM", panelX5 + panelW5/2, panelY5 + 40);

  float barStartX = panelX5 + 55;
  float barStartY = panelY5 + 65;
  float barSpacing = panelW5 / 7;
  float barWidth = 15;
  float barHeight = 250;

  fill(textColor);
  textAlign(CENTER);
  textFont(labelFont);
  textSize(14);
  text("F", barStartX + 20 + barSpacing - 11, barStartY - 12);

  drawVerticalServoBar(barStartX, barStartY, barWidth, barHeight, "P", fPP1, blueColor);
  drawVerticalServoBar(barStartX + barSpacing, barStartY, barWidth, barHeight, "E", fEE1, greenColor);
  drawVerticalServoBar(barStartX + barSpacing * 2, barStartY, barWidth, barHeight, "A", fAA1, pinkColor);

  fill(textColor);
  textAlign(CENTER);
  textFont(labelFont);
  textSize(14);
  text("R", barStartX + barSpacing * 4.5 + 38, barStartY - 12);

  drawVerticalServoBar(barStartX + barSpacing * 3.8, barStartY, barWidth, barHeight, "P", rPP1, blueColor);
  drawVerticalServoBar(barStartX + barSpacing * 4.8, barStartY, barWidth, barHeight, "E", rEE1, greenColor);
  drawVerticalServoBar(barStartX + barSpacing * 5.8, barStartY, barWidth, barHeight, "A", rAA1, pinkColor);
}

void drawVerticalServoBar(float x, float y, float w, float h, String label, float value, color barColor) {
  fill(26, 31, 53);
  stroke(barColor, 80);
  strokeWeight(1.5);
  rect(x, y, w, h, 4);

  float percentage = map(value, 1000, 2000, 0, 1);
  fill(barColor);
  noStroke();
  rect(x, y + h - (h * percentage), w, h * percentage, 4);

  fill(barColor);
  textAlign(CENTER);
  textFont(monoFont);
  textSize(13);
  text(int(value), x + w/2, y + h + 12);

  fill(textColor);
  textAlign(CENTER);
  textFont(labelFont);
  textSize(13);
  text(label, x + w/2, y + h + 23);

// THROTTLE HORIZONTAL BAR (below all vertical bars)
  int throttleBarY = 900;
  int throttleBarX = 970;
  int throttleBarWidth = 510;
  int throttleBarHeight = 15;
  
  drawHorizontalThrottleBar(throttleBarX, throttleBarY, throttleBarWidth, throttleBarHeight, "THROTTLE: ", ss0, accentColor);

 

}

void drawHorizontalThrottleBar(int x, int y, int w, int h, String label, float value, color barColor) {
  // Label
  fill(textColor);
  textAlign(LEFT);
  textFont(labelFont);
  textSize(14);
  
  
  text(label +nf(throttle, 4, -1)  + " µs", x, y - 10);
  // int(value)
  // Bar background
  fill(26, 31, 53);
  stroke(barColor, 80);
  strokeWeight(2);
  rect(x, y, w, h, 6);

  // Bar fill (0-800 range - fills left to right)
  float percentage = map(value, 0, 800, 0, 1);
  fill(barColor);
  noStroke();
  rect(x, y, w * percentage, h, 6);
  
  // Percentage text overlay
  fill(barColor, 200);
  textAlign(CENTER);
  textFont(monoFont);
  textSize(14);
  text(int(percentage * 100) + " % units", x + w/2, y-20 + h/2 + 5);
}


//nf(Po1, 0, 0)



// ═════════════════════════════════════════════════════════════════════════════
//                   SWASHPLATES PANEL RENDER (2D LINEAR)
// ═════════════════════════════════════════════════════════════════════════════

void drawSwashplatesPanel() {
  fill(panelColor);
  stroke(accentColor, 80);
  strokeWeight(2);
  rect(panelX6, panelY6, panelW6, panelH6-20, 10);

  fill(accentColor);
  textAlign(CENTER);
  textFont(headerFont);
  textSize(18);
  text("SWASHPLATES 2D", panelX6 + panelW6/2, panelY6 + 30);

  fill(50, 180, 190);
  textFont(labelFont);
  textSize(13);
  textAlign(CENTER);
  text("2D CCPM 120° Triangle", panelX6 + panelW6/2, panelY6 + 50);

  float swashY = panelY6 + 220;
  float swashSpacing = panelW6 / 2.3;

  drawSwashplateDetailed(panelX6 + 120, swashY, "ÖN",
    fPP1, fEE1, fAA1, blueColor, greenColor, pinkColor);

  drawSwashplateDetailed(panelX6 + 120, swashY + 230, "ARKA",
    rPP1, rEE1, rAA1, blueColor, greenColor, pinkColor);
}

void drawSwashplateDetailed(float cx, float cy, String label,
  float pitchVal, float elevatorVal, float aileronVal,
  color pitchColor, color elevatorColor, color aileronColor) {

  pushMatrix();
  translate(cx, cy);

  fill(accentColor);
  textAlign(CENTER, CENTER);
  textFont(labelFont);
  textSize(13);
  text(label, 0, -70);

  stroke(255, 255, 50, 153);
  strokeWeight(1.5);
  line(-50, 0, 50, 0);

  float pPos = map(pitchVal, 1000, 2000, 40, -40);
  float ePos = map(elevatorVal, 1000, 2000, 40, -40);
  float aPos = map(aileronVal, 1000, 2000, 40, -40);

  float pX = 0, pY = -45;
  float eX = -39, eY = 22.5;
  float aX = 39, aY = 22.5;

  stroke(255, 50, 0, 204);
  strokeWeight(2);
  noFill();
  beginShape();
  vertex(pX, pY + pPos);
  vertex(eX, eY + ePos);
  vertex(aX, aY + aPos);
  endShape(CLOSE);

  fill(255, 50, 0, 38);
  beginShape();
  vertex(pX, pY + pPos);
  vertex(eX, eY + ePos);
  vertex(aX, aY + aPos);
  endShape(CLOSE);

  stroke(255, 255, 255, 26);
  strokeWeight(0.8);
  circle(0, 0, 40);
  circle(0, 0, 80);

  fill(accentColor);
  noStroke();
  circle(0, 0, 4);

  drawServoArm(pX, pY, pPos, pitchVal, pitchColor, "P");
  drawServoArm(eX, eY, ePos, elevatorVal, elevatorColor, "E");
  drawServoArm(aX, aY, aPos, aileronVal, aileronColor, "A");

  popMatrix();
}

void drawServoArm(float baseX, float baseY, float offset, float value, color col, String label) {
  float servoX = baseX;
  float servoY = baseY + offset;

  stroke(col);
  strokeWeight(3);
  line(baseX, baseY, servoX, servoY);

  fill(80, 80, 80, 230);
  stroke(col);
  strokeWeight(1);
  circle(baseX, baseY, 8);

  fill(col);
  stroke(255);
  strokeWeight(1);
  circle(servoX, servoY, 9);

  fill(255);
  textAlign(CENTER, CENTER);
  textFont(monoFont);
  textSize(13);
  text(label, baseX, baseY - 16);

  fill(col);
  textSize(13);
  text(int(value) + "µs", servoX, servoY + 16);
}

// ═════════════════════════════════════════════════════════════════════════════
//                       DEBUG PANEL RENDER
// ═════════════════════════════════════════════════════════════════════════════

void drawDebugPanel() {
  float debugX = panelX6;
  float debugY = panelY6 + panelH6 - 220;
  float debugW = panelW6;
  float debugH = 200;

  fill(panelColor);
  stroke(accentColor, 80);
  strokeWeight(2);
  rect(debugX, debugY, debugW, debugH-20, 10);

  fill(accentColor);
  textAlign(CENTER);
  textFont(headerFont);
  textSize(14);
  text("DEBUG", debugX + debugW/2, debugY + 20);

  float startX = debugX + 12;
  float startY = debugY + 40;
  float lineHeight = 18;

  fill(textColor);
  textAlign(LEFT);
  textFont(monoFont);
  textSize(13);

  text("F-AA1: " + nf(fAA1, 4, 0), startX, startY);
  text("R-AA1: " + nf(rAA1, 4, 0), startX + debugW/2 - 10, startY);

  text("F-EE1: " + nf(fEE1, 4, 0), startX, startY + lineHeight);
  text("R-EE1: " + nf(rEE1, 4, 0), startX + debugW/2 - 10, startY + lineHeight);

  text("F-PP1: " + nf(fPP1, 4, 0), startX, startY + lineHeight*2);
  text("R-PP1: " + nf(rPP1, 4, 0), startX + debugW/2 - 10, startY + lineHeight*2);
}

// ═════════════════════════════════════════════════════════════════════════════
//                   SERVO SIMULATOR PANEL RENDER
// ═════════════════════════════════════════════════════════════════════════════

void drawServoPanel() {
  fill(panelColor);
  stroke(accentColor, 80);
  strokeWeight(2);
  rect(panelX7, panelY7, panelW7, panelH7, 10);

  fill(accentColor);
  textAlign(CENTER);
  textFont(headerFont);
  textSize(14);
  text("SERVO LIMIT SIMULATOR", panelX7 + panelW7/2, panelY7 + 25);

  fill(textColor);
  textAlign(CENTER);
  textFont(labelFont);
  textSize(13);
  text("Total servo angle", panelX7 + panelW7/2, panelY7 + 60);

  /*
 // Main container
   fill(10, 22, 40, 242);
   stroke(0, 255, 136);
   strokeWeight(4);
   rect(panelX7 - 400, panelY7 - 250, 800, 500, 8);
   */
  // Title
  fill(0, 255, 136);
  textAlign(CENTER, CENTER);
  textSize(20);
  text("SWASHPLATE CONTROL SYSTEM", panelX7, panelY7 - 220);

  // Front Swashplate (Left)
  drawSwashplateDetailed(panelX7+190, panelY7+220, "ÖN SWASHPLATE",
    fPP1, fEE1, fAA1, color(0, 220, 255));

  // Rear Swashplate (Right)
  drawSwashplateDetailed(panelX7+520, panelY7+220, "ARKA SWASHPLATE",
    rPP1, rEE1, rAA1, color(255, 160, 0));

  // Connection line
  stroke(0, 255, 136, 77);
  strokeWeight(2);
  strokeDash(new float[]{10, 5});
  line(panelX7 - 50, panelY7, panelX7 + 50, panelY7);
  noStrokeDash();
}

void drawSwashplateDetailed(float cx, float cy, String label,
  float pitchVal, float elevatorVal, float aileronVal,
  color accentColor) {
  pushMatrix();
  translate(cx, cy);

  // Label
  fill(accentColor);
  textAlign(CENTER, CENTER);
  textSize(14);
  text(label, 0, -120);

  // Reference line (1500µs)
  stroke(255, 255, 50, 153);
  strokeWeight(2);
  line(-120, 0, 120, 0);

  fill(255, 255, 50, 204);
  textAlign(RIGHT, CENTER);
  textSize(13);
  text("1500µs", -130, 0);

  // Calculate servo positions
  float pPos = map(pitchVal, 1000, 2000, 80, -80);    // Left - Blue
  float ePos = map(elevatorVal, 1000, 2000, 80, -80); // Center - Green
  float aPos = map(aileronVal, 1000, 2000, 80, -80);  // Right - Pink

  // Swashplate triangle
  stroke(255, 50, 0, 204);
  strokeWeight(4);
  noFill();
  beginShape();
  vertex(-80, pPos);
  vertex(0, ePos);
  vertex(80, aPos);
  endShape(CLOSE);

  fill(255, 50, 0, 38);
  beginShape();
  vertex(-80, pPos);
  vertex(0, ePos);
  vertex(80, aPos);
  endShape(CLOSE);

  // Grid lines
  stroke(255, 255, 255, 26);
  strokeWeight(1);
  for (int i = -60; i <= 60; i += 20) {
    line(-120, i, 120, i);
  }

  // Servos
  drawServo(-80, pPos, pitchVal,    color(11, 146, 255), "P");
  drawServo(  0, ePos, elevatorVal, color(63, 169, 34) , "E");
  drawServo( 80, aPos, aileronVal,  color(255, 15, 112), "A");

  popMatrix();
}

void drawServo(float x, float yPos, float value, color col, String label) {
  // Servo arm
  stroke(col);
  strokeWeight(6);
  line(x, 80, x, yPos);

  // Base
  fill(80, 80, 80, 230);
  stroke(col);
  strokeWeight(2);
  rect(x - 12, 80, 24, 15);

  // Connection point
  fill(col);
  stroke(255);
  strokeWeight(2);
  circle(x, yPos, 16);

  // Label
  fill(255);
  textAlign(CENTER, CENTER);
  textSize(16);
  text(label, x, 105);

  // Value
  fill(col);
  textSize(13);
  text(nf(value, 0, -1), x, 120);
  
  // Position indicator
  stroke(255, 255, 255, 51);
  strokeWeight(1);
  strokeDash(new float[]{3, 3});
  line(x - 15, yPos, x + 15, yPos);
  noStrokeDash();

  // Delta
  float delta = value - 1500;
  String deltaText = delta > 0 ? "+" + nf(delta, 4, -1) :"-"+ nf(delta, 4, -1);
  fill(delta > 0 ? color(0, 255, 136) : color(255, 85, 85));
  textSize(13);
  text(deltaText, x + 25, yPos-25);
  //text(nf(value,0,-1), x + 25, yPos-40);
}

// ═════════════════════════════════════════════════════════════════════════════
//                         MOUSE HANDLERS
// ═════════════════════════════════════════════════════════════════════════════

void mousePressed() {
  // Left stick control
  float leftStickCx = panelX2 + 100;
  float leftStickCy = panelY2 + 150;

  if (isInsideStick(mouseX, mouseY, leftStickCx, leftStickCy, stickAreaSize)) {
    leftStickDragging = true;
  }

  // Right stick control
  float rightStickCx = panelX2 + 280;
  float rightStickCy = panelY2 + 150;

  if (isInsideStick(mouseX, mouseY, rightStickCx, rightStickCy, stickAreaSize)) {
    rightStickDragging = true;
  }

  // 3-Position Switches
  float switchY = panelY2 + 320;

  if (isInsideSwitch(mouseX, mouseY, panelX2 + 50, switchY)) {
    sw1_state = (sw1_state + 1) % 3;
  }
  if (isInsideSwitch(mouseX, mouseY, panelX2 + 120, switchY)) {
    sw2_state = (sw2_state + 1) % 3;
  }
  if (isInsideSwitch(mouseX, mouseY, panelX2 + 190, switchY)) {
    sw3_state = (sw3_state + 1) % 3;
  }
  if (isInsideSwitch(mouseX, mouseY, panelX2 + 260, switchY)) {
    sw4_state = (sw4_state + 1) % 3;
  }
}

void mouseReleased() {
  leftStickDragging = false;
  rightStickDragging = false;
}

void mouseDragged() {
  float leftStickCx = panelX2 + 100;
  float leftStickCy = panelY2 + 150;

  float rightStickCx = panelX2 + 280;
  float rightStickCy = panelY2 + 150;

  if (leftStickDragging) {
    yaw = constrainStickValue(mouseX, (int)leftStickCx, stickAreaSize);
    throttle = constrainStickValue(mouseY, (int)leftStickCy, stickAreaSize);
    throttle = 3000 - throttle;
  }

  if (rightStickDragging) {
    roll = constrainStickValue(mouseX, (int)rightStickCx, stickAreaSize);
    pitch = constrainStickValue(mouseY, (int)rightStickCy, stickAreaSize);
    pitch = 3000 - pitch;
  }
}

// ═════════════════════════════════════════════════════════════════════════════
//                            HELPER FUNCTIONS
// ═════════════════════════════════════════════════════════════════════════════

boolean isInsideStick(int mx, int my, float cx, float cy, float size) {
  return mx > cx - size/2 && mx < cx + size/2 &&
    my > cy - size/2 && my < cy + size/2;
}

boolean isInsideSwitch(int mx, int my, float cx, float cy) {
  return mx > cx - 25 && mx < cx + 25 &&
    my > cy && my < cy + 70;
}

float constrainStickValue(int mousePos, int centerPos, float size) {
  float value = map(mousePos, centerPos - size/2 + 15, centerPos + size/2 - 15, 1000, 2000);
  return constrain(value, 1000, 2000);
}


// Dashed line helper
void strokeDash(float[] pattern) {
  // Processing 3 doesn't support dashed lines natively
  // This is a placeholder
}

void noStrokeDash() {
  // Reset to solid line
}
