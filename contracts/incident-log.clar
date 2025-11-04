;; Incident Log Contract
;; Tracks safety incidents with event type, location, severity, attachments, and follow-up status

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-INCIDENT-NOT-FOUND (err u201))
(define-constant ERR-INVALID-SEVERITY (err u202))
(define-constant ERR-INVALID-EVENT-TYPE (err u203))
(define-constant ERR-INVALID-INPUT (err u204))
(define-constant ERR-ALREADY-RESOLVED (err u205))

;; Event types
(define-constant EVENT-DELAY u1)
(define-constant EVENT-ACCIDENT u2)
(define-constant EVENT-MECHANICAL u3)
(define-constant EVENT-BEHAVIORAL u4)
(define-constant EVENT-WEATHER u5)
(define-constant EVENT-OTHER u6)

;; Severity levels
(define-constant SEVERITY-LOW u1)
(define-constant SEVERITY-MEDIUM u2)
(define-constant SEVERITY-HIGH u3)
(define-constant SEVERITY-CRITICAL u4)

;; Follow-up status
(define-constant STATUS-PENDING u1)
(define-constant STATUS-INVESTIGATING u2)
(define-constant STATUS-RESOLVED u3)
(define-constant STATUS-CLOSED u4)

;; Data Variables
(define-data-var incident-counter uint u0)
(define-data-var total-incidents uint u0)
(define-data-var contract-paused bool false)

;; Data Maps
(define-map incidents
  uint ;; incident-id
  {
    incident-id: uint,
    route-id: uint,
    event-type: uint,
    severity: uint,
    latitude: int,
    longitude: int,
    location-description: (string-ascii 200),
    description: (string-utf8 1000),
    attachment-checksum: (optional (buff 32)),
    reported-by: principal,
    reported-at: uint,
    follow-up-status: uint,
    resolved-at: (optional uint),
    resolution-notes: (optional (string-utf8 500))
  }
)

(define-map route-incidents
  { route-id: uint, index: uint }
  uint ;; incident-id
)

(define-map route-incident-count
  uint ;; route-id
  uint ;; count
)

(define-map severity-statistics
  uint ;; severity level
  uint ;; count
)

(define-map event-type-statistics
  uint ;; event type
  uint ;; count
)

(define-map authorized-reporters
  principal
  bool
)

;; Read-only functions

(define-read-only (get-incident (incident-id uint))
  (map-get? incidents incident-id)
)

(define-read-only (get-route-incident (route-id uint) (index uint))
  (match (map-get? route-incidents { route-id: route-id, index: index })
    incident-id (map-get? incidents incident-id)
    none
  )
)

(define-read-only (get-route-incident-count (route-id uint))
  (default-to u0 (map-get? route-incident-count route-id))
)

(define-read-only (get-severity-count (severity uint))
  (default-to u0 (map-get? severity-statistics severity))
)

(define-read-only (get-event-type-count (event-type uint))
  (default-to u0 (map-get? event-type-statistics event-type))
)

(define-read-only (get-total-incidents)
  (var-get total-incidents)
)

(define-read-only (is-valid-event-type (event-type uint))
  (or
    (is-eq event-type EVENT-DELAY)
    (or
      (is-eq event-type EVENT-ACCIDENT)
      (or
        (is-eq event-type EVENT-MECHANICAL)
        (or
          (is-eq event-type EVENT-BEHAVIORAL)
          (or
            (is-eq event-type EVENT-WEATHER)
            (is-eq event-type EVENT-OTHER)
          )
        )
      )
    )
  )
)

(define-read-only (is-valid-severity (severity uint))
  (or
    (is-eq severity SEVERITY-LOW)
    (or
      (is-eq severity SEVERITY-MEDIUM)
      (or
        (is-eq severity SEVERITY-HIGH)
        (is-eq severity SEVERITY-CRITICAL)
      )
    )
  )
)

(define-read-only (is-authorized-reporter (reporter principal))
  (or
    (is-eq reporter CONTRACT-OWNER)
    (default-to false (map-get? authorized-reporters reporter))
  )
)

(define-read-only (is-contract-paused)
  (var-get contract-paused)
)

(define-read-only (get-incident-details (incident-id uint))
  (match (map-get? incidents incident-id)
    incident (ok incident)
    ERR-INCIDENT-NOT-FOUND
  )
)

;; Public functions

(define-public (report-incident
  (route-id uint)
  (event-type uint)
  (severity uint)
  (latitude int)
  (longitude int)
  (location-description (string-ascii 200))
  (description (string-utf8 1000))
  (attachment-checksum (optional (buff 32)))
)
  (let
    (
      (new-incident-id (+ (var-get incident-counter) u1))
      (route-index (get-route-incident-count route-id))
    )
    ;; Validate inputs
    (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
    (asserts! (is-authorized-reporter tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-valid-event-type event-type) ERR-INVALID-EVENT-TYPE)
    (asserts! (is-valid-severity severity) ERR-INVALID-SEVERITY)
    (asserts! (> (len location-description) u0) ERR-INVALID-INPUT)
    (asserts! (> (len description) u0) ERR-INVALID-INPUT)
    
    ;; Create incident
    (map-set incidents new-incident-id {
      incident-id: new-incident-id,
      route-id: route-id,
      event-type: event-type,
      severity: severity,
      latitude: latitude,
      longitude: longitude,
      location-description: location-description,
      description: description,
      attachment-checksum: attachment-checksum,
      reported-by: tx-sender,
      reported-at: stacks-block-height,
      follow-up-status: STATUS-PENDING,
      resolved-at: none,
      resolution-notes: none
    })
    
    ;; Map to route
    (map-set route-incidents 
      { route-id: route-id, index: route-index }
      new-incident-id
    )
    
    ;; Update counters
    (var-set incident-counter new-incident-id)
    (var-set total-incidents (+ (var-get total-incidents) u1))
    (map-set route-incident-count route-id (+ route-index u1))
    (map-set severity-statistics severity (+ (get-severity-count severity) u1))
    (map-set event-type-statistics event-type (+ (get-event-type-count event-type) u1))
    
    (ok new-incident-id)
  )
)

(define-public (update-follow-up-status
  (incident-id uint)
  (new-status uint)
)
  (let
    (
      (incident (unwrap! (map-get? incidents incident-id) ERR-INCIDENT-NOT-FOUND))
    )
    ;; Validate
    (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
    (asserts! (is-authorized-reporter tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-none (get resolved-at incident)) ERR-ALREADY-RESOLVED)
    
    ;; Update status
    (map-set incidents incident-id 
      (merge incident {
        follow-up-status: new-status
      })
    )
    
    (ok true)
  )
)

(define-public (resolve-incident
  (incident-id uint)
  (resolution-notes (string-utf8 500))
)
  (let
    (
      (incident (unwrap! (map-get? incidents incident-id) ERR-INCIDENT-NOT-FOUND))
    )
    ;; Validate
    (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
    (asserts! (is-authorized-reporter tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-none (get resolved-at incident)) ERR-ALREADY-RESOLVED)
    (asserts! (> (len resolution-notes) u0) ERR-INVALID-INPUT)
    
    ;; Resolve incident
    (map-set incidents incident-id 
      (merge incident {
        follow-up-status: STATUS-RESOLVED,
        resolved-at: (some stacks-block-height),
        resolution-notes: (some resolution-notes)
      })
    )
    
    (ok true)
  )
)

(define-public (close-incident (incident-id uint))
  (let
    (
      (incident (unwrap! (map-get? incidents incident-id) ERR-INCIDENT-NOT-FOUND))
    )
    ;; Validate
    (asserts! (is-authorized-reporter tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get follow-up-status incident) STATUS-RESOLVED) ERR-INVALID-INPUT)
    
    ;; Close incident
    (map-set incidents incident-id 
      (merge incident {
        follow-up-status: STATUS-CLOSED
      })
    )
    
    (ok true)
  )
)

(define-public (add-attachment
  (incident-id uint)
  (attachment-checksum (buff 32))
)
  (let
    (
      (incident (unwrap! (map-get? incidents incident-id) ERR-INCIDENT-NOT-FOUND))
    )
    ;; Validate
    (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
    (asserts! (is-authorized-reporter tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-none (get resolved-at incident)) ERR-ALREADY-RESOLVED)
    
    ;; Add attachment
    (map-set incidents incident-id 
      (merge incident {
        attachment-checksum: (some attachment-checksum)
      })
    )
    
    (ok true)
  )
)

;; Admin functions

(define-public (add-authorized-reporter (reporter principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set authorized-reporters reporter true)
    (ok true)
  )
)

(define-public (remove-authorized-reporter (reporter principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-delete authorized-reporters reporter)
    (ok true)
  )
)

(define-public (toggle-contract-pause)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (var-set contract-paused (not (var-get contract-paused)))
    (ok (var-get contract-paused))
  )
)

;; Initialize statistics
(begin
  (map-set severity-statistics SEVERITY-LOW u0)
  (map-set severity-statistics SEVERITY-MEDIUM u0)
  (map-set severity-statistics SEVERITY-HIGH u0)
  (map-set severity-statistics SEVERITY-CRITICAL u0)
  (map-set event-type-statistics EVENT-DELAY u0)
  (map-set event-type-statistics EVENT-ACCIDENT u0)
  (map-set event-type-statistics EVENT-MECHANICAL u0)
  (map-set event-type-statistics EVENT-BEHAVIORAL u0)
  (map-set event-type-statistics EVENT-WEATHER u0)
  (map-set event-type-statistics EVENT-OTHER u0)
  (map-set authorized-reporters CONTRACT-OWNER true)
)

;; title: incident-log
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

