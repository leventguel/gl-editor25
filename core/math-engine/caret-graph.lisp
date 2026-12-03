(defpackage :gl-editor.core.math-engine.caret-graph
  (:use :cl
	:gl-editor.core.config
        :gl-editor.fonts.glyph-atlas)
  
  (:import-from :gl-editor.core.math-engine.caret-sites
                :math-caret-site
                :math-caret-site-id
		:math-caret-site-region
		:math-caret-site-pixel-x
		:math-caret-site-pixel-y
		)
  
  (:export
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
   ))

(in-package :gl-editor.core.math-engine.caret-graph)

(defstruct math-caret-edge
  from
  to
  kind)

(defstruct math-caret-graph
  sites
  edges)

(defun make-caret-graph (&key sites)
  (make-math-caret-graph
   :sites sites
   :edges '()))

(defun graph-site-by-id (graph id)
  (find id
        (math-caret-graph-sites graph)
        :key #'math-caret-site-id))

(defun add-edge (graph from to kind)
  (push
   (make-math-caret-edge
    :from from
    :to to
    :kind kind)
   (math-caret-graph-edges graph))

  graph)

(defun add-bidirectional-edge
       (graph a b forward backward)

  (add-edge graph a b forward)
  (add-edge graph b a backward)

  graph)

(defun find-neighbors (graph site-id &optional kind)
  (remove nil
          (mapcar
           (lambda (edge)
             (when (and (= (math-caret-edge-from edge)
                           site-id)
                        (or (null kind)
                            (eq (math-caret-edge-kind edge)
                                kind)))
               (math-caret-edge-to edge)))
           (math-caret-graph-edges graph))))

(defun find-neighbor (graph site-id kind)
  (find-if
   #'identity
   (find-neighbors graph
                   site-id
                   kind)))

(defun find-neighbor-site (graph site-id kind)
  (let ((neighbor-id
         (find-neighbor graph site-id kind)))
    (when neighbor-id
      (graph-site-by-id graph neighbor-id))))

(defun dump-caret-graph (graph)

  (format t "~&================ CARET GRAPH ================~%")

  (format t "~&SITES~%")

  (dolist (site (math-caret-graph-sites graph))

    (format t
            "~& id=~A x=~A y=~A region=~A~%"
            (math-caret-site-id site)
            (math-caret-site-pixel-x site)
            (math-caret-site-pixel-y site)
            (math-caret-site-region site)))

  (format t "~&~%EDGES~%")

  (dolist (edge (reverse (math-caret-graph-edges graph)))

    (format t
            "~& ~A --~A--> ~A~%"
            (math-caret-edge-from edge)
            (math-caret-edge-kind edge)
            (math-caret-edge-to edge)))

  (format t "~&=============================================~%")

  graph)
