package controller;

import java.io.IOException;
import java.io.InputStreamReader;
import java.net.HttpURLConnection;
import java.net.URL;
import java.util.Date;
import java.util.Scanner;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.google.gson.Gson;
import com.google.gson.JsonObject;

@WebServlet("/WeatherServlet")
public class WeatherServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String apiKey = "8fe53a1b26b410c2ba96ab40719a16d1";
        String city = request.getParameter("city");

        String apiUrl = "https://api.openweathermap.org/data/2.5/weather?q="
                + city + "&units=metric&appid=" + apiKey;

        try {
            URL url = new URL(apiUrl);
            HttpURLConnection con = (HttpURLConnection) url.openConnection();
            con.setRequestMethod("GET");

            InputStreamReader reader = new InputStreamReader(con.getInputStream());
            Scanner sc = new Scanner(reader);

            StringBuilder json = new StringBuilder();
            while (sc.hasNext()) json.append(sc.nextLine());
            sc.close();

            Gson gson = new Gson();
            JsonObject obj = gson.fromJson(json.toString(), JsonObject.class);

            // Date
            long ts = obj.get("dt").getAsLong() * 1000;
            String date = new Date(ts).toString();

            // Temperature
            double temp = obj.getAsJsonObject("main").get("temp").getAsDouble();

            // Humidity
            int humidity = obj.getAsJsonObject("main").get("humidity").getAsInt();

            // Wind Speed
            double wind = obj.getAsJsonObject("wind").get("speed").getAsDouble();

            // Weather Condition
            String condition = obj.getAsJsonArray("weather")
                                  .get(0).getAsJsonObject()
                                  .get("main").getAsString();

            // Send values to JSP
            request.setAttribute("date", date);
            request.setAttribute("city", city);
            request.setAttribute("temperature", temp);
            request.setAttribute("humidity", humidity);
            request.setAttribute("wind", wind);
            request.setAttribute("condition", condition);


        } catch (Exception e) {
            request.setAttribute("error", "City not found or API error!");
        }

        request.getRequestDispatcher("result.jsp").forward(request, response);
    }
}
