:- use_module(library(odbc)).



%коннект к БД
connect_db(Connection):-
    odbc_connect(
        'FlightSchedule',
        Connection,
        [
            user(root),
            password('33585900'),
            alias(dsn), %указывает псевдоним источника данных (dsn) для обращения к базе данных
            open(once) %казывает, что соединение должно быть установлено только один раз
        ]
    ).

%Создание таблиц
create_FlightSchedule:-
    connect_db(_),
    odbc_query(dsn,
               'CREATE TABLE Flight (
                                 `Code` INT NOT NULL AUTO_INCREMENT,
                                 `Airline` VARCHAR(50) NULL,
                                 `Number` VARCHAR(10) NULL,
                                 `DepartureAirport` VARCHAR(50) NULL,
                                 `ArrivalAirport` VARCHAR(50) NULL,
                                 `DepartureTime` INT NULL,
                                 `ArrivalTime` INT NULL,
                                 PRIMARY KEY (`Code`))'
              ),

    odbc_query(dsn,
               'CREATE TABLE IntermediateStops (
                                 `Code` INT NOT NULL AUTO_INCREMENT,
                                 `Airport` VARCHAR(50) NULL,
                                 PRIMARY KEY (`Code`))'
              ),

    odbc_query(dsn,
               'CREATE TABLE Fares (
                                 `Code` INT NOT NULL AUTO_INCREMENT,
                                 `Name` VARCHAR(50) NULL,
                                 `Price` INT NULL,
                                 PRIMARY KEY (`Code`))'
              ),

    odbc_query(dsn,
               'CREATE TABLE Fares_has_Flight (
                                 `Fares_Code` INT NOT NULL,
                                 `Flight_Code` INT NOT NULL,
                                 PRIMARY KEY (`Fares_Code`, `Flight_Code`),
                                 INDEX `fk_Fares_has_Flight_Flight1_idx` (`Flight_Code` ASC) VISIBLE,
                                 INDEX `fk_Fares_has_Flight_Fares_idx` (`Fares_Code` ASC) VISIBLE,
                                 CONSTRAINT `fk_Fares_has_Flight_Fares`
                                 FOREIGN KEY (`Fares_Code`)
                                 REFERENCES Fares (`Code`)
                                 ON DELETE NO ACTION
                                 ON UPDATE NO ACTION,
                                 CONSTRAINT `fk_Fares_has_Flight_Flight1`
                                 FOREIGN KEY (`Flight_Code`)
                                 REFERENCES Flight (`Code`)
                                 ON DELETE NO ACTION
                                 ON UPDATE NO ACTION)'
              ),

    odbc_query(dsn,
               'CREATE TABLE Flight_has_IntermediateStops (
                                 `Flight_Code` INT NOT NULL,
                                 `IntermediateStops_Code` INT NOT NULL,
                                 PRIMARY KEY (`Flight_Code`, `IntermediateStops_Code`),
                                 INDEX `fk_Flight_has_IntermediateStops_IntermediateStops1_idx` (`IntermediateStops_Code` ASC) VISIBLE,
                                 INDEX `fk_Flight_has_IntermediateStops_Flight1_idx` (`Flight_Code` ASC) VISIBLE,
                                 CONSTRAINT `fk_Flight_has_IntermediateStops_Flight1`
                                 FOREIGN KEY (`Flight_Code`)
                                 REFERENCES Flight (`Code`)
                                 ON DELETE NO ACTION
                                 ON UPDATE NO ACTION,
                                 CONSTRAINT `fk_Flight_has_IntermediateStops_IntermediateStops1`
                                 FOREIGN KEY (`IntermediateStops_Code`)
                                 REFERENCES IntermediateStops (`Code`)
                                 ON DELETE NO ACTION
                                 ON UPDATE NO ACTION)'
              ),

    odbc_disconnect(dsn).



% Вставка данных в таблицу рейсов
insert_flight(Airline, Number, DepartureAirport, ArrivalAirport, DepartureTime, ArrivalTime) :-
    connect_db(Connection),
    odbc_prepare(
        Connection,
        'INSERT INTO flight (`Airline`, `Number`, `DepartureAirport`, `ArrivalAirport`, `DepartureTime`, `ArrivalTime`) VALUES (?, ?, ?, ?, ?, ?)',
        [varchar, varchar, varchar, varchar, integer, integer],
        Statement
    ),
    odbc_execute(Statement, [Airline, Number, DepartureAirport, ArrivalAirport, DepartureTime, ArrivalTime]),
    odbc_free_statement(Statement),
    odbc_disconnect(Connection).

% Вставка данных в таблицу тарифов
insert_fares(Name, Price) :-
    connect_db(Connection),
    odbc_prepare(
        Connection,
        'INSERT INTO fares (`Name`, `Price`) VALUES (?, ?)',
        [varchar, integer],
        Statement
    ),
    odbc_execute(Statement, [Name, Price]),
    odbc_free_statement(Statement),
    odbc_disconnect(Connection).

% Вставка данных в таблицу промежуточных пунктов
insert_intermediateStops(Airport) :-
    connect_db(Connection),
    odbc_prepare(
        Connection,
        'INSERT INTO intermediatestops (`Airport`) VALUES (?)',
        [varchar],
        Statement
    ),
    odbc_execute(Statement, [Airport]),
    odbc_free_statement(Statement),
    odbc_disconnect(Connection).

% Вставка данных в таблицу-связь рейсов и промежуточных пунктов
insert_flight_has_intermediatestops(Flight_Code, IntermediateStops_Code) :-
    connect_db(Connection),
    odbc_prepare(
        Connection,
        'INSERT INTO flight_has_intermediatestops (`Flight_Code`, `IntermediateStops_Code`) VALUES (?, ?)',
        [integer, integer],
        Statement
    ),
    odbc_execute(Statement, [Flight_Code, IntermediateStops_Code]),
    odbc_free_statement(Statement),
    odbc_disconnect(Connection).

% Вставка данных в таблицу-связь рейсов и тарифов
insert_fares_has_flight(Fares_Code, Flight_Code) :-
    connect_db(Connection),
    odbc_prepare(
        Connection,
        'INSERT INTO fares_has_flight (`Fares_Code`, `Flight_Code`) VALUES (?, ?)',
        [integer, integer],
        Statement
    ),
    odbc_execute(Statement, [Fares_Code, Flight_Code]),
    odbc_free_statement(Statement),
    odbc_disconnect(Connection).


% Вставка данных в таблицу рейсов (используется при reset_DB)
first_insert_flight(Code, Airline, Number, DepartureAirport, ArrivalAirport, DepartureTime, ArrivalTime) :-
    connect_db(Connection),
    odbc_prepare(
        Connection,
        'INSERT INTO flight (`Code`, `Airline`, `Number`, `DepartureAirport`, `ArrivalAirport`, `DepartureTime`, `ArrivalTime`) VALUES (?, ?, ?, ?, ?, ?, ?)',
        [integer, varchar, varchar, varchar, varchar, integer, integer],
        Statement
    ),
    odbc_execute(Statement, [Code, Airline, Number, DepartureAirport, ArrivalAirport, DepartureTime, ArrivalTime]),
    odbc_free_statement(Statement),
    odbc_disconnect(Connection).

% Вставка данных в таблицу тарифов (используется при reset_DB)
first_insert_fares(Code, Name, Price) :-
    connect_db(Connection),
    odbc_prepare(
        Connection,
        'INSERT INTO fares (`Code`, `Name`, `Price`) VALUES (?, ?, ?)',
        [integer, varchar, integer],
        Statement
    ),
    odbc_execute(Statement, [Code, Name, Price]),
    odbc_free_statement(Statement),
    odbc_disconnect(Connection).

% Вставка данных в таблицу промежуточных пунктов (используется при reset_DB)
first_insert_intermediateStops(Code, Airport) :-
    connect_db(Connection),
    odbc_prepare(
        Connection,
        'INSERT INTO intermediatestops (`Code`, `Airport`) VALUES (?, ?)',
        [integer, varchar],
        Statement
    ),
    odbc_execute(Statement, [Code, Airport]),
    odbc_free_statement(Statement),
    odbc_disconnect(Connection).



% Чтение данных из таблицы рейсы
select_all_flight(Codes, Airlines, Numbers, DepartureAirports, ArrivalAirports, DepartureTimes, ArrivalTimes):-
    connect_db(Connection),
    odbc_prepare(
        Connection,
        'SELECT * FROM flight ORDER BY Code',
        [],
        Statement,
        [fetch(fetch)]
    ),
    odbc_execute(Statement, []),
    processed_fetch_flight(Statement, Rows),
    close_conn(Connection, Statement), % Закрыть prepared statement и connection
    get_rows_flight(Rows, Codes, Airlines, Numbers, DepartureAirports, ArrivalAirports, DepartureTimes, ArrivalTimes). % напечатать все строки

% чтение всех строк из prepared statement
processed_fetch_flight(Statement, Rows) :-
    odbc_fetch(Statement, Row, next),
    ( Row == end_of_file ->
        Rows = [] % если достигнут конец файла, завершаем рекурсию
    ;
       (
        extract_row_flight(Row, Code, Airline, Number, DepartureAirport, ArrivalAirport, DepartureTime, ArrivalTime),
        processed_fetch_flight(Statement, Rest), % рекурсивно обрабатываем оставшиеся строки
        Rows = [row(Code, Airline, Number, DepartureAirport, ArrivalAirport, DepartureTime, ArrivalTime) | Rest] % добавляем текущую строку в список
       )
    ).

% pattern matching для строки вида
extract_row_flight(row(Code, Airline, Number, DepartureAirport, ArrivalAirport, DepartureTime, ArrivalTime),
                   Code, Airline, Number, DepartureAirport, ArrivalAirport, DepartureTime, ArrivalTime).

% напечатать все строки
get_rows_flight([], [], [], [], [], [], [], []).
get_rows_flight([row(Code, Airline, Number, DepartureAirport, ArrivalAirport, DepartureTime, ArrivalTime) | Rest],
                [Code|T1], [Airline|T2], [Number|T3], [DepartureAirport|T4], [ArrivalAirport|T5], [DepartureTime|T6], [ArrivalTime|T7]) :-
    get_rows_flight(Rest, T1, T2, T3, T4, T5, T6, T7).



% Чтение данных из таблицы тарифы
select_all_fares(Codes, Names, Prices):-
    connect_db(Connection),
    odbc_prepare(
        Connection,
        'SELECT * FROM fares ORDER BY Code',
        [],
        Statement,
        [fetch(fetch)]
    ),
    odbc_execute(Statement, []),
    processed_fetch_fares(Statement, Rows),
    close_conn(Connection, Statement), % Закрыть prepared statement и connection
    get_rows_fares(Rows, Codes, Names, Prices). % напечатать все строки

% чтение всех строк из prepared statement
processed_fetch_fares(Statement, Rows) :-
    odbc_fetch(Statement, Row, next),
    ( Row == end_of_file ->
        Rows = [] % если достигнут конец файла, завершаем рекурсию
    ;
       (
        extract_row_fares(Row, Code, Name, Price),
        processed_fetch_fares(Statement, Rest), % рекурсивно обрабатываем оставшиеся строки
        Rows = [row(Code, Name, Price) | Rest] % добавляем текущую строку в список
       )
    ).

% pattern matching для строки вида
extract_row_fares(row(Code, Name, Price), Code, Name, Price).

% напечатать все строки
get_rows_fares([], [], [], []).
get_rows_fares([row(Code, Name, Price) | Rest], [Code|T1], [Name|T2], [Price|T3]) :-
    get_rows_fares(Rest, T1, T2, T3).



% Чтение данных из таблицы промежуточных пунктов
select_all_intermediateStops(Codes, Airports):-
    connect_db(Connection),
    odbc_prepare(
        Connection,
        'SELECT * FROM intermediatestops ORDER BY Code',
        [],
        Statement,
        [fetch(fetch)]
    ),
    odbc_execute(Statement, []),
    processed_fetch_intermediateStops(Statement, Rows),
    close_conn(Connection, Statement), % Закрыть prepared statement и connection
    get_rows_intermediateStops(Rows, Codes, Airports). % напечатать все строки

% чтение всех строк из prepared statement
processed_fetch_intermediateStops(Statement, Rows) :-
    odbc_fetch(Statement, Row, next),
    ( Row == end_of_file ->
        Rows = [] % если достигнут конец файла, завершаем рекурсию
    ;
       (
        extract_row_intermediateStops(Row, Code, Airport),
        processed_fetch_intermediateStops(Statement, Rest), % рекурсивно обрабатываем оставшиеся строки
        Rows = [row(Code, Airport) | Rest] % добавляем текущую строку в список
       )
    ).

% pattern matching для строки вида
extract_row_intermediateStops(row(Code, Airport), Code, Airport).

% напечатать все строки
get_rows_intermediateStops([], [], []).
get_rows_intermediateStops([row(Code, Airport) | Rest], [Code|T1], [Airport|T2]) :-
    get_rows_intermediateStops(Rest, T1, T2).



% Чтение данных из таблицы-связи рейсов и промежуточных пунктов
select_all_flight_has_intermediatestops(Flight_Codes, IntermediateStops_Codes):-
    connect_db(Connection),
    odbc_prepare(
        Connection,
        'SELECT * FROM flight_has_intermediatestops ORDER BY flight_code',
        [],
        Statement,
        [fetch(fetch)]
    ),
    odbc_execute(Statement, []),
    processed_fetch_flight_has_intermediatestops(Statement, Rows),
    close_conn(Connection, Statement), % Закрыть prepared statement и connection
    get_rows_flight_has_intermediatestops(Rows, Flight_Codes, IntermediateStops_Codes). % напечатать все строки

% чтение всех строк из prepared statement
processed_fetch_flight_has_intermediatestops(Statement, Rows) :-
    odbc_fetch(Statement, Row, next),
    ( Row == end_of_file ->
        Rows = [] % если достигнут конец файла, завершаем рекурсию
    ;
       (
        extract_row_flight_has_intermediatestops(Row, Flight_Code, IntermediateStops_Code),
        processed_fetch_flight_has_intermediatestops(Statement, Rest), % рекурсивно обрабатываем оставшиеся строки
        Rows = [row(Flight_Code, IntermediateStops_Code) | Rest] % добавляем текущую строку в список
       )
    ).

% pattern matching для строки вида
extract_row_flight_has_intermediatestops(row(Flight_Code, IntermediateStops_Code), Flight_Code, IntermediateStops_Code).

% напечатать все строки
get_rows_flight_has_intermediatestops([], [], []).
get_rows_flight_has_intermediatestops([row(Flight_Code, IntermediateStops_Code) | Rest], [Flight_Code|T1], [IntermediateStops_Code|T2]) :-
    get_rows_flight_has_intermediatestops(Rest, T1, T2).



% Чтение данных из таблицы-связи рейсов и тарифов
select_all_fares_has_flight(Fares_Codes, Flight_Codes):-
    connect_db(Connection),
    odbc_prepare(
        Connection,
        'SELECT * FROM fares_has_flight ORDER BY flight_code',
        [],
        Statement,
        [fetch(fetch)]
    ),
    odbc_execute(Statement, []),
    processed_fetch_fares_has_flight(Statement, Rows),
    close_conn(Connection, Statement), % Закрыть prepared statement и connection
    get_rows_fares_has_flight(Rows, Fares_Codes, Flight_Codes). % напечатать все строки

% чтение всех строк из prepared statement
processed_fetch_fares_has_flight(Statement, Rows) :-
    odbc_fetch(Statement, Row, next),
    ( Row == end_of_file ->
        Rows = [] % если достигнут конец файла, завершаем рекурсию
    ;
       (
        extract_row_fares_has_flight(Row, Fares_Code, Flight_Code),
        processed_fetch_fares_has_flight(Statement, Rest), % рекурсивно обрабатываем оставшиеся строки
        Rows = [row(Fares_Code, Flight_Code) | Rest] % добавляем текущую строку в список
       )
    ).

% pattern matching для строки вида
extract_row_fares_has_flight(row(Fares_Code, Flight_Code), Fares_Code, Flight_Code).

% напечатать все строки
get_rows_fares_has_flight([], [], []).
get_rows_fares_has_flight([row(Fares_Code, Flight_Code) | Rest], [Fares_Code|T1], [Flight_Code|T2]) :-
    get_rows_flight_has_intermediatestops(Rest, T1, T2).



% Удаление из таблицы рейсов
delete_data_flight(Code) :-
    delete_data_flight_has_intermediatestops_for_flight(Code),
    delete_data_fares_has_flight_for_flight(Code),
    connect_db(Connection),
    odbc_prepare(
        Connection,
        'DELETE FROM flight WHERE Code = (?)',
        [integer],
        Statement
    ),
    odbc_execute(Statement, [Code]),
    close_conn(Connection, Statement).

% Удаление из таблицы тарифов
delete_data_fares(Code) :-
    delete_data_fares_has_flight_for_fares(Code),
    connect_db(Connection),
    odbc_prepare(
        Connection,
        'DELETE FROM fares WHERE Code = (?)',
        [integer],
        Statement
    ),
    odbc_execute(Statement, [Code]),
    close_conn(Connection, Statement).

% Удаление из таблицы промежуточных пунктов
delete_data_intermediateStops(Code) :-
    delete_data_flight_has_intermediatestops_for_intermediatestops(Code),
    connect_db(Connection),
    odbc_prepare(
        Connection,
        'DELETE FROM intermediatestops WHERE Code = (?)',
        [integer],
        Statement
    ),
    odbc_execute(Statement, [Code]),
    close_conn(Connection, Statement).

% Удаление из таблицы-связи рейсов и промежуточных пунктов
delete_data_flight_has_intermediatestops(Flight_Code, IntermediateStops_Code) :-
    connect_db(Connection),
    odbc_prepare(
        Connection,
        'DELETE FROM flight_has_intermediatestops WHERE Flight_Code = (?) and IntermediateStops_Code = (?)',
        [integer, integer],
        Statement
    ),
    odbc_execute(Statement, [Flight_Code, IntermediateStops_Code]),
    close_conn(Connection, Statement).

% Удаление из таблицы-связи рейсов и тарифов
delete_data_fares_has_flight(Fares_Code, Flight_Code) :-
    connect_db(Connection),
    odbc_prepare(
        Connection,
        'DELETE FROM fares_has_flight WHERE Fares_Code = (?) and Flight_Code = (?)',
        [integer, integer],
        Statement
    ),
    odbc_execute(Statement, [Fares_Code, Flight_Code]),
    close_conn(Connection, Statement).

% Удаление из таблицы-связи рейсов и промежуточных пунктов при удалении
% рейса
delete_data_flight_has_intermediatestops_for_flight(Flight_Code) :-
    connect_db(Connection),
    odbc_prepare(
        Connection,
        'DELETE FROM flight_has_intermediatestops WHERE Flight_Code = (?)',
        [integer],
        Statement
    ),
    odbc_execute(Statement, [Flight_Code]),
    close_conn(Connection, Statement).

% Удаление из таблицы-связи рейсов и промежуточных пунктов при удалении
% промежуточного пункта
delete_data_flight_has_intermediatestops_for_intermediatestops(IntermediateStops_Code) :-
    connect_db(Connection),
    odbc_prepare(
        Connection,
        'DELETE FROM flight_has_intermediatestops WHERE IntermediateStops_Code = (?)',
        [integer],
        Statement
    ),
    odbc_execute(Statement, [IntermediateStops_Code]),
    close_conn(Connection, Statement).

% Удаление из таблицы-связи рейсов и тарифов при удалении рейса
delete_data_fares_has_flight_for_flight(Flight_Code) :-
    connect_db(Connection),
    odbc_prepare(
        Connection,
        'DELETE FROM fares_has_flight WHERE Flight_Code = (?)',
        [integer],
        Statement
    ),
    odbc_execute(Statement, [Flight_Code]),
    close_conn(Connection, Statement).

% Удаление из таблицы-связи рейсов и тарифов при удалении тарифа
delete_data_fares_has_flight_for_fares(Fares_Code) :-
    connect_db(Connection),
    odbc_prepare(
        Connection,
        'DELETE FROM fares_has_flight WHERE Fares_Code = (?)',
        [integer],
        Statement
    ),
    odbc_execute(Statement, [Fares_Code]),
    close_conn(Connection, Statement).



% Обновление данных в таблице рейсов
update_flight(Code, Airline, Number, DepartureAirport, ArrivalAirport, DepartureTime, ArrivalTime):-
    connect_db(Connection),
    odbc_prepare(
        Connection,
        'UPDATE flight set Airline = (?), Number = (?), DepartureAirport = (?), ArrivalAirport = (?), DepartureTime = (?), ArrivalTime = (?) WHERE Code = (?)',
        [varchar, varchar, varchar, varchar, integer, integer, integer],
        Statement
    ),
    odbc_execute(Statement, [Airline, Number, DepartureAirport, ArrivalAirport, DepartureTime, ArrivalTime, Code]),
    close_conn(Connection, Statement).

% Обновление данных в таблице тарифов
update_fares(Code, Name, Price):-
    connect_db(Connection),
    odbc_prepare(
        Connection,
        'UPDATE fares set Name = (?), Price = (?) WHERE Code = (?)',
        [varchar, integer, integer],
        Statement
    ),
    odbc_execute(Statement, [Name, Price, Code]),
    close_conn(Connection, Statement).

% Обновление данных в таблице промежуточных пунктов
update_intermediateStops(Code, Airport):-
    connect_db(Connection),
    odbc_prepare(
        Connection,
        'UPDATE intermediatestops set Airport = (?) WHERE Code = (?)',
        [varchar, integer],
        Statement
    ),
    odbc_execute(Statement, [Airport, Code]),
    close_conn(Connection, Statement).



% Получение одной стоки из таблицы рейсов
get_flight(Code, Codes, Airlines, Numbers, DepartureAirports, ArrivalAirports, DepartureTimes, ArrivalTimes):-
    connect_db(Connection),
    odbc_prepare(
        Connection,
        'select * from flight where Code = (?)',
        [integer],
        Statement,
        [fetch(fetch)]
    ),
    odbc_execute(Statement, [Code]),
    processed_fetch_flight(Statement, Rows),
    %Закрыть prepared statement и connection
    close_conn(Connection, Statement),
    get_rows_flight(Rows, Codes, Airlines, Numbers, DepartureAirports, ArrivalAirports, DepartureTimes, ArrivalTimes).

% Получение одной стоки из таблицы тарифов
get_fares(Code, Codes, Names, Prices):-
    connect_db(Connection),
    odbc_prepare(
        Connection,
        'select * from fares where Code = (?)',
        [integer],
        Statement,
        [fetch(fetch)]
    ),
    odbc_execute(Statement, [Code]),
    processed_fetch_fares(Statement, Rows),
    %Закрыть prepared statement и connection
    close_conn(Connection, Statement),
    get_rows_fares(Rows, Codes, Names, Prices).

% Получение одной стоки из таблицы промежуточных пунктов
get_intermediateStops(Code, Codes, Airports):-
    connect_db(Connection),
    odbc_prepare(
        Connection,
        'select * from intermediatestops where Code = (?)',
        [integer],
        Statement,
        [fetch(fetch)]
    ),
    odbc_execute(Statement, [Code]),
    processed_fetch_intermediateStops(Statement, Rows),
    %Закрыть prepared statement и connection
    close_conn(Connection, Statement),
    get_rows_intermediateStops(Rows, Codes, Airports).



% Закрыть prepared statement и connection
close_conn(Connection, Statement):-
    odbc_free_statement(Statement),
    odbc_disconnect(Connection).


% Удаление данных в таблице рейсов
drop_flight():-
    connect_db(Connection),
    odbc_prepare(
        Connection,
        'DELETE FROM flight WHERE Code > (?)',
        [integer],
        Statement
    ),
    odbc_execute(Statement, [0]),
    close_conn(Connection, Statement).

% Удаление данных в таблице тарифов
drop_fares():-
    connect_db(Connection),
    odbc_prepare(
        Connection,
        'DELETE FROM fares WHERE Code > (?)',
        [integer],
        Statement
    ),
    odbc_execute(Statement, [0]),
    close_conn(Connection, Statement).

% Удаление данных в таблице промежуточных пунктов
drop_intermediateStops():-
    connect_db(Connection),
    odbc_prepare(
        Connection,
        'DELETE FROM intermediatestops WHERE Code > (?)',
        [integer],
        Statement
    ),
    odbc_execute(Statement, [0]),
    close_conn(Connection, Statement).

% Удаление данных в таблице-связи рейсов и промежуточных пунктов
drop_flight_has_intermediatestops():-
    connect_db(Connection),
    odbc_prepare(
        Connection,
        'DELETE FROM flight_has_intermediatestops WHERE Flight_Code > (?) and IntermediateStops_Code > (?)',
        [integer, integer],
        Statement
    ),
    odbc_execute(Statement, [0, 0]),
    close_conn(Connection, Statement).

% Удаление данны в таблице-связи рейсов и тарифов
drop_fares_has_flight():-
    connect_db(Connection),
    odbc_prepare(
        Connection,
        'DELETE FROM fares_has_flight WHERE Fares_Code > (?) and Flight_Code > (?)',
        [integer, integer],
        Statement
    ),
    odbc_execute(Statement, [0, 0]),
    close_conn(Connection, Statement).

reset_bd():-
    drop_fares_has_flight(),
    drop_flight_has_intermediatestops(),
    drop_intermediateStops(),
    drop_fares(),
    drop_flight(),

    first_insert_flight(1, 'RussiaPlane', 'AH09C', 'New York', 'Los Angeles', 8, 20),
    first_insert_flight(2, 'UnitedAirlines', 'UA002', 'Los Angeles', 'Chicago', 10, 14),
    first_insert_flight(3, 'SingaporeAirlines', 'SQ003', 'Singapore', 'Sydney', 11, 16),
    first_insert_flight(4, 'Qantas', 'QF004', 'Sydney', 'Tokyo', 9, 15),
    first_insert_flight(5, 'CathayPacific', 'CX005', 'Hong Kong', 'London', 12, 20),
    first_insert_flight(6, 'AirCanada', 'AC006', 'Toronto', 'Vancouver', 7, 9),
    first_insert_flight(7, 'KLM', 'KL007', 'Amsterdam', 'Paris', 11, 12),
    first_insert_flight(8, 'Lufthansa', 'LH008', 'Frankfurt', 'Rome', 14, 16),
    first_insert_flight(9, 'Emirates', 'EK009', 'Dubai', 'New York', 13, 19),
    first_insert_flight(10, 'TurkishAirlines', 'TK010', 'Istanbul', 'Beijing', 8, 16),

    first_insert_fares(1, 'Economy', 1000),
    first_insert_fares(2, 'Business', 2000),
    first_insert_fares(3, 'First', 3000),

    first_insert_intermediateStops(1, 'Chicago'),
    first_insert_intermediateStops(2, 'Dallas'),
    first_insert_intermediateStops(3, 'Berlin'),
    first_insert_intermediateStops(4, 'Samara'),
    first_insert_intermediateStops(5, 'Denver'),
    first_insert_intermediateStops(6, 'Jakarta'),
    first_insert_intermediateStops(7, 'Melbourne'),
    first_insert_intermediateStops(8, 'Brisbane'),
    first_insert_intermediateStops(9, 'Brisba'),
    first_insert_intermediateStops(10, 'Dubai'),
    first_insert_intermediateStops(11, 'Montreal'),
    first_insert_intermediateStops(12, 'Brussels'),
    first_insert_intermediateStops(13, 'Munich'),
    first_insert_intermediateStops(14, 'Milan'),
    first_insert_intermediateStops(15, 'London'),

    insert_flight_has_intermediatestops(1, 2),
    insert_flight_has_intermediatestops(1, 5),
    insert_flight_has_intermediatestops(2, 7),
    insert_flight_has_intermediatestops(3, 1),
    insert_flight_has_intermediatestops(4, 3),
    insert_flight_has_intermediatestops(4, 4),
    insert_flight_has_intermediatestops(4, 9),
    insert_flight_has_intermediatestops(5, 15),
    insert_flight_has_intermediatestops(5, 11),
    insert_flight_has_intermediatestops(6, 6),
    insert_flight_has_intermediatestops(6, 8),
    insert_flight_has_intermediatestops(7, 10),
    insert_flight_has_intermediatestops(8, 14),
    insert_flight_has_intermediatestops(9, 13),
    insert_flight_has_intermediatestops(10, 12),

    insert_fares_has_flight(1, 1),
    insert_fares_has_flight(2, 1),
    insert_fares_has_flight(2, 2),
    insert_fares_has_flight(3, 2),
    insert_fares_has_flight(2, 3),
    insert_fares_has_flight(1, 4),
    insert_fares_has_flight(1, 5),
    insert_fares_has_flight(3, 5),
    insert_fares_has_flight(1, 6),
    insert_fares_has_flight(3, 6),
    insert_fares_has_flight(1, 7),
    insert_fares_has_flight(3, 8),
    insert_fares_has_flight(1, 9),
    insert_fares_has_flight(2, 9),
    insert_fares_has_flight(1, 10).



% Найти авиакомпанию, у которой минимальная продолжительность полета по
% заданному маршруту
req_1(DepartureAirport, ArrivalAirport, Rows):-
    connect_db(Connection),
    odbc_prepare(
        Connection,
         'SELECT
            Airline,
            MIN(ArrivalTime - DepartureTime) AS MinFlightDuration_hours
          FROM
            Flight
          WHERE
            DepartureAirport = (?)
            AND ArrivalAirport = (?)
          GROUP BY
            Airline
          ORDER BY
            MinFlightDuration_hours
          LIMIT 1',
        [varchar, varchar],
        Statement,
        [fetch(fetch)]
    ),
    odbc_execute(Statement, [DepartureAirport, ArrivalAirport]),
    processed_fetch(Statement, Rows),
    %Закрыть prepared statement и connection
    close_conn(Connection, Statement).

processed_fetch(Statement, Rows) :-
    odbc_fetch(Statement, Row, next),
    ( Row == end_of_file ->
        Rows = [];
      (
        extract_row(Row, Name),
        Rows = [Name|Rest],
        processed_fetch(Statement, Rest)
      )
    ).

extract_row(row(Name), Name).

% Подсчитать число рейсов, совершающих промежуточную посадку в заданном
% пункте
req_2(IntermediateStop, Rows):-
    connect_db(Connection),
    odbc_prepare(
        Connection,
        'SELECT
           COUNT(*) AS NumFlightsWithIntermediateStop
         FROM
           Flight_has_IntermediateStops
         WHERE
           IntermediateStops_Code = (SELECT Code FROM IntermediateStops WHERE Airport = (?))',
        [varchar],
        Statement,
        [fetch(fetch)]
    ),
    odbc_execute(Statement, [IntermediateStop]),
    processed_fetch(Statement, Rows),
    %Закрыть prepared statement и connection
    close_conn(Connection, Statement).

%Найти все авиакомпании, у которых есть билеты бизнес класса
req_3(Rows):-
     connect_db(Connection),
     odbc_prepare(
        Connection,
        'SELECT DISTINCT
           Airline
         FROM (SELECT *
               FROM Fares_has_Flight ff
               JOIN Fares f
               ON ff.Fares_Code = f.Code
               WHERE f.Name = "Business") as fff
         JOIN flight ON flight.Code = fff.Flight_Code',
        [],
        Statement,
        [fetch(fetch)]
    ),
    odbc_execute(Statement, []),
    processed_fetch(Statement, Rows),
    %Закрыть prepared statement и connection
    close_conn(Connection, Statement).

%Найти все рейсы, прилетающие в указанный пункт до заданного времени
req_4(ArrivalAirport, Time, Rows):-
    connect_db(Connection),
     odbc_prepare(
        Connection,
        'SELECT
           *
         FROM
           Flight
         WHERE
           ArrivalAirport = (?)
           AND ArrivalTime <= (?)',
        [varchar, integer],
        Statement,
        [fetch(fetch)]
    ),
    odbc_execute(Statement, [ArrivalAirport, Time]),
    processed_fetch(Statement, Rows),
    %Закрыть prepared statement и connection
    close_conn(Connection, Statement).

%Найти все рейсы, летающие по заданному маршруту
req_5(DepartureAirport, ArrivalAirport, Rows):-
    connect_db(Connection),
     odbc_prepare(
        Connection,
        'SELECT
           *
         FROM
           Flight
         WHERE
           DepartureAirport = (?)
           AND ArrivalAirport = (?)',
        [varchar, varchar],
        Statement,
        [fetch(fetch)]
    ),
    odbc_execute(Statement, [DepartureAirport, ArrivalAirport]),
    processed_fetch(Statement, Rows),
    %Закрыть prepared statement и connection
    close_conn(Connection, Statement).
