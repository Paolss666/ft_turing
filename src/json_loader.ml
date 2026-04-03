open Yojson.Safe

type json = Yojson.Safe.t

let error (message : string) : ('a, string) result =
  Error message

let ok (value : 'a) : ('a, string) result =
  Ok value

let bind (value : ('a, string) result) (f : 'a -> ('b, string) result) : ('b, string) result =
  match value with
  | Ok x -> f x
  | Error e -> Error e

let ( >>= ) = bind

let get_assoc (value : json) : ((string * json) list, string) result =
  match value with
  | `Assoc fields -> ok fields
  | _ -> error "machine description must be a JSON object"

let find_field (fields : (string * json) list) (name : string) : (json, string) result =
  match List.assoc_opt name fields with
  | Some value -> ok value
  | None -> error ("missing field: " ^ name)

let get_string (value : json) (field_name : string) : (string, string) result =
  match value with
  | `String s -> ok s
  | _ -> error ("field '" ^ field_name ^ "' must be a string")

let get_list (value : json) (field_name : string) : (json list, string) result =
  match value with
  | `List values -> ok values
  | _ -> error ("field '" ^ field_name ^ "' must be a list")

let parse_string_list (value : json) (field_name : string) : (string list, string) result =
  get_list value field_name >>= fun values ->
  List.fold_right
    (fun item acc ->
      acc >>= fun parsed_tail ->
      get_string item field_name >>= fun s -> ok (s :: parsed_tail))
    values (ok [])

let parse_action (value : json) : (Types.action, string) result =
  get_string value "action" >>= fun action_text ->
  if action_text = "LEFT" then
    ok Types.Left
  else if action_text = "RIGHT" then
    ok Types.Right
  else
    error "transition action must be LEFT or RIGHT"

let get_required_string
    (fields : (string * json) list)
    (field_name : string) : (string, string) result =
  find_field fields field_name >>= fun value -> get_string value field_name

let parse_transition (value : json) : (Types.transition, string) result =
  get_assoc value >>= fun fields ->
  get_required_string fields "read" >>= fun read_symbol ->
  get_required_string fields "to_state" >>= fun to_state_name ->
  get_required_string fields "write" >>= fun write_symbol ->
  find_field fields "action" >>= fun action_json ->
  parse_action action_json >>= fun action_value ->
  let transition_value : Types.transition =
    {
      read = read_symbol;
      to_state = to_state_name;
      write = write_symbol;
      action = action_value;
    }
  in
  ok transition_value

let parse_transition_list (value : json) : (Types.transition list, string) result =
  match value with
  | `List values ->
      List.fold_right
        (fun item acc ->
          acc >>= fun parsed_tail ->
          parse_transition item >>= fun parsed_item -> ok (parsed_item :: parsed_tail))
        values (ok [])
  | _ -> error "transitions for one state must be a list"

let parse_transitions (value : json) :
    ((Types.state * Types.transition list) list, string) result =
  match value with
  | `Assoc fields ->
      List.fold_right
        (fun (state_name, state_transitions) acc ->
          acc >>= fun parsed_tail ->
          parse_transition_list state_transitions >>= fun parsed_transitions ->
          ok ((state_name, parsed_transitions) :: parsed_tail))
        fields (ok [])
  | _ -> error "field 'transitions' must be an object"

let get_required_json
    (fields : (string * json) list)
    (field_name : string) : (json, string) result =
  find_field fields field_name

let parse_machine (value : json) : (Types.machine, string) result =
  get_assoc value >>= fun fields ->
  get_required_string fields "name" >>= fun machine_name ->
  get_required_json fields "alphabet" >>= fun alphabet_json ->
  get_required_string fields "blank" >>= fun blank_symbol ->
  get_required_json fields "states" >>= fun states_json ->
  get_required_string fields "initial" >>= fun initial_state ->
  get_required_json fields "finals" >>= fun finals_json ->
  get_required_json fields "transitions" >>= fun transitions_json ->
  parse_string_list alphabet_json "alphabet" >>= fun alphabet_symbols ->
  parse_string_list states_json "states" >>= fun states_list ->
  parse_string_list finals_json "finals" >>= fun finals_list ->
  parse_transitions transitions_json >>= fun transitions_list ->
  let machine_value : Types.machine =
    {
      name = machine_name;
      alphabet = alphabet_symbols;
      blank = blank_symbol;
      states = states_list;
      initial = initial_state;
      finals = finals_list;
      transitions = transitions_list;
    }
  in
  ok machine_value

let load_machine_from_file (path : string) : (Types.machine, string) result =
  try
    let json_value : json = Yojson.Safe.from_file path in
    parse_machine json_value
  with
  | Sys_error message -> Error ("cannot read file: " ^ message)
  | Yojson.Json_error message -> Error ("invalid JSON: " ^ message)
