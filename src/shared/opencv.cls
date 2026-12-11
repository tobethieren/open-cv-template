% Copyright (C) 2026 Tobe Thieren
%
% This work may be distributed and/or modified under the conditions of the
% LaTeX Project Public License, version 1.3c or any later version.
% The latest version of this license is in:
%   https://www.latex-project.org/lppl.txt
% and version 1.3c or later is part of all distributions of LaTeX
% version 2008-05-04 or later.
%
% This work has the LPPL maintenance status `maintained'.
%
% The Current Maintainer of this work is:
%   Tobe Thieren
%
% This work is part of the Open CV Template for LaTeX.
% The complete list of files is given in manifest.txt.
%
% ---------------------------------------------------------------------------
% opencv.cls -- one class for a CV and a matching cover letter.
%
% Design rules that keep the PDF readable for applicant tracking systems:
%   * every icon, bullet, rule and chip frame is drawn as vector graphics,
%     so the PDF text layer only contains real words;
%   * one reading column: a date or label on the left always shares its line
%     with the first line of the entry it belongs to;
%   * contact details live in the page body, never in a header or footer;
%   * real Unicode text: no small caps, no wide letter spacing, no text in
%     images, and PDF metadata (title, author, subject, language) is filled in.
% Run tools/ats-check.py on the compiled PDF to verify all of this.
% ---------------------------------------------------------------------------

\NeedsTeXFormat{LaTeX2e}[2022-11-01]
% Documents load the class by path, e.g. \documentclass{../shared/opencv}.
% \opencv@dir remembers that folder so the class finds its helper files.
\providecommand\@currpath{}
\edef\opencv@dir{\@currpath}
\ifx\opencv@dir\@empty\def\opencv@dir{../shared/}\fi
\ProvidesClass{\@currpath opencv}[2026/12/11 v2.0 Open CV Template]

% ---------------------------------------------------------------- options --
\newif\ifopencv@photo      \opencv@phototrue
\newif\ifopencv@icons      \opencv@iconstrue
\newif\ifopencv@footer     \opencv@footertrue
\newif\ifopencv@loaded     \opencv@loadedfalse

\def\opencv@photoopt{}% empty = automatic: on for a CV, off for a letter
\def\opencv@lang{en}
\def\opencv@type{cv}
\def\opencv@accent{navy}
\def\opencv@photoshape{square}
\def\opencv@photosize{2.7cm}
\def\opencv@tags{chips}
\def\opencv@weight{light}
\def\opencv@fontsize{10pt}
\def\opencv@headeralign{left}
\edef\opencv@fontpath{\opencv@dir../../assets/fonts/}
\def\opencv@datewidth{2.55cm}
\def\opencv@margin{1.5cm}
\def\opencv@spacing{normal}
\def\opencv@contactlayout{grid}

\DeclareKeys[opencv]{
  lang.store       = \opencv@lang,
  lang.usage       = load,
  type.store       = \opencv@type,
  type.usage       = load,
  fontsize.store   = \opencv@fontsize,
  fontsize.usage   = load,
  weight.store     = \opencv@weight,
  weight.usage     = load,
  fontpath.store   = \opencv@fontpath,
  fontpath.usage   = load,
  margin.store     = \opencv@margin,
  margin.usage     = load,
  accent.code      = \def\opencv@accent{#1}%
                     \ifopencv@loaded\opencv@applyaccent\fi,
  photo.code       = \def\opencv@photoopt{#1}%
                     \ifopencv@loaded\opencv@setphoto\fi,
  photo.default:n  = true,
  photoshape.store = \opencv@photoshape,
  photosize.store  = \opencv@photosize,
  icons.if         = opencv@icons,
  icons.default:n  = true,
  footer.if        = opencv@footer,
  footer.default:n = true,
  tags.store       = \opencv@tags,
  header.store     = \opencv@headeralign,
  datewidth.code   = \def\opencv@datewidth{#1}%
                     \ifopencv@loaded\opencv@setcolumns\fi,
  spacing.code     = \def\opencv@spacing{#1}%
                     \ifopencv@loaded\opencv@applyspacing\fi,
  contactlayout.store = \opencv@contactlayout,
}
\ProcessKeyOptions[opencv]

\def\opencv@lettertype{letter}
\newcommand*\opencv@setphoto{%
  \ifx\opencv@photoopt\@empty
    \ifx\opencv@type\opencv@lettertype\opencv@photofalse\else\opencv@phototrue\fi
  \else
    \csname opencv@photo\opencv@photoopt\endcsname
  \fi}
\opencv@setphoto

\PassOptionsToClass{a4paper,\opencv@fontsize}{article}
\LoadClass{article}

% --------------------------------------------------------------- packages --
\RequirePackage{iftex}
\iftutex\else
  \ClassError{opencv}{Compile with XeLaTeX or LuaLaTeX}
    {This class uses OpenType fonts through fontspec.}
\fi

\def\opencv@nl{nl}
\ifx\opencv@lang\opencv@nl
  \RequirePackage[dutch]{babel}
  \def\opencv@pdflang{nl-BE}
\else
  \RequirePackage[british]{babel}
  \def\opencv@pdflang{en-GB}
\fi

\RequirePackage{fontspec}
\RequirePackage[dvipsnames]{xcolor}
\RequirePackage[a4paper, margin=\opencv@margin, top=1.3cm, bottom=1.6cm,
                footskip=0.75cm]{geometry}
\RequirePackage{graphicx}
\RequirePackage{tikz}
\RequirePackage[skins]{tcolorbox}
\RequirePackage{enumitem}
\RequirePackage{etoolbox}
\RequirePackage{fancyhdr}
\RequirePackage{ragged2e}
\RequirePackage{needspace}
\RequirePackage{refcount}
\RequirePackage{hyperref}

% ------------------------------------------------------------------ fonts --
% Source Sans Pro (SIL Open Font License) is bundled in assets/fonts. When the
% files are not found there, the copy that ships with TeX Live is used.
\IfFileExists{\opencv@fontpath SourceSansPro-Light.otf}
  {\def\opencv@fontopts{Path=\opencv@fontpath, Extension=.otf}%
   \def\opencv@regit{It}}
  {\def\opencv@fontopts{Extension=.otf}% TeX Live / MiKTeX copy
   \def\opencv@regit{RegularIt}}

\def\opencv@regularweight{regular}
\ifx\opencv@weight\opencv@regularweight
  \def\opencv@upright{Regular}\def\opencv@italic{\opencv@regit}
  \def\opencv@bold{Semibold}\def\opencv@bolditalic{SemiboldIt}
  \def\opencv@strongface{Bold}
\else
  \def\opencv@upright{Light}\def\opencv@italic{LightIt}
  \def\opencv@bold{Regular}\def\opencv@bolditalic{\opencv@regit}
  \def\opencv@strongface{Semibold}
\fi

\edef\opencv@tmp{%
  \noexpand\setmainfont{SourceSansPro}[
    \opencv@fontopts,
    UprightFont    = *-\opencv@upright,
    ItalicFont     = *-\opencv@italic,
    BoldFont       = *-\opencv@bold,
    BoldItalicFont = *-\opencv@bolditalic,
    Ligatures      = {TeX, NoCommon}]%
  \noexpand\newfontfamily\noexpand\opencv@strongfont{SourceSansPro}[
    \opencv@fontopts,
    UprightFont    = *-\opencv@strongface,
    Ligatures      = {TeX, NoCommon}]%
  \noexpand\newfontfamily\noexpand\opencv@namefont{SourceSansPro}[
    \opencv@fontopts,
    UprightFont    = *-Light,
    BoldFont       = *-Semibold,
    Ligatures      = {TeX, NoCommon}]%
}
\opencv@tmp
% "Ligatures = NoCommon" keeps fi/fl as separate letters: some PDF parsers
% read a ligature glyph as one unknown character ("certiﬁcate").

\newcommand*\cvstrong[1]{{\opencv@strongfont #1}}

% ----------------------------------------------------------------- colours --
\definecolor{cvtext}{HTML}{1F2329}
\definecolor{cvmuted}{HTML}{5F6670}
\definecolor{cvrule}{HTML}{C4C8CE}

\def\opencv@preset@navy{000066}
\def\opencv@preset@blue{1D4E89}
\def\opencv@preset@teal{0B6E69}
\def\opencv@preset@green{2D6A3E}
\def\opencv@preset@burgundy{7A1F2E}
\def\opencv@preset@slate{334155}
\def\opencv@preset@black{111111}

\newcommand*\opencv@applyaccent{%
  \ifcsdef{opencv@preset@\opencv@accent}
    {\definecolor{accent}{HTML}{\csname opencv@preset@\opencv@accent\endcsname}}
    {\definecolor{accent}{HTML}{\opencv@accent}}%
}
\opencv@applyaccent

\AtBeginDocument{\color{cvtext}}

% ----------------------------------------------------------- vector icons --
\newlength\opencv@u
\def\opencv@M#1#2{\pgfpathmoveto{\pgfqpoint{#1\opencv@u}{#2\opencv@u}}}
\def\opencv@L#1#2{\pgfpathlineto{\pgfqpoint{#1\opencv@u}{#2\opencv@u}}}
\def\opencv@C#1#2#3#4#5#6{\pgfpathcurveto
  {\pgfqpoint{#1\opencv@u}{#2\opencv@u}}%
  {\pgfqpoint{#3\opencv@u}{#4\opencv@u}}%
  {\pgfqpoint{#5\opencv@u}{#6\opencv@u}}}
\def\opencv@Z{\pgfpathclose}
\def\opencv@deficon#1#2#3{%
  \csdef{opencv@icon@w@#1}{#2}%
  \csdef{opencv@icon@p@#1}{#3}}
\input{\opencv@dir opencv-icons.tex}

% \cvicon[<colour>]{<name>}: draw an icon at the current font size.
\newcommand*\cvicon[2][accent]{\opencv@icon{#1}{#2}{1}}
\newcommand*\opencv@icon[3]{%
  \ifcsdef{opencv@icon@p@#2}{%
    \begingroup
    \opencv@u=#3\dimexpr0.001em\relax
    \begin{pgfpicture}%
      \pgfsetbaseline{0pt}%
      % same box as the font glyph: advance width x (descender..ascender)
      \pgfpathrectangle{\pgfqpoint{0pt}{-125\opencv@u}}%
        {\pgfqpoint{\csname opencv@icon@w@#2\endcsname\opencv@u}{1000\opencv@u}}%
      \pgfusepath{use as bounding box}%
      \pgfsetfillcolor{#1}%
      \csname opencv@icon@p@#2\endcsname
      \pgfusepath{fill}%
    \end{pgfpicture}%
    \endgroup
  }{\ClassWarning{opencv}{Unknown icon `#2' (see tools/make-icons.py)}}%
}

% ----------------------------------------------------------------- layout --
\setlength\parindent{0pt}
\setlength\parskip{0pt}
\setlength\RaggedRightParindent{0pt}
\setlength\JustifyingParindent{0pt}
\setlength\emergencystretch{3em}
% No automatic hyphenation: a parser reads "commis-" + "sioning" as two
% words and misses the keyword. Ragged-right lines do not need it anyway.
% Breaks after a real hyphen ("grid-" / "forming") stay allowed.
\hyphenpenalty=10000
% One space after a full stop, as is usual in European typesetting.
\AtBeginDocument{\frenchspacing}
\pagestyle{fancy}
\fancyhf{}
\renewcommand\headrulewidth{0pt}
\raggedbottom

\newlength\opencv@datewd
\newlength\opencv@gap
\newlength\opencv@rightwd
\newlength\opencv@rulewd
\setlength\opencv@gap{0.32cm}
\setlength\opencv@rulewd{0.5pt}
\newcommand*\opencv@setcolumns{%
  \setlength\opencv@datewd{\opencv@datewidth}%
  \setlength\opencv@rightwd{\dimexpr\textwidth-\opencv@datewd
    -2\opencv@gap-\opencv@rulewd\relax}%
}
\opencv@setcolumns

% Vertical rhythm. A heading sits closer to its own content than to the
% section above it, so the eye groups them without needing extra rules.
\newlength\cvsectionskip   % above a section heading
\newlength\cvheadingskip   % between a heading and its first entry
\newlength\cventryskip     % between two entries
\newlength\cvitemskip      % between two one-line items
\def\opencv@spacing@normal{%
  \setlength\cvsectionskip{11pt plus 3pt minus 2pt}%
  \setlength\cvheadingskip{3.5pt}%
  \setlength\cventryskip{6.5pt plus 2pt minus 1pt}%
  \setlength\cvitemskip{2pt plus 1pt}%
  \linespread{1.04}}
\def\opencv@spacing@compact{%
  \setlength\cvsectionskip{8pt plus 2pt minus 2pt}%
  \setlength\cvheadingskip{2.5pt}%
  \setlength\cventryskip{4.5pt plus 1.5pt minus 1pt}%
  \setlength\cvitemskip{1pt plus 1pt}%
  \linespread{1.0}}
\def\opencv@spacing@relaxed{%
  \setlength\cvsectionskip{15pt plus 4pt minus 2pt}%
  \setlength\cvheadingskip{5pt}%
  \setlength\cventryskip{9pt plus 2pt minus 1pt}%
  \setlength\cvitemskip{3pt plus 1pt}%
  \linespread{1.08}}
\newcommand*\opencv@applyspacing{%
  \ifcsdef{opencv@spacing@\opencv@spacing}
    {\csname opencv@spacing@\opencv@spacing\endcsname}
    {\ClassWarning{opencv}{Unknown spacing `\opencv@spacing',
       using `normal'}\opencv@spacing@normal}%
  \ifx\@nodocument\relax\selectfont\fi}
\opencv@applyspacing

% \opencv@vskip{<skip>}: the space above an entry, left out when the entry
% comes straight after a heading (the heading already set its own gap).
\newlength\opencv@headmark
\newcommand*\opencv@vskip[1]{%
  \ifdim\lastskip=\opencv@headmark\else\addvspace{#1}\fi}

\setlist{nosep}
\setlist[itemize]{
  label={\cvicon{bullet}},
  leftmargin=1.1em, labelsep=0.5em, topsep=1.5pt, itemsep=0.6pt,
  before=\RaggedRight}

\hypersetup{hidelinks, pdfdisplaydoctitle=true, bookmarksopen=true,
  pdfcreator={LaTeX with the Open CV Template}, unicode=true}

% ------------------------------------------------------- personal details --
\def\opencv@first{}\def\opencv@last{}\def\opencv@tagline{}
\def\opencv@keywords{}\def\opencv@contact{}

\newcommand*\name[2]{\def\opencv@first{#1}\def\opencv@last{#2}}
\newcommand*\tagline[1]{\def\opencv@tagline{#1}}
\newcommand*\photo[1]{\def\opencv@photofile{#1}}
\newcommand*\keywords[1]{\def\opencv@keywords{#1}}
\newcommand\contact[1]{\def\opencv@contact{#1}}
\newcommand*\cvsetup[1]{\SetKeys[opencv]{#1}}

% One contact item: icon + text, never broken across lines. In the default
% grid layout the items are first collected, then set in aligned columns.
\newif\ifopencv@collect
\newcommand*\opencv@contactbox[2]{%
  \mbox{\ifopencv@icons\ifblank{#1}{}{\cvicon{#1}\hspace{0.5em}}\fi#2}}
\newcommand*\opencv@contactitem[2]{%
  \ifopencv@collect
    \opencv@collectitem{#1}{#2}%
  \else
    \opencv@contactbox{#1}{#2}%
    \hspace{1.15em plus 0.4em minus 0.2em}%
  \fi
  \ignorespaces}
\newcommand*\contactitem[2][]{\opencv@contactitem{#1}{#2}}
\newcommand*\email[1]{\opencv@contactitem{email}{\href{mailto:#1}{#1}}}
\newcommand*\location[1]{\opencv@contactitem{location}{#1}}
\newcommand*\details[1]{\opencv@contactitem{info}{#1}}
\newcommand*\linkedin[1]{\opencv@contactitem{linkedin}%
  {\href{https://www.linkedin.com/in/#1}{linkedin.com/in/#1}}}
\newcommand*\github[1]{\opencv@contactitem{github}%
  {\href{https://github.com/#1}{github.com/#1}}}
\newcommand*\gitlab[1]{\opencv@contactitem{gitlab}%
  {\href{https://gitlab.com/#1}{gitlab.com/#1}}}
\newcommand*\orcid[1]{\opencv@contactitem{orcid}%
  {\href{https://orcid.org/#1}{orcid.org/#1}}}
\newcommand*\website[2]{\opencv@contactitem{website}{\href{#1}{#2}}}
\ExplSyntaxOn
\NewDocumentCommand\phone{m}{
  \tl_set:Nn \l_tmpa_tl {#1}
  \tl_remove_all:Nn \l_tmpa_tl {~}
  \tl_remove_all:Nn \l_tmpa_tl {.}
  \tl_remove_all:Nn \l_tmpa_tl {/}
  \exp_args:Nne \opencv@contactitem {phone}
    { \exp_not:N \href { tel: \tl_use:N \l_tmpa_tl } { \exp_not:n {#1} } }
}

% Contact grid: the items go into a table with as many columns as fit
% (at most four), then as few columns as still give that number of rows, so
% six items become 3 + 3 rather than 4 + 2. Each row is one line of text, so
% a parser reads the items in the order they were written.
\seq_new:N \g__opencv_contact_seq
\box_new:N \l__opencv_grid_box
\int_new:N \l__opencv_cols_int
\int_new:N \l__opencv_rows_int
\int_new:N \l__opencv_n_int
\tl_new:N \l__opencv_pre_tl
\tl_new:N \l__opencv_body_tl
\tl_new:N \l__opencv_tab_tl
\newlength\opencv@contactgap
\cs_new_protected:Npn \opencv@collectitem #1#2
  { \seq_gput_right:Nn \g__opencv_contact_seq { {#1} {#2} } }
\cs_new:Npn \__opencv_rows:n #1
  { \int_div_truncate:nn { \l__opencv_n_int + #1 - 1 } {#1} }
\cs_new_protected:Npn \__opencv_grid_set:n #1
  {
    \tl_set:Nn \l__opencv_pre_tl { @{} l }
    \int_step_inline:nn { #1 - 1 }
      { \tl_put_right:Nn \l__opencv_pre_tl { @{ \hspace{\opencv@contactgap} } l } }
    \tl_put_right:Nn \l__opencv_pre_tl { @{} }
    \tl_clear:N \l__opencv_body_tl
    \seq_map_indexed_inline:Nn \g__opencv_contact_seq
      {
        \tl_put_right:Nn \l__opencv_body_tl { \opencv@contactbox ##2 }
        \int_compare:nNnF {##1} = { \l__opencv_n_int }
          {
            \int_compare:nNnTF { \int_mod:nn {##1} {#1} } = { 0 }
              { \tl_put_right:Nn \l__opencv_body_tl { \\ } }
              { \tl_put_right:Nn \l__opencv_body_tl { & } }
          }
      }
    \tl_set:Ne \l__opencv_tab_tl
      {
        \exp_not:N \begin{tabular}[t]{ \exp_not:V \l__opencv_pre_tl }
          \exp_not:V \l__opencv_body_tl
        \exp_not:N \end{tabular}
      }
    \hbox_set:Nn \l__opencv_grid_box
      { \def\arraystretch{1.42} \tl_use:N \l__opencv_tab_tl }
  }
\cs_new_protected:Npn \opencv@contactgrid
  {
    \seq_gclear:N \g__opencv_contact_seq
    \group_begin:
      \opencv@collecttrue
      \hbox_set:Nn \l_tmpa_box { \opencv@contact }
    \group_end:
    \int_set:Nn \l__opencv_n_int { \seq_count:N \g__opencv_contact_seq }
    \int_compare:nNnT { \l__opencv_n_int } > { 0 }
      {
        \int_set:Nn \l__opencv_cols_int { \int_min:nn { 4 } { \l__opencv_n_int } }
        \bool_set_false:N \l_tmpa_bool
        \bool_do_until:Nn \l_tmpa_bool
          {
            \__opencv_grid_set:n { \l__opencv_cols_int }
            \bool_lazy_or:nnTF
              { \dim_compare_p:nNn { \box_wd:N \l__opencv_grid_box } < { \linewidth + 0.1pt } }
              { \int_compare_p:nNn { \l__opencv_cols_int } = { 1 } }
              { \bool_set_true:N \l_tmpa_bool }
              { \int_decr:N \l__opencv_cols_int }
          }
        \int_set:Nn \l__opencv_rows_int { \__opencv_rows:n { \l__opencv_cols_int } }
        \int_set:Nn \l_tmpa_int { 1 }
        \bool_until_do:nn
          { \int_compare_p:nNn { \__opencv_rows:n { \l_tmpa_int } } = { \l__opencv_rows_int } }
          { \int_incr:N \l_tmpa_int }
        \int_compare:nNnF { \l_tmpa_int } = { \l__opencv_cols_int }
          { \__opencv_grid_set:n { \l_tmpa_int } }
        \noindent \box_use:N \l__opencv_grid_box \par
      }
  }
\ExplSyntaxOff

% ------------------------------------------------------------------- photo --
\newcommand*\opencv@drawphoto{%
  \begin{tikzpicture}
    \def\opencv@tmp{circle}%
    \ifx\opencv@photoshape\opencv@tmp
      \path[fill overzoom image={\opencv@photofile}]
        (0,0) circle[radius=0.5*\opencv@photosize];
    \else
      \def\opencv@tmp{rounded}%
      \ifx\opencv@photoshape\opencv@tmp
        \path[fill overzoom image={\opencv@photofile}, rounded corners=0.12*\opencv@photosize]
          (0,0) rectangle (\opencv@photosize,\opencv@photosize);
      \else
        \path[fill overzoom image={\opencv@photofile}]
          (0,0) rectangle (\opencv@photosize,\opencv@photosize);
      \fi
    \fi
  \end{tikzpicture}%
}

% ------------------------------------------------------------------ header --
\newcommand*\opencv@namefmt{%
  {\opencv@namefont\fontsize{25}{28}\selectfont\color{accent}%
    \opencv@first\space\textbf{\opencv@last}\par}}
\newcommand*\opencv@taglinefmt{%
  \ifdefempty\opencv@tagline{}{%
    \vspace{3pt}%
    {\fontsize{12.5}{15}\selectfont\textbf{\opencv@tagline}\par}}}
\def\opencv@flow{flow}
\newcommand*\opencv@contactfmt{%
  \ifdefempty\opencv@contact{}{%
    {\small\color{cvtext}\RaggedRight
      \ifx\opencv@contactlayout\opencv@flow
        \vspace{6pt}%
        \setlength\baselineskip{1.45\baselineskip}%
        \opencv@contact\par
      \else
        \vspace{3pt}%
        \setlength\opencv@contactgap{1.8em}%
        \opencv@contactgrid
      \fi}}}

\newcommand*\opencv@headerblock{%
  \opencv@namefmt\opencv@taglinefmt\opencv@contactfmt}

\newcommand*\opencv@header{%
  \thispagestyle{fancy}%
  \ifopencv@photo\ifdefined\opencv@photofile
    \noindent
    \begin{minipage}[c]{\dimexpr\linewidth-\opencv@photosize-1.2em\relax}
      \opencv@headerblock
    \end{minipage}\hfill
    \begin{minipage}[c]{\opencv@photosize}
      \opencv@drawphoto
    \end{minipage}\par
  \else\opencv@headerplain\fi
  \else\opencv@headerplain\fi
  \vspace{9pt}%
}
\def\opencv@center{center}
\newcommand*\opencv@headerplain{%
  \ifx\opencv@headeralign\opencv@center
    {\centering\let\RaggedRight\centering\opencv@headerblock}%
  \else
    \opencv@headerblock
  \fi}

% PDF metadata: parsers and search tools read these fields.
\hypersetup{pdflang=\opencv@pdflang}
\AtBeginDocument{%
  \ifx\opencv@type\opencv@lettertype
    \def\opencv@footerlabel{\opencv@str@letter}%
  \fi
  \hypersetup{
    pdftitle   = {\opencv@first\space\opencv@last\space -- \opencv@footerlabel},
    pdfauthor  = {\opencv@first\space\opencv@last},
    pdfsubject = {\opencv@tagline},
    pdfkeywords= {\opencv@keywords}}}

\newcommand*\makecvheader{\opencv@header}

% ------------------------------------------------------------------ footer --
\AtEndDocument{\label{opencv@lastpage}}
\fancyfoot[L]{\ifopencv@footer\ifnum\getpagerefnumber{opencv@lastpage}>1
  \footnotesize\color{cvmuted}\opencv@first\space\opencv@last
  \enspace\textperiodcentered\enspace\opencv@footerlabel\fi\fi}
\fancyfoot[R]{\ifopencv@footer\ifnum\getpagerefnumber{opencv@lastpage}>1
  \footnotesize\color{cvmuted}\thepage\,/\,\getpagerefnumber{opencv@lastpage}\fi\fi}
\def\opencv@footerlabel{\opencv@str@cv}

% ---------------------------------------------------------------- sections --
\newcounter{opencv@sec}
% \cvsection[<icon>]{<Title>}
\NewDocumentCommand\cvsection{om}{%
  \par\addvspace{\cvsectionskip}%
  % room for the heading and its first lines; \nobreak below keeps it with them
  \Needspace{3\baselineskip}%
  \stepcounter{opencv@sec}%
  \pdfbookmark[1]{#2}{opencv.sec.\theopencv@sec}%
  \noindent
  {\Large\color{accent}%
    \ifopencv@icons\IfValueT{#1}{\cvicon{#1}\enspace}\fi
    \textsc{#2}%
    \hspace{0.45em}%
    {\color{cvrule}\leaders\hrule height 0.30em depth -0.27em\hfill}}%
  \par\nobreak
  \setlength\opencv@headmark{\dimexpr\cvheadingskip+1sp\relax}%
  \vskip\opencv@headmark\relax % not \vspace: it hides \lastskip

}

% ----------------------------------------------------------------- entries --
% tags: comma-separated keywords shown under an entry
\ExplSyntaxOn
\NewDocumentCommand\cvtags{m}{
  \clist_set:Nn \l_tmpa_clist {#1}
  \clist_if_empty:NF \l_tmpa_clist {
    \str_if_eq:VnTF \opencv@tags {text}
      {
        {\footnotesize\color{cvmuted}
         \clist_use:Nn \l_tmpa_clist {\nobreakspace\textperiodcentered{}~}}
      }
      {
        \clist_map_inline:Nn \l_tmpa_clist
          { \opencv@chip{##1}\hskip 1.3pt\relax }
        \unskip
      }
  }
}
\ExplSyntaxOff
% Chips sit close together on purpose: when the gap between two chip texts
% grows past about one em, pdftotext starts to read the chips as a separate
% column and scrambles the order (tools/ats-check.py catches this).
\newcommand*\opencv@chip[1]{%
  \tikz[baseline=(c.base)]\node[draw=cvrule, line width=0.45pt,
    rounded corners=2pt, inner xsep=2.2pt, inner ysep=1.6pt,
    text height=1.55ex, text depth=0.35ex, font=\footnotesize,
    text=cvtext](c){#1};}

\newcommand*\opencv@sep{\textcolor{cvmuted}{\enspace\textperiodcentered\enspace}}
% Dates use figures of equal width, so years line up down the column.
\newcommand*\opencv@datefmt[1]{%
  {\small\addfontfeatures{Numbers=Monospaced}\textbf{#1}}}

% \cventry{<dates>}{<title>}{<organisation>}{<location>}{<description>}{<tags>}
\newcommand\cventry[6]{%
  \par\opencv@vskip{\cventryskip}%
  \noindent
  \hbox to \linewidth{%
    \hbox to \opencv@datewd{\hss\opencv@datefmt{#1}}%
    \hskip\opencv@gap
    {\color{cvrule}\vrule width \opencv@rulewd}%
    \hskip\opencv@gap
    \begin{minipage}[t]{\opencv@rightwd}
      \RaggedRight\leavevmode
      \textcolor{accent}{\cvstrong{#2}}%
      \ifblank{#3}{}{\opencv@sep#3}%
      \ifblank{#4}{}{\opencv@sep{\color{cvmuted}#4}}%
      \par
      \ifblank{#5}{}{\vspace{1pt}#5\par}%
      \ifblank{#6}{}{\vspace{3pt}\cvtags{#6}\par}%
    \end{minipage}%
    \hss}%
  \par
}

% \cvitem{<label>}{<text>}: one line (or a short paragraph) with a left label
\newcommand\cvitem[2]{%
  \par\opencv@vskip{\cvitemskip}%
  \noindent
  \hbox to \linewidth{%
    \hbox to \opencv@datewd{\hss\opencv@datefmt{#1}}%
    \hskip\dimexpr2\opencv@gap+\opencv@rulewd\relax
    \begin{minipage}[t]{\opencv@rightwd}
      \RaggedRight #2\par
    \end{minipage}%
    \hss}%
  \par
}

% \cvsummary{<text>}: the short profile under the header, full width.
\newcommand\cvsummary[1]{%
  \par\noindent
  \begin{minipage}[t]{\linewidth}
    \setlength\emergencystretch{3em}%
    \justifying #1\par
  \end{minipage}\par
}

% ------------------------------------------------------------- the letter --
\def\opencv@recipient{}\def\opencv@subject{}\def\opencv@place{}
\def\opencv@signature{}\def\opencv@enclosure{}
\def\opencv@letterdate{\opencv@today}
% "11 December 2026": European order, no ordinal suffix
\newcommand*\opencv@today{\number\day\space\ifcase\month\or
  January\or February\or March\or April\or May\or June\or July\or August\or
  September\or October\or November\or December\fi\space\number\year}
\newcommand\recipient[1]{\def\opencv@recipient{#1}}
\newcommand*\subject[1]{\def\opencv@subject{#1}}
\newcommand*\letterplace[1]{\def\opencv@place{#1}}
\newcommand*\letterdate[1]{\def\opencv@letterdate{#1}}
\newcommand*\signature[1]{\def\opencv@signature{#1}}
\newcommand*\enclosure[1]{\def\opencv@enclosure{#1}}

\newcommand*\makeletterheader{%
  \opencv@header
  \vspace{2pt}%
  {\color{cvrule}\hrule height 0.5pt}%
  \vspace{18pt}%
}

\newcommand\opening[1]{%
  \ifdefempty\opencv@recipient{}{%
    {\RaggedRight\opencv@recipient\par}\vspace{14pt}}%
  {\raggedleft
    \ifdefempty\opencv@place{}{\opencv@place,\space}\opencv@letterdate\par}%
  \vspace{14pt}%
  \ifdefempty\opencv@subject{}{%
    {\color{accent}\cvstrong{\opencv@subject}\par}\vspace{12pt}}%
  \fontsize{10.5}{15}\selectfont
  \setlength\parskip{0.75em plus 0.2em}%
  \RaggedRight
  #1\par
}

\newcommand\closing[1]{%
  \par\vspace{0.5em}%
  \Needspace{6\baselineskip}%
  #1\par
  \ifdefempty\opencv@signature
    {\vspace{2.2em}}%
    {\vspace{0.2em}\includegraphics[height=1.4cm]{\opencv@signature}\par\vspace{0.1em}}%
  {\setlength\parskip{0pt}%
   \cvstrong{\opencv@first\space\opencv@last}\par}%
  \ifdefempty\opencv@enclosure{}{%
    \vspace{1.6em}%
    {\small\color{cvmuted}\opencv@str@enclosure: \opencv@enclosure\par}}%
}

% ------------------------------------------------------- language strings --
\def\opencv@str@cv{Curriculum Vitae}
\def\opencv@str@letter{Cover letter}
\def\opencv@str@enclosure{Enclosure}
\ifx\opencv@lang\opencv@nl
  \input{\opencv@dir opencv-nl.def}
\fi

\opencv@loadedtrue
\endinput
