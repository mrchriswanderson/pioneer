// Prints every global name that a script of the game uses: "<file>:<line> <name>". On the error output it prints how many
// local names each function has in use at once: "<number> <file>:<line>". Lua allows 200. Built and read by lua-names.sh.
#include "lauxlib.h"
#include "lobject.h"
#include "lopcodes.h"
#include "lstate.h"
#include "lua.h"
#include <stdio.h>
#include <string.h>

static void walk(const Proto *f, const char *file)
{
	for (int i = 0; i < f->sizecode; i++) {
		const Instruction c = f->code[i];
		const int op = GET_OPCODE(c);
		if (op != OP_GETTABUP && op != OP_SETTABUP) continue;
		const int up = op == OP_GETTABUP ? GETARG_B(c) : GETARG_A(c);
		const int key = op == OP_GETTABUP ? GETARG_C(c) : GETARG_B(c);
		if (f->upvalues[up].name && !strcmp(getstr(f->upvalues[up].name), "_ENV") && ISK(key))
			printf("%s:%d %s\n", file, f->lineinfo ? f->lineinfo[i] : 0, svalue(&f->k[INDEXK(key)]));
	}
	int most = 0;
	for (int i = 0; i < f->sizelocvars; i++) { // the number changes only where a name begins
		int now = 0;
		for (int k = 0; k < f->sizelocvars; k++)
			now += f->locvars[k].startpc <= f->locvars[i].startpc && f->locvars[i].startpc < f->locvars[k].endpc;
		if (now > most) most = now;
	}
	fprintf(stderr, "%d %s:%d\n", most, file, f->linedefined);
	for (int i = 0; i < f->sizep; i++) walk(f->p[i], file);
}

int main(int count, char **files)
{
	int bad = 0;
	for (int i = 1; i < count; i++) {
		lua_State *l = luaL_newstate();
		if (luaL_loadfile(l, files[i])) {
			printf("%s\n", lua_tostring(l, -1));
			bad = 1;
		} else
			walk(clLvalue(l->top - 1)->p, files[i]);
		lua_close(l);
	}
	return bad;
}
