import processing.serial.*;

// myPort var
Serial myPort;

// global vars for calculations

// Apple
float currentPrice;
float eps;
float fairValue;

// Allstate
float currentPriceAllstate;
float epsAllstate;
float fairValueAllstate;

// Chevron
float currentPriceChevron;
float epsChevron;
float fairValueChevron;

// Pfizer
float currentPricePfizer;
float epsPfizer;
float fairValuePfizer;

// button vars
Button but1;
Button but2;
Button but3;
Button but4;

void setup() {
  size(500, 500);
  myPort = new Serial(this, "COM3", 9600);


  // buton vars
  int buttonSize = 150;
  color buttonC = color (200, 10, 100);
  color buttonC2 = color (100, 10, 200);
  color buttonC3 = color (200, 10, 200);
  color buttonC4 = color (30, 200, 50);
  int textSize = buttonSize - 85;

  but1 = new Button(width/4, height/4, buttonSize, buttonC, "APPL", textSize);
  but2 = new Button(3 * width/4, height/4, buttonSize, buttonC2, "ALL", textSize);
  but3 = new Button(width/4, 3 * height/4, buttonSize, buttonC3, "CVX", textSize);
  but4 = new Button(3 * width/4, 3 * height/4, buttonSize, buttonC4, "PFE", textSize);
}

void draw() {
  drawButtons();
}

// handles the button interactivity
void mousePressed() {
  handleButtonPresses();
}

// draws the buttons
void drawButtons() {
  background(42);
  but1.render();
  but2.render();
  but3.render();
  but4.render();
}

// sends info to arduino
void handleButtonPresses() {
  if (but1.isPressed()) {
    currentPrice = getCurrentPrice("AAPL"); // current price calculation
    eps = getCurrentEPS("NASDAQ", "AAPL"); // current EPS calculation
    fairValue = calculatefairValue(eps, 0.08, 30, 0.10); // current fair value calculation
    checkStock(currentPrice, fairValue); // Apple
  }
  if (but2.isPressed()) {
    currentPriceAllstate = getCurrentPrice("ALL");
    epsAllstate = getCurrentEPS("NYSE", "ALL");
    fairValueAllstate = calculatefairValue(epsAllstate, 0.08, 10, 0.08);
    checkStock(currentPriceAllstate, fairValueAllstate); // Allstate
  }
  if (but3.isPressed()) {
    currentPriceChevron = getCurrentPrice("CVX");
    epsChevron = getCurrentEPS("NYSE", "CVX");
    fairValueChevron = calculatefairValue(epsChevron, 0.04, 10, 0.10);
    checkStock(currentPriceChevron, fairValueChevron); // Chevron
  }
  if (but4.isPressed()) {
    currentPricePfizer = getCurrentPrice("PFE");
    epsPfizer = getCurrentEPS("NYSE", "PFE");
    fairValuePfizer = calculatefairValue(epsPfizer, 0.08, 30, 0.10);
    checkStock(currentPricePfizer, fairValuePfizer); // Pfizer
  }
}

// calculates the current price of a stock from the finhub API
float getCurrentPrice(String ticker) {

  // JASON Setup
  String url =
    "https://finnhub.io/api/v1/quote?symbol=" +
    ticker +
    "&token=dbqgtc9r01qn88efms30dbqgtc9r01qn88efms3g";
  JSONObject stockData =
    loadJSONObject(url);

  // get current price
  float currentPrice =
    stockData.getFloat("c");
  println("Current Price: " + currentPrice);

  // return statement
  return currentPrice;
}

// calculates the current earnings per share of a stock from the Roic AI API
float getCurrentEPS(String market, String ticker) {

  // JASON Setup
  String epsURL =
    "https://api.roic.ai/v3.0.0/fundamental/per-share/" +
    market +
    ":" +
    ticker +
    "?apikey=D9rGfGz7LIWHnvzsjT9qU3cHocf4FOEO&period_type=annual";
  JSONObject epsData =
    loadJSONObject(epsURL);

  // get current EPS
  JSONArray data =
    epsData.getJSONArray("data");
  JSONObject latestYear =
    data.getJSONObject(0);
  float eps =
    latestYear.getFloat("eps");
  println("Current EPS: " + eps);

  // return statement
  return eps;
}

// calculates the fair value of a stock using the current EPS
float calculatefairValue(float currEPS, float growthRate, float exitPE, float discountRate) {

  //Future EPS = Current EPS×(1+g)^years
  int years = 1;
  float futureEPS = currEPS * pow(1 + growthRate, years);
  println("Future EPS: " + futureEPS);

  // calculate fairValue
  float fairValue =
    (futureEPS * exitPE) / pow(1 + discountRate, years);
  println("Fair value: " + fairValue);

  // return statement
  return fairValue;
}


// calculate the difference between fairValue and currentPrice and map it to the servo motor
void checkStock(float currentPrice, float fairValue) {

  // calculate percentage difference
  float difference =
    (currentPrice - fairValue)
    / fairValue;

  println("Difference: " + difference);

  // map to servo position
  float servoPos =
    map(difference,
    -0.30, // 30% sensitivity
    0.30,
    30, // range from 30-150 degrees
    150);

  // keep within servo limits
  servoPos =
    constrain(servoPos, 0, 180);
  println("Servo Position: " + servoPos);

  // send servo value to Arduino
  println("Sending: " + int(servoPos));
  myPort.write(str(int(servoPos)) + "\n");
  println("=========================");
}
