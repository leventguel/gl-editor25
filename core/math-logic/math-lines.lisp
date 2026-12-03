(defpackage :gl-editor.core.math-logic.math-lines
  (:use :cl
	:gl-editor.core.config
        :gl-editor.core.nodes
	)

  ;; document
  (:import-from :gl-editor.core.document
		:boundary
		:make-boundary
		:boundary-type
		
		:internal-boundary
		:make-internal-boundary
		:internal-boundary-boundary-type
		:internal-boundary-kind
		:internal-boundary-owner
		:internal-boundary-target-node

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

  ;; glyph-atlas
  (:import-from :gl-editor.fonts.glyph-atlas
                :atlas
                :glyph-atlas-ascent
                :glyph-atlas-descent
                :glyph-atlas-char-width
		:glyph-atlas-line-height
		)

  ;; nodes
  (:import-from :gl-editor.core.math-engine.nodes
                :math-ast-node)

  ;; parser
  (:import-from :gl-editor.core.math-engine.parser
		:parse-math-inline)

  ;; caret-sites
  (:import-from :gl-editor.core.math-engine.caret-sites
		:math-caret-site
		:make-math-caret-site
		:math-caret-site-id
		:math-caret-site-offset
		:math-caret-site-pixel-x
		:math-caret-site-pixel-y
		)

  ;; caret-graph
  (:import-from :gl-editor.core.math-engine.caret-graph
		:math-caret-graph
		:make-caret-graph)
		
  ;; math-placement
  (:import-from :gl-editor.core.math-engine.math-placement

		#:compute-insertion-positions
		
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
		
		)

  ;; math-layout
  (:import-from :gl-editor.core.math-engine.math-layout
		:layout-math-node)
  
  ;; document-projection
  (:import-from :gl-editor.core.document-projection
		;; segment hierarchy
		:segment
		:make-segment
		:segment-type
		:segment-p
		
		:segment-boundary
		:make-segment-boundary
		:segment-boundary-type
		:segment-boundary-boundary-kind
		
		:intra-segment-boundary
		:make-intra-segment-boundary
		:intra-segment-boundary-type
		:intra-segment-boundary-boundary-type
		:intra-segment-boundary-kind
		:intra-segment-boundary-owner
		:intra-segment-boundary-target-node
		
		:text-segment
		:make-text-segment
		:text-segment-text
		:text-segment-p
		
		:math-segment
		:make-math-segment
		:math-segment-source
		:math-segment-entry-boundary
		:math-segment-ast
		:math-segment-exit-boundary
		:math-segment-caret
		:math-segment-p
		
		;; document-line projection
		:document-line
		:make-document-line
		:document-line-segments
		
		;; legacy helpers
		:string->document-line
		:document-line-text
		:document-line-math
		:document-line-segment-count
		
		;; document-tree-to-segments
		:document-tree->segments
		:tree->document-line
		)
  
  (:export
   :ensure-math-segment
   :safe-math-layout
   :measure-math-segment-width
   :lookup-math-caret-site
   :layout-site-at-index
   :layout-site-at-offset
   :layout-site-id->index
   :layout-site-offset->index
   :layout-site->index
   :layout-site->insertion-index
   :insertion-index->layout-site
   ))

(in-package :gl-editor.core.math-logic.math-lines)

(defun ensure-math-segment (thing)
  (unless (typep thing 'math-segment)
    (error "Expected MATH-SEGMENT, got ~S"
           (type-of thing)))
  thing)

(defun safe-math-layout (source atlas &optional char-width)

  (handler-case

      (let* ((ast
               (parse-math-inline source))

             (layout
               (and ast
                    (math-ast-node ast)
                    (layout-math-node
                     (math-ast-node ast)
                     atlas
                     0
                     0))))

        layout)

    (error (e)

      (format t "~&SAFE-MATH-LAYOUT ERROR: ~A~%" e)
      
      (let* ((len (max 0 (length source)))
             (char-width
               (or char-width
                   (round (glyph-atlas-char-width atlas))))
             (w (* len char-width))
             (ascent (glyph-atlas-ascent atlas))
             (descent (- (glyph-atlas-descent atlas))))

        (make-math-layout
         :width w
         :ascent ascent
         :descent descent
         :boxes nil
	 :boundaries nil
         :caret-sites nil
	 :caret-graph nil)))))

(defun measure-math-segment-width (segment atlas)

  (ensure-math-segment segment)
  
  (typecase segment

    (math-segment
     (let* ((source (math-segment-source segment))
	    (ast    (math-segment-ast segment))
	    (layout (safe-math-layout ast atlas)))
       
       (math-layout-width layout)))

    (t
     0)))

(defun lookup-math-caret-site (layout id)
  (and
   (find id
         (math-layout-caret-sites layout)
         :key #'math-caret-site-offset
         :test #'=))
   (find id
         (math-layout-caret-sites layout)
         :key #'math-caret-site-id
         :test #'=)
  )

(defun layout-site-at-index (layout index)
  (let ((sites (math-layout-caret-sites layout)))
    (when (and (>= index 0)
               (< index (length sites)))
      (nth index sites))))

(defun layout-site-at-offset (layout offset)
  (let ((sites (math-layout-caret-sites layout)))
    (when (and (>= offset 0)
               (< offset (length sites)))
      (nth offset sites))))


(defun layout-site-id->index (layout id)
  (position id
            (math-layout-caret-sites layout)
            :key #'math-caret-site-id
            :test #'=))

(defun layout-site-offset->index (layout offset)
  (position offset
            (math-layout-caret-sites layout)
            :key #'math-caret-site-offset
            :test #'=))

(defun layout-site->index (layout site)
  (position site
            (math-layout-caret-sites layout)
            :test #'eq))

(defun layout-site->insertion-index (layout site)
  (declare (ignore layout))

  (format t "~&SITE=~A INSERTION-INDEX=~A~%"
          (math-caret-site-id site)
          (compute-insertion-positions (list site)))

  (compute-insertion-positions (list site)))

(defun insertion-index->layout-site (layout idx)
  (find idx
        (math-layout-caret-sites layout)
        :key #'math-layout-insertion-positions))
