
%{
	#include <stdbool.h>
    #include<stdio.h>
    #include<string.h>
    #include<stdlib.h>
    #include<ctype.h>
	#include <stdarg.h>
	#include "includer.h"
    int yywrap();
	int search_func(char *);
	void add_func(char *, nodeType *);
    int search(char *);
	nodeType *opr(int oper, int nops, ...);
	nodeType *id(char* i);
	nodeType *con(int value);
	void freeNode(nodeType *p);
	int execute(nodeType *p);
	int yylex(void);
	void yyerror(char *s);
    extern int countn; 

	 
	int symtab_list_itr=0;
	symtab_lst symtab_list[100];

	// no of func definitions
	int func_count=0;	
	// all func parameters 
	char* func_parem_temp[10];
	int func_parem_temp_itr=0;
	// storing info about all defined functions like name, parameters, parsetree of the func body (used for execution of func calls)
	functab func_table[100];
	int args_count=0;
%}

%union {
 float iValue; /* integer value */
 char* name; /* id_name */
 nodeType *nPtr; /* node pointer */
};

%token CLASSEND DATAEND ARROW SUBTRACT PRINT LOOP TILL INCASE LE GE EQ NE GT LT ADD MODULO MULTIPLY DIVIDE YIELD LEFT_BRACE RIGHT_BRACE EQUAL MAIN INC DEC INCRE DECRE MULE DULE ALGO HEAD START END LEFT_MAIN RIGHT_MAIN NEW CLASS
%type <nPtr> return main body_list statement program initialize incr for_loop if_cond stmt output whiley func param_list init value expression condition body func_list fcall args_list start end class_list class_body datavar class_func class objcre objcopy
%token <iValue> NUM 
%token <name> ID 
%left GE LE EQ NE GT LT  
%left ADD SUBTRACT 
%left MULTIPLY DIVIDE MODULO
%nonassoc IFX  
%nonassoc OTHERWISE 
%nonassoc UMINUS 
%%

program: start class_list CLASSEND func_list main end
| start main end
;

start: START { $$ = opr(START, 0); }
;

class_list: class_list class
| class
;

class_body: datavar DATAEND class_func
;

datavar: datavar stmt
| stmt
| //null
; 

class_func: class_func func
| func
| //null
;

class: CLASS ID '{' class_body '}'
;

end: END { $$ = opr(END, 0); }
;

main: MAIN LEFT_MAIN body_list return RIGHT_MAIN {
		execute($3); freeNode($3);	
}
;

func_list : func func_list  
| func 
| 
;

func: ALGO ID '(' param_list ')' LEFT_MAIN body_list return RIGHT_MAIN {
	$$ = opr(HEAD, 2, $7, $8);
	add_func($2, $$);
}
;

return: YIELD expression {   
	$$ = opr(YIELD, 1, $2); 
}

param_list: param_list ID{
	func_parem_temp[func_parem_temp_itr]= $2;
	func_parem_temp_itr++;
}
| ID {
	func_parem_temp[func_parem_temp_itr]= $1;
	func_parem_temp_itr++;	
}
;

body_list : body_list body {
	$$ = opr(HEAD, 2, $1, $2); 
}
|body{$$=$1;}
;

body: for_loop {$$ = $1;}
| if_cond {$$ = $1;}
| stmt {$$ = $1;}
| output {$$ = $1;}
| whiley {$$ = $1;}
;

for_loop : LOOP '[' statement ':' condition ':' statement ']' LEFT_BRACE body_list RIGHT_BRACE{	
	$$ = opr(LOOP, 4, $3, $5, $7, $10);
}
;

whiley : TILL '[' condition ']' LEFT_BRACE body_list RIGHT_BRACE {
	$$ = opr(TILL, 2, $3, $6); 
}
;

if_cond : INCASE '[' condition ']' LEFT_BRACE body_list RIGHT_BRACE %prec IFX {
	$$ = opr(INCASE, 2, $3, $6);
}
| INCASE '[' condition ']' LEFT_BRACE body_list RIGHT_BRACE OTHERWISE LEFT_BRACE body_list RIGHT_BRACE { 
	$$ = opr(INCASE, 3, $3, $6, $10);
}
;

stmt : statement { 
	$$ = $1;
}
;

output : PRINT '[' expression ']' {
	$$ = opr(PRINT, 1, $3);
}
;

expression:  value { $$ = $1; }
| SUBTRACT expression %prec UMINUS { $$ = opr(UMINUS, 1, $2); }
| expression ADD expression { $$ = opr('+', 2, $1, $3); }
| expression SUBTRACT expression { $$ = opr('-', 2, $1, $3);}
| expression MULTIPLY expression { $$ = opr('*', 2, $1, $3);}
| expression DIVIDE expression { $$ = opr('/', 2, $1, $3);}
| expression MODULO expression { $$ = opr('%', 2, $1, $3);}
| ID INCRE expression  { $$ = opr(INCRE, 2, id($1), $3);}
| ID DECRE expression  { $$ = opr(DECRE, 2, id($1), $3);}
| ID MULE expression  { $$ = opr(MULE, 2, id($1), $3);}
| ID DULE expression  { $$ = opr(DULE, 2, id($1), $3);} 
| '(' expression ')' { $$ = $2;}  
| fcall { $$ = $1; }  
;

condition: expression LT expression {$$ = opr(LT, 2, $1, $3); }
| expression GT expression { $$ = opr(GT, 2, $1, $3);}
| expression LE expression { $$ = opr(LE, 2, $1, $3);}
| expression GE expression { $$ = opr(GE, 2, $1, $3);}
| expression EQ expression { $$ = opr(EQ, 2, $1, $3);}
| expression NE expression { $$ = opr(NE, 2, $1, $3);}
| { }
;

statement: initialize {$$ = $1;}
| incr {$$ = $1;}
| fcall {$$ = $1;} 
| objcre 
| objcopy 
;


objcre: ID '=' ID '(' ')'
;

objcopy: ID '.' initialize
;

initialize : ID init {
	$$ = opr('=', 2, id($1), $2);
}
;

init: EQUAL expression  { 
	 $$ = $2;
}
;

incr : ID INC { 
	$$= opr(INC,1,id($1)); 
}
| ID DEC {  
	$$ = opr(DEC,1,id($1));
}

value: NUM {  
	 $$ = con($1);
}
| ID '.' ID { $$= id($3); }
| ID {
	$$ = id($1);	
}
;

fcall : ID '(' { args_count=0;} args_list ')' {
	$$ = opr(ARROW, 2, id($1), $4);
}
;

args_list : expression ',' args_list {	
	args_count++;
	$$ = opr(HEAD, 2, $1, $3); 
}
| expression { args_count++; $$ = $1;} 
| {$$=NULL;}
%%

int main() {
    yyparse();
	return 0;
}

int search(char *type) {
	int i;
	for(i=0;i<symtab_list[symtab_list_itr].sym_tab_itr ;i++) {
		if(strcmp(symtab_list[symtab_list_itr].sym_tab[i].id_name, strdup(type))==0) {
			return i;
		}
	}
	return -1;
}

void add_func(char* func_name, nodeType *root){	
    int q=search_func(func_name);
	if(q==-1) {
			func_table[func_count].func_name=strdup(func_name);
			func_table[func_count].num_parem= func_parem_temp_itr;
			for(int i=0; i<func_parem_temp_itr; i++){
				func_table[func_count].parem_list[i]= func_parem_temp[i];
			}
			func_parem_temp_itr=0;

			func_table[func_count].root= root;
			func_count++;
    }		
}

int search_func(char *type) {
	int i;
	for(i=0;i<func_count;i++) {
		if(strcmp(func_table[i].func_name, strdup(type))==0) { 
			return i;
		}
	}
	return -1;
}

#define SIZEOF_NODETYPE ((char *)&p->con - (char *)p)
nodeType *con(int value) {
    nodeType *p;
    if ((p = malloc(sizeof(nodeType))) == NULL) yyerror("out of memory");
    p->type = typeCon;
    p->con.value = value;
    return p;
}
nodeType *id(char* i) { 
    nodeType *p;
    if ((p = malloc(sizeof(nodeType))) == NULL)  yyerror("out of memory");
    p->type = typeId;
    p->id.i = strdup(i);
    return p; 
} 
nodeType *opr(int oper, int nops, ...) {
    va_list ap; 
    nodeType *p;
    int i; 
    if ((p = malloc(sizeof(nodeType))) == NULL)  yyerror("out of memory");
    if ((p->opr.op = malloc(nops * sizeof(nodeType))) == NULL) yyerror("out of memory");
    p->type = typeOpr;
    p->opr.oper = oper;
    p->opr.nops = nops;
    va_start(ap, nops);
    for (i = 0; i < nops; i++) p->opr.op[i] = va_arg(ap, nodeType*);
    va_end(ap);
    return p;
} 
void freeNode(nodeType *p) {
    int i;
    if (!p) return;
    if (p->type == typeOpr) {
        for (i = 0; i < p->opr.nops; i++)
            freeNode(p->opr.op[i]);
        free(p->opr.op);
    }
    free (p);
} 

void yyerror(char* msg) { 
		printf( "%s in line no: %d\n", msg, countn);
} 