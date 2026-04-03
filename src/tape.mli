type tape

val of_input : blank:Types.symbol -> string -> tape

val read : tape -> Types.symbol

val write : tape -> Types.symbol -> tape

val move_left : blank:Types.symbol -> tape -> tape

val move_right : blank:Types.symbol -> tape -> tape

val render : tape -> string
