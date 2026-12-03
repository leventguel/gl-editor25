(defpackage :gl-editor.commands.movement
  (:use :cl
	:gl-editor.core.config
	:gl-editor.fonts.glyph-atlas
	)

  ;; buffer-core
  (:import-from :gl-editor.core.buffer.buffer-core
                :buffer-line
                :buffer-line-count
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

  ;; editor-state
  (:import-from :gl-editor.core.editor.editor-state
                :editor-selection-mode
                :editor-wrap-mode
                :editor-buffer
                :editor-cursor-x
                :editor-cursor-y
		:editor-cursor-boundary
		:editor-cursor-boundary-affinity
                :editor-goal-column
                :editor-cursor-mode
                :editor-cursor-geom
                :editor-cursor-mutation
                :editor-vertical-col
                :editor-vertical-start-line
                :editor-vertical-end-line
                :editor-visual-lines
                :editor-viewport
                :editor-viewport-width
                :editor-viewport-height
                :editor-canonical-selection

		:editor-topology-changed-p
		
		:topology-change
		:make-topology-change
		:topology-change-old-layout
		:topology-change-new-layout
		:topology-change-old-site
		:topology-change-new-site
		)

  ;; display map
  (:import-from :gl-editor.core.state-dependents.display-map
		
                :+projection-identity+
                :display-map
                :make-display-map
                :display-map-entries
		
                :display-map-entry
                :make-display-map-entry

		:cursor-key
                :make-cursor-key
                :cursor-key-logical-pos
                :cursor-key-source-pos
                :cursor-key=
                :cursor-key<
                :cursor-key>
		
		:source->logical
		:source->display
		:logical->display
		
                :make-identity-map-entry
                :dump-display-map-entry
		)

  ;; math-placement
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
  
  ;; caret sites
  (:import-from :gl-editor.core.math-engine.caret-sites

		;; math caret
		:math-caret
		:make-math-caret
		:math-caret-node
		:math-caret-kind
		:math-caret-offset
		:math-caret-source-position
		:math-caret-pixel-x
		:math-caret-pixel-y
		:math-caret-boundary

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
		
                :translate-caret-sites
                ;;:offset-caret-sites
		)

  ;; caret-graph
  (:import-from :gl-editor.core.math-engine.caret-graph

		:math-caret-edge
		:make-math-caret-edge
		:math-caret-edge-from
		:math-caret-edge-to
		:math-caret-edge-kind
		
		:math-caret-graph
		:math-caret-graph-sites
		:math-caret-graph-edges
		
		:make-caret-graph
		:graph-site-by-id
		:add-edge
		:add-bidirectional-edge
		:find-neighbors
		:find-neighbor
		:find-neighbor-site
		:dump-caret-graph
		
		)
  
  ;; math-lines
  (:import-from :gl-editor.core.math-logic.math-lines
		:ensure-math-segment
		:safe-math-layout
		:measure-math-segment-width
		:lookup-math-caret-site
		:layout-site-at-index
		:layout-site-id->index
		)

  ;; math-caret
  (:import-from :gl-editor.core.math-logic.math-caret
		:math-segment-layout
		:math-site-id->site
		:layout-site-id->site
		:math-site-id->pixel-x
		:math-site-id->pixel-y
		:pixel->math-site-id
		:math-caret-y-positions
		:next-math-caret-y
		:caret-site-left
		:caret-site-right
		:caret-site-above
		:caret-site-below
		:find-nearest-site-in-region
		)

  ;; visual-lines
  (:import-from :gl-editor.core.state-dependents.visual-lines
		
		:measure-segment-width
		:visible-line-end
		
		:visual-layout-display-map

		:visual-row-fragment-indices
		:visual-layout-fragments
                :visual-layout-default-line-height
                :visual-layout-rows
                :visual-layout-total-rows
		:visual-fragment-type
		:visual-fragment-pos
		:visual-fragment-width
                :visual-fragment-v-col-start
                :visual-fragment-v-col-end
		:visual-fragment-segment
		:visual-fragment-logical-line
		:visual-fragment-logical-start
		:visual-fragment-logical-end
		:visual-fragment-source-start
		:visual-fragment-source-end
                :logical->visual
                :visual->logical
                :find-fragment-in-row
                :prev-fragment-in-row
                :next-fragment-in-row
		:pixel-x->logical
		:pixel-y->logical
		)

  ;; layout
  (:import-from :gl-editor.core.state-dependents.layout
		:text-fragment-at-boundary
		:fragments-at-position)
  
  ;; cursor-state
  (:import-from :gl-editor.core.state-dependents.cursor-state
		:cursor-pixel-x
		:cursor-pixel-y
                :sync-cursor-state
		)

  ;; canonical
  (:import-from :gl-editor.canonical.canonical
                :canonical-selection
                :canonical-selection-active-p
                :canonical-selection-logical-start
                :canonical-selection-logical-end
		)

  ;; selection
  (:import-from :gl-editor.selection.selection
                :sync-editor->canonical
                :sync-canonical->editor
		)

  ;; canonical-helpers
  (:import-from :gl-editor.canonical-helpers.canonical-helpers
                :%set-logical-cursor-canonical
		)

  (:export :%backward-pos
           :%forward-pos
           :move-left
           :move-right
           :move-up
           :move-down
           :page-up
           :page-down
           :move-word-left
           :move-word-right
	   ))

(in-package :gl-editor.commands.movement)

;;; ------------------------------------------------------------
;;; Math navigation helpers
;;; ------------------------------------------------------------

(defun update-math-caret-from-site
    (segment site)

  (let ((caret
         (or (math-segment-caret segment)
             (setf (math-segment-caret segment)
                   (make-math-caret)))))

    (setf (math-caret-offset caret)
          (math-caret-site-id site)

          (math-caret-pixel-x caret)
          (math-caret-site-pixel-x site)

          (math-caret-pixel-y caret)
          (math-caret-site-pixel-y site))

    caret))

(defun enter-math-from-left (editor frag)

  (let ((target-index 0))

    (%set-logical-cursor-canonical
     editor
     (+ (visual-fragment-logical-start frag)
        target-index)
     (editor-cursor-y editor))

    t))

(defun enter-math-from-right (editor frag)

  (let* ((segment (visual-fragment-segment frag))
	 (layout (math-segment-layout segment *atlas*))
         (sites  (math-layout-caret-sites layout))
         (target-index
          (1- (length sites))))

    (%set-logical-cursor-canonical
     editor
     (+ (visual-fragment-logical-start frag)
        target-index)
     (editor-cursor-y editor))

    t))

(defun exit-math-to-left
    (editor frag)

  (%set-logical-cursor-canonical
   editor
   (visual-fragment-logical-start frag)
   (editor-cursor-y editor))

  t)

(defun exit-math-to-right
    (editor frag)

  (%set-logical-cursor-canonical
   editor
   (visual-fragment-logical-end frag)
   (editor-cursor-y editor))

  t)

(defun find-fragment-candidate-of-type
    (candidates type)

  (find-if
   (lambda (f)
     (typep
      (visual-fragment-type f)
      type))
   candidates))

(defun find-segment-candidate-of-type
    (candidates type)

  (find-if
   (lambda (f)
     (typep
      (visual-fragment-segment f)
      type))
   candidates))

(defun boundary-fragment-p (frag)
  (typep (visual-fragment-segment frag)
         'boundary))

(defun boundary-segment-p (frag)
  (typep (visual-fragment-segment frag)
	 'intra-segment-boundary))

(defun content-fragment-p (frag)
  (not (boundary-fragment-p frag)))

(defun math-fragment-p (frag)
  (typep (visual-fragment-segment frag)
	 'math-segment))

(defun math-fragment-at-left-boundary (candidates logical-col)
  (find-if
   (lambda (frag)
     (and (math-fragment-p frag)
          (= logical-col
             (visual-fragment-logical-start frag))))
   candidates))

(defun math-fragment-at-right-boundary (candidates logical-col)
  (find-if
   (lambda (frag)
     (and (math-fragment-p frag)
          (= logical-col
             (visual-fragment-logical-end frag))))
   candidates))


(defun clear-cursor-boundary (editor)
  (setf (editor-cursor-boundary editor) nil
        (editor-cursor-boundary-affinity editor) :normal))

(defun current-cursor-boundary-kind (editor)
  (let ((frag (editor-cursor-boundary editor)))
    (when frag
      (let ((segment (visual-fragment-segment frag)))
        (when (typep segment 'segment-boundary)
          (segment-boundary-boundary-kind segment))))))

(defun leave-cursor-boundary (editor)
  (clear-cursor-boundary editor))

(defun handle-stored-boundary-left (editor candidates)
  (let ((boundary (editor-cursor-boundary editor))
        (kind (current-cursor-boundary-kind editor)))
    (format t
	    "~&HANDLE-STORED-BOUNDARY kind=~A affinity=~A~%"
	    kind
	    (editor-cursor-boundary-affinity editor))
    (when boundary
      (case kind
	(:entry
	 (let ((col (1- (visual-fragment-logical-start boundary))))
	   (clear-cursor-boundary editor)
	   (%set-logical-cursor-canonical
	    editor 
	    col
	    (editor-cursor-y editor))
	   (setf (editor-cursor-boundary-affinity editor)
		 :text-before-math)
	   t))
        (:exit
         ;; Left from exit: enter math at its last caret site.
         (let ((math-frag
                (find-segment-candidate-of-type candidates 'math-segment)))
           (when math-frag
             (clear-cursor-boundary editor)
             (enter-math-from-right editor math-frag))))
        (otherwise nil)))))

(defun handle-stored-boundary-right (editor candidates)
  (let ((boundary (editor-cursor-boundary editor))
        (kind (current-cursor-boundary-kind editor)))
    (format t
	    "~&HANDLE-STORED-BOUNDARY kind=~A affinity=~A~%"
	    kind
	    (editor-cursor-boundary-affinity editor))
    (when boundary
      (case kind
        (:entry
         ;; Right from entry: enter math at its first caret site.
         (let ((math-frag
                (find-segment-candidate-of-type candidates 'math-segment)))
           (when math-frag
             (clear-cursor-boundary editor)
             (enter-math-from-left editor math-frag))))
	(:exit
	 (let ((col (1+ (visual-fragment-logical-end boundary))))
	   (clear-cursor-boundary editor)
	   (%set-logical-cursor-canonical
	    editor
	    col
	    (editor-cursor-y editor))
	   (setf (editor-cursor-boundary-affinity editor)
		 :text-after-math)
	   t))
        (otherwise nil)))))

(defun find-segment-boundary-fragment (candidates kind)
  (find-if
   (lambda (frag)
     (let ((segment (visual-fragment-segment frag)))
       (and (typep segment 'segment-boundary)
            (eq (segment-boundary-boundary-kind segment)
                kind))))
   candidates))

(defun transition-left-target (candidates)

  (or
   
   (find-if
    (lambda (frag)
      (not (typep
            (visual-fragment-segment frag)
            'segment-boundary)))
    candidates)

   (find-if
    (lambda (frag)
      (not (typep
            (visual-fragment-segment frag)
            'intra-segment-boundary)))
    candidates)

   ))

(defun transition-right-target (candidates)

  (or
   
   (find-if
    (lambda (frag)
      (not (typep
            (visual-fragment-segment frag)
            'segment-boundary)))
    candidates)

   (find-if
    (lambda (frag)
      (not (typep
            (visual-fragment-segment frag)
            'intra-segment-boundary)))
    candidates)

   ))

;;; ------------------------------------------------------------
;;; Generic helpers
;;; ------------------------------------------------------------

(defun %line-length (buffer line)
  (if (and (>= line 0) (< line (buffer-line-count buffer)))
      (length (buffer-line buffer line))
      0))

;;; ------------------------------------------------------------
;;; Vertical patch helpers
;;; ------------------------------------------------------------

(defun %in-vertical-patch-p (editor)
  "Return T if cursor is inside the vertical patch geometry."
  (let ((col (editor-vertical-col editor))
        (y0  (editor-vertical-start-line editor))
        (y1  (editor-vertical-end-line editor))
        (cx  (editor-cursor-x editor))
        (cy  (editor-cursor-y editor)))
    (and col y0 y1
         (= cx col)
         (>= cy y0)
         (<= cy y1))))

(defun %exit-vertical-geometry-if-needed (editor)
  (unless (%in-vertical-patch-p editor)
    ;; leave vertical cursor geometry
    (setf (editor-cursor-geom editor) :horizontal)))

;; leave vertical selection mode
;;(when (eq (editor-selection-mode editor) :vertical)
;;  (setf (editor-selection-mode editor) (editor-selection-mode editor)))

;; clear vertical geometry
;;(setf (editor-vertical-col editor) nil
;;      (editor-vertical-start-line editor) nil
;;      (editor-vertical-end-line editor) nil)))

;;; ------------------------------------------------------------
;;; Pure logical movement (horizontal + vertical)
;;; ------------------------------------------------------------

;; Now with transition to the canonical

(defun math-left
    (segment caret-index atlas)

  (let* ((layout
          (math-segment-layout
           segment
           atlas))

         (current-site
          (layout-site-at-index
	   layout
           caret-index)))

    (when current-site
      (let ((next-site-id
             (caret-site-left
              layout
              current-site)))

	(format t "~&MATH-LEFT caret-index = ~A~%" caret-index)
	(format t "~&MATH-LEFT-SITE = ~S~%" current-site)
	(format t "~&MATH-LEFT-NEXT = ~S~%" next-site-id)
	
	(and next-site-id next-site-id)
	))))

(defun select-fragment-for-left-movement (candidates logical-col)
  (or
   (find-if
    (lambda (frag)
      (and (<= (visual-fragment-logical-start frag)
               (visual-fragment-logical-end frag))
           (<= (visual-fragment-logical-start frag) logical-col)
           (<= logical-col
               (visual-fragment-logical-end frag))))
    candidates)
   (find-if
    (lambda (frag)
      (and (< (visual-fragment-logical-start frag)
              (visual-fragment-logical-end frag))
           (= logical-col
              (visual-fragment-logical-end frag))))
    candidates)))


(defun move-left (editor)
  ;;(error "MOVE-LEFT")
  (format t "~&MOVE-LEFT CALLED~%")

  (format t
	  "~&MOVE-LEFT ENTRY cursor=(~A,~A)~%"
	  (editor-cursor-x editor)
	  (editor-cursor-y editor))

  (multiple-value-bind
        (vx vy)
      (logical->visual
       editor
       (editor-cursor-y editor)
       (editor-cursor-x editor))
    
    (let* ((layout      (editor-visual-lines editor))
	   (frags       (visual-layout-fragments layout))
	   (display-map (visual-layout-display-map layout))
	   (rows        (visual-layout-rows layout))
           (total-rows  (visual-layout-total-rows layout))
           (cur-vy      (min vy (max 0 (1- total-rows))))

	   (candidates
	    (fragments-at-position
	     frags
	     (editor-cursor-y editor)
	     (editor-cursor-x editor)))

	   (frag
	    (select-fragment-for-left-movement
             candidates
             (editor-cursor-x editor)))
	   
	   (math-frag
	    (find-segment-candidate-of-type
             candidates
             'math-segment))
	   
	   )
      
      (format t "~&NEXT-LEFT: logical-col=~S boundary=~S affinity=~S~%"
              (editor-cursor-x editor)
              (current-cursor-boundary-kind editor)
              (editor-cursor-boundary-affinity editor))
      
      ;; then
      ;; VISUAL LEFT (wrap-mode ON, cross visual rows)
      (labels ((continue-left ()
		 (let ((target-x   (cursor-pixel-x
				    editor
				    (editor-cursor-y editor)
				    (editor-cursor-x editor)))
		       new-vx
		       new-vy)

		   (when frag
		     
		     (let ((segment    (visual-fragment-segment frag)))
		       
		       (when (and segment (typep segment 'math-segment))
			 
			 (let* ((caret-index
				 (- (editor-cursor-x editor)
				    (visual-fragment-logical-start frag)))
				
				(new-site-id
				 (math-left
				  segment
				  caret-index
				  *atlas*)))

			   (format t "~&MATH RESULT: type=~S value=~S~%"
				   (type-of new-site-id)
				   new-site-id)


			   (format t
				   "~&LEFT DEBUG: frag=~S caret-index=~S new-site-id=~S affinity=~S boundary=~S~%"
				   (type-of (visual-fragment-segment frag))
				   caret-index
				   new-site-id
				   (editor-cursor-boundary-affinity editor)
				   (editor-cursor-boundary editor))
			   
			   (cond
			     ;; A normal position inside the math segment.
			     ((integerp new-site-id)
			      
			      (let* ((math-layout
				      (math-segment-layout segment *atlas*))

				     (target-site
				      (layout-site-id->site math-layout new-site-id))

				     (target-index
				      (layout-site-id->index math-layout new-site-id))
				     
				     (logical-col
				      (+ (visual-fragment-logical-start frag)
				         target-index))

				     )
				
				(%set-logical-cursor-canonical
				 editor
				 logical-col
				 (editor-cursor-y editor))

				;; This was a successful math movement.
				(return-from move-left t))))

			   ))))

		   (cond
		     ;; normal left within row
		     ((> vx 0)
		      (setf new-vx (1- vx)
			    new-vy cur-vy))
		     ;; at column 0 → go to previous visual row if possible
		     ((> cur-vy 0)
		      (let* ((prev-vy   (1- cur-vy))
			     (row (gethash prev-vy rows))
			     (row-frags (and row (visual-row-fragment-indices row))))
			(if (and row-frags (> (length row-frags) 0))
			    (let* ((last-frag-index (aref row-frags (1- (length row-frags))))
				   ;;(last-frag-index (aref row-frags (length row-frags)))
				   (last-frag       (aref (visual-layout-fragments layout)
							  last-frag-index))
				   ;; last visual column inside that fragment
				   ;;(last-col        (1- (visual-fragment-v-col-end last-frag)))
				   (last-col        (visual-fragment-v-col-end last-frag))
				   )
			      (setf new-vy prev-vy
				    new-vx last-col))
			    ;; no fragments → stay where we are
			    (setf new-vy cur-vy
				  new-vx vx))))
		     ;; top-left of buffer → stay
		     (t
		      (setf new-vx vx
			    new-vy cur-vy)))
		   
		   (multiple-value-bind (lx ly)
		       (visual->logical editor new-vy new-vx)
		     ;;(visual->logical editor new-vy new-vx)
		     ;;(pixel-x->logical editor new-vy target-x)
		     ;;(%set-logical-cursor editor lx ly))))
		     (%set-logical-cursor-canonical editor lx ly))))

	       (continue-logical-left ()
		 
		 ;; else
		 ;; LOGICAL LEFT (wrap-mode OFF)
		 (let* ((buf (editor-buffer editor))
			(lx  (editor-cursor-x editor))
			(ly  (editor-cursor-y editor)))
		   (cond
		     ((> lx 0)
		      (%set-logical-cursor-canonical editor (1- lx) ly))
		     ((> ly 0)
		      (let ((prev-len (%line-length buf (1- ly))))
			(%set-logical-cursor-canonical editor prev-len (1- ly))))
		     (t
		      (%set-logical-cursor-canonical editor lx ly))))
		 ))
	
	(format t "~&MOVE-LEFT col=~A~%"
		(editor-cursor-x editor))

	(unless frag
          (format t "~&NO FRAGMENT VX=~A VY=~A~%" vx vy)
          (return-from move-left nil))
	
	(format t "~&MOVE CANDIDATES:~%")

	(loop for f in candidates
	      do
	      (format t
		      "  ~A [~A,~A]~%"
		      (type-of
		       (visual-fragment-segment f))
		      (visual-fragment-logical-start f)
		      (visual-fragment-logical-end f)))
	
	(format t "~&ENTER-MATH-BLOCK~%")
	
	
        (if (editor-wrap-mode editor)
	    (continue-left)
	    (continue-logical-left))
	
	(setf (editor-cursor-mutation editor) :move-left)
	(%exit-vertical-geometry-if-needed editor)
	
	(format t
		"~&MOVE-LEFT EXIT cursor=(~A,~A)~%"
		(editor-cursor-x editor)
		(editor-cursor-y editor))
	
	))))

(defun math-right
    (segment caret-index atlas)

  (let* ((layout
          (math-segment-layout
           segment
           atlas))

         (current-site
          (layout-site-at-index
	   layout
           caret-index)))

    (when current-site
      (let ((next-site-id
             (caret-site-right
              layout
              current-site)))

	(format t "~&MATH-RIGHT caret-index = ~A~%" caret-index)
	(format t "~&MATH-RIGHT-SITE = ~S~%" current-site)
	(format t "~&MATH-RIGHT-NEXT = ~S~%" next-site-id)

	(and next-site-id next-site-id)
	))))

(defun select-fragment-for-right-movement (candidates logical-col)
  (or
   (find-if
    (lambda (frag)
      (and (< (visual-fragment-logical-start frag)
              (visual-fragment-logical-end frag))
           (<= (visual-fragment-logical-start frag) logical-col)
           (< logical-col (visual-fragment-logical-end frag))))
    candidates)
   (find-if
    (lambda (frag)
      (and (< (visual-fragment-logical-start frag)
              (visual-fragment-logical-end frag))
           (= logical-col (visual-fragment-logical-start frag))))
    candidates)))

(defun move-right (editor)
  ;;(error "MOVE-RIGHT")
  (format t "~&MOVE-RIGHT CALLED~%")
  
  (format t
	  "~&MOVE-RIGHT ENTRY cursor=(~A,~A)~%"
	  (editor-cursor-x editor)
	  (editor-cursor-y editor))
  
  (multiple-value-bind (vx vy)
      (logical->visual editor
                       (editor-cursor-y editor)
                       (editor-cursor-x editor))

    (let* ((layout      (editor-visual-lines editor))
	   (frags       (visual-layout-fragments layout))
	   (display-map (visual-layout-display-map layout))
           (rows        (visual-layout-rows layout))
           (total-rows  (visual-layout-total-rows layout))
           (cur-vy      (min vy (max 0 (1- total-rows))))
           (next-vy     (1+ cur-vy))

	   (candidates
	    (fragments-at-position
	     frags
	     (editor-cursor-y editor)
	     (editor-cursor-x editor)))

	   (frag
	    (select-fragment-for-right-movement
             candidates
             (editor-cursor-x editor)))
	   
	   (math-frag
	    (find-segment-candidate-of-type
             candidates
             'math-segment))
	   
	   (row
	    (gethash next-vy rows))
	   
	   (row-frags
	    (and row
		 (visual-row-fragment-indices row)))
	   )

      (when frag
	(format t "~&SELECTED-FRAG = ~A~%"
		(type-of
		 (visual-fragment-segment frag))))
      
      ;; then
      ;; VISUAL LEFT (wrap-mode ON, cross visual rows)

      (labels ((continue-right ()
		 (let ((target-x   (cursor-pixel-x
				    editor
				    (editor-cursor-y editor)
				    (editor-cursor-x editor)))
		       new-vx
		       new-vy)
		   
		   (when frag
		     
		     (format t "~&CONTINUE-RIGHT frag=~A~%"
			     (type-of
			      (visual-fragment-segment frag)))
		     
		     (let ((segment    (visual-fragment-segment frag)))
		       
		       (when (and segment (typep segment 'math-segment))
			 
			 (let* ((caret-index
				 (- (editor-cursor-x editor)
				    (visual-fragment-logical-start frag)))
				
				(new-site-id
				 (math-right
				  segment
				  caret-index
				  *atlas*)))

			   (format t "~&MATH RESULT: type=~S value=~S~%"
				   (type-of new-site-id)
				   new-site-id)
			   
			   (cond
			     ;; A normal position inside the math segment.
			     ((integerp new-site-id)
			      
			      (let* ((math-layout
				      (math-segment-layout segment *atlas*))

				     (target-site
				      (layout-site-id->site math-layout new-site-id))

				     (target-index
				      (layout-site-id->index math-layout new-site-id))
				     
				     (logical-col
				      (+ (visual-fragment-logical-start frag)
				         target-index))
				     
				     )
				
				(%set-logical-cursor-canonical
				 editor
				 logical-col
				 (editor-cursor-y editor))
				
				;; This was a successful math movement.
				(return-from move-right t))))

			   ))))
		   
		   (cond
		     ;; inside fragment → move right within row
		     ((and frag
			   (< vx (visual-fragment-v-col-end frag)))
		      (setf new-vx (1+ vx) ;;(1+ vx)
			    new-vy cur-vy))
		     ;; at end of fragment/row → go to first column of next visual row
		     ((< cur-vy (1- total-rows))
		      (let* ((next-vy   (1+ cur-vy))
			     (row (gethash next-vy rows))
			     (row-frags (and row (visual-row-fragment-indices row))))
			(let* ((last-frag-index (aref row-frags (1- (length row-frags))))
			       ;;(last-frag-index (aref row-frags (length row-frags)))
			       (last-frag       (aref (visual-layout-fragments layout)
						      last-frag-index))
			       ;; last visual column inside that fragment
			       ;;(last-col        (1- (visual-fragment-v-col-end last-frag)))
			       (last-col        (visual-fragment-v-col-end last-frag))
			       )
			  (if (and row-frags (> (length row-frags) 0))
			      (setf new-vy next-vy
				    new-vx 0)
			      ;; no fragments → stay
			      (setf new-vy cur-vy
				    new-vx vx)))))
		     ;; bottom-right of buffer → stay
		     (t
		      (setf new-vx vx;;(1+ vx)
			    new-vy cur-vy)))
		   
		   (multiple-value-bind (lx ly)
                       (visual->logical editor new-vy new-vx)
		     ;;(visual->logical editor new-vy new-vx)
		     ;;(pixel-x->logical editor new-vy target-x)
		     ;;(%set-logical-cursor editor lx ly))))
		     (format t "~&SETTING LOGICAL~%")
		     (%set-logical-cursor-canonical editor lx ly))))

	       (continue-logical-right ()
		 
		 ;; else
		 ;; LOGICAL LEFT (wrap-mode OFF)
		 (let* ((buf (editor-buffer editor))
			(lx  (editor-cursor-x editor))
			(ly  (editor-cursor-y editor))
			(len (%line-length buf ly)))
		   (cond
		     ((< lx len)
		      (%set-logical-cursor-canonical editor (1+ lx) ly))
		     ((< ly (1- (buffer-line-count buf)))
		      (let ((prev-len (%line-length buf (1+ ly))))
			(%set-logical-cursor-canonical editor prev-len (1+ ly))))
		     (t
		      (%set-logical-cursor-canonical editor lx ly))))
		 ))
	
	(format t "~&MOVE CANDIDATES:~%")

	(when frag
	  (loop for f in candidates
		do
		(format t
			"  ~A [~A,~A]~%"
			(type-of
			 (visual-fragment-segment f))
			(visual-fragment-logical-start f)
			(visual-fragment-logical-end f))))
	
	(format t "~&MOVE-RIGHT col=~A~%"
		(editor-cursor-x editor))

	(format t "~&ENTER-MATH-BLOCK~%")
	
	
	(if (editor-wrap-mode editor)
	    (continue-right)
	    (continue-logical-right))
	
	(setf (editor-cursor-mutation editor) :move-right)
	(%exit-vertical-geometry-if-needed editor)
	
	(format t
		"~&MOVE-RIGHT EXIT cursor=(~A,~A)~%"
		(editor-cursor-x editor)
		(editor-cursor-y editor))
	
	))))

(defun math-up
    (segment caret-index atlas)

  (let* ((layout
          (math-segment-layout
           segment
           atlas))

         (current-site
          (layout-site-at-index
	   layout
           caret-index)))

    (when current-site
      (let ((next-site-id
             (caret-site-above
              layout
              current-site)))

        (and next-site-id next-site-id)))))

(defun move-up (editor)

  (format t "~&>>> MOVE-UP CALLED <<<~%")

  ;; VISUAL CURSOR MOVEMENT (wrap-mode ON, row-based)
  (multiple-value-bind (vx vy)
      (logical->visual editor
                       (editor-cursor-y editor)
                       (editor-cursor-x editor))

    (let* ((layout      (editor-visual-lines editor))
	   (frags       (visual-layout-fragments layout))
	   (display-map (visual-layout-display-map layout))
           (total-rows  (visual-layout-total-rows layout))
           (cur-vy      (min vy (max 0 (1- total-rows))))
           (new-vy      (max 0 (1- cur-vy)))

	   (candidates
	    (fragments-at-position
	     frags
	     (editor-cursor-y editor)
	     (editor-cursor-x editor)))

	   (frag
	    (find-segment-candidate-of-type
             candidates
             'math-segment))

	   (math-frag
            (find-segment-candidate-of-type
             candidates
             'math-segment))
	   
           )

      (format t "~&MOVE CANDIDATES:~%")

      (loop for f in candidates
	    do
	    (format t
		    "  ~A [~A,~A]~%"
		    (type-of
		     (visual-fragment-segment f))
		    (visual-fragment-logical-start f)
		    (visual-fragment-logical-end f)))
      
      
      (if (editor-wrap-mode editor)
	  ;; then
          (let* ((segment (visual-fragment-segment frag))
		 (target-x   (cursor-pixel-x
                              editor
                              (editor-cursor-y editor)
                              (editor-cursor-x editor)))
                 (target-y   (cursor-pixel-y
                              editor
                              (editor-cursor-y editor)
                              (editor-cursor-x editor)))
                 (math-target-y
		  (when (and segment (typep segment 'math-segment))
                    (next-math-caret-y
                     segment
                     *atlas*
                     target-y
                     :up)))

		 new-vx)


            (format t
		    "~&MATH TARGET Y: ~S~%"
		    math-target-y)

            (when math-target-y
              (setf target-y math-target-y))

	    
	    (when frag
	      
	      (let ((segment (visual-fragment-segment frag)))
		
		(when (and segment (typep segment 'math-segment))
		  
		  (let* ((caret-index
			  (- (editor-cursor-x editor)
			     (visual-fragment-logical-start frag)))
			 
			 (new-site-id
			  (math-up
			   segment
			   caret-index
			   *atlas*)))

		    (format t "~&MATH RESULT: type=~S value=~S~%"
                            (type-of new-site-id)
                            new-site-id)

		    (format t
                            "~&UP DEBUG: frag=~S caret-index=~S new-site-id=~S affinity=~S boundary=~S~%"
                            (type-of (visual-fragment-segment frag))
                            caret-index
                            new-site-id
                            (editor-cursor-boundary-affinity editor)
                            (editor-cursor-boundary editor))
		    
		    (cond
		      ((integerp new-site-id)
		       
		       (let* ((math-layout
			       (math-segment-layout segment *atlas*))

			      (target-site
			       (layout-site-id->site math-layout new-site-id))
			      
			      (target-index (layout-site-id->index math-layout new-site-id))
			      
			      (logical-col
			       (+ (visual-fragment-logical-start frag)
				  target-index))
			      )

			 (format t "~& our logical-col=~A type=~A~%" logical-col (type-of logical-col))
			 
			 (%set-logical-cursor-canonical
			  editor
			  logical-col
			  (editor-cursor-y editor))

			 ;; This was a successful math-up movement
			 (return-from move-up t))))
		    
		    ))))
	    
            (setf new-vy (min new-vy (1- total-rows)))
	    
            (multiple-value-bind (lx ly)
                (visual->logical editor new-vy vx)
              ;;(pixel-y->logical editor new-vy target-y target-x)
              ;;(%set-logical-cursor editor lx ly))))
              (%set-logical-cursor-canonical editor lx ly)))

          ;;else
          ;; LOGICAL MOVEMENT (wrap-mode OFF)
          (let* ((buf (editor-buffer editor))
                 (lx  (editor-cursor-x editor))
                 (ly  (editor-cursor-y editor)))
            (if (> ly 0)
                (let* ((prev-len (%line-length buf (1- ly)))
                       (new-x   (min lx prev-len)))
                  ;;(%set-logical-cursor editor new-x (1- ly)))
                  (%set-logical-cursor-canonical editor new-x (1- ly)))
                ;;(%set-logical-cursor editor lx ly))))
                (%set-logical-cursor-canonical editor lx ly)))
          )

      (setf (editor-cursor-mutation editor) :move-up)
      (%exit-vertical-geometry-if-needed editor))))

(defun math-down
    (segment caret-index atlas)

  (let* ((layout
          (math-segment-layout
           segment
           atlas))

         (current-site
          (layout-site-at-index
	   layout
           caret-index)))

    (when current-site
      (let ((next-site-id
             (caret-site-below
              layout
              current-site)))

        (and next-site-id next-site-id)))))

(defun move-down (editor)

  (format t "~&>>> MOVE-DOWN CALLED <<<~%")

  ;; VISUAL CURSOR MOVEMENT (wrap-mode ON, row-based)
  (multiple-value-bind (vx vy)
      (logical->visual editor
                       (editor-cursor-y editor)
                       (editor-cursor-x editor))

    (let* ((layout      (editor-visual-lines editor))
	   (frags       (visual-layout-fragments layout))
	   (display-map (visual-layout-display-map layout))
           (total-rows  (visual-layout-total-rows layout))
           (cur-vy      (min vy (max 0 (1- total-rows))))
           (new-vy      (min (1+ cur-vy) (1- total-rows)))

	   (candidates
	    (fragments-at-position
	     frags
	     (editor-cursor-y editor)
	     (editor-cursor-x editor)))
	   
	   (frag
	    (find-segment-candidate-of-type
             candidates
             'math-segment))
	   
           )

      (format t "~&MOVE CANDIDATES:~%")

      (loop for f in candidates
	    do
	    (format t
		    "  ~A [~A,~A]~%"
		    (type-of
		     (visual-fragment-segment f))
		    (visual-fragment-logical-start f)
		    (visual-fragment-logical-end f)))
      

      (if (editor-wrap-mode editor)
	  ;; then
          (let* ((segment (visual-fragment-segment frag))
		 (target-x (cursor-pixel-x
                            editor
                            (editor-cursor-y editor)
                            (editor-cursor-x editor)))
                 (target-y (cursor-pixel-y
                            editor
                            (editor-cursor-y editor)
                            (editor-cursor-x editor)))
		 
		 (math-target-y
		  (when (and segment (typep segment 'math-segment))
                    (next-math-caret-y
                     segment
                     *atlas*
                     target-y
                     :up))))

	    
            (format t
		    "~&MATH TARGET Y: ~S~%"
		    math-target-y)

            (when math-target-y
              (setf target-y math-target-y))

	    
	    (when frag
	      
	      (let ((segment (visual-fragment-segment frag)))
		
		(when (and segment (typep segment 'math-segment))
		  
		  (let* ((caret-index
			  (- (editor-cursor-x editor)
			     (visual-fragment-logical-start frag)))
			 
			 (new-site-id
			  (math-down
			   segment
			   caret-index
			   *atlas*)))
		    
		    (cond
		      ((integerp new-site-id)
		       
		       (let* ((math-layout
			       (math-segment-layout segment *atlas*))
			      
			      (target-site
			       (layout-site-id->site math-layout new-site-id))
			      
			      (target-index
			       (layout-site-id->index math-layout new-site-id))
			      
			      (logical-col
			       (+ (visual-fragment-logical-start frag)
				  target-index))
			      
			      )
			 
			 (%set-logical-cursor-canonical
			  editor
			  logical-col
			  (editor-cursor-y editor))
			 
			 (return-from move-down t))))
		    
		    ))))
	    
            (multiple-value-bind (lx ly)
                ;;(visual->logical editor new-vy vx)
                (visual->logical editor new-vy vx)
              ;;(pixel-y->logical editor new-vy (1+ target-y) target-x)
              ;;(%set-logical-cursor editor lx ly))))
              (%set-logical-cursor-canonical editor lx ly)))

          ;; else
          ;; LOGICAL MOVEMENT (wrap-mode OFF)
          (let* ((buf    (editor-buffer editor))
                 (lx     (editor-cursor-x editor))
                 (ly     (editor-cursor-y editor))
                 (nlines (buffer-line-count buf)))
            (if (< ly (1- nlines))
                (let* ((next-len (%line-length buf (1+ ly)))
                       (new-x   (min lx next-len)))
                  ;;(%set-logical-cursor editor new-x (1+ ly)))
                  (%set-logical-cursor-canonical editor new-x (1+ ly)))
                ;;(%set-logical-cursor editor lx ly))))
                (%set-logical-cursor-canonical editor lx ly)))
          )

      (setf (editor-cursor-mutation editor) :move-down)
      (%exit-vertical-geometry-if-needed editor))))

(defun page-down (editor)
  (let* ((vp   (editor-viewport editor))
         (rows (floor (/ (editor-viewport-height vp)
                         ;;(visual-layout-default-line-height (editor-visual-lines editor))
			 (round (glyph-atlas-line-height *atlas*))
			 )))
         (new-y (+ (editor-cursor-y editor) rows)))
    #|
    (setf (editor-cursor-y editor)
    (min new-y (1- (buffer-line-count (editor-buffer editor)))))
    (setf (editor-cursor-mutation editor) :move)
    (sync-cursor-state editor)))
    |#
    (%set-logical-cursor-canonical editor
                                   (editor-cursor-x editor)
                                   (min new-y (1- (buffer-line-count (editor-buffer editor)))))
    (setf (editor-cursor-mutation editor) :move)))


(defun page-up (editor)
  (let* ((vp   (editor-viewport editor))
         (rows (floor (/ (editor-viewport-height vp)
                         ;;(visual-layout-default-line-height (editor-visual-lines editor))
			 (round (glyph-atlas-line-height *atlas*))
			 )))
         (new-y (- (editor-cursor-y editor) rows)))
    #|
    (setf (editor-cursor-y editor)
    (max new-y 0))
    (setf (editor-cursor-mutation editor) :move)
    (sync-cursor-state editor)))
    |#
    (%set-logical-cursor-canonical editor
                                   (editor-cursor-x editor)
                                   (max new-y 0))
    (setf (editor-cursor-mutation editor) :move)))

;;; ------------------------------------------------------------
;;; Word-wise movement (logical)
;;; ------------------------------------------------------------

(defun %whitespace-char-p (ch)
  (or (char= ch #\Space)
      (char= ch #\Tab)))

(defun %forward-pos (editor x y)
  (if (editor-wrap-mode editor)
      ;; VISUAL forward movement (wrap across rows)
      (multiple-value-bind (vx vy)
          (logical->visual editor y x)
        (let* ((layout     (editor-visual-lines editor))
               (rows       (visual-layout-rows layout))
               (total-rows (visual-layout-total-rows layout))
               (cur-vy     (min vy (max 0 (1- total-rows))))
               (frag       (find-fragment-in-row layout cur-vy vx)))
          (cond
            ;; inside fragment → move right
            ((and frag
                  (< vx (1- (visual-fragment-v-col-end frag))))
             (let ((new-vx (1+ vx)))
               (multiple-value-bind (lx ly)
                   (visual->logical editor cur-vy new-vx)
                 (values lx ly t)))
             )
            ;; at end of row → go to first column of next row
            ((< cur-vy (1- total-rows))
             (let* ((next-vy   (1+ cur-vy))
                    (row-frags (gethash next-vy rows)))
               (if (and row-frags (> (length row-frags) 0))
                   (multiple-value-bind (lx ly)
                       (visual->logical editor next-vy 0)
                     (values lx ly t))
                   (values x y nil))))
            ;; bottom-right → no movement
            (t
             (values x y nil))))
	;; LOGICAL forward movement
	(let* ((buf  (editor-buffer editor))
               (nlines (buffer-line-count buf)))
          (if (>= y nlines)
              (values x y nil)
              (let* ((line (buffer-line buf y))
		     (visible-end (visible-line-end editor
						    (editor-cursor-y editor)))
                     (len  (or (length line) visible-end )))
		(cond
                  ((< x len)
                   (values (1+ x) y t))
                  ((< y (1- nlines))
                   (values 0 (1+ y) t))
                  (t
                   (values x y nil)))))))))

(defun %backward-pos (editor x y)
  (if (editor-wrap-mode editor)
      ;; VISUAL backward movement (wrap across rows)
      (multiple-value-bind (vx vy)
          (logical->visual editor y x)
        (let* ((layout     (editor-visual-lines editor))
               (rows       (visual-layout-rows layout))
               (total-rows (visual-layout-total-rows layout))
               (cur-vy     (min vy (max 0 (1- total-rows))))
               (frag       (find-fragment-in-row layout cur-vy vx)))
          (cond
            ;; inside fragment and not at its start → move left
            ((and frag
                  (> vx (visual-fragment-v-col-start frag)))
             (let ((new-vx (1- vx)))
               (multiple-value-bind (lx ly)
                   (visual->logical editor cur-vy new-vx)
                 (values lx ly t))))
            ;; at start of row → go to last column of previous row
            ((> cur-vy 0)
             (let* ((prev-vy   (1- cur-vy))
                    (row-frags (gethash prev-vy rows)))
               (if (and row-frags (> (length row-frags) 0))
                   (let* ((last-frag-index (aref row-frags (1- (length row-frags))))
                          (last-frag       (aref (visual-layout-fragments layout)
                                                 last-frag-index))
			  (visible-end     (visible-line-end editor
							     (editor-cursor-y editor)))
                          (last-col        (1- (visual-fragment-v-col-end last-frag)))
			  ;;(last-col        (visual-fragment-v-col-end last-frag))
			  )
                     (multiple-value-bind (lx ly)
                         (visual->logical editor prev-vy (or visible-end last-col))
                       (values lx ly t)))
                   (values x y nil))))
            ;; top-left → no movement
            (t
             (values x y nil))))
	;; LOGICAL backward movement (unchanged)
	(cond
          ((> x 0)
           (values (1- x) y t))
          ((> y 0)
           (let* ((py   (1- y))
		  (visible-end     (visible-line-end editor
						     (editor-cursor-y editor)))
                  (plen (or (length (buffer-line (editor-buffer editor) py)) visible-end )))
             (values plen py t)))
          (t
           (values x y nil))))))

(defun %char-at (buffer x y)
  (let* ((nlines (buffer-line-count buffer)))
    (if (or (< y 0) (>= y nlines))
        nil
        (let* ((line (buffer-line buffer y))
	       (visible-end
		(visible-line-end
		 *current-editor*
		 (editor-cursor-y *current-editor*)))
               (len  (or  (length line) visible-end )))
	  
          (if (or (<= x 0) (>= x len))
              nil
              (char line x))))))

(defun move-word-right (editor)
  (let* ((buf (editor-buffer editor))
         (x   (editor-cursor-x editor))
         (y   (editor-cursor-y editor)))
    ;; ensure progress
    (multiple-value-bind (nx ny moved-p)
        (%forward-pos editor x y)
      (unless moved-p
        (return-from move-word-right
          ;;(sync-cursor-state editor :mode :logical)))
          (%set-logical-cursor-canonical editor x y)))
      (setf x nx y ny))
    ;; scan until word start
    (loop
     (let* ((ch  (%char-at buf x y))
            (pch (multiple-value-bind (px py moved-p)
                     (%backward-pos editor x y)
                   (declare (ignore moved-p))
                   (%char-at buf px py))))
       (cond
         ((null ch) (return))
         ((and (not (%whitespace-char-p ch))
               (or (null pch)
                   (%whitespace-char-p pch)))
          (return))
         (t
          (multiple-value-bind (nx ny moved-p)
              (%forward-pos editor x y)
            (unless moved-p (return))
            (setf x nx y ny))))))

    ;;(%set-logical-cursor editor x y)
    (%set-logical-cursor-canonical editor x y)
    (setf (editor-cursor-mutation editor) :move-word-right)
    (%exit-vertical-geometry-if-needed editor)))

(defun move-word-left (editor)
  (let* ((buf (editor-buffer editor))
         (x   (editor-cursor-x editor))
         (y   (editor-cursor-y editor)))
    ;; ensure progress
    (multiple-value-bind (nx ny moved-p)
        (%backward-pos editor x y)
      (unless moved-p
        (return-from move-word-left
          ;;(sync-cursor-state editor :mode :logical)))
          (%set-logical-cursor-canonical editor x y)))
      (setf x nx y ny))
    ;; scan backward until word start
    (loop
     (let* ((ch  (%char-at buf x y))
            (pch (multiple-value-bind (px py moved-p)
                     (%backward-pos editor x y)
                   (declare (ignore moved-p))
                   (%char-at buf px py))))
       (cond
         ((null ch) (return))
         ((and (not (%whitespace-char-p ch))
               (or (null pch)
                   (%whitespace-char-p pch)))
          (return))
         (t
          (multiple-value-bind (nx ny moved-p)
              (%backward-pos editor x y)
            (unless moved-p (return))
            (setf x nx y ny))))))

    ;;(%set-logical-cursor editor x y)
    (%set-logical-cursor-canonical editor x y)
    (setf (editor-cursor-mutation editor) :move-word-left)
    (%exit-vertical-geometry-if-needed editor)))
