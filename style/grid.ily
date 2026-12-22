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

%% Cells are found once the lines are broken, from the bar lines of the row.
%% Each cell is (left right chord ...), the chords in playing order.
#(define (grid-cells grob)
   (let* ((sys (ly:grob-system grob))
          (x (lambda (g) (ly:grob-relative-coordinate g sys X)))
          (all (ly:grob-array->list (ly:grob-object sys 'all-elements)))
          (named (lambda (name)
                   (filter (lambda (g)
                             (and (eq? (grob::name g) name)
                                  (ly:stencil? (ly:grob-property g 'stencil))))
                     all)))
          (chords (sort (named 'ChordName) (lambda (a b) (< (x a) (x b)))))
          (bars (delete-duplicates
                 (sort (map x (named 'BarLine)) <)
                 (lambda (a b) (< (abs (- a b)) 1))))
          (staff (find (lambda (g) (eq? (grob::name g) 'StaffSymbol)) all))
          (left (x staff))
          (edges (if (< (- (car bars) left) 1) bars (cons left bars))))
     (map (lambda (l r)
            (cons* l r (filter (lambda (c) (and (>= (x c) (- l 1)) (< (x c) (- r 1))))
                         chords)))
       (drop-right edges 1) (cdr edges))))

#(define grid-half-height 3.2)

%% Two chords share a cell: the first goes to the top left corner, the second
%% to the bottom right one.
#(define (grid-chord-offset grob)
   (let* ((x (ly:grob-relative-coordinate grob (ly:grob-system grob) X))
          (cell (find (lambda (c) (memq grob (cddr c))) (grid-cells grob)))
          (width (cdr (ly:stencil-extent (ly:grob-property grob 'stencil) X))))
     (cond ((or (not cell) (< (length cell) 4))
            (cons (if cell (- (+ (car cell) 0.9) x) 0.6) 0))
           ((eq? grob (third cell)) (cons (- (+ (car cell) 0.7) x) 1.2))
           (else (cons (- (cadr cell) 0.6 width x) -1.5)))))

%% The row's outline, plus a diagonal in every cell that holds two chords.
#(define (grid-row-stencil grob)
   (let ((x0 (ly:grob-relative-coordinate grob (ly:grob-system grob) X)))
     (apply ly:stencil-add
       (ly:staff-symbol::print grob)
       (map (lambda (cell)
              (if (= (length cell) 4)
                  (make-line-stencil 0.13
                    (- (car cell) x0) (- grid-half-height)
                    (- (cadr cell) x0) grid-half-height)
                  empty-stencil))
         (grid-cells grob)))))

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
         \override InstrumentName.self-alignment-X = #RIGHT
         \override InstrumentName.padding = 1.2
         \override StaffSymbol.line-positions = #'(-6.4 6.4)
         \override StaffSymbol.stencil = #grid-row-stencil
         \override BarLine.bar-extent = #'(-3.2 . 3.2)
       } <<
         \new ChordNames \with {
           \remove "Axis_group_engraver" % the names belong to the row
           chordRootNamer = $namer
           \override ChordName.font-size = $size
           \override ChordName.Y-offset = -0.8
           \override ChordName.extra-offset = #grid-chord-offset
           \override ChordName.extra-spacing-width = #'(+inf.0 . -inf.0)
           \override ChordName.outside-staff-priority = ##f
         } $music
         \gridRows
       >>
       \layout {
         \context { \Staff \accepts "ChordNames" }
         line-width = 164\mm % a 132 mm grid, centred with its labels
         indent = 32\mm
         short-indent = 32\mm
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
  top-margin = 8\mm
  bottom-margin = 6\mm
  page-breaking = #ly:minimal-breaking
  system-system-spacing = #'((basic-distance . 6.4) (minimum-distance . 6.4)
                             (padding . -10) (stretchability . 0))
  score-system-spacing = #'((basic-distance . 5) (minimum-distance . 5)
                            (padding . 1.1) (stretchability . 0))
  markup-system-spacing = #'((basic-distance . 6) (padding . 2.2))
}

gridNumerals =
#(define-scheme-function (music) (ly:music?)
   (grid-score "I–V" numeral-root 2 #{ $music #}))

gridIn =
#(define-scheme-function (label tonic music) (markup? ly:pitch? ly:music?)
   (grid-score label rb-root 2.8
     #{ \transpose c $tonic $music #}))

%% A labelled paragraph: STYLE, HISTORY, HARMONY.
#(define-markup-command (note layout props label text) (markup? markup?)
   (interpret-markup layout props
     #{ \markup \line {
          \hspace #0.5
          \fontsize #1 \pad-to-box #'(0 . 15.5) #'(0 . 1) #label
          \override #'(baseline-skip . 2.8) \fontsize #1.2
          \override #'(line-width . 86) #text } #}))
