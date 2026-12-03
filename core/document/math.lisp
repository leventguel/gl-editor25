(in-package #:gl-editor.core.document)

(defstruct math-anchor
  node
  owner
  parent
  kind
  
  region
  offset
  depth
  
  role)
