/* TinyC lexer */

/* C declarations */

%{
	#define YYSTYPE double
	#include <stdio.h>
	#include "tinyC.tab.h"
	extern YYSTYPE yylval;
	int yyparse(void);
%}

%option noyywrap

/* name definitions */

digit	[0-9]
number	{digit}*[.]?{digit}+
name	[a-zA-Z][a-zA-Z0-9_]*

/* regular expressions and actions */

%%

[ \t\r\n]+	;

"integer"	{ return INTEGER; }
"real"		{ return REAL; }
"character"	{ return CHARACTER; }
"if"		{ return IF; }
"elif"		{ return ELIF; }
"otherwise"	{ return OTHERWISE; }
"while"		{ return WHILE; }
"for_loop"	{ return FOR; }
"func"		{ return FUNC; }
"main"		{ return MAIN; }
"giveback"	{ return GIVEBACK; }
"write"		{ return WRITE; }
":->"		{ return ARROW; }

"**"		{ return POW; }
"=="		{ return EQ; }
"!="		{ return NE; }
"<="		{ return LE; }
">="		{ return GE; }

[-+*/=<>(){};,]	{ return *yytext; }

{number}	{ sscanf(yytext, "%lf", &yylval); return NUMBER; }

[a-z]		{ yylval = *yytext - 'a'; return VARIABLE; }

{name}		{ return NAME; }

.		{ printf("unknown character %s\n", yytext); }

%%

/* user subroutines */

int main()
{
	yyparse();
	return 0;
}
