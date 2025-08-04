;; Property Ownership Verification Contract
;; Provides secure and transparent record of property ownership

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-PROPERTY-NOT-FOUND (err u101))
(define-constant ERR-INVALID-OWNER (err u102))
(define-constant ERR-INVALID-INPUT (err u105))

;; Data Variables
(define-data-var next-property-id uint u1)

;; Data Maps
(define-map properties
  { property-id: uint }
  {
    owner: principal,
    address: (string-ascii 200),
    property-type: (string-ascii 50),
    registration-date: uint,
    property-value: uint,
    status: (string-ascii 20)
  }
)

(define-map property-history
  { property-id: uint, entry-id: uint }
  {
    previous-owner: (optional principal),
    new-owner: principal,
    change-date: uint,
    change-type: (string-ascii 50)
  }
)

(define-map owner-properties
  { owner: principal }
  { property-ids: (list 100 uint) }
)

;; Private Functions
(define-private (is-valid-property-type (property-type (string-ascii 50)))
  (or
    (is-eq property-type "residential")
    (is-eq property-type "commercial")
    (is-eq property-type "industrial")
    (is-eq property-type "agricultural")
    (is-eq property-type "vacant-land")
  )
)

(define-private (add-to-owner-properties (owner principal) (property-id uint))
  (let ((current-properties (default-to { property-ids: (list) }
                                       (map-get? owner-properties { owner: owner }))))
    (map-set owner-properties
      { owner: owner }
      { property-ids: (unwrap! (as-max-len?
                                 (append (get property-ids current-properties) property-id)
                                 u100)
                               false) }
    )
  )
)

(define-private (record-ownership-change (property-id uint) (previous-owner (optional principal)) (new-owner principal) (change-type (string-ascii 50)))
  (let ((entry-id (+ (* property-id u1000) (len (get property-ids (default-to { property-ids: (list) }
                                                                                (map-get? owner-properties { owner: new-owner })))))))
    (map-set property-history
      { property-id: property-id, entry-id: entry-id }
      {
        previous-owner: previous-owner,
        new-owner: new-owner,
        change-date: block-height,
        change-type: change-type
      }
    )
  )
)

;; Public Functions
(define-public (register-property (address (string-ascii 200)) (property-type (string-ascii 50)) (property-value uint))
  (let ((property-id (var-get next-property-id)))
    (asserts! (> (len address) u0) ERR-INVALID-INPUT)
    (asserts! (is-valid-property-type property-type) ERR-INVALID-INPUT)
    (asserts! (> property-value u0) ERR-INVALID-INPUT)

    (map-set properties
      { property-id: property-id }
      {
        owner: tx-sender,
        address: address,
        property-type: property-type,
        registration-date: block-height,
        property-value: property-value,
        status: "active"
      }
    )

    (add-to-owner-properties tx-sender property-id)
    (record-ownership-change property-id none tx-sender "registration")
    (var-set next-property-id (+ property-id u1))

    (ok property-id)
  )
)

(define-public (transfer-ownership (property-id uint) (new-owner principal))
  (let ((property (unwrap! (map-get? properties { property-id: property-id }) ERR-PROPERTY-NOT-FOUND)))
    (asserts! (is-eq (get owner property) tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (not (is-eq tx-sender new-owner)) ERR-INVALID-INPUT)

    (map-set properties
      { property-id: property-id }
      (merge property { owner: new-owner })
    )

    (add-to-owner-properties new-owner property-id)
    (record-ownership-change property-id (some tx-sender) new-owner "transfer")

    (ok true)
  )
)

(define-public (update-property-value (property-id uint) (new-value uint))
  (let ((property (unwrap! (map-get? properties { property-id: property-id }) ERR-PROPERTY-NOT-FOUND)))
    (asserts! (is-eq (get owner property) tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (> new-value u0) ERR-INVALID-INPUT)

    (map-set properties
      { property-id: property-id }
      (merge property { property-value: new-value })
    )

    (ok true)
  )
)

(define-public (update-property-status (property-id uint) (new-status (string-ascii 20)))
  (let ((property (unwrap! (map-get? properties { property-id: property-id }) ERR-PROPERTY-NOT-FOUND)))
    (asserts! (is-eq (get owner property) tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (> (len new-status) u0) ERR-INVALID-INPUT)

    (map-set properties
      { property-id: property-id }
      (merge property { status: new-status })
    )

    (ok true)
  )
)

;; Read-only Functions
(define-read-only (get-property (property-id uint))
  (map-get? properties { property-id: property-id })
)

(define-read-only (get-property-owner (property-id uint))
  (match (map-get? properties { property-id: property-id })
    property (some (get owner property))
    none
  )
)

(define-read-only (verify-ownership (property-id uint) (claimed-owner principal))
  (match (get-property-owner property-id)
    owner (is-eq owner claimed-owner)
    false
  )
)

(define-read-only (get-owner-properties (owner principal))
  (map-get? owner-properties { owner: owner })
)

(define-read-only (get-property-history (property-id uint) (entry-id uint))
  (map-get? property-history { property-id: property-id, entry-id: entry-id })
)

(define-read-only (get-next-property-id)
  (var-get next-property-id)
)

(define-read-only (is-property-active (property-id uint))
  (match (map-get? properties { property-id: property-id })
    property (is-eq (get status property) "active")
    false
  )
)
