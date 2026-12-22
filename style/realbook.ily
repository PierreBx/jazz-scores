%% Real Book look for LilyPond: Petaluma for the music, Petaluma Script for the text.
%% Compile with "make", which puts style/ and fonts/ on the include path.

#(set-global-staff-size 19)

%% --- Petaluma glyphs (SMuFL code points) ----------------------------------

#(define (smufl-stencil grob code scale)
   "Glyph CODE of Petaluma; the SMuFL em is four staff spaces."
   (let* ((layout (ly:grob-layout grob))
          (props (ly:grob-alist-chain grob
                   (ly:output-def-lookup layout 'text-font-defaults)))
          (size (ly:grob-property grob 'font-size 0)))
     (ly:text-interface::interpret-markup layout props
       (make-override-markup '(font-name . "Petaluma")
         (make-fontsize-markup (+ size smufl-size scale)
           (make-char-markup code))))))

#(define smufl-size 5.18)

#(define (rb-note-head grob)
   (let ((log (ly:grob-property grob 'duration-log))
         (style (ly:grob-property grob 'style)))
     (if (eq? style 'slash)
         (ly:note-head::print grob)
         (smufl-stencil grob
           (cond ((>= log 2) #xE0A4) ((= log 1) #xE0A3) (else #xE0A2)) 0))))

%% Up-stems leave from the right of the head, down-stems from the left.
#(define (rb-stem-attachment grob)
   (let ((stem (ly:grob-object grob 'stem)))
     (if (and (ly:grob? stem) (eqv? (ly:grob-property stem 'direction) DOWN))
         '(-1 . -0.3)
         '(1 . 0.3))))

#(define (rb-rest grob)
   (let ((code (assv-ref '((0 . #xE4E3) (1 . #xE4E4) (2 . #xE4E5)
                           (3 . #xE4E6) (4 . #xE4E7))
                 (ly:grob-property grob 'duration-log))))
     (if code (smufl-stencil grob code 0) (ly:rest::print grob))))

#(define (rb-accidental grob)
   (let ((code (assv-ref '((0 . #xE261) (-1/2 . #xE260) (1/2 . #xE262)
                           (-1 . #xE264) (1 . #xE263))
                 (ly:grob-property grob 'alteration))))
     (if code (smufl-stencil grob code 0)
         (ly:accidental-interface::print grob))))

#(define (rb-clef grob)
   (let* ((name (ly:grob-property grob 'glyph-name))
          (change (string-suffix? "_change" name))
          (code (if (string-prefix? "clefs.F" name) #xE062 #xE050)))
     (smufl-stencil grob code (if change -2 0))))

%% --- Chord symbols ---------------------------------------------------------

#(define (rb-root pitch lower?)
   (let ((name (vector-ref #("C" "D" "E" "F" "G" "A" "B")
                 (ly:pitch-notename pitch)))
         (alt (ly:pitch-alteration pitch)))
     (make-concat-markup
      (cond ((= alt -1/2) (list name "♭"))
            ((= alt 1/2) (list name "♯"))
            (else (list name))))))

rbExceptions = {
  <c es g bes>1-\markup "–7"
  <c e g b>1-\markup "Maj7"
  <c e g b d'>1-\markup "Maj9"
  <c es g bes d'>1-\markup "–9"
  <c e g bes>1-\markup "7"
  <c e g bes des'>1-\markup \concat { "7" \fontsize #-2.5 "(♭9)" }
  <c e g bes d' a'>1-\markup "13"
  <c e g a>1-\markup "6"
  <c es g a>1-\markup "–6"
  <c es ges bes>1-\markup \concat { "–7" \fontsize #-2.5 "(♭5)" }
  <c es ges beses>1-\markup "°7"
}

%% --- Text blocks -----------------------------------------------------------

#(define-markup-command (heading layout props letter text) (markup? markup?)
   (interpret-markup layout props
     #{ \markup \line \vcenter {
          \override #'(thickness . 2) \override #'(box-padding . 0.4)
          \box \fontsize #2 #letter
          \hspace #0.6 \fontsize #3 #text } #}))

#(define-markup-command (sheet-title layout props title style source)
   (markup? markup? markup?)
   (interpret-markup layout props
     #{ \markup \column {
          \fill-line { \fontsize #9 #title }
          \vspace #0.1
          \fill-line { \fontsize #1 #style \fontsize #1 #source }
          \vspace #-0.3
          \override #'(thickness . 3) \draw-hline
          \vspace #0.4 } #}))

#(define-markup-command (tip layout props text) (markup?)
   (interpret-markup layout props
     #{ \markup \line { \hspace #1 \fontsize #2 "•" \hspace #0.4
          \override #'(baseline-skip . 3.0) \fontsize #2 \override #'(line-width . 96) #text } #}))

%% --- Page and score defaults ----------------------------------------------

\paper {
  #(set-paper-size "a4")
  property-defaults.fonts.serif = "Petaluma Script"
  property-defaults.fonts.sans = "Petaluma Script"
  left-margin = 14\mm
  right-margin = 14\mm
  top-margin = 11\mm
  bottom-margin = 10\mm
  indent = 0
  ragged-right = ##f
  ragged-last = ##f
  ragged-last-bottom = ##t
  markup-markup-spacing.padding = 1.4
  markup-system-spacing.padding = 1.2
  score-markup-spacing.padding = 1.5
  ragged-bottom = ##t
  print-page-number = ##f
  oddHeaderMarkup = ##f
  evenHeaderMarkup = ##f
}

\layout {
  \context {
    \Score
    \override NoteHead.stencil = #rb-note-head
    \override NoteHead.stem-attachment = #rb-stem-attachment
    \override Rest.stencil = #rb-rest
    \override Accidental.stencil = #rb-accidental
    \override Clef.stencil = #rb-clef
    \override Stem.thickness = 1.7
    \override Beam.beam-thickness = 0.55
    \override StaffSymbol.thickness = 1.2
    \override BarLine.hair-thickness = 2.2
    \override TimeSignature.font-name = "Petaluma Script"
    \override Fingering.font-name = "Petaluma Script"
    \override Fingering.font-features = #'("kern")
    \override Fingering.font-size = -2
    \omit BarNumber
  }
  \context {
    \ChordNames
    chordRootNamer = #rb-root
    chordNameExceptions = #(sequential-music-to-chord-exceptions rbExceptions #t)
    \override ChordName.font-size = 3.5
    \override ChordName.font-name = "Petaluma Script"
  }
}

%% The fonts must be registered after set-global-staff-size, which resets the
%% font map; otherwise LilyPond silently falls back to other fonts.
#(ly:font-config-add-font (ly:find-file "petaluma.otf"))
#(ly:font-config-add-font (ly:find-file "petalumascript.otf"))
