(defpackage :gl-editor.core.math-engine.caret-sites
  (:use :cl)

  (:export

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

   ))

(in-package :gl-editor.core.math-engine.caret-sites)

(defstruct math-caret
  node

  kind

  ;; canonical edit position
  offset

  ;; belongs to coord system
  source-position
  
  ;; current rendered position
  pixel-x
  pixel-y
  boundary)

(defstruct math-caret-site
  id
  offset
  kind
  
  node
  owner
  parent

  region
  depth
  
  pixel-x
  pixel-y
  )

(defun translate-caret-sites (sites dx dy region)
  (mapcar
   (lambda (site)
     (make-math-caret-site
      :id   (math-caret-site-id site)
      :offset (math-caret-site-offset site)
      :node (math-caret-site-node site)
      :kind (math-caret-site-kind site)

      :owner  (math-caret-site-owner site)
      :parent (math-caret-site-parent site)
      :depth  (math-caret-site-depth site)
      
      :pixel-x (+ (math-caret-site-pixel-x site) dx)
      :pixel-y (+ (math-caret-site-pixel-y site) dy)

      :region region))
   sites))


(defun offset-caret-sites (sites offset)
  (mapcar
   (lambda (site)
     (make-math-caret-site
      :id   (math-caret-site-id site)
      :offset (math-caret-site-offset site)
      :node (math-caret-site-node site)
      :kind (math-caret-site-kind site)

      :owner  (math-caret-site-owner site)
      :parent (math-caret-site-parent site)
      :depth  (math-caret-site-depth site)

      :pixel-x (math-caret-site-pixel-x site)
      :pixel-y (math-caret-site-pixel-y site)

      :region (math-caret-site-region site)))
   sites))
