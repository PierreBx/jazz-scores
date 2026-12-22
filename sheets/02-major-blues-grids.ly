\version "2.25.12"
\include "realbook.ily"
\include "grid.ily"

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

\markup \note "READING" \wordwrap {
  One box is one bar. A split box is two beats each,
  top left first. The first grid is in numerals: I is the key you are in.
  A dash means minor, so II–7 is D–7 in C.
}

\gridNumerals \gridOne
\gridIn "C" c \gridOne
\gridIn "F" f \gridOne
\gridIn "G" g \gridOne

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

\gridNumerals \gridTwo
\gridIn "C" c \gridTwo
\gridIn "F" f \gridTwo
\gridIn "G" g \gridTwo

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

\gridNumerals \gridThree
\gridIn "C" c \gridThree
\gridIn "F" f \gridThree
\gridIn "G" g \gridThree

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

\gridNumerals \gridFour
\gridIn "C" c \gridFour
\gridIn "F" f \gridFour
\gridIn "G" g \gridFour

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

\gridNumerals \gridFive
\gridIn "C" c \gridFive
\gridIn "F" f \gridFive
\gridIn "G" g \gridFive
