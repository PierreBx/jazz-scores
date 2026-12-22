\version "2.25.12"
\include "realbook.ily"
\include "grid.ily"
\include "scales.ily"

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

%% The different chords of grid 1, and a scale for each.
chordsOne = \chordmode { c1:m7 f:m7 g:m7 }
scalesOne = #'(
  aeolian dorian phrygian
)

%% The different chords of grid 2, and a scale for each.
chordsTwo = \chordmode {
  c1:m7 f:m7 aes:7 g:7
}
scalesTwo = #'(
  dorian dorian lydian-dominant phrygian-dominant
)

%% The different chords of grid 3, and a scale for each.
chordsThree = \chordmode {
  c1:m7 c:7.9- f:m7 d:m7.5- g:7.9-
}
scalesThree = #'(
  dorian phrygian-dominant dorian locrian phrygian-dominant
)

%% The different chords of grid 4, and a scale for each.
chordsFour = \chordmode {
  c1:m7 d:m7.5- g:7.9- g:m7.5- c:7.9- f:m7 bes:7 es:maj7 aes:maj7 aes:7
}
scalesFour = #'(
  dorian locrian phrygian-dominant locrian phrygian-dominant dorian
  mixolydian ionian lydian lydian-dominant
)

%% The different chords of grid 5, and a scale for each.
chordsFive = \chordmode {
  c1:m6 d:m7.5- g:7.9- g:m7 fis:7 f:m7 bes:7 es:maj7 es:m7 aes:7 des:7
  es:7
}
scalesFive = #'(
  melodic-minor locrian-nat2 altered dorian lydian-dominant dorian
  mixolydian lydian dorian lydian-dominant lydian-dominant
  lydian-dominant
)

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
\markup \note "LISTEN" \wordwrap {
  Otis Rush, “Double Trouble” (1958). J.J. Johnson, “Minor Blues”, on “Proof
  Positive” (1964). Johnny Winter, “Life Is Hard”, on “Let Me In” (1991).
  Listen for the minor V in bar 9.
}

\markup \note "READING" \wordwrap {
  One box is one bar, and a dash means minor. A split box is two beats each,
  top left first. Numerals are counted from the
  major scale, so ♭VI in C minor is A♭ and ♭III is E♭. On the scale
  pages, the numbers under the notes are counted from the root of the chord.
}

\gridNumerals \gridOne
\markup \vspace #1
\markup \note "SCALES" \wordwrap {
  One set of seven notes for the whole grid, the natural minor scale of the
  key. It is called Dorian from IV and Phrygian from V.
}
\markup \note \with-color #blue-colour "BLUE NOTES" \wordwrap {
  In minor, the ♭3 is simply the 3rd of the key, so it is blue in every
  scale. The ♭5 is the added one: it wants to fall to 4 or rise to 5.
}
\markup \note \with-color #red-colour "AVOID" \wordwrap {
  The ♭6 on I–7, and the ♭2 and ♭6 on V–7. A blue note with a red number is
  both: over V–7, touch the ♭3 of the key and leave.
}

\pageBreak
\markup \sheet-title "ALL-MINOR BLUES" "(SCALES IN C, F AND G MINOR)" "SOLO PIANO"
\scaleLegend
\gridIn "C–" c \gridOne
\scalesIn c \chordsOne \scalesOne
\noPageBreak
\gridIn "F–" f \gridOne
\scalesIn f \chordsOne \scalesOne
\noPageBreak
\gridIn "G–" g \gridOne
\scalesIn g \chordsOne \scalesOne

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
\markup \note "LISTEN" \wordwrap {
  John Coltrane, “Mr. P.C.” (1959), fast, and “Equinox” (1960), slow. B.B.
  King, “The Thrill Is Gone” (1969): the same move from ♭VI to V in a soul
  setting.
}

\gridNumerals \gridTwo
\markup \vspace #1
\markup \note "SCALES" \wordwrap {
  Dorian on I–7 and IV–7. ♭VI7 takes Lydian dominant, and V7 takes Phrygian
  dominant, which is the harmonic minor scale of the key started on V.
}
\markup \note \with-color #blue-colour "BLUE NOTES" \wordwrap {
  ♭VI7 holds both blue notes: ♭3 of the key is its 5th, ♭5 is its ♭7. Bar 9
  is the bluest bar, so lean on them there.
}
\markup \note \with-color #red-colour "AVOID" \wordwrap {
  Only the 4th on V7, which is the key note. Dorian and Lydian dominant have
  no avoid note.
}

\pageBreak
\markup \sheet-title "CLASSIC MINOR BLUES" "(SCALES IN C, F AND G MINOR)" "SOLO PIANO"
\scaleLegend
\gridIn "C–" c \gridTwo
\scalesIn c \chordsTwo \scalesTwo
\noPageBreak
\gridIn "F–" f \gridTwo
\scalesIn f \chordsTwo \scalesTwo
\noPageBreak
\gridIn "G–" g \gridTwo
\scalesIn g \chordsTwo \scalesTwo

%% ----------------------------------------------------------------------

\pageBreak
\markup \sheet-title "II–V MINOR BLUES" "(MINOR BLUES 3 OF 5)" "INTERMEDIATE"

\markup \note "STYLE" \wordwrap {
  Hard bop, medium swing.
}
\markup \note "HISTORY" \wordwrap {
  In the 1950s, players brought bebop’s II V into the minor form, as they
  had done with the major blues.
}
\markup \note "HARMONY" \wordwrap {
  The minor II V has its own colours: II–7(♭5), then V7(♭9). Both share the
  ♭6 of the key (A♭ in C minor). In bar 4, I7(♭9) is
  the dominant of IV–7: the minor 3rd turns major and leads there.
}
\markup \note "LISTEN" \wordwrap {
  Dizzy Gillespie, “Birks’ Works” (1951). Art Farmer and Gigi Gryce, “Blue
  Lights”, on “When Farmer Met Gryce” (1955), with Freddie Redd on piano.
  Both bring II V into the minor blues.
}

\gridNumerals \gridThree
\markup \vspace #1
\markup \note "SCALES" \wordwrap {
  Locrian on II–7(♭5) and Phrygian dominant on V7(♭9) and I7(♭9). Play the
  harmonic minor scale of the target chord: it fits the whole II V.
}
\markup \note \with-color #blue-colour "BLUE NOTES" \wordwrap {
  The ♭3 of the key is in the scale of every chord except I7(♭9), where the
  major 3rd is the news. There, slide from the blue note up to the 3rd.
}
\markup \note \with-color #red-colour "AVOID" \wordwrap {
  The ♭2 on II–7(♭5) and the 4th on the dominants. On II–7(♭5) the avoid
  note is also the ♭3 of the key: blue head, red number, so keep it moving.
}

\pageBreak
\markup \sheet-title "II–V MINOR BLUES" "(SCALES IN C, F AND G MINOR)" "SOLO PIANO"
\scaleLegend
\gridIn "C–" c \gridThree
\scalesIn c \chordsThree \scalesThree
\noPageBreak
\gridIn "F–" f \gridThree
\scalesIn f \chordsThree \scalesThree
\noPageBreak
\gridIn "G–" g \gridThree
\scalesIn g \chordsThree \scalesThree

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
\markup \note "LISTEN" \wordwrap {
  Two close cousins rather than this exact grid. Miles
  Davis, “Solar” (1954): twelve bars in C minor, moving through other keys.
  Cannonball Adderley, “Autumn Leaves” (1958): the same cycle of 4ths.
}

\gridNumerals \gridFour
\markup \vspace #1
\markup \note "SCALES" \wordwrap {
  Bars 5 to 8 stay in one scale, the relative major: Dorian, Mixolydian,
  major and Lydian are four starting points for it. The minor II V pairs use
  Locrian, then Phrygian dominant.
}
\markup \note \with-color #blue-colour "BLUE NOTES" \wordwrap {
  The ♭3 of the key is the root of ♭IIIMaj7 and the 5th of ♭VIMaj7: stable
  notes. Save the ♭5 for I–7 and for ♭VI7 in bar 11, where it is the ♭7.
}
\markup \note \with-color #red-colour "AVOID" \wordwrap {
  The ♭2 on –7(♭5) chords, the 4th on V7, I7, ♭VII7
  and ♭IIIMaj7. ♭VIMaj7 has
  none, thanks to its ♯4.
}

\pageBreak
\markup \sheet-title "CYCLE MINOR BLUES" "(SCALES IN C MINOR)" "SOLO PIANO"
\scaleLegend
\gridIn "C–" c \gridFour
\scalesIn c \chordsFour \scalesFour

\pageBreak
\markup \sheet-title "CYCLE MINOR BLUES" "(SCALES IN F MINOR)" "SOLO PIANO"
\scaleLegend
\gridIn "F–" f \gridFour
\scalesIn f \chordsFour \scalesFour

\pageBreak
\markup \sheet-title "CYCLE MINOR BLUES" "(SCALES IN G MINOR)" "SOLO PIANO"
\scaleLegend
\gridIn "G–" g \gridFour
\scalesIn g \chordsFour \scalesFour

%% ----------------------------------------------------------------------

\pageBreak
\markup \sheet-title "MODERN MINOR BLUES" "(MINOR BLUES 5 OF 5)" "EXPERT"

\markup \note "STYLE" \wordwrap {
  Post-bop. Learn it slowly, left hand alone first.
}
\markup \note "HISTORY" \wordwrap {
  A study grid that brings Parker’s side-slips and Tadd Dameron’s “Lady
  Bird” turnaround into the minor blues.
}
\markup \note "HARMONY" \wordwrap {
  Tritone substitution: ♯IV7 replaces I7 in bar 4, and ♭II7 follows V7 in
  bar 10. Each falls a half step to its target. In bar 8, ♭III–7 ♭VI7 is a
  II V a half step above bar 9. The turnaround is I ♭III ♭VI ♭II. I–6 is the
  resting chord.
}
\markup \note "LISTEN" \wordwrap {
  Miles Davis, “Israel” (1949), and the Bill Evans Trio’s version on
  “Explorations” (1961): a minor blues that uses the same turnaround. Tadd
  Dameron, “Lady Bird” (1948): not a blues, but the source of that
  turnaround.
}

\gridNumerals \gridFive
\markup \vspace #1
\markup \note "SCALES" \wordwrap {
  Melodic minor gives almost everything: I–6, Locrian ♮2, altered and Lydian
  dominant are all modes of it. Lydian dominant fits every dominant that
  falls a half step.
}
\markup \note \with-color #blue-colour "BLUE NOTES" \wordwrap {
  ♯IV7 has the ♭5 of the key as its root, and ♭III–7 and ♭VI7 contain both
  blue notes. These substitutions sound bluesy because of that.
}
\markup \note \with-color #red-colour "AVOID" \wordwrap {
  Only the 4th on ♭VII7. The other scales are chosen because they have no
  avoid note, so any note can be held. That is the modern sound.
}

\pageBreak
\markup \sheet-title "MODERN MINOR BLUES" "(SCALES IN C MINOR)" "SOLO PIANO"
\scaleLegend
\gridIn "C–" c \gridFive
\scalesIn c \chordsFive \scalesFive

\pageBreak
\markup \sheet-title "MODERN MINOR BLUES" "(SCALES IN F MINOR)" "SOLO PIANO"
\scaleLegend
\gridIn "F–" f \gridFive
\scalesIn f \chordsFive \scalesFive

\pageBreak
\markup \sheet-title "MODERN MINOR BLUES" "(SCALES IN G MINOR)" "SOLO PIANO"
\scaleLegend
\gridIn "G–" g \gridFive
\scalesIn g \chordsFive \scalesFive
