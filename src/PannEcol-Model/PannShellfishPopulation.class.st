Class {
	#name : 'PannShellfishPopulation',
	#superclass : 'CMAgent',
	#instVars : [
		'cohorts',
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

{ #category : 'accessing' }
PannShellfishPopulation >> calendar: aCalendar [

	calendar := aCalendar
]

{ #category : 'charts' }
PannShellfishPopulation >> chartDensity [
	"How does my density change?"

	<chart>
	^ CMChart new
		  title: 'Évolution de la densité de la population';
		  lineX: #currentTimeStep y: #densityOfShellfishes;
		  xTitle: 'Temps de simulation';
		  yTitle: 'Densité (individus/m²)';
		  hideLegend;
		  yourself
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

{ #category : 'probes' }
PannShellfishPopulation >> dayOfMonth [

	<probe>
	^ calendar currentDayOfMonth
]

{ #category : 'accessing' }
PannShellfishPopulation >> densityOfShellfishes [ 

	<probe>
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
]

{ #category : 'probes' }
PannShellfishPopulation >> month [

	<probe>
	^ calendar currentMonth
]

{ #category : 'moving' }
PannShellfishPopulation >> moveTo: aCell [

	super moveTo: aCell.
	
	self createInitialCohorts.
]

{ #category : 'cohort counter ' }
PannShellfishPopulation >> numberOfCohorts [

	^ self cohorts size.
]

{ #category : 'probes' }
PannShellfishPopulation >> numberOfFishersOnCell [
	"The fishers who are on my cell"

	<probe>
	^ (self cell occupantsOfClass: PannFisher) size
]

{ #category : 'accessing' }
PannShellfishPopulation >> numberOfShellfishes [ 

	<probe>
	^ cohorts sum: [ : each | each numberOfShellfishes ].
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

{ #category : 'probes' }
PannShellfishPopulation >> sareName [
	"The name of the mudflat where I live"

	<probe>
	^ self sare name
]

{ #category : 'charts' }
PannShellfishPopulation >> showCharts [
	<action> 
	
	| sortedCohorts chart |

	sortedCohorts := cohorts asSortedCollection:
		[ :a :b | a shellfishSize < b shellfishSize ].

	chart := self
		buildChartBoxPlotX: (sortedCohorts collect: [ :c | c shellfishSize ] )
		y: (sortedCohorts collect: [ :c | c shellfishDensity ] ).
		
	chart build.
	chart canvas openWithTitle: self asString.
]

{ #category : 'step    ' }
PannShellfishPopulation >> step [ 

	calendar isRecruitDay ifTrue: [ self recruit ].
	self cohortDeath.
]
