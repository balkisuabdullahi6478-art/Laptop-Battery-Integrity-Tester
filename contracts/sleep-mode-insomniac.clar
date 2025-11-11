;; Sleep Mode Insomniac Contract
;; Ensures lid-closed means 'party continues'
;; Tracks the paradox of laptop sleep behavior and battery drain during "sleep" mode

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-invalid-sleep-event (err u201))
(define-constant err-sleep-not-found (err u202))
(define-constant err-already-awake (err u203))
(define-constant err-invalid-value (err u204))
(define-constant err-sleep-already-active (err u205))

;; Sleep drain constants (battery percentage per hour)
(define-constant normal-sleep-drain u2)
(define-constant update-drain u5)
(define-constant indexing-drain u8)
(define-constant backup-drain u12)
(define-constant full-wake-drain u25)

;; Data Variables
(define-data-var total-sleep-events uint u0)
(define-data-var total-fake-sleep-time uint u0)
(define-data-var total-battery-drained-in-sleep uint u0)
(define-data-var worst-sleep-integrity-score uint u100)
(define-data-var monitoring-enabled bool true)

;; Data Maps
(define-map sleep-events
  { sleep-id: uint }
  {
    user: principal,
    started-at: uint,
    ended-at: uint,
    initial-battery: uint,
    final-battery: uint,
    expected-drain: uint,
    actual-drain: uint,
    integrity-score: uint,
    is-active: bool,
    wake-events-count: uint
  }
)

(define-map wake-activities
  { activity-id: uint }
  {
    sleep-id: uint,
    timestamp: uint,
    activity-type: (string-ascii 64),
    battery-impact: uint,
    cpu-usage: uint,
    duration-seconds: uint,
    was-intentional: bool
  }
)

(define-map user-sleep-stats
  { user: principal }
  {
    total-sleep-sessions: uint,
    total-time-asleep: uint,
    total-battery-lost: uint,
    average-integrity-score: uint,
    worst-session-id: uint,
    last-sleep-timestamp: uint
  }
)

(define-map process-activity-logs
  { process-id: uint }
  {
    process-name: (string-ascii 128),
    sleep-id: uint,
    activation-count: uint,
    total-battery-consumed: uint,
    average-duration: uint,
    is-system-process: bool
  }
)

;; Private Functions

(define-private (calculate-expected-drain (duration-hours uint))
  (* duration-hours normal-sleep-drain)
)

(define-private (calculate-integrity-score (expected uint) (actual uint))
  (if (is-eq actual u0)
    u100
    (if (<= actual expected)
      u100
      (let
        (
          (excess-drain (- actual expected))
          (penalty (/ (* excess-drain u100) expected))
          (score (if (> penalty u100) u0 (- u100 penalty)))
        )
        score
      )
    )
  )
)

(define-private (update-user-sleep-stats (user principal) (duration uint) (battery-lost uint) (integrity uint) (sleep-id uint))
  (let
    (
      (current-stats (default-to
        { total-sleep-sessions: u0, total-time-asleep: u0, total-battery-lost: u0, average-integrity-score: u100, worst-session-id: u0, last-sleep-timestamp: u0 }
        (map-get? user-sleep-stats { user: user })
      ))
      (new-sessions (+ (get total-sleep-sessions current-stats) u1))
      (new-total-time (+ (get total-time-asleep current-stats) duration))
      (new-battery-lost (+ (get total-battery-lost current-stats) battery-lost))
      (new-avg-integrity (/ (+ (* (get average-integrity-score current-stats) (get total-sleep-sessions current-stats)) integrity) new-sessions))
    )
    (map-set user-sleep-stats
      { user: user }
      {
        total-sleep-sessions: new-sessions,
        total-time-asleep: new-total-time,
        total-battery-lost: new-battery-lost,
        average-integrity-score: new-avg-integrity,
        worst-session-id: (if (< integrity (get average-integrity-score current-stats)) sleep-id (get worst-session-id current-stats)),
        last-sleep-timestamp: stacks-block-height
      }
    )
    (ok true)
  )
)

;; Public Functions

(define-public (record-sleep-event (sleep-id uint) (initial-battery uint))
  (begin
    (asserts! (var-get monitoring-enabled) (err u206))
    (asserts! (is-none (map-get? sleep-events { sleep-id: sleep-id })) err-sleep-already-active)
    (asserts! (and (> initial-battery u0) (<= initial-battery u100)) err-invalid-value)
    
    (map-set sleep-events
      { sleep-id: sleep-id }
      {
        user: tx-sender,
        started-at: stacks-block-height,
        ended-at: u0,
        initial-battery: initial-battery,
        final-battery: u0,
        expected-drain: u0,
        actual-drain: u0,
        integrity-score: u100,
        is-active: true,
        wake-events-count: u0
      }
    )
    
    (var-set total-sleep-events (+ (var-get total-sleep-events) u1))
    (ok sleep-id)
  )
)

(define-public (record-wake-activity (activity-id uint) (sleep-id uint) (activity-type (string-ascii 64)) (battery-impact uint) (cpu-usage uint) (duration uint))
  (let
    (
      (sleep-data (unwrap! (map-get? sleep-events { sleep-id: sleep-id }) err-sleep-not-found))
    )
    (asserts! (get is-active sleep-data) err-already-awake)
    (asserts! (> (len activity-type) u0) err-invalid-value)
    
    (map-set wake-activities
      { activity-id: activity-id }
      {
        sleep-id: sleep-id,
        timestamp: stacks-block-height,
        activity-type: activity-type,
        battery-impact: battery-impact,
        cpu-usage: cpu-usage,
        duration-seconds: duration,
        was-intentional: false
      }
    )
    
    (map-set sleep-events
      { sleep-id: sleep-id }
      (merge sleep-data { wake-events-count: (+ (get wake-events-count sleep-data) u1) })
    )
    
    (ok activity-id)
  )
)

(define-public (end-sleep-event (sleep-id uint) (final-battery uint))
  (let
    (
      (sleep-data (unwrap! (map-get? sleep-events { sleep-id: sleep-id }) err-sleep-not-found))
      (duration-blocks (- stacks-block-height (get started-at sleep-data)))
      (duration-hours (/ duration-blocks u144))
      (actual-drain (- (get initial-battery sleep-data) final-battery))
      (expected-drain (calculate-expected-drain duration-hours))
      (integrity (calculate-integrity-score expected-drain actual-drain))
    )
    (asserts! (get is-active sleep-data) err-already-awake)
    (asserts! (and (> final-battery u0) (<= final-battery u100)) err-invalid-value)
    
    (map-set sleep-events
      { sleep-id: sleep-id }
      (merge sleep-data {
        ended-at: stacks-block-height,
        final-battery: final-battery,
        expected-drain: expected-drain,
        actual-drain: actual-drain,
        integrity-score: integrity,
        is-active: false
      })
    )
    
    (var-set total-fake-sleep-time (+ (var-get total-fake-sleep-time) duration-blocks))
    (var-set total-battery-drained-in-sleep (+ (var-get total-battery-drained-in-sleep) actual-drain))
    
    (if (< integrity (var-get worst-sleep-integrity-score))
      (var-set worst-sleep-integrity-score integrity)
      true
    )
    
    (unwrap-panic (update-user-sleep-stats tx-sender duration-blocks actual-drain integrity sleep-id))
    (ok integrity)
  )
)

(define-public (log-process-activity (process-id uint) (process-name (string-ascii 128)) (sleep-id uint) (battery-consumed uint) (duration uint) (is-system bool))
  (let
    (
      (existing-log (map-get? process-activity-logs { process-id: process-id }))
    )
    (match existing-log
      current-log
        (map-set process-activity-logs
          { process-id: process-id }
          {
            process-name: (get process-name current-log),
            sleep-id: sleep-id,
            activation-count: (+ (get activation-count current-log) u1),
            total-battery-consumed: (+ (get total-battery-consumed current-log) battery-consumed),
            average-duration: (/ (+ (* (get average-duration current-log) (get activation-count current-log)) duration) (+ (get activation-count current-log) u1)),
            is-system-process: is-system
          }
        )
      (map-set process-activity-logs
        { process-id: process-id }
        {
          process-name: process-name,
          sleep-id: sleep-id,
          activation-count: u1,
          total-battery-consumed: battery-consumed,
          average-duration: duration,
          is-system-process: is-system
        }
      )
    )
    (ok process-id)
  )
)

(define-public (toggle-monitoring)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set monitoring-enabled (not (var-get monitoring-enabled)))
    (ok (var-get monitoring-enabled))
  )
)

;; Read-only Functions

(define-read-only (get-sleep-event (sleep-id uint))
  (map-get? sleep-events { sleep-id: sleep-id })
)

(define-read-only (get-wake-activity (activity-id uint))
  (map-get? wake-activities { activity-id: activity-id })
)

(define-read-only (get-user-stats (user principal))
  (map-get? user-sleep-stats { user: user })
)

(define-read-only (get-process-log (process-id uint))
  (map-get? process-activity-logs { process-id: process-id })
)

(define-read-only (get-total-sleep-events)
  (ok (var-get total-sleep-events))
)

(define-read-only (get-total-fake-sleep-time)
  (ok (var-get total-fake-sleep-time))
)

(define-read-only (get-total-battery-drained)
  (ok (var-get total-battery-drained-in-sleep))
)

(define-read-only (get-worst-integrity-score)
  (ok (var-get worst-sleep-integrity-score))
)

(define-read-only (calculate-drain-rate (sleep-id uint))
  (match (map-get? sleep-events { sleep-id: sleep-id })
    sleep-data
      (let
        (
          (duration (- (get ended-at sleep-data) (get started-at sleep-data)))
          (drain (get actual-drain sleep-data))
        )
        (if (> duration u0)
          (ok (/ drain duration))
          (ok u0)
        )
      )
    err-sleep-not-found
  )
)

(define-read-only (is-monitoring-enabled)
  (ok (var-get monitoring-enabled))
)

;; title: sleep-mode-insomniac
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

