;; Hazardous Material Handling Oversight Contract
;; Monitors businesses that use dangerous chemicals or materials

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u400))
(define-constant ERR-INVALID-INPUT (err u401))
(define-constant ERR-PERMIT-NOT-FOUND (err u402))
(define-constant ERR-BUSINESS-NOT-REGISTERED (err u403))
(define-constant ERR-INVALID-HAZARD-LEVEL (err u404))

;; Data Variables
(define-data-var next-permit-id uint u1)
(define-data-var next-incident-id uint u1)

;; Data Maps
(define-map hazmat-permits
  { permit-id: uint }
  {
    business-name: (string-ascii 100),
    business-owner: principal,
    material-type: (string-ascii 100),
    hazard-level: uint,
    quantity-limit: uint,
    issue-date: uint,
    expiration-date: uint,
    status: (string-ascii 20)
  }
)

(define-map registered-businesses
  { business-name: (string-ascii 100) }
  {
    owner: principal,
    location: (string-ascii 200),
    registration-date: uint,
    permit-ids: (list 50 uint),
    compliance-score: uint,
    active: bool
  }
)

(define-map hazmat-incidents
  { incident-id: uint }
  {
    business-name: (string-ascii 100),
    material-involved: (string-ascii 100),
    incident-type: (string-ascii 100),
    severity: uint,
    incident-date: uint,
    description: (string-ascii 500),
    resolved: bool
  }
)

(define-map material-inventory
  { business-name: (string-ascii 100), material-type: (string-ascii 100) }
  {
    current-quantity: uint,
    max-allowed: uint,
    last-updated: uint,
    storage-location: (string-ascii 200)
  }
)

;; Public Functions

;; Register business for hazmat handling
(define-public (register-business
  (business-name (string-ascii 100))
  (location (string-ascii 200)))
  (begin
    (asserts! (> (len business-name) u0) ERR-INVALID-INPUT)
    (asserts! (> (len location) u0) ERR-INVALID-INPUT)

    (map-set registered-businesses
      { business-name: business-name }
      {
        owner: tx-sender,
        location: location,
        registration-date: block-height,
        permit-ids: (list),
        compliance-score: u100,
        active: true
      }
    )

    (ok true)
  )
)

;; Issue hazmat permit
(define-public (issue-permit
  (business-name (string-ascii 100))
  (material-type (string-ascii 100))
  (hazard-level uint)
  (quantity-limit uint)
  (expiration-date uint))
  (let
    (
      (permit-id (var-get next-permit-id))
      (business (unwrap! (map-get? registered-businesses { business-name: business-name }) ERR-BUSINESS-NOT-REGISTERED))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (and (>= hazard-level u1) (<= hazard-level u4)) ERR-INVALID-HAZARD-LEVEL)
    (asserts! (> quantity-limit u0) ERR-INVALID-INPUT)
    (asserts! (> expiration-date block-height) ERR-INVALID-INPUT)

    (map-set hazmat-permits
      { permit-id: permit-id }
      {
        business-name: business-name,
        business-owner: (get owner business),
        material-type: material-type,
        hazard-level: hazard-level,
        quantity-limit: quantity-limit,
        issue-date: block-height,
        expiration-date: expiration-date,
        status: "active"
      }
    )

    (var-set next-permit-id (+ permit-id u1))
    (ok permit-id)
  )
)

;; Report hazmat incident
(define-public (report-incident
  (business-name (string-ascii 100))
  (material-involved (string-ascii 100))
  (incident-type (string-ascii 100))
  (severity uint)
  (description (string-ascii 500)))
  (let
    (
      (incident-id (var-get next-incident-id))
    )
    (asserts! (is-some (map-get? registered-businesses { business-name: business-name })) ERR-BUSINESS-NOT-REGISTERED)
    (asserts! (and (>= severity u1) (<= severity u5)) ERR-INVALID-INPUT)
    (asserts! (> (len description) u0) ERR-INVALID-INPUT)

    (map-set hazmat-incidents
      { incident-id: incident-id }
      {
        business-name: business-name,
        material-involved: material-involved,
        incident-type: incident-type,
        severity: severity,
        incident-date: block-height,
        description: description,
        resolved: false
      }
    )

    (var-set next-incident-id (+ incident-id u1))
    (ok incident-id)
  )
)

;; Update material inventory
(define-public (update-inventory
  (business-name (string-ascii 100))
  (material-type (string-ascii 100))
  (current-quantity uint)
  (storage-location (string-ascii 200)))
  (let
    (
      (business (unwrap! (map-get? registered-businesses { business-name: business-name }) ERR-BUSINESS-NOT-REGISTERED))
    )
    (asserts! (is-eq tx-sender (get owner business)) ERR-NOT-AUTHORIZED)

    (map-set material-inventory
      { business-name: business-name, material-type: material-type }
      {
        current-quantity: current-quantity,
        max-allowed: u0,
        last-updated: block-height,
        storage-location: storage-location
      }
    )

    (ok true)
  )
)

;; Revoke permit
(define-public (revoke-permit (permit-id uint))
  (let
    (
      (permit (unwrap! (map-get? hazmat-permits { permit-id: permit-id }) ERR-PERMIT-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)

    (map-set hazmat-permits
      { permit-id: permit-id }
      (merge permit { status: "revoked" })
    )

    (ok true)
  )
)

;; Read-only Functions

;; Get permit details
(define-read-only (get-permit (permit-id uint))
  (map-get? hazmat-permits { permit-id: permit-id })
)

;; Get business registration
(define-read-only (get-business-registration (business-name (string-ascii 100)))
  (map-get? registered-businesses { business-name: business-name })
)

;; Get incident details
(define-read-only (get-incident (incident-id uint))
  (map-get? hazmat-incidents { incident-id: incident-id })
)

;; Get material inventory
(define-read-only (get-inventory (business-name (string-ascii 100)) (material-type (string-ascii 100)))
  (map-get? material-inventory { business-name: business-name, material-type: material-type })
)

;; Verify permit validity
(define-read-only (verify-permit (permit-id uint))
  (match (map-get? hazmat-permits { permit-id: permit-id })
    permit (and
      (is-eq (get status permit) "active")
      (> (get expiration-date permit) block-height)
    )
    false
  )
)

;; Get next permit ID
(define-read-only (get-next-permit-id)
  (var-get next-permit-id)
)

;; Get next incident ID
(define-read-only (get-next-incident-id)
  (var-get next-incident-id)
)
