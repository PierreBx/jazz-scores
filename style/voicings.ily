%% Left-hand voicings for a grid, linked from chord to chord. Include after
%% scales.ily.
%%
%% Each scale type gives the notes of a four-note voicing, from the bottom, in
%% its possible positions: (step alteration) as in scale-types, step 8 being
%% the 9th.

#(define rootless-voicings
   '((pentatonic         ; 3 5 6 9 or 6 9 3 5, for a plain major chord
       ((2 0) (4 0) (5 0) (8 0))
       ((5 0) (8 0) (9 0) (11 0)))
     (ionian             ; 3 5 7 9 or 7 9 3 5
       ((2 0) (4 0) (6 0) (8 0))
       ((6 0) (8 0) (9 0) (11 0)))
     (lydian
       ((2 0) (4 0) (6 0) (8 0))
       ((6 0) (8 0) (9 0) (11 0)))
     (mixolydian         ; 3 13 7 9 or 7 9 3 13
       ((2 0) (5 0) (6 -1/2) (8 0))
       ((6 -1/2) (8 0) (9 0) (12 0)))
     (lydian-dominant
       ((2 0) (5 0) (6 -1/2) (8 0))
       ((6 -1/2) (8 0) (9 0) (12 0)))
     (altered            ; 3 b13 7 b9 or 7 b9 3 b13
       ((2 0) (5 -1/2) (6 -1/2) (8 -1/2))
       ((6 -1/2) (8 -1/2) (9 0) (12 -1/2)))
     (phrygian-dominant  ; 3 b13 7 b9 or 7 b9 3 b13
       ((2 0) (5 -1/2) (6 -1/2) (8 -1/2))
       ((6 -1/2) (8 -1/2) (9 0) (12 -1/2)))
     (dorian             ; 3 5 7 9 or 7 9 3 5
       ((2 -1/2) (4 0) (6 -1/2) (8 0))
       ((6 -1/2) (8 0) (9 -1/2) (11 0)))
     (aeolian
       ((2 -1/2) (4 0) (6 -1/2) (8 0))
       ((6 -1/2) (8 0) (9 -1/2) (11 0)))
     (melodic-minor      ; 3 5 6 9 or 6 9 3 5
       ((2 -1/2) (4 0) (5 0) (8 0))
       ((5 0) (8 0) (9 -1/2) (11 0)))
     (phrygian           ; 3 5 7 1 or 7 1 3 5: the 9th would be flat
       ((2 -1/2) (4 0) (6 -1/2) (7 0))
       ((6 -1/2) (7 0) (9 -1/2) (11 0)))
     (locrian            ; 3 b5 7 1 or 7 1 3 b5
       ((2 -1/2) (4 -1/2) (6 -1/2) (7 0))
       ((6 -1/2) (7 0) (9 -1/2) (11 -1/2)))
     (locrian-nat2       ; 3 b5 7 9 or 7 9 3 b5
       ((2 -1/2) (4 -1/2) (6 -1/2) (8 0))
       ((6 -1/2) (8 0) (9 -1/2) (11 -1/2)))
     (diminished         ; the chord itself, in any position
       ((0 0) (2 -1/2) (4 -1/2) (6 -1))
       ((2 -1/2) (4 -1/2) (6 -1) (7 0))
       ((4 -1/2) (6 -1) (7 0) (9 -1/2))
       ((6 -1) (7 0) (9 -1/2) (11 -1/2)))))

%% Root and 7th (or 6th), or root and 3rd.
#(define shell-voicings
   (append
    (map (lambda (type) `(,type ((0 0) (6 -1/2)) ((0 0) (2 0))))
      '(mixolydian lydian-dominant altered phrygian-dominant))
    (map (lambda (type) `(,type ((0 0) (6 -1/2)) ((0 0) (2 -1/2))))
      '(dorian aeolian phrygian locrian locrian-nat2))
    '((ionian ((0 0) (6 0)) ((0 0) (2 0)))
      (lydian ((0 0) (6 0)) ((0 0) (2 0)))
      (pentatonic ((0 0) (5 0)) ((0 0) (2 0)))
      (melodic-minor ((0 0) (5 0)) ((0 0) (2 -1/2)))
      (diminished ((0 0) (6 -1)) ((0 0) (2 -1/2))))))

%% Every position of a voicing whose lowest note lies between LOW and HIGH,
%% in half steps from middle C. The top note is never below the D under middle
%% C, since a 3rd down there sounds muddy.
#(define (voicing-choices root type table low high)
   (let ((base (ly:pitch-transpose root
                 (ly:make-pitch (- (ly:pitch-octave root)) 0 0))))
     (append-map
      (lambda (octave)
        (filter-map
         (lambda (position)
           (let ((notes (map (lambda (d)
                               (simple-pitch
                                (ly:pitch-transpose base
                                  (ly:make-pitch octave (car d) (cadr d))) #f))
                          position)))
             (and (<= low (half-steps (car notes)) high)
                  (>= (half-steps (last notes)) -10)
                  notes)))
         (assq-ref table type)))
      '(-3 -2 -1 0))))

%% How far the hand moves: for shells the top note leads.
#(define (rootless-distance a b)
   (apply + (map (lambda (p q) (abs (- (half-steps p) (half-steps q)))) a b)))
#(define (shell-distance a b)
   (abs (- (half-steps (last a)) (half-steps (last b)))))

%% The first chord takes the lowest position, the next ones the nearest.
#(define (link-voicings roots types table low high distance)
   (let loop ((roots roots) (types types) (previous #f) (done '()))
     (if (null? roots) (reverse done)
         (let* ((choices (voicing-choices (car roots) (car types) table low high))
                (cost (lambda (c) (if previous (distance previous c)
                                      (half-steps (last c)))))
                (best (car (sort choices (lambda (a b) (< (cost a) (cost b)))))))
           (loop (cdr roots) (cdr types) best (cons best done))))))

%% Chords cut into groups of BARS bars, as a list of lists of positions.
#(define (bar-groups lengths bars)
   (let loop ((lengths lengths) (index 0) (now 0) (line '()) (done '()))
     (cond ((null? lengths)
            (reverse (if (null? line) done (cons (reverse line) done))))
           (else
            (let ((end (+ now (car lengths))) (line (cons index line)))
              (if (>= end bars)
                  (loop (cdr lengths) (1+ index) 0 '() (cons (reverse line) done))
                  (loop (cdr lengths) (1+ index) end line done)))))))

%% With labels?, each staff is named.
#(define (voicing-line names rootless shells last? labels?)
   (let ((bar (if last? "|." "|"))
         (label (lambda (text) (if labels? text #f)))
         (width (* (if labels? 20 0) (ly:output-def-lookup $defaultpaper 'mm))))
     #{
       \score {
         <<
           \new ChordNames \with {
             \override ChordName.font-size = 2
             \override VerticalAxisGroup.nonstaff-relatedstaff-spacing.padding = 1
           } $names
           \new StaffGroup \with {
             \omit SystemStartBracket
             \override StaffGrouper.staff-staff-spacing =
               #'((basic-distance . 8.5) (minimum-distance . 8) (padding . 0.8))
           } <<
             \new Staff \with {
               instrumentName = #(label "ROOTLESS")
               \remove "Time_signature_engraver"
             } { \clef bass $rootless \bar $bar }
             \new Staff \with {
               instrumentName = #(label "SHELLS")
               \remove "Time_signature_engraver"
             } { \clef bass $shells \bar $bar }
           >>
         >>
         \layout {
           indent = #width
           \context { \Score
             proportionalNotationDuration = #(ly:make-moment 1/4)
             \override SpacingSpanner.uniform-stretching = ##t
           }
         }
       }
     #}))

%% The grid as scores of BARS bars. The scale type of each chord is looked up in
%% CHORDS and TYPES.
#(define (voicing-scores tonic grid chords types bars labels?)
   (let* ((events (lambda (m) (extract-named-music m 'EventChord)))
          (pitches (lambda (e) (map (lambda (n) (ly:music-property n 'pitch))
                                 (extract-named-music e 'NoteEvent))))
          (known (map cons (map pitches (events chords)) types))
          (kinds (map (lambda (e) (or (assoc-ref known (pitches e))
                                      (ly:error "Chord without a scale")))
                   (events grid)))
          (moved (map (lambda (e) (ly:music-transpose (ly:music-deep-copy e) tonic))
                   (events grid)))
          (roots (map (lambda (e) (car (pitches e))) moved))
          (durations (map (lambda (e) (ly:music-property
                                       (car (extract-named-music e 'NoteEvent))
                                       'duration)) moved))
          (voices (lambda (table low high distance)
                    (map (lambda (notes d)
                           (make-music 'EventChord 'elements
                             (map (lambda (p) (make-music 'NoteEvent
                                                'pitch p 'duration d))
                               notes)))
                      (link-voicings roots kinds table low high distance)
                      durations)))
          (rootless (voices rootless-voicings -10 -2 rootless-distance))
          (shells (voices shell-voicings -19 -6 shell-distance))
          (groups (bar-groups
                   (map (lambda (d) (ly:moment-main (ly:duration-length d)))
                     durations) bars))
          (pick (lambda (lst group)
                  (make-sequential-music
                   (map (lambda (i) (list-ref lst i)) group)))))
     (map
      (lambda (group)
        (voicing-line (pick moved group) (pick rootless group)
          (pick shells group) (eq? group (last groups)) labels?))
      groups)))

%% \voicingsIn tonic grid chords types: the whole grid, four bars a line.
voicingsIn =
#(define-void-function (tonic grid chords types)
   (ly:pitch? ly:music? ly:music? list?)
   (add-music #{ \noPageBreak #})
   (add-text #{ \markup \vspace #0.2 #})
   (for-each
    (lambda (score)
      (add-music #{ \noPageBreak #})
      (add-score score))
    (voicing-scores tonic grid chords types 4 #t)))
