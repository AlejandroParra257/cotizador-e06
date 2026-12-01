% Taller 6 - Unificacion paso a paso
% Verifica con:  swipl -g run_tests -t halt pruebas.plt

% requiere(Tipo, Documento): hechos del dominio
requiere(peligrosa, numero_un).
requiere(sobredimensionada, permiso).

% 1. mismo_puente(+E1, +E2): la misma variable P en la cabeza obliga
%    a que ambos puentes unifiquen con lo mismo.
mismo_puente(embarque(_, _, _, P, _), embarque(_, _, _, P, _)).

% 2. falta(+Embarque, -Doc): el tipo exige Doc y la lista no lo trae.
falta(embarque(_, _, Tipo, _, Documentos), Doc) :-
    requiere(Tipo, Doc),
    \+ member(Doc, Documentos).

% 3. aplica_descuento(+PesoKg, +Descuento): una clausula por criterio.
%    El criterio se decide en la cabeza, no en el cuerpo.
aplica_descuento(Peso, descuento(Umbral, _Pct, a_partir_de)) :-
    Peso >= Umbral.
aplica_descuento(Peso, descuento(Umbral, _Pct, mas_de)) :-
    Peso > Umbral.