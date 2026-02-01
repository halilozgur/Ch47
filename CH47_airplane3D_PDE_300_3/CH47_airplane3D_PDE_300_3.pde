
/*   32ccGas engine Tandem Rc heli software
 ----------------------------------------------------------
 
 Ch-47 tandem Rc heli Cortex
 start-up  October-14-2016
 Written By  GeneralMemory (MEHMETHAN/HALIL OZGUR)
 File name CH47_Cortex R.XXX PDE/INO
 r300.02v 30/01/2026
 
 board  pinouts
 
 Yellow Connector            Black Connector                  Blue Connector
 o---< video in              o---< hall sensor                MEGA tx o--o tx OSD
 o---+ 12volt                o---+ 5volt                      MEGA rx o--o rx OSD 
 o---- ground                o---- ground 
 Red Connector   
 o---> video out             o---> throtle servo                o---< NC         
 o---+ 5volt                 o---+ 5volt                      M o---< D22 in  R
 o---- ground                o---- ground                     E o---< D21 in  A
 G o---< D20 in  D
 o---< gy701 sens            o---> kill servo                 A o---< D19 in  I
 o---+ 5volt                 o---+ 5volt                        o---< D18 in  O 
 o---- ground                o---- ground 
 
 o---< SBus true             o---> A
 o---- ground                o---> E   FRONT SERVOS
 o---< SBus invers           o---> P
 
 o---< ?                     o---> A
 o---+ 5volt                 o---> E   REAR SERVOS 
 o---- ground                o---> P
 
 -------------------------------------------------------------------------------------*/




import processing.video.*;
import processing.serial.*;
import java.awt.datatransfer.*;
import java.awt.Toolkit;
import processing.opengl.*;
import saito.objloader.*;
import g4p_controls.*;
import at.mukprojects.imageloader.*;
import at.mukprojects.imageloader.file.*;
import at.mukprojects.imageloader.image.*;
import peasy.*;

GKnob kb; 
GKnob kb1; 
GKnob kb2; 
GCustomSlider sdr0; 
GCustomSlider sdr1; 
GCustomSlider sdr2; 
GCustomSlider sdr3; 
GCustomSlider sdr4; 
GCustomSlider sdr5; 
GCustomSlider sdr6; 
GCustomSlider sdr7; 
GCustomSlider sdr8; 
GCustomSlider sdr9; 
GCustomSlider sdr10; 
GCustomSlider sdr11; 

PImage img2;
float[] diam;
String path = "yourPath";
ImageLoader loader;
ImageList list;
Image img;
Capture cam;

Movie movie;
float bxx;
float byy;
float bx;
float by;
int boxSize =75;
boolean overBox = false;
boolean locked = false;
float xOffset = 0.0; 
float yOffset = 0.0; 
float roll  = 0.0F;
float pitch = 0.0F;
float yaw   = 0.0F;
int Baud=115200;
int RPM = 0;
int   o = 1050;
float rotX1;
float rotY1;
float rotZ1;
float rotX2;
float rotY2;
float rotZ2;
float HOW;
float ss00;
float ss0;
float ss1;
float ss22;
float ss2;
float ss3;
float ss33;
int ss4;
int ss5;
int ss6;
float ss7;
float ss8;
float ss9;
float ss10;
float ss11;
float kbb;
float kbb1;
float kbb2;
float Kb1;
float Kb2;
float Ch1;
float Ch2;
float Ch3;
float Ch4;
float Ch5;
float Ch6;
float Ch7;
float Ch8;
float A0out;
float A1out;
float A2out;
float D2out;
float D3out;
float D18out;
float D19out;
float D20out;
float D21out;
float fAA1;
float fEE1;
float fPP1;
float rAA1;
float rEE1;
float rPP1;
float XXX2;
float YYY2;
float ZZZ2;
float X2X;
float Y2Y;
float Z2Z;

float X1;
float Y1;
float Z1;
float x1;
float y1;
float z1;

float Ao1=1900f;
float Eo1=1900f;
float Po1=1900f;

float V1=7;
float A1=1;
int Vi;
int cf=35;
float AEP1;
float aep1;
float aep11;
float AEP11;
float AEP111;
float AEPo1;
float c1;
float s1;
float c2; 
float s2;
float c3;
float s3;
float XXX;
float YYY;
float ZZZ;
float XX1;
float YY1;
float ZZ1;

int WWW=150;
int MMM=1050;
int HHH=50;


Serial       port;
final String serialConfigFile = "serialconfig.txt";
boolean      printSerial = false;
GPanel    configPanel;
GDropList serialList;
GLabel    serialLabel;
GLabel    calLabel;
GCheckbox printSerialCheckbox;
Landscape land = new Landscape();
GViewPeasyCam view1;
OBJModel model1;
//OBJModel model2;

int bgcol = 128;
//float angletot;
int cols, rows;
int scl= 25;
int w;
int h;
float W;
float H;
float A;
float altitude;
float angle = PI/3;
float flying = 0.03;
float flyRate = 0.03;
float  [][] terrain;
PVector[] pos;
PVector[] velocity;

//________________________________________________________________________________________________________
void setup()
{
  img2 = createImage(250, 250, ARGB);
  bx =width/2.0;
  by =height/2.0;
  w = 9000;//width*3;
  h = 6000;//height*2;
  cols = w / scl;
  rows = h / scl;
  terrain = new float[cols][rows];
  altitude = 0;

  model1 = new OBJModel(this);
  model1.load("Airplane1.obj");
  //model1.load("ch47_v4.obj");
  //model1.load("11803_Airplane_v1_l1");
  model1.scale(350);
  surface.setTitle("Ch47 Chinook CORTEX      General Memory              V300.02    30/01/2026");
  cursor(HAND);



  //________________________________________________________________________________________________________

  sdr0 = new GCustomSlider(this, width-MMM, height-height+40, 200, 120, "purple18px"); 
  sdr0.setLocalColorScheme(7); 
  sdr0.setOpaque(false); 
  sdr0.setValue(0.0); 
  sdr0.setNbrTicks(9); 
  sdr0.setShowLimits(true); 
  sdr0.setShowValue(true); 
  sdr0.setShowTicks(true); 
  sdr0.setStickToTicks(false); 
  sdr0.setEasing(1.0); 
  sdr0.setRotation(0.0); 
  sdr1 = new GCustomSlider(this, width-MMM, height-height+80, 200, 120, "blue18px");
  sdr1.setLocalColorScheme(9); 
  sdr1.setOpaque(false); 
  sdr1.setValue(0.50); 
  sdr1.setNbrTicks(9); 
  sdr1.setShowLimits(true); 
  sdr1.setShowValue(true); 
  sdr1.setShowTicks(true); 
  sdr1.setStickToTicks(false); 
  sdr1.setEasing(1.0); 
  sdr1.setRotation(0.0); 
  sdr2 = new GCustomSlider(this, width-MMM, height-height+120, 200, 120, "blue18px"); 
  sdr2.setLocalColorScheme(9); 
  sdr2.setOpaque(false); 
  sdr2.setValue(0.50); 
  sdr2.setNbrTicks(9); 
  sdr2.setShowLimits(true); 
  sdr2.setShowValue(true); 
  sdr2.setShowTicks(true); 
  sdr2.setStickToTicks(false); 
  sdr2.setEasing(1.0); 
  sdr2.setRotation(0.0); 
  sdr3 = new GCustomSlider(this, width-MMM, height-height+160, 200, 120, "blue18px"); 
  sdr3.setLocalColorScheme(9); 
  sdr3.setOpaque(false); 
  sdr3.setValue(0.50); 
  sdr3.setNbrTicks(9); 
  sdr3.setShowLimits(true); 
  sdr3.setShowValue(true); 
  sdr3.setShowTicks(true); 
  sdr3.setStickToTicks(false); 
  sdr3.setEasing(1.0); 
  sdr3.setRotation(0.0); 


  sdr4 = new GCustomSlider(this, width-MMM, height-height+200, 200, 120, "purple18px");  
  sdr4.setLocalColorScheme(1); 
  sdr4.setOpaque(false); 
  sdr4.setValue(0.50); 
  sdr4.setNbrTicks(9); 
  sdr4.setShowLimits(true); 
  sdr4.setShowValue(true); 
  sdr4.setShowTicks(true); 
  sdr4.setStickToTicks(false); 
  sdr4.setEasing(1.0); 
  sdr4.setRotation(0.0); 
  sdr5 = new GCustomSlider(this, width-MMM, height-height+240, 200, 120, "purple18px");  
  sdr5.setLocalColorScheme(1); 
  sdr5.setOpaque(false); 
  sdr5.setValue(0.50); 
  sdr5.setNbrTicks(9); 
  sdr5.setShowLimits(true); 
  sdr5.setShowValue(true); 
  sdr5.setShowTicks(true); 
  sdr5.setStickToTicks(false); 
  sdr5.setEasing(1.0); 
  sdr5.setRotation(0.0); 
  sdr6 = new GCustomSlider(this, width-MMM, height-height+280, 200, 120, "purple18px"); 
  sdr6.setLocalColorScheme(1); 
  sdr6.setOpaque(false); 
  sdr6.setValue(0.50); 
  sdr6.setNbrTicks(9); 
  sdr6.setShowLimits(true); 
  sdr6.setShowValue(true); 
  sdr6.setShowTicks(true); 
  sdr6.setStickToTicks(false); 
  sdr6.setEasing(1.0); 
  sdr6.setRotation(0.0); 
  sdr10 = new GCustomSlider(this, width-MMM, height-height+320, 200, 120, "red_yellow18px"); 
  sdr10.setLocalColorScheme(9); 
  sdr10.setOpaque(false); 
  sdr10.setValue(0.50); 
  sdr10.setNbrTicks(9); 
  sdr10.setShowLimits(true); 
  sdr10.setShowValue(true); 
  sdr10.setShowTicks(true); 
  sdr10.setStickToTicks(false); 
  sdr10.setEasing(1.0); 
  sdr10.setRotation(0.0);   
 //________________________________________________________________________________________________________
  println(Capture.list());

  String[] cameras = Capture.list();
  if (cameras == null) {
    println("Failed to retrieve the list of available cameras, will try the default...");
    cam = new Capture(this, 640, 360);
    Vi=0;
  } else if (cameras.length == 0) {
    println("There are no cameras available for capture.");
    Vi=0;
    //exit();
  } else {
    println("Available cameras:");
    printArray(cameras);
    cam = new Capture(this, cameras[0]);
    cam.start();
    Vi=1;
  }
//________________________________________________________________________________________________________




  /*
  int selectedPort = 0;
   String[] availablePorts = Serial.list();
   if (availablePorts == null) {
   println("ERROR: No serial ports available!");
   exit();
   }
   String[] serialConfig = loadStrings(serialConfigFile);
   if (serialConfig != null && serialConfig.length > 0) {
   String savedPort = serialConfig[0];
   
   // Check if saved port is in available ports.
   for (int i = 0; i < availablePorts.length; ++i) {
   if (availablePorts[i].equals(savedPort)) {
   selectedPort = i;
   }
   }
   }
   // Build serial config UI.
   configPanel = new GPanel(this, width-width+5, height-height+5, width-10, 40);
   serialLabel = new GLabel(this, 0, 18, 80, 25, "S.PORT= ");
   configPanel.addControl(serialLabel);
   serialList = new GDropList(this, 55, 22, 100, 200, 10);
   serialList.setItems(availablePorts, selectedPort);
   configPanel.addControl(serialList);
   calLabel = new GLabel(this, 300, 20, 350, 25, "10-01-2023 General Memory");
   configPanel.addControl(calLabel); 
   printSerialCheckbox = new GCheckbox(this, 170, 22, 200, 20, "SERIAL DATA");
   printSerialCheckbox.setSelected(printSerial);
   configPanel.addControl(printSerialCheckbox);
   // Set serial port.
   //setSerialPort(serialList.getSelectedText());
   
   */


  size(1200, 800, P3D);
  frameRate(30);
}
//________________________________________________________________________________________________________
void draw()
{  


  textAlign(LEFT, LEFT);
  textSize(12);
  textMode(SHAPE); 
//________________________________________________________________________________________________________
  int   sss4=50;
  int   sss5=50;
  int   sss6=50;
  ss4 = (Math.round(map((sdr4.getValueF()*100), 0, 100, -sss4, sss4)));
  ss5 = (Math.round(map((sdr5.getValueF()*100), 0, 100, -sss5, sss5)));
  ss6 = (Math.round(map((sdr6.getValueF()*100), 0, 100, -sss6, sss6)));
  
  /*
   float ddd=3.0;
   ss7 = map((sdr7.getValueF()*100), 0, 100, -ddd, ddd);
   ss8 = map((sdr8.getValueF()*100), 0, 100, -ddd, ddd);
   ss9 = map((sdr9.getValueF()*100), 0, 100, -ddd, ddd);
   ss11 =(Math.round(map((sdr11.getValueF()*100), 0, 100, 1900, 1100)));
   */
  
  ss0 = map((sdr0. getValueF()*100), 0, 100, 0, 800);
  ss00= map((sdr0. getValueF()*100), 0, 100, -0.9, 0.9);
  //ss10= map((sdr10.getValueF()*100), 0, 100, 0.9, -0.9);
  
  
  
  ss1 = map(  sdr1.getValueF()*100, 0, 100, -0.9, 0.9)+(radians(-XX1));
  ss2 = map(  sdr2.getValueF()*100, 0, 100, -0.9, 0.9)+(radians( YY1));
  ss3 = map(  sdr3.getValueF()*100, 0, 100, -1.8, 1.8)+(radians(-ZZ1));

  
//________________________________________________________________________________________________________  
  
  X1=-(ss1*100);
  Y1=+(ss2*100);
  Z1=-(ss3*100);

  AEP1 =    (((Ao1+Eo1+Po1)/3)-ss0);
  aep1 = map(( AEP1), 1100, 1900, 400, -400);


  XXX2=(((( Ao1-Po1)/2)/2)+0);
  YYY2=(((((Ao1+Po1)/2)-Eo1)/3)+0);
  ZZZ2=((   ZZ1*3)+0);

  fAA1 = (Ao1-ss0)+(-Z1)+(-X1)+( Y1);
  fEE1 = (Eo1-ss0)+(-Y1);
  fPP1 = (Po1-ss0)+( Z1)+( X1)+( Y1);
  rAA1 = (Ao1-ss0)+( Z1)+(-X1)+(-Y1);
  rEE1 = (Eo1-ss0)+( Y1);
  rPP1 = (Po1-ss0)+(-Z1)+( X1)+(-Y1);
  //________________________________________________________________________________________________________
  if (Vi==0) {   

    ambientLight(100, 100, 100);
    directionalLight(77, 29, 66, 6236, 2360, 10112);
    pointLight(69, 175, 0, 899, -112, 1798 );
    pointLight(218, 255, 235, 1236, 10000, -3596 );
    pointLight(-20, 106, 140, 112, -1124, 6517 );
    pointLight(120, 120, 123, -1236, 787, -5056 );
    pointLight(83, 43, 9, -10000, -10000, -10000);
    directionalLight(255, 128, 128, 10000, 0, -10000);
    background(3, 77, 74);
    imageMode(CENTER);
    textureMode(NORMAL);

    altitude =(1650+((1100-AEP1)*2));
    flying -= flyRate;
    if (altitude < 1000) {
      //altitude =-100;
      flyRate=0;
      //flying=0;
    } else if (altitude > 1000)
    {
      flyRate=flyRate;
    }
    if (altitude > 2000) {
      altitude =2000;
    }
    float yoff = flying;
    for (int y = 0; y < rows; y++) {
      float xoff = 0;
      for (int x = 0; x < cols; x++) {
        terrain[x][y] = map(noise(xoff, yoff), 0, 1, -100, 100);
        xoff += 0.07;
      }
      yoff += 0.07;
    }
    W=-(w/2);
    H=-(h/2);
    A=-altitude;
//________________________________________________________________________________________________________

    rotateX((ss2/3)+1.280);
    rotateY(-ss1);
    rotate(+ss3);
    translate(width/2, height/2, 0);
    if (AEP1 > 1500) {
      A=-100;
    } else {
      A=map(AEP1, 1500, 1900, -100, 1650);
    }
    translate(-600+W, -351+H, -350+(A/8));
    fill(134, 133, 129);
    noStroke();
    land.render(rows, cols, terrain);   
    //strokeWeight(1); 
    //noFill();
    //stroke(255, 200,200);
    //line(w, h-h, w-w,h);
    //line(w-w, h-h, w,h); 

//________________________________________________________________________________________________________
    resetMatrix();
    push();
    pop(); 
    imageMode(CORNERS);
    strokeWeight(1); 
    stroke(0, 200, 0);
    noFill();
    translate((width/2)-width, (height/2)- height, -697);
    rect(width-width, height-height, width, height  );
    line(width-width, height/2, width, height/2); 
    //line(width/2, height-height, width/2, height  ); 
    if (AEP1 > 1500) {
      A=-100;
    } else {
      A=map(AEP1, 1500, 1900, -100, 1650);
    }
    textRutin();
    translate(600, 521+(A/8), 0);
    stroke(0, 0, 255);
    rotateZ(ss1);
    rotateY(-(ss3/8));
    if (ss3 > 0) {
      ss3+=ss3;
    }
    if (ss3 < 0) {
      ss3-=ss3*3;
    }
    rotateX(-(ss2/8)-(ss3/16));
    rotateY(1.573);
    rotateX(1.573 );
    //translate(0,0,-131);
    //translate(40,0,-179);
    translate(40, 0, -79);
    rotateY(1.601-0.084);
    rotate(-1.573);
    noStroke();
    //pointLight(200, 200, 200, 9000, 4500, 10000);
    model1.draw();

//________________________________________________________________________________________________________
    
    resetMatrix();
    push();
    pop(); 
    imageMode(CORNERS);
    translate((width/2)-width, (height/2)- height, -630-27);
    translate(600, 521+(A/6.0), 0);
    translate(0, 23+56, -42-140);
    strokeWeight(1); 
    stroke(0, 255, 0);
    noFill();
    rotateY(radians(ZZZ2/4));
    circle(XXX2, YYY2, 300);
    strokeWeight(1);
  }

//________________________________________________________________________________________________________

  if (Vi==1) {   
    ambientLight(40, 40, 40);
    directionalLight(77, 29, 66, 6236, 2360, 10112);
    pointLight(69, 175, 0, 899, -112, 1798);
    pointLight(218, 255, 235, 1236, 10000, -3596);
    pointLight(-20, 106, 140, 112, -1124, 6517);
    pointLight(120, 120, 123, -1236, 787, -5056);
    pointLight(83, 43, 9, -10000, -10000, -10000);
    directionalLight(255, 128, 128, 10000, 0, -10000);
    background(3, 77, 74);
    imageMode(CENTER);
    textureMode(NORMAL);
    altitude =(1650+((1100-AEP1)*2));
    flying -= flyRate;
    if (altitude < 1000) {
      //altitude =-100;
      flyRate=0;
      flying=0;
    } else if (altitude > 1000)
    {
      flyRate=0.01;
    }
    if (altitude > 2000) {
      altitude =2000;
    }
    float yoff = flying;
    for (int y = 0; y < rows; y++) {
      float xoff = 0;
      for (int x = 0; x < cols; x++) {
        terrain[x][y] = map(noise(xoff, yoff), 0, 1, -100, 100);
        xoff += 0.07;
      }
      yoff += 0.07;
    }
    W=-(w/2);
    H=-(h/2);
    A=-altitude;

    rotateX(ss2/20);
    rotateY(ss1/20);
    rotate(-ss3/20);

    translate(width/2, height/2, 0);
    if (AEP1 > 1500) {
      A=-100;
    } else {
      A=map(AEP1, 1500, 1900, -100, 1650);
    }
    translate(W+3876+23, H+2640-19, (A/8)-1348-37);
    //fill(134, 133, 129);
    //noStroke();

    if (cam.available() == true) {
      cam.read();
    }
    image(cam, 0, 0, width*2, height*2);

    resetMatrix();
    push();
    pop(); 
    imageMode(CORNERS);
    strokeWeight(1); 
    stroke(0, 200, 0);
    noFill();
    translate((width/2)-width, (height/2)- height, -697);
    rect(width-width, height-height, width, height  );
    line(width-width, height/2, width, height/2); 
    //line(width/2, height-height, width/2, height  ); 
    if (AEP1 > 1500) {
      A=-100;
    } else {
      A=map(AEP1, 1500, 1900, -100, 1650);
    }
    textRutin();
    translate(600, 521+(A/8), 0);
    stroke(0, 0, 255);
    rotateZ(ss1);
    rotateY(-(ss3/8));
    if (ss3 > 0) {
      ss3+=ss3;
    }
    if (ss3 < 0) {
      ss3-=ss3*3;
    }
    rotateX(-(ss2/8)-(ss3/16));
    rotateY(1.573);
    rotateX(1.573 );
    //translate(0,0,-131);
    //translate(40,0,-179);
    translate(40, 0, -79);
    rotateY(1.601-0.084);
    rotate(-1.573);
    noStroke();
    //pointLight(200, 200, 200, 9000, 4500, 10000);
    model1.draw();

//________________________________________________________________________________________________________
    
    resetMatrix();
    push();
    pop(); 
    imageMode(CORNERS);
    translate((width/2)-width, (height/2)- height, -630-27);
    translate(600, 521+(A/6.0), 0);
    translate(0, 23+56, -42-140);
    strokeWeight(1); 
    stroke(0, 255, 0);
    noFill();
    rotateY(radians(ZZZ2/4));
    circle(XXX2, YYY2, 300);
    strokeWeight(1);
  }
  //placeCodeOnClipboard();
  //updateView1();
  buttons();
}



//________________________________________________________________________________________________________


void serialEvent(Serial p) 
{
  String incoming = p.readString();
  if (printSerial) {
    println(incoming);
  }
  if ((incoming.length() > 15))
  {
    String[] list = split(incoming, " ");
    if ( (list.length > 1) && (list[0].equals("AllData5:")) )
    {
      Ao1= int(list[1]);
      Eo1= int(list[2]);
      Po1= int(list[3]);
      XX1 = int(list[4]);
    }
    if ( (list.length > 1) && (list[0].equals("AllData6:")) )
    {
      YY1= int  (list[1]);
      ZZ1= int  (list[2]);
      V1 = float(list[3]);
      A1 = float(list[4]);
    }
  }
}

//________________________________________________________________________________________________________

void setSerialPort(String portName) {
  // Close the port if it's currently open.
  if (port != null) {
    port.stop();
  }

  try {
    // Open port.
    port = new Serial(this, portName, Baud);
    port.bufferUntil('\n');
    // Persist port in configuration.
    saveStrings(serialConfigFile, new String[] { portName });
  }

  catch (RuntimeException ex) {
    // Swallow error if port can't be opened, keep port closed.
    port = null;
  }
}

// UI event handlers

//________________________________________________________________________________________________________

void handlePanelEvents(GPanel panel, GEvent event) {
  // Panel events, do nothing.
}

//________________________________________________________________________________________________________

void handleDropListEvents(GDropList list, GEvent event) { 
  // Drop list events, check if new serial port is selected.
  if (list == serialList) {
    setSerialPort(serialList.getSelectedText());
  }
}

//________________________________________________________________________________________________________

void handleToggleControlEvents(GToggleControl checkbox, GEvent event) { 
  // Checkbox toggle events, check if print events is toggled.
  if (checkbox == printSerialCheckbox) {
    printSerial = printSerialCheckbox.isSelected();
  }
}

//________________________________________________________________________________________________________

void mousePressed() {
  if (overBox) { 
    locked = true; 
    fill(255, 255, 255);
  } else {
    locked = false;
  }
  xOffset = mouseX-bx; 
  yOffset = mouseY-by;
}

//________________________________________________________________________________________________________

void mouseDragged() {
  if (locked) {
    bx = mouseX-xOffset; 
    by = mouseY-yOffset;
  }
}

//________________________________________________________________________________________________________

void mouseReleased() {
  locked = false;
}

//________________________________________________________________________________________________________

void keyPressed() {
  if (key == 'w') {
    flyRate += 0.08;
  }
  if (key == 's') {
    flyRate -= 0.08;
  }
  if (key == 'q') {
    //A -= 100.08;
  }
  if (key == 'a') {
    //A += 100.08;
  }
  if (key == 'c') {
    placeCodeOnClipboard1();
  }
  if (key == 'f') {

    placeCodeOnClipboard2();
  }

  if (key == 'z') {
    sdr0.setValue(0.75); 
    sdr1.setValue(0.50); 
    sdr2.setValue(0.50);
    sdr3.setValue(0.50);
    sdr10.setValue(0.50);
    sdr4.setValue(0.50); 
    sdr5.setValue(0.50); 
    sdr6.setValue(0.50); 
    // sdr8.setValue(0.50);
    //sdr9.setValue(0.50);
    //sdr11.setValue(0.00);
    flyRate += 0.04;
  }

  if (key == CODED) {
  }
}

//________________________________________________________________________________________________________

/*
     void placeCodeOnClipboard1() {
 StringBuilder s = new StringBuilder();
 s.append("directionalLight("+ss4+","+ss5+","+ss6+","+ss7+","+ss8+","+ss9+");"  );
 if (GClip.copy(s.toString()))
 println("Paste code into empty Processing sketch");
 else
 System.err.println("UNABLE TO ACCESS CLIPBOARD");
 }
 
 void placeCodSSSSeOnClipboard2() {
 StringBuilder f = new StringBuilder();
 f.append("(ss4,ss5,ss6,ss7,ss8,ss9);"  );
 if (GClip.copy(f.toString()))
 println("Paste code into empty Processing sketch");
 else
 System.err.println("UNABLE TO ACCESS CLIPBOARD");
 }
 */

//________________________________________________________________________________________________________

void placeCodeOnClipboard1() {
  StringBuilder s = new StringBuilder();
  s.append("fill("+ss4+","+ss5+","+ss6+");"  );
  if (GClip.copy(s.toString()))
    println("Paste code into empty Processing sketch");
  else
    System.err.println("UNABLE TO ACCESS CLIPBOARD");
}

//________________________________________________________________________________________________________

void placeCodeOnClipboard2() {
  StringBuilder f = new StringBuilder();
  f.append("fill(ss4,ss5,ss6);"  );
  if (GClip.copy(f.toString()))
    println("Paste code into empty Processing sketch");
  else
    System.err.println("UNABLE TO ACCESS CLIPBOARD");
}

//________________________________________________________________________________________________________

void textRutin() {

  textMode(MODEL); 
  strokeWeight(2 ); 
  textSize(13);
  fill(100, 255, 255);
  text("  W / S = Speed  in/decrease   ", 1, 15);
  text("  z = set to all parameter     ", 1, 30);
  text(" Altitude =  "+nf(altitude-50, 0, 1), width/2-60, 25);
  
  textSize(15);
  fill(59, 255, 255);
  text("  fAA  "+nf(fAA1, 0, 1), width/2+450, height/4+20);
  text("  fEE  "+nf(fEE1, 0, 1), width/2+450, height/4+40);
  text("  fPP  "+nf(fPP1, 0, 1), width/2+450, height/4+60);
  text("  rAA  "+nf(rAA1, 0, 1), width/2+450, height/2+20);
  text("  rEE  "+nf(rEE1, 0, 1), width/2+450, height/2+40);
  text("  rPP  "+nf(rPP1, 0, 1), width/2+450, height/2+60);

  textSize(15);
  fill(59, 255, 255);
  text("  CP  "+nf(((fPP1+fEE1+fAA1+rPP1+rEE1+rAA1)/6), 0, 1), width/2-600, height/4-95);
  fill(255, 85, 0);
  text("ALT", width/2-500, height/4-95);
  fill(59, 255, 255);
  text("  X1  "+nf(X1, 0, 1), width/2-600, height/4-55);
  fill(255, 85, 0);
  text("ROOL ", width/2-500, height/4-55);
  fill(59, 255, 255);
  text("  Y1  "+nf(Y1, 0, 1), width/2-600, height/4-15);
  fill(255, 85, 0);
  text("PITCH ", width/2-500, height/4-15);
  fill(59, 255, 255);
  text("  Z1  "+nf(Z1, 0, 1), width/2-600, height/4+25);
  fill(255, 85, 0);
  text("YAW", width/2-500, height/4+25);
  fill(59, 255, 255);
  text("  S4   "+nf(ss0, 0, 1), width/2-600, height/4+65);
  text("  S5   "+nf(ss5, 0, 1), width/2-600, height/4+105);
  text("  S6   "+nf(ss6, 0, 1), width/2-600, height/4+145);
  text("  S10  "+nf(ss10, 0, 1), width/2-600, height/4+185);
  
  fill(255, 255, 255);
  text(nf(fPP1, 0, 1), width/2+420, height/4-160);
  text(nf(fEE1, 0, 1), width/2+350, height/4-160);
  text(nf(fAA1, 0, 1), width/2+280, height/4-160);
  text(nf(rAA1, 1, 1), width/2+420, height/2+150);
  text(nf(rEE1, 1, 1), width/2+350, height/2+150);
  text(nf(rPP1, 1, 1), width/2+280, height/2+150);
  
  textSize(20);
  text("P", width/2+420, height/4-15);
  text("E", width/2+350, height/4-15);
  text("A", width/2+280, height/4-15);
  text("P", width/2+420, height/2-15);
  text("E", width/2+350, height/2-15);
  text("A", width/2+280, height/2-15);
  
  textSize(13);
  fill(0, 0, 0);
  stroke(200, 255, 0);
  line(width/2, height-height+70, width/2, height-70); 
  line(width-width, height/2, width, height/2);
  
  fill(235, 139, 255);
  stroke(235, 139, 255);
  line(((width/2)-150), ((height/2))+(-Y1/0.8)+(X1*2), ((width/2)+150), ((height/2))+(-Y1/0.8)-(X1*2));
  fill(255, 0, 0);
  stroke(255, 0, 0);
  strokeWeight(2); 
  line(width/2, ((height/2)-100)+(-Y1*2), width/2, ((height/2)+100)+(-Y1*2));
  line((width/2)-100, (height/2)+(-Y1*2)+(X1/0.75), (width/2)+100, (height/2)+(-Y1*2)-(X1/0.75));

  strokeWeight(1); 
  fill(255, 255, 0);
  stroke(255, 255, 0);
  line((width/2)-50, (height/2)+(-Y1*2.8)+(X1/1.5), (width/2)+50, (height/2)+(-Y1*2.8)-(X1/1.5));

  strokeWeight(1); 
  noStroke();
  fill(109, 76, 99);
  rect(width/4, height-height+45, width/2, 20);

  fill(0, 63, 155);
  rect(width/2, height-height+45, -Z1*1.5, 20);
  fill(0, 0, 0);
  textSize(18);
  if ( Z1 == 0) {
    text(" ", width/2+(-Z1*1.7), height-height+60);
  }
  if (Z1 < 0) {
    text(">>", width/2-7+(-Z1*1.7), height-height+60);
  }
  if (Z1 > 0) {
    text("<<", width/2-5+(-Z1*1.7), height-height+60);
  }
  textSize(18);
  textAlign(CENTER, CENTER);
  noStroke();
  fill(128, 180, 250);
  if (Z1 < 0 ) 
  { 
    text(nf(Z1, 0, 1), width/2-5, height-height+53);
  } 
  if (Z1 > 9 ) 
  { 
    text(nf(Z1, 0, 1), width/2-5, height-height+53);
  } else {
    text(nf(-Z1, 0, 1), width/2-1, height-height+53);
  }

  stroke(255, 255, 50);
  strokeWeight(5 ); 
  line(width/2+250, height/4, width/2+500, height/4);   //F
  line(width/2+250, height/2, width/2+500, height/2);   //R
  
  stroke(255, 50, 0);
  strokeWeight(5 ); 
  line(width/2+300+10, height/4+    (((fPP1-o)-450)/3), width/2+300+70+10, height/4+    ((fEE1-o)-450)/3);   //F
  line(width/2+300+10, height/4+200+(((rPP1-o)-450)/3), width/2+300+70+10, height/4+200+((rEE1-o)-450)/3);   //R
  line(width/2+300+70+10, height/4+    (((fEE1-o)-450)/3), width/2+300+140+10, height/4+    ((fAA1-o)-450)/3);  //F
  line(width/2+300+70+10, height/4+200+(((rEE1-o)-450)/3), width/2+300+140+10, height/4+200+((rAA1-o)-450)/3);  //R
  line(width/2+300+10, height/4+    (((fPP1-o)-450)/3), width/2+300+140+10, height/4+    ((fAA1-o)-450)/3);  //F
  line(width/2+300+10, height/4+200+(((rPP1-o)-450)/3), width/2+300+140+10, height/4+200+((rAA1-o)-450)/3);  //R
  strokeWeight(10 ); 
  stroke(11, 146, 255);
  rect(width/2+300, height/4, 10, ((fPP1-o)-450)/3, 48, 48, 0, 0);
  rect(width/2+300, height/4+200, 10, ((rPP1-o)-450)/3, 48, 48, 0, 0);
  stroke(63, 169, 34);
  rect(width/2+370, height/4, 10, ((fEE1-o)-450)/3, 48, 48, 0, 0);
  rect(width/2+370, height/4+200, 10, ((rEE1-o)-450)/3, 48, 48, 0, 0);
  stroke(255, 15, 112);
  rect(width/2+440, height/4, 10, ((fAA1-o)-450)/3, 48, 48, 0, 0);
  rect(width/2+440, height/4+200, 10, ((rAA1-o)-450)/3, 48, 48, 0, 0);
  
  strokeWeight(1 ); 
  stroke(255, 33, 60);
  textSize(20);
  text("Front Ser Pos", width/2+520, height/4-15);
  text("Rear  Ser Pos", width/2+520, height/2-15); 
  
  noStroke();
  fill(50, 50, 50);
  rect(width-width+50, height/2+5, 150, 250);
  fill(0, 0, 0);
  textSize(15);
  textAlign(LEFT, CENTER);
  text("ss0   = "+nf(ss0, 0, 1), width-width+55, height/2+10);
  text("ss1   = "+nf(ss1, 0, 1), width-width+55, height/2+25);
  text("ss2   = "+nf(ss2, 0, 1), width-width+55, height/2+40);
  text("ss3   = "+nf(ss3, 0, 1), width-width+55, height/2+55);
  text("ss4   = "+nf(ss4, 0, 1), width-width+55, height/2+70);
  text("ss5   = "+nf(ss5, 0, 1), width-width+55, height/2+85);
  text("ss6   = "+nf(ss6, 0, 1), width-width+55, height/2+100);
  text("ss7   = "+nf(ss7, 0, 1), width-width+55, height/2+115);
  text("ss8   = "+nf(ss8, 0, 1), width-width+55, height/2+130);
  text("ss9   = "+nf(ss9, 0, 1), width-width+55, height/2+145);
  text("ss10 = "+nf(ss10, 0, 1), width-width+55, height/2+160);
  text("Video= "+nf(Vi, 0, 0), width-width+55, height/2+175);
}

//________________________________________________________________________________________________________

void buttons() {
}
