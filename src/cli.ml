let action_to_string (action : Types.action) : string =
  match action with
  | Types.Left -> "LEFT"
  | Types.Right -> "RIGHT"

let usage () : unit =
  print_endline "usage: ft_turing [-h] jsonfile input";
  print_endline "positional arguments:";
  print_endline "  jsonfile    json description of the machine";
  print_endline "  input       input of the machine";
  print_endline "optional arguments:";
  print_endline "  -h, --help  show this help message and exit"

let join_with_comma (items : string list) : string =
  String.concat ", " items

let transition_to_string (from_state : string) (transition : Types.transition) : string =
  "(" ^ from_state ^ ", " ^ transition.read ^ ") -> (" ^ transition.to_state ^ ", "
  ^ transition.write ^ ", " ^ action_to_string transition.action ^ ")"

let print_machine (machine : Types.machine) : unit =
  let stars : string = String.make 80 '*' in
  print_endline stars;
  print_endline machine.name;
  print_endline stars;
  print_endline ("Alphabet: [ " ^ join_with_comma machine.alphabet ^ " ]");
  print_endline ("States : [ " ^ join_with_comma machine.states ^ " ]");
  print_endline ("Initial : " ^ machine.initial);
  print_endline ("Finals : [ " ^ join_with_comma machine.finals ^ " ]");
  List.iter
    (fun (state_name, transitions) ->
      List.iter
        (fun transition -> print_endline (transition_to_string state_name transition))
        transitions)
    machine.transitions;
  print_endline stars

let print_step (step : Simulate.step) : unit =
  let tape_text : string = Tape.render step.before_tape in
  let transition_text : string = transition_to_string step.before_state step.applied in
  print_endline (tape_text ^ " " ^ transition_text)

let print_steps (steps : Simulate.step list) : unit =
  List.iter print_step steps

let print_result (result_value : Simulate.run_result) : unit =
  match result_value with
  | Simulate.Halted (_tape, state_name) ->
      print_endline ("Machine halted in final state: " ^ state_name)
  | Simulate.Blocked (_tape, state_name, symbol) ->
      print_endline
        ("Machine blocked in state '" ^ state_name ^ "' while reading symbol '" ^ symbol ^ "'")
