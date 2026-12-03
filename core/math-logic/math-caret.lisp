(defpackage :gl-editor.core.math-logic.math-caret
  (:use :cl)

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
		#:math-caret-site-kind
		
		#:math-caret-site-node
		#:math-caret-site-owner
		#:math-caret-site-parent
		
		#:math-caret-site-region
		#:math-caret-site-depth
		
		#:math-caret-site-pixel-x
		#:math-caret-site-pixel-y
		
		#:translate-caret-sites
		;;#:offset-caret-sites
		)

  ;; caret graph
  (:import-from :gl-editor.core.math-engine.caret-graph
                :make-caret-graph
                :add-edge
		:find-neighbor)
  
  (:import-from :gl-editor.core.math-engine.math-placement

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
		:math-segment-layout-cache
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
  
  (:import-from :gl-editor.core.math-logic.math-lines
		:ensure-math-segment
		:safe-math-layout
		:lookup-math-caret-site)
  
  (:export
   #:math-segment-layout
   #:math-site-id->site
   #:math-left-boundary
   #:math-right-boundary
   #:math-site-id->pixel-x
   #:math-site-id->pixel-y
   #:pixel->math-site-id
   #:math-caret-y-positions
   #:next-math-caret-y
   #:caret-site-left
   #:caret-site-right
   #:caret-site-above
   #:caret-site-below
   #:find-nearest-site-in-region
   ))

(in-package :gl-editor.core.math-logic.math-caret)

(defun math-segment-layout (segment atlas)

  (let ((layout
         (math-segment-layout-cache segment)))

    (cond
      ((null layout)
       (setf (math-segment-layout-cache segment)
             (safe-math-layout
              (math-segment-ast segment)
              atlas)))

      ((math-layout-invalidated-p layout)
       (setf (math-segment-layout-cache segment)
             (safe-math-layout
              (math-segment-ast segment)
              atlas)))

      (t
       layout))))

(defun math-site-id->site
    (segment id atlas)

  (let ((layout
          (math-segment-layout
           segment
           atlas)))

    (lookup-math-caret-site
     layout
     id)))

(defun layout-site-id->site (layout id)
  "I already have a layout,
   don't rebuild one."
  
  (lookup-math-caret-site
   layout
   id))

(defun math-left-boundary (layout)
  (find :entry
        (math-layout-boundaries layout)
        :key #'segment-boundary-boundary-kind))

(defun math-right-boundary (layout)
  (find :exit
        (math-layout-boundaries layout)
        :key #'segment-boundary-boundary-kind))

(defun math-site-id->pixel-x
    (segment id atlas)

  (let ((site
         (layout-site-id->site
          segment
          id)))

    (if site
        (math-caret-site-pixel-x site)
        0)))

(defun math-site-id->pixel-y
    (segment id atlas)

  (let ((site
         (layout-site-id->site
          segment
          id)))

    (if site
        (math-caret-site-pixel-y site)
        0)))

(defun pixel->math-site-id
    (segment x y atlas)

  (let* ((layout
           (math-segment-layout
            segment
            atlas))

         (sites
           (math-layout-caret-sites layout))

         (site
           (when sites
             (reduce
              (lambda (a b)

                (let ((da
                        (+ (abs (- (math-caret-site-pixel-x a)
                                   x))
                           (abs (- (math-caret-site-pixel-y a)
                                   y))))

                      (db
                        (+ (abs (- (math-caret-site-pixel-x b)
                                   x))
                           (abs (- (math-caret-site-pixel-y b)
                                   y)))))

                  (if (< da db)
                      a
                      b)))

              sites))))

    (if site
        (math-caret-site-id site)
        0)))

(defun math-caret-y-positions (segment atlas)
  (let* ((segment (ensure-math-segment segment))
         (layout
           (math-segment-layout
            segment
            atlas)))
    (remove-duplicates
     (mapcar #'math-caret-site-pixel-y
             (math-layout-caret-sites layout))
     :test #'=)))

(defun next-math-caret-y (segment atlas current-y direction)
  (let ((ys
          (math-caret-y-positions
           segment
           atlas)))
    (if (eq direction :up)
        (find-if
         (lambda (y)
           (< y current-y))
         (sort (copy-seq ys) #'<)
         :from-end t)
        (find-if
         (lambda (y)
           (> y current-y))
         (sort (copy-seq ys) #'<)))))

(defun caret-site-left (layout site)
  (let ((graph
	 (math-layout-caret-graph layout)))
    
    (find-neighbor
     graph
     (math-caret-site-id site)
     :left)))

(defun caret-site-right (layout site)
  (let ((graph
	 (math-layout-caret-graph layout)))
    
    (find-neighbor
     graph
     (math-caret-site-id site)
     :right)))

(defun caret-site-above (layout site)
  (let ((graph
         (math-layout-caret-graph layout)))

    (find-neighbor
     graph
     (math-caret-site-id site)
     :up)))

(defun caret-site-below (layout site)
  (let ((graph
         (math-layout-caret-graph layout)))

    (find-neighbor
     graph
     (math-caret-site-id site)
     :down)))

(defun find-nearest-site-in-region
    (layout site target-region
            &key direction)

  (let ((x (math-caret-site-pixel-x site)))

    (car
     (sort
      (remove-if-not
       (lambda (candidate)

         (and
          (eq (math-caret-site-region candidate)
              target-region)

          (case direction
            (:left
             (< (math-caret-site-pixel-x candidate)
                x))

            (:right
             (> (math-caret-site-pixel-x candidate)
                x))

            (otherwise
             t))))

       (math-layout-caret-sites layout))

      #'<

      :key
      (lambda (candidate)
        (abs
         (- (math-caret-site-pixel-x candidate)
            x)))))))
