;; title: rebase-vs-merge-religious-war-intensity
;; version: 1.0.0
;; summary: Tracks heated Git workflow debates that accomplish zero productive work
;; description: A smart contract that monitors and quantifies rebase vs merge religious
;;              wars in Slack channels, measuring argument intensity and productivity loss.

;; Error codes
(define-constant ERR-UNAUTHORIZED (err u200))
(define-constant ERR-INVALID-DURATION (err u201))
(define-constant ERR-ZERO-MESSAGES (err u202))
(define-constant ERR-DEBATE-NOT-FOUND (err u203))
(define-constant ERR-INVALID-DEBATE-ID (err u204))
(define-constant ERR-EMPTY-PARTICIPANTS (err u205))
(define-constant ERR-TOO-MANY-PARTICIPANTS (err u206))

;; Contract constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant MAX-PARTICIPANTS u10)

;; Intensity calculation constants
(define-constant BASE-INTENSITY-PER-MESSAGE u5)
(define-constant DURATION-MULTIPLIER u2)
(define-constant LONG-DEBATE-THRESHOLD u120) ;; 2 hours in minutes
(define-constant LONG-DEBATE-MULTIPLIER u3)
(define-constant HIGH-MESSAGE-THRESHOLD u100)
(define-constant HIGH-MESSAGE-MULTIPLIER u2)
(define-constant PRODUCTIVITY-LOSS-PER-MINUTE u10)

;; Team preferences (for tracking sides)
(define-constant TEAM-REBASE u1)
(define-constant TEAM-MERGE u2)
(define-constant TEAM-NEUTRAL u3)

;; Data variables
(define-data-var debate-counter uint u0)
(define-data-var total-debates uint u0)
(define-data-var total-messages uint u0)
(define-data-var total-time-wasted uint u0)
(define-data-var total-productivity-loss uint u0)

;; Debate session data structure
(define-map debates
  { debate-id: uint }
  {
    timestamp: uint,
    duration-minutes: uint,
    message-count: uint,
    participant-count: uint,
    intensity-score: uint,
    productivity-loss: uint,
    channel-name: (string-ascii 50),
    resolved-peacefully: bool,
    winner-side: uint
  }
)

;; Track participants in each debate
(define-map debate-participants
  { debate-id: uint, participant-index: uint }
  { participant: principal }
)

;; Track individual debater statistics
(define-map debater-stats
  { debater: principal }
  {
    total-debates: uint,
    total-messages: uint,
    total-time-spent: uint,
    preferred-side: uint,
    passion-score: uint,
    times-won: uint,
    times-lost: uint
  }
)

;; Track channel debate history
(define-map channel-stats
  { channel-hash: (buff 32) }
  {
    total-debates: uint,
    total-duration: uint,
    most-intense-debate-id: uint,
    last-debate-timestamp: uint
  }
)

;; Track team/side statistics
(define-map side-statistics
  { side: uint }
  {
    total-supporters: uint,
    total-victories: uint,
    total-defeats: uint,
    average-intensity: uint
  }
)

;; Public function: Log a debate session
(define-public (log-debate
  (timestamp uint)
  (duration-minutes uint)
  (message-count uint)
  (participants (list 10 principal))
  (channel-name (string-ascii 50))
  (resolved-peacefully bool)
  (winner-side uint))
  (let
    (
      (debate-id (+ (var-get debate-counter) u1))
      (participant-count (len participants))
      (intensity (calculate-intensity duration-minutes message-count participant-count))
      (productivity-loss (* duration-minutes PRODUCTIVITY-LOSS-PER-MINUTE))
      (channel-hash (sha256 (unwrap-panic (to-consensus-buff? channel-name))))
    )
    ;; Validations
    (asserts! (> duration-minutes u0) ERR-INVALID-DURATION)
    (asserts! (> message-count u0) ERR-ZERO-MESSAGES)
    (asserts! (> participant-count u0) ERR-EMPTY-PARTICIPANTS)
    (asserts! (<= participant-count MAX-PARTICIPANTS) ERR-TOO-MANY-PARTICIPANTS)
    
    ;; Store debate
    (map-set debates
      { debate-id: debate-id }
      {
        timestamp: timestamp,
        duration-minutes: duration-minutes,
        message-count: message-count,
        participant-count: participant-count,
        intensity-score: intensity,
        productivity-loss: productivity-loss,
        channel-name: channel-name,
        resolved-peacefully: resolved-peacefully,
        winner-side: winner-side
      }
    )
    
    ;; Store participants
    (store-participants debate-id participants)
    
    ;; Update debater stats for all participants
    (update-all-debater-stats participants duration-minutes message-count winner-side)
    
    ;; Update channel stats
    (update-channel-stats channel-hash debate-id duration-minutes timestamp intensity)
    
    ;; Update side statistics
    (update-side-stats winner-side intensity)
    
    ;; Update global counters
    (var-set debate-counter debate-id)
    (var-set total-debates (+ (var-get total-debates) u1))
    (var-set total-messages (+ (var-get total-messages) message-count))
    (var-set total-time-wasted (+ (var-get total-time-wasted) duration-minutes))
    (var-set total-productivity-loss (+ (var-get total-productivity-loss) productivity-loss))
    
    (ok debate-id)
  )
)

;; Public function: Record debater preference
(define-public (set-debater-preference (side uint))
  (let
    (
      (current-stats (default-to
        { total-debates: u0, total-messages: u0, total-time-spent: u0, preferred-side: u3, 
          passion-score: u0, times-won: u0, times-lost: u0 }
        (map-get? debater-stats { debater: tx-sender })
      ))
    )
    (asserts! (or (is-eq side TEAM-REBASE) (or (is-eq side TEAM-MERGE) (is-eq side TEAM-NEUTRAL))) ERR-UNAUTHORIZED)
    
    (map-set debater-stats
      { debater: tx-sender }
      (merge current-stats { preferred-side: side })
    )
    (ok true)
  )
)

;; Read-only: Get debate details
(define-read-only (get-debate (debate-id uint))
  (ok (map-get? debates { debate-id: debate-id }))
)

;; Read-only: Get debate participant
(define-read-only (get-debate-participant (debate-id uint) (participant-index uint))
  (ok (map-get? debate-participants { debate-id: debate-id, participant-index: participant-index }))
)

;; Read-only: Get debater statistics
(define-read-only (get-debater-stats (debater principal))
  (ok (map-get? debater-stats { debater: debater }))
)

;; Read-only: Get channel statistics
(define-read-only (get-channel-stats (channel-name (string-ascii 50)))
  (ok (map-get? channel-stats { channel-hash: (sha256 (unwrap-panic (to-consensus-buff? channel-name))) }))
)

;; Read-only: Get side statistics
(define-read-only (get-side-stats (side uint))
  (ok (map-get? side-statistics { side: side }))
)

;; Read-only: Get global statistics
(define-read-only (get-global-stats)
  (ok {
    total-debates: (var-get total-debates),
    total-messages: (var-get total-messages),
    total-time-wasted: (var-get total-time-wasted),
    total-productivity-loss: (var-get total-productivity-loss),
    debate-counter: (var-get debate-counter)
  })
)

;; Read-only: Calculate debate efficiency (lower is worse)
(define-read-only (get-debate-efficiency (debate-id uint))
  (let
    (
      (debate (unwrap! (map-get? debates { debate-id: debate-id }) ERR-DEBATE-NOT-FOUND))
      (productivity-loss (get productivity-loss debate))
      (resolution-bonus (if (get resolved-peacefully debate) u100 u0))
    )
    (ok (if (> productivity-loss resolution-bonus)
      (- productivity-loss resolution-bonus)
      u0
    ))
  )
)

;; Private function: Calculate intensity score
(define-private (calculate-intensity
  (duration uint)
  (messages uint)
  (participants uint))
  (let
    (
      (base-score (* messages BASE-INTENSITY-PER-MESSAGE))
      (duration-bonus (if (>= duration LONG-DEBATE-THRESHOLD)
        (* base-score LONG-DEBATE-MULTIPLIER)
        (* base-score DURATION-MULTIPLIER)
      ))
      (message-bonus (if (>= messages HIGH-MESSAGE-THRESHOLD)
        (* duration-bonus HIGH-MESSAGE-MULTIPLIER)
        duration-bonus
      ))
      (participant-multiplier (+ u1 (/ participants u2)))
      (final-score (* message-bonus participant-multiplier))
    )
    final-score
  )
)

;; Private function: Store debate participants
(define-private (store-participants
  (debate-id uint)
  (participants (list 10 principal)))
  (begin
    (map store-single-participant 
      participants
      (list u0 u1 u2 u3 u4 u5 u6 u7 u8 u9)
      (list debate-id debate-id debate-id debate-id debate-id 
            debate-id debate-id debate-id debate-id debate-id)
    )
    true
  )
)

;; Private function: Store single participant
(define-private (store-single-participant
  (participant principal)
  (index uint)
  (debate-id uint))
  (begin
    (map-set debate-participants
      { debate-id: debate-id, participant-index: index }
      { participant: participant }
    )
    true
  )
)

;; Private function: Update all debater stats
(define-private (update-all-debater-stats
  (participants (list 10 principal))
  (duration uint)
  (messages uint)
  (winner-side uint))
  (begin
    (map update-single-debater-stats
      participants
      (list duration duration duration duration duration 
            duration duration duration duration duration)
      (list messages messages messages messages messages 
            messages messages messages messages messages)
      (list winner-side winner-side winner-side winner-side winner-side
            winner-side winner-side winner-side winner-side winner-side)
    )
    true
  )
)

;; Private function: Update single debater stats
(define-private (update-single-debater-stats
  (debater principal)
  (duration uint)
  (messages uint)
  (winner-side uint))
  (let
    (
      (current-stats (default-to
        { total-debates: u0, total-messages: u0, total-time-spent: u0, preferred-side: TEAM-NEUTRAL,
          passion-score: u0, times-won: u0, times-lost: u0 }
        (map-get? debater-stats { debater: debater })
      ))
      (new-passion (+ (get passion-score current-stats) (/ messages u10)))
      (won-debate (is-eq (get preferred-side current-stats) winner-side))
      (new-wins (if won-debate (+ (get times-won current-stats) u1) (get times-won current-stats)))
      (new-losses (if (not won-debate) (+ (get times-lost current-stats) u1) (get times-lost current-stats)))
    )
    (map-set debater-stats
      { debater: debater }
      {
        total-debates: (+ (get total-debates current-stats) u1),
        total-messages: (+ (get total-messages current-stats) messages),
        total-time-spent: (+ (get total-time-spent current-stats) duration),
        preferred-side: (get preferred-side current-stats),
        passion-score: new-passion,
        times-won: new-wins,
        times-lost: new-losses
      }
    )
    true
  )
)

;; Private function: Update channel statistics
(define-private (update-channel-stats
  (channel-hash (buff 32))
  (debate-id uint)
  (duration uint)
  (timestamp uint)
  (intensity uint))
  (let
    (
      (current-stats (default-to
        { total-debates: u0, total-duration: u0, most-intense-debate-id: u0, last-debate-timestamp: u0 }
        (map-get? channel-stats { channel-hash: channel-hash })
      ))
      (current-most-intense (get most-intense-debate-id current-stats))
    )
    (map-set channel-stats
      { channel-hash: channel-hash }
      {
        total-debates: (+ (get total-debates current-stats) u1),
        total-duration: (+ (get total-duration current-stats) duration),
        most-intense-debate-id: debate-id,
        last-debate-timestamp: timestamp
      }
    )
    true
  )
)

;; Private function: Update side statistics
(define-private (update-side-stats
  (side uint)
  (intensity uint))
  (let
    (
      (current-stats (default-to
        { total-supporters: u0, total-victories: u0, total-defeats: u0, average-intensity: u0 }
        (map-get? side-statistics { side: side })
      ))
      (new-victories (+ (get total-victories current-stats) u1))
      (new-avg-intensity (/ (+ (* (get average-intensity current-stats) (get total-victories current-stats)) intensity) new-victories))
    )
    (map-set side-statistics
      { side: side }
      {
        total-supporters: (get total-supporters current-stats),
        total-victories: new-victories,
        total-defeats: (get total-defeats current-stats),
        average-intensity: new-avg-intensity
      }
    )
    true
  )
)
