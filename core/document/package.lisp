;;;; core/document/package.lisp

(defpackage #:gl-editor.core.document
  (:use #:cl)

  (:export

   ;; source-range
   #:source-range
   #:make-source-range
   #:source-range-start
   #:source-range-end
   
   ;; document-node
   #:document-node
   #:make-document-node
   #:document-node-range
   #:document-node-parent
   #:document-node-children
   #:document-node-kind

   ;; document-root
   #:document-root
   #:make-document-root
   #:document-root-p

   ;; text-node
   #:text-node
   #:make-text-node
   #:text-node-text
   #:text-node-p

   #:math-node
   #:make-math-node
   #:math-node-source
   #:math-node-ast
   #:math-node-p

   ;; helpers
   #:leaf-node-p
   #:root-node-p
   #:node-children
   #:node-parent
   #:node-kind
   #:walk-document-tree
   #:print-document-tree
   #:document-child-count
   #:document-first-child
   #:document-last-child
   #:node-range-start
   #:node-range-end
   #:node-contains-offset-p
   #:find-node-at-offset
   #:find-nodes-of-kind
   
   ;; boundary
   #:boundary
   #:make-boundary
   #:boundary-type
   
   ;; internal boundary
   #:internal-boundary
   #:make-internal-boundary
   #:internal-boundary-boundary-type
   #:internal-boundary-kind
   #:internal-boundary-owner
   #:internal-boundary-target-node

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
   ))
