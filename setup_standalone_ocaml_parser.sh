#!/bin/bash
# setup_standalone_ocaml_parser.sh
# This script isolates the Clang AST parser from Infer into a standalone project.

set -e

REPO_ROOT="$(pwd)"
TARGET_DIR="${REPO_ROOT}/standalone_ocaml_parser"
mkdir -p "${TARGET_DIR}"

echo "1. Extracting ATD definitions from ASTExporter.h..."
python3 facebook-clang-plugins/libtooling/atdlib/extract_atd_from_cpp.py \
    facebook-clang-plugins/libtooling/ASTExporter.h > "${TARGET_DIR}/clang_ast.atd"

echo "2. Copying OCaml helper modules..."
# These are the manually written parts of the Infer Clang parser
cp facebook-clang-plugins/clang-ocaml/clang_ast_types.ml "${TARGET_DIR}/"
cp facebook-clang-plugins/clang-ocaml/clang_ast_visit.ml "${TARGET_DIR}/"
cp facebook-clang-plugins/clang-ocaml/utils.ml "${TARGET_DIR}/"
cp facebook-clang-plugins/clang-ocaml/utils.mli "${TARGET_DIR}/"
cp facebook-clang-plugins/clang-ocaml/yojson_utils.ml "${TARGET_DIR}/"
cp facebook-clang-plugins/clang-ocaml/yojson_utils.mli "${TARGET_DIR}/"

echo "3. Creating dune project file..."
cat <<EOF > "${TARGET_DIR}/dune"
(library
 (name ClangAstParser)
 (public_name clang_ast_parser)
 (libraries atdgen-runtime yojson camlzip)
 (preprocess (pps ppx_deriving.std)))

; Rules to generate OCaml from ATD
(rule
 (targets clang_ast_t.ml clang_ast_t.mli)
 (deps clang_ast.atd)
 (action (run atdgen -t %{deps})))

(rule
 (targets clang_ast_j.ml clang_ast_j.mli)
 (deps clang_ast.atd)
 (action (run atdgen -j -j-std %{deps})))
EOF

echo "4. Creating sample analyzer.ml..."
cat <<EOF > "${TARGET_DIR}/analyzer.ml"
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
EOF

echo ""
echo "Standalone project created in: ${TARGET_DIR}"
echo "To build it, ensure you have opam packages installed:"
echo "  opam install atdgen yojson camlzip ppx_deriving"
echo "Then run: cd standalone_ocaml_parser && dune build"
