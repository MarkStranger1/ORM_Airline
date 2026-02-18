:-use_module(library(http/http_server)).
:-use_module(library(http/http_dispatch)).
:-use_module(library(http/http_parameters)).
:-use_module(library(http/html_write)).

%библиотека для полного стектрейса ошибок
:- use_module(library(http/http_error)).

%файл с обработкой БД
:- include('LR_04_SQL.pl').

%хэндлер для корневой страницы
:- http_handler(root(.), home_page, []).

%хэндлер для ресета БД
:- http_handler(root(reset_database), reset_database, [method(post)]).

%хэндлеры страниц для обновления данных в таблицах
:- http_handler(root(update_flight_page), update_flight_page, [method(post)]).
:- http_handler(root(update_flight), update_flight, [method(post)]).
:- http_handler(root(update_fares_page), update_fares_page, [method(post)]).
:- http_handler(root(update_fares), update_fares, [method(post)]).
:- http_handler(root(update_intermediateStops_page), update_intermediateStops_page, [method(post)]).
:- http_handler(root(update_intermediateStops), update_intermediateStops, [method(post)]).

%хэндлеры страниц для удаления данных в таблицах
:- http_handler(root(delete_flight_page), delete_flight_page, [method(post)]).
:- http_handler(root(delete_fares_page), delete_fares_page, [method(post)]).
:- http_handler(root(delete_intermediateStops_page), delete_intermediateStops_page, [method(post)]).
:- http_handler(root(delete_FHI_page), delete_FHI_page, [method(post)]).
:- http_handler(root(delete_FHF_page), delete_FHF_page, [method(post)]).

%хэндлеры страниц для добавления данных в таблицах
:- http_handler(root(add_flight_page), add_flight_page, []).
:- http_handler(root(add_flight), add_flight, [method(post)]).
:- http_handler(root(add_fares_page), add_fares_page, []).
:- http_handler(root(add_fares), add_fares, [method(post)]).
:- http_handler(root(add_intermediateStops_page), add_intermediateStops_page, []).
:- http_handler(root(add_intermediateStops), add_intermediateStops, [method(post)]).
:- http_handler(root(add_FHI_page), add_FHI_page, []).
:- http_handler(root(add_FHI), add_FHI, [method(post)]).
:- http_handler(root(add_FHF_page), add_FHF_page, []).
:- http_handler(root(add_FHF), add_FHF, [method(post)]).

%хэндлеры для запросов
:- http_handler(root(find_req_1), find_req_1 , [method(post)]).
:- http_handler(root(find_req_2), find_req_2 , [method(post)]).
:- http_handler(root(find_req_3), find_req_3 , [method(post)]).
:- http_handler(root(find_req_4), find_req_4 , [method(post)]).
:- http_handler(root(find_req_5), find_req_5 , [method(post)]).



%Запуск сервера
server(Port) :- http_server(http_dispatch, [port(Port)]).
server :- server(8080).

%остановка сервера
stop(Port) :- http_stop_server(Port, http_dispatch).
stop :- stop(8080).

%восстановление базы данных
reset_database(_) :-
    reset_bd(),
    http_redirect(moved, '/', _Request).

%Добавление элемента в начало списка
ins(L, El, [El|L]).

%Генерация строк таблицы рейсов
generate_rows_flight([], [], [], [], [], [], [], []).
generate_rows_flight([Code|Codes],
              [Airline|Airlines],
              [Number|Numbers],
              [DepartureAirport|DepartureAirports],
              [ArrivalAirport|ArrivalAirports],
              [DepartureTime|DepartureTimes],
              [ArrivalTime|ArrivalTimes],
              [tr([td(Code), td(Airline), td(Number), td(DepartureAirport), td(ArrivalAirport), td(DepartureTime), td(ArrivalTime), td(UpdateForm), td(DeleteForm)])|Rows]) :-

   %создать кнопку для изменения рейса
   UpdateForm = form(
            [action=location_by_id(update_flight_page), method(post)],
            [
                    input([type=hidden, name="flight_code", value=Code]),
                    input([type=submit, value='Изменить'])
            ]
   ),
   %создать кнопку для удаления рейса
   DeleteForm =  form(
            [action=location_by_id(delete_flight_page), method(post)],
            [
                    input([type=hidden, name="flight_code", value=Code]),
                    input([type=submit, value='Удалить'])
            ]
   ),
   generate_rows_flight(Codes, Airlines, Numbers, DepartureAirports, ArrivalAirports, DepartureTimes, ArrivalTimes, Rows).

%Генерация строк таблицы тарифов
generate_rows_fares([], [], [], []).
generate_rows_fares([Code|Codes],
              [Name|Names],
              [Price|Prices],
              [tr([td(Code), td(Name), td(Price), td(UpdateForm), td(DeleteForm)])|Rows]):-

    %создать кнопку для изменения тарифа
    UpdateForm = form(
            [action=location_by_id(update_fares_page), method(post)],
            [
                    input([type=hidden, name="fares_code", value=Code]),
                    input([type=submit, value='Изменить'])
            ]
    ),
    %создать кнопку для удаления тарифа
    DeleteForm =  form(
            [action=location_by_id(delete_fares_page), method(post)],
            [
                    input([type=hidden, name="fares_code", value=Code]),
                    input([type=submit, value='Удалить'])
            ]
    ),
    generate_rows_fares(Codes, Names, Prices, Rows).

%Генерация строк таблицы промежуточных пунктов
generate_rows_intermediateStops([], [], []).
generate_rows_intermediateStops([Code|Codes],
              [Airport|Airports],
              [tr([td(Code), td(Airport), td(UpdateForm), td(DeleteForm)])|Rows]):-

    %создать кнопку для изменения промежуточного пункта
    UpdateForm = form(
            [action=location_by_id(update_intermediateStops_page), method(post)],
            [
                    input([type=hidden, name="intermediatestops_code", value=Code]),
                    input([type=submit, value='Изменить'])
            ]
    ),
    %создать кнопку для удаления промежуточного пункта
    DeleteForm =  form(
            [action=location_by_id(delete_intermediateStops_page), method(post)],
            [
                    input([type=hidden, name="intermediatestops_code", value=Code]),
                    input([type=submit, value='Удалить'])
            ]
    ),
    generate_rows_intermediateStops(Codes, Airports, Rows).

%Генерация строк таблицы-связи рейсов и промежуточных пунктов
generate_rows_flight_has_intermediatestops([], [], []).
generate_rows_flight_has_intermediatestops([Flight_Code|Flight_Codes],
              [IntermediateStops_Code|IntermediateStops_Codes],
              [tr([td(Flight_Code), td(IntermediateStops_Code), td(DeleteForm)])|Rows]):-

   DeleteForm =  form(
            [action=location_by_id(delete_FHI_page), method(post)],
            [
                    input([type=hidden, name="flight_code", value=Flight_Code]),
                    input([type=hidden, name="intermediatestops_code", value=IntermediateStops_Code]),
                    input([type=submit, value='Удалить'])
            ]
   ),
   generate_rows_flight_has_intermediatestops(Flight_Codes, IntermediateStops_Codes, Rows).

%Генерация строк таблицы-связи рейсов и тарифов
generate_rows_fares_has_flight([], [], []).
generate_rows_fares_has_flight([Fares_Code|Fares_Codes],
              [Flight_Code|Flight_Codes],
              [tr([td(Fares_Code), td(Flight_Code), td(DeleteForm)])|Rows]):-

   DeleteForm =  form(
            [action=location_by_id(delete_FHF_page), method(post)],
            [
                    input([type=hidden, name="fares_code", value=Fares_Code]),
                    input([type=hidden, name="flight_code", value=Flight_Code]),
                    input([type=submit, value='Удалить'])
            ]
   ),
   generate_rows_fares_has_flight(Fares_Codes, Flight_Codes, Rows).


%Обработка главной страницы
home_page(_Request) :-
    %Собираем названия в список
    select_all_flight(Flight_Codes, Flight_Airlines, Flight_Numbers, Flight_DepatureAirports, Flight_ArrivalAirports, Flight_DepartureTimes, Flight_ArrivalTimes),
    select_all_fares(Fares_Codes, Fares_Names, Fares_Prices),
    select_all_intermediateStops(IntermediateStops_Codes, IntermediateStops_Airports),
    select_all_flight_has_intermediatestops(FHI_Flight_Codes, FHI_IntermediateStops_Codes),
    select_all_fares_has_flight(FHF_Fares_Codes, FHF_Flight_Codes),

    %Добавляем заголовки таблицы
    generate_rows_flight(Flight_Codes, Flight_Airlines, Flight_Numbers, Flight_DepatureAirports, Flight_ArrivalAirports, Flight_DepartureTimes, Flight_ArrivalTimes, Flight_Rows),
    generate_rows_fares(Fares_Codes, Fares_Names, Fares_Prices, Fares_Rows),
    generate_rows_intermediateStops(IntermediateStops_Codes, IntermediateStops_Airports, IntermediateStops_Rows),
    generate_rows_flight_has_intermediatestops(FHI_Flight_Codes, FHI_IntermediateStops_Codes, FHI_Rows),
    generate_rows_fares_has_flight(FHF_Fares_Codes, FHF_Flight_Codes, FHF_Rows),
    ins(Flight_Rows, tr(
                  [
                    th('Код'),
                    th('Авиакомпания'),
                    th('Номер рейса'),
                    th('Пункт отлета'),
                    th('Пункт прилета'),
                    th('Время отлета (часы)'),
                    th('Время прилета (часы)'),
                    th('Действие'),
                    th('Действие')
                  ]
              ), Flight_Rows_with_Headers),
    ins(Fares_Rows, tr(
                  [
                    th('Код'),
                    th('Название'),
                    th('Стоимость'),
                    th('Действие'),
                    th('Действие')
                  ]
              ), Fares_Rows_with_Headers),
    ins(IntermediateStops_Rows,  tr(
                  [
                    th('Код'),
                    th('Пункт остановки'),
                    th('Действие'),
                    th('Действие')                  ]
              ), IntermediateStops_Rows_with_Headers ),
    ins(FHI_Rows,  tr(
                  [
                    th('Код рейса'),
                    th('Код остановки'),
                    th('Удалить')
                  ]
              ), FHI_Rows_with_Headers ),
    ins(FHF_Rows,  tr(
                  [
                    th('Код тарифа'),
                    th('Код рейса'),
                    th('Удалить')
                  ]
              ), FHF_Rows_with_Headers ),
    reply_html_page(
        title('Расписание движения самолетов'),
        [
            h1('Таблица рейсов'),
            table(
                [border(2)],
                Flight_Rows_with_Headers
            ),
            form(
                [style('display: inline-block')],
                p(button([type(submit), formaction('/add_flight_page')], 'Добавить'))
            ),
            h1('Таблица тарифов'),
            table(
                [border(2)],
                Fares_Rows_with_Headers
            ),
            form(
                [style('display: inline-block')],
                p(button([type(submit), formaction('/add_fares_page')], 'Добавить'))
            ),
            h1('Таблица промежуточных пунктов'),
            table(
                [border(2)],
                IntermediateStops_Rows_with_Headers
            ),
            form(
                [style('display: inline-block')],
                p(button([type(submit), formaction('/add_intermediateStops_page')], 'Добавить'))
            ),
            h1('Таблица-связь рейсов и промежуточных пунктов'),
            table(
                [border(2)],
                FHI_Rows_with_Headers
            ),
            form(
                [style('display: inline-block')],
                p(button([type(submit), formaction('/add_FHI_page')], 'Добавить'))
            ),
            h1('Таблица-связь рейсов и тарифов'),
            table(
                [border(2)],
                FHF_Rows_with_Headers
            ),
            form(
                [style('display: inline-block')],
                p(button([type(submit), formaction('/add_FHF_page')], 'Добавить'))
            ),

            h1('Перезапись БД'),
            form(
                [style('display: inline-block'),  method(post)],
                p(button([type(submit), formaction(location_by_id('reset_database'))], 'Сбросить БД'))
            ),
            form(
                [action=location_by_id(find_req_1), method(post)],
                [
                    h2('Найти авиакомпанию, у которой минимальная продолжительность полета по заданному маршруту'),
                    table([
                        tr([th('Пункт отлета'), td(input([name(departureairport)]))]),
                        tr([th('Пункт прилета'), td(input([name(arrivalairport)]))]),
                        tr(td([colspan(2), align(right)], input([type=submit, value='Найти'])))
                    ])
                ]
            ),
            form(
                [action=location_by_id(find_req_2), method(post)],
                [
                    h2('Подсчитать число рейсов, совершающих промежуточную посадку в заданном пункте'),
                    table([
                        tr([th('Промежуточный пункт'), td(input([name(intermediatestop)]))]),
                        tr(td([colspan(2), align(right)], input([type=submit, value='Найти'])))
                    ])
                ]
            ),
            form(
                [action=location_by_id(find_req_3), method(post)],
                [
                    h2('Найти все авиакомпании, у которых есть билеты бизнес класса'),
                    table([
                        tr(td([colspan(2), align(right)], input([type=submit, value='Найти'])))
                    ])
                ]
            ),
            form(
                [action=location_by_id(find_req_4), method(post)],
                [
                    h2('Найти все рейсы, прилетающие в указанный пункт до заданного времени'),
                    table([
                        tr([th('Пункт прилета'), td(input([name(arrivalairport)]))]),
                        tr([th('Время прилета (до)'), td(input([name(time), type=number]))]),
                        tr(td([colspan(2), align(right)], input([type=submit, value='Найти'])))
                    ])
                ]
            ),
            form(
                [action=location_by_id(find_req_5), method(post)],
                [
                    h2('Найти все рейсы, летающие по заданному маршруту'),
                    table([
                        tr([th('Пункт отлета'), td(input([name(departureairport)]))]),
                        tr([th('Пункт прилета'), td(input([name(arrivalairport)]))]),
                        tr(td([colspan(2), align(right)], input([type=submit, value='Найти'])))
                    ])
                ]
            )
        ]
    ).



% Удаление данных из таблиц
delete_flight_page(Request) :-
    http_parameters(
        Request,
        [
            flight_code(Code, [integer])
        ]
    ),
    delete_data_flight(Code),
    http_redirect(moved, '/', Request).

delete_fares_page(Request):-
    http_parameters(
        Request,
        [
            fares_code(Code, [integer])
        ]
    ),
    delete_data_fares(Code),
    http_redirect(moved, '/', Request).

delete_intermediateStops_page(Request):-
    http_parameters(
        Request,
        [
            intermediatestops_code(Code, [integer])
        ]
    ),
    delete_data_intermediateStops(Code),
    http_redirect(moved, '/', Request).

delete_FHI_page(Request):-
    http_parameters(
        Request,
        [
            flight_code(Flight_Code, [integer]),
            intermediatestops_code(IntermediateStops_Code, [integer])
        ]
    ),
    delete_data_flight_has_intermediatestops(Flight_Code, IntermediateStops_Code),
    http_redirect(moved, '/', Request).

delete_FHF_page(Request):-
    http_parameters(
        Request,
        [
            fares_code(Fares_Code, [integer]),
            flight_code(Flight_Code, [integer])
        ]
    ),
    delete_data_fares_has_flight(Fares_Code, Flight_Code),
    http_redirect(moved, '/', Request).



%Cтраница с добавлением новых данных в таблицу рейсов
add_flight_page(_Request):-
    reply_html_page(
        title('Добавление рейса'),
        [form(
            [action=location_by_id(add_flight), method(post)],
            [
                table([
                    tr([th('Авиакомпания'), td(input([name(airline)]))]),
                    tr([th('Номер рейса'), td(input([name(number)]))]),
                    tr([th('Пункт отлета'), td(input([name(departureAirport)]))]),
                    tr([th('Пункт прилета'), td(input([name(arrivalAirport)]))]),
                    tr([th('Время отлета (часы)'), td(input([name(departureTime), type(number)]))]),
                    tr([th('Время прилета (часы)'), td(input([name(arrivalTime), type(number)]))]),
                    tr(td([colspan(2), align(right)], input([type=submit, value='Добавить'])))
                ] )
            ]
        )]
    ).

%Добавление новых данных в таблицу рейсов
add_flight(Request):-
    http_parameters(
        Request,
        [
            airline(Airline, []),
            number(Number, []),
            departureAirport(DepartureAirport, []),
            arrivalAirport(ArrivalAirport, []),
            departureTime(DepartureTime, [integer]),
            arrivalTime(ArrivalTime, [integer])
        ]
    ),
    insert_flight(Airline, Number, DepartureAirport, ArrivalAirport, DepartureTime, ArrivalTime),
    http_redirect(moved, '/', _Request).

%Cтраница с добавлением новых данных в таблицу тарифов
add_fares_page(_Request):-
    reply_html_page(
        title('Добавление тарифа'),
        [form(
            [action=location_by_id(add_fares), method(post)],
            [
                table([
                    tr([th('Название'), td(input([name(name)]))]),
                    tr([th('Стоимость'), td(input([name(price), type(number)]))]),
                    tr(td([colspan(2), align(right)], input([type=submit, value='Добавить'])))
                ] )
            ]
        )]
    ).

%Добавление новых данных в таблицу тарифов
add_fares(Request):-
    http_parameters(
        Request,
        [
            name(Name, []),
            price(Price, [integer])
        ]
    ),
    insert_fares(Name, Price),
    http_redirect(moved, '/', _Request).

%Cтраница с добавлением новых данных в таблицу промежуточных остановок
add_intermediateStops_page(_Request):-
    reply_html_page(
        title('Добавление промежуточного пункта'),
        [form(
            [action=location_by_id(add_intermediateStops), method(post)],
            [
                table([
                    tr([th('Аэропорт'), td(input([name(airport)]))]),
                    tr(td([colspan(2), align(right)], input([type=submit, value='Добавить'])))
                ] )
            ]
        )]
    ).

%Добавление новых данных в таблицу промежуточных остановок
add_intermediateStops(Request):-
    http_parameters(
        Request,
        [
            airport(Airport, [])
        ]
    ),
    insert_intermediateStops(Airport),
    http_redirect(moved, '/', _Request).

%Добавление новых данных в таблицу-связь рейсов и промежуточных пунктов
add_FHI_page(_Request):-
    reply_html_page(
        title('Добавление связи рейса и промежуточного пункта'),
        [form(
            [action=location_by_id(add_FHI), method(post)],
            [
                table([
                    tr([th('Код рейса'), td(input([name(flight_code), type(number)]))]),
                    tr([th('Код аэропорта'), td(input([name(intermediateStops_code), type(number)]))]),
                    tr(td([colspan(2), align(right)], input([type=submit, value='Добавить'])))
                ] )
            ]
        )]
    ).

%Добавление новых данных в таблицу-связь рейсов и промежуточных пунктов
add_FHI(Request):-
    http_parameters(
        Request,
        [
            flight_code(Flight_Code, [integer]),
            intermediateStops_code(IntermediateStops_Code, [integer])
        ]
    ),
    insert_flight_has_intermediatestops(Flight_Code, IntermediateStops_Code),
    http_redirect(moved, '/', _Request).

%Добавление новых данных в таблицу-связь рейсов и тарифов
add_FHF_page(_Request):-
    reply_html_page(
        title('Добавление связи рейса и тарифа'),
        [form(
            [action=location_by_id(add_FHF), method(post)],
            [
                table([
                    tr([th('Код тарифа'), td(input([name(fares_code), type(number)]))]),
                    tr([th('Код рейса'), td(input([name(flight_code), type(number)]))]),
                    tr(td([colspan(2), align(right)], input([type=submit, value='Добавить'])))
                ] )
            ]
        )]
    ).

%Добавление новых данных в таблицу-связь рейсов и тарифов
add_FHF(Request):-
    http_parameters(
        Request,
        [
            fares_code(Fares_Code, [integer]),
            flight_code(Flight_Code, [integer])
        ]
    ),
    insert_fares_has_flight(Fares_Code, Flight_Code),
    http_redirect(moved, '/', _Request).

%Обновление данных
update_flight_page(Request):-
    http_parameters(
        Request,
        [
            flight_code(Code, [integer])
        ]
    ),
    get_flight(Code, Codes, Airlines, Numbres, DepartureAirports, ArrivalAirports, DepartureTimes, ArrivalTimes),
    [Code|_] = Codes,
    [Airline|_] = Airlines,
    [Number|_] = Numbres,
    [DepartureAirport|_] = DepartureAirports,
    [ArrivalAirport|_] = ArrivalAirports,
    [DepartureTime|_] = DepartureTimes,
    [ArrivalTime|_] = ArrivalTimes,
    reply_html_page(
        title('Изменение ~w:', Code),
        [
            form(
                [action=location_by_id(update_flight), method(post)],
                [
                    div('Изменение рейса: ~w', Number),
                    table([
                        input([type=hidden, name="code", value=Code]),
                        tr([th('Авиакомпания'), td(input([name(airline), value(Airline)]))]),
                        tr([th('Номер рейса'), td(input([name(number), value(Number)]))]),
                        tr([th('Пункт отлета'), td(input([name(departureAirport), value(DepartureAirport)]))]),
                        tr([th('Пункт прилета'), td(input([name(arrivalAirport), value(ArrivalAirport)]))]),
                        tr([th('Время отлета (часы)'), td(input([name(departureTime), type(number), value(DepartureTime)]))]),
                        tr([th('Время прилета (часы)'), td(input([name(arrivalTime), type(number), value(ArrivalTime)]))]),
                        tr(td([colspan(2), align(right)], input([type=submit, value='Изменить'])))
                    ])

                ]
            )
        ]
    ).

update_flight(Request):-
    http_parameters(
        Request,
        [
            code(Code, [integer]),
            airline(Airline,[]),
            number(Number, []),
            departureAirport(DepartureAirport, []),
            arrivalAirport(ArrivalAirport, []),
            departureTime(DepartureTime, [integer]),
            arrivalTime(ArrivalTime, [integer])
        ]
    ),
    update_flight(Code, Airline, Number, DepartureAirport, ArrivalAirport, DepartureTime, ArrivalTime),
    http_redirect(moved, '/', _Request).

update_fares_page(Request):-
    http_parameters(
        Request,
        [
          fares_code(Code, [integer])
        ]
    ),
    get_fares(Code, Codes, Names, Prices),
    [Code|_] = Codes,
    [Name|_] = Names,
    [Price|_] = Prices,
    reply_html_page(
        title('Изменение тарифа ~w:', -Code),
        [
            form(
                [action=location_by_id(update_fares), method(post)],
                [
                    div('Изменение тарифа ~w' -Name),
                    table([
                        input([type=hidden, name="code", value=Code]),
                        tr([th('Название'), td(input([name(name), value(Name)]))]),
                        tr([th('Стоимость'), td(input([name(price), type(number), value(Price)]))]),
                        tr(td([colspan(2), align(right)], input([type=submit, value='Изменить'])))
                    ])

                ]
            )
        ]
    ).

update_fares(Request):-
    http_parameters(
        Request,
        [
            code(Code, [integer]),
            name(Name, []),
            price(Price, [integer])
        ]
    ),
    update_fares(Code, Name, Price),
    http_redirect(moved, '/', _Request).

update_intermediateStops_page(Request):-
   http_parameters(
        Request,
        [
            intermediatestops_code(Code, [integer])
        ]
    ),
   get_intermediateStops(Code, Codes, Airports),
   [Code|_] = Codes,
   [Airport|_] = Airports,
    reply_html_page(
        title('Изменение промежуточного пункта'),
        [
            form(
                [action=location_by_id(update_intermediateStops), method(post)],
                [
                    div('Изменение промежуточного пункта ~w' -Code),
                    table([
                        input([type=hidden, name="code", value=Code]),
                        tr([th('Аэропорт'), td(input([name(airport), value(Airport)]))]),
                        tr(td([colspan(2), align(right)], input([type=submit, value='Изменить'])))
                    ])

                ]
            )
        ]
    ).

update_intermediateStops(Request):-
    http_parameters(
        Request,
        [
            code(Code, [integer]),
            airport(Airport, [])
        ]
    ),
    update_intermediateStops(Code, Airport),
    http_redirect(moved, '/', _Request).


%Запрос 1
find_req_1(Request):-
    http_parameters(
        Request,
        [
            departureairport(DepartureAirport, []),
            arrivalairport(ArrivalAirport, [])
        ]
    ),
    req_1(DepartureAirport, ArrivalAirport, Airline),
    atomic_list_concat(Airline, ',', StrRes),
    reply_html_page(
        title('Запрос 1'),
        [
            h1('Найти авиакомпанию, у которой минимальная продолжительность полета по заданному маршруту'),
            div('Результат ~w' -StrRes),
            div('Пункт отлета ~w' -DepartureAirport),
            div('Пункт прилета ~w' -ArrivalAirport)
        ]
    ).

%Запрос 2
find_req_2(Request):-
    http_parameters(
        Request,
        [
            intermediatestop(IntermediateStop, [])
        ]
    ),
    req_2(IntermediateStop, Count),
    atomic_list_concat(Count, ';', StrRes),
    reply_html_page(
        title('Запрос 2'),
        [
            h1('Подсчитать число рейсов, совершающих промежуточную посадку в заданном пункте'),
            div('Аэропорт ~w' -IntermediateStop),
            div('Результат ~w' -StrRes)
        ]
    ).

%Запрос 3
find_req_3(Request):-
    http_parameters(
        Request, []
    ),
    req_3(Airlines),
    atomic_list_concat(Airlines, ';', StrRes),
    reply_html_page(
        title('Запрос 3'),
        [
            h1('Найти все авиакомпании, у которых есть билеты бизнес класса'),
            div('Результат ~w' -StrRes)
        ]
    ).

%Запрос 4
find_req_4(Request):-
    http_parameters(
        Request,
        [
            arrivalairport(ArrivalAirport, []),
            time(Time, [integer])
        ]
    ),
   req_4(ArrivalAirport, Time, Flight),
   atomic_list_concat(Flight, ',', StrRes),
   reply_html_page(
        title('Запрос 4'),
        [
            h1('Найти все рейсы, прилетающие в указанный пункт до заданного времени'),
            div('Результат ~w' -StrRes),
            div('Пункт прилета ~w' -ArrivalAirport),
            div('Время прилета (до) ~w' -Time)
        ]
    ).

%Запрос 5
find_req_5(Request):-
    http_parameters(
        Request,
        [
            departureairport(DepartureAirport, []),
            arrivalairport(ArrivalAirport, [])
        ]
    ),
   req_5(DepartureAirport, ArrivalAirport, Flight),
    atomic_list_concat(Flight, ';', StrRes),
    reply_html_page(
        title('Запрос 5'),
        [
            h1('Найти все рейсы, летающие по заданному маршруту'),
            div('Пункт отлета ~w' -DepartureAirport),
            div('Пункт прилета ~w' -ArrivalAirport),
            div('Результат ~w' -StrRes)
        ]
    ).
