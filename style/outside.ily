%% Playing outside: colour scales and short licks that leave the chord and come
%% back. Include after voicings.ily.
%%
%% Purple: notes outside the plain scale of the chord (Mixolydian on 7th
%% chords, Dorian on minor 7th chords). Everything is written once, in C, and
%% the degrees are worked out from the notes.

#(define outside-colour (rgb-color 0.55 0.10 0.65))

%% Music written in C, moved up to the key of TONIC (c, f, g: an octave low).
#(define (up-to tonic m)
   (ly:music-transpose (ly:music-deep-copy m)
     (ly:pitch-transpose tonic (ly:make-pitch 1 0 0))))

#(define (event-pitches e)
   (map (lambda (n) (ly:music-property n 'pitch))
     (extract-named-music e 'NoteEvent)))

%% The degree of P as it is spelled, counted from ROOT; ♯1 is called ♭2.
#(define (degree-label p root)
   (let* ((step (modulo (- (ly:pitch-notename p) (ly:pitch-notename root)) 7))
          (up (modulo (- (half-steps p) (half-steps root)) 12))
          (shift (- (modulo (+ 6 (- up (vector-ref #(0 2 4 5 7 9 11) step))) 12) 6))
          (label (string-append
                  (or (assv-ref '((-1 . "♭") (0 . "") (1 . "♯")) shift)
                      (ly:error "Odd spelling: ~a on ~a" p root))
                  (number->string (1+ step)))))
     (if (string=? label "♯1") "♭2" label)))

#(define (outside? p chord)
   (let ((up (lambda (q) (modulo (- (half-steps q) (half-steps (car chord))) 12))))
     (not (memv (up p) (if (memv 3 (map up chord))
                           '(0 2 3 5 7 9 10)
                           '(0 2 4 5 7 9 10))))))

#(define (note-colour p chord) (if (outside? p chord) outside-colour black))

#(define (degree-lyric p chord duration landing?)
   (let ((label (degree-label p (car chord))) (colour (note-colour p chord)))
     (make-music 'LyricEvent 'duration duration
       'text (if landing?
                 #{ \markup \override #'(box-padding . 0.25)
                    \override #'(thickness . 1.6) \box #label #}
                 #{ \markup \with-color #colour #label #}))))

#(define (colour-note! n chord)
   (let ((colour (note-colour (ly:music-property n 'pitch) chord)))
     (set! (ly:music-property n 'tweaks)
           `((color . ,colour) ((Accidental . color) . ,colour)
             ,@(ly:music-property n 'tweaks)))))

%% \outsideScalesIn tonic scales: each scale is (title notes), over I7.
outsideScalesIn =
#(define-void-function (tonic scales) (ly:pitch? list?)
   (let ((chord (map (lambda (p) (ly:pitch-transpose p tonic))
                  (event-pitches #{ \chordmode { c1:7 } #}))))
     (add-scale-lines
      (map
       (lambda (scale)
         (let* ((music (up-to tonic (cadr scale)))
                (notes (extract-named-music music 'NoteEvent))
                (duration (ly:make-duration 2 0 (/ 4 (length notes))))
                (title #{ \markup \fontsize #-0.5 #(car scale) #}))
           (for-each (lambda (n)
                       (colour-note! n chord)
                       (set! (ly:music-property n 'duration) duration))
             notes)
           (cons
            (make-sequential-music
             (cons #{ \once \override Score.RehearsalMark.self-alignment-X = #LEFT
                      \mark $title #}
               notes))
            (make-sequential-music
             (map (lambda (n) (degree-lyric (ly:music-property n 'pitch) chord
                                duration #f))
               notes)))))
       scales))))

%% The degrees below a two-bar lick, and its notes coloured in place. The first
%% note of the second bar is the landing.
#(define (lick-degrees! melody chords)
   (let ((spans
          (let loop ((events (extract-named-music chords 'EventChord)) (now 0))
            (if (null? events) '()
                (let ((end (+ now (ly:moment-main (ly:music-length (car events))))))
                  (cons (cons end (event-pitches (car events)))
                    (loop (cdr events) end)))))))
     (let loop ((events (extract-named-music melody '(NoteEvent RestEvent)))
                (now 0) (done '()))
       (if (null? events) (make-sequential-music (reverse done))
           (let* ((e (car events))
                  (duration (ly:music-property e 'duration))
                  (chord (cdr (find (lambda (s) (< now (car s))) spans)))
                  (p (ly:music-property e 'pitch #f)))
             (if p (colour-note! e chord))
             (loop (cdr events)
               (+ now (ly:moment-main (ly:duration-length duration)))
               (cons (if p (degree-lyric p chord duration (= now 1))
                         (make-music 'SkipEvent 'duration duration))
                 done)))))))

%% The bracket over the outside notes.
out = #(make-music 'TextSpanEvent 'span-direction START)
in = #(make-music 'TextSpanEvent 'span-direction STOP)

%% \licksIn tonic up licks: one line of licks. Each lick is (title chords types
%% melody down); the melody moves up from C to the new key, or down when DOWN
%% lists the key (3 is F, 4 is G).
licksIn =
#(define-void-function (tonic licks) (ly:pitch? list?)
   (let* ((chords (map (lambda (l) (up-to tonic (second l))) licks))
          (melodies (map (lambda (l)
                           (up-to (if (memv (ly:pitch-notename tonic) (fifth l))
                                      (ly:pitch-transpose tonic (ly:make-pitch -1 0 0))
                                      tonic)
                             (fourth l)))
                      licks))
          (degrees (map lick-degrees! melodies chords))
          (chord-events (append-map (lambda (c) (extract-named-music c 'EventChord))
                          chords))
          (shells (map (lambda (notes e)
                         (make-music 'EventChord 'elements
                           (map (lambda (p)
                                  (make-music 'NoteEvent 'pitch p 'duration
                                    (ly:music-property
                                     (car (extract-named-music e 'NoteEvent)) 'duration)))
                             notes)))
                    (link-voicings (map (lambda (e) (car (event-pitches e))) chord-events)
                      (append-map third licks) shell-voicings -19 -6 shell-distance)
                    chord-events))
          (right (append-map
                  (lambda (l m)
                    (let ((title #{ \markup \fontsize #-0.5 #(first l) #}))
                      (list #{ \once \override Score.RehearsalMark.self-alignment-X = #LEFT
                               \mark $title #} m #{ \bar "||" #})))
                  licks melodies)))
     (add-music #{ \noPageBreak #})
     (add-score
      #{
        \score {
          <<
            \new ChordNames \with {
              \override ChordName.font-size = 2
              \override VerticalAxisGroup.nonstaff-relatedstaff-spacing.padding = 0.8
            } $(make-sequential-music chords)
            \new PianoStaff \with {
              \override StaffGrouper.staff-staff-spacing =
                #'((basic-distance . 9) (minimum-distance . 8) (padding . 0.8))
            } <<
              \new Staff \with { \remove "Time_signature_engraver" } {
                \clef treble
                \override TextSpanner.color = #outside-colour
                \override TextSpanner.style = #'line
                \override TextSpanner.thickness = 1.6
                \override TextSpanner.bound-details.left.text =
                  \markup \fontsize #-1 "OUT "
                \override TextSpanner.bound-details.left.stencil-align-dir-y = #CENTER
                \override TextSpanner.bound-details.right.text =
                  \markup \draw-line #'(0 . -0.9)
                \override TextSpanner.bound-details.right.padding = -0.6
                $(make-sequential-music right)
              }
              \new Lyrics \with {
                \override LyricText.font-size = -0.5
                \override LyricText.font-name = "Petaluma Script"
                \override LyricText.extra-spacing-width = #'(+inf.0 . -inf.0)
                \override VerticalAxisGroup.nonstaff-relatedstaff-spacing.padding = 0.7
                \override VerticalAxisGroup.staff-affinity = #UP
              } $(make-sequential-music degrees)
              \new Staff \with { \remove "Time_signature_engraver" } {
                \clef bass $(make-sequential-music shells)
              }
            >>
          >>
          \layout {
            \context { \Score
              proportionalNotationDuration = #(ly:make-moment 1/10)
              \override SpacingSpanner.uniform-stretching = ##t
              \override RehearsalMark.break-align-symbols = #'(staff-bar)
              \override RehearsalMark.extra-spacing-width = #'(+inf.0 . -inf.0)
              \override RehearsalMark.padding = 1.2
            }
          }
        }
      #})))

outsideLegend = \markup \fontsize #0.6 \line {
  \hspace #0.5
  \with-color #outside-colour "PURPLE: outside the plain scale of the chord."
  \hspace #1.5 "BOXED: the landing note. Swing the eighth notes."
}
