;; title: beneficiary-feedback
;; version: 1.0.0
;; summary: NGO Beneficiary Feedback System - Immutable public feedback collection for aid projects
;; description: This contract allows NGOs to register aid projects and collect verified feedback from beneficiaries.
;;              All feedback is stored immutably on-chain, ensuring transparency and accountability.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-project-inactive (err u105))
(define-constant err-already-submitted (err u106))
(define-constant err-invalid-rating (err u107))
(define-constant err-invalid-status (err u108))
(define-constant err-ngo-not-verified (err u109))
(define-constant err-beneficiary-not-registered (err u110))

;; Project status constants
(define-constant status-active u1)
(define-constant status-completed u2)
(define-constant status-suspended u3)

;; Feedback sentiment constants
(define-constant sentiment-positive u1)
(define-constant sentiment-neutral u2)
(define-constant sentiment-negative u3)

;; Data Variables
(define-data-var ngo-counter uint u0)
(define-data-var project-counter uint u0)
(define-data-var feedback-counter uint u0)
(define-data-var beneficiary-counter uint u0)
(define-data-var total-feedback-submissions uint u0)
(define-data-var contract-paused bool false)

;; Data Maps

;; NGO registration and verification
(define-map ngos
  principal
  {
    ngo-id: uint,
    name: (string-ascii 100),
    registration-date: uint,
    verified: bool,
    total-projects: uint,
    active: bool
  }
)

;; Project registry
(define-map projects
  uint
  {
    project-id: uint,
    ngo: principal,
    name: (string-ascii 100),
    description: (string-utf8 500),
    location: (string-ascii 100),
    start-date: uint,
    end-date: uint,
    budget: uint,
    beneficiary-count: uint,
    status: uint,
    total-feedback: uint,
    average-rating: uint,
    created-at: uint
  }
)

;; Beneficiary registry
(define-map beneficiaries
  principal
  {
    beneficiary-id: uint,
    registration-date: uint,
    verified: bool,
    feedback-count: uint,
    active: bool
  }
)

;; Feedback submissions
(define-map feedback
  uint
  {
    feedback-id: uint,
    project-id: uint,
    beneficiary: principal,
    rating: uint,
    sentiment: uint,
    comment: (string-utf8 500),
    submitted-at: uint,
    verified: bool
  }
)

;; Track which beneficiaries submitted feedback for which projects
(define-map beneficiary-project-feedback
  { beneficiary: principal, project-id: uint }
  { feedback-id: uint, submitted: bool }
)

;; Project feedback summary statistics
(define-map project-statistics
  uint
  {
    total-ratings: uint,
    sum-ratings: uint,
    positive-count: uint,
    neutral-count: uint,
    negative-count: uint,
    verified-feedback-count: uint
  }
)

;; NGO performance metrics
(define-map ngo-metrics
  principal
  {
    total-feedback-received: uint,
    average-project-rating: uint,
    completed-projects: uint,
    suspended-projects: uint
  }
)

;; Public Functions

;; Register a new NGO
(define-public (register-ngo (name (string-ascii 100)))
  (let
    (
      (caller tx-sender)
      (new-ngo-id (+ (var-get ngo-counter) u1))
    )
    (asserts! (not (var-get contract-paused)) err-invalid-status)
    (asserts! (is-none (map-get? ngos caller)) err-already-exists)
    (asserts! (> (len name) u0) err-invalid-input)
    
    (map-set ngos caller {
      ngo-id: new-ngo-id,
      name: name,
      registration-date: stacks-block-height,
      verified: false,
      total-projects: u0,
      active: true
    })
    
    (map-set ngo-metrics caller {
      total-feedback-received: u0,
      average-project-rating: u0,
      completed-projects: u0,
      suspended-projects: u0
    })
    
    (var-set ngo-counter new-ngo-id)
    (ok new-ngo-id)
  )
)

;; Verify an NGO (owner only)
(define-public (verify-ngo (ngo-principal principal))
  (let
    (
      (ngo-data (unwrap! (map-get? ngos ngo-principal) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set ngos ngo-principal
      (merge ngo-data { verified: true })
    )
    (ok true)
  )
)

;; Create a new aid project
(define-public (create-project
    (name (string-ascii 100))
    (description (string-utf8 500))
    (location (string-ascii 100))
    (end-date uint)
    (budget uint)
    (beneficiary-count uint)
  )
  (let
    (
      (caller tx-sender)
      (ngo-data (unwrap! (map-get? ngos caller) err-not-found))
      (new-project-id (+ (var-get project-counter) u1))
    )
    (asserts! (not (var-get contract-paused)) err-invalid-status)
    (asserts! (get verified ngo-data) err-ngo-not-verified)
    (asserts! (get active ngo-data) err-unauthorized)
    (asserts! (> (len name) u0) err-invalid-input)
    (asserts! (> end-date stacks-block-height) err-invalid-input)
    (asserts! (> budget u0) err-invalid-input)
    
    (map-set projects new-project-id {
      project-id: new-project-id,
      ngo: caller,
      name: name,
      description: description,
      location: location,
      start-date: stacks-block-height,
      end-date: end-date,
      budget: budget,
      beneficiary-count: beneficiary-count,
      status: status-active,
      total-feedback: u0,
      average-rating: u0,
      created-at: stacks-block-height
    })
    
    (map-set project-statistics new-project-id {
      total-ratings: u0,
      sum-ratings: u0,
      positive-count: u0,
      neutral-count: u0,
      negative-count: u0,
      verified-feedback-count: u0
    })
    
    (map-set ngos caller
      (merge ngo-data { total-projects: (+ (get total-projects ngo-data) u1) })
    )
    
    (var-set project-counter new-project-id)
    (ok new-project-id)
  )
)

;; Register as a beneficiary
(define-public (register-beneficiary)
  (let
    (
      (caller tx-sender)
      (new-beneficiary-id (+ (var-get beneficiary-counter) u1))
    )
    (asserts! (not (var-get contract-paused)) err-invalid-status)
    (asserts! (is-none (map-get? beneficiaries caller)) err-already-exists)
    
    (map-set beneficiaries caller {
      beneficiary-id: new-beneficiary-id,
      registration-date: stacks-block-height,
      verified: false,
      feedback-count: u0,
      active: true
    })
    
    (var-set beneficiary-counter new-beneficiary-id)
    (ok new-beneficiary-id)
  )
)

;; Verify a beneficiary (owner only)
(define-public (verify-beneficiary (beneficiary-principal principal))
  (let
    (
      (beneficiary-data (unwrap! (map-get? beneficiaries beneficiary-principal) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set beneficiaries beneficiary-principal
      (merge beneficiary-data { verified: true })
    )
    (ok true)
  )
)

;; Submit feedback for a project
(define-public (submit-feedback
    (project-id uint)
    (rating uint)
    (sentiment uint)
    (comment (string-utf8 500))
  )
  (let
    (
      (caller tx-sender)
      (project-data (unwrap! (map-get? projects project-id) err-not-found))
      (beneficiary-data (unwrap! (map-get? beneficiaries caller) err-beneficiary-not-registered))
      (existing-feedback (map-get? beneficiary-project-feedback { beneficiary: caller, project-id: project-id }))
      (new-feedback-id (+ (var-get feedback-counter) u1))
      (stats (unwrap! (map-get? project-statistics project-id) err-not-found))
      (ngo-principal (get ngo project-data))
      (ngo-stats (unwrap! (map-get? ngo-metrics ngo-principal) err-not-found))
    )
    (asserts! (not (var-get contract-paused)) err-invalid-status)
    (asserts! (get active beneficiary-data) err-unauthorized)
    (asserts! (is-eq (get status project-data) status-active) err-project-inactive)
    (asserts! (is-none existing-feedback) err-already-submitted)
    (asserts! (and (>= rating u1) (<= rating u5)) err-invalid-rating)
    (asserts! (and (>= sentiment u1) (<= sentiment u3)) err-invalid-input)
    
    ;; Store feedback
    (map-set feedback new-feedback-id {
      feedback-id: new-feedback-id,
      project-id: project-id,
      beneficiary: caller,
      rating: rating,
      sentiment: sentiment,
      comment: comment,
      submitted-at: stacks-block-height,
      verified: (get verified beneficiary-data)
    })
    
    ;; Mark beneficiary as having submitted feedback for this project
    (map-set beneficiary-project-feedback
      { beneficiary: caller, project-id: project-id }
      { feedback-id: new-feedback-id, submitted: true }
    )
    
    ;; Update beneficiary feedback count
    (map-set beneficiaries caller
      (merge beneficiary-data { feedback-count: (+ (get feedback-count beneficiary-data) u1) })
    )
    
    ;; Update project statistics
    (let
      (
        (new-total-ratings (+ (get total-ratings stats) u1))
        (new-sum-ratings (+ (get sum-ratings stats) rating))
        (new-positive (if (is-eq sentiment sentiment-positive) (+ (get positive-count stats) u1) (get positive-count stats)))
        (new-neutral (if (is-eq sentiment sentiment-neutral) (+ (get neutral-count stats) u1) (get neutral-count stats)))
        (new-negative (if (is-eq sentiment sentiment-negative) (+ (get negative-count stats) u1) (get negative-count stats)))
        (new-verified-count (if (get verified beneficiary-data) (+ (get verified-feedback-count stats) u1) (get verified-feedback-count stats)))
        (new-average (/ new-sum-ratings new-total-ratings))
      )
      (map-set project-statistics project-id {
        total-ratings: new-total-ratings,
        sum-ratings: new-sum-ratings,
        positive-count: new-positive,
        neutral-count: new-neutral,
        negative-count: new-negative,
        verified-feedback-count: new-verified-count
      })
      
      ;; Update project with new feedback count and average rating
      (map-set projects project-id
        (merge project-data {
          total-feedback: new-total-ratings,
          average-rating: new-average
        })
      )
      
      ;; Update NGO metrics
      (map-set ngo-metrics ngo-principal
        (merge ngo-stats {
          total-feedback-received: (+ (get total-feedback-received ngo-stats) u1)
        })
      )
    )
    
    (var-set feedback-counter new-feedback-id)
    (var-set total-feedback-submissions (+ (var-get total-feedback-submissions) u1))
    (ok new-feedback-id)
  )
)

;; Update project status
(define-public (update-project-status (project-id uint) (new-status uint))
  (let
    (
      (caller tx-sender)
      (project-data (unwrap! (map-get? projects project-id) err-not-found))
      (ngo-principal (get ngo project-data))
      (ngo-stats (unwrap! (map-get? ngo-metrics ngo-principal) err-not-found))
    )
    (asserts! (is-eq caller ngo-principal) err-unauthorized)
    (asserts! (or (is-eq new-status status-active) 
                  (is-eq new-status status-completed) 
                  (is-eq new-status status-suspended)) 
              err-invalid-status)
    
    (map-set projects project-id
      (merge project-data { status: new-status })
    )
    
    ;; Update NGO metrics based on status change
    (if (is-eq new-status status-completed)
      (map-set ngo-metrics ngo-principal
        (merge ngo-stats { completed-projects: (+ (get completed-projects ngo-stats) u1) })
      )
      (if (is-eq new-status status-suspended)
        (map-set ngo-metrics ngo-principal
          (merge ngo-stats { suspended-projects: (+ (get suspended-projects ngo-stats) u1) })
        )
        true
      )
    )
    
    (ok true)
  )
)

;; Pause/unpause contract (owner only)
(define-public (set-contract-pause (paused bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-paused paused)
    (ok true)
  )
)

;; Deactivate NGO (owner only)
(define-public (deactivate-ngo (ngo-principal principal))
  (let
    (
      (ngo-data (unwrap! (map-get? ngos ngo-principal) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set ngos ngo-principal
      (merge ngo-data { active: false })
    )
    (ok true)
  )
)

;; Read-only Functions

;; Get NGO information
(define-read-only (get-ngo (ngo-principal principal))
  (ok (map-get? ngos ngo-principal))
)

;; Get project information
(define-read-only (get-project (project-id uint))
  (ok (map-get? projects project-id))
)

;; Get beneficiary information
(define-read-only (get-beneficiary (beneficiary-principal principal))
  (ok (map-get? beneficiaries beneficiary-principal))
)

;; Get feedback by ID
(define-read-only (get-feedback (feedback-id uint))
  (ok (map-get? feedback feedback-id))
)

;; Get project statistics
(define-read-only (get-project-stats (project-id uint))
  (ok (map-get? project-statistics project-id))
)

;; Get NGO metrics
(define-read-only (get-ngo-metrics (ngo-principal principal))
  (ok (map-get? ngo-metrics ngo-principal))
)

;; Check if beneficiary submitted feedback for a project
(define-read-only (has-submitted-feedback (beneficiary-principal principal) (project-id uint))
  (ok (map-get? beneficiary-project-feedback { beneficiary: beneficiary-principal, project-id: project-id }))
)

;; Get contract counters
(define-read-only (get-counters)
  (ok {
    ngo-count: (var-get ngo-counter),
    project-count: (var-get project-counter),
    feedback-count: (var-get feedback-counter),
    beneficiary-count: (var-get beneficiary-counter),
    total-submissions: (var-get total-feedback-submissions)
  })
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (ok contract-owner)
)

;; Check if contract is paused
(define-read-only (is-contract-paused)
  (ok (var-get contract-paused))
)

;; Get project feedback summary
(define-read-only (get-project-feedback-summary (project-id uint))
  (let
    (
      (project-data (unwrap! (map-get? projects project-id) err-not-found))
      (stats (unwrap! (map-get? project-statistics project-id) err-not-found))
    )
    (ok {
      project-name: (get name project-data),
      total-feedback: (get total-feedback project-data),
      average-rating: (get average-rating project-data),
      positive-feedback: (get positive-count stats),
      neutral-feedback: (get neutral-count stats),
      negative-feedback: (get negative-count stats),
      verified-feedback: (get verified-feedback-count stats)
    })
  )
)

