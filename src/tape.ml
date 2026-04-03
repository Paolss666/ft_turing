type tape = {
  left : Types.symbol list;
  current : Types.symbol;
  right : Types.symbol list;
}

let string_to_symbols (input : string) : Types.symbol list =
  List.init (String.length input) (fun index -> String.make 1 input.[index])

let of_input ~(blank : Types.symbol) (input : string) : tape =
  let symbols : Types.symbol list = string_to_symbols input in
  match symbols with
  | [] -> { left = []; current = blank; right = [] }
  | head :: tail -> { left = []; current = head; right = tail }

let read (t : tape) : Types.symbol =
  t.current

let write (t : tape) (symbol : Types.symbol) : tape =
  { t with current = symbol }

let move_left ~(blank : Types.symbol) (t : tape) : tape =
  match t.left with
  | head :: tail -> { left = tail; current = head; right = t.current :: t.right }
  | [] -> { left = []; current = blank; right = t.current :: t.right }

let move_right ~(blank : Types.symbol) (t : tape) : tape =
  match t.right with
  | head :: tail -> { left = t.current :: t.left; current = head; right = tail }
  | [] -> { left = t.current :: t.left; current = blank; right = [] }

let render (t : tape) : string =
  let left_part : string = String.concat "" (List.rev t.left) in
  let right_padding : string list = List.init 16 (fun _ -> ".") in
  let right_with_padding : string = String.concat "" (t.right @ right_padding) in
  "[" ^ left_part ^ "<" ^ t.current ^ ">" ^ right_with_padding ^ "]"
