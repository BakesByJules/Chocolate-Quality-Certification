;; Chocolate Quality Certification System
;; Certify and verify chocolate quality standards

(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-certified (err u102))
(define-constant err-invalid-score (err u103))
(define-constant err-inspector-not-active (err u104))

(define-map chocolate-certifications
  { batch-id: (string-ascii 50) }
  {
    producer: principal,
    cocoa-percentage: uint,
    quality-score: uint,
    certification-date: uint,
    certifier: principal,
    origin-country: (string-ascii 30),
    is-organic: bool
  }
)

(define-map certified-inspectors
  { inspector: principal }
  { is-active: bool, certification-count: uint }
)

(define-public (add-inspector (inspector principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set certified-inspectors
      { inspector: inspector }
      { is-active: true, certification-count: u0 }
    ))
  )
)

(define-public (certify-chocolate 
  (batch-id (string-ascii 50)) 
  (producer principal) 
  (cocoa-percentage uint) 
  (quality-score uint) 
  (origin-country (string-ascii 30)) 
  (is-organic bool))
  (let ((inspector-data (unwrap! (map-get? certified-inspectors { inspector: tx-sender }) err-not-found)))
    (asserts! (get is-active inspector-data) err-inspector-not-active)
    (asserts! (and (>= quality-score u1) (<= quality-score u100)) err-invalid-score)
    (asserts! (is-none (map-get? chocolate-certifications { batch-id: batch-id })) err-already-certified)

    (map-set chocolate-certifications
      { batch-id: batch-id }
      {
        producer: producer,
        cocoa-percentage: cocoa-percentage,
        quality-score: quality-score,
        certification-date: block-height,
        certifier: tx-sender,
        origin-country: origin-country,
        is-organic: is-organic
      }
    )

    (ok (map-set certified-inspectors
      { inspector: tx-sender }
      (merge inspector-data { certification-count: (+ (get certification-count inspector-data) u1) })
    ))
  )
)

(define-public (revoke-inspector (inspector principal))
  (let ((inspector-data (unwrap! (map-get? certified-inspectors { inspector: inspector }) err-not-found)))
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set certified-inspectors
      { inspector: inspector }
      (merge inspector-data { is-active: false })
    ))
  )
)

(define-read-only (get-certification (batch-id (string-ascii 50)))
  (map-get? chocolate-certifications { batch-id: batch-id })
)

(define-read-only (get-inspector-status (inspector principal))
  (map-get? certified-inspectors { inspector: inspector })
)

(define-read-only (verify-quality (batch-id (string-ascii 50)) (minimum-score uint))
  (match (map-get? chocolate-certifications { batch-id: batch-id })
    certification (>= (get quality-score certification) minimum-score)
    false
  )
)