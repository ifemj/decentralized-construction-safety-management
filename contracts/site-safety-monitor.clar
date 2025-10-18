;; Site Safety Monitor Smart Contract
;; Monitor construction site safety protocols and compliance, track safety training,
;; manage hazard identification, coordinate safety inspections, and prevent workplace accidents

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u500))
(define-constant ERR_INVALID_WORKER (err u501))
(define-constant ERR_INVALID_SITE (err u502))
(define-constant ERR_INVALID_TRAINING (err u503))
(define-constant ERR_EXPIRED_CERTIFICATION (err u504))
(define-constant ERR_SAFETY_VIOLATION (err u505))
(define-constant ERR_INVALID_INSPECTION (err u506))
(define-constant ERR_HAZARD_UNRESOLVED (err u507))

;; Safety training types
(define-constant TRAINING_OSHA_10 u1)
(define-constant TRAINING_OSHA_30 u2)
(define-constant TRAINING_FIRST_AID u3)
(define-constant TRAINING_EQUIPMENT u4)
(define-constant TRAINING_HAZMAT u5)

;; Risk levels
(define-constant RISK_LOW u1)
(define-constant RISK_MEDIUM u2)
(define-constant RISK_HIGH u3)
(define-constant RISK_CRITICAL u4)

;; Inspection types
(define-constant INSPECTION_DAILY u1)
(define-constant INSPECTION_WEEKLY u2)
(define-constant INSPECTION_MONTHLY u3)
(define-constant INSPECTION_REGULATORY u4)

;; Safety status
(define-constant STATUS_COMPLIANT u1)
(define-constant STATUS_WARNING u2)
(define-constant STATUS_VIOLATION u3)
(define-constant STATUS_SHUTDOWN u4)

;; Data Maps

;; Construction worker registry
(define-map construction-workers
  { worker-id: uint }
  {
    name: (string-ascii 100),
    employee-id: (string-ascii 50),
    trade: (string-ascii 50),
    supervisor-level: uint,
    hire-date: uint,
    safety-certifications: (list 10 uint),
    training-expiration: (list 10 uint),
    safety-violations: uint,
    last-safety-training: uint,
    is-active: bool,
    emergency-contact: (string-ascii 200)
  }
)

;; Construction site registry
(define-map construction-sites
  { site-id: uint }
  {
    name: (string-ascii 100),
    location: (string-ascii 200),
    project-manager: (string-ascii 100),
    safety-officer: uint, ;; Worker ID of safety officer
    site-type: (string-ascii 50),
    start-date: uint,
    estimated-completion: uint,
    active-workers: (list 100 uint),
    current-risk-level: uint,
    safety-violations: uint,
    last-inspection: uint,
    safety-equipment: (list 20 (string-ascii 50))
  }
)

;; Safety training records
(define-map training-records
  { record-id: uint }
  {
    worker-id: uint,
    training-type: uint,
    completion-date: uint,
    expiration-date: uint,
    instructor: (string-ascii 100),
    certification-number: (string-ascii 50),
    training-hours: uint,
    test-score: uint,
    is-valid: bool,
    renewal-required: bool
  }
)

;; Safety inspection records
(define-map safety-inspections
  { inspection-id: uint }
  {
    site-id: uint,
    inspector-id: uint,
    inspection-type: uint,
    inspection-date: uint,
    areas-inspected: (list 20 (string-ascii 50)),
    violations-found: (list 20 uint),
    safety-score: uint,
    corrective-actions: (list 10 (string-ascii 200)),
    follow-up-required: bool,
    next-inspection-due: uint,
    inspector-notes: (string-ascii 500)
  }
)

;; Hazard identification and tracking
(define-map safety-hazards
  { hazard-id: uint }
  {
    site-id: uint,
    reported-by: uint,
    hazard-type: (string-ascii 100),
    location: (string-ascii 200),
    risk-level: uint,
    description: (string-ascii 500),
    date-identified: uint,
    mitigation-measures: (list 10 (string-ascii 200)),
    resolution-date: uint,
    is-resolved: bool,
    assigned-to: uint
  }
)

;; Safety protocol compliance tracking
(define-map protocol-compliance
  { site-id: uint, protocol-type: (string-ascii 100) }
  {
    compliance-percentage: uint,
    last-assessment: uint,
    violations-count: uint,
    improvement-actions: (list 10 (string-ascii 200)),
    responsible-person: uint,
    next-review-date: uint,
    regulatory-standard: (string-ascii 100)
  }
)

;; PPE (Personal Protective Equipment) tracking
(define-map ppe-compliance
  { worker-id: uint, date: uint }
  {
    helmet-compliant: bool,
    safety-vest-compliant: bool,
    boots-compliant: bool,
    gloves-compliant: bool,
    eye-protection-compliant: bool,
    respiratory-protection: bool,
    fall-protection: bool,
    overall-compliance: uint,
    checked-by: uint,
    notes: (string-ascii 300)
  }
)

;; Safety performance metrics
(define-map safety-metrics
  { site-id: uint, period: uint }
  {
    total-worker-hours: uint,
    incident-count: uint,
    near-miss-count: uint,
    safety-training-hours: uint,
    compliance-rate: uint,
    lost-time-injuries: uint,
    safety-meetings: uint,
    hazard-reports: uint,
    corrective-actions-completed: uint
  }
)

;; Global system variables
(define-data-var next-worker-id uint u1)
(define-data-var next-site-id uint u1)
(define-data-var next-training-record-id uint u1)
(define-data-var next-inspection-id uint u1)
(define-data-var next-hazard-id uint u1)
(define-data-var training-renewal-days uint u365) ;; Annual renewal
(define-data-var critical-incident-threshold uint u5)
(define-data-var system-safety-active bool true)

;; Private Functions

;; Check if worker certification is valid and not expired
(define-private (check-certification-valid (worker-id uint) (training-type uint))
  (match (map-get? construction-workers { worker-id: worker-id })
    worker-data
    (let (
      (certifications (get safety-certifications worker-data))
      (expirations (get training-expiration worker-data))
    )
      (and
        (is-some (index-of? certifications training-type))
        (match (index-of? certifications training-type)
          cert-index
          (match (element-at? expirations cert-index)
            expiration-date (> expiration-date stacks-block-height)
            false
          )
          false
        )
      )
    )
    false
  )
)

;; Calculate safety compliance score
(define-private (calculate-safety-score (violations-found (list 20 uint)) (total-checkpoints uint))
  (let (
    (violation-count (len violations-found))
    (compliance-percentage (if (> total-checkpoints u0)
                           (/ (* (- total-checkpoints violation-count) u100) total-checkpoints)
                           u0))
  )
    (if (> compliance-percentage u100) u100 compliance-percentage)
  )
)

;; Determine risk level based on hazard type and conditions
(define-private (assess-risk-level (hazard-type (string-ascii 100)) (site-conditions uint))
  (if (or (is-eq hazard-type "fall-hazard") 
          (is-eq hazard-type "electrical-hazard")
          (is-eq hazard-type "confined-space"))
    RISK_CRITICAL
    (if (> site-conditions u3)
      RISK_HIGH
      (if (> site-conditions u2)
        RISK_MEDIUM
        RISK_LOW
      )
    )
  )
)

;; Check if safety training is due for renewal
(define-private (training-renewal-due (completion-date uint) (training-type uint))
  (let (
    (renewal-period (if (is-eq training-type TRAINING_FIRST_AID) u730 (var-get training-renewal-days))) ;; 2 years for first aid
    (renewal-due-date (+ completion-date renewal-period))
  )
    (<= renewal-due-date stacks-block-height)
  )
)

;; Validate PPE compliance requirements
(define-private (validate-ppe-requirements (worker-trade (string-ascii 50)))
  (if (is-eq worker-trade "electrical")
    true ;; Requires all PPE
    (if (is-eq worker-trade "roofing")
      true ;; Requires fall protection
      (if (is-eq worker-trade "welding")
        true ;; Requires eye/respiratory protection
        false ;; Standard PPE requirements
      )
    )
  )
)

;; Public Functions

;; Register construction worker
(define-public (register-construction-worker
    (name (string-ascii 100))
    (employee-id (string-ascii 50))
    (trade (string-ascii 50))
    (supervisor-level uint)
    (emergency-contact (string-ascii 200))
  )
  (let (
    (worker-id (var-get next-worker-id))
  )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (<= supervisor-level u5) ERR_INVALID_WORKER)
    
    (map-set construction-workers
      { worker-id: worker-id }
      {
        name: name,
        employee-id: employee-id,
        trade: trade,
        supervisor-level: supervisor-level,
        hire-date: stacks-block-height,
        safety-certifications: (list),
        training-expiration: (list),
        safety-violations: u0,
        last-safety-training: u0,
        is-active: true,
        emergency-contact: emergency-contact
      }
    )
    
    (var-set next-worker-id (+ worker-id u1))
    (ok worker-id)
  )
)

;; Register construction site
(define-public (register-construction-site
    (name (string-ascii 100))
    (location (string-ascii 200))
    (project-manager (string-ascii 100))
    (safety-officer-id uint)
    (site-type (string-ascii 50))
    (estimated-completion uint)
    (safety-equipment (list 20 (string-ascii 50)))
  )
  (let (
    (site-id (var-get next-site-id))
  )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (is-some (map-get? construction-workers { worker-id: safety-officer-id })) ERR_INVALID_WORKER)
    (asserts! (> estimated-completion stacks-block-height) ERR_INVALID_SITE)
    
    (map-set construction-sites
      { site-id: site-id }
      {
        name: name,
        location: location,
        project-manager: project-manager,
        safety-officer: safety-officer-id,
        site-type: site-type,
        start-date: stacks-block-height,
        estimated-completion: estimated-completion,
        active-workers: (list),
        current-risk-level: RISK_MEDIUM,
        safety-violations: u0,
        last-inspection: u0,
        safety-equipment: safety-equipment
      }
    )
    
    (var-set next-site-id (+ site-id u1))
    (ok site-id)
  )
)

;; Record safety training completion
(define-public (record-safety-training
    (worker-id uint)
    (training-type uint)
    (instructor (string-ascii 100))
    (certification-number (string-ascii 50))
    (training-hours uint)
    (test-score uint)
  )
  (let (
    (record-id (var-get next-training-record-id))
    (completion-date stacks-block-height)
    (expiration-date (+ completion-date (var-get training-renewal-days)))
    (worker-data (unwrap! (map-get? construction-workers { worker-id: worker-id }) ERR_INVALID_WORKER))
  )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (<= training-type u5) ERR_INVALID_TRAINING)
    (asserts! (>= test-score u70) ERR_INVALID_TRAINING) ;; Minimum 70% passing score
    
    ;; Create training record
    (map-set training-records
      { record-id: record-id }
      {
        worker-id: worker-id,
        training-type: training-type,
        completion-date: completion-date,
        expiration-date: expiration-date,
        instructor: instructor,
        certification-number: certification-number,
        training-hours: training-hours,
        test-score: test-score,
        is-valid: true,
        renewal-required: false
      }
    )
    
    ;; Update worker's certifications
    (map-set construction-workers
      { worker-id: worker-id }
      (merge worker-data
        {
          safety-certifications: (unwrap-panic (as-max-len? (append (get safety-certifications worker-data) training-type) u10)),
          training-expiration: (unwrap-panic (as-max-len? (append (get training-expiration worker-data) expiration-date) u10)),
          last-safety-training: completion-date
        }
      )
    )
    
    (var-set next-training-record-id (+ record-id u1))
    (ok record-id)
  )
)

;; Conduct safety inspection
(define-public (conduct-safety-inspection
    (site-id uint)
    (inspector-id uint)
    (inspection-type uint)
    (areas-inspected (list 20 (string-ascii 50)))
    (violations-found (list 20 uint))
    (corrective-actions (list 10 (string-ascii 200)))
    (inspector-notes (string-ascii 500))
  )
  (let (
    (inspection-id (var-get next-inspection-id))
    (total-areas (len areas-inspected))
    (safety-score (calculate-safety-score violations-found total-areas))
    (follow-up-required (> (len violations-found) u0))
    (next-inspection (+ stacks-block-height u2016)) ;; Approximately 2 weeks
    (site-data (unwrap! (map-get? construction-sites { site-id: site-id }) ERR_INVALID_SITE))
  )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (<= inspection-type u4) ERR_INVALID_INSPECTION)
    (asserts! (is-some (map-get? construction-workers { worker-id: inspector-id })) ERR_INVALID_WORKER)
    
    ;; Create inspection record
    (map-set safety-inspections
      { inspection-id: inspection-id }
      {
        site-id: site-id,
        inspector-id: inspector-id,
        inspection-type: inspection-type,
        inspection-date: stacks-block-height,
        areas-inspected: areas-inspected,
        violations-found: violations-found,
        safety-score: safety-score,
        corrective-actions: corrective-actions,
        follow-up-required: follow-up-required,
        next-inspection-due: next-inspection,
        inspector-notes: inspector-notes
      }
    )
    
    ;; Update site safety information
    (map-set construction-sites
      { site-id: site-id }
      (merge site-data
        {
          last-inspection: stacks-block-height,
          safety-violations: (+ (get safety-violations site-data) (len violations-found)),
          current-risk-level: (if (< safety-score u70) RISK_HIGH 
                              (if (< safety-score u85) RISK_MEDIUM RISK_LOW))
        }
      )
    )
    
    (var-set next-inspection-id (+ inspection-id u1))
    (ok inspection-id)
  )
)

;; Report safety hazard
(define-public (report-safety-hazard
    (site-id uint)
    (reporter-id uint)
    (hazard-type (string-ascii 100))
    (location (string-ascii 200))
    (description (string-ascii 500))
    (mitigation-measures (list 10 (string-ascii 200)))
  )
  (let (
    (hazard-id (var-get next-hazard-id))
    (risk-level (assess-risk-level hazard-type u3)) ;; Default site condition
  )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (is-some (map-get? construction-sites { site-id: site-id })) ERR_INVALID_SITE)
    (asserts! (is-some (map-get? construction-workers { worker-id: reporter-id })) ERR_INVALID_WORKER)
    
    (map-set safety-hazards
      { hazard-id: hazard-id }
      {
        site-id: site-id,
        reported-by: reporter-id,
        hazard-type: hazard-type,
        location: location,
        risk-level: risk-level,
        description: description,
        date-identified: stacks-block-height,
        mitigation-measures: mitigation-measures,
        resolution-date: u0,
        is-resolved: false,
        assigned-to: u0
      }
    )
    
    (var-set next-hazard-id (+ hazard-id u1))
    (ok hazard-id)
  )
)

;; Record PPE compliance check
(define-public (record-ppe-compliance
    (worker-id uint)
    (helmet-compliant bool)
    (safety-vest-compliant bool)
    (boots-compliant bool)
    (gloves-compliant bool)
    (eye-protection-compliant bool)
    (checked-by uint)
    (notes (string-ascii 300))
  )
  (let (
    (compliance-items (list helmet-compliant safety-vest-compliant boots-compliant 
                           gloves-compliant eye-protection-compliant))
    (compliant-count (+ (if helmet-compliant u1 u0)
                        (if safety-vest-compliant u1 u0)
                        (if boots-compliant u1 u0)
                        (if gloves-compliant u1 u0)
                        (if eye-protection-compliant u1 u0)))
    (overall-compliance (/ (* compliant-count u100) u5))
  )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (is-some (map-get? construction-workers { worker-id: worker-id })) ERR_INVALID_WORKER)
    
    (map-set ppe-compliance
      { worker-id: worker-id, date: stacks-block-height }
      {
        helmet-compliant: helmet-compliant,
        safety-vest-compliant: safety-vest-compliant,
        boots-compliant: boots-compliant,
        gloves-compliant: gloves-compliant,
        eye-protection-compliant: eye-protection-compliant,
        respiratory-protection: false,
        fall-protection: false,
        overall-compliance: overall-compliance,
        checked-by: checked-by,
        notes: notes
      }
    )
    
    (ok overall-compliance)
  )
)

;; Update safety metrics for a site
(define-public (update-safety-metrics
    (site-id uint)
    (period uint)
    (total-worker-hours uint)
    (incident-count uint)
    (near-miss-count uint)
    (safety-training-hours uint)
    (safety-meetings uint)
  )
  (let (
    (compliance-rate (if (> total-worker-hours u0)
                       (/ (* (- total-worker-hours incident-count) u100) total-worker-hours)
                       u0))
  )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (is-some (map-get? construction-sites { site-id: site-id })) ERR_INVALID_SITE)
    
    (map-set safety-metrics
      { site-id: site-id, period: period }
      {
        total-worker-hours: total-worker-hours,
        incident-count: incident-count,
        near-miss-count: near-miss-count,
        safety-training-hours: safety-training-hours,
        compliance-rate: compliance-rate,
        lost-time-injuries: u0, ;; To be updated separately
        safety-meetings: safety-meetings,
        hazard-reports: u0, ;; To be calculated from hazard records
        corrective-actions-completed: u0 ;; To be tracked separately
      }
    )
    
    (ok compliance-rate)
  )
)

;; Read-only functions

(define-read-only (get-worker-info (worker-id uint))
  (map-get? construction-workers { worker-id: worker-id })
)

(define-read-only (get-site-info (site-id uint))
  (map-get? construction-sites { site-id: site-id })
)

(define-read-only (get-training-record (record-id uint))
  (map-get? training-records { record-id: record-id })
)

(define-read-only (get-inspection-record (inspection-id uint))
  (map-get? safety-inspections { inspection-id: inspection-id })
)

(define-read-only (get-hazard-info (hazard-id uint))
  (map-get? safety-hazards { hazard-id: hazard-id })
)

(define-read-only (get-ppe-compliance (worker-id uint) (date uint))
  (map-get? ppe-compliance { worker-id: worker-id, date: date })
)

(define-read-only (get-safety-metrics (site-id uint) (period uint))
  (map-get? safety-metrics { site-id: site-id, period: period })
)

(define-read-only (get-system-stats)
  {
    next-worker-id: (var-get next-worker-id),
    next-site-id: (var-get next-site-id),
    next-training-record-id: (var-get next-training-record-id),
    next-inspection-id: (var-get next-inspection-id),
    next-hazard-id: (var-get next-hazard-id),
    training-renewal-days: (var-get training-renewal-days),
    system-safety-active: (var-get system-safety-active)
  }
)
