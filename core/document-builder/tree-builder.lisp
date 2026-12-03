(in-package :gl-editor.core.document-builder)

(defun buffer->string (buffer)
  (with-output-to-string (out)

    (dotimes (i
              (buffer-line-count buffer))

      (when (> i 0)
        (write-char #\Newline out))

      (write-string
       (buffer-line buffer i)
       out))))

(defun string->document-tree (string)
  (let* ((nodes   '())
        (scan-pos   0)
        (len      (length string)))

    (when (zerop len)
      (return-from string->document-tree
	(make-document-root
	 :range (make-source-range
		 :start 0
		 :end 0)
	 :children
	 (list
	  (make-text-node
	   :range (make-source-range
		   :start 0
		   :end 0)
	   :text "")))))
    
    (loop
      for start = (search "@math{" string :start2 scan-pos)
      do
      (cond
	
        ((null start)
         (when (< scan-pos len)
           (push
            (make-text-node
	     :range (make-source-range
		     :start scan-pos
		     :end len)
             :text (subseq string scan-pos))
            nodes))
         (return))

        (t

         (when (< scan-pos start)
           (push
            (make-text-node
	     :range (make-source-range
		     :start scan-pos
		     :end start)
             :text (subseq string scan-pos start))
            nodes))

         (let* ((open-end (+ start (length "@math{")))
                (close    (position #\}
                                    string
                                    :start open-end)))
		

           (unless close
             (push
              (make-text-node
	       :range (make-source-range
		       :start scan-pos
		       :end start)
               :text (subseq string start))
              nodes)
             (return))

           (push
            (make-math-node
	     :range (make-source-range
		     :start start
		     :end (1+ close))
             :source (subseq string start (1+ close))
             :ast (subseq string open-end close))
            nodes)

	   (push
	    (make-text-node
	     :range (make-source-range
		     :start (1+ close)
		     :end len)
	     :text " ")
	     nodes)

           (setf scan-pos (1+ close))))))

    (let ((root
           (make-document-root
            :range (make-source-range
                    :start 0
                    :end len)
            :children (nreverse nodes))))

      (dolist (child (document-node-children root))
        (setf (document-node-parent child)
              root))

      root)))

(defun buffer->document-tree (buffer)
  "Canonical new tree-based document model"
  (string->document-tree
   (buffer->string buffer)))
