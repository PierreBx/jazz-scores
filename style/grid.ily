%% Chord grids: one progression, written once in C, printed as numerals and in
%% any key. Include after realbook.ily.

%% Roots as Roman numerals. The music must be in C; accidentals are relative to
%% the major scale, in minor keys too.
#(define (numeral-root pitch lower?)
   (make-concat-markup
    (list
     (case (ly:pitch-alteration pitch)
       ((-1/2) "♭") ((1/2) "♯") (else ""))
     (vector-ref #("I" "II" "III" "IV" "V" "VI" "VII")
       (ly:pitch-notename pitch)))))

%% The grid is a staff without music: two lines make the row, bar lines make the
%% cells. The first row carries the key, the next two their first bar number.
#(define (grid-score label namer size music)
   #{
     \score {
       \new Staff \with {
         \remove "Clef_engraver"
         \remove "Time_signature_engraver"
         instrumentName = \markup \override #'(box-padding . 0.5)
           \override #'(thickness . 2) \box \fontsize #3 $label
         \override BarLine.space-alist = #'((first-note . (fixed-space . 0))
           (next-note . (fixed-space . 0)) (right-edge . (fixed-space . 0)))
         \override BarLine.X-extent = #'(0 . 0)
         \override InstrumentName.self-alignment-X = #CENTER
         \override StaffSymbol.line-positions = #'(-7.8 7.8)
         \override BarLine.bar-extent = #'(-3.9 . 3.9)
       } <<
         \new ChordNames \with {
           \remove "Axis_group_engraver" % the names belong to the row
           chordRootNamer = $namer
           \override ChordName.font-size = $size
           \override ChordName.Y-offset = -0.8
           \override ChordName.extra-offset = #'(0.6 . 0)
           \override ChordName.extra-spacing-width = #'(+inf.0 . -inf.0)
           \override ChordName.outside-staff-priority = ##f
         } $music
         \gridRows
       >>
       \layout {
         \context { \Staff \accepts "ChordNames" }
         indent = 14\mm
         short-indent = 14\mm
         \context { \Score
           proportionalNotationDuration = #(ly:make-moment 1/4)
           \override SpacingSpanner.uniform-stretching = ##t
           \override SpacingSpanner.strict-note-spacing = ##t
           \override LeftEdge.space-alist.first-note = #'(fixed-space . 0)
           \override NonMusicalPaperColumn.full-measure-extra-space = 0
           \override SystemStartBar.collapse-height = #1
         }
       }
     }
   #})

gridRows = {
  \time 4/4
  \bar "|"
  \set Staff.shortInstrumentName = "5"
  s1*4 \break
  s1*3 \set Staff.shortInstrumentName = "9" s1 \break
  s1*4 \bar "|"
}

\paper {
  tagline = ##f
  system-system-spacing = #'((basic-distance . 7.8) (minimum-distance . 7.8)
                             (padding . -10) (stretchability . 0))
  score-system-spacing = #'((basic-distance . 10.8) (minimum-distance . 10.8)
                            (padding . 0) (stretchability . 0))
  markup-system-spacing = #'((basic-distance . 6) (padding . 3.2))
}

gridNumerals =
#(define-scheme-function (music) (ly:music?)
   (grid-score "I–V" numeral-root 2.2 #{ $music #}))

gridIn =
#(define-scheme-function (label tonic music) (markup? ly:pitch? ly:music?)
   (grid-score label rb-root 3.5
     #{ \transpose c $tonic $music #}))

%% A labelled paragraph: STYLE, HISTORY, HARMONY.
#(define-markup-command (note layout props label text) (markup? markup?)
   (interpret-markup layout props
     #{ \markup \line {
          \hspace #0.5
          \fontsize #1 \pad-to-box #'(0 . 13) #'(0 . 1) #label
          \override #'(baseline-skip . 2.8) \fontsize #1.2
          \override #'(line-width . 88) #text } #}))
