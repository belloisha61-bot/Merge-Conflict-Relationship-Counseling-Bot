;; title: force-push-friendship-destruction-impact
;; version: 1.0.0
;; summary: Tracks and calculates social damage from Git force push incidents
;; description: A smart contract that mediates disputes when developers destroy
;;              each other's work through force pushes, calculating friendship
;;              destruction impact scores based on timing, commits lost, and context.

;; Error codes
(define-constant ERR-UNAUTHORIZED (err u100))
(define-constant ERR-INVALID-TIMESTAMP (err u101))
(define-constant ERR-SAME-USER (err u102))
(define-constant ERR-ZERO-COMMITS (err u103))
(define-constant ERR-INCIDENT-NOT-FOUND (err u104))
(define-constant ERR-INVALID-INCIDENT-ID (err u105))

;; Contract owner
(define-constant CONTRACT-OWNER tx-sender)

;; Damage multipliers
(define-constant FRIDAY-EVENING-MULTIPLIER u3)
(define-constant MAIN-BRANCH-MULTIPLIER u2)
(define-constant BASE-DAMAGE-PER-COMMIT u10)
(define-constant WEEKEND-MULTIPLIER u5)
(define-constant LARGE-PUSH-THRESHOLD u50)
(define-constant LARGE-PUSH-MULTIPLIER u2)

;; Data variables
(define-data-var incident-counter uint u0)
(define-data-var total-incidents uint u0)
(define-data-var total-commits-destroyed uint u0)

;; Incident data structure
(define-map incidents
  { incident-id: uint }
  {
    timestamp: uint,
    perpetrator: principal,
    victim: principal,
    commits-destroyed: uint,
    is-friday-evening: bool,
    is-main-branch: bool,
    is-weekend: bool,
    damage-score: uint,
    resolved: bool
  }
)

;; Track perpetrator statistics
(define-map perpetrator-stats
  { perpetrator: principal }
  {
    total-incidents: uint,
    total-commits-destroyed: uint,
    total-damage-score: uint,
    reputation-score: int
  }
)

;; Track victim statistics  
(define-map victim-stats
  { victim: principal }
  {
    times-victimized: uint,
    total-commits-lost: uint,
    total-damage-received: uint
  }
)

;; Track team harmony index
(define-map team-harmony
  { team-id: uint }
  {
    harmony-score: uint,
    incident-count: uint,
    last-incident-timestamp: uint
  }
)

;; Public function: Record a force push incident
(define-public (record-incident 
  (timestamp uint)
  (perpetrator principal)
  (victim principal)
  (commits-destroyed uint)
  (is-friday-evening bool)
  (is-main-branch bool)
  (is-weekend bool))
  (let
    (
      (incident-id (+ (var-get incident-counter) u1))
      (damage-score (calculate-damage-score commits-destroyed is-friday-evening is-main-branch is-weekend))
    )
    ;; Validations
    (asserts! (> timestamp u0) ERR-INVALID-TIMESTAMP)
    (asserts! (not (is-eq perpetrator victim)) ERR-SAME-USER)
    (asserts! (> commits-destroyed u0) ERR-ZERO-COMMITS)
    
    ;; Store incident
    (map-set incidents
      { incident-id: incident-id }
      {
        timestamp: timestamp,
        perpetrator: perpetrator,
        victim: victim,
        commits-destroyed: commits-destroyed,
        is-friday-evening: is-friday-evening,
        is-main-branch: is-main-branch,
        is-weekend: is-weekend,
        damage-score: damage-score,
        resolved: false
      }
    )
    
    ;; Update perpetrator stats
    (update-perpetrator-stats perpetrator commits-destroyed damage-score)
    
    ;; Update victim stats
    (update-victim-stats victim commits-destroyed damage-score)
    
    ;; Update global counters
    (var-set incident-counter incident-id)
    (var-set total-incidents (+ (var-get total-incidents) u1))
    (var-set total-commits-destroyed (+ (var-get total-commits-destroyed) commits-destroyed))
    
    (ok incident-id)
  )
)

;; Public function: Mark incident as resolved
(define-public (resolve-incident (incident-id uint))
  (let
    (
      (incident (unwrap! (map-get? incidents { incident-id: incident-id }) ERR-INCIDENT-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender (get victim incident)) ERR-UNAUTHORIZED)
    (asserts! (not (get resolved incident)) ERR-INCIDENT-NOT-FOUND)
    
    (map-set incidents
      { incident-id: incident-id }
      (merge incident { resolved: true })
    )
    (ok true)
  )
)

;; Public function: Update team harmony score
(define-public (update-team-harmony (team-id uint) (timestamp uint))
  (let
    (
      (current-harmony (default-to 
        { harmony-score: u1000, incident-count: u0, last-incident-timestamp: u0 }
        (map-get? team-harmony { team-id: team-id })
      ))
      (new-incident-count (+ (get incident-count current-harmony) u1))
      (harmony-penalty (/ (* (get incident-count current-harmony) u10) u1))
      (new-harmony-score (if (> (get harmony-score current-harmony) harmony-penalty)
        (- (get harmony-score current-harmony) harmony-penalty)
        u0
      ))
    )
    (map-set team-harmony
      { team-id: team-id }
      {
        harmony-score: new-harmony-score,
        incident-count: new-incident-count,
        last-incident-timestamp: timestamp
      }
    )
    (ok new-harmony-score)
  )
)

;; Read-only: Get incident details
(define-read-only (get-incident (incident-id uint))
  (ok (map-get? incidents { incident-id: incident-id }))
)

;; Read-only: Get perpetrator statistics
(define-read-only (get-perpetrator-stats (perpetrator principal))
  (ok (map-get? perpetrator-stats { perpetrator: perpetrator }))
)

;; Read-only: Get victim statistics
(define-read-only (get-victim-stats (victim principal))
  (ok (map-get? victim-stats { victim: victim }))
)

;; Read-only: Get team harmony score
(define-read-only (get-team-harmony (team-id uint))
  (ok (map-get? team-harmony { team-id: team-id }))
)

;; Read-only: Get global statistics
(define-read-only (get-global-stats)
  (ok {
    total-incidents: (var-get total-incidents),
    total-commits-destroyed: (var-get total-commits-destroyed),
    incident-counter: (var-get incident-counter)
  })
)

;; Read-only: Calculate reputation score for a developer
(define-read-only (get-reputation-score (developer principal))
  (let
    (
      (perp-stats (default-to 
        { total-incidents: u0, total-commits-destroyed: u0, total-damage-score: u0, reputation-score: 0 }
        (map-get? perpetrator-stats { perpetrator: developer })
      ))
      (vic-stats (default-to
        { times-victimized: u0, total-commits-lost: u0, total-damage-received: u0 }
        (map-get? victim-stats { victim: developer })
      ))
    )
    (ok (get reputation-score perp-stats))
  )
)

;; Private function: Calculate damage score
(define-private (calculate-damage-score 
  (commits uint)
  (is-friday bool)
  (is-main bool)
  (is-weekend bool))
  (let
    (
      (base-damage (* commits BASE-DAMAGE-PER-COMMIT))
      (friday-bonus (if is-friday (* base-damage FRIDAY-EVENING-MULTIPLIER) base-damage))
      (main-bonus (if is-main (* friday-bonus MAIN-BRANCH-MULTIPLIER) friday-bonus))
      (weekend-bonus (if is-weekend (* main-bonus WEEKEND-MULTIPLIER) main-bonus))
      (large-push-bonus (if (>= commits LARGE-PUSH-THRESHOLD) 
        (* weekend-bonus LARGE-PUSH-MULTIPLIER) 
        weekend-bonus
      ))
    )
    large-push-bonus
  )
)

;; Private function: Update perpetrator statistics
(define-private (update-perpetrator-stats 
  (perpetrator principal)
  (commits uint)
  (damage uint))
  (let
    (
      (current-stats (default-to
        { total-incidents: u0, total-commits-destroyed: u0, total-damage-score: u0, reputation-score: 0 }
        (map-get? perpetrator-stats { perpetrator: perpetrator })
      ))
      (new-reputation (- (get reputation-score current-stats) (to-int damage)))
    )
    (map-set perpetrator-stats
      { perpetrator: perpetrator }
      {
        total-incidents: (+ (get total-incidents current-stats) u1),
        total-commits-destroyed: (+ (get total-commits-destroyed current-stats) commits),
        total-damage-score: (+ (get total-damage-score current-stats) damage),
        reputation-score: new-reputation
      }
    )
    true
  )
)

;; Private function: Update victim statistics
(define-private (update-victim-stats
  (victim principal)
  (commits uint)
  (damage uint))
  (let
    (
      (current-stats (default-to
        { times-victimized: u0, total-commits-lost: u0, total-damage-received: u0 }
        (map-get? victim-stats { victim: victim })
      ))
    )
    (map-set victim-stats
      { victim: victim }
      {
        times-victimized: (+ (get times-victimized current-stats) u1),
        total-commits-lost: (+ (get total-commits-lost current-stats) commits),
        total-damage-received: (+ (get total-damage-received current-stats) damage)
      }
    )
    true
  )
)
