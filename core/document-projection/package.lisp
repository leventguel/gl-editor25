(defpackage :gl-editor.core.document-projection
  (:use :cl)

  (:import-from :gl-editor.core.document

                ;; document nodes
                :document-node
		:document-node-range
		:document-node-parent
		:document-node-children
		:document-node-kind
		
                :document-root
                :text-node
		:text-node-text
                :math-node
		:math-node-source
		:math-node-ast

                ;; ranges
                :source-range
                :source-range-start
                :source-range-end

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
		
                ;; boundaries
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
                :math-anchor
                :make-math-anchor
                :math-anchor-node
                :math-anchor-region
                :math-anchor-offset
                :math-anchor-role)

  (:export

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
   :math-segment-ast
   :math-segment-entry-boundary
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
   :document-tree->segments-debug
   :tree->document-line
   :print-tree-segments
   :print-tree-segments-with-content
   ))
