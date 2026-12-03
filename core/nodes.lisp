(defpackage :gl-editor.core.nodes
  (:use :cl)
  (:export
   :display-node
   :display-node-type
   :display-node-x
   :display-node-y
   :display-node-width
   :display-node-height
   :display-node-children
   :make-display-node
   :make-display-line-node
   :make-display-text-node
   :make-display-math-node
   :make-display-ui-text-node
   :make-display-ui-modal-text-node
   :make-display-cursor-node))

(in-package :gl-editor.core.nodes)

(defstruct display-node
  type
  x
  y
  width
  height
  (children (make-array 0 :adjustable t :fill-pointer 0)))

(defun make-display-line-node (y height)
  (make-display-node :type :line
             :x 0
             :y y
             :width 0
             :height height
             :children (make-array 0 :adjustable t :fill-pointer 0)))

(defun make-display-text-node (x y width height text)
  (let ((n (make-display-node :type :text
                      :x x
                      :y y
                      :width width
                      :height height
                      :children (make-array 0 :adjustable t :fill-pointer 0))))
    (vector-push-extend text (display-node-children n))
    n))

(defun make-display-math-node (x y width height math-boxes)
  #|
  (format t "~&MAKE-MATH-NODE boxes=~A~%"
          (length math-boxes))
  |#
  (let ((n (make-display-node :type :math
                      :x x
                      :y y
                      :width width
                      :height height
                      :children (make-array 0 :adjustable t :fill-pointer 0))))
    ;; store math-boxes in children
    (dolist (box math-boxes)
      (vector-push-extend box (display-node-children n)))
    n))

(defun make-display-ui-text-node (x y width height ui-text)
  (let ((n (make-display-node :type :ui-text
                      :x x
                      :y y
                      :width width
                      :height height
                      :children (make-array 0 :adjustable t :fill-pointer 0))))
    (vector-push-extend ui-text (display-node-children n))
    n))

(defun make-display-ui-modal-text-node (x y width height ui-modal-text)
  (let ((n (make-display-node :type :ui-modal-text
                      :x x
                      :y y
                      :width width
                      :height height
                      :children (make-array 0 :adjustable t :fill-pointer 0))))
    (vector-push-extend ui-modal-text (display-node-children n))
    n))

(defun make-display-cursor-node (x y width height)
  (make-display-node :type :cursor
             :x x
             :y y
             :width width
             :height height
             :children (make-array 0 :adjustable t :fill-pointer 0)))
