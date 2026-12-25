(defun my/region-words-to-csv (beg end)
  "Join all words at the start of their respective lines, in the marked region onto one line separated by commas."
  (interactive "r")
  (let* ((text (buffer-substring-no-properties beg end))
         (words (split-string text "[[:space:]\n]+" t)))
    (delete-region beg end)
    (insert (string-join words ", "))))
