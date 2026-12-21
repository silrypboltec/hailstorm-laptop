(defun copy-region-to-wl-clipboard (beg end)
  "Copy a selected region to the clipboard via wl-copy."
  (interactive "r")
  (let ((proc (make-process :name "wl-copy"
                            :command '("wl-copy")
                            :connection-type 'pipe
                            :noquery t)))
    (process-send-string proc (buffer-substring-no-properties beg end))
    (process-send-eof proc)))
