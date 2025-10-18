;; Incident Response Coordinator Smart Contract
;; Coordinate emergency response procedures, manage incident reporting,
;; track response team deployment, handle evacuation procedures, and ensure regulatory compliance

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u600))
(define-constant ERR_INVALID_INCIDENT (err u601))
(define-constant ERR_INVALID_RESPONDER (err u602))
(define-constant ERR_INVALID_SEVERITY (err u603))
(define-constant ERR_INCIDENT_CLOSED (err u604))
(define-constant ERR_INVALID_EQUIPMENT (err u605))
(define-constant ERR_INVALID_EVACUATION (err u606))
(define-constant ERR_INSUFFICIENT_RESOURCES (err u607))

;; Incident severity levels
(define-constant SEVERITY_MINOR u1)
(define-constant SEVERITY_MODERATE u2)
(define-constant SEVERITY_MAJOR u3)
(define-constant SEVERITY_CRITICAL u4)
(define-constant SEVERITY_CATASTROPHIC u5)

;; Incident types
(define-constant INCIDENT_INJURY u1)
(define-constant INCIDENT_FIRE u2)
(define-constant INCIDENT_STRUCTURAL u3)
(define-constant INCIDENT_CHEMICAL u4)
(define-constant INCIDENT_ELECTRICAL u5)
(define-constant INCIDENT_EQUIPMENT u6)
(define-constant INCIDENT_ENVIRONMENTAL u7)

;; Response status
(define-constant STATUS_REPORTED u1)
(define-constant STATUS_RESPONDING u2)
(define-constant STATUS_ON_SCENE u3)
(define-constant STATUS_CONTAINED u4)
(define-constant STATUS_RESOLVED u5)
(define-constant STATUS_UNDER_INVESTIGATION u6)

;; Responder types
(define-constant RESPONDER_FIRST_AID u1)
(define-constant RESPONDER_FIRE_SAFETY u2)
(define-constant RESPONDER_HAZMAT u3)
(define-constant RESPONDER_EVACUATION u4)
(define-constant RESPONDER_SUPERVISOR u5)
(define-constant RESPONDER_EXTERNAL_EMS u6)
(define-constant RESPONDER_EXTERNAL_FIRE u7)
(define-constant RESPONDER_EXTERNAL_POLICE u8)

;; Evacuation zones
(define-constant ZONE_IMMEDIATE u1)
(define-constant ZONE_ADJACENT u2)
(define-constant ZONE_PRECAUTIONARY u3)
(define-constant ZONE_SITE_WIDE u4)

;; Data Maps

;; Emergency response team registry
(define-map emergency-responders
  { responder-id: uint }
  {
    name: (string-ascii 100),
    employee-id: (string-ascii 50),
    responder-type: uint,
    certification-level: uint,
    specializations: (list 10 uint),
    contact-info: (string-ascii 200),
    availability-status: bool,
    response-time-avg: uint,
    incidents-handled: uint,
    certification-expiry: uint,
    equipment-assigned: (list 20 (string-ascii 50)),
    training-completion: uint
  }
)

;; Incident tracking and management
(define-map safety-incidents
  { incident-id: uint }
  {
    site-id: uint,
    incident-type: uint,
    severity-level: uint,
    reported-by: uint,
    report-timestamp: uint,
    location: (string-ascii 300),
    description: (string-ascii 1000),
    injuries-reported: uint,
    people-affected: uint,
    immediate-actions: (list 10 (string-ascii 200)),
    response-status: uint,
    estimated-resolution: uint,
    actual-resolution: uint,
    investigation-required: bool,
    regulatory-notification: bool
  }
)

;; Response team deployment tracking
(define-map response-deployments
  { deployment-id: uint }
  {
    incident-id: uint,
    responder-id: uint,
    deployment-time: uint,
    arrival-time: uint,
    response-duration: uint,
    actions-taken: (list 15 (string-ascii 200)),
    equipment-used: (list 10 (string-ascii 100)),
    effectiveness-rating: uint,
    follow-up-required: bool,
    completion-notes: (string-ascii 500)
  }
)

;; Emergency equipment inventory and status
(define-map emergency-equipment
  { equipment-id: uint }
  {
    equipment-name: (string-ascii 100),
    equipment-type: (string-ascii 50),
    location: (string-ascii 200),
    assigned-responder: uint,
    operational-status: bool,
    last-maintenance: uint,
    next-maintenance-due: uint,
    usage-count: uint,
    replacement-date: uint,
    certification-required: bool,
    inspection-notes: (string-ascii 300)
  }
)

;; Evacuation procedures and tracking
(define-map evacuation-procedures
  { procedure-id: uint }
  {
    incident-id: uint,
    evacuation-zone: uint,
    initiation-time: uint,
    completion-time: uint,
    people-evacuated: uint,
    evacuation-routes: (list 10 (string-ascii 100)),
    assembly-points: (list 5 (string-ascii 200)),
    coordination-officer: uint,
    external-assistance: bool,
    complications-encountered: (list 5 (string-ascii 300)),
    effectiveness-score: uint
  }
)

;; Incident communication and notifications
(define-map incident-communications
  { communication-id: uint }
  {
    incident-id: uint,
    recipient-type: (string-ascii 50),
    recipient-contact: (string-ascii 200),
    message-content: (string-ascii 500),
    send-timestamp: uint,
    delivery-confirmed: bool,
    response-received: bool,
    priority-level: uint,
    communication-method: (string-ascii 50)
  }
)

;; Regulatory compliance tracking
(define-map regulatory-compliance
  { incident-id: uint, regulation-type: (string-ascii 100) }
  {
    notification-required: bool,
    notification-deadline: uint,
    notification-sent: bool,
    report-required: bool,
    report-deadline: uint,
    report-submitted: bool,
    regulatory-body: (string-ascii 100),
    compliance-officer: uint,
    documentation-complete: bool
  }
)

;; Post-incident analysis and lessons learned
(define-map incident-analysis
  { analysis-id: uint }
  {
    incident-id: uint,
    analyst-id: uint,
    analysis-date: uint,
    root-cause-analysis: (string-ascii 1000),
    contributing-factors: (list 10 (string-ascii 200)),
    response-effectiveness: uint,
    improvement-recommendations: (list 15 (string-ascii 300)),
    preventive-measures: (list 10 (string-ascii 300)),
    training-needs-identified: (list 5 (string-ascii 200)),
    policy-changes-required: bool
  }
)

;; Resource utilization tracking
(define-map resource-utilization
  { incident-id: uint }
  {
    total-responders-deployed: uint,
    total-response-time: uint,
    equipment-resources-used: uint,
    external-resources-called: uint,
    estimated-cost: uint,
    resource-efficiency: uint,
    backup-resources-available: uint,
    resource-gaps-identified: (list 10 (string-ascii 200))
  }
)

;; Global system variables
(define-data-var next-responder-id uint u1)
(define-data-var next-incident-id uint u1)
(define-data-var next-deployment-id uint u1)
(define-data-var next-equipment-id uint u1)
(define-data-var next-procedure-id uint u1)
(define-data-var next-communication-id uint u1)
(define-data-var next-analysis-id uint u1)
(define-data-var emergency-response-active bool true)
(define-data-var max-response-time uint u900) ;; 15 minutes in seconds
(define-data-var critical-incident-threshold uint u3)

;; Private Functions

;; Calculate incident severity based on multiple factors
(define-private (calculate-incident-severity (incident-type uint) (injuries uint) (people-affected uint))
  (let (
    (base-severity (if (is-eq incident-type INCIDENT_FIRE)
                     SEVERITY_MAJOR
                     (if (is-eq incident-type INCIDENT_CHEMICAL)
                       SEVERITY_MAJOR
                       (if (is-eq incident-type INCIDENT_STRUCTURAL)
                         SEVERITY_CRITICAL
                         (if (is-eq incident-type INCIDENT_ELECTRICAL)
                           SEVERITY_MODERATE
                           SEVERITY_MINOR)))))
    (injury-modifier (if (> injuries u0) u1 u0))
    (scale-modifier (if (> people-affected u10) u1 u0))
  )
    (+ base-severity injury-modifier scale-modifier)
  )
)

;; Determine required responder types based on incident
(define-private (determine-responder-requirements (incident-type uint) (severity uint))
  (if (is-eq incident-type INCIDENT_FIRE)
    (list RESPONDER_FIRE_SAFETY RESPONDER_EVACUATION RESPONDER_EXTERNAL_FIRE)
    (if (is-eq incident-type INCIDENT_CHEMICAL)
      (list RESPONDER_HAZMAT RESPONDER_FIRST_AID RESPONDER_EVACUATION)
      (if (is-eq incident-type INCIDENT_INJURY)
        (list RESPONDER_FIRST_AID RESPONDER_EXTERNAL_EMS)
        (if (is-eq incident-type INCIDENT_STRUCTURAL)
          (list RESPONDER_EVACUATION RESPONDER_SUPERVISOR RESPONDER_EXTERNAL_FIRE)
          (list RESPONDER_SUPERVISOR RESPONDER_FIRST_AID)
        )
      )
    )
  )
)

;; Calculate response time score
(define-private (calculate-response-score (deployment-time uint) (arrival-time uint) (max-time uint))
  (let (
    (actual-time (- arrival-time deployment-time))
    (score (if (<= actual-time max-time)
             (/ (* (- max-time actual-time) u100) max-time)
             u0))
  )
    (if (> score u100) u100 score)
  )
)

;; Assess equipment availability
(define-private (check-equipment-availability (equipment-type (string-ascii 50)))
  (let (
    ;; This would typically iterate through equipment map
    ;; For simplicity, returning true - in real implementation would check actual availability
    (available true)
  )
    available
  )
)

;; Determine evacuation zone based on incident severity and type
(define-private (determine-evacuation-zone (incident-type uint) (severity uint))
  (if (>= severity SEVERITY_CRITICAL)
    ZONE_SITE_WIDE
    (if (>= severity SEVERITY_MAJOR)
      (if (or (is-eq incident-type INCIDENT_FIRE) (is-eq incident-type INCIDENT_CHEMICAL))
        ZONE_ADJACENT
        ZONE_IMMEDIATE)
      ZONE_IMMEDIATE
    )
  )
)

;; Validate responder certification for incident type
(define-private (validate-responder-certification (responder-id uint) (incident-type uint))
  (match (map-get? emergency-responders { responder-id: responder-id })
    responder-data
    (let (
      (responder-type (get responder-type responder-data))
      (cert-expiry (get certification-expiry responder-data))
    )
      (and
        (> cert-expiry stacks-block-height)
        (or
          (is-eq responder-type RESPONDER_SUPERVISOR) ;; Supervisors can handle any incident
          (match (index-of? (determine-responder-requirements incident-type SEVERITY_MINOR) responder-type)
            cert-index true
            false
          )
        )
      )
    )
    false
  )
)

;; Public Functions

;; Register emergency responder
(define-public (register-emergency-responder
    (name (string-ascii 100))
    (employee-id (string-ascii 50))
    (responder-type uint)
    (certification-level uint)
    (contact-info (string-ascii 200))
    (equipment-assigned (list 20 (string-ascii 50)))
  )
  (let (
    (responder-id (var-get next-responder-id))
  )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (<= responder-type u8) ERR_INVALID_RESPONDER)
    (asserts! (<= certification-level u5) ERR_INVALID_RESPONDER)
    
    (map-set emergency-responders
      { responder-id: responder-id }
      {
        name: name,
        employee-id: employee-id,
        responder-type: responder-type,
        certification-level: certification-level,
        specializations: (list),
        contact-info: contact-info,
        availability-status: true,
        response-time-avg: u0,
        incidents-handled: u0,
        certification-expiry: (+ stacks-block-height u26280), ;; ~1 year
        equipment-assigned: equipment-assigned,
        training-completion: stacks-block-height
      }
    )
    
    (var-set next-responder-id (+ responder-id u1))
    (ok responder-id)
  )
)

;; Report safety incident
(define-public (report-safety-incident
    (site-id uint)
    (incident-type uint)
    (location (string-ascii 300))
    (description (string-ascii 1000))
    (injuries-reported uint)
    (people-affected uint)
    (immediate-actions (list 10 (string-ascii 200)))
  )
  (let (
    (incident-id (var-get next-incident-id))
    (severity-level (calculate-incident-severity incident-type injuries-reported people-affected))
    (estimated-resolution (+ stacks-block-height (* severity-level u720))) ;; Variable resolution time
  )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (<= incident-type u7) ERR_INVALID_INCIDENT)
    (asserts! (<= severity-level u5) ERR_INVALID_SEVERITY)
    
    (map-set safety-incidents
      { incident-id: incident-id }
      {
        site-id: site-id,
        incident-type: incident-type,
        severity-level: severity-level,
        reported-by: u1, ;; Changed from tx-sender to uint for consistency
        report-timestamp: stacks-block-height,
        location: location,
        description: description,
        injuries-reported: injuries-reported,
        people-affected: people-affected,
        immediate-actions: immediate-actions,
        response-status: STATUS_REPORTED,
        estimated-resolution: estimated-resolution,
        actual-resolution: u0,
        investigation-required: (>= severity-level SEVERITY_MAJOR),
        regulatory-notification: (>= severity-level SEVERITY_MAJOR)
      }
    )
    
    (var-set next-incident-id (+ incident-id u1))
    (ok incident-id)
  )
)

;; Deploy response team to incident
(define-public (deploy-response-team
    (incident-id uint)
    (responder-id uint)
    (equipment-used (list 10 (string-ascii 100)))
    (estimated-duration uint)
  )
  (let (
    (deployment-id (var-get next-deployment-id))
    (incident-data (unwrap! (map-get? safety-incidents { incident-id: incident-id }) ERR_INVALID_INCIDENT))
    (responder-data (unwrap! (map-get? emergency-responders { responder-id: responder-id }) ERR_INVALID_RESPONDER))
  )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (not (is-eq (get response-status incident-data) STATUS_RESOLVED)) ERR_INCIDENT_CLOSED)
    (asserts! (get availability-status responder-data) ERR_INVALID_RESPONDER)
    (asserts! (validate-responder-certification responder-id (get incident-type incident-data)) ERR_INVALID_RESPONDER)
    
    (map-set response-deployments
      { deployment-id: deployment-id }
      {
        incident-id: incident-id,
        responder-id: responder-id,
        deployment-time: stacks-block-height,
        arrival-time: u0,
        response-duration: estimated-duration,
        actions-taken: (list),
        equipment-used: equipment-used,
        effectiveness-rating: u0,
        follow-up-required: false,
        completion-notes: ""
      }
    )
    
    ;; Update responder availability
    (map-set emergency-responders
      { responder-id: responder-id }
      (merge responder-data { availability-status: false })
    )
    
    ;; Update incident status
    (map-set safety-incidents
      { incident-id: incident-id }
      (merge incident-data { response-status: STATUS_RESPONDING })
    )
    
    (var-set next-deployment-id (+ deployment-id u1))
    (ok deployment-id)
  )
)

;; Record responder arrival on scene
(define-public (record-responder-arrival
    (deployment-id uint)
    (actions-taken (list 15 (string-ascii 200)))
  )
  (let (
    (deployment-data (unwrap! (map-get? response-deployments { deployment-id: deployment-id }) ERR_INVALID_INCIDENT))
    (incident-data (unwrap! (map-get? safety-incidents { incident-id: (get incident-id deployment-data) }) ERR_INVALID_INCIDENT))
    (response-time (- stacks-block-height (get deployment-time deployment-data)))
    (response-score (calculate-response-score (get deployment-time deployment-data) stacks-block-height (var-get max-response-time)))
  )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (is-eq (get arrival-time deployment-data) u0) ERR_INVALID_INCIDENT) ;; Not already arrived
    
    ;; Update deployment record
    (map-set response-deployments
      { deployment-id: deployment-id }
      (merge deployment-data
        {
          arrival-time: stacks-block-height,
          actions-taken: actions-taken,
          effectiveness-rating: response-score
        }
      )
    )
    
    ;; Update incident status
    (map-set safety-incidents
      { incident-id: (get incident-id deployment-data) }
      (merge incident-data { response-status: STATUS_ON_SCENE })
    )
    
    (ok response-score)
  )
)

;; Initiate evacuation procedure
(define-public (initiate-evacuation
    (incident-id uint)
    (coordination-officer uint)
    (evacuation-routes (list 10 (string-ascii 100)))
    (assembly-points (list 5 (string-ascii 200)))
    (external-assistance-needed bool)
  )
  (let (
    (procedure-id (var-get next-procedure-id))
    (incident-data (unwrap! (map-get? safety-incidents { incident-id: incident-id }) ERR_INVALID_INCIDENT))
    (evacuation-zone (determine-evacuation-zone (get incident-type incident-data) (get severity-level incident-data)))
    (coordinator-data (unwrap! (map-get? emergency-responders { responder-id: coordination-officer }) ERR_INVALID_RESPONDER))
  )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (not (is-eq (get response-status incident-data) STATUS_RESOLVED)) ERR_INCIDENT_CLOSED)
    (asserts! (get availability-status coordinator-data) ERR_INVALID_RESPONDER)
    
    (map-set evacuation-procedures
      { procedure-id: procedure-id }
      {
        incident-id: incident-id,
        evacuation-zone: evacuation-zone,
        initiation-time: stacks-block-height,
        completion-time: u0,
        people-evacuated: u0,
        evacuation-routes: evacuation-routes,
        assembly-points: assembly-points,
        coordination-officer: coordination-officer,
        external-assistance: external-assistance-needed,
        complications-encountered: (list),
        effectiveness-score: u0
      }
    )
    
    (var-set next-procedure-id (+ procedure-id u1))
    (ok procedure-id)
  )
)

;; Complete evacuation procedure
(define-public (complete-evacuation
    (procedure-id uint)
    (people-evacuated uint)
    (complications (list 5 (string-ascii 300)))
    (effectiveness-score uint)
  )
  (let (
    (procedure-data (unwrap! (map-get? evacuation-procedures { procedure-id: procedure-id }) ERR_INVALID_EVACUATION))
    (evacuation-time (- stacks-block-height (get initiation-time procedure-data)))
  )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (is-eq (get completion-time procedure-data) u0) ERR_INVALID_EVACUATION) ;; Not already completed
    (asserts! (<= effectiveness-score u100) ERR_INVALID_EVACUATION)
    
    (map-set evacuation-procedures
      { procedure-id: procedure-id }
      (merge procedure-data
        {
          completion-time: stacks-block-height,
          people-evacuated: people-evacuated,
          complications-encountered: complications,
          effectiveness-score: effectiveness-score
        }
      )
    )
    
    (ok evacuation-time)
  )
)

;; Send incident notification
(define-public (send-incident-notification
    (incident-id uint)
    (recipient-type (string-ascii 50))
    (recipient-contact (string-ascii 200))
    (message-content (string-ascii 500))
    (priority-level uint)
    (communication-method (string-ascii 50))
  )
  (let (
    (communication-id (var-get next-communication-id))
    (incident-data (unwrap! (map-get? safety-incidents { incident-id: incident-id }) ERR_INVALID_INCIDENT))
  )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (<= priority-level u5) ERR_INVALID_INCIDENT)
    
    (map-set incident-communications
      { communication-id: communication-id }
      {
        incident-id: incident-id,
        recipient-type: recipient-type,
        recipient-contact: recipient-contact,
        message-content: message-content,
        send-timestamp: stacks-block-height,
        delivery-confirmed: false,
        response-received: false,
        priority-level: priority-level,
        communication-method: communication-method
      }
    )
    
    (var-set next-communication-id (+ communication-id u1))
    (ok communication-id)
  )
)

;; Complete incident response and analysis
(define-public (complete-incident-response
    (incident-id uint)
    (analyst-id uint)
    (root-cause-analysis (string-ascii 1000))
    (contributing-factors (list 10 (string-ascii 200)))
    (improvement-recommendations (list 15 (string-ascii 300)))
    (preventive-measures (list 10 (string-ascii 300)))
  )
  (let (
    (analysis-id (var-get next-analysis-id))
    (incident-data (unwrap! (map-get? safety-incidents { incident-id: incident-id }) ERR_INVALID_INCIDENT))
    (analyst-data (unwrap! (map-get? emergency-responders { responder-id: analyst-id }) ERR_INVALID_RESPONDER))
  )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (not (is-eq (get response-status incident-data) STATUS_RESOLVED)) ERR_INCIDENT_CLOSED)
    
    ;; Create incident analysis
    (map-set incident-analysis
      { analysis-id: analysis-id }
      {
        incident-id: incident-id,
        analyst-id: analyst-id,
        analysis-date: stacks-block-height,
        root-cause-analysis: root-cause-analysis,
        contributing-factors: contributing-factors,
        response-effectiveness: u0, ;; To be calculated separately
        improvement-recommendations: improvement-recommendations,
        preventive-measures: preventive-measures,
        training-needs-identified: (list),
        policy-changes-required: false
      }
    )
    
    ;; Update incident status to resolved
    (map-set safety-incidents
      { incident-id: incident-id }
      (merge incident-data
        {
          response-status: STATUS_RESOLVED,
          actual-resolution: stacks-block-height
        }
      )
    )
    
    (var-set next-analysis-id (+ analysis-id u1))
    (ok analysis-id)
  )
)

;; Register emergency equipment
(define-public (register-emergency-equipment
    (equipment-name (string-ascii 100))
    (equipment-type (string-ascii 50))
    (location (string-ascii 200))
    (assigned-responder uint)
  )
  (let (
    (equipment-id (var-get next-equipment-id))
  )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (is-some (map-get? emergency-responders { responder-id: assigned-responder })) ERR_INVALID_RESPONDER)
    
    (map-set emergency-equipment
      { equipment-id: equipment-id }
      {
        equipment-name: equipment-name,
        equipment-type: equipment-type,
        location: location,
        assigned-responder: assigned-responder,
        operational-status: true,
        last-maintenance: stacks-block-height,
        next-maintenance-due: (+ stacks-block-height u4380), ;; ~6 months
        usage-count: u0,
        replacement-date: (+ stacks-block-height u26280), ;; ~1 year
        certification-required: true,
        inspection-notes: ""
      }
    )
    
    (var-set next-equipment-id (+ equipment-id u1))
    (ok equipment-id)
  )
)

;; Read-only functions

(define-read-only (get-responder-info (responder-id uint))
  (map-get? emergency-responders { responder-id: responder-id })
)

(define-read-only (get-incident-details (incident-id uint))
  (map-get? safety-incidents { incident-id: incident-id })
)

(define-read-only (get-deployment-info (deployment-id uint))
  (map-get? response-deployments { deployment-id: deployment-id })
)

(define-read-only (get-evacuation-procedure (procedure-id uint))
  (map-get? evacuation-procedures { procedure-id: procedure-id })
)

(define-read-only (get-equipment-status (equipment-id uint))
  (map-get? emergency-equipment { equipment-id: equipment-id })
)

(define-read-only (get-incident-analysis (analysis-id uint))
  (map-get? incident-analysis { analysis-id: analysis-id })
)

(define-read-only (get-communication-record (communication-id uint))
  (map-get? incident-communications { communication-id: communication-id })
)

(define-read-only (get-system-status)
  {
    next-responder-id: (var-get next-responder-id),
    next-incident-id: (var-get next-incident-id),
    next-deployment-id: (var-get next-deployment-id),
    next-equipment-id: (var-get next-equipment-id),
    emergency-response-active: (var-get emergency-response-active),
    max-response-time: (var-get max-response-time),
    critical-incident-threshold: (var-get critical-incident-threshold)
  }
)
