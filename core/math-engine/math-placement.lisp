(defpackage :gl-editor.core.math-engine.math-placement
  (:use #:cl
        #:gl-editor.fonts.glyph-atlas)

  (:import-from :gl-editor.core.document

		:boundary
		:make-boundary
		:boundary-type
		
		:make-internal-boundary
		:internal-boundary-boundary-type
		:internal-boundary-kind
		:internal-boundary-owner
		:internal-boundary-target-node

		;; position
		#:document-position
		#:make-document-position
		#:document-position-node
		#:document-position-anchor
		#:document-position-range
		#:document-position-offset
		#:document-position-kind

		;; math anchor
		#:math-anchor
		#:make-math-anchor
		#:math-anchor-node
		#:math-anchor-owner
		#:math-anchor-parent
		#:math-anchor-kind
		#:math-anchor-region
		#:math-anchor-offset
		#:math-anchor-depth
		#:math-anchor-role
		
		)
  
  ;; caret sites
  (:import-from :gl-editor.core.math-engine.caret-sites

		;; math caret
		#:math-caret
		#:make-math-caret
		#:math-caret-node
		#:math-caret-kind
		#:math-caret-offset
		#:math-caret-source-position
		#:math-caret-pixel-x
		#:math-caret-pixel-y
		#:math-caret-boundary
		
		;; math caret site
		#:math-caret-site
		#:make-math-caret-site
		#:math-caret-site-id
		#:math-caret-site-offset
		#:math-caret-site-kind
		
		#:math-caret-site-node
		#:math-caret-site-owner
		#:math-caret-site-parent

		#:math-caret-site-region
		#:math-caret-site-depth
		
		#:math-caret-site-pixel-x
		#:math-caret-site-pixel-y
		
		#:translate-caret-sites
		#:offset-caret-sites
		)

  ;; caret graph
  (:import-from :gl-editor.core.math-engine.caret-graph
		:make-caret-graph
		:add-edge
		:dump-caret-graph)

  (:export
   ;; helpers
   :next-caret-site-id
   :compute-insertion-positions
   
   ;; layout
   #:math-layout
   #:make-math-layout
   #:math-layout-p
   #:math-layout-width
   #:math-layout-ascent
   #:math-layout-descent
   #:math-layout-boxes
   #:math-layout-boundaries
   #:math-layout-anchors
   #:math-layout-caret-sites
   #:math-layout-caret-graph
   #:math-layout-insertion-positions
   #:math-layout-regions
   #:math-layout-invalidated-p
   
   ;; region
   #:math-region
   #:make-math-region
   #:math-region-type
   #:math-region-node
   #:math-region-owner
   #:math-region-parent
   #:math-region-depth
   #:math-region-start-site
   #:math-region-end-site
   #:math-region-min-x
   #:math-region-min-y
   #:math-region-max-x
   #:math-region-max-y
   
   ;; boxes
   #:math-box
   #:make-math-box
   #:math-box-x
   #:math-box-y
   #:math-box-width
   #:math-box-height
   #:math-box-baseline
   #:math-box-char
   #:math-box-kind

   ;; glyph/layout
   #:glyph-ascent
   #:glyph-descent
   #:make-glyph-layout
   #:place-glyph

   ;; scripts
   #:place-script-layout
   #:place-superscript
   #:place-subscript

   ;; fractions/radicals/operators
   #:place-fraction
   #:place-radical
   #:place-big-operator

   ;; box utilities
   #:boxes-width
   #:boxes-height
   #:boxes-min-x
   #:boxes-max-x
   #:boxes-min-y
   #:boxes-max-y
   #:translate-box
   #:translate-boxes))

(in-package :gl-editor.core.math-engine.math-placement)

;; ------------------------------------------------------------------
;; NOTE
;;
;; math-layout is currently defined here because the placement layer
;; constructs and returns math-layout objects.
;;
;; Architecturally it probably belongs in math-layout.lisp since it is
;; the primary result produced by compute-math-layout.
;;
;; Leave it here for now while the caret-site / region / anchor model
;; is still evolving. Refactor later once the math editing model has
;; stabilized.
;; ------------------------------------------------------------------

(defstruct math-layout
  width
  height
  ascent
  descent

  boxes

  boundaries
  anchors
  caret-sites
  caret-graph

  insertion-positions

  regions

  ;; Layout lifecycle
  invalidated-p)

(defstruct math-region
  type
  node
  owner
  parent
  depth
  
  start-site
  end-site

  min-x
  min-y
  max-x
  max-y)

(defstruct math-box
  x
  y
  width
  height

  baseline

  char
  kind)


;; helpers
(let ((counter 0))

  (defun next-caret-site-id ()
    (incf counter)))

(defun compute-insertion-positions (sites)
  (let ((result '())
        (last-x nil)
        (last-y nil)
        (insert-index -1))

    (dolist (site sites)

      #|
      (unless (and last-x
                   (= (math-caret-site-pixel-x site) last-x)
                   (= (math-caret-site-pixel-y site) last-y))
      |#
        (incf insert-index)

        (push site result)

        (setf last-x (math-caret-site-pixel-x site)
              last-y (math-caret-site-pixel-y site))

	)

      (nreverse result)))

;;;; ------------------------------------------------------------------
;;;; Basic glyph metrics
;;;; ------------------------------------------------------------------

(defun glyph-ascent (glyph)
  ;; yoff is relative to the baseline in stb_truetype's bitmap metrics.
  (max 0 (- 
	    (glyph-yoff glyph))))

(defun glyph-descent (glyph)
  (max 0 (+ (glyph-yoff glyph)
            (glyph-h glyph))))

(defun place-glyph (atlas ch x baseline)
  (let ((g (glyph-atlas-get-glyph atlas ch)))
    (unless g
      (error "No glyph for character ~S" ch))

    (make-math-box
     :x        (+ x (glyph-xoff g))
     :y        (+ baseline (glyph-yoff g))
     :width    (glyph-w g)
     :height   (glyph-h g)
     :baseline baseline
     :char     ch
     :kind     :glyph)))

(defun make-glyph-layout (atlas ch x baseline)
  (let* ((glyph (glyph-atlas-get-glyph atlas ch))
         (box (place-glyph atlas ch x baseline))
         (advance (glyph-xadv glyph))
         (carets
          (list
           (make-math-caret-site
	    :id      (next-caret-site-id)
	    :offset 0
            :pixel-x x
            :pixel-y baseline
            :region  nil)
           (make-math-caret-site
            :id      (next-caret-site-id)
	    :offset 1
            :pixel-x (+ x advance)
            :pixel-y baseline
            :region  nil)
	   ))
	 
	   (graph
	    (make-caret-graph
             :sites carets))
	 
	 )
    
    ;; glyph caret sites left and right of each glyph
    (loop
	for a in carets
	for b in (rest carets)
	do
	(add-edge graph
                  (math-caret-site-id a)
                  (math-caret-site-id b)
                  :right)
	
	(add-edge graph
                  (math-caret-site-id b)
                  (math-caret-site-id a)
                  :left))
    
    (make-math-layout
     :width       advance
     :height      (+ (glyph-ascent glyph)
		     (glyph-descent glyph))
     :ascent      (glyph-ascent glyph)
     :descent     (glyph-descent glyph)
     :boxes       (list box)
     :caret-sites carets
     :caret-graph graph)))

;;;; ------------------------------------------------------------------
;;;; Box utilities
;;;; ------------------------------------------------------------------

(defun boxes-width (boxes)
  (if (null boxes)
      0
      (- (apply #'max
                (mapcar (lambda (b)
                          (+ (math-box-x b)
                             (math-box-width b)))
                        boxes))
         (apply #'min
                (mapcar #'math-box-x boxes)))))


(defun boxes-height (boxes)
  (if (null boxes)
      0
      (- (apply #'max
                (mapcar (lambda (b)
                          (+ (math-box-y b)
                             (math-box-height b)))
                        boxes))
         (apply #'min
                (mapcar #'math-box-y boxes)))))


(defun boxes-min-x (boxes)
  (if boxes
      (apply #'min (mapcar #'math-box-x boxes))
      0))


(defun boxes-max-x (boxes)
  (if boxes
      (apply #'max
             (mapcar (lambda (b)
                       (+ (math-box-x b)
                          (math-box-width b)))
                     boxes))
      0))


(defun boxes-min-y (boxes)
  (if boxes
      (apply #'min (mapcar #'math-box-y boxes))
      0))


(defun boxes-max-y (boxes)
  (if boxes
      (apply #'max
             (mapcar (lambda (b)
                       (+ (math-box-y b)
                          (math-box-height b)))
                     boxes))
      0))

(defun translate-box (box dx dy)
  (make-math-box
   :x (+ (math-box-x box) dx)
   :y (+ (math-box-y box) dy)
   :width (math-box-width box)
   :height (math-box-height box)
   :baseline (+ (math-box-baseline box) dy)
   :char (math-box-char box)
   :kind (math-box-kind box)))

(defun translate-boxes (boxes dx dy)
  (mapcar (lambda (box)
            (translate-box box dx dy))
          boxes))

;;;; ------------------------------------------------------------------
;;;; Superscript / subscript
;;;; ------------------------------------------------------------------

(defun place-script-layout (atlas base-layout script-layout direction)
  "Place SCRIPT-LAYOUT after the right edge of BASE-LAYOUT."

  (let* ((base-boxes   (math-layout-boxes base-layout))
         (script-boxes (math-layout-boxes script-layout)))

    (if (or (null base-boxes)
            (null script-boxes))
        base-layout

        (let* ((base-right (boxes-max-x base-boxes))

               (script-left (boxes-min-x script-boxes))

               (dx (- base-right script-left))

               (shift
                (if (eq direction :super)
                    (glyph-atlas-superscript-shift-up atlas)
                    (glyph-atlas-subscript-shift-down atlas)))

               (base-baseline
                (math-box-baseline (first base-boxes)))

               (script-baseline
                (if (eq direction :super)
                    (- base-baseline shift)
                    (+ base-baseline shift)))

               (current-script-baseline
                (math-box-baseline (first script-boxes)))

               (dy (- script-baseline
                      current-script-baseline))

               ;; ---------------------------------
               ;; boxes
               ;; ---------------------------------

               (shifted-script
                (translate-boxes script-boxes
                                 dx
                                 dy))

               (boxes
                (append base-boxes
                        shifted-script))

               ;; ---------------------------------
               ;; carets
               ;; ---------------------------------

               (base-carets
                (math-layout-caret-sites base-layout))

               (script-carets
                 (translate-caret-sites
                  (math-layout-caret-sites script-layout)
                  dx
                  dy
                  (if (eq direction :super)
                      :superscript
                      :subscript)
		  ))

               (all-carets
                (append base-carets
                        script-carets))

               ;; ---------------------------------

               (min-x (boxes-min-x boxes))
               (max-x (boxes-max-x boxes))
               (min-y (boxes-min-y boxes))
               (max-y (boxes-max-y boxes)))

          (make-math-layout
           :width (- max-x min-x)

           :ascent
           (- base-baseline min-y)

           :descent
           (- max-y base-baseline)

           :boxes boxes

           :caret-sites all-carets)))))

(defun place-superscript (atlas base-layout script-layout)
  (place-script-layout atlas
                       base-layout
                       script-layout
                       :super))

(defun place-subscript (atlas base-layout script-layout)
  (place-script-layout atlas
                       base-layout
                       script-layout
                       :sub))


;;;; ------------------------------------------------------------------
;;;; Fraction
;;;; ------------------------------------------------------------------

(defun place-fraction (atlas numerator-layout denominator-layout
                       x baseline)  
  "Place a fraction centered around BASELINE."

  ;;(error "PLACE-FRACTION VERSION MARKER")
  
  (let* ((num-boxes (math-layout-boxes numerator-layout))
         (den-boxes (math-layout-boxes denominator-layout))

         (num-width (math-layout-width numerator-layout))
         (den-width (math-layout-width denominator-layout))

         (width (max num-width den-width))

         ;; Desired empty space between glyphs and fraction bar.
         (gap 3)

         ;; Keep the existing bar thickness.
         (bar-thickness
           (max 1
                (round
                 (glyph-atlas-fraction-bar-thickness atlas))))

         ;; Child layouts are initially centered around baseline 0.
         ;;
         ;; First find their actual bounding boxes.
         (num-min-y
           (if num-boxes
               (boxes-min-y num-boxes)
               0))

         (num-max-y
           (if num-boxes
               (boxes-max-y num-boxes)
               0))

         (den-min-y
           (if den-boxes
               (boxes-min-y den-boxes)
               0))

         (den-max-y
           (if den-boxes
               (boxes-max-y den-boxes)
               0))

         ;; Position the numerator so its bottom is `gap` above
         ;; the top of the fraction bar.
         (bar-top
           (- baseline
              (/ bar-thickness 2)))

         (bar-bottom
           (+ baseline
              (/ bar-thickness 2)))

         (num-dy
           (- (- bar-top gap)
              num-max-y))

         ;; Position denominator so its top is `gap` below
         ;; the bottom of the fraction bar.
         (den-dy
           (+ (+ bar-bottom gap)
              (- den-min-y)))

         (num-x
           (+ x
              (/ (- width num-width) 2)))

         (den-x
           (+ x
              (/ (- width den-width) 2)))

         (num-dx
           (- num-x
              (boxes-min-x num-boxes)))

         (den-dx
           (- den-x
              (boxes-min-x den-boxes)))

         (shifted-num
           (translate-boxes
            num-boxes
            num-dx
            num-dy))

         (shifted-den
           (translate-boxes
            den-boxes
            den-dx
            den-dy))

	 (shifted-num-carets
	  (translate-caret-sites
	   (math-layout-caret-sites numerator-layout)
	   num-dx
	   num-dy
	   :numerator))

	 (shifted-den-carets
	   (translate-caret-sites
	    (math-layout-caret-sites denominator-layout)
	    den-dx
	    den-dy
	    :denominator))

	 (num-region
	  (make-math-region
	   :type :numerator
	   
	   :start-site
	   (and
	    (math-caret-site-offset
	     (first shifted-num-carets))
	    (math-caret-site-id
	     (first shifted-num-carets)))

	   :end-site
	   (and
	    (math-caret-site-offset
	     (car (last shifted-num-carets)))
	    (math-caret-site-id
	     (car (last shifted-num-carets))))
	   
	   :min-x (boxes-min-x shifted-num)
	   :min-y (boxes-min-y shifted-num)
	   :max-x (boxes-max-x shifted-num)
	   :max-y (boxes-max-y shifted-num)))
	 
	 (den-region
	  (make-math-region
	   :type :denominator
	   
	   :start-site
	   (and
	    (math-caret-site-offset
	     (first shifted-den-carets))
	    (math-caret-site-id
	     (first shifted-den-carets)))
	   
	   :end-site
	   (and
	    (math-caret-site-offset
	     (car (last shifted-den-carets)))
	    (math-caret-site-id
	     (car (last shifted-den-carets))))
	   
	   :min-x (boxes-min-x shifted-den)
	   :min-y (boxes-min-y shifted-den)
	   :max-x (boxes-max-x shifted-den)
	   :max-y (boxes-max-y shifted-den)))
	 
         (bar-box
          (make-math-box
           :x x
           :y bar-top
           :width width
           :height bar-thickness
           :baseline baseline
           :char nil
           :kind :rect))
	 
         (boxes
           (append shifted-num
                   shifted-den
                   (list bar-box)))

         (min-y
           (boxes-min-y boxes))

         (max-y
          (boxes-max-y boxes))

	 (all-carets
         (append shifted-num-carets
                 shifted-den-carets))

	 (insertion-positions
	  (compute-insertion-positions all-carets))
	 
	 (graph
         (make-caret-graph
           :sites all-carets))
	 
	 )


    (format t "~&RAW NUM CARETS~%")
    (loop for s in (math-layout-caret-sites numerator-layout)
	  do
	  (format t
		  "~& id=~A x=~A y=~A~%"
		  (math-caret-site-id s)
		  (math-caret-site-pixel-x s)
		  (math-caret-site-pixel-y s)))

    (format t "~&RAW DEN CARETS~%")
    (loop for s in (math-layout-caret-sites denominator-layout)
	  do
	  (format t
		  "~& id=~A x=~A y=~A~%"
		  (math-caret-site-id s)
		  (math-caret-site-pixel-x s)
		  (math-caret-site-pixel-y s)))
    
    (format t
        "~&num-width=~A den-width=~A actual-num-boxes=~A actual-den-boxes=~A~%"
        num-width
        den-width
        (boxes-width num-boxes)
        (boxes-width den-boxes))

    (format t "~&SHIFTED NUM CARETS~%")
    
    (loop for s in shifted-num-carets do
	  (format t
		  "~& id=~A x=~A y=~A region=~A~%"
		  (math-caret-site-id s)
		  (math-caret-site-pixel-x s)
		  (math-caret-site-pixel-y s)
		  (math-caret-site-region s)))
    
    (format t "~&SHIFTED DEN CARETS~%")
    
    (loop for s in shifted-den-carets do
	  (format t
		  "~& id=~A x=~A y=~A region=~A~%"
		  (math-caret-site-id s)
		  (math-caret-site-pixel-x s)
		  (math-caret-site-pixel-y s)
		  (math-caret-site-region s)))

    ;; horizontal caret graph
    (loop for a in all-carets
      for b in (rest all-carets)
      do
        (add-edge graph
                  (math-caret-site-id a)
                  (math-caret-site-id b)
                  :right)

        (add-edge graph
                  (math-caret-site-id b)
                  (math-caret-site-id a)
                  :left))

    ;; vertical caret graph
    (loop
	  for num in shifted-num-carets
	  for den in shifted-den-carets
	  do
	  
	  (add-edge graph
		    (math-caret-site-id num)
		    (math-caret-site-id den)
		    :down)
	  
	  (add-edge graph
		    (math-caret-site-id den)
		    (math-caret-site-id num)
		    :up))

    (dump-caret-graph graph)
    
    (make-math-layout
     :width width
     :ascent (- baseline min-y)
     :descent (- max-y baseline)
     
     :boxes boxes

     :caret-sites all-carets
     :caret-graph graph
     ;;:insertion-positions insertion-positions

     :regions (list num-region
		    den-region)
     )))

;;;; ------------------------------------------------------------------
;;;; Radical
;;;; ------------------------------------------------------------------

(defun place-radical (atlas inner-layout x baseline)
  "Place a radical sign followed by INNER-LAYOUT."

  (let* ((rad-glyph
          (glyph-atlas-get-glyph atlas #\√))

         (radical
          (place-glyph atlas
                       #\√
                       x
                       baseline))

         (gap
          (glyph-atlas-radical-gap atlas))

         (inner-boxes
          (math-layout-boxes inner-layout))

         (inner-min-x
          (boxes-min-x inner-boxes))

         (inner-dx
          (- (+ x
                (glyph-xadv rad-glyph)
                gap)
             inner-min-x))

         (inner-first-baseline
          (if inner-boxes
              (math-box-baseline (first inner-boxes))
              baseline))

         (inner-dy
          (- baseline inner-first-baseline))

         (shifted-inner
          (translate-boxes inner-boxes
                           inner-dx
                           inner-dy))

         (boxes
          (cons radical shifted-inner))

         (min-y (boxes-min-y boxes))
         (max-y (boxes-max-y boxes))
         (max-x (boxes-max-x boxes)))

    (make-math-layout
     :width (- max-x x)
     :ascent (- baseline min-y)
     :descent (- max-y baseline)
     :boxes boxes)))


;;;; ------------------------------------------------------------------
;;;; Big operators
;;;; ------------------------------------------------------------------

(defun place-big-operator (atlas op-ch x baseline)
  (make-glyph-layout atlas op-ch x baseline))
