\version "2.25.12"
\include "realbook.ily"
\include "grid.ily"
\include "scales.ily"
\include "voicings.ily"
\include "outside.ily"

%% Swing Blues, the third grid of 02-major-blues-grids.ly.
swingBlues = \chordmode {
  c1:7 f:7 c:7 c:7
  f:7 fis:dim7 c:7 a:7
  d:m7 g:7 c:7 d2:m7 g:7
}

colourScales = #(list
  (list "1. HALF-WHOLE DIMINISHED" #{ { c' des' ees' e' fis' g' a' bes' } #})
  (list "2. WHOLE TONE" #{ { c' d' e' fis' gis' bes' } #})
  (list "3. ALTERED" #{ { c' des' ees' e' ges' aes' bes' } #})
  (list "4. MINOR PENTATONIC, A HALF STEP UP" #{ { cis' e' fis' gis' b' } #}))

%% Title, chords, their scale types (for the shells), melody, and the keys in
%% which the melody moves down rather than up (3 is F, 4 is G).
lickLineOne = #(list
  (list "1. DIMINISHED, BAR 8" #{ \chordmode { a1:7 d:m7 } #}
    '(phrygian-dominant dorian)
    #{ { a'8\out c'' bes' cis'' c'' dis'' cis'' e''\in | f''4 d''8 c'' a'4 r } #}
    '(4))
  (list "2. WHOLE TONE, BAR 4" #{ \chordmode { c1:7 f:7 } #}
    '(mixolydian mixolydian)
    #{ { c''8\out e'' d'' fis'' e'' gis'' fis'' bes''\in | a''4 f''8 ees'' c''4 r } #}
    '(3 4)))

lickLineTwo = #(list
  (list "3. ALTERED, BAR 4" #{ \chordmode { c1:7 f:7 } #}
    '(mixolydian mixolydian)
    #{ { c''8\out des'' ees'' e'' fis'' aes'' bes'' aes''\in | a''4 g''8 f'' d''4 r } #}
    '(3 4))
  (list "4. ALTERED, BAR 10" #{ \chordmode { g1:7 c:7 } #}
    '(mixolydian mixolydian)
    #{ { f''8\out ees'' des'' b' bes' aes' g' f'\in | e'4 g'8 a' c''4 r } #}
    '(4)))

lickLineThree = #(list
  (list "5. SIDE-SLIP, BAR 7" #{ \chordmode { c1:7 a:7 } #}
    '(mixolydian phrygian-dominant)
    #{ { c''8 ees'' f'' g'' cis''\out e'' fis'' gis''\in | g''4 e''8 cis'' a'4 r } #}
    '(3 4))
  (list "6. SIDE-SLIP, BAR 11" #{ \chordmode { c1:7 d2:m7 g:7 } #}
    '(mixolydian dorian mixolydian)
    #{ { g''8 f'' ees'' c'' gis''\out fis'' e'' cis''\in | c''4 a'8 c'' b'4 r } #}
    '(3 4)))

\markup \sheet-title "PLAYING OUTSIDE" "(ON SWING BLUES)" "ADVANCED"

\markup \note "THE IDEA" \wordwrap {
  Playing out means leaving the chord of the moment for a beat or a bar, then
  coming back. The blues already bends its key, with ♭3 against a major 3rd,
  so the blues scale alone surprises nobody. You need notes the ear cannot
  place, then a landing it can.
}
\markup \note "THE RETURN" \wordwrap {
  The landing is what makes the outside notes sound intended. Aim for the 3rd
  or 7th of the next chord, on beat 1, a half step away from the note
  before it. Choose the landing first, then the way to it.
}
\markup \vspace #0.3
\gridNumerals \swingBlues
\markup \vspace #0.3
\markup \note "WHERE" \wordwrap {
  Bar 4 is the best place to start: I7 wants to become the dominant of IV7.
  Bars 8 and 10 also pull forward, to II–7 and to I7. In bars 7 and 11 the
  chord is at rest, so slip sideways. Bars 1, 5 and 9 are for landing: play
  them clearly inside.
}
\markup \note "WAYS OUT" \column {
  \wordwrap { 1. Half-whole diminished. Tense, but it keeps the 3rd, 5th, 6th and
    ♭7 of the chord. }
  \wordwrap { 2. Whole tone. Floating, with a ♯4 and a ♯5. It has only six notes
    and no half steps. }
  \wordwrap { 3. Altered. Every note that can be bent is bent. It has the same
    notes as the Lydian dominant scale a ♭5 away, the tritone substitute. }
  \wordwrap { 4. Side-slip. Minor pentatonic a half step up: the furthest out,
    with no note in common with the minor pentatonic of I. }
}
\markup \note "HOW" \wordwrap {
  Play a strong, simple shape. Keep the rhythm steady and the left-hand shells
  inside, so that the listener always hears the chord you left. A phrase
  repeated a half step up is convincing because its shape is familiar.
}
\markup \note "HOW OFTEN" \wordwrap {
  Once per chorus at first, and never in the first chorus. It surprises only
  if everything around it is inside.
}
\markup \note "PRACTISE" \wordwrap {
  Learn one lick, slowly, with its shells. Then play a whole chorus and put it
  in its bar. Then keep the landing note and invent your own way to it. Move
  to the next lick when you can land without thinking.
}
\markup \note "LISTEN" \wordwrap {
  John Coltrane Quartet, “Bessie’s Blues”, on “Crescent” (1964). In the piano
  solo, McCoy Tyner uses substitute harmonies and plays outside the chord.
}

\pageBreak
\markup \sheet-title "PLAYING OUTSIDE" "(SCALES AND LICKS IN C)" "SOLO PIANO"
\outsideLegend
\markup \vspace #0.4
\markup \heading "A" "FOUR WAYS OUT OF C7"
\outsideScalesIn c \colourScales
\markup \vspace #0.4
\markup \heading "B" "SIX LICKS, OUT AND BACK"
\licksIn c \lickLineOne
\licksIn c \lickLineTwo
\licksIn c \lickLineThree

\pageBreak
\markup \sheet-title "PLAYING OUTSIDE" "(SCALES AND LICKS IN F)" "SOLO PIANO"
\outsideLegend
\markup \vspace #0.4
\markup \heading "A" "FOUR WAYS OUT OF F7"
\outsideScalesIn f \colourScales
\markup \vspace #0.4
\markup \heading "B" "SIX LICKS, OUT AND BACK"
\licksIn f \lickLineOne
\licksIn f \lickLineTwo
\licksIn f \lickLineThree

\pageBreak
\markup \sheet-title "PLAYING OUTSIDE" "(SCALES AND LICKS IN G)" "SOLO PIANO"
\outsideLegend
\markup \vspace #0.4
\markup \heading "A" "FOUR WAYS OUT OF G7"
\outsideScalesIn g \colourScales
\markup \vspace #0.4
\markup \heading "B" "SIX LICKS, OUT AND BACK"
\licksIn g \lickLineOne
\licksIn g \lickLineTwo
\licksIn g \lickLineThree
