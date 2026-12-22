\version "2.25.12"
\include "realbook.ily"
\include "grid.ily"
\include "scales.ily"
\include "voicings.ily"

%% Each progression is written once, in C. The numerals and the other keys
%% are derived from it.

gridOne = \chordmode {
  c1 c c c:7
  f:7 f:7 c c
  g:7 g:7 c c
}

gridTwo = \chordmode {
  c1:7 f:7 c:7 c:7
  f:7 f:7 c:7 c:7
  g:7 f:7 c:7 g:7
}

gridThree = \chordmode {
  c1:7 f:7 c:7 c:7
  f:7 fis:dim7 c:7 a:7
  d:m7 g:7 c:7 d2:m7 g:7
}

gridFour = \chordmode {
  c1:7 f2:7 fis:dim7 c1:7 g2:m7 c:7
  f1:7 fis:dim7 c:7 e2:m7.5- a:7.9-
  d1:m7 g:7 e2:m7 a:7 d:m7 g:7
}

gridFive = \chordmode {
  c1:maj7 b2:m7.5- e:7 a:m7 d:7 g:m7 c:7
  f1:7 f2:m7 bes:7 e:m7 a:7 es:m7 aes:7
  d1:m7 g:7 c2:maj7 a:7 d:m7 g:7
}

%% The different chords of grid 1, and a scale for each.
chordsOne = \chordmode { c1 c:7 f:7 g:7 }
scalesOne = #'(
  pentatonic mixolydian mixolydian mixolydian
)

%% The different chords of grid 2, and a scale for each.
chordsTwo = \chordmode {
  c1:7 f:7 g:7
}
scalesTwo = #'(
  mixolydian mixolydian mixolydian
)

%% The different chords of grid 3, and a scale for each.
chordsThree = \chordmode {
  c1:7 f:7 fis:dim7 a:7 d:m7 g:7
}
scalesThree = #'(
  mixolydian mixolydian diminished phrygian-dominant dorian mixolydian
)

%% The different chords of grid 4, and a scale for each.
chordsFour = \chordmode {
  c1:7 f:7 fis:dim7 g:m7 e:m7.5- a:7.9- d:m7 g:7 e:m7 a:7
}
scalesFour = #'(
  mixolydian mixolydian diminished dorian locrian phrygian-dominant
  dorian mixolydian phrygian phrygian-dominant
)

%% The different chords of grid 5, and a scale for each.
chordsFive = \chordmode {
  c1:maj7 b:m7.5- e:7 a:m7 d:7 g:m7 c:7 f:7 f:m7 bes:7 e:m7 a:7 es:m7
  aes:7 d:m7 g:7
}
scalesFive = #'(
  ionian locrian phrygian-dominant dorian mixolydian dorian mixolydian
  mixolydian dorian lydian-dominant dorian phrygian-dominant dorian
  lydian-dominant dorian mixolydian
)

%% ----------------------------------------------------------------------

\markup \sheet-title "THREE-CHORD BLUES" "(MAJOR BLUES 1 OF 5)" "BASIC"

\markup \note "STYLE" \wordwrap {
  Early blues, folk blues, New Orleans repertoire. Play it slow, with plenty
  of space.
}
\markup \note "HISTORY" \wordwrap {
  The blues took shape around 1900 and reached sheet music in the 1910s.
  W.C. Handy’s “St. Louis Blues” dates from 1914. This is the bare frame
  that every other grid here decorates.
}
\markup \note "HARMONY" \wordwrap {
  Three lines of four bars: home (I), away to IV and back, then V and home.
  I7 in bar 4
  is the signpost: its ♭7 pulls down into the 3rd of IV.
}
\markup \note "LISTEN" \wordwrap {
  Memphis Minnie and Kansas Joe McCoy, “When the Levee Breaks” (1929).
  Robert Johnson, “Walking Blues” (1936). Billie Holiday, “Billie’s Blues”
  (1936). All three hold V through bars 9 and 10.
}

\markup \note "READING" \wordwrap {
  One box is one bar. A split box is two beats each,
  top left first. The first grid is in numerals: I is the key you are in.
  A dash means minor, so II–7 is D–7 in C. On the scale
  pages, the numbers under the notes are counted from the root of the chord.
}

\gridNumerals \gridOne
\markup \vspace #1
\markup \note "SCALES" \wordwrap {
  Major pentatonic on the plain I: five safe notes. Mixolydian on every 7th
  chord: a major scale with a ♭7.
}
\markup \note \with-color #blue-colour "BLUE NOTES" \wordwrap {
  The blue notes are the ♭3 and ♭5 of the key, and they stay the same over
  all the chords: E♭ and G♭ in C. Slide them up or down into a neighbour. On
  IV7 the ♭3 of the key is the ♭7 of the chord, so there you can hold it.
}
\markup \note \with-color #red-colour "AVOID" \wordwrap {
  On a 7th chord, avoid the 4th: it sits a half step above the 3rd and blurs
  it. Use it to pass between 3 and 5.
}

\pageBreak
\markup \sheet-title "THREE-CHORD BLUES" "(SCALES IN C, F AND G)" "SOLO PIANO"
\scaleLegend
\gridIn "C" c \gridOne
\scalesIn c \chordsOne \scalesOne
\noPageBreak
\gridIn "F" f \gridOne
\scalesIn f \chordsOne \scalesOne
\noPageBreak
\gridIn "G" g \gridOne
\scalesIn g \chordsOne \scalesOne

%% ----------------------------------------------------------------------

\pageBreak
\markup \sheet-title "QUICK-CHANGE BLUES" "(MAJOR BLUES 2 OF 5)" "EASY"

\markup \note "STYLE" \wordwrap {
  Shuffle, Chicago blues, rhythm and blues, rock and roll. Medium tempo,
  strong backbeat.
}
\markup \note "HISTORY" \wordwrap {
  The common language of blues bands after the Second World War, and still
  the usual grid at a blues jam. It is also the harmony of “Six-Note Blues”
  on the blues scale sheet, except for its last bar, which is split.
}
\markup \note "HARMONY" \wordwrap {
  Every chord is now a dominant 7th that does not need to resolve: that is
  the blues sound. IV7 comes early, in bar 2 (the quick change). Bar 10
  steps down from V7 to IV7, and V7 in bar 12 turns the form around.
}
\markup \note "LISTEN" \wordwrap {
  Robert Johnson, “Sweet Home Chicago” (1936). Bo Diddley, “Before You
  Accuse Me” (1957). Elmore James, “The Sky Is Crying” (1959), slow enough
  to hear every change.
}

\gridNumerals \gridTwo
\markup \vspace #1
\markup \note "SCALES" \wordwrap {
  One Mixolydian scale per chord. From I7 to IV7 only one note changes: 3
  becomes ♭3 of the key (E to E♭ in C). Aim for it in bar 2.
}
\markup \note \with-color #blue-colour "BLUE NOTES" \wordwrap {
  The ♭3 and ♭5 of the key work over all three chords. The ♭3 is at home on
  IV7. Over V7 both are pure tension, so keep them short.
}
\markup \note \with-color #red-colour "AVOID" \wordwrap {
  The 4th of each chord. On V7 the 4th is the key note itself: landing on it
  gives the resolution away too early.
}

\pageBreak
\markup \sheet-title "QUICK-CHANGE BLUES" "(SCALES IN C, F AND G)" "SOLO PIANO"
\scaleLegend
\gridIn "C" c \gridTwo
\scalesIn c \chordsTwo \scalesTwo
\noPageBreak
\gridIn "F" f \gridTwo
\scalesIn f \chordsTwo \scalesTwo
\noPageBreak
\gridIn "G" g \gridTwo
\scalesIn g \chordsTwo \scalesTwo

%% ----------------------------------------------------------------------

\pageBreak
\markup \sheet-title "SWING BLUES" "(MAJOR BLUES 3 OF 5)" "INTERMEDIATE"

\markup \note "STYLE" \wordwrap {
  Jazz blues, medium swing. This is the grid to know first for a jam
  session.
}
\markup \note "HISTORY" \wordwrap {
  Jazz players kept the blues form but wanted the harmony to move towards
  its cadence. Riff blues such as Count Basie’s “One O’Clock Jump” (1937)
  are the place to hear the swing feel.
}
\markup \note "HARMONY" \wordwrap {
  II–7 V7 replaces V7 IV7 in bars 9 and 10. VI7 in bar 8 is the dominant of
  II. In bar 6, ♯IV°7 is IV7 with its root raised a half step: the bass
  climbs IV, ♯IV, then lands on the 5th of I7.
}
\markup \note "LISTEN" \wordwrap {
  Duke Ellington, “Jeep’s Blues”, on “Ellington at Newport” (1956).
  Thelonious Monk, “Blue Monk” (1954), with the diminished chord in bar 6.
  Oscar Peterson, “C Jam Blues”, on “Night Train” (1962).
}

\gridNumerals \gridThree
\markup \vspace #1
\markup \note "SOLO" \wordwrap {
  Two ways to improvise, and good players mix them. The first is one blues
  scale, that of I, over everything: best in bars 1 to 4, 7 and 11. The
  second is to follow each chord: best in bar 6 and bars 8 to 10, where the
  harmony moves. Start by landing on the 3rd of each new chord on beat 1.
}
\markup \note "SCALES" \wordwrap {
  The diminished scale (whole step, half step) on ♯IV°7, Phrygian dominant
  on VI7, which carries the ♭2 and ♭6 that lead to II, and Dorian on II–7.
}
\markup \note \with-color #blue-colour "BLUE NOTES" \wordwrap {
  The ♭3 and ♭5 of the key, added only on I7 and IV7, where they sound best.
  ♯IV°7 already contains both: its root is the ♭5 and its °7 is the ♭3, so
  there you can hold them.
}
\markup \note \with-color #red-colour "AVOID" \wordwrap {
  The 4th on every 7th chord. Dorian and diminished have none. The ♭2 and ♭6
  on VI7 are not avoid notes: a dominant that resolves wants that tension.
}
\markup \note "LEFT HAND" \wordwrap {
  Shells are the root with the 7th or the 3rd. They carry the bass, so use
  them when you play alone. Rootless voicings have the 3rd or 7th at the
  bottom, then the 9th with the 13th or 5th (♭9 and ♭13 on VI7; ♯IV°7 is
  the plain chord). Use them with a bass player.
}
\markup \note "PRACTISE" \wordwrap {
  Shells alone, then rootless alone, until you no longer read them. Next,
  shells in the left hand with rootless an octave higher in the right. Last,
  solo over the shells. Then replace the whole notes with a rhythm: beat 1
  and the “and” of 2.
}

\pageBreak
\markup \sheet-title "SWING BLUES" "(SCALES AND VOICINGS IN C)" "SOLO PIANO"
\clearScaleLegend
\gridIn "C" c \gridThree
\clearScalesIn c \chordsThree \scalesThree #'(1 2)
\noPageBreak
\voicingsIn c \gridThree \chordsThree \scalesThree

\pageBreak
\markup \sheet-title "SWING BLUES" "(SCALES AND VOICINGS IN F)" "SOLO PIANO"
\clearScaleLegend
\gridIn "F" f \gridThree
\clearScalesIn f \chordsThree \scalesThree #'(1 2)
\noPageBreak
\voicingsIn f \gridThree \chordsThree \scalesThree

\pageBreak
\markup \sheet-title "SWING BLUES" "(SCALES AND VOICINGS IN G)" "SOLO PIANO"
\clearScaleLegend
\gridIn "G" g \gridThree
\clearScalesIn g \chordsThree \scalesThree #'(1 2)
\noPageBreak
\voicingsIn g \gridThree \chordsThree \scalesThree

%% ----------------------------------------------------------------------

\pageBreak
\markup \sheet-title "BEBOP BLUES" "(MAJOR BLUES 4 OF 5)" "ADVANCED"

\markup \note "STYLE" \wordwrap {
  Bebop and hard bop, medium to fast. Two chords in a bar become normal.
}
\markup \note "HISTORY" \wordwrap {
  New York, mid 1940s. Charlie Parker’s “Billie’s Bounce” and “Now’s the
  Time” (both 1945) and later Sonny Rollins’s “Tenor Madness” (1956) are
  played on close relatives of this grid.
}
\markup \note "HARMONY" \wordwrap {
  Dominants get their own II: V–7 I7 leads to IV in bar 4, and III–7(♭5)
  VI7(♭9) leads to II in bar 8. In bar 11, III–7 stands in for I. The last
  two bars are the III VI II V turnaround.
}
\markup \note "LISTEN" \wordwrap {
  Charlie Parker, “Billie’s Bounce” (1945). Thelonious Monk, “Straight, No
  Chaser” (1951). Sonny Rollins with John Coltrane, “Tenor Madness” (1956),
  with Red Garland on piano.
}

\gridNumerals \gridFour
\markup \vspace #1
\markup \note "SCALES" \wordwrap {
  Think in pairs: V–7 I7 is one scale (Dorian and Mixolydian share their
  notes). So do II–7 V7. III–7(♭5) VI7(♭9) is a minor II V, with Locrian
  then Phrygian dominant.
}
\markup \note \with-color #blue-colour "BLUE NOTES" \wordwrap {
  Use them as a colour, not everywhere: strongest on I7, IV7 and ♯IV°7. Over
  the II V pairs of bars 8 to 12, play the changes and add a blue note at
  the end of the phrase.
}
\markup \note \with-color #red-colour "AVOID" \wordwrap {
  The 4th on 7th chords, the ♭2 on III–7(♭5), and both ♭2 and ♭6 on III–7,
  all a half step above a chord tone.
}

\pageBreak
\markup \sheet-title "BEBOP BLUES" "(SCALES IN C)" "SOLO PIANO"
\scaleLegend
\gridIn "C" c \gridFour
\scalesIn c \chordsFour \scalesFour

\pageBreak
\markup \sheet-title "BEBOP BLUES" "(SCALES IN F)" "SOLO PIANO"
\scaleLegend
\gridIn "F" f \gridFour
\scalesIn f \chordsFour \scalesFour

\pageBreak
\markup \sheet-title "BEBOP BLUES" "(SCALES IN G)" "SOLO PIANO"
\scaleLegend
\gridIn "G" g \gridFour
\scalesIn g \chordsFour \scalesFour

%% ----------------------------------------------------------------------

\pageBreak
\markup \sheet-title "BIRD BLUES" "(MAJOR BLUES 5 OF 5)" "EXPERT"

\markup \note "STYLE" \wordwrap {
  Advanced bebop. The form is still twelve bars, but it moves like a
  standard.
}
\markup \note "HISTORY" \wordwrap {
  Named after Charlie “Bird” Parker, who recorded “Blues for Alice” in F in
  August 1951. “Confirmation” opens with the same kind of descent.
}
\markup \note "HARMONY" \wordwrap {
  I is now a Maj7. Bars 2 to 4 are a chain of II V pairs falling to IV in
  bar 5. Then the pairs slide down: IV–7 ♭VII7, III–7 VI7, ♭III–7 ♭VI7, and
  II–7 in bar 9. Keep bars 1, 5 and 9 in view: I, IV and II are the pillars.
}
\markup \note "LISTEN" \wordwrap {
  Charlie Parker, “Blues for Alice” (1951). Kenny Burrell and John Coltrane,
  “Freight Trane” (1958), written by its pianist, Tommy Flanagan: from bar 5
  it is very close to this grid.
}

\gridNumerals \gridFive
\markup \vspace #1
\markup \note "SCALES" \wordwrap {
  Dorian on each II, Mixolydian on most Vs. ♭VII7 and ♭VI7 do not fall a 5th
  here, so they take Lydian dominant, with a ♯4. At tempo, one scale per II
  V pair is enough.
}
\markup \note \with-color #blue-colour "BLUE NOTES" \wordwrap {
  Some chords contain them. On ♭III–7 and ♭VI7 both blue notes are in the
  scale, which makes bar 8 the place for a blues phrase. On II7 the ♭5 of
  the key is the major 3rd, written ♯.
}
\markup \note \with-color #red-colour "AVOID" \wordwrap {
  The 4th on IMaj7 and on Mixolydian or Phrygian dominant chords, and the ♭2
  on VII–7(♭5). Lydian dominant raises the 4th, so nothing is left to avoid.
}

\pageBreak
\markup \sheet-title "BIRD BLUES" "(SCALES IN C)" "SOLO PIANO"
\scaleLegend
\gridIn "C" c \gridFive
\scalesIn c \chordsFive \scalesFive

\pageBreak
\markup \sheet-title "BIRD BLUES" "(SCALES IN F)" "SOLO PIANO"
\scaleLegend
\gridIn "F" f \gridFive
\scalesIn f \chordsFive \scalesFive

\pageBreak
\markup \sheet-title "BIRD BLUES" "(SCALES IN G)" "SOLO PIANO"
\scaleLegend
\gridIn "G" g \gridFive
\scalesIn g \chordsFive \scalesFive
