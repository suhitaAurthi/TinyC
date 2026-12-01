/* TinyC parser */

/* C declarations */

%{
	#define YYSTYPE double
	#include <stdio.h>
	#include <math.h>
	int yylex(void);
	void yyerror(const char *s);

	double sym[26];
	int visited[26];
%}

/* bison declarations */

%token NUMBER VARIABLE NAME
%token INTEGER REAL CHARACTER
%token IF ELIF OTHERWISE WHILE FOR
%token FUNC MAIN GIVEBACK WRITE ARROW

%left EQ NE
%left '<' '>' LE GE
%left '+' '-'
%left '*' '/'
%left NEG
%right POW

%%

/* grammar rules */

program	: program unit
	| /* empty */
	;

unit	: function
	| TYPE MAIN '(' ')' '{' statements '}'
	;

TYPE	: INTEGER
	| REAL
	| CHARACTER
	;

/* function : only detected */

function : FUNC NAME '(' params ')' ARROW TYPE '{' GIVEBACK VARIABLE ';' '}'
		{ printf("function definition detected\n"); }
	;

params	: param_list
	| /* empty */
	;

param_list : param_list ',' TYPE VARIABLE
	| TYPE VARIABLE
	;

/* statements inside main */

statements : statements statement
	| /* empty */
	;

statement : declaration
	| VARIABLE '=' expr ';'
		{
			if (visited[(int) $1] == 0)
				printf("error: %c is not declared\n", (int) $1 + 'a');
			else
				sym[(int) $1] = $3;
		}
	| WRITE expr ';'	{ printf("%g\n", $2); }
	| if_stmt
	| while_stmt
	| for_stmt
	| NAME '(' args ')' ';'	{ printf("function call detected\n"); }
	| GIVEBACK expr ';'	{ printf("program ended\n"); }
	;

/* declaration : integer a, b; */

declaration : TYPE ID1 ';'
	;

ID1	: ID1 ',' VARIABLE	{ visited[(int) $3] = 1; }
	| VARIABLE		{ visited[(int) $1] = 1; }
	;

args	: arg_list
	| /* empty */
	;

arg_list : arg_list ',' VARIABLE
	| VARIABLE
	;

/* if, elif, otherwise : one level, one write in each part */

if_stmt	: IF '(' expr ')' '{' WRITE expr ';' '}'
		{
			if ($3)
				printf("%g\n", $7);
		}
	| IF '(' expr ')' '{' WRITE expr ';' '}' OTHERWISE '{' WRITE expr ';' '}'
		{
			if ($3)
				printf("%g\n", $7);
			else
				printf("%g\n", $13);
		}
	| IF '(' expr ')' '{' WRITE expr ';' '}' ELIF '(' expr ')' '{' WRITE expr ';' '}'
		{
			if ($3)
				printf("%g\n", $7);
			else if ($12)
				printf("%g\n", $16);
		}
	| IF '(' expr ')' '{' WRITE expr ';' '}' ELIF '(' expr ')' '{' WRITE expr ';' '}' OTHERWISE '{' WRITE expr ';' '}'
		{
			if ($3)
				printf("%g\n", $7);
			else if ($12)
				printf("%g\n", $16);
			else
				printf("%g\n", $22);
		}
	;

/* while (n) { write x; }  */

while_stmt : WHILE '(' VARIABLE ')' '{' WRITE VARIABLE ';' '}'
		{
			while (sym[(int) $3] > 0) {
				printf("%g\n", sym[(int) $7]);
				sym[(int) $3] = sym[(int) $3] - 1;
			}
		}
	;

/* for_loop (i = 1; i <= 5; i = i + 1) { write i; } */

for_stmt : FOR '(' VARIABLE '=' expr ';' VARIABLE LE expr ';' VARIABLE '=' VARIABLE '+' expr ')' '{' WRITE VARIABLE ';' '}'
		{
			for (sym[(int) $3] = $5; sym[(int) $7] <= $9; sym[(int) $11] = sym[(int) $13] + $15)
				printf("%g\n", sym[(int) $19]);
		}
	;

/* expressions */

expr	: NUMBER		{ $$ = $1; }
	| VARIABLE
		{
			if (visited[(int) $1] == 0)
				printf("error: %c is not declared\n", (int) $1 + 'a');
			$$ = sym[(int) $1];
		}
	| expr '+' expr		{ $$ = $1 + $3; }
	| expr '-' expr		{ $$ = $1 - $3; }
	| expr '*' expr		{ $$ = $1 * $3; }
	| expr '/' expr
		{
			if ($3 == 0) {
				printf("error: division by zero\n");
				$$ = 0;
			}
			else
				$$ = $1 / $3;
		}
	| expr POW expr		{ $$ = pow($1, $3); }
	| '-' expr %prec NEG	{ $$ = -$2; }
	| '(' expr ')'		{ $$ = $2; }
	| expr '<' expr		{ $$ = $1 < $3; }
	| expr '>' expr		{ $$ = $1 > $3; }
	| expr LE expr		{ $$ = $1 <= $3; }
	| expr GE expr		{ $$ = $1 >= $3; }
	| expr EQ expr		{ $$ = $1 == $3; }
	| expr NE expr		{ $$ = $1 != $3; }
	;

%%

/* user subroutines */

void yyerror(const char *s)
{
	printf("%s\n", s);
}
