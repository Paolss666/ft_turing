let print_error (message : string) : unit =
  prerr_endline ("Error: " ^ message)

let bind_result (value : ('a, string) result) (f : 'a -> ('b, string) result) :
    ('b, string) result =
  match value with
  | Ok x -> f x
  | Error e -> Error e

let run_program (json_file : string) (input : string) : int =
  let execution_result : (Types.machine * Simulate.step list * Simulate.run_result, string) result
      =
    bind_result (Json_loader.load_machine_from_file json_file) (fun machine ->
        bind_result (Validate.validate_machine machine) (fun () ->
            bind_result (Validate.validate_input machine input) (fun () ->
                bind_result (Simulate.run ~machine ~input) (fun (steps, result_value) ->
                    Ok (machine, steps, result_value)))))
  in
  match execution_result with
  | Error e ->
      print_error e;
      1
  | Ok (machine, steps, result_value) ->
      Cli.print_machine machine;
      Cli.print_steps steps;
      Cli.print_result result_value;
      (match result_value with
      | Simulate.Halted _ -> 0
      | Simulate.Blocked _ -> 1)

let () =
  try
    let argv : string array = Sys.argv in
    let code : int =
      if Array.length argv = 2 && (argv.(1) = "-h" || argv.(1) = "--help") then (
        Cli.usage ();
        0)
      else if Array.length argv = 3 then
        run_program argv.(1) argv.(2)
      else (
        Cli.usage ();
        1)
    in
    exit code
  with
  | Failure message ->
      print_error message;
      exit 1
  | Sys_error message ->
      print_error message;
      exit 1
  | Yojson.Json_error message ->
      print_error ("invalid JSON: " ^ message);
      exit 1
