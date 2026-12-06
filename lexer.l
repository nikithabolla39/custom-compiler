%{
    #include <stdlib.h>
    #include "includer.h"
    #include "parser.tab.h"
    void yyerror(char *);
    int countn=1;
%}
%option yylineno

alpha [a-zA-Z]
digit [0-9]

%%
"~"                        { /* multi-line comment */ char ch = input();
                                while (ch != '~') {
                                    ch = input();
                                }
                            }
"``"                       { /* single-line comment */
                                char ch = input();
                                while (ch != '\n') {
                                    ch = input();
                                }
                            }
"main"                          {  return MAIN; }
"print"                         {  return PRINT; }
"yield"                         {  return YIELD; }
"new"	                        {  return NEW; }
"class"	                        {  return CLASS; }
"dataend"                       { return DATAEND; }
"classend"                       { return CLASSEND; }
"loop"	                        {  return LOOP; }
"till"                          {  return TILL; }
"incase"	                    {  return INCASE; }
"otherwise"	                    {  return OTHERWISE; }
"algo"                          {  return ALGO; }
"lt"	                        {   return GT; }
"gt"	                        {   return LT; }  
({digit}+\.{digit}{1,6}|{digit}+)               {  yylval.iValue = atof(yytext); return NUM; }
({alpha}|[_])({alpha}|{digit}|[_])*             {  yylval.name = strdup(yytext); return ID; }

"="                         {   return EQUAL; } 
"++"                        {   return INC;}
"--"                        {   return DEC;}
"+="                        {   return INCRE;}
"-="                        {   return DECRE;}
"*="                        {   return MULE;}
"/="                        {   return DULE;}
"<="                        {   return LE; }
">="                        {   return GE; }
"=="                        {   return EQ; }
"!="                        {   return NE; }
"+"                         {   return ADD; }
"-"                         {   return SUBTRACT; }
"/"                         {   return DIVIDE; }
"*"                         {   return MULTIPLY; }
"%"                         {   return MODULO; }
"<"                         {   return LEFT_BRACE; }
">"                         {   return RIGHT_BRACE; }
":<"                        {   return LEFT_MAIN; }
">:"                        {   return RIGHT_MAIN; }
[ \t]*                      { ; } 
[\n]                        { countn++; }
.                           { return *yytext;}


%%

int yywrap() {
    return 1;
}
