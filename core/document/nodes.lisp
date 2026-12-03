(in-package #:gl-editor.core.document)

(defstruct source-range
  start
  end)

(defstruct document-node
  range
  parent
  children
  kind)

(defstruct (document-root
             (:include document-node
		       (kind :root))))

(defstruct (text-node
             (:include document-node
		       (kind :text)))
  text)

(defstruct (math-node
             (:include document-node
		       (kind :math)))
  source
  ast)

(defstruct (physics-node
             (:include document-node
		       (kind :physics)))
  payload)
