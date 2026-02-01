/*   32ccGas engine Tandem Rc heli software
  ----------------------------------------------------------

             Ch-47 tandem Rc heli Cortex
               since October-14-2016
           Written By  GeneralMemory (OZGUR)
           File name CH47_Cortex r300 PDE/INO
                   r300 25-09-2023

                Mega Wiring Map
  ----------------------------------------------------------
  arduino Mega pin RX3  from Receiver Sbus
  arduino Mega pin A0   from ACLX335 roll (X)
  arduino Mega pin A1   from ACLX335 pitch(Y)
  arduino Mega pin D3   from GY701 ruder out for yaw (Z)
  arduino Mega pin D2   from Hall sensor
  arduino Mega pin D5   to Front aileron   servo
  arduino Mega pin D6   to Front elevator  servo
  arduino Mega pin D7   to Front pitch     servo
  arduino Mega pin D8   to Rear  aileron   servo
  arduino Mega pin D9   to Rear  elevator  servo
  arduino Mega pin D10  to Rear  pitch     servo
  arduino Mega pin D11  to Buzzer

                       XYZ
                       Axis
                      \ | /
                        |
                        Y
                        | Yaw
                 X-----(Z)-----X  Roll
                        |
                        Y Pitch
                        |
                       \|/
                        |
SARI                        SİYAH
o---< video in              o---< hall sensor          MEGA tx o--o tx OSD
o---+ 12volt                o---+ 5volt                MEGA rx o--o rx OSD 
o---- ground                o---- ground 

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
  ------------------LIBRARYs-------------------------------*/

#include <ResponsiveAnalogRead.h>
#include <RunningMedian.h>
#include <ServoInput.h>          //Mega2560: 2, 3, 18, 19, 20, 21
#include <Servo.h>
#include "sbus.h"
bfs::SbusRx sbus_rx(&Serial3);
bfs::SbusData data;
#define int1 (PINE & 0b00100000)// D3

//-------------------Adjustuble PARAMETERs-------------------/

int    T1    = 1500 ; //microSecond-enable write to servos
int    Fst   = 1550 ; //Fail Safe position
int    SWmin = 900  ; //microSecond-minumum write for servos
int    SWmax = 2000 ; //microSecond-maximum write for servos
int    fAt   = 0    ; //microSecond-front A servo trim
int    fEt   = 0    ; //microSecond-front E servo trim
int    fPt   = 0    ; //microSecond-front P servo trim
int    rAt   = 0    ; //microSecond-rear  A servo trim
int    rEt   = 0    ; //microSecond-rear  E servo trim
int    rPt   = 0    ; //microSecond-rear  P servo trim
int    At    = 0    ; //board degree-A for zero point
int    Et    = 0    ; //board degree-E for zero point
int    Pt    = 0    ; //board degree-P for zero point
int    Xt    = 1025 ; //board degree-roll for zero point X
int    Yt    = 1014 ; //board degree-pitch for zero point Y
int    Zt    = 768  ; //board degree-yaw for zero point Z
int    xt    = 5    ; //X sensor vibration dumping
int    yt    = 5    ; //Y sensor vibration dumping
int    zt    = 5    ; //Z sensor vibration dumping
int    rms   = 200  ; //RuningMedian samples rate


//------------------VARIABLEs------------------------------------------------------



const byte PulsesPerRevolution = 2;
const unsigned long ZeroTimeout = 300000; // Hi rosulation=100000 Low=300000
const byte numReadings = 2;
volatile unsigned long LastTimeWeMeasured;
volatile unsigned long PeriodBetweenPulses = ZeroTimeout + 1000;
volatile unsigned long PeriodAverage = ZeroTimeout + 1000;
unsigned long FrequencyRaw;
unsigned long FrequencyReal;
unsigned long RPM, rpm;
unsigned int  PulseCounter = 1;
unsigned long PeriodSum;
unsigned long LastTimeCycleMeasure = LastTimeWeMeasured;
unsigned long CurrentMicros = micros();
unsigned int  AmountOfReadings = 1;
unsigned int  ZeroDebouncingExtra;
unsigned long readings[numReadings];
unsigned long readIndex;
unsigned long total;
unsigned long average;

volatile int Ain1, Ein1, Pin1, Xin1,  Yin1,  Zin1 ;
volatile int Ai1, Ei1, Pi1,  Ao1, Eo1, Po1, Ao2, Eo2, Po2;
volatile int XX1, Xi1, Xo1, X1, YY1, Yi1, Yo1, Y1,  ZZ1, Zi1, Zo1, Z1,  T2,  Z3 ;
volatile int fA1, fE1, fP1, rA1, rE1, rP1, fAA1, fEE1, fPP1, rAA1, rEE1, rPP1 ;
volatile int  Xo2,Yo2,Zo2,X2,Y2,Z2; 

String TT ;

int A0in, A1in, A2in, A0out, A1out, A2out ;
int Sbus1, Sbus2,  Sbus3,  Sbus4,  Sbus5,  Sbus6,  Sbus7,  Sbus8;
int Sbus9, Sbus10, Sbus11, Sbus12, Sbus13, Sbus14, Sbus15, Sbus16;
int Ch1, Ch2,  Ch3,  Ch4,  Ch5,  Ch6,  Ch7,  Ch8,Ch44 ;
int Ch9, Ch10, Ch11, Ch12, Ch13, Ch14, Ch15, Ch16;
int Lf, Fs ;

volatile long D2in, D3in, D18in, D19in, D20in, D21in, count0, count1;
volatile long D2out, D3out, D18out, D19out, D20out, D21out;

float A3in,A3out,A4in,A4out;
float R1 = 47000.0;
float R2 = 33000.0;
float Vr1,Ar1;



const int A0IN_PIN = A0;
const int A1IN_PIN = A1;
const int A2IN_PIN = A2;
const int A3IN_PIN = A3;
const int A4IN_PIN = A4;


ResponsiveAnalogRead A0up(A0IN_PIN, true);
ResponsiveAnalogRead A1up(A1IN_PIN, true);
ResponsiveAnalogRead A2up(A2IN_PIN, true);
ResponsiveAnalogRead A3up(A3IN_PIN, true);
ResponsiveAnalogRead A4up(A4IN_PIN, true);

Servo servofA; Servo servofE; Servo servofP;
Servo servorA; Servo servorE; Servo servorP;

ServoInputPin<18> RC1;
ServoInputPin<19> RC2;
ServoInputPin<20> RC3;
ServoInputPin<21> RC4;

RunningMedian samples1  = RunningMedian(rms); RunningMedian samples2  = RunningMedian(rms);
RunningMedian samples3  = RunningMedian(rms); RunningMedian samples4  = RunningMedian(rms);
RunningMedian samples5  = RunningMedian(rms); RunningMedian samples6  = RunningMedian(rms);
RunningMedian samples7  = RunningMedian(rms); RunningMedian samples8  = RunningMedian(rms);
RunningMedian samples9  = RunningMedian(rms); RunningMedian samples10 = RunningMedian(rms);
RunningMedian samples11 = RunningMedian(rms); RunningMedian samples12 = RunningMedian(rms);
RunningMedian samples13 = RunningMedian(rms); RunningMedian samples14 = RunningMedian(rms);
RunningMedian samples15 = RunningMedian(rms); RunningMedian samples16 = RunningMedian(rms);
RunningMedian samples17 = RunningMedian(rms); RunningMedian samples18 = RunningMedian(rms);
RunningMedian samples19 = RunningMedian(rms); RunningMedian samples20 = RunningMedian(rms);
RunningMedian samples21 = RunningMedian(rms); RunningMedian samples22 = RunningMedian(rms);
RunningMedian samples23 = RunningMedian(rms); RunningMedian samples24 = RunningMedian(rms);
RunningMedian samples25 = RunningMedian(rms); RunningMedian samples26 = RunningMedian(rms);
RunningMedian samples27 = RunningMedian(rms);



//--------------------------------------SETUP-----------------------------------------------
void setup() {
 Serial.begin(115200);
 //Serial2.begin(57600);

  //while (!Serial3) {}
  sbus_rx.Begin();

  pinMode(5 , OUTPUT); servofA.attach(5) ;
  pinMode(6 , OUTPUT); servofE.attach(6) ;
  pinMode(7 , OUTPUT); servofP.attach(7) ;
  pinMode(8 , OUTPUT); servorA.attach(8) ;
  pinMode(9 , OUTPUT); servorE.attach(9) ;
  pinMode(10, OUTPUT); servorP.attach(10);
  pinMode(11, OUTPUT);
  
  attachInterrupt(digitalPinToInterrupt(2), Pulse_Event, RISING); // D2 (Tacho from hall sensor out)
  attachInterrupt(1, handleInterrupt1, CHANGE);                   // D3 (Z Yaw from gy701 ruder out)

  delay( 500); tone(11, 1600, 1200); delay( 500); tone(11, 2600, 800);

}

//-----------------------------------LOOP----------------------------------------------------

void loop() {
  if (sbus_rx.Read()) {      // from receiver SBUS
    data = sbus_rx.data();
    for (int8_t i = 0; i < data.NUM_CH; i++) {
      Sbus1  = data.ch[0];  Sbus2  = data.ch[1];  Sbus3  = data.ch[2];  Sbus4  = data.ch[3];
      Sbus5  = data.ch[4];  Sbus6  = data.ch[5];  Sbus7  = data.ch[6];  Sbus8  = data.ch[7];
      Sbus9  = data.ch[8];  Sbus10 = data.ch[9];  Sbus11 = data.ch[10]; Sbus12 = data.ch[11];
      Sbus13 = data.ch[12]; Sbus14 = data.ch[13]; Sbus15 = data.ch[14]; Sbus16 = data.ch[15];
    }
    Lf = (data.lost_frame);
    Fs = (data.failsafe);
  }

  A0up.update(); A0in = A0up.getValue(); // X  from ACLX 335
  A1up.update(); A1in = A1up.getValue(); // Y  from ACLX 335
  A2up.update(); A2in = A2up.getValue(); // Z  from ACLX 335
  A3up.update(); A3in = A3up.getValue();
  A4up.update(); A4in = A4up.getValue();
  
  //const uint16_t D3in  = (uint16_t) RC0.getPulseRaw();
  const uint16_t D18in = (uint16_t) RC1.getPulseRaw();
  const uint16_t D19in = (uint16_t) RC2.getPulseRaw();
  const uint16_t D20in = (uint16_t) RC3.getPulseRaw();
  const uint16_t D21in = (uint16_t) RC4.getPulseRaw();

  samples1.add(Sbus1);   Ch1  =  samples1.getMedian();
  samples2.add(Sbus2);   Ch2  =  samples2.getMedian();
  samples3.add(Sbus3);   Ch3  =  samples3.getMedian();
  samples4.add(Sbus4);   Ch4  =  samples4.getMedian();
  samples5.add(Sbus5);   Ch5  =  samples5.getMedian();
  samples6.add(Sbus6);   Ch6  =  samples6.getMedian();
  samples7.add(Sbus7);   Ch7  =  samples7.getMedian();
  samples8.add(Sbus8);   Ch8  =  samples8.getMedian();
  samples9.add(Sbus9);   Ch9  =  samples9.getMedian();
  samples10.add(Sbus10); Ch10 =  samples10.getMedian();
  samples11.add(Sbus11); Ch11 =  samples11.getMedian();
  samples12.add(Sbus12); Ch12 =  samples12.getMedian();
  samples13.add(Sbus13); Ch13 =  samples13.getMedian();
  samples14.add(Sbus14); Ch14 =  samples14.getMedian();
  samples15.add(Sbus15); Ch15 =  samples15.getMedian();
  samples16.add(Sbus16); Ch16 =  samples16.getMedian();
  samples17.add(A0in);   A0out = samples17.getAverage();
  samples18.add(A1in);   A1out = samples18.getAverage();
  samples19.add(A2in);   A2out = samples19.getAverage();
  samples20.add(D2in);   D2out = samples20.getAverage();
  samples21.add(D3in);   D3out = samples21.getAverage();
  samples22.add(D18in);  D18out = samples22.getMedian();
  samples23.add(D19in);  D19out = samples23.getMedian();
  samples24.add(D20in);  D20out = samples24.getMedian();
  samples25.add(D21in);  D21out = samples25.getMedian();
  samples26.add(A3in);   A3out  = samples26.getMedian();
  samples27.add(A4in);   A4out  = samples27.getMedian();
  tacho();
  
  Ao1 = map(Ch1, 588, 1466, 1100, 1900);
  Eo1 = map(Ch2, 588, 1466, 1100, 1900);
  Po1 = map(Ch6, 588, 1466, 1100, 1900);
  Xo1 = map(((A0out * 2) - Xt), -220, 220, -90, 90);
  Yo1 = map(((A1out * 2) - Yt), -220, 220, -90, 90);
  Zo1 = ((map(D3out,1096, 1936, -180, 180)/ 2)- 3);
   //Z2 = ((map(Ch44, 1096, 1936, -180, 180) / 2) - 2);


  Ao2 = D18out;//map(D18out, 900, 2200, 1100, 1900);
  Eo2 = D19out;//map(D19out, 900, 2200, 1100, 1900);
  Po2 = D20out;//map(D20out, 900, 2200, 1100, 1900);
  Xo2 = map(D19out, 900, 2200, -90, 90)+0;
  Yo2 = map(D20out, 900, 2200, -90, 90)+0;
  Zo2 = ((map(D21out,900, 2200, -180, 180)/ 2)+0);

  Vr1 = (A3out-90) * (5.0/1024)*((R1 + R2)/R2);
  Ar1 = (A4out -(512))*0.009765625;


/*
  
  
  Ch1 = map(Ch1, 588, 1466, 1100, 1900);
  Ch2 = map(Ch2, 588, 1466, 1100, 1900);
  Ch3 = map(Ch3, 368, 1680, 1100, 1900);
  Ch4 = map(Ch4, 368, 1680, 1100, 1900);
  Ch5 = map(Ch5, 864, 1504, 1100, 1900);
  Ch6 = map(Ch6, 1097, 1900, 1100, 1900);
  Ch7 = map(Ch7, 304, 1904, 1100, 1900);
  Ch8 = map(Ch8, 144, 1904, 1100, 1900);
  A0out = map(((A0out * 2) - Xt), -220, 220, -90, 90);
  A1out = map(((A1out * 2) - Yt), -220, 220, -90, 90);
  //A2out= map(((A2out * 2) - Yt), -220, 220, -90, 90);
  D2out = map(D2out, 0, 10000, 0, 1900);
  D3out = ((map(((D3out / 2) - Zt), -218, 202, -180, 180) / 2) - 3);
*/


  X1 = Xo1;
  Y1 = Yo1;
  Z1 = Zo1;
  X2 = Xo2;
  Y2 = Yo2;
  Z2 = Zo2;
  
    // X Y Z Sensors enable - disable
    if (Xo1 < -3|| Xo1 > 3 ) {
    X1 = Xo1;
    }
    else {
    X1 = 0;
    }

    if (Yo1 < -3 || Yo1 > 3 ) {
    Y1 = Yo1;
    }
    else {
    Y1 = 0;
    }

    if (Zo1 < -3 || Zo1 > 3 ) {
    Z1 = Zo1;
    }
    else {
    Z1  = 0;
    }
/*
    T2  = ( Ao1 + Eo1 + Po1) / 3;

    if (T2 < T1) {

    }
    else {
    X1  = 0;
    Y1  = 0;
    Z1  = 0;
    }

    if (Lf >= 1 || Fs >= 1 ) {
    Ao1 = Fst;
    Eo1 = Fst;
    Po1 = Fst;
    }
*/
 
  //for front swash
  fAA1 = (Ao1) +  (Z1) + ( X1) + ( Y1) + (fAt);
  fEE1 = (Eo1) + (- Y1) +                       (fEt);
  fPP1 = (Po1) +  (- Z1) + (- X1) + ( Y1) + (fPt);

  //for rear swash
  rAA1 = (Ao1) +  (-Z1) + ( X1) + (-Y1) + (rAt);
  rEE1 = (Eo1) + ( Y1) +                       (rEt);
  rPP1 = (Po1) +  (Z1) + (- X1) + (-Y1) + (rPt);
  
  // data writing to servos
  fAA1 = constrain(fAA1, SWmin, SWmax); servofA. writeMicroseconds(fAA1);
  fEE1 = constrain(fEE1, SWmin, SWmax); servofE. writeMicroseconds(fEE1);
  fPP1 = constrain(fPP1, SWmin, SWmax); servofP. writeMicroseconds(fPP1);
  rAA1 = constrain(rAA1, SWmin, SWmax); servorA. writeMicroseconds(rAA1);
  rEE1 = constrain(rEE1, SWmin, SWmax); servorE. writeMicroseconds(rEE1);
  rPP1 = constrain(rPP1, SWmin, SWmax); servorP. writeMicroseconds(rPP1);
  
  /*
  Serial.print(F("AllData1: "));
  Serial.print(Ch1);
  Serial.print(F(" "));
  Serial.print(Ch2);
  Serial.print(F(" "));
  Serial.print(Ch3);
  Serial.print(F(" "));
  Serial.print(Ch4);
  Serial.println(F(" "));
  
  Serial.print(F("AllData2: "));
  Serial.print(Ch5);
  Serial.print(F(" "));
  Serial.print(Ch6);
  Serial.print(F(" "));
  Serial.print(Ch7);
  Serial.print(F(" "));
  Serial.print(Ch8);
  Serial.println(F(" "));
  
 Serial.print(F("AllData3: "));
  Serial.print(A0out);
  Serial.print(F(" "));
  Serial.print(A1out);
  Serial.print(F(" "));
  Serial.print(D2out);
  Serial.print(F(" "));
  Serial.print(D3out);
  Serial.println(F(" "));
  
 Serial.print(F("AllData4: "));
  Serial.print(D18out);
  Serial.print(F(" "));
  Serial.print(D19out);
  Serial.print(F(" "));
  Serial.print(D20out);
  Serial.print(F(" "));
  Serial.print(D21out);
  Serial.println(F(" "));
*/
 
  Serial.print(F("AllData5: "));
  Serial.print(Ao1);
  Serial.print(F(" "));
  Serial.print(Eo1);
  Serial.print(F(" "));
  Serial.print(Po1);
  Serial.print(F(" "));
  Serial.print(X1);
  Serial.println(F(" "));

  Serial.print(F("AllData6: ")); 
  Serial.print(Y1);
  Serial.print(F(" "));
  Serial.print(Z1);
  Serial.print(F(" "));
  Serial.print(Vr1);
  Serial.print(F(" "));
  Serial.print(Ar1);
  Serial.println(F(" "));
  
  

  
  }

void tacho ()
{
  LastTimeCycleMeasure = LastTimeWeMeasured;
  CurrentMicros = micros();
  if (CurrentMicros < LastTimeCycleMeasure)
  {
    LastTimeCycleMeasure = CurrentMicros;
  }
  FrequencyRaw = 10000000000 / PeriodAverage;  // Calculate the frequency using the period between pulses.
  if (PeriodBetweenPulses > ZeroTimeout - ZeroDebouncingExtra || CurrentMicros - LastTimeCycleMeasure > ZeroTimeout - ZeroDebouncingExtra)
  {
    FrequencyRaw = 0;
    ZeroDebouncingExtra = 2000;
  }
  else
  {
    ZeroDebouncingExtra = 0;
  }
  FrequencyReal = FrequencyRaw / 10000;
  RPM = FrequencyRaw / PulsesPerRevolution * 60;
  RPM = RPM / 10000;
  D2in = RPM;
  total = total - readings[readIndex];
  readings[readIndex] = RPM;
  total = total + readings[readIndex];
  readIndex = readIndex + 1;
  if (readIndex >= numReadings)
  {
    readIndex = 0;
  }
  average = total / numReadings;
}

//-------------------Interrupts D3 read from gy701 ruder out-------------------------

void handleInterrupt1() {
  if (int1)
    count1 = micros(); // we got a positive edge
  else
    D3in = micros() - count1; // Negative edge: get pulsewidth
}

//-------------------Interrupts D2 read from hall sensor-----------------------------

void Pulse_Event()
{
  PeriodBetweenPulses = micros() - LastTimeWeMeasured;
  LastTimeWeMeasured = micros();
  if (PulseCounter >= AmountOfReadings)
  {
    PeriodAverage = PeriodSum / AmountOfReadings;
    PulseCounter = 1;
    PeriodSum = PeriodBetweenPulses;
    int RemapedAmountOfReadings = map(PeriodBetweenPulses, 40000, 5000, 1, 10);
    RemapedAmountOfReadings = constrain(RemapedAmountOfReadings, 1, 10);
    AmountOfReadings = RemapedAmountOfReadings;
  }
  else
  {
    PulseCounter++;
    PeriodSum = PeriodSum + PeriodBetweenPulses;
  }
}
