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

val run :
  machine:Types.machine -> input:string -> (step list * run_result, string) result
