
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: WeatherScreen(),
    );
  }
}

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  double temperature = 0;
  double feelsLike = 0;
  double windSpeed = 0;
  int humidity = 0;

  String description = 'Loading...';
  String city = 'Busan';
  bool isLoading = true;
  String? errorMessage;

  Future<void> getWeather() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    final url = Uri.parse(
      'https://api.openweathermap.org/data/2.5/weather?q=Busan,KR&appid=c6c83288c90865c6b8d94034e08be6bb&units=metric',
    );

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (!mounted) return;

        setState(() {
          temperature =
              (data['main']['temp'] as num).toDouble();

          feelsLike =
              (data['main']['feels_like'] as num).toDouble();

          humidity = data['main']['humidity'];

          windSpeed =
              (data['wind']['speed'] as num).toDouble() * 3.6;

          description =
              data['weather'][0]['description'].toString();

          city = data['name'];
          isLoading = false;
          errorMessage = null;
        });
      } else {
        throw Exception(
          'Weather API error: ${response.statusCode}',
        );
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage =
            'Could not load weather. Check your API key and internet.';
      });

      debugPrint('Weather error: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    getWeather();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF1565C0),
              Color(0xFF102A43),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Text(
                  'WEATHER FORECAST',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 30),

                Text(
                  '$city, South Korea',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                  ),
                ),

                const SizedBox(height: 25),

                const Icon(
                  Icons.wb_sunny,
                  color: Colors.orange,
                  size: 110,
                ),

                const SizedBox(height: 15),

                if (isLoading)
                  const CircularProgressIndicator(
                    color: Colors.white,
                  )
                else if (errorMessage != null)
                  Text(
                    errorMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                    ),
                  )
                else
                  Text(
                    '${temperature.toStringAsFixed(1)}°C',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 75,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                const SizedBox(height: 8),

                Text(
                  description.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 24,
                  ),
                ),

                const SizedBox(height: 35),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    weatherDetail(
                      Icons.water_drop,
                      'Humidity',
                      '$humidity%',
                    ),

                    weatherDetail(
                      Icons.air,
                      'Wind',
                      '${windSpeed.toStringAsFixed(1)} km/h',
                    ),

                    weatherDetail(
                      Icons.thermostat,
                      'Feels Like',
                      '${feelsLike.toStringAsFixed(1)}°C',
                    ),
                  ],
                ),

                const SizedBox(height: 35),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: isLoading ? null : getWeather,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Refresh Weather'),
                  ),
                ),

                const SizedBox(height: 40),

                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '5-Day Forecast',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                forecastCard('Monday', '☀️', '20°C'),
                forecastCard('Tuesday', '☁️', '17°C'),
                forecastCard('Wednesday', '🌧️', '15°C'),
                forecastCard('Thursday', '⛅', '19°C'),
                forecastCard('Friday', '☀️', '22°C'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget weatherDetail(
    IconData icon,
    String title,
    String value,
  ) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 30),
        const SizedBox(height: 8),
        Text(
          title,
          style: const TextStyle(
            color: Colors.white70,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget forecastCard(
    String day,
    String icon,
    String temperature,
  ) {
    return Card(
      color: Colors.white12,
      child: ListTile(
        title: Text(
          day,
          style: const TextStyle(
            color: Colors.white,
          ),
        ),
        leading: Text(
          icon,
          style: const TextStyle(fontSize: 25),
        ),
        trailing: Text(
          temperature,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
