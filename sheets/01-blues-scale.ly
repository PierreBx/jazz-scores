\version "2.25.12"
\include "realbook.ily"

%% ==========================================================================
%% Music
%% ==========================================================================

%% One line of the twelve-key section, built from the seven notes
%% 1  b3  4  #4  b5  5  b7 , written in the right hand's octave.
%% #4 is used going up, b5 going down.
#(define (key-line notes shell rh-fingers lh-fingers)
   (let* ((ps (map (lambda (m) (ly:music-property m 'pitch))
                (extract-named-music notes 'NoteEvent)))
          (up8 (lambda (p) (ly:pitch-transpose p (ly:make-pitch 1 0 0))))
          (down8 (lambda (p) (ly:pitch-transpose p (ly:make-pitch -1 0 0))))
          (deg (lambda (n) (list-ref ps n)))
          (note (lambda (p len dots . arts)
                  (make-music 'NoteEvent 'pitch p
                    'duration (ly:make-duration len dots)
                    'articulations arts)))
          (finger (lambda (n) (make-music 'FingeringEvent 'digit n)))
          (tie (make-music 'TieEvent))
          (rest (lambda (len) (make-music 'RestEvent
                                'duration (ly:make-duration len))))
          (rising (list (deg 0) (deg 1) (deg 2) (deg 3) (deg 5) (deg 6)
                    (up8 (deg 0))))
          (scale (lambda (shift fingers)
                   (append
                    (map (lambda (p f) (note (shift p) 3 0 (finger f)))
                      rising fingers)
                    (list (note (shift (deg 6)) 3 0)
                      (note (shift (deg 5)) 3 0) (note (shift (deg 4)) 3 0)
                      (note (shift (deg 2)) 3 0) (note (shift (deg 1)) 3 0)
                      (note (shift (deg 0)) 1 0)))))
          (chord (lambda (len)
                   (make-music 'EventChord 'elements
                     (map (lambda (m)
                            (note (ly:music-property m 'pitch) len 0))
                       (extract-named-music shell 'NoteEvent)))))
          (lick (list (rest 3) (note (deg 1) 3 0) (note (deg 2) 3 0)
                  (note (deg 3) 3 0) (note (deg 5) 2 0)
                  (note (deg 6) 3 0) (note (deg 5) 3 0 tie)
                  (note (deg 5) 3 0) (note (deg 2) 3 0) (note (deg 1) 3 0)
                  (note (deg 0) 3 0 tie) (note (deg 0) 2 0) (rest 2))))
     (cons
      (make-sequential-music
       (append (scale identity rh-fingers) lick))
      (make-sequential-music
       (append (scale down8 lh-fingers)
         (list (chord 0) (chord 1) (rest 1)))))))

whiteRH = #'(1 2 3 4 1 2 3)
whiteLH = #'(5 4 3 2 1 2 1)
blackRH = #'(2 3 4 1 2 3 4)
blackLH = #'(4 3 2 1 4 3 2)
bRH = #'(1 2 3 1 2 3 4)

keyScore =
#(define-scheme-function (name chord notes shell rh lh)
   (markup? ly:music? ly:music? ly:music? list? list?)
   (let ((line (key-line notes shell rh lh)))
     #{
       \score {
         <<
           \new ChordNames { $chord }
           \new PianoStaff \with { instrumentName = $name } <<
             \new Staff { \clef treble \time 4/4 $(car line) \bar "||" }
             \new Staff { \clef bass \time 4/4 $(cdr line) \bar "||" }
           >>
         >>
         \layout {
           indent = 17\mm
           \context { \Staff \omit TimeSignature }
           \context { \Score
             \override SpacingSpanner.base-shortest-duration =
               #(ly:make-moment 1/8) }
           \context { \PianoStaff
             \override StaffGrouper.staff-staff-spacing =
               #'((basic-distance . 8.5) (minimum-distance . 7.5) (padding . 0.6)) }
         }
       }
     #}))

keyName =
#(define-scheme-function (txt) (markup?)
   #{ \markup \override #'(box-padding . 0.5) \override #'(thickness . 2)
      \box \fontsize #4 $txt #})

%% Twelve-bar blues in F
bluesChords = \chordmode {
  f1:7 bes:7 f:7 f:7
  bes:7 bes:7 f:7 f:7
  c:7 bes:7 f:7 f2:7 c:7
}

chorusRH = {
  r8 c''8 es'' c'' b' bes' as' f' | as'4 f'8 as'~ as'4 r |
  r8 c''8 es'' c'' b' bes' as' f' | as'4 as'8 f'~ f'4 r | \break
  r8 c''8 es'' c'' b' bes' as' f' | as'4 bes'8 as'~ as'4 r |
  c''8 es'' f''4 es''8 c'' b' bes' | as' f' as'4 f' r | \break
  r8 bes' b' c''~ c'' es'' c'' bes' | as' bes' as' f'~ f'4 r |
  f'8 as' bes' b' c'' es'' c''4 | f'2 r \bar "|."
}

fShell = { <f, es>4. q8 r2 }
bShell = { <bes, d>4. q8 r2 }
cShell = { <c e>4. q8 r2 }
chorusLH = {
  \fShell \bShell \fShell \fShell
  \bShell \bShell \fShell \fShell
  \cShell \bShell \fShell <f, es>2 <c e>
}

%% ==========================================================================
%% Page 1: the scale and how to practise it
%% ==========================================================================

\markup \sheet-title "THE BLUES SCALE" "(PRACTICE SHEET)" "SOLO PIANO"

\markup \heading "A" "SIX NOTES, ONE SOUND"
\markup \vspace #0.3
\score {
  <<
    \new ChordNames \chordmode { c1:7 s2. }
    \new Staff {
      \clef treble \omit Staff.TimeSignature \cadenzaOn
      c'4 es' f' fis' g' bes' c'' \bar "|."
    }
    \addlyrics { "1" "♭3" "4" "♯4" "5" "♭7" "8" }
  >>
  \layout {
    \context { \Lyrics \override LyricText.font-size = 2 }
  }
}
\markup \tip \wordwrap { It is the minor pentatonic scale (1 ♭3 4 5 ♭7) plus one
  passing note between 4 and 5. }
\markup \tip \wordwrap { It has two blue notes, ♭3 and ♭5. The ♭3 rubs against the major
  3rd of the chord underneath (E♭ against the E of C7). That clash is the blues
  sound, so do not correct it. }
\markup \tip \wordwrap { The ♭5 is written ♯4 going up and ♭5 going down. When
  that would give an awkward name such as C♭ or a double flat, this sheet uses the
  simpler one. }

\markup \vspace #0.5
\markup \heading "B" "ONLY THREE FINGERINGS TO LEARN"
\markup \vspace #0.5
\markup \fontsize #1 \fill-line { \override #'(baseline-skip . 3.4) \override #'(padding . 5) \column { \table #'(-1 0 0) {
  \underline "KEYS" \underline "RIGHT HAND, UP" \underline "LEFT HAND, UP"
  "C  F  G  D  A  E" "1 2 3 4 – 1 2 3" "5 4 3 2 1 – 2 1"
  "B♭  E♭  A♭  C♯  F♯" "2 3 4 – 1 2 3 4" "4 3 2 1 – 4 3 2"
  "B" "1 2 3 – 1 2 3 4" "4 3 2 1 – 4 3 2"
} } }
\markup \vspace #0.4
\markup \tip \wordwrap { The dash is where the hand moves. Come down with the same
  fingers in reverse. }
\markup \tip \wordwrap { White-key roots move at the 5th. Black-key roots, and B, move
  around the ♭5, which is always a white key there. }

\markup \vspace #0.5
\markup \heading "C" "HOW TO PRACTISE"
\markup \vspace #0.3
\markup \tip \wordwrap { One key a day, in the order of the next two pages. Each key moves
  up a 4th, as many jazz progressions do. }
\markup \tip \wordwrap { Hands separately at 60, then together. Add 5 to the metronome
  only after three clean passes in a row. }
\markup \tip \wordwrap { Then swing it: long-short eighths, with a light accent on the
  off-beats. Put the metronome on 2 and 4. }
\markup \tip \wordwrap { Play the two-bar lick that follows each scale, then answer it with
  two bars of your own, using only the six notes. }
\markup \tip \wordwrap { Leave rests. A phrase that breathes says more than a scale played
  up and down. }
\markup \tip \wordwrap { Sing the line while you play it. If you cannot sing it, your
  fingers are choosing the notes instead of your ear. }

\pageBreak

%% ==========================================================================
%% Pages 2 and 3: twelve keys, in fourths
%% ==========================================================================

\markup \sheet-title "THE BLUES SCALE IN 12 KEYS" "SCALE, THEN LICK" "SWING EIGHTHS"

\keyScore \keyName "C" \chordmode { c1*4:7 }
  { c' es' f' fis' ges' g' bes' } <c bes> \whiteRH \whiteLH
\keyScore \keyName "F" \chordmode { f1*4:7 }
  { f' as' bes' b' b' c'' es'' } <f, es> \whiteRH \whiteLH
\keyScore \keyName "B♭" \chordmode { bes1*4:7 }
  { bes des' es' e' e' f' as' } <bes, as> \blackRH \blackLH
\keyScore \keyName "E♭" \chordmode { es1*4:7 }
  { es' ges' as' a' a' bes' des'' } <es des'> \blackRH \blackLH
\keyScore \keyName "A♭" \chordmode { as1*4:7 }
  { as ces' des' d' d' es' ges' } <as, ges> \blackRH \blackLH
\keyScore \keyName \markup \column { "C♯" \fontsize #-4 "(D♭)" } \chordmode { cis1*4:7 }
  { cis' e' fis' g' g' gis' b' } <cis b> \blackRH \blackLH

\pageBreak
\markup \sheet-title "THE BLUES SCALE IN 12 KEYS" "(CONTINUED)" "SWING EIGHTHS"

\keyScore \keyName \markup \column { "F♯" \fontsize #-4 "(G♭)" } \chordmode { fis1*4:7 }
  { fis' a' b' c'' c'' cis'' e'' } <fis, e> \blackRH \blackLH
\keyScore \keyName "B" \chordmode { b1*4:7 }
  { b d' e' f' f' fis' a' } <b, a> \bRH \blackLH
\keyScore \keyName "E" \chordmode { e1*4:7 }
  { e' g' a' ais' bes' b' d'' } <e d'> \whiteRH \whiteLH
\keyScore \keyName "A" \chordmode { a1*4:7 }
  { a c' d' dis' es' e' g' } <a, g> \whiteRH \whiteLH
\keyScore \keyName "D" \chordmode { d1*4:7 }
  { d' f' g' gis' as' a' c'' } <d c'> \whiteRH \whiteLH
\keyScore \keyName "G" \chordmode { g1*4:7 }
  { g bes c' cis' des' d' f' } <g, f> \whiteRH \whiteLH

\pageBreak

%% ==========================================================================
%% Page 4: application
%% ==========================================================================

\markup \sheet-title "SIX-NOTE BLUES" "(MED. SWING)" "ORIGINAL STUDY IN F"

\score {
  <<
    \new ChordNames \bluesChords
    \new PianoStaff <<
      \new Staff { \clef treble \time 4/4 \chorusRH }
      \new Staff { \clef bass \time 4/4 \chorusLH }
    >>
  >>
  \layout { }
}

\markup \vspace #0.6
\markup \heading "D" "WHAT TO NOTICE"
\markup \vspace #0.3
\markup \tip \wordwrap { The right hand uses only the F blues scale, over all three chords.
  One scale covers the whole twelve bars. }
\markup \tip \wordwrap { The same call comes three times (bars 1, 3 and 5) with a different
  ending each time. Repetition makes a solo sound like a story. }
\markup \tip \wordwrap { The left hand plays two-note shells: root and ♭7 on F7, root and
  3rd on B♭7 and C7. The top note only moves E♭, D, E. }

\markup \vspace #0.6
\markup \heading "E" "NEXT STEPS"
\markup \vspace #0.3
\markup \tip \wordwrap { Learn the left hand alone until you can talk over it. }
\markup \tip \wordwrap { Keep bars 1, 3 and 5 as written and improvise the bars between. }
\markup \tip \wordwrap { Improvise a full chorus, then move the study to C and to B♭. }
