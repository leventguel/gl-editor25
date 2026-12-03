(defpackage :gl-editor.core.math-engine.math-layout
  (:use :cl
	:gl-editor.core.config
        :gl-editor.fonts.glyph-atlas
        :gl-editor.core.math-engine.math-placement)
  
  (:import-from :gl-editor.core.document
		:boundary
		:make-boundary
		:boundary-type

		:internal-boundary
		:make-internal-boundary
		:internal-boundary-boundary-type
		:internal-boundary-kind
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

  (:import-from :gl-editor.core.math-engine.nodes
                :math-row
                :make-math-row
                :math-row-items
                :math-row-p
                :make-math-row-items
		:math-linebreak
		:make-math-linebreak
		:math-linebreak-p
                :math-ast
                :math-ast-node
                :math-ast-p
                :make-math-ast
                :math-glyph
                :make-math-glyph
                :math-glyph-char
                :math-glyph-p
                :math-sup
                :make-math-sup
                :math-sup-base
                :math-sup-script
                :math-sup-p
                :math-sub
                :make-math-sub
                :math-sub-base
                :math-sub-script
                :math-sub-p
                :math-frac
                :make-math-frac
                :math-frac-numerator
                :math-frac-denominator
                :math-frac-p
                :math-sqrt
                :make-math-sqrt
                :math-sqrt-inner
                :math-sqrt-p
                :math-op
                :make-math-op
                :math-op-char
                :math-op-p
                :mrow
                :mg
                :msup
                :msub
                :mfrac
                :msqrt
                :mop
                :math-children)

  (:import-from :gl-editor.core.math-engine.caret-sites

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
  
  (:import-from :gl-editor.core.math-engine.math-placement
		:compute-insertion-positions
		
		;; math region
		:math-region
		:make-math-region
		:math-region-type
		:math-region-node
		:math-region-owner
		:math-region-parent
		:math-region-depth
		:math-region-start-site
		:math-region-end-site
		:math-region-min-x
		:math-region-min-y
		:math-region-max-x
		:math-region-max-y

		)

  ;; caret graph
  (:import-from :gl-editor.core.math-engine.caret-graph
                :make-caret-graph
                :add-edge
		:dump-caret-graph)
  
  (:export
   :compute-math-layout
   :layout-math-node
   ))

(in-package :gl-editor.core.math-engine.math-layout)

;; AST version
(defun compute-math-layout (node atlas x baseline)

  (cond

    ;; ------------------------------------------------------------
    ;; Glyph
    ;; ------------------------------------------------------------

    ((math-glyph-p node)
     (make-glyph-layout
      atlas
      (math-glyph-char node)
      x
      baseline))

    ;; ------------------------------------------------------------
    ;; Row
    ;; ------------------------------------------------------------

    ((math-row-p node)
     (let ((cur-x x)
	   (cur-baseline baseline)
	   (max-width 0)
           (boxes '())
	   (carets '())
	   (offset 0)
	   (item-index 0)
	   (line-ascent 0)
	   (line-descent 0)
	   (line-height (round (glyph-atlas-line-height *atlas*)))
	   )

       (dolist (item (math-row-items node))

	 (format t "~&ROW ITEM=~S~%" item)
	 
	 (cond

	   ;; ------------------------------------------------------------
	   ;; Linebreak
	   ;; ------------------------------------------------------------

	   ((math-linebreak-p item)

	    (format t
		    "~&LINEBREAK baseline=~A line-ascent=~A line-descent=~A sum=~A~%"
		    cur-baseline
		    line-ascent
		    line-descent
		    (+ line-ascent line-descent))
	    
	    (setf max-width
		  (max max-width
                       (- cur-x x)))
	    
	    (setf cur-x x)
	    
	    (incf cur-baseline (+ line-ascent line-descent))
	    (setf line-ascent 0)
	    (setf line-descent 0)
	    )

	   (t

	    (let ((layout
                   (compute-math-layout
                    item
                    atlas
                    cur-x
                    cur-baseline)))

              ;; IMPORTANT:
              ;; use layout width, not the last box's right edge.
	      (format t
		      "~&ITEM before x=~A baseline=~A line-ascent=~A line-descent=~A sum=~A width=~A~%"
		      cur-x
		      cur-baseline
		      line-ascent
		      line-descent
		      (+ line-ascent line-descent)
		      (math-layout-width layout))
	      
              (incf cur-x
                    (math-layout-width layout))

	      (format t
		      "~&ITEM after x=~A baseline=~A line-ascent=~A line-descent=~A sum=~A width=~A~%"
		      cur-x
		      cur-baseline
		      line-ascent
		      line-descent
		      (+ line-ascent line-descent)
		      (math-layout-width layout))
	      
              (setf line-ascent
                    (max line-ascent
			 (math-layout-ascent layout)))
	      
              (setf line-descent
                    (max line-descent
			 (math-layout-descent layout)))
	      
              (setf boxes
                    (nconc boxes
                           (math-layout-boxes layout)))
	      
	      ;; Caret sites
	      #|
	      (dolist (site (math-layout-caret-sites layout))
		(push site carets))
	      |#
	      (dolist (site (math-layout-caret-sites layout))
                ;; Skip the first site of every child after the first:
                ;; it is the same boundary as the previous child's last site.
                (unless (and (> item-index 0)
                             (= (math-caret-site-offset site) 0))
                  (push
                   (make-math-caret-site
		    :id (math-caret-site-id site)
                    :offset (+ offset
                               (math-caret-site-offset site))

                    :pixel-x (math-caret-site-pixel-x site)
                    :pixel-y (math-caret-site-pixel-y site)
                    :region (math-caret-site-region site))
                   carets)))

              ;; Number of document/math positions contributed
              (incf offset
                    (1- (length (math-layout-caret-sites layout))))
              ;;(length (math-layout-caret-sites layout)))
              (incf item-index)
	      ))))

       (let* ((final-carets (nreverse (copy-list carets)))

	      (insertion-positions
               (compute-insertion-positions
		final-carets))
	      
	      (graph
	       (make-caret-graph
		:sites final-carets)))

	 (loop
	       for a in final-carets
	       for b in (rest final-carets)
	       do
	       (add-edge graph
			 (math-caret-site-id a)
			 (math-caret-site-id b)
			 :right)
	       
	       (add-edge graph
			 (math-caret-site-id b)
			 (math-caret-site-id a)
			 :left))

	 #|
	 (format t "~&COMPUTE-MATH-LAYOUT ROW CARETS BEFORE RETURN~%")

	 (dolist (s final-carets)
	 (format t
	 "~& offset=~A x=~A region=~A~%"
	 (math-caret-site-offset s)
	 (math-caret-site-pixel-x s)
	 (math-caret-site-region s)))
	 |#
	 ;;(format t "~&CARETS: ~A ~%FINAL-CARETS: ~A~%" carets final-carets)


	 (let ((final-width
		(max max-width
		     (- cur-x x))))
	   
	   (let ((min-y most-positive-fixnum)
		 (max-y most-negative-fixnum))
	     
	     (dolist (box boxes)
	       (setf min-y
		     (min min-y
			  (math-box-y box)))
	       
	       (setf max-y
		     (max max-y
			  (+ (math-box-y box)
			     (math-box-height box)))))
	     
	     (format t
		     "~&BOX EXTENTS min-y=~A max-y=~A height=~A~%"
		     min-y
		     max-y
		     (- max-y min-y))

	     (dump-caret-graph graph)
	     
	     (make-math-layout
	      :width final-width ;;(- cur-x x)
	      :ascent (- baseline min-y)
	      :descent (- max-y baseline)
	      :boxes boxes
	      :caret-sites final-carets ;;(nreverse carets) ;;final-carets 
	      :caret-graph graph
	      ;;:insertion-positions insertion-positions
	      
	      ))))))
    
    ;; ------------------------------------------------------------
    ;; Superscript
    ;; ------------------------------------------------------------

    ((math-sup-p node)

     (let* ((base
             (compute-math-layout
              (math-sup-base node)
              atlas
              x
              baseline))

            ;; Scripts are currently glyph/row ASTs, so lay them out
            ;; initially at the same baseline and translate afterward.
            (script
             (compute-math-layout
              (math-sup-script node)
              atlas
              x
              baseline)))

       (place-superscript
        atlas
        base
        script)))


    ;; ------------------------------------------------------------
    ;; Subscript
    ;; ------------------------------------------------------------

    ((math-sub-p node)

     (let* ((base
             (compute-math-layout
              (math-sub-base node)
              atlas
              x
              baseline))

            (script
             (compute-math-layout
              (math-sub-script node)
              atlas
              x
              baseline)))

       (place-subscript
        atlas
        base
        script)))


    ;; ------------------------------------------------------------
    ;; Fraction
    ;; ------------------------------------------------------------

    ((math-frac-p node)

     (let* ((numerator
             (compute-math-layout
              (math-frac-numerator node)
              atlas
              x
              baseline))

            (denominator
             (compute-math-layout
              (math-frac-denominator node)
              atlas
              x
              baseline)))

       (place-fraction
        atlas
        numerator
        denominator
        x
        baseline)))


    ;; ------------------------------------------------------------
    ;; Square root
    ;; ------------------------------------------------------------

    ((math-sqrt-p node)

     (let ((inner
            (compute-math-layout
             (math-sqrt-inner node)
             atlas
             x
             baseline)))

       (place-radical
        atlas
        inner
        x
        baseline)))


    ;; ------------------------------------------------------------
    ;; Big operator
    ;; ------------------------------------------------------------

    ((math-op-p node)

     (place-big-operator
      atlas
      (math-op-char node)
      x
      baseline))


    ;; ------------------------------------------------------------
    ;; Unknown
    ;; ------------------------------------------------------------

    (t
     (error "Unsupported math node: ~S" node))))

(defun layout-math-node (ast atlas x baseline)
  (compute-math-layout ast atlas x baseline))
