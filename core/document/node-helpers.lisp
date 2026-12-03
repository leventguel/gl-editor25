(in-package :gl-editor.core.document)

(defun leaf-node-p (node)
  (null
   (document-node-children node)))

(defun root-node-p (node)
  (null
   (document-node-parent node)))

(defun node-children (node)
  (document-node-children node))

(defun node-parent (node)
  (document-node-parent node))

(defun node-kind (node)
  (document-node-kind node))

(defun walk-document-tree (node function)
  (funcall function node)

  (dolist (child
           (document-node-children node))
    (walk-document-tree child function)))

(defun print-document-tree (node &optional (depth 0))
  (format t "~&~V@TNODE ~A"
          (* depth 2)
          (node-kind node))

  (let ((range (document-node-range node)))
    (when range
      (format t " [~A,~A)"
              (source-range-start range)
              (source-range-end range))))

  (dolist (child (document-node-children node))
    (print-document-tree child (1+ depth))))

(defun document-child-count (root)
  (length
   (document-node-children root)))

(defun document-first-child (root)
  (first
   (document-node-children root)))

(defun document-last-child (root)
  (car
   (last
    (document-node-children root))))

(defun node-range-start (node)
  (source-range-start
   (document-node-range node)))

(defun node-range-end (node)
  (source-range-end
   (document-node-range node)))

(defun node-contains-offset-p (node offset)
  (let ((range (document-node-range node)))
    (and range
         (<= (source-range-start range)
             offset)
         (< offset
            (source-range-end range)))))

(defun find-node-at-offset (node offset)
  (let ((range (document-node-range node)))

    (when (node-contains-offset-p node offset)

      (or
       (some (lambda (child)
               (find-node-at-offset child offset))
             (document-node-children node))

       node))))

(defun find-nodes-of-kind (node kind)
  (let ((result '()))

    (walk-document-tree
     node
     (lambda (n)
       (when (eql (node-kind n)
                  kind)
         (push n result))))

    (nreverse result)))
