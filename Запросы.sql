#Запрос 1

SELECT 
    Airline,
    MIN(ArrivalTime - DepartureTime) AS MinFlightDuration_hours
FROM 
    Flight
WHERE 
    DepartureAirport = 'Sydney'
    AND ArrivalAirport = 'Tokyo'
GROUP BY 
    Airline
ORDER BY
	MinFlightDuration_hours
LIMIT 1;

#Запрос 2

SELECT 
    COUNT(*) AS NumFlightsWithIntermediateStop
FROM 
    Flight_has_IntermediateStops
WHERE 
    IntermediateStops_Code = (SELECT Code FROM IntermediateStops WHERE Airport = 'Dubai');
    
#Запрос 3

SELECT DISTINCT
	Airline
FROM (SELECT *
    FROM Fares_has_Flight ff 
    JOIN Fares f 
    ON ff.Fares_Code = f.Code 
    WHERE f.Name = "Business") as fff
JOIN flight ON flight.Code = fff.Flight_Code;

#Запрос 4

SELECT 
    *
FROM 
    Flight
WHERE 
    ArrivalAirport = 'Tokyo'
    AND ArrivalTime <= 15;
    
#Запрос 5

SELECT 
    *
FROM 
    Flight
WHERE 
    DepartureAirport = 'Sydney'
    AND ArrivalAirport = 'Tokyo';