(in-package :gl-editor.core.document-projection)

(defun document-tree->segments (root)
  (let ((segments '()))

    (gl-editor.core.document:walk-document-tree
     root

     (lambda (node)

       (case (node-kind node)

         (:root
          nil)

         (:text
          (push
           (make-text-segment
            :text (text-node-text node))
           segments))

         (:math
          (push
           (make-math-segment
            :source (math-node-source node)
            :ast    (math-node-ast node))
           segments)))))

    (nreverse segments)))

(defun document-tree->segments-debug (buffer)

  (let* ((tree
          (gl-editor.core.document-builder:buffer->document-tree
           buffer))

         (segments
          (gl-editor.core.document-projection:document-tree->segments
           tree)))

    (dolist (segment segments)

      (format t "~&~A~%"
              (type-of segment))

      (typecase segment

        (gl-editor.core.document-projection:text-segment
         (format t " TEXT=~S~%"
                 (gl-editor.core.document-projection:text-segment-text
                  segment)))

        (gl-editor.core.document-projection:math-segment
         (format t " SOURCE=~S~%"
                 (gl-editor.core.document-projection:math-segment-source
                  segment)))))))

;; legacy-visual-lines-adapter
(defun tree->document-line (root)
  "legacy-visual-lines-adapter for line-oriented document model"
  (make-document-line
   :segments
   (document-tree->segments root)))

(defun print-tree-segments (tree)
  (dolist (segment
           (gl-editor.core.document-projection:document-tree->segments
            tree))

    (format t "~&~A~%"
            (type-of segment))))

(defun print-tree-segments-with-content (buffer)

  (let* ((tree
          (gl-editor.core.document-builder:buffer->document-tree
           buffer))

         (segments
          (gl-editor.core.document-projection:document-tree->segments
           tree)))

    (dolist (segment segments)

      (typecase segment

        (gl-editor.core.document-projection:text-segment
         (format t "~&TEXT: ~S~%"
                 (gl-editor.core.document-projection:text-segment-text
                  segment)))

        (gl-editor.core.document-projection:math-segment
         (format t "~&MATH: ~S~%"
                 (gl-editor.core.document-projection:math-segment-source
                  segment)))))))
