\version "2.25.12"
\include "realbook.ily"
\include "grid.ily"

%% Each progression is written once, in C. The numerals and the other keys
%% are derived from it.

gridOne = \chordmode {
  c1:m7 c:m7 c:m7 c:m7
  f:m7 f:m7 c:m7 c:m7
  g:m7 f:m7 c:m7 c:m7
}

gridTwo = \chordmode {
  c1:m7 c:m7 c:m7 c:m7
  f:m7 f:m7 c:m7 c:m7
  aes:7 g:7 c:m7 g:7
}

gridThree = \chordmode {
  c1:m7 c:m7 c:m7 c:7.9-
  f:m7 f:m7 c:m7 c:m7
  d:m7.5- g:7.9- c:m7 d2:m7.5- g:7.9-
}

gridFour = \chordmode {
  c1:m7 d2:m7.5- g:7.9- c1:m7 g2:m7.5- c:7.9-
  f1:m7 f2:m7 bes:7 es1:maj7 aes:maj7
  d:m7.5- g:7.9- c2:m7 aes:7 d:m7.5- g:7.9-
}

gridFive = \chordmode {
  c1:m6 d2:m7.5- g:7.9- c1:m6 g2:m7 fis:7
  f1:m7 f2:m7 bes:7 es1:maj7 es2:m7 aes:7
  d1:m7.5- g2:7.9- des:7 c:m6 es:7 aes:7 des:7
}

%% ----------------------------------------------------------------------

\markup \sheet-title "ALL-MINOR BLUES" "(MINOR BLUES 1 OF 5)" "BASIC"

\markup \note "STYLE" \wordwrap {
  Slow blues, soul, modal jazz. Dark and calm.
}
\markup \note "HISTORY" \wordwrap {
  The minor blues is the major form with its chords darkened. Blues, gospel
  and soul players have long used it for laments, and its stillness suits
  modal playing.
}
\markup \note "HARMONY" \wordwrap {
  Only I, IV and V, all minor 7ths, and all from one natural minor scale.
  V–7 has no leading note, so bar 9 floats instead of pulling home. The blues
  scale of the key fits everywhere.
}

\markup \note "READING" \wordwrap {
  One box is one bar, and a dash means minor. A split box is two beats each,
  top left first. Numerals are counted from the
  major scale, so ♭VI in C minor is A♭ and ♭III is E♭.
}

\gridNumerals \gridOne
\gridIn "C–" c \gridOne
\gridIn "F–" f \gridOne
\gridIn "G–" g \gridOne

%% ----------------------------------------------------------------------

\pageBreak
\markup \sheet-title "CLASSIC MINOR BLUES" "(MINOR BLUES 2 OF 5)" "EASY"

\markup \note "STYLE" \wordwrap {
  Hard bop and minor swing, from slow to very fast. The minor grid to know
  first.
}
\markup \note "HISTORY" \wordwrap {
  John Coltrane’s “Mr. P.C.”, recorded in 1959 for “Giant Steps” and named
  after the bassist Paul Chambers, and his “Equinox” use this grid, usually
  staying on I–7 in bar 12.
}
\markup \note "HARMONY" \wordwrap {
  The event is bar 9: ♭VI7 falls a half step to V7. V7 is a true dominant,
  borrowed from harmonic minor, so its 3rd is the leading note. On ♭VI7,
  play the ♭7 as a ♯4 of the key: it resolves up to 5.
}

\gridNumerals \gridTwo
\gridIn "C–" c \gridTwo
\gridIn "F–" f \gridTwo
\gridIn "G–" g \gridTwo

%% ----------------------------------------------------------------------

\pageBreak
\markup \sheet-title "II–V MINOR BLUES" "(MINOR BLUES 3 OF 5)" "INTERMEDIATE"

\markup \note "STYLE" \wordwrap {
  Hard bop, medium swing.
}
\markup \note "HISTORY" \wordwrap {
  In the 1950s, players brought bebop’s II V into the minor form, as they
  had done with the major blues. For the mood, listen to Dizzy Gillespie’s
  “Birk’s Works” (1951), a
  minor blues in F minor.
}
\markup \note "HARMONY" \wordwrap {
  The minor II V has its own colours: II–7(♭5), then V7(♭9). Both share the
  ♭6 of the key (A♭ in C minor). In bar 4, I7(♭9) is
  the dominant of IV–7: the minor 3rd turns major and leads there.
}

\gridNumerals \gridThree
\gridIn "C–" c \gridThree
\gridIn "F–" f \gridThree
\gridIn "G–" g \gridThree

%% ----------------------------------------------------------------------

\pageBreak
\markup \sheet-title "CYCLE MINOR BLUES" "(MINOR BLUES 4 OF 5)" "ADVANCED"

\markup \note "STYLE" \wordwrap {
  Hard bop to modern jazz. It sounds like a minor standard folded into
  twelve bars.
}
\markup \note "HISTORY" \wordwrap {
  A study grid that uses the harmony of minor standards. It is not taken
  from one tune, but each device in it is common in jazz since bebop.
}
\markup \note "HARMONY" \wordwrap {
  From bar 5 the roots move in 4ths through the whole key: IV, ♭VII, ♭III,
  ♭VI, II, V, I. Bars 6 and 7 are a II V I in the relative major (E♭ in C
  minor). Bars 2 and 4 use minor II V pairs, to I and to IV.
}

\gridNumerals \gridFour
\gridIn "C–" c \gridFour
\gridIn "F–" f \gridFour
\gridIn "G–" g \gridFour

%% ----------------------------------------------------------------------

\pageBreak
\markup \sheet-title "MODERN MINOR BLUES" "(MINOR BLUES 5 OF 5)" "EXPERT"

\markup \note "STYLE" \wordwrap {
  Post-bop. Learn it slowly, left hand alone first.
}
\markup \note "HISTORY" \wordwrap {
  A study grid that brings Parker’s side-slips and Tadd Dameron’s “Lady
  Bird” turnaround into the minor blues. For an early minor blues with
  adventurous harmony, listen to John Carisi’s “Israel”, recorded by Miles
  Davis in 1949.
}
\markup \note "HARMONY" \wordwrap {
  Tritone substitution: ♯IV7 replaces I7 in bar 4, and ♭II7 follows V7 in
  bar 10. Each falls a half step to its target. In bar 8, ♭III–7 ♭VI7 is a
  II V a half step above bar 9. The turnaround is I ♭III ♭VI ♭II. I–6 is the
  resting chord.
}

\gridNumerals \gridFive
\gridIn "C–" c \gridFive
\gridIn "F–" f \gridFive
\gridIn "G–" g \gridFive
