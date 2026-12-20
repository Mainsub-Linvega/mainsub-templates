%% mainsub-report.cls -- plain-LaTeX entry point to the mainsub design.
%%
%%   \documentclass[lang=zh]{mainsub-report}      % or lang=en (default)
%%
%% Class options are passed straight to mainsub.sty (lang, font, review, paper,
%% numbering, macros) plus:  bib = true | false   (biblatex, default true)
%% Compile with:  latexmk -xelatex main.tex
%%
%% Besides the mainsub design, the class provides
%%   algorithm        a ruled float (skipped if an algorithm package defined one);
%%                    number its steps with  \begin{algsteps} \algstep[level]{...} \end{algsteps}
%%   language=R       listings highlight only R's reserved words
%%   style=appendix   compact listings for full code in an appendix
\NeedsTeXFormat{LaTeX2e}[2022/06/01]
\ProvidesClass{mainsub-report}[2026/10/10 v0.1.0 Mainsub report class]

\ExplSyntaxOn
\bool_new:N \l__mainsubcls_bib_bool
\keys_define:nn { mainsub-report }
  {
    bib     .bool_set:N = \l__mainsubcls_bib_bool ,
    bib     .default:n  = true ,
    bib     .initial:n  = true ,
    unknown .code:n     =
      {
        \tl_if_blank:nTF {#1}
          { \use:e { \exp_not:N \PassOptionsToPackage { \l_keys_key_str } { mainsub } } }
          { \use:e { \exp_not:N \PassOptionsToPackage { \l_keys_key_str = \exp_not:n {#1} } { mainsub } } }
      } ,
  }
\ProcessKeyOptions [ mainsub-report ]
\ExplSyntaxOff

\LoadClass[11pt]{article}
\RequirePackage{mainsub}

%% ---------------------------------------------------------------- bibliography
\ExplSyntaxOn
\bool_if:NT \l__mainsubcls_bib_bool
  {
    \mainsub_if_zh:TF
      {
        % GB/T 7714-2015 author-year: the Chinese national standard
        \RequirePackage[backend=biber, style=gb7714-2015ay, gbpub=false, gbnamefmt=lowercase]{biblatex}
      }
      {
        \RequirePackage[backend=biber, style=authoryear, maxcitenames=2, maxbibnames=10,
          giveninits=true, uniquename=false, uniquelist=false, dashed=false,
          doi=true, url=false, isbn=false, eprint=false]{biblatex}
        \DeclareFieldFormat[article,inbook,incollection,inproceedings,thesis,unpublished]{title}{#1}
        \renewbibmacro{in:}{\ifentrytype{article}{}{\printtext{\bibstring{in}\intitlepunct}}}
      }
    \setlength\bibitemsep{.35\baselineskip}
    \AtBeginBibliography{\small}
  }
\ExplSyntaxOff

%% ---------------------------------------------------------------- references
\RequirePackage[unicode, pdfusetitle]{hyperref}
% In Chinese the link covers only the number: xeCJK then spaces "图 1" correctly.
\MainsubIfZh{\RequirePackage[noabbrev]{cleveref}}{\RequirePackage[capitalise, noabbrev, nameinlink]{cleveref}}
\MainsubIfZh{%
  \AtBeginDocument{\def\crefpairconjunction{与}\def\crefmiddleconjunction{、}%
    \def\creflastconjunction{与}\def\crefrangeconjunction{至}}%
  \crefname{figure}{图}{图}\crefname{table}{表}{表}%
  \crefformat{section}{第~#2#1#3~节}\crefformat{subsection}{第~#2#1#3~节}\crefformat{appendix}{附录#2#1#3}%
  \crefname{equation}{式}{式}\creflabelformat{equation}{#2(#1)#3}%
  \crefname{theorem}{定理}{定理}\crefname{lemma}{引理}{引理}%
  \crefname{proposition}{命题}{命题}\crefname{corollary}{推论}{推论}%
  \crefname{definition}{定义}{定义}\crefname{assumption}{假设}{假设}%
  \crefname{example}{例}{例}\crefname{remark}{注}{注}\crefname{appendix}{附录}{附录}%
  \crefname{algorithm}{算法}{算法}%
}{%
  \crefname{assumption}{Assumption}{Assumptions}%
  \crefname{equation}{Equation}{Equations}%
}

%% ---------------------------------------------------------------- code (listings)
\RequirePackage{listings}
\definecolor{mainsubcodebg}{HTML}{F6F5F1}
\definecolor{mainsubstring}{HTML}{3F5E3A}
\definecolor{mainsubnumber}{HTML}{6A4A2F}
\lstset{
  basicstyle=\small\ttfamily, columns=fullflexible, keepspaces=true,
  keywordstyle=\bfseries, commentstyle=\itshape\color{mainsubgray},
  stringstyle=\color{mainsubstring}, showstringspaces=false,
  backgroundcolor=\color{mainsubcodebg}, frame=single, rulecolor=\color{mainsubcodebg},
  framesep=5pt, xleftmargin=5pt, xrightmargin=5pt, aboveskip=.8\baselineskip,
  belowskip=.6\baselineskip, breaklines=true, tabsize=2, upquote=true,
}
% listings' own R list marks hundreds of functions (c, t, set, ...) and the operators
% _ $ / * as keywords, so nearly every token turned bold. This dialect keeps R's
% reserved words only and lets . and _ belong to names (set.seed, seq_len).
% It stands alone (no base language), and plain language=R picks it up.
\lstdefinelanguage[mainsub]{R}{
  keywords={function,if,else,for,in,while,repeat,break,next,return,
    TRUE,FALSE,NULL,NA,NaN,Inf,NA_integer_,NA_real_,NA_character_,NA_complex_},
  sensitive=true, alsoletter={._}, alsoother={$},
  morecomment=[l]\#, morestring=[d]", morestring=[d]',
}
\lstset{defaultdialect=[mainsub]R}
% Full code in an appendix: smaller type, no background, no side margins.
\lstdefinestyle{appendix}{
  basicstyle=\footnotesize\ttfamily, backgroundcolor={}, frame=none, framesep=0pt,
  xleftmargin=0pt, xrightmargin=0pt, aboveskip=.4\baselineskip, belowskip=.4\baselineskip,
}

%% ---------------------------------------------------------------- algorithms
% A ruled "algorithm" float in the same quiet style as the rest. It is created only
% if no package (algorithm, algorithm2e, ...) has defined one by \begin{document},
% so loading such a package still works.
\RequirePackage{float}
\AddToHook{begindocument/before}{%
  \@ifundefined{algorithm}{%
    \floatstyle{ruled}\newfloat{algorithm}{tbp}{loa}\floatstyle{plain}%
    \floatname{algorithm}{\MainsubIfZh{算法}{Algorithm}}}{}}
% Numbered steps:  \algstep{...} at the top level, \algstep[2]{...} two levels in.
\newcounter{algstep}
\newcounter{mainsub@algsteps}
\renewcommand\theHalgstep{\arabic{mainsub@algsteps}.\arabic{algstep}} % unique link targets
\newlength\algstepindent
\setlength\algstepindent{1.5em}
\ProvideDocumentEnvironment{algsteps}{}
  {\par\small\setcounter{algstep}{0}\stepcounter{mainsub@algsteps}}
  {\par}
\ProvideDocumentCommand\algstep{O{0}+m}{%
  \par\noindent\refstepcounter{algstep}%
  \makebox[1.6em][r]{\scriptsize\color{mainsubgray}\thealgstep}\hspace{.8em}\hspace{#1\algstepindent}%
  \parbox[t]{\dimexpr\linewidth-2.4em-#1\algstepindent\relax}{\strut#2\strut}\par}
\ProvideDocumentCommand\algkw{m}{\textbf{#1}}

\endinput
