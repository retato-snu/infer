import json
import sys

def visit_node(node, level=0):
    kind = node.get("kind", "Unknown")
    
    # Example logic: extract function declarations and variable declarations
    if kind == "FunctionDecl":
        name = node.get("name", "<anonymous>")
        print(f"{'  ' * level}[Function] {name}")
    elif kind == "VarDecl":
        name = node.get("name", "<anonymous>")
        type_info = node.get("type", {}).get("qualType", "unknown type")
        print(f"{'  ' * level}[Variable] {name} ({type_info})")
    elif kind == "BinaryOperator":
        opcode = node.get("opcode", "?")
        print(f"{'  ' * level}[BinaryOp] {opcode}")
        
    # Recurse into children
    for child in node.get("inner", []):
        visit_node(child, level + 1)

def main():
    if len(sys.argv) < 2:
        print("Usage: python parse_clang_ast.py <ast_file.json>")
        sys.exit(1)
        
    with open(sys.argv[1], 'r') as f:
        ast = json.load(f)
        
    print(f"Parsing AST from: {sys.argv[1]}\n")
    visit_node(ast)

if __name__ == "__main__":
    main()
