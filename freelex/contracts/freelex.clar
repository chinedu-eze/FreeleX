;; Define the contract
(define-constant contract-owner-address tx-sender)

;; Data structures
(define-data-var next-project-id uint u0)

(define-map project-registry
  uint
  {
    employer-principal: principal,
    assigned-freelancer: (optional principal),
    project-title: (string-utf8 100),
    project-description: (string-utf8 500),
    project-budget: uint,
    total-milestone-count: uint,
    completed-milestone-count: uint,
    is-project-completed: bool
  }
)

(define-map milestone-registry
  { project-id: uint, milestone-id: uint }
  {
    milestone-description: (string-utf8 200),
    is-milestone-approved: bool,
    is-milestone-paid: bool
  }
)

;; Errors
(define-constant error-not-authorized (err u100))
(define-constant error-project-not-found (err u101))
(define-constant error-milestone-not-found (err u102))
(define-constant error-invalid-freelancer (err u103))
(define-constant error-milestone-already-approved (err u104))
(define-constant error-milestone-already-paid (err u105))
(define-constant error-project-already-completed (err u106))

;; Create a new project
(define-public (create-project (project-title (string-utf8 100)) (project-description (string-utf8 500)) (project-budget uint) (total-milestone-count uint))
  (let ((project-id (+ (var-get next-project-id) u1)))
    (asserts! (is-eq tx-sender contract-owner-address) error-not-authorized)
    (map-set project-registry project-id
      {
        employer-principal: tx-sender,
        assigned-freelancer: none,
        project-title: project-title,
        project-description: project-description,
        project-budget: project-budget,
        total-milestone-count: total-milestone-count,
        completed-milestone-count: u0,
        is-project-completed: false
      }
    )
    (var-set next-project-id project-id)
    (ok project-id)
  )
)

;; Assign a freelancer to a project
(define-public (assign-freelancer (project-id uint) (freelancer-principal principal))
  (let ((project-data (map-get? project-registry project-id)))
    (asserts! (is-some project-data) error-project-not-found)
    (asserts! (is-eq (get employer-principal (unwrap-panic project-data)) tx-sender) error-not-authorized)
    (map-set project-registry project-id
      (merge (unwrap-panic project-data)
        {
          assigned-freelancer: (some freelancer-principal)
        }
      )
    )
    (ok true)
  )
)

;; Submit a milestone
(define-public (submit-milestone (project-id uint) (milestone-id uint) (milestone-description (string-utf8 200)))
  (let ((project-data (map-get? project-registry project-id)))
    (asserts! (is-some project-data) error-project-not-found)
    (asserts! (is-eq (get assigned-freelancer (unwrap-panic project-data)) (some tx-sender)) error-invalid-freelancer)
    (map-set milestone-registry { project-id: project-id, milestone-id: milestone-id }
      {
        milestone-description: milestone-description,
        is-milestone-approved: false,
        is-milestone-paid: false
      }
    )
    (ok true)
  )
)

;; Approve a milestone
(define-public (approve-milestone (project-id uint) (milestone-id uint))
  (let ((project-data (map-get? project-registry project-id))
        (milestone-data (map-get? milestone-registry { project-id: project-id, milestone-id: milestone-id })))
    (asserts! (is-some project-data) error-project-not-found)
    (asserts! (is-some milestone-data) error-milestone-not-found)
    (asserts! (is-eq (get employer-principal (unwrap-panic project-data)) tx-sender) error-not-authorized)
    (asserts! (not (get is-milestone-approved (unwrap-panic milestone-data))) error-milestone-already-approved)
    (map-set milestone-registry { project-id: project-id, milestone-id: milestone-id }
      (merge (unwrap-panic milestone-data)
        {
          is-milestone-approved: true
        }
      )
    )
    (map-set project-registry project-id
      (merge (unwrap-panic project-data)
        {
          completed-milestone-count: (+ (get completed-milestone-count (unwrap-panic project-data)) u1)
        }
      )
    )
    (ok true)
  )
)

;; Release payment for a milestone
(define-public (release-payment (project-id uint) (milestone-id uint))
  (let ((project-data (map-get? project-registry project-id))
        (milestone-data (map-get? milestone-registry { project-id: project-id, milestone-id: milestone-id })))
    (asserts! (is-some project-data) error-project-not-found)
    (asserts! (is-some milestone-data) error-milestone-not-found)
    (asserts! (is-eq (get employer-principal (unwrap-panic project-data)) tx-sender) error-not-authorized)
    (asserts! (get is-milestone-approved (unwrap-panic milestone-data)) error-milestone-not-found)
    (asserts! (not (get is-milestone-paid (unwrap-panic milestone-data))) error-milestone-already-paid)
    (map-set milestone-registry { project-id: project-id, milestone-id: milestone-id }
      (merge (unwrap-panic milestone-data)
        {
          is-milestone-paid: true
        }
      )
    )
    (ok true)
  )
)

;; Mark project as completed
(define-public (complete-project (project-id uint))
  (let ((project-data (map-get? project-registry project-id)))
    (asserts! (is-some project-data) error-project-not-found)
    (asserts! (is-eq (get employer-principal (unwrap-panic project-data)) tx-sender) error-not-authorized)
    (asserts! (not (get is-project-completed (unwrap-panic project-data))) error-project-already-completed)
    (asserts! (is-eq (get completed-milestone-count (unwrap-panic project-data)) (get total-milestone-count (unwrap-panic project-data))) error-not-authorized)
    (map-set project-registry project-id
      (merge (unwrap-panic project-data)
        {
          is-project-completed: true
        }
      )
    )
    (ok true)
  )
)

;; Helper function to get project details
(define-read-only (get-project-details (project-id uint))
  (map-get? project-registry project-id)
)

;; Helper function to get milestone details
(define-read-only (get-milestone-details (project-id uint) (milestone-id uint))
  (map-get? milestone-registry { project-id: project-id, milestone-id: milestone-id })
)