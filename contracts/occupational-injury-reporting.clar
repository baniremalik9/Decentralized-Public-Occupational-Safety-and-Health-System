;; Occupational Injury Reporting Contract
;; Tracks workplace accidents and identifies safety trends

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-INVALID-INPUT (err u201))
(define-constant ERR-REPORT-NOT-FOUND (err u202))
(define-constant ERR-INVALID-SEVERITY (err u203))

;; Data Variables
(define-data-var next-report-id uint u1)

;; Data Maps
(define-map injury-reports
  { report-id: uint }
  {
    business-name: (string-ascii 100),
    injured-worker: principal,
    injury-description: (string-ascii 500),
    injury-date: uint,
    severity-level: uint,
    body-part: (string-ascii 50),
    cause: (string-ascii 200),
    witness: (optional principal),
    medical-attention: bool,
    days-away: uint,
    status: (string-ascii 20)
  }
)

(define-map business-injury-stats
  { business-name: (string-ascii 100) }
  {
    total-injuries: uint,
    severe-injuries: uint,
    days-lost: uint,
    last-injury-date: uint
  }
)

(define-map injury-trends
  { injury-type: (string-ascii 100) }
  {
    occurrence-count: uint,
    businesses-affected: (list 50 (string-ascii 100))
  }
)

;; Public Functions

;; Report a workplace injury
(define-public (report-injury
  (business-name (string-ascii 100))
  (injured-worker principal)
  (injury-description (string-ascii 500))
  (severity-level uint)
  (body-part (string-ascii 50))
  (cause (string-ascii 200))
  (witness (optional principal))
  (medical-attention bool)
  (days-away uint))
  (let
    (
      (report-id (var-get next-report-id))
    )
    (asserts! (> (len business-name) u0) ERR-INVALID-INPUT)
    (asserts! (> (len injury-description) u0) ERR-INVALID-INPUT)
    (asserts! (and (>= severity-level u1) (<= severity-level u5)) ERR-INVALID-SEVERITY)

    (map-set injury-reports
      { report-id: report-id }
      {
        business-name: business-name,
        injured-worker: injured-worker,
        injury-description: injury-description,
        injury-date: block-height,
        severity-level: severity-level,
        body-part: body-part,
        cause: cause,
        witness: witness,
        medical-attention: medical-attention,
        days-away: days-away,
        status: "reported"
      }
    )

    (update-business-stats business-name severity-level days-away)
    (var-set next-report-id (+ report-id u1))
    (ok report-id)
  )
)

;; Update injury report status
(define-public (update-report-status (report-id uint) (new-status (string-ascii 20)))
  (let
    (
      (report (unwrap! (map-get? injury-reports { report-id: report-id }) ERR-REPORT-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)

    (map-set injury-reports
      { report-id: report-id }
      (merge report { status: new-status })
    )

    (ok true)
  )
)

;; Private Functions

;; Update business injury statistics
(define-private (update-business-stats (business-name (string-ascii 100)) (severity uint) (days-lost uint))
  (let
    (
      (current-stats (default-to
        { total-injuries: u0, severe-injuries: u0, days-lost: u0, last-injury-date: u0 }
        (map-get? business-injury-stats { business-name: business-name })
      ))
    )
    (map-set business-injury-stats
      { business-name: business-name }
      {
        total-injuries: (+ (get total-injuries current-stats) u1),
        severe-injuries: (+ (get severe-injuries current-stats) (if (>= severity u4) u1 u0)),
        days-lost: (+ (get days-lost current-stats) days-lost),
        last-injury-date: block-height
      }
    )
  )
)

;; Read-only Functions

;; Get injury report details
(define-read-only (get-injury-report (report-id uint))
  (map-get? injury-reports { report-id: report-id })
)

;; Get business injury statistics
(define-read-only (get-business-stats (business-name (string-ascii 100)))
  (map-get? business-injury-stats { business-name: business-name })
)

;; Get injury trends
(define-read-only (get-injury-trends (injury-type (string-ascii 100)))
  (map-get? injury-trends { injury-type: injury-type })
)

;; Get next report ID
(define-read-only (get-next-report-id)
  (var-get next-report-id)
)
