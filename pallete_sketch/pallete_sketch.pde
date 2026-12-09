// colour pallete

Table table;
ArrayList<Door> doors;

ArrayList<String> paletteNames;
ArrayList<Integer> paletteCounts;
ArrayList<Integer> paletteColours;

int cols = 20;          
float cellW = 52;       
float cellH = 80;      
float marginX = 40;     
float gridTop = 108;    

void setup() {
  size(1120, 655);

  table = loadTable("doors.csv", "header");
  doors = new ArrayList<Door>();

  // creates one door object for every row in the CSV
  for (TableRow row : table.rows()) {
    String colour = row.getString("colour");
    if (colour == null || colour.trim().length() == 0) {
      continue; 
    }
    Door d = new Door(
      row.getInt("door_id"),
      row.getString("date"),
      row.getString("time"),
      row.getString("weather"),
      colour,
      row.getInt("kerb_appeal")
    );
    doors.add(d);
  }

  buildPalette();
  arrange();

  for (Door d : doors) {
    d.x = d.tx;
    d.y = height + 120;
  }
}

void draw() {
  background(28, 32, 40);

  Door hovered = null;
  for (Door d : doors) {
    d.update();
    if (d.contains(mouseX, mouseY)) {
      hovered = d;
    }
  }

  for (Door d : doors) {
    d.display(d == hovered);
  }

  drawHeader();
  drawPalette();
  drawFooter(hovered);
}


void arrange() {
  for (int i = 0; i < doors.size(); i++) {
    float tx = marginX + (i % cols) * cellW + cellW / 2;
    float ty = gridTop + (i / cols) * cellH + 60;
    doors.get(i).setTarget(tx, ty);
  }
}

void buildPalette() {
  paletteNames = new ArrayList<String>();
  paletteCounts = new ArrayList<Integer>();
  paletteColours = new ArrayList<Integer>();

  for (Door d : doors) {
    String name = d.colourName.trim().toLowerCase();
    int index = paletteNames.indexOf(name);
    if (index == -1) {
      paletteNames.add(name);
      paletteCounts.add(1);
      paletteColours.add(d.fillColour);
    } else {
      paletteCounts.set(index, paletteCounts.get(index) + 1);
    }
  }

  for (int i = 1; i < paletteNames.size(); i++) {
    String n = paletteNames.get(i);
    int c = paletteCounts.get(i);
    int col = paletteColours.get(i);
    int j = i - 1;
    while (j >= 0 && paletteCounts.get(j) < c) {
      paletteNames.set(j + 1, paletteNames.get(j));
      paletteCounts.set(j + 1, paletteCounts.get(j));
      paletteColours.set(j + 1, paletteColours.get(j));
      j--;
    }
    paletteNames.set(j + 1, n);
    paletteCounts.set(j + 1, c);
    paletteColours.set(j + 1, col);
  }
}

void drawHeader() {
  textAlign(LEFT);
  fill(255);
  textSize(28);
  text("Front Door Colours", marginX, 45);

  fill(180);
  textSize(14);
}


void drawPalette() {
  float barX = marginX;
  float barY = 540;
  float barW = width - 2 * marginX;
  float barH = 32;

  fill(180);
  textAlign(LEFT);
  textSize(12);
  text("Colour palette", barX, barY - 8);

  float x = barX;
  for (int i = 0; i < paletteNames.size(); i++) {
    float segW = barW * paletteCounts.get(i) / doors.size();
    int c = paletteColours.get(i);

    noStroke();
    fill(c);
    rect(x, barY, segW, barH);

    if (segW > 50) {
      if (brightness(c) > 140) fill(30); else fill(240);
      textAlign(CENTER);
      textSize(11);
      text(paletteNames.get(i) + " " + paletteCounts.get(i), x + segW / 2, barY + barH / 2 + 4);
    }
    x += segW;
  }
  textAlign(LEFT);
}

void drawFooter(Door hovered) {
  fill(150);
  textSize(12);
  textAlign(LEFT);

  fill(255);
  textSize(14);
  if (hovered != null) {
    text(hovered.describe(), marginX, 630);
  } else {
    text("Hover over a door for details", marginX, 630);
  }
}

class Door {
  int id;
  String date, time, weather, colourName;
  int kerbAppeal;
  color fillColour;

  float x, y;      
  float tx, ty;   

  Door(int id, String date, String time, String weather, String colourName, int kerbAppeal) {
    this.id = id;
    this.date = date;
    this.time = time;
    this.weather = weather;
    this.colourName = colourName;
    this.kerbAppeal = kerbAppeal;
    this.fillColour = colourFromName(colourName);
  }

  // returns a width based on kerb appeal (1 to 3)
  float doorWidth() {
    return 18 + kerbAppeal * 6;
  }

  color colourFromName(String name) {
    String n = name.trim().toLowerCase();
    if (n.equals("red"))        return color(180, 30, 40);
    if (n.equals("blue"))       return color(40, 90, 170);
    if (n.equals("light blue")) return color(130, 170, 210);
    if (n.equals("navy"))       return color(25, 45, 95);
    if (n.equals("green"))      return color(50, 130, 70);
    if (n.equals("light green")) return color(150, 200, 140);
    if (n.equals("gold"))       return color(205, 165, 50);
    if (n.equals("dark green")) return color(30, 80, 50);
    if (n.equals("black"))      return color(20, 20, 20);
    if (n.equals("white"))      return color(250, 250, 245);
    if (n.equals("cream"))      return color(240, 228, 195);
    if (n.equals("grey"))       return color(120, 120, 125);
    if (n.equals("yellow"))     return color(230, 190, 40);
    if (n.equals("orange"))     return color(220, 120, 50);
    if (n.equals("pink"))       return color(225, 150, 170);
    if (n.equals("purple"))     return color(110, 60, 130);
    if (n.equals("brown"))      return color(105, 65, 40);
    if (n.equals("teal"))       return color(40, 130, 130);
    return color(180);  
  }

  void setTarget(float newX, float newY) {
    tx = newX;
    ty = newY;
  }

  void update() {
    x = lerp(x, tx, 0.12);
    y = lerp(y, ty, 0.12);
  }

  boolean contains(float mx, float my) {
    float w = doorWidth();
    float h = w * 1.6;
    return mx > x - w / 2 && mx < x + w / 2 && my > y - h && my < y;
  }

  // Draws the door
  void display(boolean hovered) {
    float w = doorWidth();
    float h = w * 1.6;

    if (hovered) {
      stroke(255);
      strokeWeight(2);
    } else {
      stroke(0, 90);
      strokeWeight(1);
    }
    fill(fillColour);
    rect(x - w / 2, y - h, w, h, w / 2, w / 2, 0, 0);

    strokeWeight(1);
    if (brightness(fillColour) < 80) stroke(255, 60); else stroke(0, 60);
    noFill();
    rect(x - w / 2 + 6, y - h + 10, w - 12, h * 0.3);
    rect(x - w / 2 + 6, y - h + h * 0.5, w - 12, h * 0.35);
    noStroke();
    fill(210, 175, 60);
    ellipse(x + w / 2 - 6, y - h * 0.4, 4, 4);

    drawWeather(x, y + 14);
  }

  void drawWeather(float px, float py) {
    String w = weather.trim().toLowerCase();
    noStroke();
    if (w.equals("sunny")) {
      fill(250, 190, 50);
      ellipse(px, py, 11, 11);
    } else if (w.equals("clear")) {
      noFill();
      stroke(150, 200, 255);
      strokeWeight(1.5);
      ellipse(px, py, 10, 10);
      strokeWeight(1);
    } else if (w.equals("cloudy")) {
      fill(170);
      ellipse(px - 3, py, 10, 8);
      ellipse(px + 3, py - 1, 10, 9);
    } else if (w.equals("rain")) {
      fill(130);
      ellipse(px, py - 2, 13, 7);
      stroke(80, 160, 255);
      strokeWeight(1.5);
      line(px - 3, py + 2, px - 4, py + 7);
      line(px + 2, py + 2, px + 1, py + 7);
      strokeWeight(1);
    }
  }

  String describe() {
    return "Door " + id + ": " + colourName + " | " + weather
      + " | kerb appeal " + kerbAppeal + " | " + date + " " + time;
  }
}
