;; title: AgriNova
;; version: 1.0.0
;; summary: AgTech innovation protocol tracking vertical farming, alt-protein, and food system disruption
;; description: A smart contract for registering and tracking agricultural technology innovations,
;;              including vertical farming projects, alternative protein developments, and food system metrics

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-category (err u103))
(define-constant err-unauthorized (err u104))

;; Innovation categories
(define-constant category-vertical-farming u1)
(define-constant category-alt-protein u2)
(define-constant category-food-system u3)

;; data vars
(define-data-var innovation-nonce uint u0)
(define-data-var protocol-active bool true)

;; data maps
;; Innovation registry
(define-map innovations
    uint
    {
        creator: principal,
        category: uint,
        title: (string-ascii 100),
        description: (string-ascii 500),
        metrics-yield: uint,
        metrics-sustainability: uint,
        metrics-scalability: uint,
        timestamp: uint,
        verified: bool
    }
)

;; Track innovations by creator
(define-map creator-innovations
    principal
    (list 100 uint)
)

;; Track innovations by category
(define-map category-innovations
    uint
    (list 200 uint)
)

;; Verification status by authorized verifiers
(define-map authorized-verifiers principal bool)

;; Private functions
(define-private (is-valid-category (category uint))
    (or
        (is-eq category category-vertical-farming)
        (or
            (is-eq category category-alt-protein)
            (is-eq category category-food-system)
        )
    )
)

;; Read-only functions
(define-read-only (get-innovation (innovation-id uint))
    (ok (map-get? innovations innovation-id))
)

(define-read-only (get-creator-innovations (creator principal))
    (ok (default-to (list) (map-get? creator-innovations creator)))
)

(define-read-only (get-category-innovations (category uint))
    (ok (default-to (list) (map-get? category-innovations category)))
)

(define-read-only (get-innovation-count)
    (ok (var-get innovation-nonce))
)

(define-read-only (is-verifier (address principal))
    (ok (default-to false (map-get? authorized-verifiers address)))
)

(define-read-only (is-protocol-active)
    (ok (var-get protocol-active))
)

;; Public functions
(define-public (register-innovation
    (category uint)
    (title (string-ascii 100))
    (description (string-ascii 500))
    (yield-metric uint)
    (sustainability-metric uint)
    (scalability-metric uint))
    (let
        (
            (innovation-id (+ (var-get innovation-nonce) u1))
            (creator-list (default-to (list) (map-get? creator-innovations tx-sender)))
            (category-list (default-to (list) (map-get? category-innovations category)))
        )
        ;; Validations
        (asserts! (var-get protocol-active) err-unauthorized)
        (asserts! (is-valid-category category) err-invalid-category)

        ;; Store innovation
        (map-set innovations innovation-id
            {
                creator: tx-sender,
                category: category,
                title: title,
                description: description,
                metrics-yield: yield-metric,
                metrics-sustainability: sustainability-metric,
                metrics-scalability: scalability-metric,
                timestamp: stacks-block-height,
                verified: false
            }
        )

        ;; Update creator innovations list
        (map-set creator-innovations tx-sender
            (unwrap-panic (as-max-len? (append creator-list innovation-id) u100))
        )

        ;; Update category innovations list
        (map-set category-innovations category
            (unwrap-panic (as-max-len? (append category-list innovation-id) u200))
        )

        ;; Increment nonce
        (var-set innovation-nonce innovation-id)

        (ok innovation-id)
    )
)

(define-public (update-innovation-metrics
    (innovation-id uint)
    (yield-metric uint)
    (sustainability-metric uint)
    (scalability-metric uint))
    (let
        (
            (innovation (unwrap! (map-get? innovations innovation-id) err-not-found))
        )
        ;; Only creator can update
        (asserts! (is-eq (get creator innovation) tx-sender) err-unauthorized)
        (asserts! (var-get protocol-active) err-unauthorized)

        ;; Update metrics
        (map-set innovations innovation-id
            (merge innovation {
                metrics-yield: yield-metric,
                metrics-sustainability: sustainability-metric,
                metrics-scalability: scalability-metric
            })
        )

        (ok true)
    )
)

(define-public (verify-innovation (innovation-id uint))
    (let
        (
            (innovation (unwrap! (map-get? innovations innovation-id) err-not-found))
            (is-authorized (default-to false (map-get? authorized-verifiers tx-sender)))
        )
        ;; Only authorized verifiers or owner can verify
        (asserts! (or is-authorized (is-eq tx-sender contract-owner)) err-unauthorized)
        (asserts! (var-get protocol-active) err-unauthorized)

        ;; Mark as verified
        (map-set innovations innovation-id
            (merge innovation { verified: true })
        )

        (ok true)
    )
)

(define-public (add-verifier (verifier principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set authorized-verifiers verifier true)
        (ok true)
    )
)

(define-public (remove-verifier (verifier principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set authorized-verifiers verifier false)
        (ok true)
    )
)

(define-public (toggle-protocol (active bool))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set protocol-active active)
        (ok true)
    )
)
