<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Weather Report</title>

<style>

/* Body background */
body {
    margin: 0;
    height: 100vh;
    display: flex;
    justify-content: center;
    align-items: center;
    font-family: 'Arial', sans-serif;
    background: linear-gradient(135deg, #2c2c2c, #1a1a1a);
    overflow: hidden;
}

/* Card container */
.card {
    background: #1c1c1c;
    border: 4px solid #292c30;
    padding: 40px;
    border-radius: 20px;
    box-shadow: 0 15px 30px rgba(0,0,0,0.5);
    text-align: center;
    width: 400px;
    color: white;
    transition: transform 0.5s ease, box-shadow 0.5s ease;
    animation: fadeIn 1s ease;
}
.card:hover {
    transform: translateY(-5px);
    box-shadow: 0 25px 40px rgba(0,0,0,0.6);
}

h2 {
    margin-bottom: 25px;
    font-size: 28px;
    letter-spacing: 1px;
}

.weather-detail {
    margin: 15px 0;
    padding: 12px;
    background: #292c30;
    border-radius: 10px;
    transition: transform 0.3s ease, background 0.3s ease;
    animation: slideUp 0.5s ease forwards;
}
.weather-detail:hover {
    transform: translateX(5px);
    background: #3a3a3a;
}

.error {
    color: #ff4d4d;
    background: #3a1a1a;
    padding: 10px;
    border-radius: 10px;
    margin-bottom: 20px;
}

/* Flipper Date */
.flipper {
    display: inline-block;
    background: #444;
    color: #0f0;
    font-family: 'Courier New', monospace;
    font-size: 22px;
    font-weight: bold;
    padding: 10px 15px;
    border-radius: 6px;
    margin-bottom: 10px;
    perspective: 600px;
}

.flip {
    display: inline-block;
    transform-origin: top;
    animation: flip 0.6s linear forwards;
}

@keyframes flip {
    0% { transform: rotateX(0deg); }
    50% { transform: rotateX(-90deg); }
    100% { transform: rotateX(0deg); }
}

/* Animations */
@keyframes fadeIn { 0% { opacity: 0; transform: scale(0.95); } 100% { opacity: 1; transform: scale(1); } }
@keyframes slideUp { 0% { opacity: 0; transform: translateY(20px); } 100% { opacity: 1; transform: translateY(0); } }

/* ---------------------------------------
        IMPROVED WEATHER ANIMATIONS
----------------------------------------*/

.weather-animation {
    width: 130px;
    height: 130px;
    margin: auto;
    position: relative;
}

/* SUN */
.sun {
    width: 60px;
    height: 60px;
    background: #FFD93D;
    border-radius: 50%;
    position: absolute;
    top: 25px;
    left: 35px;
    box-shadow: 0 0 20px #FFEA7B;
    animation: spinSun 8s linear infinite;
}
@keyframes spinSun {
    from { transform: rotate(0deg); }
    to { transform: rotate(360deg); }
}

/* Rays */
.rays {
    position: absolute;
    width: 100%;
    height: 100%;
    background: conic-gradient(
        rgba(255,217,60,0.7) 0deg,
        rgba(255,217,60,0) 30deg
    );
    border-radius: 50%;
    animation: rayPulse 2.5s ease-in-out infinite alternate;
}
@keyframes rayPulse {
    0%  { transform: scale(1); opacity: 0.6; }
    100%{ transform: scale(1.3); opacity: 1; }
}

/* CLOUD */
.cloud {
    width: 65px;
    height: 38px;
    background: #e0e0e0;
    border-radius: 50px;
    position: absolute;
    opacity: 0.9;
    animation: cloudFloat 5s ease-in-out infinite alternate;
    filter: drop-shadow(0 4px 4px rgba(0,0,0,0.3));
}
@keyframes cloudFloat {
    0% { transform: translateX(0px); }
    100% { transform: translateX(12px); }
}

/* RAIN */
.rain {
    width: 5px;
    height: 40px;
    position: absolute;
    left: 55px;
    top: 75px;
    background: repeating-linear-gradient(
        to bottom,
        #4fa3ff,
        #4fa3ff 6px,
        transparent 6px,
        transparent 12px
    );
    animation: rainFall 0.6s linear infinite;
}
@keyframes rainFall {
    0% { transform: translateY(0px); opacity: 1; }
    100% { transform: translateY(30px); opacity: 0; }
}

/* SNOW */
.snow {
    width: 8px;
    height: 40px;
    background: repeating-linear-gradient(
        to bottom,
        white,
        white 6px,
        transparent 6px,
        transparent 12px
    );
    position: absolute;
    left: 55px;
    top: 75px;
    animation: snowFall 1.4s ease-in-out infinite;
}
@keyframes snowFall {
    0% { transform: translateY(0) rotate(0deg); opacity: 1; }
    100% { transform: translateY(30px) rotate(30deg); opacity: 0.2; }
}

</style>
</head>

<body>

<div class="card">

<h2>Weather Details</h2>

<% if (request.getAttribute("error") != null) { %>

    <div class="error">${error}</div>

<% } else { %>

    <!-- WEATHER ANIMATION -->
    <div class="weather-animation" id="weatherAnimation"></div>

    <!-- DATE -->
    <div class="weather-detail">
        <strong>Date:</strong>
        <span class="flipper" id="dateFlipper">${date}</span>
    </div>

    <!-- WEATHER DETAILS -->
    <div class="weather-detail"><strong>City:</strong> ${city}</div>
    <div class="weather-detail"><strong>Temperature:</strong> ${temperature} °C</div>
    <div class="weather-detail"><strong>Condition:</strong> ${condition}</div>
    <div class="weather-detail"><strong>Humidity:</strong> ${humidity} %</div>
    <div class="weather-detail"><strong>Wind Speed:</strong> ${wind} m/s</div>

<% } %>

</div>

<script>
// ========== DATE FLIPPER ==========
const dateFlipper = document.getElementById('dateFlipper');
let currentDate = dateFlipper.textContent;

function flipDate(newDate) {
    dateFlipper.textContent = '';
    const flipDiv = document.createElement('div');
    flipDiv.className = 'flip';
    flipDiv.textContent = newDate;
    dateFlipper.appendChild(flipDiv);
    setTimeout(() => { dateFlipper.textContent = newDate; }, 600);
}

setInterval(() => {
    const now = new Date();
    const formatted = now.toLocaleDateString() + ' ' + now.toLocaleTimeString();
    if (formatted !== currentDate) {
        currentDate = formatted;
        flipDate(formatted);
    }
}, 1000);


// ========== IMPROVED WEATHER ICON SYSTEM ==========
const animDiv = document.getElementById("weatherAnimation");

function createIcon(condition) {
    animDiv.innerHTML = "";
    const icon = document.createElement("div");
    condition = condition.toLowerCase();

    // SUN
    const sun = document.createElement("div");
    sun.className = "sun";
    const rays = document.createElement("div");
    rays.className = "rays";
    sun.appendChild(rays);

    function addCloud(x, y, scale=1){
        const c = document.createElement("div");
        c.className = "cloud";
        c.style.left = x;
        c.style.top = y;
        c.style.transform = "scale(" + scale + ")";
        icon.appendChild(c);
    }

    function addRain(){
        const rain = document.createElement("div");
        rain.className = "rain";
        icon.appendChild(rain);
    }

    function addSnow(){
        const snow = document.createElement("div");
        snow.className = "snow";
        icon.appendChild(snow);
    }

    if (condition.includes("clear")) {
        icon.appendChild(sun);
    }
    else if (condition.includes("cloud")) {
        icon.appendChild(sun);
        addCloud("10px", "45px");
        addCloud("60px", "55px", 0.9);
    }
    else if (condition.includes("rain")) {
        addCloud("30px", "40px");
        addCloud("70px", "55px", 0.9);
        addRain();
    }
    else if (condition.includes("snow")) {
        addCloud("30px", "40px");
        addSnow();
    }
    else {
        addCloud("20px", "40px");
    }

    animDiv.appendChild(icon);
}

// Call animation on load
createIcon("${condition}");

</script>

</body>
</html>
