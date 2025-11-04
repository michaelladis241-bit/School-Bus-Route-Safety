;; Route Registry Contract
;; Manages school bus routes with stops, timings, driver ID hash, vehicle ID, and capacity

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-ROUTE-NOT-FOUND (err u101))
(define-constant ERR-ROUTE-EXISTS (err u102))
(define-constant ERR-INVALID-INPUT (err u103))
(define-constant ERR-ROUTE-INACTIVE (err u104))
(define-constant ERR-CAPACITY-EXCEEDED (err u105))

;; Data Variables
(define-data-var route-counter uint u0)
(define-data-var total-routes uint u0)
(define-data-var contract-paused bool false)

;; Data Maps
(define-map routes
  uint ;; route-id
  {
    route-id: uint,
    route-name: (string-ascii 100),
    driver-id-hash: (buff 32),
    vehicle-id: (string-ascii 50),
    capacity: uint,
    current-passengers: uint,
    is-active: bool,
    created-by: principal,
    created-at: uint,
    updated-at: uint
  }
)

(define-map route-stops
  { route-id: uint, stop-index: uint }
  {
    stop-name: (string-ascii 100),
    latitude: int,
    longitude: int,
    scheduled-arrival: uint,
    scheduled-departure: uint,
    stop-order: uint
  }
)

(define-map route-stop-count
  uint ;; route-id
  uint ;; number of stops
)

(define-map driver-routes
  (buff 32) ;; driver-id-hash
  uint ;; route-id
)

(define-map vehicle-routes
  (string-ascii 50) ;; vehicle-id
  uint ;; route-id
)

(define-map authorized-managers
  principal
  bool
)

;; Read-only functions

(define-read-only (get-route (route-id uint))
  (map-get? routes route-id)
)

(define-read-only (get-route-stop (route-id uint) (stop-index uint))
  (map-get? route-stops { route-id: route-id, stop-index: stop-index })
)

(define-read-only (get-stop-count (route-id uint))
  (default-to u0 (map-get? route-stop-count route-id))
)

(define-read-only (get-route-by-driver (driver-id-hash (buff 32)))
  (match (map-get? driver-routes driver-id-hash)
    route-id (map-get? routes route-id)
    none
  )
)

(define-read-only (get-route-by-vehicle (vehicle-id (string-ascii 50)))
  (match (map-get? vehicle-routes vehicle-id)
    route-id (map-get? routes route-id)
    none
  )
)

(define-read-only (get-total-routes)
  (var-get total-routes)
)

(define-read-only (is-authorized-manager (manager principal))
  (or 
    (is-eq manager CONTRACT-OWNER)
    (default-to false (map-get? authorized-managers manager))
  )
)

(define-read-only (is-contract-paused)
  (var-get contract-paused)
)

(define-read-only (get-route-details (route-id uint))
  (match (map-get? routes route-id)
    route (ok route)
    ERR-ROUTE-NOT-FOUND
  )
)

(define-read-only (check-capacity (route-id uint) (additional-passengers uint))
  (match (map-get? routes route-id)
    route 
      (ok (<= (+ (get current-passengers route) additional-passengers) (get capacity route)))
    ERR-ROUTE-NOT-FOUND
  )
)

;; Public functions

(define-public (create-route
  (route-name (string-ascii 100))
  (driver-id-hash (buff 32))
  (vehicle-id (string-ascii 50))
  (capacity uint)
)
  (let
    (
      (new-route-id (+ (var-get route-counter) u1))
    )
    ;; Validate inputs
    (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
    (asserts! (is-authorized-manager tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (> (len route-name) u0) ERR-INVALID-INPUT)
    (asserts! (> (len vehicle-id) u0) ERR-INVALID-INPUT)
    (asserts! (> capacity u0) ERR-INVALID-INPUT)
    
    ;; Create route
    (map-set routes new-route-id {
      route-id: new-route-id,
      route-name: route-name,
      driver-id-hash: driver-id-hash,
      vehicle-id: vehicle-id,
      capacity: capacity,
      current-passengers: u0,
      is-active: true,
      created-by: tx-sender,
      created-at: stacks-block-height,
      updated-at: stacks-block-height
    })
    
    ;; Map driver and vehicle to route
    (map-set driver-routes driver-id-hash new-route-id)
    (map-set vehicle-routes vehicle-id new-route-id)
    (map-set route-stop-count new-route-id u0)
    
    ;; Update counters
    (var-set route-counter new-route-id)
    (var-set total-routes (+ (var-get total-routes) u1))
    
    (ok new-route-id)
  )
)

(define-public (add-route-stop
  (route-id uint)
  (stop-name (string-ascii 100))
  (latitude int)
  (longitude int)
  (scheduled-arrival uint)
  (scheduled-departure uint)
)
  (let
    (
      (route (unwrap! (map-get? routes route-id) ERR-ROUTE-NOT-FOUND))
      (current-stop-count (get-stop-count route-id))
      (new-stop-index current-stop-count)
    )
    ;; Validate
    (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
    (asserts! (is-authorized-manager tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (get is-active route) ERR-ROUTE-INACTIVE)
    (asserts! (> (len stop-name) u0) ERR-INVALID-INPUT)
    
    ;; Add stop
    (map-set route-stops 
      { route-id: route-id, stop-index: new-stop-index }
      {
        stop-name: stop-name,
        latitude: latitude,
        longitude: longitude,
        scheduled-arrival: scheduled-arrival,
        scheduled-departure: scheduled-departure,
        stop-order: new-stop-index
      }
    )
    
    ;; Update stop count
    (map-set route-stop-count route-id (+ current-stop-count u1))
    
    ;; Update route timestamp
    (map-set routes route-id (merge route { updated-at: stacks-block-height }))
    
    (ok new-stop-index)
  )
)

(define-public (update-route-driver
  (route-id uint)
  (new-driver-id-hash (buff 32))
)
  (let
    (
      (route (unwrap! (map-get? routes route-id) ERR-ROUTE-NOT-FOUND))
      (old-driver-hash (get driver-id-hash route))
    )
    ;; Validate
    (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
    (asserts! (is-authorized-manager tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (get is-active route) ERR-ROUTE-INACTIVE)
    
    ;; Update driver mapping
    (map-delete driver-routes old-driver-hash)
    (map-set driver-routes new-driver-id-hash route-id)
    
    ;; Update route
    (map-set routes route-id 
      (merge route {
        driver-id-hash: new-driver-id-hash,
        updated-at: stacks-block-height
      })
    )
    
    (ok true)
  )
)

(define-public (update-passenger-count
  (route-id uint)
  (passenger-count uint)
)
  (let
    (
      (route (unwrap! (map-get? routes route-id) ERR-ROUTE-NOT-FOUND))
    )
    ;; Validate
    (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
    (asserts! (is-authorized-manager tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (get is-active route) ERR-ROUTE-INACTIVE)
    (asserts! (<= passenger-count (get capacity route)) ERR-CAPACITY-EXCEEDED)
    
    ;; Update passenger count
    (map-set routes route-id 
      (merge route {
        current-passengers: passenger-count,
        updated-at: stacks-block-height
      })
    )
    
    (ok true)
  )
)

(define-public (deactivate-route (route-id uint))
  (let
    (
      (route (unwrap! (map-get? routes route-id) ERR-ROUTE-NOT-FOUND))
    )
    ;; Validate
    (asserts! (is-authorized-manager tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (get is-active route) ERR-ROUTE-INACTIVE)
    
    ;; Deactivate
    (map-set routes route-id 
      (merge route {
        is-active: false,
        updated-at: stacks-block-height
      })
    )
    
    (ok true)
  )
)

(define-public (reactivate-route (route-id uint))
  (let
    (
      (route (unwrap! (map-get? routes route-id) ERR-ROUTE-NOT-FOUND))
    )
    ;; Validate
    (asserts! (is-authorized-manager tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (not (get is-active route)) ERR-INVALID-INPUT)
    
    ;; Reactivate
    (map-set routes route-id 
      (merge route {
        is-active: true,
        updated-at: stacks-block-height
      })
    )
    
    (ok true)
  )
)

;; Admin functions

(define-public (add-authorized-manager (manager principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set authorized-managers manager true)
    (ok true)
  )
)

(define-public (remove-authorized-manager (manager principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-delete authorized-managers manager)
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

;; Initialize
(map-set authorized-managers CONTRACT-OWNER true)

;; title: route-registry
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

