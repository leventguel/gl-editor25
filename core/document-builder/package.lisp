(defpackage :gl-editor.core.document-builder
  (:use :cl)

  (:import-from :gl-editor.core.document
		:document-node
		:make-document-node
		:document-node-range
		:document-node-parent
		:document-node-children
		:document-node-kind
		
                :document-root
                :make-document-root

                :text-node
                :make-text-node

                :math-node
                :make-math-node

                :source-range
                :make-source-range)

  (:import-from :gl-editor.core.buffer.buffer-core
		:buffer-line
		:buffer-line-count)
  
  (:export
   :buffer->string
   :string->document-tree
   :buffer->document-tree))
