%% One small page per scale, per bar of voicings and per lick, for the app.
%% Included by the files that build.py writes.

appPage = #(define-void-function (score) (ly:score?)
  (add-score score)
  (add-music #{ \pageBreak #}))

%% \appScales tonic chords types everywhere?: blue notes are added on every
%% chord with EVERYWHERE?, otherwise only on I and IV.
appScales =
#(define-void-function (tonic chords types everywhere?)
   (ly:pitch? ly:music? list? boolean?)
   (for-each
    (lambda (e type)
      (let* ((root (ly:music-property (car (extract-named-music e 'NoteEvent)) 'pitch))
             (up (modulo (- (half-steps root) (half-steps tonic)) 12))
             (blues? (or everywhere?
                         (and (memv up '(0 5))
                              (memq type '(mixolydian dorian aeolian melodic-minor))))))
        (appPage (scale-line (list (scale-bar e type tonic #t blues?))))))
    (chords-in tonic chords types) types))

appVoicings =
#(define-void-function (tonic grid chords types) (ly:pitch? ly:music? ly:music? list?)
   (for-each appPage (voicing-scores tonic grid chords types 1 #f)))
