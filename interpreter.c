#include <stdio.h>
#include<string.h>
#include <stdbool.h>
#include "includer.h"
#include "parser.tab.h"
bool is_return=false;
extern void freeNode(nodeType *p);
extern int search(char *); 
void add_node(char *);
int execute(nodeType *p);
void ex_func(nodeType *p);

extern int symtab_list_itr;
extern symtab_lst symtab_list[10];

extern int func_count;
int func_args[10];
int func_args_itr;	
extern functab func_table[10];

extern int countn;
void add_node(char* name) {  
    int q=search(name);
	if(q==-1) {
			symtab_list[symtab_list_itr].sym_tab[symtab_list[symtab_list_itr].sym_tab_itr].id_name=strdup(name);
            symtab_list[symtab_list_itr].sym_tab[symtab_list[symtab_list_itr].sym_tab_itr].value= 0;
			symtab_list[symtab_list_itr].sym_tab_itr++;
    }
} 
void ex_func(nodeType *p){
    if (!p) return ;
    switch(p->type) {
        case typeCon: 
            func_args[func_args_itr]= p->con.value; func_args_itr++; return;    
        case typeId:
            func_args[func_args_itr]= symtab_list[symtab_list_itr].sym_tab[search(p->id.i)].value; func_args_itr++; return;
        case typeOpr:
            switch(p->opr.oper) { 
                case ';':  ex_func(p->opr.op[0]); ex_func(p->opr.op[1]);  return; 
                case UMINUS:  func_args[func_args_itr]= -execute(p->opr.op[0]); func_args_itr++; return; 
                case '+':  func_args[func_args_itr]= execute(p->opr.op[0]) + execute(p->opr.op[1]);func_args_itr++; return;
                case '-':  func_args[func_args_itr]=execute(p->opr.op[0]) - execute(p->opr.op[1]); func_args_itr++;return;
                case '*':   func_args[func_args_itr]=execute(p->opr.op[0]) * execute(p->opr.op[1]);func_args_itr++;return;
                case '/':   func_args[func_args_itr]=execute(p->opr.op[0]) / execute(p->opr.op[1]);func_args_itr++;return;
                case '%':   func_args[func_args_itr]=execute(p->opr.op[0]) % execute(p->opr.op[1]);func_args_itr++;return;
            }
    }
}
int z;
int execute(nodeType *p){
    if (!p) return 0;
    switch(p->type) {
        case typeCon: 
            return p->con.value;
        case typeId: 
            add_node(p->id.i);
            return symtab_list[symtab_list_itr].sym_tab[search(p->id.i)].value; 
        case typeOpr:
            switch(p->opr.oper) { 
                case LOOP: 
                    execute(p->opr.op[0]);
                    while (execute(p->opr.op[1])){
                        execute(p->opr.op[3]);
                        execute(p->opr.op[2]);
                    }
                    return 0;
                case TILL: while(execute(p->opr.op[0])){ 
                        execute(p->opr.op[1]);
                 } return 0;
                case INCASE: if (execute(p->opr.op[0])) {
                            execute(p->opr.op[1]);
                        }else if (p->opr.nops > 2) {
                            execute(p->opr.op[2]);                          
                        }return 0;
                case PRINT: printf("%d\n", execute(p->opr.op[0])); return 0;
                case START: return 0;
                case END: return 0;
                case HEAD: 
                    execute(p->opr.op[0]);
                    return execute(p->opr.op[1]);
                case '=': execute(p->opr.op[0]); return symtab_list[symtab_list_itr].sym_tab[search(p->opr.op[0]->id.i)].value = execute(p->opr.op[1]); 
                case '+': return execute(p->opr.op[0]) + execute(p->opr.op[1]);
                case '-': return execute(p->opr.op[0]) - execute(p->opr.op[1]);
                case '*': return execute(p->opr.op[0]) * execute(p->opr.op[1]);
                case '/': return execute(p->opr.op[0]) / execute(p->opr.op[1]);
                case '%': return execute(p->opr.op[0]) % execute(p->opr.op[1]);
                case UMINUS: return -execute(p->opr.op[0]);
                case LT: return execute(p->opr.op[0]) < execute(p->opr.op[1]);
                case GT: return execute(p->opr.op[0]) > execute(p->opr.op[1]);
                case GE: return execute(p->opr.op[0]) >= execute(p->opr.op[1]);
                case LE: return execute(p->opr.op[0]) <= execute(p->opr.op[1]);
                case NE: return execute(p->opr.op[0]) != execute(p->opr.op[1]);
                case EQ: return execute(p->opr.op[0]) == execute(p->opr.op[1]);
                case INC: execute(p->opr.op[0]); symtab_list[symtab_list_itr].sym_tab[search(p->opr.op[0]->id.i)].value++; return symtab_list[symtab_list_itr].sym_tab[search(p->opr.op[0]->id.i)].value;
                case DEC: execute(p->opr.op[0]); symtab_list[symtab_list_itr].sym_tab[search(p->opr.op[0]->id.i)].value--; return symtab_list[symtab_list_itr].sym_tab[search(p->opr.op[0]->id.i)].value;
                case INCRE: execute(p->opr.op[0]); return symtab_list[symtab_list_itr].sym_tab[search(p->opr.op[0]->id.i)].value += execute(p->opr.op[1]);
                case DECRE: execute(p->opr.op[0]); return symtab_list[symtab_list_itr].sym_tab[search(p->opr.op[0]->id.i)].value -= execute(p->opr.op[1]);
                case MULE: execute(p->opr.op[0]); return symtab_list[symtab_list_itr].sym_tab[search(p->opr.op[0]->id.i)].value *= execute(p->opr.op[1]);
                case DULE: execute(p->opr.op[0]); return symtab_list[symtab_list_itr].sym_tab[search(p->opr.op[0]->id.i)].value /= execute(p->opr.op[1]);
                case YIELD: is_return=true; return execute(p->opr.op[0]); 
                case ARROW:
                    for(int i=0; i<func_count ; i++){
                        if(strcmp(p->opr.op[0]->id.i, func_table[i].func_name)==0){
                            ex_func(p->opr.op[1]);
 
                            symtab_list_itr++;

                            symtab_list[symtab_list_itr].sym_tab_itr=0;
                            for(; symtab_list[symtab_list_itr].sym_tab_itr <func_table[i].num_parem ; symtab_list[symtab_list_itr].sym_tab_itr++){
                                symtab_list[symtab_list_itr].sym_tab[symtab_list[symtab_list_itr].sym_tab_itr].id_name= func_table[i].parem_list[symtab_list[symtab_list_itr].sym_tab_itr];
                                symtab_list[symtab_list_itr].sym_tab[symtab_list[symtab_list_itr].sym_tab_itr].value= func_args[symtab_list[symtab_list_itr].sym_tab_itr];
                            }
                            func_args_itr=0;
                            int res= execute(func_table[i].root);
                            if(symtab_list_itr-1>=0) symtab_list_itr--;
                            return res;
                        }
                    }
            }
    }
    return 0;
}
