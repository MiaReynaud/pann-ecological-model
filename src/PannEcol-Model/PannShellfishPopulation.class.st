Class {
	#name : 'PannShellfishPopulation',
	#superclass : 'CMAgent',
	#instVars : [
		'cohorts',
		'densityHistory',
		'calendar'
	],
	#category : 'PannEcol-Model',
	#package : 'PannEcol-Model'
}

{ #category : 'ecological methods' }
PannShellfishPopulation >> addShellfish: aNumber fromCohort: sourceCohort [
	"Add shellfishes coming from another population. They join the cohort of the same age and size, or form a new one"

	| cohort |
	aNumber <= 0 ifTrue: [ ^ self ].

	cohort := cohorts
		detect: [ :each |
			each shellfishAge = sourceCohort shellfishAge
				and: [ each shellfishSize = sourceCohort shellfishSize ] ]
		ifNone: [
			cohorts add: ((self newEntity: PannShellfishCohort)
				population: self;
				shellfishAge: sourceCohort shellfishAge;
				shellfishSize: sourceCohort shellfishSize;
				shellfishDensity: 0;
				yourself) ].

	cohort addShellfish: aNumber
]

{ #category : 'pov' }
PannShellfishPopulation >> aspectDefault: look [
    <aspect>
    look
        shape: #circle;
        color: (Color gray alpha: 0.1)
]

{ #category : 'cohort counter ' }
PannShellfishPopulation >> averageNumberOfCohortsProbe [

	^ self cohorts size.
]

{ #category : 'charts' }
PannShellfishPopulation >> buildChartBoxPlotX: xCollection y: yCollection [
	
	| x y chart plot |
	
	x := xCollection ifEmpty: [ #(0) ].
	y := yCollection ifEmpty: [ #(0) ].
	
	chart := RSCompositeChart new.
			
	plot := RSBarPlot new x: x y: y.
	plot color: CMColor azure.
	plot barSize: 10.
	chart add: plot.
	
	chart title: 'Distribution des tailles'.
	chart xlabel: 'Taille (mm)'.
	chart ylabel: 'Densité (individus/m²)'.
	
	^ chart
]

{ #category : 'charts' }
PannShellfishPopulation >> buildDensityEvolutionChartX: xCollection y: yCollection [
    | x y chart plot |

    x := xCollection ifEmpty: [ #(0) ].
    y := yCollection ifEmpty: [ #(0) ].

    chart := RSCompositeChart new.
    plot := RSLinePlot new x: x y: y.
    plot color: CMColor azure.
    plot width: 1.5.
    chart add: plot.

    chart title: 'Évolution de la densité de la population'.
    chart xlabel: 'Temps de simulation'.
    chart ylabel: 'Densité (individus/m²)'.

    ^ chart
]

{ #category : 'accessing' }
PannShellfishPopulation >> calendar: aCalendar [

	calendar := aCalendar
]

{ #category : 'ecological methods  ' }
PannShellfishPopulation >> cohortDeath [

	| cohortsToBeKilled densityLimitToKillCohort |
	
	densityLimitToKillCohort := 0.01.
	
	cohortsToBeKilled :=	cohorts select: [ :c | c shellfishDensity < densityLimitToKillCohort ].
	cohortsToBeKilled do: [ :c |
			c die.
			cohorts remove: c ]
]

{ #category : 'accessing' }
PannShellfishPopulation >> cohorts [

	^ cohorts
]

{ #category : 'initial cohorts' }
PannShellfishPopulation >> createInitialCohorts [

    | cohortSizes cohortAges cohortDensities |

    cohortSizes := #(36 34 30 20).
    cohortAges := #(1471 1106 741 376).

    cohortDensities := self initialCohortDensitiesForSare.

    cohorts := OrderedCollection new.

    1 to: cohortSizes size do: [ :i |

        | density newCohort |

        density := cohortDensities at: i.

        "A density of 0 means that this cohort is not present
        in the initial population."

        density > 0 ifTrue: [

            newCohort := self newEntity: PannShellfishCohort.

            newCohort
                population: self;
                shellfishSize: (cohortSizes at: i);
                shellfishAge: (cohortAges at: i);
                shellfishDensity: density.

            cohorts add: newCohort
        ]
    ].
]

{ #category : 'accessing' }
PannShellfishPopulation >> densityOfShellfishes [ 

	^ self numberOfShellfishes / self cell area .
]

{ #category : 'initial cohorts' }
PannShellfishPopulation >> initialCohortDensitiesForSare [

    self sare id = 1 ifTrue: [
        ^ #(0.02 0.26 3.27 43.04)
    ].

    self sare id = 2 ifTrue: [
        ^ #(0 0.02 0.64 16.51)
    ].

    self sare id = 3 ifTrue: [
        ^ #(0 0.02 0.29 4.27)
    ].

    ^ #(0 0 0 0)
]

{ #category : 'initialisation' }
PannShellfishPopulation >> initialize [
    super initialize.
    cohorts := OrderedCollection new.
    densityHistory := OrderedCollection new.
]

{ #category : 'moving' }
PannShellfishPopulation >> moveTo: aCell [

	super moveTo: aCell.
	
	self createInitialCohorts.
]

{ #category : 'accessing' }
PannShellfishPopulation >> numberOfShellfishes [ 

	^ cohorts sum: [ : each | each numberOfShellfishes ].
]

{ #category : 'charts' }
PannShellfishPopulation >> recordDensity [

    densityHistory add: (calendar dayCounter -> self densityOfShellfishes).
]

{ #category : 'ecological methods  ' }
PannShellfishPopulation >> recruit [ 

	| newCohort recruitDensity |
	
	recruitDensity := self sare recruitCapacity.
	
	newCohort := ( self newEntity: PannShellfishCohort )
		population: self;
		shellfishDensity: recruitDensity; "in ind/m²"
		yourself.
		
	cohorts add: newCohort.
]

{ #category : 'ecological methods  ' }
PannShellfishPopulation >> sare [ 

	^ self cell sare.
]

{ #category : 'charts' }
PannShellfishPopulation >> showCharts [
	<action> 
	
	| sortedCohorts chart densityChart |

	sortedCohorts := cohorts asSortedCollection:
		[ :a :b | a shellfishSize < b shellfishSize ].

	chart := self
		buildChartBoxPlotX: (sortedCohorts collect: [ :c | c shellfishSize ] )
		y: (sortedCohorts collect: [ :c | c shellfishDensity ] ).
		
	chart build.
	chart canvas openWithTitle: self asString.
	
	densityChart := self
        buildDensityEvolutionChartX:
            (densityHistory collect: [ :point | point key ])
        y:
            (densityHistory collect: [ :point | point value ]).

    densityChart build.
    densityChart canvas openWithTitle:
        self asString , ' - Évolution de la densité'.
]

{ #category : 'step    ' }
PannShellfishPopulation >> step [ 

	calendar isRecruitDay ifTrue: [ self recruit ].
	self cohortDeath.
	self recordDensity.
]
