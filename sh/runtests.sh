#!/bin/sh

mktest() {
  test -d "$LITREPL_ROOT"
  T="$LITREPL_ROOT/_test/$1"
  rm -rf  "$T" || true
  mkdir -p "$T"
  cd "$T"
  runlitrepl stop || true
  trap "runlitrepl stop || true" EXIT
}

test_parse_print() {( # {{{
mktest "_test_parse_print"
runlitrepl start python
run_md() {
  cat > "source.md"
  cat "source.md" | runlitrepl --filetype=markdown parse-print > "parsed.md"
  diff -u "source.md" "parsed.md"
}
run_latex() {
  cat > "source.tex"
  cat "source.tex" | runlitrepl --filetype=latex parse-print > "parsed.tex"
  diff -u "source.tex" "parsed.tex"
}
run_md <<"EOF"
AAA
```python
def hello(name):
  print(f"Hello, {name}!")

hello("LitREPL")
```
```lresult
Hello, LitREPL!
```
```python
hello("World")
```
```
Hello, World!
```
* List
* <!--lresult-->
  BLABLA
  <!--lnoresult-->
<!--ai-->
AI MESSAGE
<!--noai-->
``` sh
a shell command
```
EOF

run_latex <<"EOF"
\documentclass{article}
\usepackage[utf8]{inputenc}
\newenvironment{lcode}{\begin{texttt}}{\end{texttt}}
\newenvironment{lresult}{\begin{texttt}}{\end{texttt}}

\begin{document}

\begin{lcode}
def hello(name):
  print(f"Hello, {name}!")

hello("LitREPL")
\end{lcode}

Footext

\begin{lresult}
????????
\end{lresult}

Bartext

\begin{itemize}
  \item
  \begin{lcode}
  hello("World")
  \end{lcode}

  \item Gootext

  \item
  \begin{lresult}
  ????????
  \end{lresult}

  \item
  \begin{lcode}
  hello("Verbose")
  \end{lcode}

  \item
  %lresult
  hello("Verbose")
  %lnoresult
\begin{sh}
shell command
\end{sh}
\end{itemize}
\end{document}
EOF

)} #}}}

test_eval_md() {( #{{{
mktest "_test_eval_md"
runlitrepl start python
cat >source.md <<"EOF"
Python
======

Simple evaluation
-----------------

```python
def hello(name):
  print(f"Hello, {name}!")

hello('World')
```
```lresult
PLACEHOLDER
```

Bracketed code sections
-----------------------

Lorem Ipsum is simply dummy text of the printing and typesetting industry.

``` { .python }
print('Wowowou')
```

``` { .lresult }
PLACEHOLDER
```

Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor

Indent+Ignore
-------------

The below part demonstrates 1) result indentation 2) ignored sections

* ```python
  print("ABC"+"DEF")
  ```
* <!--lresult-->
  PLACEHOLDER
  <!--lnoresult-->
  <!--lignore-->
  ```python
  print('A'+'B')
  ```
  ```
  PLACEHOLDER
  ```
  <!--lnoignore-->
  Just a verbatim section
  ```
  VERB
  ```
  Back the result section
  <!--
  ```result
  EVAL
  ```
  -->
* Litrepl preserves empty lines while indenting
  ``` python
  print("1\n\n2\n\n",end='')
  ```
  ```result
  ```

Commented code section
----------------------

<!--
``` python
print('FOO')
```
-->
```lresult
XX
```
<!--result-->
??
<!--noresult-->

Stop tag protection
-------------------

``` python
print("<!-- noresult -->")
```
<!-- result -->
??
<!-- noresult -->

Inner markup safety
-------------------

``` python
print('`'+'`'+'`'+" vim \" Inner markup")
print('`'+'`'+'`')
```
<!--result-->
``` vim " Inner markup
```
<!--noresult-->

Non-python markers
------------------
```foo
print("A")
```
```result
```

Shell
=====

Basics
------

``` sh
myfun() {
  A=1

  echo $A
}
myfun
```

``` result
```
EOF
cat source.md | runlitrepl --python-markers=python,foo --filetype=markdown parse-print >out.md
diff -u source.md out.md
cat source.md | runlitrepl --python-markers=python,foo --filetype=markdown eval-sections >out.md
diff -u out.md - <<"EOF"
Python
======

Simple evaluation
-----------------

```python
def hello(name):
  print(f"Hello, {name}!")

hello('World')
```
```lresult
Hello, World!
```

Bracketed code sections
-----------------------

Lorem Ipsum is simply dummy text of the printing and typesetting industry.

``` { .python }
print('Wowowou')
```

``` { .lresult }
Wowowou
```

Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor

Indent+Ignore
-------------

The below part demonstrates 1) result indentation 2) ignored sections

* ```python
  print("ABC"+"DEF")
  ```
* <!--lresult-->
  ABCDEF
  <!--lnoresult-->
  <!--lignore-->
  ```python
  print('A'+'B')
  ```
  ```
  PLACEHOLDER
  ```
  <!--lnoignore-->
  Just a verbatim section
  ```
  VERB
  ```
  Back the result section
  <!--
  ```result
  ABCDEF
  ```
  -->
* Litrepl preserves empty lines while indenting
  ``` python
  print("1\n\n2\n\n",end='')
  ```
  ```result
  1

  2

  ```

Commented code section
----------------------

<!--
``` python
print('FOO')
```
-->
```lresult
FOO
```
<!--result-->
FOO
<!--noresult-->

Stop tag protection
-------------------

``` python
print("<!-- noresult -->")
```
<!-- result -->
\<\!\-\-\ \n\o\r\e\s\u\l\t\ \-\-\>
<!-- noresult -->

Inner markup safety
-------------------

``` python
print('`'+'`'+'`'+" vim \" Inner markup")
print('`'+'`'+'`')
```
<!--result-->
``` vim " Inner markup
```
<!--noresult-->

Non-python markers
------------------
```foo
print("A")
```
```result
A
```

Shell
=====

Basics
------

``` sh
myfun() {
  A=1

  echo $A
}
myfun
```

``` result
1
```
EOF
)} #}}}

test_eval_tex() {( #{{{
mktest "_test_eval_tex"
runlitrepl start python
cat >source.tex <<"EOF"
% == Ignore non-tags ==
\newcommand{\linline}[2]{#2}
% == Normal evaluation ==
\begin{lpython}
print("A"+"B")
\end{lpython}
Text
\begin{enumerate}
\item
  %lresult
  PLACEHOLDER
  %lnoresult
\end{enumerate}
\begin{lresult}
PLACEHOLDER
\end{lresult}
% == Inline evaluation ==
\linline{"A"+"B"}
{XX}\linline{"C"+"D"}{}
\begin{lpython}
tag='\\textbf{bold}'
\end{lpython}
\linline{tag+tag}{\textbf{old}\textbf{old}}
% == Meta-comments ==
%lignore
\begin{lpython}
print("X"+"Y")
\end{lpython}
%lresult
ZZZZZ
%lnoresult
%lnoignore
\begin{lresult}
PLACEHOLDER
\end{lresult}
\begin{python}
print('FOOO')
\end{python}
%result
PLACEHOLDER
%noresult
% python
3+4
% nopython
%result
%noresult
\begin{sh}
A=1
echo $A
\end{sh}
\begin{result}
\end{result}
\begin{zzz}
print("AB")
\end{zzz}
\begin{result}
\end{result}
%python
print(r'\end{python}')
%nopython
%result
%noresult
EOF
cat source.tex | runlitrepl --filetype=latex parse-print >out.tex
diff -u source.tex out.tex
cat source.tex | runlitrepl \
  --python-markers=python,zzz \
  --filetype=latex \
  eval-sections '1..$' >out.tex
diff -u out.tex - <<"EOF"
% == Ignore non-tags ==
\newcommand{\linline}[2]{#2}
% == Normal evaluation ==
\begin{lpython}
print("A"+"B")
\end{lpython}
Text
\begin{enumerate}
\item
  %lresult
  AB
  %lnoresult
\end{enumerate}
\begin{lresult}
AB
\end{lresult}
% == Inline evaluation ==
\linline{"A"+"B"}
{AB}\linline{"C"+"D"}{CD}
\begin{lpython}
tag='\\textbf{bold}'
\end{lpython}
\linline{tag+tag}{\textbf{bold}\textbf{bold}}
% == Meta-comments ==
%lignore
\begin{lpython}
print("X"+"Y")
\end{lpython}
%lresult
ZZZZZ
%lnoresult
%lnoignore
\begin{lresult}
\end{lresult}
\begin{python}
print('FOOO')
\end{python}
%result
FOOO
%noresult
% python
3+4
% nopython
%result
7
%noresult
\begin{sh}
A=1
echo $A
\end{sh}
\begin{result}
1
\end{result}
\begin{zzz}
print("AB")
\end{zzz}
\begin{result}
AB
\end{result}
%python
print(r'\end{python}')
%nopython
%result
\end{python}
%noresult
EOF
)} #}}}

test_eval_ignore() {( #{{{
mktest "_test_eval_ignore"
runlitrepl start python
cat >source.tex <<"EOF"
\linline{"A"+"B"}
{XX}\linline{"C"+"D"}{}
\begin{lcode}
tag='\\textbf{bold}'
\end{lcode}
\linline{tag+tag}{\textbf{old}\textbf{old}}
\begin{lresult}
PLACEHOLDER
\end{lresult}
EOF
cat source.tex | runlitrepl --filetype=latex parse
cat source.tex | runlitrepl --filetype=latex parse-print >out.tex
diff -u source.tex out.tex
cat source.tex | runlitrepl --filetype=latex eval-sections '1..$' >out.tex
diff -u out.tex - <<"EOF"
\linline{"A"+"B"}
{AB}\linline{"C"+"D"}{CD}
\begin{lcode}
tag='\\textbf{bold}'
\end{lcode}
\linline{tag+tag}{\textbf{bold}\textbf{bold}}
EOF
runlitrepl stop
)} #}}}

test_tqdm() {( #{{{
mktest "_test_tqdm"
runlitrepl start python
cat >source.md <<"EOF"
```python
from tqdm import tqdm
for i in tqdm(range(100)):
  pass
```
```lresult
```
EOF
cat source.md | runlitrepl --filetype=markdown parse-print >out.md
diff -u source.md out.md
cat source.md | runlitrepl --filetype=markdown eval-sections '1..$' >out.md
test "$(cat out.md | grep '100%' | wc -l)" = "1"
runlitrepl stop
)} #}}}

test_async() {( #{{{
mktest "_test_async"
runlitrepl start python
cat >source.md <<"EOF"
```python
from tqdm import tqdm
from time import sleep
for i in tqdm(range(4)):
  sleep(1)
  pass
```
```lresult
```
EOF
cat source.md | runlitrepl --filetype=markdown --timeout=1,inf eval-sections >out1.md
cat out1.md | runlitrepl --filetype=markdown --timeout=inf,1 --pending-exitcode=33 eval-sections >out2.md ||
test "$?" = "33"
grep -q 'LR' out2.md
runlitrepl stop
)} #}}}

test_eval_code() {( #{{{
mktest "_test_eval_code"
runlitrepl start python
cat >source.py <<"EOF"
def hello(name):
  print(f"Hello, {name}!")

hello('World')
EOF
cat source.py | runlitrepl eval-code python >out.txt
diff -u out.txt - <<"EOF"
Hello, World!
EOF
runlitrepl stop
)} #}}}

test_eval_with_empty_lines() {( #{{{
mktest "_test_eval_with_empty_lines"
runlitrepl start python
cat >source.py <<"EOF"
def hello():
  var = 33  # EMPTY LINE BELOW

  print(f"Hello, {var}!")

hello()
EOF
cat source.py | runlitrepl eval-code python >out.txt
diff -u out.txt - <<"EOF"
Hello, 33!
EOF

cat >source.py <<"EOF"
def hello():
  try:
    var = 33  # EMPTY LINE BELOW

    print(f"Try-finally, {var}!")
  finally:
    print('Done')

hello()
EOF
cat source.py | runlitrepl eval-code python >out.txt
diff -u out.txt - <<"EOF"
Try-finally, 33!
Done
EOF

cat >source.py <<"EOF"
if True:
    var = 33  # EMPTY LINE BELOW

    print(f"If-true, {var}!")
EOF
cat source.py | runlitrepl eval-code python >out.txt
diff -u out.txt - <<"EOF"
If-true, 33!
EOF

cat >source.py <<"EOF"
if False:
  print('if')

elif False:
  print('elif')

# A comment at column zero does not end the statement.
else:
  print('else')

try:
  raise ValueError

except ValueError:
  print('except')

finally:
  print('finally')
EOF
cat source.py | runlitrepl eval-code python >out.txt
diff -u out.txt - <<"EOF"
else
except
finally
EOF

cat >source.py <<"EOF"
def foo():
    def _bar():
      return 33

# Still part of foo.
    print(_bar())

# Back at the top level.
foo()
EOF
cat source.py | runlitrepl eval-code python >out.txt
diff -u out.txt - <<"EOF"
33
EOF

cat >source.py <<"EOF"
from textwrap import dedent
def foo():
  print(dedent('''
    aa

    bb
    ''').strip())

foo()
EOF
cat source.py | runlitrepl --debug=0 eval-code python >out.txt
diff -u out.txt - <<"EOF"
aa

bb
EOF

runlitrepl stop
)} #}}}

test_exit_errcode() {( #{{{
mktest "_test_exit_errcode"
runlitrepl start python

cat >source.md <<"EOF"
``` python
print("before-exit")
```
``` result
```
``` python
import os
os._exit(123)
```
``` result
```

``` python
print("after-exit")
```
``` result
```
EOF
(
set +e
cat source.md | runlitrepl --filetype=markdown eval-sections '1..$' >out.md 2>/dev/null
echo $?>ret.txt
)
test `cat ret.txt` = "123"
grep -q "^before-exit" out.md
grep -q "123" out.md
not grep -q "^after-exit" out.md
)} #}}}

test_exception_errcode() {( #{{{
mktest "_test_exception_errcode"
runlitrepl --exception-exitcode=123 start python

cat >source.md <<"EOF"
``` python
print("before-exception")
```
``` result
```
``` python
raise Exception("exception")
```
``` result
```
``` python
print("after-exception")
```
``` result
```
EOF
(
set +e
cat source.md | runlitrepl --filetype=markdown eval-sections '1..$' >out.md 2>/dev/null
echo $?>ret.txt
)
test `cat ret.txt` = "123"
grep -q "^before-exception" out.md
grep -q "123" out.md
not grep -q "^after-exception" out.md
runlitrepl stop
)} #}}}

test_print_system_order() {( #{{{
# See https://github.com/ipython/ipython/issues/14246
mktest "_test_eval_behavior"
runlitrepl start python

cat >in.md <<"EOF"
``` python
from os import system
print("1")
_=system("echo 2")
```

``` result
```
EOF
cat in.md | runlitrepl --debug=0 --filetype=markdown eval-sections '1..$' >out.md
diff -u out.md - <<"EOF"
``` python
from os import system
print("1")
_=system("echo 2")
```

``` result
1
2
```
EOF

runlitrepl stop
)}
#}}}

test_vim_leval_cursor() {( #{{{
mktest "_test_vim_leval_cursor"
runlitrepl start python

cat >file.md <<"EOF"
``` python
print("result-1")
```

``` result
```

``` python
print("result-2")
```

``` result
```
EOF

runvim file.md >_vim.log 2>&1 <<EOF
9G
:LEval
:wqa!
EOF
not grep -q '^result-1' file.md
grep -q '^result-2' file.md
)}
#}}}

test_vim_textwidth() {( #{{{
mktest "_test_vim_textwidth"
runlitrepl start python

cat >empty.md <<"EOF"
``` python
```
``` result
```
EOF

cat empty.md | runlitrepl --result-textwidth=100 eval-sections 1 >empty-result.md
diff -u empty.md empty-result.md

cat >file.md <<"EOF"
``` python
print("0123456789 111")
print("")
print("0123456789 111")
```

``` result
```
EOF

runvim file.md >_vim.log 2>&1 <<EOF
:set textwidth=10
:LEval
:w file1.md
:set textwidth=14
:LEval
:w file2.md
:set textwidth=0
:LEval
:w file3.md
:qa!
EOF

diff -u file1.md - <<"EOF"
``` python
print("0123456789 111")
print("")
print("0123456789 111")
```

``` result
0123456789
111

0123456789
111
```
EOF

diff -u file2.md - <<"EOF"
``` python
print("0123456789 111")
print("")
print("0123456789 111")
```

``` result
0123456789 111

0123456789 111
```
EOF

diff -u file3.md - <<"EOF"
``` python
print("0123456789 111")
print("")
print("0123456789 111")
```

``` result
0123456789 111

0123456789 111
```
EOF
)}
#}}}

test_vim_leval_explicit() {( #{{{
mktest "_test_vim_leval_explicit"
runlitrepl start python

cat >source.md <<"EOF"
``` python
print("result-1")
```

``` result
```

``` python
print("result-2")
```

``` result
```

``` python
print("result-3")
```

``` result
```
EOF

runvim >_vim.log 2>&1 <<"EOF"
:e! source.md
:LEval 2
:w! file1.md

:e! source.md
:LEval all
:w! file-all.md

:e! source.md
9G
:LEval above
:w! file-above.md

:e! source.md
9G
:LEval below
:w! file-below.md

:e! source.md
9G
:LEval @,+1
:w! file-above-p1.md

:e! source.md
9G
:LEval @,-1
:w! file-above-m1.md

:qa!
EOF

not grep -q '^result-1' file1.md
grep -q '^result-2' file1.md
not grep -q '^result-3' file1.md

grep -q '^result-1' file-all.md
grep -q '^result-2' file-all.md
grep -q '^result-3' file-all.md

grep -q '^result-1' file-above.md
grep -q '^result-2' file-above.md
not grep -q '^result-3' file-above.md

not grep -q '^result-1' file-below.md
grep -q '^result-2' file-below.md
grep -q '^result-3' file-below.md

not grep -q '^result-1' file-above-p1.md
grep -q '^result-2' file-above-p1.md
grep -q '^result-3' file-above-p1.md

grep -q '^result-1' file-above-m1.md
grep -q '^result-2' file-above-m1.md
not grep -q '^result-3' file-above-m1.md

)}
#}}}

test_vim_lmon() {( #{{{
mktest "_test_vim_lmon"
runlitrepl start python

cat >file.md <<"EOF"
``` python
from time import sleep
for i in range(4):
  sleep(0.5)
  print(i, end='', flush=True)

print()
```

``` result
.
.
.
.
```
EOF

runvim file.md >_vim.log 2>&1 <<"EOF"
:nnoremap X A@<Esc>
13G
:LEvalMon
X
:wq!
EOF
grep -q '0123@' file.md
)}
#}}}

test_vim_lstatus() {( #{{{
mktest "_test_vim_lstatus"
runlitrepl start python

runvim >_vim.log 2>&1 <<"EOF"
:let g:litrepl_errfile = '_litrepl.err'
:LStatus
:wqa!
EOF
not grep -q -i error _litrepl.err
)}
#}}}

test_vim_eval_code() {( #{{{
mktest "_test_vim_eval_code"
runlitrepl start python

echo >file.md
runvim file.md >_vim.log 2>&1 <<"EOF"
:call append('$',LitReplRun('eval-code python', '3+4')[1])
:wq!
EOF
grep -q '7' file.md
)}
#}}}

test_vim_eval_selection() {( #{{{
mktest "_test_vim_eval_selection"
runlitrepl start python

cat >file.md <<"EOF"
3 + 4
EOF

runvim file.md >_vim.log 2>&1 <<"EOF"
:vnoremap E :call LitReplEvalSelection('python')<CR>
VE
:wq!
EOF
grep -q '7' file.md
)}
#}}}

test_vim_eval_matching() {( #{{{
mktest "_test_vim_eval_matching"
runlitrepl start python

cat >file.md <<"EOF"
``` python
print("result-slow")
```

``` result
```

``` python
print("result-fast")
```

``` result
```
EOF

runvim file.md >_vim.log 2>&1 <<EOF
:LEval /fast/
:w out1.md
:qa!
EOF
grep -q '^result-fast' out1.md
not grep -q '^result-slow' out1.md

runvim file.md >_vim.log 2>&1 <<EOF
:LEval !slow
:w out2.md
:qa!
EOF
grep -q '^result-fast' out2.md
not grep -q '^result-slow' out2.md

)}
#}}}

test_foreground() {( #{{{
mktest "_test_foreground"
runlitrepl start python

cat >source.md <<"EOF"
``` python
session='common-session'
```
``` python
session='foreground'
```
``` python
print(session)
```
``` result
```
EOF
cat source.md | runlitrepl --filetype=markdown eval-sections '1,3' >out1.md
grep -q "^common-session" out1.md
cat source.md | runlitrepl \
  --foreground \
  --exception-exitcode=123 \
  --filetype=markdown \
  eval-sections '2,3' >out2.md
grep -q "^foreground" out2.md
cat source.md | runlitrepl --filetype=markdown eval-sections '3' >out3.md
grep -q "^common-session" out3.md
)} #}}}

test_status() {( #{{{
mktest "_test_status"
cat >source.md <<"EOF"
``` python
from time import sleep
while True:
  sleep(1)
```
``` result
```
EOF

runlitrepl stop
runlitrepl --verbose status all >status1.txt </dev/null || true
grep -q 'python interpreter pid: ?' status1.txt
runlitrepl --filetype=markdown --timeout=1,1 eval-sections '1..$' <source.md >out.md
runlitrepl --verbose status all </dev/null >status2.txt || true
grep -q 'python interpreter pid: [0-9]\+' status2.txt
grep -q 'sh interpreter pid: ?' status2.txt
grep -q 'ai interpreter pid: ?' status2.txt
)} #}}}

test_interrupt_python() {( #{{{
mktest "_test_interrupt_python"
runlitrepl start python
cat >source.md <<"EOF"
```python
from time import sleep
A=3+2
while True:
  sleep(1)
```
```result
```
```python
print(A)
```
```result
```
EOF
# Run infinite program
cat source.md | runlitrepl --filetype=markdown --timeout=0,inf eval-sections '1' >out1.md
grep -q 'LR' out1.md
# Interrupt it with a signal
cat out1.md | runlitrepl --filetype=markdown interrupt '1' >out2.md
grep -q 'KeyboardInterrupt' out2.md
# Make sure session is still running
cat out2.md | runlitrepl --filetype=markdown interrupt '2' >out3.md
grep -q '5' out3.md
)} #}}}

test_interrupt_sh() {( #{{{
mktest "_test_interrupt_sh"
runlitrepl start sh
cat >source.md <<"EOF"
```sh
A=`expr 3 + 2`
sleep 1000
```
```result
```
```sh
echo $A
```
```result
```
EOF
# Run infinite program
cat source.md | runlitrepl --filetype=markdown --timeout=0,inf eval-sections '1' >out1.md
grep -q 'LR' out1.md
# Interrupt it with a signal
cat out1.md | runlitrepl --filetype=markdown interrupt '1' >out2.md
# Make sure session is still running
cat out2.md | runlitrepl --filetype=markdown interrupt '2' >out3.md
grep -q '5' out3.md
)} #}}}

test_sigint() {( #{{{
mktest "_test_sigint"
runlitrepl start python
cat >source.md <<"EOF"
```python
from time import sleep
while True:
  sleep(1)
```
```result
```
```python
print(40+2)
```
```result
```
END-OF-DOCUMENT
EOF
# This runlitrepl "unrolling" is required in order for nix-build shell do
# determine the right PID.
$LITREPL_TEST_PYTHON $LITREPL --debug="$LITREPL_DEBUG" \
  --python-interpreter="$LITREPL_TEST_PYTHON_INTERPRETER" \
  --ai-interpreter="$LITREPL_TEST_AI_INTERPRETER" \
  --sh-interpreter="$LITREPL_TEST_SH_INTERPRETER" \
  --propagate-sigint eval-sections <source.md >out.md &
PID=$!
sleep 1
kill -INT $PID || true
wait $PID

grep -q 'KeyboardInterrupt' out.md
grep -q 'END-OF-DOCUMENT' out.md
grep -q '42' out.md
)} #}}}

test_invalid_interpreter() {( #{{{
# Exact result messages might start a race (exit code X VS broken pipe) That is
# why we put tow sections.
mktest "_test_invalid_interpreter"
cat >source.md <<"EOF"
```python
3+2
```
```result
```
```python
5+6
```
```result
```
EOF
cat source.md | runlitrepl --python-interpreter=non-existent-ipython \
  eval-sections >out1.md 2>err.txt || true
grep -q 'failed to execute non-existent-ipython' out1.md
grep -q 'failed to execute non-existent-ipython' err.txt
)} #}}}

test_failing_interpreter() {( #{{{
mktest "_test_failing_interpreter"
cat >python-failing.sh <<"EOF"
#!/bin/sh
echo "FOO" >&1
echo "BAR" >&2
exit 127
EOF
chmod +x python-failing.sh

cat >source.md <<"EOF"
```python
3+2
```
```result
```
EOF
cat source.md | runlitrepl --python-auxdir=`pwd`/_python --python-interpreter=./python-failing.sh \
  eval-sections >out1.md 2>err.txt || true
grep -q 'FOO' out1.md
grep -q 'BAR' out1.md
)} #}}}

test_aicli() {( #{{{
# Exact result messages might start a race (exit code X VS broken pipe) That is
# why we put tow sections.
mktest "_test_aicli"
runlitrepl start ai
cat >source.md <<"EOF"
```ai
/echo test
```
```result
```
EOF
cat source.md | runlitrepl eval-sections >out.md
diff -u out.md - <<"EOF"
```ai
/echo test
```
```result
test
WARNING: No model is active, use /model first
```
EOF
)} #}}}

test_bash() {( #{{{
mktest "_test_bash"
runlitrepl start sh
cat >source.md <<"EOF"
```bash
my_array=(one two three)
echo "${my_array[0]}"
my_array+=(four)
echo "${my_array[3]}"
```
```result
```
EOF
cat source.md | runlitrepl --filetype=auto eval-sections >out.md
diff -u out.md - <<"EOF"
```bash
my_array=(one two three)
echo "${my_array[0]}"
my_array+=(four)
echo "${my_array[3]}"
```
```result
one
four
```
EOF
cat >source.tex <<"EOF"
\begin{bash}
my_array=(one two three)
echo "${my_array[0]}"
my_array+=(four)
echo "${my_array[3]}"
\end{bash}
\begin{result}
\end{result}
EOF
cat source.tex | runlitrepl --filetype=auto eval-sections >out.tex
diff -u out.tex - <<"EOF"
\begin{bash}
my_array=(one two three)
echo "${my_array[0]}"
my_array+=(four)
echo "${my_array[3]}"
\end{bash}
\begin{result}
one
four
\end{result}
EOF
)} #}}}

test_interp_disabled() {( #{{{
mktest "_test_interp_disabled"
runlitrepl --sh-interpreter=- start python
not runlitrepl --sh-interpreter=- start sh 2>disabled.txt
grep -q 'disabled by the user' disabled.txt
cat >source.md <<"EOF"
``` python
3+4
```
``` result
```
```sh
```
```result
```
EOF
cat source.md | runlitrepl --sh-interpreter=- eval-sections >out.md
diff -u out.md - <<"EOF"
``` python
3+4
```
``` result
7
```
```sh
```
```result
```
EOF
)}
#}}}

test_irreproducible() {( #{{{
mktest "_test_irreproducible"
runlitrepl start python
cat >source.md <<"EOF"
``` python
3+4
```
``` result
6
```
``` python
1+3
```
``` result
5
```
EOF
cat source.md | not runlitrepl --timeout=1,1 --irreproducible-exitcode=33 eval-sections >out.md 2>err.txt
grep -q 'infinite --timeout' err.txt
cat source.md | runlitrepl --irreproducible-exitcode=33 eval-sections >out.md 2>err.txt || test "$?" = 33
grep -q 'mismatch' err.txt
diff -u out.md - <<"EOF"
``` python
3+4
```
``` result
7
```
``` python
1+3
```
``` result
4
```
EOF
)}
#}}}

test_invalid_markers() {( #{{{
mktest "_test_invalid_markers"
not runlitrepl --python-markers=python,foo --sh-markers=foo,zsh start python 2>err.txt
grep -q "foo" err.txt
grep -q "\"python\", \"sh\"" err.txt
)} #}}}

test_print_auxdir() {( #{{{
mktest "_test_print_auxdir"
runlitrepl --ai-auxdir=fooo print-auxdir ai >auxdir.txt
grep -q "fooo" auxdir.txt
runlitrepl --python-auxdir=baar print-auxdir python >auxdir.txt
grep -q "baar" auxdir.txt
)} #}}}

test_doublestart() {( #{{{
mktest "_test_doublestart"
runlitrepl start sh
not runlitrepl start sh
runlitrepl stop sh
)} #}}}

test_vim_extras() {( #{{{
mktest "_test_vim_extras"

export PATH="$LITREPL_ROOT/sh:$PATH"
which -a litrepl-dummy.sh >/dev/null

cat >file.md <<"EOF"
header
selection
footer
EOF

# Pipe the selection through the script
runvim file.md >_vim.log 2>&1 <<EOF
2GV\
:LPipe dummy input
:w output.md
:q!
EOF
diff -u output.md - <<"EOF"
header
litrepl-dummy.sh --selection-paste - --prompt input --output-format markdown --command eval-code
selection
END
footer
EOF

# Pipe the selection through the script (no input)
runvim file.md >_vim.log 2>&1 <<EOF
2GV\
:LPipe dummy

:w output2.md
:q!
EOF
diff -u output2.md - <<"EOF"
header
litrepl-dummy.sh --selection-paste - --output-format markdown --command eval-code
selection
END
footer
EOF

# Pipe the selection through the script along with the whole file
runvim file.md >_vim.log 2>&1 <<EOF
2GV\
:LPipeFile dummy all input
:w output3.md
:q!
EOF
diff -u output3.md - <<EOF
header
selection
footer
EOF
grep -q ":LPipeFile does not accept selections" _vim.log

# Push the selection to the script
runvim file.md >_vim.log 2>&1 <<EOF
2GV\
:LPush dummy input
:w output4.md
:q!
EOF
diff -u output4.md - <<EOF
header
selection
footer
EOF
diff -u _last_dummy_output.txt - <<EOF
litrepl-dummy.sh --selection-paste - --prompt input --output-format markdown --command eval-code
selection
END
EOF

# Pull something from a script
runvim file.md >_vim.log 2>&1 <<EOF
2G\
:LPipe dummy input
:w output5.md
:q!
EOF
diff -u output5.md - <<"EOF"
header
selection
litrepl-dummy.sh --prompt input --output-format markdown --command eval-code
END
footer
EOF

# Pull something from a script
runvim file.md >_vim.log 2>&1 <<"EOF"
:LPipeFile dummy all input
:w output6.md
:q!
EOF
diff -u output6.md - <<EOF
litrepl-dummy.sh --loc 1..$ --prompt input --output-format markdown --command eval-code `pwd`/file.md
header
selection
footer
END
EOF

)} #}}}

test_debug() {( #{{{
mktest "_test_debug"

runlitrepl --debug=1 2>&1 | grep -q 'eval_code'

)} #}}}

test_eval_ipython_bash_magic() {( #{{{
mktest "_test_eval_ipython_bash_magic"
runlitrepl start python
cat >source.md <<"EOF"
```python
%%bash
echo BASHMAGIC
```
```result
```
EOF
cat source.md | runlitrepl eval-sections >out.md
grep -q 'BASHMAGIC' out.md
)}
#}}}

test_close_out_fd() {( #{{{
# Stop any existing sh interpreters and make sure std streams do not leak.
mktest "_test_close_out_fd"
runlitrepl stop sh
echo 'echo XXX' | runlitrepl eval-code sh | cat >out.md # SIC!
grep -q 'XXX' out.md
)}
#}}}

die() {
  echo "$@" >&2
  exit 1
}

not() {(
  set +e
  $@
  if test "$?" = "0" ; then
    exit 1
  else
    exit 0
  fi
)}

add_ipython() {
  while read python ; do
    echo "$python"
    if test -x `dirname $python`/ipython ; then
      echo `dirname $python`/ipython
    fi
  done
}

find_aicli() {
  AICLI_FOUND=n
  for aicli in $(which -a aicli 2>/dev/null) ; do
    if $aicli --version >/dev/null 2>&1 ; then
      AICLI_FOUND=y
      echo $aicli
    else
      echo "Skipping $aicli as non-runnable" >&2
    fi
  done
  if test "$AICLI_FOUND" = "n" ; then
    return 1
  fi
}

tests() {
  sh=$(which sh)
  for aicli in $(find_aicli || echo '-'); do
    for python in $(which -a python | add_ipython ); do
      echo test_parse_print $python - -
      echo test_eval_md $python - $sh
      echo test_tqdm $python - -
      echo test_eval_tex $python - $sh
      echo test_async $python - -
      echo test_eval_code $python - -
      echo test_eval_with_empty_lines $python - -
      echo test_print_system_order $python - -
      echo test_exit_errcode $python - -
      echo test_exception_errcode $python - -
      echo test_vim_leval_cursor $python - -
      echo test_vim_textwidth $python - -  # was only called for `ipython`
      echo test_vim_leval_explicit $python - -
      echo test_vim_lmon $python - -
      echo test_vim_lstatus $python - -
      echo test_vim_eval_matching $python - -
      echo test_foreground $python - -
      echo test_status $python - -
      echo test_interrupt_python $python - -
      echo test_sigint $python - -
      echo test_invalid_interpreter $python - -
      echo test_vim_eval_code $python - -
      echo test_vim_eval_selection $python - -
      echo test_interp_disabled $python - $sh
      echo test_irreproducible $python - -
      echo test_invalid_markers $python $aicli $sh
      echo test_print_auxdir $python $aicli $sh
      if test "$aicli" != "-" ; then
        echo test_aicli - $aicli -
      fi
      if echo "$python" | grep -q -i "ipython" ; then
        echo test_eval_ipython_bash_magic $python - -
      fi
    done
  done
  echo test_interrupt_sh - - $(which bash)
  echo test_bash - - $(which bash)
  echo test_doublestart - - $(which bash)
  echo test_vim_extras - - -
  echo test_debug - - -
  echo test_close_out_fd - - $(which bash)
}

runlitrepl() {
  unset LITREPL_PYTHON_INTERPRETER
  unset LITREPL_AI_INTERPRETER
  unset LITREPL_SH_INTERPRETER
  unset LITREPL_PYTHON_AUXDIR
  unset LITREPL_AI_AUXDIR
  unset LITREPL_SH_AUXDIR
  unset LITREPL_WORKDIR
  test -n "$LITREPL_TEST_PYTHON_INTERPRETER"
  test -n "$LITREPL_TEST_AI_INTERPRETER"
  test -n "$LITREPL_TEST_SH_INTERPRETER"
  # If $LITREPL is a shell script or a Python interpreter with a script argument,
  # then $LITREPL_TEST_PYTHON should be an empty string.
  $LITREPL_TEST_PYTHON $LITREPL --debug="$LITREPL_DEBUG" \
    --python-interpreter="$LITREPL_TEST_PYTHON_INTERPRETER" \
    --ai-interpreter="$LITREPL_TEST_AI_INTERPRETER" \
    --sh-interpreter="$LITREPL_TEST_SH_INTERPRETER" \
    "$@"
}

runvim() {
  {
    echo ":redir > _vim_messages.log"
    echo ":let g:litrepl_python_interpreter=\"$LITREPL_TEST_PYTHON_INTERPRETER\""
    echo ":let g:litrepl_errfile='_litrepl.err'"
    cat
  } | \
  $LITREPL_ROOT/sh/vim_litrepl_dev --clean "$@"
  not grep -E '^E[0-9]+|Error' _vim_messages.log
}

usage() {
cat <<EOF
Usage: runtest.sh [-d] [-i I(,I)*] [-t T(,T)*]
Arguments:
  -d                        Be very verbose
  -i I, --interpreters=I    Run tests requiring interpreters matching the grep expression I
                            Run -i '?' to list all available interpreters
  -t T, --tests=T           Run tests whose names match the grep expression T
                            Run -t '?' to list all available tests
  -p P, --python=P          Use this Python interpreter to run Litrepl
                            Run -p '?' to list available python interpreters
  -c FILE, --coverage=FILE  Collect coverage results into the FILE. Defaults to
                            \`.coverage\` if no tests or interpreters are
                            selected, otherwise disabled.
  -c -,    --coverage=-     Disable coverage.

Examples:
  runtests.sh -t '?' -i '?'
  runtests.sh -i ipython
  runtests.sh -t 'test_eval_code|test_status' -i python
EOF
}

set -e

export AICLI_RC=none
export LITREPL_COVERAGE
unset AICLI_HISTORY
INTERPS='.*'
TESTS='.*'
LITREPL_DEBUG=0
DRYRUN=n
while test -n "$1" ; do
  case "$1" in
    --interpreters=*) INTERPS=$(echo "$1" | sed 's/.*=//g') ;;
    -i|--interpreters) INTERPS="$2"; shift ;;
    --tests=*) TESTS=$(echo "$1" | sed 's/.*=//g') ;;
    -t|--tests) TESTS="$2"; shift ;;
    --python=*) LITREPL_TEST_PYTHON=$(echo "$1" | sed 's/.*=//g') ;;
    -p|--python) LITREPL_TEST_PYTHON="$2"; shift ;;
    --coverage=*) LITREPL_COVERAGE=$(echo "$1" | sed 's/.*=//g') ;;
    -c|--coverage) LITREPL_COVERAGE=$2; shift ;;
    -d|-V|--verbose) set -x; LITREPL_DEBUG=1 ;;
    --dry-run) DRYRUN=y ;;
    -h|--help) usage ; exit 1 ;;
  esac
  shift
done

# Queries handling
if test "$LITREPL_TEST_PYTHON" = "?" ; then
  which --all python
fi
if test "$TESTS" = "?" ; then
  tests | awk '{print $1}' | sort -u
fi
if test "$INTERPS" = "?" ; then
  tests | awk '{print $2}' | grep -v -w '-' | sort -u
  tests | awk '{print $3}' | grep -v -w '-' | sort -u
  tests | awk '{print $4}' | grep -v -w '-' | sort -u
fi
if test "$INTERPS" = "?" -o "$TESTS" = "?" -o "$LITREPL_TEST_PYTHON" = "?" ; then
  exit 1
fi
if test "$INTERPS" = ".*" -a "$TESTS" = ".*" ; then
  if test -z "$LITREPL_COVERAGE" ; then
    if which coverage >/dev/null 2>&1; then
      LITREPL_COVERAGE=$(pwd)/.coverage
    else
      LITREPL_COVERAGE=-
    fi
  fi
fi

# Coverage setup
case "$LITREPL_COVERAGE" in
  ""|/*) ;;
  -) unset LITREPL_COVERAGE ;;
  *) LITREPL_COVERAGE="$(pwd)/$LITREPL_COVERAGE" ;;
esac
if test -n "$LITREPL_COVERAGE" -a "$DRYRUN" = "n" && which coverage >/dev/null 2>&1 ; then
  coverage erase
fi

# "Binary" setup
if test -z "$LITREPL_ROOT" ; then
  export LITREPL_ROOT=`pwd`
fi
if test -z "$LITREPL"; then
  LITREPL=$LITREPL_ROOT/python/bin/litrepl
fi
if file --mime-type "$LITREPL" | grep -q 'script.python' ; then
  if test -z "$LITREPL_TEST_PYTHON" ; then
    LITREPL_TEST_PYTHON=python
  fi
else
  if test -n "$LITREPL_TEST_PYTHON" ; then
    {
    echo "$LITREPL is not a Python script so we can't set a specific " \
         "Python interpreter any more. Is it a shell-script wrapper? " \
         "Should you remove the --python|-p argument?"
    echo "Note:"
    file $LITREPL
    } >&2
    exit 1
  fi
fi

trap "echo FAIL\(\$?\)" EXIT
tests | awk '!seen[$0]++' | (
NRUN=0
while read t ipy iai ish ; do
  if echo "$t" | grep -q -E "$TESTS" && \
     ( echo "$ipy" | grep -q -w -E "\-|$INTERPS" && \
       echo "$iai" | grep -q -w -E "\-|$INTERPS" &&
       echo "$ish" | grep -q -w -E "\-|$INTERPS" ; ) ; then
    echo "Running test \"$t\" python \"$ipy\" ai \"$iai\" sh \"$ish\""
    NRUN=$(expr $NRUN '+' 1)
    if test "$DRYRUN" = "n" ; then
      LITREPL_TEST_PYTHON_INTERPRETER="$ipy" \
      LITREPL_TEST_AI_INTERPRETER="$iai" \
      LITREPL_TEST_SH_INTERPRETER="$ish" \
      $t
    fi
  fi
done
test "$NRUN" = "0" && die "No tests were run" || true
)
trap "" EXIT
echo OK

if test -n "$LITREPL_COVERAGE" -a "$DRYRUN" = "n"; then
  coverage combine ${LITREPL_COVERAGE}.*
  coverage report -m
  if which coverage-badge >/dev/null 2>&1 ; then
    coverage-badge -f -o img/coverage.svg
  fi
fi

