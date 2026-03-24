;; Emoji Translator Smart Contract
;; Decodes the true meaning behind workplace emoji reactions

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-invalid-emoji (err u201))
(define-constant err-reaction-not-found (err u202))
(define-constant err-already-exists (err u203))
(define-constant err-unauthorized (err u204))
(define-constant err-invalid-context (err u205))

;; Sentiment ranges
(define-constant sentiment-very-negative -50)
(define-constant sentiment-negative -25)
(define-constant sentiment-neutral 0)
(define-constant sentiment-positive 25)
(define-constant sentiment-very-positive 50)

;; Data variables
(define-data-var reaction-nonce uint u0)
(define-data-var total-reactions uint u0)
(define-data-var enabled bool true)
(define-data-var default-sentiment int 0)

;; Data maps
(define-map emoji-meanings
  { emoji: (string-utf8 10) }
  {
    base-sentiment: int,
    description: (string-ascii 200),
    usage-count: uint,
    registered-block: uint
  }
)

(define-map reactions
  { reaction-id: uint }
  {
    emoji: (string-utf8 10),
    reactor: principal,
    context-id: uint,
    sentiment-score: int,
    block-height: uint,
    interpreted: bool
  }
)

(define-map user-reaction-stats
  { user: principal }
  {
    total-reactions: uint,
    average-sentiment: int,
    most-used-emoji: (string-utf8 10),
    active: bool
  }
)

(define-map emoji-combinations
  { combo-id: uint }
  {
    emoji-one: (string-utf8 10),
    emoji-two: (string-utf8 10),
    combined-sentiment: int,
    description: (string-ascii 200)
  }
)

(define-map context-history
  { context-id: uint }
  {
    total-reactions: uint,
    average-sentiment: int,
    created-block: uint,
    active: bool
  }
)

;; Initialize common emoji meanings (using ASCII-safe emoji codes)
(map-set emoji-meanings { emoji: u":thumbsup:" } 
  { base-sentiment: 10, description: "Mild approval or passive acknowledgment", usage-count: u0, registered-block: u0 })

(map-set emoji-meanings { emoji: u":thinking:" } 
  { base-sentiment: -15, description: "Skepticism or polite disagreement", usage-count: u0, registered-block: u0 })

(map-set emoji-meanings { emoji: u":skull:" } 
  { base-sentiment: -40, description: "Code is dead on arrival or fatally flawed", usage-count: u0, registered-block: u0 })

(map-set emoji-meanings { emoji: u":fire:" } 
  { base-sentiment: 30, description: "Impressive work or hot mess depending on context", usage-count: u0, registered-block: u0 })

(map-set emoji-meanings { emoji: u":sweat:" } 
  { base-sentiment: -5, description: "Nervous laughter at questionable decisions", usage-count: u0, registered-block: u0 })

;; Private functions
(define-private (calculate-context-sentiment (context-id uint) (new-sentiment int))
  (let
    (
      (current-context (default-to
        { total-reactions: u0, average-sentiment: 0, created-block: u0, active: true }
        (map-get? context-history { context-id: context-id })
      ))
      (new-total (+ (get total-reactions current-context) u1))
      (total-sentiment (+ (* (get average-sentiment current-context) (to-int (get total-reactions current-context))) new-sentiment))
      (new-avg (/ total-sentiment (to-int new-total)))
    )
    (map-set context-history
      { context-id: context-id }
      {
        total-reactions: new-total,
        average-sentiment: new-avg,
        created-block: (get created-block current-context),
        active: true
      }
    )
    new-avg
  )
)

(define-private (update-user-stats (user principal) (emoji (string-utf8 10)) (sentiment int))
  (let
    (
      (current-stats (default-to
        { total-reactions: u0, average-sentiment: 0, most-used-emoji: u"", active: true }
        (map-get? user-reaction-stats { user: user })
      ))
      (new-total (+ (get total-reactions current-stats) u1))
      (total-sentiment (+ (* (get average-sentiment current-stats) (to-int (get total-reactions current-stats))) sentiment))
      (new-avg (/ total-sentiment (to-int new-total)))
    )
    (map-set user-reaction-stats
      { user: user }
      {
        total-reactions: new-total,
        average-sentiment: new-avg,
        most-used-emoji: emoji,
        active: true
      }
    )
  )
)

(define-private (increment-emoji-usage (emoji (string-utf8 10)))
  (match (map-get? emoji-meanings { emoji: emoji })
    meaning
      (map-set emoji-meanings
        { emoji: emoji }
        (merge meaning { usage-count: (+ (get usage-count meaning) u1) })
      )
    false
  )
)

;; Read-only functions
(define-read-only (get-emoji-meaning (emoji (string-utf8 10)))
  (map-get? emoji-meanings { emoji: emoji })
)

(define-read-only (get-reaction (reaction-id uint))
  (map-get? reactions { reaction-id: reaction-id })
)

(define-read-only (get-user-stats (user principal))
  (map-get? user-reaction-stats { user: user })
)

(define-read-only (get-context-history (context-id uint))
  (map-get? context-history { context-id: context-id })
)

(define-read-only (get-total-reactions)
  (ok (var-get total-reactions))
)

(define-read-only (is-enabled)
  (ok (var-get enabled))
)

(define-read-only (get-emoji-combination (combo-id uint))
  (map-get? emoji-combinations { combo-id: combo-id })
)

(define-read-only (interpret-sentiment (sentiment int))
  (ok
    (if (<= sentiment -40)
      "very-negative"
      (if (<= sentiment -20)
        "negative"
        (if (<= sentiment 10)
          "neutral"
          (if (<= sentiment 30)
            "positive"
            "very-positive"
          )
        )
      )
    )
  )
)

;; Public functions
(define-public (register-emoji (emoji (string-utf8 10)) (sentiment int) (description (string-ascii 200)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (>= sentiment -50) err-invalid-emoji)
    (asserts! (<= sentiment 50) err-invalid-emoji)
    (asserts! (is-none (map-get? emoji-meanings { emoji: emoji })) err-already-exists)
    
    (map-set emoji-meanings
      { emoji: emoji }
      {
        base-sentiment: sentiment,
        description: description,
        usage-count: u0,
        registered-block: stacks-block-height
      }
    )
    (ok true)
  )
)

(define-public (submit-reaction (emoji (string-utf8 10)) (context-id uint))
  (let
    (
      (reaction-id (+ (var-get reaction-nonce) u1))
      (emoji-data (unwrap! (map-get? emoji-meanings { emoji: emoji }) err-invalid-emoji))
      (sentiment (get base-sentiment emoji-data))
    )
    (asserts! (var-get enabled) err-unauthorized)
    (asserts! (> context-id u0) err-invalid-context)
    
    (map-set reactions
      { reaction-id: reaction-id }
      {
        emoji: emoji,
        reactor: tx-sender,
        context-id: context-id,
        sentiment-score: sentiment,
        block-height: stacks-block-height,
        interpreted: false
      }
    )
    
    (var-set reaction-nonce reaction-id)
    (var-set total-reactions (+ (var-get total-reactions) u1))
    (increment-emoji-usage emoji)
    (ok reaction-id)
  )
)

(define-public (interpret-reaction (reaction-id uint))
  (let
    (
      (reaction-data (unwrap! (map-get? reactions { reaction-id: reaction-id }) err-reaction-not-found))
      (sentiment (get sentiment-score reaction-data))
      (context-id (get context-id reaction-data))
    )
    (asserts! (not (get interpreted reaction-data)) err-already-exists)
    (asserts! (var-get enabled) err-unauthorized)
    
    (map-set reactions
      { reaction-id: reaction-id }
      (merge reaction-data { interpreted: true })
    )
    
    (calculate-context-sentiment context-id sentiment)
    (update-user-stats (get reactor reaction-data) (get emoji reaction-data) sentiment)
    (ok sentiment)
  )
)

(define-public (register-emoji-combination (emoji-one (string-utf8 10)) (emoji-two (string-utf8 10)) (combined-sentiment int) (description (string-ascii 200)))
  (let
    (
      (combo-id (+ (var-get reaction-nonce) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (>= combined-sentiment -50) err-invalid-emoji)
    (asserts! (<= combined-sentiment 50) err-invalid-emoji)
    
    (map-set emoji-combinations
      { combo-id: combo-id }
      {
        emoji-one: emoji-one,
        emoji-two: emoji-two,
        combined-sentiment: combined-sentiment,
        description: description
      }
    )
    (ok combo-id)
  )
)

(define-public (toggle-enabled)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set enabled (not (var-get enabled)))
    (ok (var-get enabled))
  )
)

(define-public (deactivate-context (context-id uint))
  (let
    (
      (context-data (unwrap! (map-get? context-history { context-id: context-id }) err-invalid-context))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set context-history
      { context-id: context-id }
      (merge context-data { active: false })
    )
    (ok true)
  )
)

;; title: emoji-translator
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

