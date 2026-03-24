;; Sarcasm Severity Analyzer Smart Contract
;; Analyzes code review comments and rates them on a sarcasm scale

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-invalid-comment (err u101))
(define-constant err-comment-not-found (err u102))
(define-constant err-already-analyzed (err u103))
(define-constant err-invalid-severity (err u104))
(define-constant err-unauthorized (err u105))

;; Severity levels
(define-constant severity-friendly u0)
(define-constant severity-mild u25)
(define-constant severity-moderate u50)
(define-constant severity-harsh u75)
(define-constant severity-career-ending u100)

;; Data variables
(define-data-var comment-nonce uint u0)
(define-data-var total-comments uint u0)
(define-data-var enabled bool true)

;; Data maps
(define-map comments
  { comment-id: uint }
  {
    text: (string-ascii 500),
    reviewer: principal,
    severity-score: uint,
    block-height: uint,
    analyzed: bool,
    pr-id: uint
  }
)

(define-map reviewer-stats
  { reviewer: principal }
  {
    total-comments: uint,
    average-severity: uint,
    max-severity: uint,
    active: bool
  }
)

(define-map severity-thresholds
  { level: uint }
  { threshold: uint, description: (string-ascii 50) }
)

(define-map comment-flags
  { comment-id: uint }
  {
    flagged: bool,
    flag-reason: (string-ascii 200),
    flagged-by: principal,
    flag-block: uint
  }
)

;; Initialize severity thresholds
(map-set severity-thresholds { level: u0 } { threshold: u0, description: "friendly-suggestion" })
(map-set severity-thresholds { level: u1 } { threshold: u25, description: "mild-concern" })
(map-set severity-thresholds { level: u2 } { threshold: u50, description: "moderate-sarcasm" })
(map-set severity-thresholds { level: u3 } { threshold: u75, description: "harsh-criticism" })
(map-set severity-thresholds { level: u4 } { threshold: u100, description: "career-ending" })

;; Private functions
(define-private (calculate-severity (text-length uint))
  (let
    (
      (base-score (/ (* text-length u100) u500))
      (adjusted-score (if (> base-score u100) u100 base-score))
    )
    adjusted-score
  )
)

(define-private (update-reviewer-stats (reviewer principal) (new-severity uint))
  (let
    (
      (current-stats (default-to
        { total-comments: u0, average-severity: u0, max-severity: u0, active: true }
        (map-get? reviewer-stats { reviewer: reviewer })
      ))
      (new-total (+ (get total-comments current-stats) u1))
      (new-avg (/ (+ (* (get average-severity current-stats) (get total-comments current-stats)) new-severity) new-total))
      (new-max (if (> new-severity (get max-severity current-stats)) new-severity (get max-severity current-stats)))
    )
    (map-set reviewer-stats
      { reviewer: reviewer }
      {
        total-comments: new-total,
        average-severity: new-avg,
        max-severity: new-max,
        active: true
      }
    )
  )
)

;; Read-only functions
(define-read-only (get-comment (comment-id uint))
  (map-get? comments { comment-id: comment-id })
)

(define-read-only (get-reviewer-stats (reviewer principal))
  (map-get? reviewer-stats { reviewer: reviewer })
)

(define-read-only (get-comment-severity (comment-id uint))
  (match (map-get? comments { comment-id: comment-id })
    comment (ok (get severity-score comment))
    err-comment-not-found
  )
)

(define-read-only (get-severity-threshold (level uint))
  (map-get? severity-thresholds { level: level })
)

(define-read-only (get-total-comments)
  (ok (var-get total-comments))
)

(define-read-only (is-enabled)
  (ok (var-get enabled))
)

(define-read-only (get-comment-flag (comment-id uint))
  (map-get? comment-flags { comment-id: comment-id })
)

(define-read-only (is-comment-analyzed (comment-id uint))
  (match (map-get? comments { comment-id: comment-id })
    comment (ok (get analyzed comment))
    err-comment-not-found
  )
)

;; Public functions
(define-public (submit-comment (text (string-ascii 500)) (pr-id uint))
  (let
    (
      (comment-id (+ (var-get comment-nonce) u1))
      (text-len (len text))
    )
    (asserts! (var-get enabled) err-unauthorized)
    (asserts! (> text-len u0) err-invalid-comment)
    (asserts! (<= text-len u500) err-invalid-comment)
    
    (map-set comments
      { comment-id: comment-id }
      {
        text: text,
        reviewer: tx-sender,
        severity-score: u0,
        block-height: stacks-block-height,
        analyzed: false,
        pr-id: pr-id
      }
    )
    
    (var-set comment-nonce comment-id)
    (var-set total-comments (+ (var-get total-comments) u1))
    (ok comment-id)
  )
)

(define-public (analyze-comment (comment-id uint))
  (let
    (
      (comment-data (unwrap! (map-get? comments { comment-id: comment-id }) err-comment-not-found))
      (text-len (len (get text comment-data)))
      (severity (calculate-severity text-len))
    )
    (asserts! (not (get analyzed comment-data)) err-already-analyzed)
    (asserts! (var-get enabled) err-unauthorized)
    
    (map-set comments
      { comment-id: comment-id }
      (merge comment-data { severity-score: severity, analyzed: true })
    )
    
    (update-reviewer-stats (get reviewer comment-data) severity)
    (ok severity)
  )
)

(define-public (flag-comment (comment-id uint) (reason (string-ascii 200)))
  (let
    (
      (comment-data (unwrap! (map-get? comments { comment-id: comment-id }) err-comment-not-found))
    )
    (asserts! (var-get enabled) err-unauthorized)
    (asserts! (> (len reason) u0) err-invalid-comment)
    
    (map-set comment-flags
      { comment-id: comment-id }
      {
        flagged: true,
        flag-reason: reason,
        flagged-by: tx-sender,
        flag-block: stacks-block-height
      }
    )
    (ok true)
  )
)

(define-public (toggle-enabled)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set enabled (not (var-get enabled)))
    (ok (var-get enabled))
  )
)

(define-public (deactivate-reviewer (reviewer principal))
  (let
    (
      (stats (unwrap! (map-get? reviewer-stats { reviewer: reviewer }) err-comment-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set reviewer-stats
      { reviewer: reviewer }
      (merge stats { active: false })
    )
    (ok true)
  )
)

;; private functions
;;

