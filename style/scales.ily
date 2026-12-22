%% Coloured chord scales, to print below a grid. Include after grid.ily.
%%
%% Blue: the blue notes of the key, b3 and b5. They are added as small notes
%% when the scale does not contain them.
%% Red: avoid notes, a half step above a chord tone.

#(define blue-colour (rgb-color 0.05 0.35 0.80))
#(define red-colour (rgb-color 0.82 0.08 0.10))

%% name, avoid notes (as degree labels), then (label step alteration) ...
%% Steps count from 0; alterations are relative to the major scale.
#(define scale-types
   '((pentatonic "MAJOR PENTATONIC" ()
       ("1" 0 0) ("2" 1 0) ("3" 2 0) ("5" 4 0) ("6" 5 0))
     (ionian "MAJOR" ("4")
       ("1" 0 0) ("2" 1 0) ("3" 2 0) ("4" 3 0) ("5" 4 0) ("6" 5 0) ("7" 6 0))
     (lydian "LYDIAN" ()
       ("1" 0 0) ("2" 1 0) ("3" 2 0) ("♯4" 3 1/2) ("5" 4 0) ("6" 5 0) ("7" 6 0))
     (mixolydian "MIXOLYDIAN" ("4")
       ("1" 0 0) ("2" 1 0) ("3" 2 0) ("4" 3 0) ("5" 4 0) ("6" 5 0) ("♭7" 6 -1/2))
     (lydian-dominant "LYDIAN DOMINANT" ()
       ("1" 0 0) ("2" 1 0) ("3" 2 0) ("♯4" 3 1/2) ("5" 4 0) ("6" 5 0) ("♭7" 6 -1/2))
     (phrygian-dominant "PHRYGIAN DOMINANT" ("4")
       ("1" 0 0) ("♭2" 1 -1/2) ("3" 2 0) ("4" 3 0) ("5" 4 0) ("♭6" 5 -1/2) ("♭7" 6 -1/2))
     (altered "ALTERED" ()
       ("1" 0 0) ("♭2" 1 -1/2) ("♯2" 2 -1/2) ("3" 2 0) ("♭5" 4 -1/2) ("♭6" 5 -1/2) ("♭7" 6 -1/2))
     (dorian "DORIAN" ()
       ("1" 0 0) ("2" 1 0) ("♭3" 2 -1/2) ("4" 3 0) ("5" 4 0) ("6" 5 0) ("♭7" 6 -1/2))
     (aeolian "NATURAL MINOR" ("♭6")
       ("1" 0 0) ("2" 1 0) ("♭3" 2 -1/2) ("4" 3 0) ("5" 4 0) ("♭6" 5 -1/2) ("♭7" 6 -1/2))
     (melodic-minor "MELODIC MINOR" ()
       ("1" 0 0) ("2" 1 0) ("♭3" 2 -1/2) ("4" 3 0) ("5" 4 0) ("6" 5 0) ("7" 6 0))
     (phrygian "PHRYGIAN" ("♭2" "♭6")
       ("1" 0 0) ("♭2" 1 -1/2) ("♭3" 2 -1/2) ("4" 3 0) ("5" 4 0) ("♭6" 5 -1/2) ("♭7" 6 -1/2))
     (locrian "LOCRIAN" ("♭2")
       ("1" 0 0) ("♭2" 1 -1/2) ("♭3" 2 -1/2) ("4" 3 0) ("♭5" 4 -1/2) ("♭6" 5 -1/2) ("♭7" 6 -1/2))
     (locrian-nat2 "LOCRIAN ♮2" ()
       ("1" 0 0) ("2" 1 0) ("♭3" 2 -1/2) ("4" 3 0) ("♭5" 4 -1/2) ("♭6" 5 -1/2) ("♭7" 6 -1/2))
     (diminished "DIMINISHED" ()
       ("1" 0 0) ("2" 1 0) ("♭3" 2 -1/2) ("4" 3 0) ("♭5" 4 -1/2) ("♭6" 5 -1/2) ("°7" 6 -1) ("7" 7 -1/2))))

%% Degree names for the added blue notes, by half steps above the root.
#(define half-step-names
   #("1" "♭2" "2" "♭3" "3" "4" "♭5" "5" "♭6" "6" "♭7" "7"))

#(define (half-steps p) (* 2 (ly:pitch-tones p)))

%% C for B♯, F for E♯, D for C double sharp; and for added notes, B for C♭.
#(define (simple-pitch p flats?)
   (let* ((o (ly:pitch-octave p)) (n (ly:pitch-notename p))
          (a (ly:pitch-alteration p))
          (natural-above (lambda ()
            (let ((q (ly:make-pitch o (1+ n) 0)))
              (ly:make-pitch o (1+ n) (- (ly:pitch-tones p) (ly:pitch-tones q))))))
          (natural-below (lambda ()
            (let ((q (ly:make-pitch o (1- n) 0)))
              (ly:make-pitch o (1- n) (- (ly:pitch-tones p) (ly:pitch-tones q)))))))
     (cond ((or (> a 1/2) (and (= a 1/2) (memv n '(2 6)))) (natural-above))
           ((or (< a -1/2) (and flats? (= a -1/2) (memv n '(0 3)))) (natural-below))
           (else p))))

%% One scale as a list of (pitch label blue? avoid? added?), rising.
#(define (scale-notes root type tonic)
   (let* ((entry (assq-ref scale-types type))
          (avoid (cadr entry))
          (blues (map (lambda (iv) (ly:pitch-transpose tonic iv))
                   (list (ly:make-pitch 0 2 -1/2) (ly:make-pitch 0 4 -1/2))))
          (class (lambda (p) (modulo (half-steps p) 12)))
          (own (map (lambda (d)
                      (let ((p (simple-pitch
                                (ly:pitch-transpose root
                                  (ly:make-pitch 0 (cadr d) (caddr d))) #f)))
                        (list p (car d)
                          (and (memv (class p) (map class blues)) #t)
                          (and (member (car d) avoid) #t) #f)))
                 (cddr entry)))
          (missing (remove (lambda (b) (memv (class b) (map (lambda (n) (class (car n))) own)))
                     blues))
          (added (map (lambda (b)
                        (let* ((up (modulo (- (half-steps b) (half-steps root)) 12))
                               (octaves (/ (- (+ (half-steps root) up) (half-steps b)) 12))
                               (p (ly:pitch-transpose b (ly:make-pitch octaves 0 0))))
                          (list (simple-pitch p #t) (vector-ref half-step-names up)
                            #t #f #t)))
                   missing)))
     (sort (append own added)
       (lambda (a b) (< (half-steps (car a)) (half-steps (car b)))))))

#(define (chord-suffix pitches)
   (let ((steps (sort (map (lambda (p) (modulo (- (half-steps p) (half-steps (car pitches))) 12))
                        pitches) <)))
     (or (assoc-ref
          `(((0 4 7) . "") ((0 4 7 10) . "7") ((0 3 7 10) . "–7") ((0 4 7 11) . "Maj7")
            ((0 3 7 9) . "–6") ((0 3 6 9) . "°7")
            ((0 3 6 10) . ,#{ \markup \concat { "–7" \fontsize #-2.5 "(♭5)" } #})
            ((0 1 4 7 10) . ,#{ \markup \concat { "7" \fontsize #-2.5 "(♭9)" } #}))
          steps)
         (ly:error "No chord name for ~a" steps))))

%% One bar: the notes (stemless) and the degrees below.
%% With clear?, chord tones are solid, the other notes hollow, and the 3rd and
%% 7th are boxed; blue notes outside the scale are added only with blues?.
#(define* (scale-bar chord type tonic #:optional (clear? #f) (blues? #t))
   (let* ((pitches (map (lambda (m) (ly:music-property m 'pitch))
                     (extract-named-music chord 'NoteEvent)))
          (low (ly:pitch-transpose (car pitches)
                 (ly:make-pitch (- (ly:pitch-octave (car pitches))) 0 0)))
          (root (if (>= (half-steps low) 11) ; B goes below middle C
                    (ly:pitch-transpose low (ly:make-pitch -1 0 0)) low))
          (notes (filter (lambda (n) (or blues? (not (fifth n))))
                   (scale-notes root type tonic)))
          (class (lambda (p) (modulo (half-steps p) 12)))
          (chord-tone? (lambda (n)
                         (memv (class (first n)) (map class pitches))))
          (guide? (lambda (n)
                    (and clear? (chord-tone? n)
                         (member (second n) '("3" "♭3" "7" "♭7" "°7")))))
          (dur (ly:make-duration 2 0 (/ 4 (length notes))))
          (title #{ \markup \concat {
                      \fontsize #1.5 { #(rb-root root #f) #(chord-suffix pitches) }
                      \hspace #0.9 \fontsize #-1.5 #(car (assq-ref scale-types type)) } #}))
     (cons
      (make-sequential-music
       (cons
        #{ \once \override Score.RehearsalMark.self-alignment-X = #LEFT \mark $title #}
        (map (lambda (n)
               (let* ((colour (cond ((third n) blue-colour) ((fourth n) red-colour)
                                (else black)))
                      (size (if (fifth n) -2 0))
                      (hollow? (and clear? (not (fifth n)) (not (chord-tone? n))))
                      (m #{ \tweak color #colour \tweak font-size #size
                            \tweak duration-log #(if hollow? 1 2)
                            \tweak Accidental.color #colour
                            \tweak Accidental.font-size #size
                            $(make-music 'NoteEvent 'pitch (first n) 'duration dur
                                'force-accidental (and (fifth n)
                                  (= 0 (ly:pitch-alteration (first n))))) #}))
                 m))
          notes)))
      (make-sequential-music
       (map (lambda (n)
              (make-music 'LyricEvent 'duration dur
                'text (let ((label (if (fourth n)
                                       (string-append "(" (second n) ")") (second n)))
                            (colour (cond ((fourth n) red-colour) ((third n) blue-colour)
                                      (else black))))
                        (if (guide? n)
                            #{ \markup \with-color #colour
                               \override #'(box-padding . 0.25)
                               \override #'(thickness . 1.6) \box #label #}
                            #{ \markup \with-color #colour #label #}))))
         notes)))))

%% One line of scales.
#(define (scale-line bars)
   #{
       \score {
         <<
           \new Staff \with {
             \remove "Time_signature_engraver"
             \omit Stem
             \override BarLine.hair-thickness = 2
           } {
             \clef treble
             $(make-sequential-music (map car bars))
             \bar "|"
           }
           \new Lyrics \with {
             \override LyricText.font-size = -0.5
             \override LyricText.font-name = "Petaluma Script"
             \override LyricText.extra-spacing-width = #'(+inf.0 . -inf.0)
             \override VerticalAxisGroup.nonstaff-relatedstaff-spacing.padding = 0.7
           } $(make-sequential-music (map cdr bars))
         >>
         \layout {
           \context { \Score
             proportionalNotationDuration = #(ly:make-moment 1/12)
             \override SpacingSpanner.uniform-stretching = ##t
             \override RehearsalMark.break-align-symbols = #'(staff-bar)
             \override RehearsalMark.Y-offset = 4.6
             \override RehearsalMark.extra-spacing-width = #'(+inf.0 . -inf.0)
           }
         }
       }
     #})

%% Two or three scales a line, as even as possible.
#(define (split-lines lst)
   (let* ((n (length lst)) (lines (ceiling-quotient n 3))
          (first-line (ceiling-quotient n lines)))
     (if (= lines 1) (list lst)
         (cons (take lst first-line) (split-lines (drop lst first-line))))))

%% Chords in C moved to the key of TONIC, checked against their scale types.
#(define (chords-in tonic chords types)
   (let ((events (extract-named-music (ly:music-deep-copy chords) 'EventChord)))
     (if (not (= (length events) (length types)))
         (ly:error "~a chords but ~a scales" (length events) (length types)))
     (map (lambda (e) (ly:music-transpose e tonic)) events)))

#(define (add-scale-lines bars)
   (for-each (lambda (line)
               (add-music #{ \noPageBreak #})
               (add-score (scale-line line)))
     (split-lines bars)))

%% \scalesIn tonic chords types: chords in C, one scale type for each.
scalesIn =
#(define-void-function (tonic chords types) (ly:pitch? ly:music? list?)
   (add-scale-lines
    (map (lambda (e t) (scale-bar e t tonic))
      (chords-in tonic chords types) types)))

%% \clearScalesIn tonic chords types blues: the same with chord tones and guide
%% tones marked; BLUES lists the chords (from 1) that take added blue notes.
clearScalesIn =
#(define-void-function (tonic chords types blues)
   (ly:pitch? ly:music? list? list?)
   (add-scale-lines
    (map (lambda (e t i) (scale-bar e t tonic #t (memv i blues)))
      (chords-in tonic chords types) types (iota (length types) 1))))

%% The colour key, under the title of every page of scales.
scaleLegend = \markup \fontsize #0.6 \line {
  \hspace #0.5
  \with-color #blue-colour "BLUE: blue notes of the key, small when outside the scale."
  \hspace #1.5
  \with-color #red-colour "(RED): avoid notes. Pass through, do not hold."
}

clearScaleLegend = \markup \override #'(baseline-skip . 2.6) \fontsize #0.6 \column {
  \line { \hspace #0.5
    "SOLID: chord tones. HOLLOW: other scale notes."
    \hspace #1.5 "BOXED: 3rd and 7th, the notes to aim for." }
  \line { \hspace #0.5
    \with-color #blue-colour "BLUE: blue notes of the key, small when added to the scale."
    \hspace #1.5
    \with-color #red-colour "(RED): avoid notes. Do not hold." }
}
