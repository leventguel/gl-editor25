;;;; position.lisp

(in-package #:gl-editor.core.document)

;; canonical editor document position

(defstruct document-position

  ;; location in document tree
  node

  ;; semantic anchor if applicable
  anchor

  ;; range represented by position
  range

  ;; offset inside range
  offset

  ;; semantic interpretation
  kind)
