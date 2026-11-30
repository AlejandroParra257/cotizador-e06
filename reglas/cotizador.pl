:- consult(variante).

% pct(Monto, Porcentaje, Resultado)
pct(Monto, P, R) :- R is (Monto * P + 50) // 100.

% aplica_descuento(Peso)
aplica_descuento(Peso) :- descuento(Umbral, _, a_partir_de), Peso >= Umbral.
aplica_descuento(Peso) :- descuento(Umbral, _, mas_de),      Peso > Umbral.

% monto_descuento(Peso, Bruto, Descuento)
monto_descuento(Peso, Bruto, D) :- aplica_descuento(Peso), !, descuento(_, P, _), pct(Bruto, P, D).
monto_descuento(_, _, 0).

% base_recargo_monto(Flete, Cuota, Base)
base_recargo_monto(Flete, _,     Flete) :- base_recargo(flete).
base_recargo_monto(Flete, Cuota, Base)  :- base_recargo(subtotal), Base is Flete + Cuota.

% rechazo(+Embarque, -Motivo)
rechazo(embarque(_, Peso, _, _, _, _, _), peso_invalido)      :- Peso =< 0.
rechazo(embarque(_, _, Dist, _, _, _, _), distancia_invalida) :- Dist =< 0.
rechazo(embarque(_, Peso, _, Tipo, _, _, _), excede_peso_maximo) :-
    Tipo \== sobredimensionada, peso_maximo(Max), Peso > Max.
rechazo(embarque(_, _, _, peligrosa,        _, none, _), falta_numero_un).
rechazo(embarque(_, _, _, sobredimensionada, _, _, none), falta_permiso).
rechazo(embarque(_, _, _, Tipo, _, _, _), tipo_desconocido)    :- \+ recargo(Tipo, _, _).
rechazo(embarque(_, _, _, _, Puente, _, _), puente_desconocido) :- \+ cuota_puente(Puente, _).

% calcular(+Embarque, -Cotizacion)
calcular(embarque(_, Peso, Dist, Tipo, Puente, _, _),
         cotizacion(Bruto, Desc, Flete, Cuota, Recargo, AjusteMinimo, Total)) :-
    tarifa_km(Tarifa),
    Bruto is Dist * Tarifa,
    monto_descuento(Peso, Bruto, Desc),
    Flete is Bruto - Desc,
    cuota_puente(Puente, Cuota),
    base_recargo_monto(Flete, Cuota, Base),
    recargo(Tipo, PctRec, Fija),
    pct(Base, PctRec, RecargoVar),
    Recargo is RecargoVar + Fija,
    SinMinimo is Flete + Cuota + Recargo,
    minimo(Min),
    Total is max(SinMinimo, Min),
    AjusteMinimo is Total - SinMinimo.

% cotizar(+Embarque, -Resultado)
cotizar(E, error(Id, Motivo)) :- E = embarque(Id, _, _, _, _, _, _), once(rechazo(E, Motivo)), !.
cotizar(E, ok(Id, C))         :- E = embarque(Id, _, _, _, _, _, _), \+ rechazo(E, _), calcular(E, C).

% cotizados(+Resultados, -N)
cotizados([], 0).
cotizados([ok(_, _) | R],    N) :- cotizados(R, N0), N is N0 + 1.
cotizados([error(_, _) | R], N) :- cotizados(R, N).

% rechazados(+Resultados, -Lista)
rechazados([], []).
rechazados([ok(_, _) | R],             L) :- rechazados(R, L).
rechazados([error(Id, M) | R], [Id-M | L]) :- rechazados(R, L).

% total_cotizados(+Resultados, -Total)
total_cotizados([], 0).
total_cotizados([ok(_, cotizacion(_, _, _, _, _, _, T)) | R], Total) :-
    total_cotizados(R, T0), Total is T0 + T.
total_cotizados([error(_, _) | R], Total) :- total_cotizados(R, Total).

% suma_puente(+Embarques, +Resultados, +Puente, -Suma)
suma_puente([], [], _, 0).
suma_puente([embarque(_, _, _, _, Puente, _, _) | Es],
            [ok(_, cotizacion(_, _, _, _, _, _, T)) | Rs],
            Puente, Suma) :- !,
    suma_puente(Es, Rs, Puente, S0),
    Suma is S0 + T.
suma_puente([_ | Es], [_ | Rs], Puente, Suma) :-
    suma_puente(Es, Rs, Puente, Suma).

% resumen(+Embarques, -Resumen)
resumen(Embarques, resumen(N, Rechazados, Total, PorPuente)) :-
    maplist(cotizar, Embarques, Resultados),
    cotizados(Resultados, N),
    rechazados(Resultados, Rechazados),
    total_cotizados(Resultados, Total),
    findall(P-S, (cuota_puente(P, _), suma_puente(Embarques, Resultados, P, S)), PorPuente).