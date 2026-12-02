class Button {
  //////// variables
  int x;
  int y;
  int size;
  int aColor;
  
  String text;
  int textSize;

  //////// constructors
  Button(int startingX, int startingY, int startingSize, 
         int startingColor, String startingText, int startingTextSize) {
    x = startingX;
    y = startingY;
    size = startingSize;
    aColor = startingColor;
    
    text = startingText;
    textSize = startingTextSize;
  }

  //////// functions
  
  /*
  Draws the button
  */
  void render() {
    rectMode(CENTER);
    textAlign(CENTER);
    strokeWeight(3);
    stroke(255);
    
    fill(aColor);
    rect(x, y, size, size, 10);
    
    fill(255);
    textSize(textSize);
    text(text, x, y+size/4-10);
  }

  /*
  Outputs true if the button is pressed.
  Otherwise, it outputs false.
  
  Notes: assumes rectMode(CENTER)
  */
  boolean isPressed() {
    if (mousePressed) {
      rectMode(CENTER);
      
      if (isBetween(mouseX, x-size/2, x+size/2) && isBetween(mouseY, y-size/2, y+size/2)) {
        return true;
      } else {
        return false;
      }
    } else {
      return false;
    }
  }

  /*
  Helper function that outputs true if the 1st param
  is between the 2nd and 3rd param
  */
  boolean isBetween(int val, int lower, int upper) {
    if (val >= lower && val <= upper) {
      return true;
    } else {
      return false;
    }
  }
}
