#include <Servo.h>

Servo myServo;

void setup() {

  Serial.begin(9600);

  myServo.attach(A3);
}

void loop() {

  if (Serial.available()) {

    String incoming =
      Serial.readStringUntil('\n');

    int angle = incoming.toInt();

    angle = constrain(angle, 0, 180);

    myServo.write(angle);

    Serial.println(angle);
  }
}