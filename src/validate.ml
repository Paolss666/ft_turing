let ok (value : 'a) : ('a, string) result =
  Ok value

let error (message : string) : ('a, string) result =
  Error message

let has_duplicates (items : string list) : bool =
  List.length items <> List.length (List.sort_uniq String.compare items)

let all_symbols_length_one (symbols : string list) : bool =
  List.for_all (fun symbol -> String.length symbol = 1) symbols

let ensure_all_in
    (items : string list)
    (container : string list)
    (message_prefix : string) : (unit, string) result =
  match List.find_opt (fun item -> not (List.mem item container)) items with
  | None -> ok ()
  | Some bad_item -> error (message_prefix ^ bad_item)

let validate_transition
    (transition : Types.transition)
    (alphabet : string list)
    (states : string list) : (unit, string) result =
  if String.length transition.read <> 1 then
    error "transition read symbol must be length 1"
  else if String.length transition.write <> 1 then
    error "transition write symbol must be length 1"
  else if not (List.mem transition.read alphabet) then
    error ("transition read symbol not in alphabet: " ^ transition.read)
  else if not (List.mem transition.write alphabet) then
    error ("transition write symbol not in alphabet: " ^ transition.write)
  else if not (List.mem transition.to_state states) then
    error ("transition target state not in states: " ^ transition.to_state)
  else
    ok ()

let validate_transitions_for_state
    (state_name : string)
    (transitions : Types.transition list)
    (alphabet : string list)
    (states : string list) : (unit, string) result =
  let read_symbols : string list =
    List.map (fun (transition : Types.transition) -> transition.read) transitions
  in
  if has_duplicates read_symbols then
    error ("duplicate transition read symbol in state: " ^ state_name)
  else
    List.fold_left
      (fun acc transition ->
        match acc with
        | Error _ -> acc
        | Ok () -> validate_transition transition alphabet states)
      (ok ()) transitions

let validate_transition_map
    (transition_map : (string * Types.transition list) list)
    (alphabet : string list)
    (states : string list) : (unit, string) result =
  List.fold_left
    (fun acc (state_name, transitions) ->
      match acc with
      | Error _ -> acc
      | Ok () ->
          if not (List.mem state_name states) then
            error ("transition state not declared in states: " ^ state_name)
          else
            validate_transitions_for_state state_name transitions alphabet states)
    (ok ()) transition_map

let validate_machine (machine : Types.machine) : (unit, string) result =
  if machine.name = "" then
    error "field 'name' must not be empty"
  else if machine.alphabet = [] then
    error "field 'alphabet' must not be empty"
  else if not (all_symbols_length_one machine.alphabet) then
    error "alphabet symbols must all have length 1"
  else if has_duplicates machine.alphabet then
    error "alphabet must not contain duplicate symbols"
  else if String.length machine.blank <> 1 then
    error "blank must have length 1"
  else if not (List.mem machine.blank machine.alphabet) then
    error "blank must be part of alphabet"
  else if machine.states = [] then
    error "field 'states' must not be empty"
  else if has_duplicates machine.states then
    error "states must not contain duplicates"
  else if not (List.mem machine.initial machine.states) then
    error "initial state must be part of states"
  else
    (match ensure_all_in machine.finals machine.states "final state not declared in states: " with
    | Error e -> Error e
    | Ok () -> validate_transition_map machine.transitions machine.alphabet machine.states)

let char_to_symbol (c : char) : string =
  String.make 1 c

let rec validate_input_chars
    (machine : Types.machine)
    (input : string)
    (index : int) : (unit, string) result =
  if index >= String.length input then
    ok ()
  else
    let symbol : string = char_to_symbol input.[index] in
    if symbol = machine.blank then
      error "input must not contain blank symbol"
    else if not (List.mem symbol machine.alphabet) then
      error ("input contains symbol not in alphabet: " ^ symbol)
    else
      validate_input_chars machine input (index + 1)

let validate_input (machine : Types.machine) (input : string) : (unit, string) result =
  validate_input_chars machine input 0
