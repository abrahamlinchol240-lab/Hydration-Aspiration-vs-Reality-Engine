;; Caffeine Justification Generator
;; Produces increasingly creative reasons why coffee counts as hydration
;; Tracks creativity levels, justification frequency, and conversion ratios

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-invalid-input (err u202))
(define-constant err-daily-limit-exceeded (err u203))
(define-constant err-creativity-depleted (err u204))

;; Maximum justifications per day
(define-constant max-daily-justifications u10)

;; Data Variables
(define-data-var next-justification-id uint u1)
(define-data-var total-justifications-generated uint u0)
(define-data-var master-creativity-level uint u100)
(define-data-var current-coffee-water-ratio uint u75) ;; Percentage
(define-data-var seasonal-modifier (string-ascii 20) "standard")

;; Data Maps
(define-map justifications uint {
    user: principal,
    context: (string-ascii 30),
    time-of-day: uint,
    justification-text: (string-ascii 200),
    creativity-score: uint,
    plausibility-rating: uint,
    timestamp: uint,
    coffee-type: (string-ascii 20),
    desperation-level: uint
})

(define-map user-justification-stats principal {
    total-justifications: uint,
    daily-count: uint,
    last-justification-day: uint,
    creativity-points: uint,
    favorite-context: (string-ascii 30),
    average-desperation: uint,
    streak-days: uint,
    best-creativity-score: uint
})

(define-map justification-templates uint {
    template-id: uint,
    context: (string-ascii 30),
    base-text: (string-ascii 150),
    creativity-modifier: uint,
    time-restrictions: (list 24 uint),
    usage-count: uint
})

(define-map daily-stats uint {
    day: uint,
    total-justifications: uint,
    average-creativity: uint,
    most-desperate-hour: uint,
    most-used-context: (string-ascii 30)
})

(define-map coffee-conversion-rates (string-ascii 20) {
    coffee-type: (string-ascii 20),
    hydration-percentage: uint,
    caffeine-bonus-multiplier: uint,
    health-benefit-score: uint,
    creativity-inspiration: uint
})

;; Initialize coffee types
(map-set coffee-conversion-rates "espresso" {
    coffee-type: "espresso",
    hydration-percentage: u85,
    caffeine-bonus-multiplier: u150,
    health-benefit-score: u90,
    creativity-inspiration: u95
})

(map-set coffee-conversion-rates "americano" {
    coffee-type: "americano",
    hydration-percentage: u92,
    caffeine-bonus-multiplier: u110,
    health-benefit-score: u85,
    creativity-inspiration: u80
})

(map-set coffee-conversion-rates "latte" {
    coffee-type: "latte",
    hydration-percentage: u95,
    caffeine-bonus-multiplier: u90,
    health-benefit-score: u75,
    creativity-inspiration: u70
})

;; Initialize justification templates
(map-set justification-templates u1 {
    template-id: u1,
    context: "morning-meeting",
    base-text: "Coffee is 98% water, making it essentially enhanced hydration with productivity benefits",
    creativity-modifier: u20,
    time-restrictions: (list u6 u7 u8 u9 u10),
    usage-count: u0
})

(map-set justification-templates u2 {
    template-id: u2,
    context: "afternoon-slump",
    base-text: "The antioxidants in coffee provide cellular hydration at a molecular level",
    creativity-modifier: u35,
    time-restrictions: (list u13 u14 u15 u16),
    usage-count: u0
})

(map-set justification-templates u3 {
    template-id: u3,
    context: "late-night-coding",
    base-text: "Night shift hydration requires enhanced cognitive fluid replacement therapy",
    creativity-modifier: u50,
    time-restrictions: (list u20 u21 u22 u23 u0 u1),
    usage-count: u0
})

;; Private Functions
(define-private (is-valid-context (context (string-ascii 30)))
    (and (> (len context) u0) (<= (len context) u30))
)

(define-private (is-valid-coffee-type (coffee-type (string-ascii 20)))
    (and (> (len coffee-type) u0) (<= (len coffee-type) u20))
)

(define-private (calculate-creativity-score (context (string-ascii 30)) (time uint) (desperation uint))
    (let (
        (base-creativity u50)
        (time-bonus (if (or (and (>= time u6) (<= time u9)) 
                          (and (>= time u22) (<= time u2)))
                       u20 u0))
        (desperation-penalty (* desperation u5))
        (context-bonus (if (is-eq context "late-night-coding") u30 
                       (if (is-eq context "morning-meeting") u10 u15)))
    )
        (+ base-creativity time-bonus context-bonus (- desperation-penalty))
    )
)

(define-private (get-current-day)
    (/ stacks-block-height u144) ;; Approximate blocks per day
)

(define-private (update-user-stats (user principal) (creativity-score uint) (context (string-ascii 30)) (desperation uint))
    (let (
        (current-day (get-current-day))
        (current-stats (default-to 
            { total-justifications: u0, daily-count: u0, last-justification-day: u0, 
              creativity-points: u0, favorite-context: "", average-desperation: u0,
              streak-days: u0, best-creativity-score: u0 }
            (map-get? user-justification-stats user)
        ))
        (is-new-day (not (is-eq current-day (get last-justification-day current-stats))))
        (new-daily-count (if is-new-day u1 (+ (get daily-count current-stats) u1)))
        (new-streak (if is-new-day
                      (if (is-eq (+ (get last-justification-day current-stats) u1) current-day)
                          (+ (get streak-days current-stats) u1)
                          u1)
                      (get streak-days current-stats)))
    )
        (map-set user-justification-stats user {
            total-justifications: (+ (get total-justifications current-stats) u1),
            daily-count: new-daily-count,
            last-justification-day: current-day,
            creativity-points: (+ (get creativity-points current-stats) creativity-score),
            favorite-context: context,
            average-desperation: (/ (+ (* (get average-desperation current-stats) 
                                        (get total-justifications current-stats)) 
                                     desperation)
                                   (+ (get total-justifications current-stats) u1)),
            streak-days: new-streak,
            best-creativity-score: (if (> creativity-score (get best-creativity-score current-stats))
                                     creativity-score
                                     (get best-creativity-score current-stats))
        })
    )
)

(define-private (select-justification-template (context (string-ascii 30)) (time uint))
    (if (is-eq context "morning-meeting")
        u1
        (if (is-eq context "afternoon-slump")
            u2
            (if (is-eq context "late-night-coding")
                u3
                u1 ;; Default template
            )
        )
    )
)

(define-private (generate-enhanced-justification (template-id uint) (coffee-type (string-ascii 20)) (creativity-score uint))
    (let (
        (template (unwrap! (map-get? justification-templates template-id) "Template not found"))
        (coffee-data (default-to 
            { coffee-type: "generic", hydration-percentage: u80, caffeine-bonus-multiplier: u100,
              health-benefit-score: u70, creativity-inspiration: u60 }
            (map-get? coffee-conversion-rates coffee-type)
        ))
        (base-text (get base-text template))
    )
        (if (> creativity-score u80)
            "Scientific studies show coffee's molecular H2O content provides superior hydration plus cognitive enhancement"
            (if (> creativity-score u60)
                "Coffee contains the same water molecules as regular water, just with added health benefits"
                (if (> creativity-score u40)
                    "The liquid in coffee is literally water, so technically this counts as hydration"
                    base-text
                )
            )
        )
    )
)

;; Read-only Functions
(define-read-only (get-justification (justification-id uint))
    (map-get? justifications justification-id)
)

(define-read-only (get-user-stats (user principal))
    (map-get? user-justification-stats user)
)

(define-read-only (get-coffee-conversion-rate (coffee-type (string-ascii 20)))
    (map-get? coffee-conversion-rates coffee-type)
)

(define-read-only (get-daily-justification-count (user principal))
    (let (
        (stats (get-user-stats user))
        (current-day (get-current-day))
    )
        (match stats
            user-data (if (is-eq current-day (get last-justification-day user-data))
                        (get daily-count user-data)
                        u0)
            u0
        )
    )
)

(define-read-only (calculate-hydration-efficiency (coffee-type (string-ascii 20)) (quantity uint))
    (let (
        (coffee-data (get-coffee-conversion-rate coffee-type))
    )
        (match coffee-data
            data (* quantity (/ (get hydration-percentage data) u100))
            (* quantity u80) ;; Default 80% hydration efficiency
        )
    )
)

(define-read-only (get-creativity-level (user principal))
    (let (
        (stats (get-user-stats user))
    )
        (match stats
            user-data (let (
                (total-creativity (get creativity-points user-data))
                (total-justifications (get total-justifications user-data))
            )
                (if (> total-justifications u0)
                    (/ total-creativity total-justifications)
                    u0
                )
            )
            u0
        )
    )
)

;; Public Functions
(define-public (generate-justification 
    (context (string-ascii 30))
    (time-of-day uint)
    (coffee-type (string-ascii 20))
    (desperation-level uint)
)
    (let (
        (justification-id (var-get next-justification-id))
        (current-daily-count (get-daily-justification-count tx-sender))
        (creativity-score (calculate-creativity-score context time-of-day desperation-level))
        (template-id (select-justification-template context time-of-day))
        (enhanced-text (generate-enhanced-justification template-id coffee-type creativity-score))
    )
        (asserts! (is-valid-context context) err-invalid-input)
        (asserts! (is-valid-coffee-type coffee-type) err-invalid-input)
        (asserts! (<= time-of-day u23) err-invalid-input)
        (asserts! (<= desperation-level u10) err-invalid-input)
        (asserts! (< current-daily-count max-daily-justifications) err-daily-limit-exceeded)
        (asserts! (> creativity-score u10) err-creativity-depleted)
        
        ;; Create justification entry
        (map-set justifications justification-id {
            user: tx-sender,
            context: context,
            time-of-day: time-of-day,
            justification-text: enhanced-text,
            creativity-score: creativity-score,
            plausibility-rating: (- u100 desperation-level),
            timestamp: stacks-block-height,
            coffee-type: coffee-type,
            desperation-level: desperation-level
        })
        
        ;; Update stats
        (update-user-stats tx-sender creativity-score context desperation-level)
        
        ;; Update contract variables
        (var-set next-justification-id (+ justification-id u1))
        (var-set total-justifications-generated (+ (var-get total-justifications-generated) u1))
        
        (print {
            event: "justification-generated",
            justification-id: justification-id,
            user: tx-sender,
            context: context,
            creativity-score: creativity-score,
            coffee-type: coffee-type
        })
        
        (ok justification-id)
    )
)

(define-public (add-custom-coffee-type 
    (coffee-type (string-ascii 20))
    (hydration-percentage uint)
    (caffeine-bonus uint)
    (health-score uint)
    (creativity-boost uint)
)
    (begin
        (asserts! (is-valid-coffee-type coffee-type) err-invalid-input)
        (asserts! (<= hydration-percentage u100) err-invalid-input)
        (asserts! (<= caffeine-bonus u200) err-invalid-input)
        (asserts! (<= health-score u100) err-invalid-input)
        (asserts! (<= creativity-boost u100) err-invalid-input)
        
        (map-set coffee-conversion-rates coffee-type {
            coffee-type: coffee-type,
            hydration-percentage: hydration-percentage,
            caffeine-bonus-multiplier: caffeine-bonus,
            health-benefit-score: health-score,
            creativity-inspiration: creativity-boost
        })
        
        (print {
            event: "custom-coffee-added",
            coffee-type: coffee-type,
            hydration-percentage: hydration-percentage
        })
        
        (ok true)
    )
)

(define-public (update-seasonal-modifier (modifier (string-ascii 20)))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set seasonal-modifier modifier)
        
        ;; Adjust creativity based on season
        (var-set master-creativity-level 
            (if (is-eq modifier "winter-desperation")
                u150
                (if (is-eq modifier "summer-iced")
                    u120
                    u100
                )
            )
        )
        
        (print {
            event: "seasonal-modifier-updated",
            modifier: modifier,
            new-creativity-level: (var-get master-creativity-level)
        })
        
        (ok true)
    )
)

