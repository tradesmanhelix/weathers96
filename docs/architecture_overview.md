# Weathers96 Architecture Overview

## Overview
When a user requests the weather for a valid US zip code, the application uses the repository design pattern to fetch the zip code.

The repository checks if it has a cached entry for the given zip code and if so it returns the cached entry; otherwise, it reaches out to its weather API and fetches a WeatherForecast for the provided zip code.

## In Action: Requesting Weather for a Zip
Tracing a request for a zip code's weather is a great way to get an overview of/feel for the way the app is designed.
```
browser -> localhost:3000
user -> enters a valid US zip code and clicks "Get Weather"
form -> POSTs to /weather_forecasts/find_by_zip
/weather_forecasts/find_by_zip -> routes to WeatherForecastsController#find_by_zip

WeatherForecastsController#find_by_zip
-> Repository::WeatherForecastRepository#forecast_for_zip_code
--> WorldWeatherOnlineApi::WeatherByZipCodeClient#get_forecast_for_zip_code
---> WorldWeatherOnlineApi::HttpClient#do_api_request
----> Faraday.get -> http://api.worldweatheronline.com/premium/v1/weather.ashx
                  <--- Faraday::Response
               <--- WorldWeatherOnlineApi::WeatherByZipCodeClient#parse_api_response_to_weather_forecast
            <--- WeatherForecast (object)
         <--- Repository::WeatherForecastRepository (caches WeatherForecast)
      <--- WeatherForecastsController#find_by_zip (generates Turbo response)
   <--- HTTP response
<---- Browser
User
```

## Object Composition
```
WeatherForecastsController -> weather_forecast_repository
                              <- Repository::WeatherForecastRepository

Repository::WeatherForecastRepository -> weather_api_client
                                         <- WorldWeatherOnlineApi::WeatherByZipCodeClient

WorldWeatherOnlineApi::WeatherByZipCodeClient -> http_client
                                                 <- WorldWeatherOnlineApi::HttpClient
                                              -> api_response_normalizer
                                                 <- ExternalApiUtils::ApiResponseNormalizer
                                                 
WorldWeatherOnlineApi::HttpClient -> api_connection
                                     <- Faraday
```

## Design Patterns
### Repository Pattern
Provides an abstraction layer between data storage and the logic for acquiring and storing that data, allowing the application to access data while allowing the repository to handle details like caching, knowing which APIs to pull from, etc.

Classes that implement this pattern:
```
app/services/repository/weather_forecast_repository.rb
```

## Scalability Notes
- The current implementation utilizes SQLite3 as the application's database.
    + SQLite3 is scalable for read-heavy applications, so it is an ideal starting technology for an application like this.
    + For a production application, the product roadmap should be consulted to determine if planned features will require read-intensive operations and if so a database like Postgres could be used instead.
- SQLite3 also powers caching, jobs, and websocket updates via the Solid trifecta: Solid Cache, Solid Queue, and Solid Cable.
    + These are designed to be cost-effective solutions that have performance parity with technologies like Redis when run on NVMe storage due to the lower cost of NVMe storage when compared with RAM.
    * Applications like Basecamp use the Solid trifect in production to serve millions of users, so it is a battle-tested technology that will also be less expensive to scale over the long run.
    
## Notes
1. `WorldWeatherOnlineApi::WeatherByZipCodeClient#get_forecast_for_zip_code` uses `**kwargs` as its argument from which the zip_code param is fetched.
    1. Over time, I've found this pattern useful since it allows the `get_forecast_for_zip_code` method to serve as an implementation-agnostic interface.
    2. For example, let's say for robustness our app actually supports two weather APIs that we can switch between using a feature toggle or some such mechanism.
    3. For each API, we implement a client with a `get_forecast_for_zip_code` method.
    4. One API only needs a zip code sent as a param; however, the other API also requires that we send additional params perhaps like preferred temperature unit or granularity.
    5. By using `**kwargs`, the `Repository::WeatherForecastRepository` can simply call `get_forecast_for_zip_code` on whatever its `weather_api_client` method returns with all possible needed arguments and the returned client can choose which ones it wants to use while disregarding any unneeded params.
    6. This approach provides flexibility, allowing the client returned by `Repository::WeatherForecastRepository.weather_api_client` to vary or change without the class it is composed with having to care.
