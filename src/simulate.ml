type step = {
  before_state : Types.state;
  read_symbol : Types.symbol;
  applied : Types.transition;
  before_tape : Tape.tape;
  after_tape : Tape.tape;
}

type run_result =
  | Halted of Tape.tape * Types.state
  | Blocked of Tape.tape * Types.state * Types.symbol

let is_final_state (state_name : Types.state) (finals : Types.state list) : bool =
  List.mem state_name finals

let find_state_transitions
    (state_name : Types.state)
    (all_transitions : (Types.state * Types.transition list) list) :
    Types.transition list option =
  List.assoc_opt state_name all_transitions

let find_transition_for_symbol
    (symbol : Types.symbol)
    (transitions : Types.transition list) : Types.transition option =
  List.find_opt (fun (transition : Types.transition) -> transition.read = symbol) transitions

let apply_transition_to_tape
    (blank : Types.symbol)
    (tape : Tape.tape)
    (transition : Types.transition) : Tape.tape =
  let written_tape : Tape.tape = Tape.write tape transition.write in
  match transition.action with
  | Types.Left -> Tape.move_left ~blank written_tape
  | Types.Right -> Tape.move_right ~blank written_tape

let blocked_result
    (steps_reversed : step list)
    (current_tape : Tape.tape)
    (current_state : Types.state)
    (symbol_under_head : Types.symbol) : (step list * run_result, string) result =
  Ok (List.rev steps_reversed, Blocked (current_tape, current_state, symbol_under_head))

let rec run_loop
    (machine : Types.machine)
    (current_state : Types.state)
    (current_tape : Tape.tape)
    (steps_reversed : step list) : (step list * run_result, string) result =
  if is_final_state current_state machine.finals then
    Ok (List.rev steps_reversed, Halted (current_tape, current_state))
  else
    let symbol_under_head : Types.symbol = Tape.read current_tape in
    match find_state_transitions current_state machine.transitions with
    | None -> blocked_result steps_reversed current_tape current_state symbol_under_head
    | Some transitions_for_state ->
        (match find_transition_for_symbol symbol_under_head transitions_for_state with
        | None -> blocked_result steps_reversed current_tape current_state symbol_under_head
        | Some chosen_transition ->
            let next_tape : Tape.tape =
              apply_transition_to_tape machine.blank current_tape chosen_transition
            in
            let new_step : step =
              {
                before_state = current_state;
                read_symbol = symbol_under_head;
                applied = chosen_transition;
                before_tape = current_tape;
                after_tape = next_tape;
              }
            in
            run_loop machine chosen_transition.to_state next_tape (new_step :: steps_reversed))

let run ~machine:(machine : Types.machine) ~input:(input : string) :
    (step list * run_result, string) result =
  let start_tape : Tape.tape = Tape.of_input ~blank:machine.blank input in
  run_loop machine machine.initial start_tape []
