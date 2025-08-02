;; Chocolate Quality Certification System
;; Certify and verify chocolate quality standards

(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-certified (err u102))
(define-constant err-invalid-score (err u103))
(define-constant err-inspector-not-active (err u104))
(define-constant err-invalid-input (err u105))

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
  (let ((validated-inspector inspector))
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (is-eq validated-inspector contract-owner)) err-invalid-input)
    (ok (map-set certified-inspectors
      { inspector: validated-inspector }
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
  (let (
    (validated-batch-id batch-id)
    (validated-producer producer)
    (validated-cocoa-percentage cocoa-percentage)
    (validated-quality-score quality-score)
    (validated-origin-country origin-country)
    (validated-is-organic is-organic)
    (inspector-data (unwrap! (map-get? certified-inspectors { inspector: tx-sender }) err-not-found))
  )
    ;; Validate inspector
    (asserts! (get is-active inspector-data) err-inspector-not-active)

    ;; Validate inputs
    (asserts! (> (len validated-batch-id) u0) err-invalid-input)
    (asserts! (not (is-eq validated-producer tx-sender)) err-invalid-input)
    (asserts! (<= validated-cocoa-percentage u100) err-invalid-input)
    (asserts! (and (>= validated-quality-score u1) (<= validated-quality-score u100)) err-invalid-score)
    (asserts! (> (len validated-origin-country) u0) err-invalid-input)
    (asserts! (or (is-eq validated-is-organic true) (is-eq validated-is-organic false)) err-invalid-input)
    (asserts! (is-none (map-get? chocolate-certifications { batch-id: validated-batch-id })) err-already-certified)

    (map-set chocolate-certifications
      { batch-id: validated-batch-id }
      {
        producer: validated-producer,
        cocoa-percentage: validated-cocoa-percentage,
        quality-score: validated-quality-score,
        certification-date: block-height,
        certifier: tx-sender,
        origin-country: validated-origin-country,
        is-organic: validated-is-organic
      }
    )

    (ok (map-set certified-inspectors
      { inspector: tx-sender }
      (merge inspector-data { certification-count: (+ (get certification-count inspector-data) u1) })
    ))
  )
)

(define-public (revoke-inspector (inspector principal))
  (let (
    (validated-inspector inspector)
    (inspector-data (unwrap! (map-get? certified-inspectors { inspector: validated-inspector }) err-not-found))
  )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (is-eq validated-inspector contract-owner)) err-invalid-input)
    (ok (map-set certified-inspectors
      { inspector: validated-inspector }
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