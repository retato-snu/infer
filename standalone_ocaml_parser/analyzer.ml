open Clang_ast_t
open Clang_ast_j

let visit_decl decl =
  match decl with
  | FunctionDecl (di, ni, _, _) ->
      Printf.printf "Found function: %s at %s\n" 
        ni.ni_name (match di.di_source_range with (l1, _) -> 
          match l1.sl_file with Some f -> f | None -> "unknown")
  | _ -> ()

let () =
  let json_file = "test_ast.json" in
  if Sys.file_exists json_file then
    let ast = Atdgen_runtime.Util.Json.from_file read_decl json_file in
    visit_decl ast
  else
    Printf.printf "Run 'clang -Xclang -ast-dump=json -c test.c > test_ast.json' first!\n"
