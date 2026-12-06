typedef enum { typeCon, typeId, typeOpr } nodeEnum;

/* constants */
typedef struct {
 int value; /* value of constant */
} conNodeType;

/* identifiers */
typedef struct {
char* i; /* subscript to sym array */
} idNodeType;
/* operators */
typedef struct {
 int oper; /* operator */
 int nops; /* number of operands */
 struct nodeTypeTag **op; /* operands */
} oprNodeType;
typedef struct nodeTypeTag {
 nodeEnum type; /* type of node */
 union {
 conNodeType con; /* constants */
 idNodeType id; /* identifiers */
 oprNodeType opr; /* operators */
 };
} nodeType;
typedef struct dataType {
    char *id_name;
    int value;
} symtab;
typedef struct stl{
    int sym_tab_itr;
    symtab sym_tab[20];
} symtab_lst;
typedef struct func {
    char* func_name;
    int num_parem;
    char* parem_list[10];
    nodeType *root;
} functab;