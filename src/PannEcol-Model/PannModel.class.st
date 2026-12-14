Class {
	#name : 'PannModel',
	#superclass : 'CMModel',
	#instVars : [
		'annualPopulationGrowthRate',
		'initialNumberOfFishers',
		'closeSare1',
		'closeSare2',
		'closeSare3',
		'closureDurationSare1',
		'closureDurationSare2',
		'closureDurationSare3',
		'seedingEnabled',
		'seedingSourceSareId',
		'seedingDestinationSareId',
		'totalEarnings',
		'shellfishGrowthRate',
		'recruitmentRateMultiplier',
		'naturalDeathRate',
		'totalFisheableArea',
		'numberOfFishersToAdd',
		'todayTotalEarnings',
		'calendar'
	],
	#category : 'PannEcol-Model',
	#package : 'PannEcol-Model'
}

{ #category : 'as yet unclassified' }
PannModel class >> modelName [

	^ 'Pann'
]

{ #category : 'init  ' }
PannModel >> addShellfishes [


	(self cells select: [ :c | c state = #mudflat ]) do: [ :cell |
		 (self newEntity: PannShellfishPopulation locatedAt: cell) calendar: calendar ].
	

]

{ #category : 'social - population growth' }
PannModel >> annualPopulationGrowthRate [
    <parameterFloatDefault: 0.02> "for instance 0.02 = +2 % per year"

    ^ annualPopulationGrowthRate
]

{ #category : 'social - population growth' }
PannModel >> annualPopulationGrowthRate: aValue [

	annualPopulationGrowthRate := aValue
]

{ #category : 'social - population growth' }
PannModel >> applyAnnualPopulationGrowth [
    | currentPopulation newPopulation numberOfNewFishersToCreate |

    currentPopulation := self numberOfFishers.

    newPopulation :=
        (currentPopulation
            * (1 + self annualPopulationGrowthRate))
            rounded.

    numberOfNewFishersToCreate := newPopulation - currentPopulation.

    numberOfNewFishersToCreate > 0
        ifTrue: [
            self createNewFishers: numberOfNewFishersToCreate
        ].
]

{ #category : 'management - closure' }
PannModel >> applyClosureForSareId: anId [

    | sare |

    sare := (self @@ PannSare)
        detect: [ :each | each id = anId ]
        ifNone: [ ^ self ].

    sare isClosed ifTrue: [ ^ self ].

    sare closeAtDay: calendar dayCounter.
]

{ #category : 'management - closure' }
PannModel >> applyRequestedClosures [

    1 to: 3 do: [ :id |
        (self shouldCloseSareId: id)
            ifTrue: [
                self applyClosureForSareId: id.
                self setCloseSareId: id to: false
            ]
    ]
]

{ #category : 'init  ' }
PannModel >> applyStatesFromMatrix: aMatrix [

	| rows cols value cell |
    rows := aMatrix size.
    cols := (aMatrix first) size.

    1 to: rows do: [ :i |
        1 to: cols do: [ :j |
            cell := self cellAt: i at: j.
            value := (aMatrix at: i) at: j.

            value = 0 ifTrue: [ cell beSea ].
            value = 1 ifTrue: [ cell beVillage ].
				value = 2 ifTrue: [ cell beMudflat ].
				value = 3 ifTrue: [ cell beMangrove ] ] ].
]

{ #category : 'probes ' }
PannModel >> averageDailyEarnings [

<probe>

	| result |

	(self currentTimeStep = 0) ifTrue: [ ^ 0 ].
	(self numberOfFishers = 0) ifTrue: [ ^ 0 ].
    
   result := (totalEarnings / self numberOfFishers / self currentTimeStep) asFloat.

	^ result rounded
]

{ #category : 'probes ' }
PannModel >> averageDailyEarningsOfCurrentTimeStep [

   <probe>

    | result |

    self currentTimeStep = 0 ifTrue: [ ^ 0 ].
    self numberOfFishers = 0 ifTrue: [ ^ 0 ].

    result :=
        ((todayTotalEarnings ifNil: [ 0 ])
            / self numberOfFishers) asFloat.

    ^ result rounded
]

{ #category : 'probes ' }
PannModel >> averageNumberOfCohorts [ 

	<probe>
	
    | pops result |

    pops := self @@ PannShellfishPopulation.
    result := (pops collect: [:pop | pop numberOfCohorts]) average.

	^ result roundTo: 0.1
]

{ #category : 'init 30x30 cells grid' }
PannModel >> buildSareOf30x30CellsGrid [
	
	self releaseAggregateType: PannSare .
	self
		createAggregates: PannSare 
		from: PannPlot
		verifying: [ :aCell | aCell isMudflat ]
		minimumSize: 1.
		
	(self @@ PannSare) do: [ :agg | "self spaceModel meanCompactness: PannSare"
		agg initNeighbourhood ].
	
	self initialiseSareAttributesOf30x30CellsGrid .
	
]

{ #category : 'init 70x70 cells grid' }
PannModel >> buildSareOf70x70CellsGrid [
	
	self releaseAggregateType: PannSare .
	self
		createAggregates: PannSare 
		from: PannPlot
		verifying: [ :aCell | aCell isMudflat ]
		minimumSize: 1.
		
	(self @@ PannSare) do: [ :agg | "self spaceModel meanCompactness: PannSare"
		agg initNeighbourhood ].
	
	self initialiseSareAttributesOf70x70CellsGrid .
	
]

{ #category : 'init game grid' }
PannModel >> buildSareOfGameGrid [
	
	self releaseAggregateType: PannSare .
	self
		createAggregates: PannSare 
		from: PannPlot
		verifying: [ :aCell | aCell isMudflat ]
		minimumSize: 1.
		
	(self @@ PannSare) do: [ :agg | "self spaceModel meanCompactness: PannSare"
		agg initNeighbourhood ].
	
	self initialiseSareAttributesOfGameGrid .
	
]

{ #category : 'init single cell grid' }
PannModel >> buildSareOfSingleCellGrid [
	
	self releaseAggregateType: PannSare .
	self
		createAggregates: PannSare 
		from: PannPlot
		verifying: [ :aCell | aCell isMudflat ]
		minimumSize: 1.
		
	(self @@ PannSare) do: [ :agg | "self spaceModel meanCompactness: PannSare"
		agg initNeighbourhood ].
	
	self initialiseSareAttributesOfSingleCellGrid.
	
]

{ #category : 'init single cell with village grid' }
PannModel >> buildSareOfSingleCellWithVillageGrid [
	
	self releaseAggregateType: PannSare .
	self
		createAggregates: PannSare 
		from: PannPlot
		verifying: [ :aCell | aCell isMudflat ]
		minimumSize: 1.
		
	(self @@ PannSare) do: [ :agg | "self spaceModel meanCompactness: PannSare"
		agg initNeighbourhood ].
	
	self initialiseSareAttributesOfSingleCellWithVillageGrid.
	
]

{ #category : 'init single sare grid' }
PannModel >> buildSareOfSingleSareGrid [
	
	self releaseAggregateType: PannSare .
	self
		createAggregates: PannSare 
		from: PannPlot
		verifying: [ :aCell | aCell isMudflat ]
		minimumSize: 1.
		
	(self @@ PannSare) do: [ :agg | "self spaceModel meanCompactness: PannSare"
		agg initNeighbourhood ].
	
	self initialiseSareAttributesOfSingleSareGrid.
	
]

{ #category : 'probes' }
PannModel >> catchInKgFromSareId: anId [
	"0 when the grid has no such mudflat"

	^ self sares
		  detect: [ :each | each id = anId ]
		  ifFound: [ :sare | sare catchInKg ]
		  ifNone: [ 0 ]
]

{ #category : 'probes' }
PannModel >> catchInKgSare1 [

	<probe>
	^ self catchInKgFromSareId: 1
]

{ #category : 'probes' }
PannModel >> catchInKgSare2 [

	<probe>
	^ self catchInKgFromSareId: 2
]

{ #category : 'probes' }
PannModel >> catchInKgSare3 [

	<probe>
	^ self catchInKgFromSareId: 3
]

{ #category : 'charts' }
PannModel >> chartAvailableBiomass [
	"How much shellfish is there on all the mudflats?"

	<chart>
	^ CMChart new
		  title: 'Total available biomass';
		  lineX: #currentTimeStep y: #totalAvailableFreshBiomass;
		  yTitle: 'Fresh biomass (g)';
		  hideLegend;
		  yourself
]

{ #category : 'charts' }
PannModel >> chartCatch [
	"How much do all the fishers catch each day?"

	<chart>
	^ CMChart new
		  title: 'Catch of all the fishers';
		  lineX: #currentTimeStep y: #freshBiomassOfExtractedShellfish;
		  yTitle: 'Fresh biomass (g/day)';
		  hideLegend;
		  yourself
]

{ #category : 'charts' }
PannModel >> chartCatchByMudflat [
	"How much do the fishers take from each mudflat, day after day?"

	<chart>
	| mudflat1 mudflat2 mudflat3 |
	mudflat1 := CMAreaSeries new
		            x: #currentTimeStep y: #catchInKgSare1;
		            label: 'Mudflat 1';
		            color: self mudflat1Color;
		            yourself.
	mudflat2 := CMAreaSeries new
		            x: #currentTimeStep y: #catchInKgSare2;
		            label: 'Mudflat 2';
		            color: self mudflat2Color;
		            yourself.
	mudflat3 := CMAreaSeries new
		            x: #currentTimeStep y: #catchInKgSare3;
		            label: 'Mudflat 3';
		            color: self mudflat3Color;
		            yourself.
	^ CMChart new
		  title: 'Daily catch from each mudflat';
		  add: mudflat1;
		  add: mudflat2;
		  add: mudflat3;
		  xTitle: 'Day';
		  yTitle: 'Fresh weight (kg)';
		  yourself
]

{ #category : 'charts' }
PannModel >> chartEarnings [
	"How much does a fisher earn per day, today and on average since the start?"

	<chart>
	| today sinceStart |
	today := CMLineSeries new
		         x: #currentTimeStep
		         y: #averageDailyEarningsOfCurrentTimeStep;
		         label: 'Today';
		         yourself.
	sinceStart := CMLineSeries new
		              x: #currentTimeStep y: #averageDailyEarnings;
		              label: 'Average since the start';
		              yourself.
	^ CMChart new
		  title: 'Average daily earnings of a fisher';
		  add: today;
		  add: sinceStart;
		  yTitle: 'Earnings (FCFA)';
		  yourself
]

{ #category : 'charts' }
PannModel >> chartEarningsByPlace [
	"Where does a day of work pay the most?"

	<chart>
	| fishers |
	fishers := CMBoxSeries new
		           x: #place y: #earnings ofAll: PannFisher;
		           color: PannFisher earningsColor;
		           yourself.
	^ CMChart new
		  title: 'What a day pays in each place';
		  add: fishers;
		  lineAtY: 500 label: '';
		  xTitle: 'Dashed line: the wage of a day in the village';
		  yTitle: 'Earnings of a day (FCFA)';
		  hideLegend;
		  yourself
]

{ #category : 'charts' }
PannModel >> chartEarningsByProfile [
	"Which profile of fisher earns the most?"

	<chart>
	| fishers |
	fishers := CMBoxSeries new
		           x: #profileName y: #averageEarnings ofAll: PannFisher;
		           color: PannFisher earningsColor;
		           atShownStep;
		           yourself.
	^ CMChart new
		  title: 'Average daily earnings of each profile';
		  add: fishers;
		  yTitle: 'Earnings per day (FCFA)';
		  hideLegend;
		  yourself
]

{ #category : 'charts' }
PannModel >> chartGrowth [
	"How long does each generation of shellfish grow before it can be fished?"

	<chart>
	| cohorts |
	cohorts := CMLineSeries new
		           x: #currentTimeStep
		           y: #shellfishSize
		           ofAll: PannShellfishCohort;
		           color: PannSare mediumShellfishColor;
		           yourself.
	^ CMChart new
		  title: 'The growth of each generation';
		  add: cohorts;
		  lineAtY: PannFisher minShellfishSize label: '' color: CMColor red;
		  xTitle: 'Day';
		  yTitle: 'Size (mm), fished from the red line';
		  hideLegend;
		  yourself
]

{ #category : 'charts' }
PannModel >> chartInequality [
	"Do all the fishers earn about the same, or do some earn much more than others?"

	<chart>
	| fishers |
	fishers := CMHistogramSeries new
		           x: #averageEarnings ofAll: PannFisher;
		           color: PannFisher earningsColor;
		           atShownStep;
		           yourself.
	^ CMChart new
		  title: 'How earnings are spread among the fishers';
		  add: fishers;
		  xTitle: 'Average earnings per day (FCFA)';
		  yTitle: 'Fishers';
		  hideLegend;
		  yourself
]

{ #category : 'charts' }
PannModel >> chartNumberOfFishers [
	"How does the number of fishers grow?"

	<chart>
	^ CMChart new
		  title: 'Number of fishers';
		  lineX: #currentTimeStep y: #numberOfFishers;
		  yTitle: 'Fishers';
		  hideLegend;
		  yourself
]

{ #category : 'charts' }
PannModel >> chartPlaces [
	"Where do the fishers spend their days?"

	<chart>
	| fishers |
	fishers := CMAreaSeries new
		           x: #currentTimeStep y: #place ofAll: PannFisher;
		           category: 'Mudflat 1' color: self mudflat1Color;
		           category: 'Mudflat 2' color: self mudflat2Color;
		           category: 'Mudflat 3' color: self mudflat3Color;
		           category: 'Village'
		           color: (Color fromHexString: 'E4DFD6');
		           yourself.
	^ CMChart new
		  title: 'Where the fishers spend the day';
		  add: fishers;
		  xTitle: 'Day';
		  yTitle: 'Fishers';
		  yourself
]

{ #category : 'charts' }
PannModel >> chartProfilesByPlace [
	"Which fishers are on each mudflat at the shown step?"

	<chart>
	| fishers |
	fishers := CMBarSeries new
		           x: #place y: #profileName ofAll: PannFisher;
		           atShownStep;
		           yourself.
	PannFisherProfile subclasses do: [ :each |
			| profile |
			profile := each new.
			fishers category: profile name color: profile color ].
	^ CMChart new
		  title: 'Who is where at the shown step';
		  add: fishers;
		  yTitle: 'Fishers';
		  yourself
]

{ #category : 'charts' }
PannModel >> chartShellfishDensity [
	"How does the stock of each mudflat change?"

	<chart>
	| mudflat1 mudflat2 mudflat3 |
	mudflat1 := CMLineSeries new
		            x: #currentTimeStep y: #shellfishDensitySare1;
		            label: 'Mudflat 1';
		            color: self mudflat1Color;
		            yourself.
	mudflat2 := CMLineSeries new
		            x: #currentTimeStep y: #shellfishDensitySare2;
		            label: 'Mudflat 2';
		            color: self mudflat2Color;
		            yourself.
	mudflat3 := CMLineSeries new
		            x: #currentTimeStep y: #shellfishDensitySare3;
		            label: 'Mudflat 3';
		            color: self mudflat3Color;
		            yourself.
	^ CMChart new
		  title: 'Shellfish density';
		  add: mudflat1;
		  add: mudflat2;
		  add: mudflat3;
		  yTitle: 'Density (ind/m²)';
		  yourself
]

{ #category : 'charts' }
PannModel >> chartStockBySize [
	"How do the shellfish born in December grow up, and how many are left when they are large?"

	<chart>
	| small medium large |
	large := CMAreaSeries new
		         x: #currentTimeStep y: #millionsOfLargeShellfish;
		         label: '25 mm and more';
		         color: PannSare largeShellfishColor;
		         yourself.
	medium := CMAreaSeries new
		          x: #currentTimeStep y: #millionsOfMediumShellfish;
		          label: '15 to 24 mm';
		          color: PannSare mediumShellfishColor;
		          yourself.
	small := CMAreaSeries new
		         x: #currentTimeStep y: #millionsOfSmallShellfish;
		         label: 'Under 15 mm';
		         color: PannSare smallShellfishColor;
		         yourself.
	^ CMChart new
		  title: 'The stock by size';
		  add: large;
		  add: medium;
		  add: small;
		  xTitle: 'Day';
		  yTitle: 'Millions of shellfish';
		  yourself
]

{ #category : 'management - closure' }
PannModel >> closeSare1 [
	<parameterBooleanDefault: false>

	^ closeSare1
]

{ #category : 'management - closure' }
PannModel >> closeSare1: aBoolean [

	closeSare1 := aBoolean
]

{ #category : 'management - closure' }
PannModel >> closeSare2 [
	<parameterBooleanDefault: false>

	^ closeSare2
]

{ #category : 'management - closure' }
PannModel >> closeSare2: aBoolean [

	closeSare2 := aBoolean
]

{ #category : 'management - closure' }
PannModel >> closeSare3 [
	<parameterBooleanDefault: false>

	^ closeSare3
]

{ #category : 'management - closure' }
PannModel >> closeSare3: aBoolean [

	closeSare3 := aBoolean
]

{ #category : 'management - closure' }
PannModel >> closureDurationForSareId: anId [

    anId = 1 ifTrue: [ ^ self closureDurationSare1 ].
    anId = 2 ifTrue: [ ^ self closureDurationSare2 ].
    anId = 3 ifTrue: [ ^ self closureDurationSare3 ].

    ^ 0
]

{ #category : 'management - closure' }
PannModel >> closureDurationSare1 [
	<parameterIntegerDefault: 30>

	^ closureDurationSare1
]

{ #category : 'management - closure' }
PannModel >> closureDurationSare1: anInteger [

	closureDurationSare1 := anInteger
]

{ #category : 'management - closure' }
PannModel >> closureDurationSare2 [
	<parameterIntegerDefault: 30>

	^ closureDurationSare2
]

{ #category : 'management - closure' }
PannModel >> closureDurationSare2: anInteger [

	closureDurationSare2 := anInteger
]

{ #category : 'management - closure' }
PannModel >> closureDurationSare3 [
	<parameterIntegerDefault: 30>

	^ closureDurationSare3
]

{ #category : 'management - closure' }
PannModel >> closureDurationSare3: anInteger [

	closureDurationSare3 := anInteger
]

{ #category : 'accessing' }
PannModel >> cohorts [

	^ self @@ PannShellfishCohort
]

{ #category : 'social - population growth' }
PannModel >> createNewFishers: aNumber [
	"Create aNumber fishers on village cells and give them the calendar, and the mudflats and village cells they work on"

	| villageCells fishers |
	aNumber > 0 ifFalse: [ ^ self ].
	
	villageCells := self cells select: [ :c | c state = #village ].
	
	fishers := self
		 create: aNumber
		 randomlyLocatedEntitiesOfClass: PannFisher
		 constrainedBy: [ :aCell | aCell state = #village ].
		
	fishers do: [ :fisher |
		fisher
			calendar: calendar;
			sares: self sares;
			villageCells: villageCells ]
]

{ #category : 'time   ' }
PannModel >> dayCounter [

	^ calendar dayCounter
]

{ #category : 'probes ' }
PannModel >> densityOfShellfishInFirstCohort [

<probe>
    
    | cohorts result |
    cohorts := (self @@ PannShellfishCohort).
 
 	result := cohorts
        ifEmpty: [ 0 ]
        ifNotEmpty: [ cohorts first shellfishDensity ].

	^result roundTo: 0.01
]

{ #category : 'probes ' }
PannModel >> densityOfShellfishInFirstPopulation [

<probe>
    
    | population result |
    population := (self @@ PannShellfishPopulation ).
 
 	result := population 
        ifEmpty: [ 0 ]
        ifNotEmpty: [ population first densityOfShellfishes ].

	^result roundTo: 0.01
]

{ #category : 'accessing' }
PannModel >> fishers [

	^ self @@ PannFisher
]

{ #category : 'probes ' }
PannModel >> freshBiomassOfExtractedShellfish [

<probe>
    
    | fishers result |
    fishers := self @@ PannFisher.

    result := fishers sum: [ :f | f freshBiomassOfExtractedShellfishToday ifNil: [ 0 ] ].

	^result roundTo: 0.01
]

{ #category : 'init 30x30 cells grid' }
PannModel >> init30x30CellsGrid [
	"This method is used to define the initial environment of a simulation. It will be executed once when the simulation is initialized."

	<init>
	
	self initCommon.
	
	"create grid"
	self
		createGridNumberOfRows: 30
		numberOfColumns: 30
		neighbourhood: 6
		closed: true.
		
 	self applyStatesFromMatrix: self stateMatrixOf30x30CellsGrid .
	
	self buildSareOf30x30CellsGrid.
	self addShellfishes.	
	self setCellAreaFromTotalFishableArea.
	self createNewFishers: initialNumberOfFishers

]

{ #category : 'init 70x70 cells grid' }
PannModel >> init70x70CellsGrid [
	"This method is used to define the initial environment of a simulation. It will be executed once when the simulation is initialized."

	<init>
	
	self initCommon.
	
	"create grid"
	self
		createGridNumberOfRows: 70
		numberOfColumns: 70
		neighbourhood: 6
		closed: true.
		
 	self applyStatesFromMatrix: self stateMatrixOf70x70CellsGrid .
		
	self buildSareOf70x70CellsGrid.
	self addShellfishes.	
	self setCellAreaFromTotalFishableArea.
	self createNewFishers: initialNumberOfFishers

]

{ #category : 'init  ' }
PannModel >> initCommon [
	"A method that will be run by all init methods. It does not have the <init> pragma because it is not a standalone init method and can not be used to initialize the simulation on its own"
	
	calendar := self newEntity: PannCalendar
]

{ #category : 'init game grid' }
PannModel >> initGameGrid [
	"This method is used to define the initial environment of a simulation. It will be executed once when the simulation is initialized."

	<init>
	<perspective: #perspectiveFishers>
	
	self initCommon.
	self makeAgentsScatteredInCells.
	
	"create grid"
	self
		createGridNumberOfRows: 9
		numberOfColumns: 9
		neighbourhood: 6
		closed: true.
		
 	self applyStatesFromMatrix: self stateMatrixOfGameGrid .

	self buildSareOfGameGrid.
	self addShellfishes.
	self setCellAreaFromTotalFishableArea.
	self createNewFishers: initialNumberOfFishers
]

{ #category : 'init single cell grid' }
PannModel >> initSingleCellGrid [
	"This method is used to define the initial environment of a simulation. It will be executed once when the simulation is initialized."

	<init>
	
	self initCommon.
	
	"create grid"
	self
		createGridNumberOfRows: 1
		numberOfColumns: 1
		neighbourhood: 6
		closed: true.
		
 	self applyStatesFromMatrix: self stateMatrixOfSingleCellGrid.
	
	self buildSareOfSingleCellGrid.
	self addShellfishes.	
	self setCellAreaFromTotalFishableArea.
]

{ #category : 'init single cell with village grid' }
PannModel >> initSingleCellWithVillageGrid [
	"This method is used to define the initial environment of a simulation. It will be executed once when the simulation is initialized."

	<init>
	
	self initCommon.
	
	"create grid"
	self
		createGridNumberOfRows: 1
		numberOfColumns: 2
		neighbourhood: 6
		closed: true.
		
 	self applyStatesFromMatrix: self stateMatrixOfSingleCellWithVillageGrid.
	
	self buildSareOfSingleCellWithVillageGrid. 
	self addShellfishes.	
	self setCellAreaFromTotalFishableArea.
	self createNewFishers: initialNumberOfFishers

]

{ #category : 'init single sare grid' }
PannModel >> initSingleSareGrid [
	"This method is used to define the initial environment of a simulation. It will be executed once when the simulation is initialized."
	
	<init>
	
	self initCommon.
	
	"create grid"
	self
		createGridNumberOfRows: 5
		numberOfColumns: 5
		neighbourhood: 6
		closed: true.
		
 	self applyStatesFromMatrix: self stateMatrixOfSingleSareGrid.
	
	self buildSareOfSingleSareGrid. 
	self addShellfishes.	
	self setCellAreaFromTotalFishableArea.
	self createNewFishers: initialNumberOfFishers.

]

{ #category : 'init  ' }
PannModel >> initialNumberOfFishers [
	<parameterFloatDefault: 100>

    ^ initialNumberOfFishers
]

{ #category : 'init  ' }
PannModel >> initialNumberOfFishers: aValue [

	initialNumberOfFishers := aValue
]

{ #category : 'init 30x30 cells grid' }
PannModel >> initialiseSareAttributesOf30x30CellsGrid [

	| sare |
	
	sare := ( self @@ PannSare ) detect: [ :each | each id = 1]. 
	sare name: '1'.
	sare recruitCapacity: 100 * recruitmentRateMultiplier. 
	sare naturalDeathRate: naturalDeathRate.
	sare growthRate: shellfishGrowthRate.
	sare maxShellfishLength: 38.
	
	sare := ( self @@ PannSare ) detect: [ :each | each id = 2]. 
	sare name: '2'.
	sare recruitCapacity: 40 * recruitmentRateMultiplier. 
	sare naturalDeathRate: naturalDeathRate.
	sare growthRate: shellfishGrowthRate.
	sare maxShellfishLength: 38.
	
	sare := ( self @@ PannSare ) detect: [ :each | each id = 3]. 
	sare name: '3'.
	sare recruitCapacity: 10 * recruitmentRateMultiplier. 
	sare naturalDeathRate: naturalDeathRate.
	sare growthRate: shellfishGrowthRate.
	sare maxShellfishLength: 38.

]

{ #category : 'init 70x70 cells grid' }
PannModel >> initialiseSareAttributesOf70x70CellsGrid [

	| sare |
	
	sare := ( self @@ PannSare ) detect: [ :each | each id = 1]. 
	sare name: '1'.
	sare recruitCapacity: 100 * recruitmentRateMultiplier. 
	sare naturalDeathRate: naturalDeathRate.
	sare growthRate: shellfishGrowthRate.
	sare maxShellfishLength: 38.
	
	sare := ( self @@ PannSare ) detect: [ :each | each id = 2]. 
	sare name: '2'.
	sare recruitCapacity: 40 * recruitmentRateMultiplier. 
	sare naturalDeathRate: naturalDeathRate.
	sare growthRate: shellfishGrowthRate.
	sare maxShellfishLength: 38.
	
	sare := ( self @@ PannSare ) detect: [ :each | each id = 3]. 
	sare name: '3'.
	sare recruitCapacity: 10 * recruitmentRateMultiplier. 
	sare naturalDeathRate: naturalDeathRate.
	sare growthRate: shellfishGrowthRate.
	sare maxShellfishLength: 38.
	
]

{ #category : 'init game grid' }
PannModel >> initialiseSareAttributesOfGameGrid [

	| sares sare |
	
	sares := self @@ PannSare.
	
	sare := sares first. 
	sare name: '1'.
	sare recruitCapacity: 100 * recruitmentRateMultiplier. 
	sare naturalDeathRate: naturalDeathRate.
	sare growthRate: shellfishGrowthRate.
	sare maxShellfishLength: 38.
	
	sare := sares second. 
	sare name: '2'.
	sare recruitCapacity: 40 * recruitmentRateMultiplier. 
	sare naturalDeathRate: naturalDeathRate.
	sare growthRate: shellfishGrowthRate.
	sare maxShellfishLength: 38.
	
	sare := sares third. 
	sare name: '3'.
	sare recruitCapacity: 10 * recruitmentRateMultiplier. 
	sare naturalDeathRate: naturalDeathRate.
	sare growthRate: shellfishGrowthRate.
	sare maxShellfishLength: 38.
]

{ #category : 'init single cell grid' }
PannModel >> initialiseSareAttributesOfSingleCellGrid [

	| sare |
	
	sare := ( self @@ PannSare ) detect: [ :each | each id = 1]. 
	sare name: 'amacala 1'.
	sare recruitCapacity: 50 * recruitmentRateMultiplier.
	sare naturalDeathRate: naturalDeathRate.
	sare growthRate: shellfishGrowthRate.
	sare maxShellfishLength: 38.
]

{ #category : 'init single cell with village grid' }
PannModel >> initialiseSareAttributesOfSingleCellWithVillageGrid [

	| sare |
	
	sare := ( self @@ PannSare ) detect: [ :each | each id = 1]. 
	sare name: 'amacala 1'.
	sare recruitCapacity: 50 * recruitmentRateMultiplier. 
	sare naturalDeathRate: naturalDeathRate.
	sare growthRate: shellfishGrowthRate.
	sare maxShellfishLength: 38.
]

{ #category : 'init single sare grid' }
PannModel >> initialiseSareAttributesOfSingleSareGrid [

	| sare |
	
	sare := ( self @@ PannSare ) detect: [ :each | each id = 1]. 
	sare name: 'amacala 1'.
	sare recruitCapacity: 50 * recruitmentRateMultiplier.
	sare naturalDeathRate: naturalDeathRate.
	sare growthRate: shellfishGrowthRate.
	sare maxShellfishLength: 38.
]

{ #category : 'initialization' }
PannModel >> initialize [

	super initialize. 
	
	totalEarnings := 0.
	todayTotalEarnings := 0.
]

{ #category : 'management - seeding' }
PannModel >> isSeedingDay [
	"Seeding was requested and today is the first day when it can be done: fishing is allowed and the source mudflat is open"

	| source |
	self seedingEnabled ifFalse: [ ^ false ].
	calendar isFishingPeriod ifFalse: [ ^ false ].

	source := self seedingSareForId: self seedingSourceSareId.
	source = (self seedingSareForId: self seedingDestinationSareId) ifTrue: [ ^ false ].

	^ source isClosed not
]

{ #category : 'probes' }
PannModel >> millionsOfLargeShellfish [
	"25 mm and more"

	<probe>
	^ self sares sum: #millionsOfLargeShellfish
]

{ #category : 'probes' }
PannModel >> millionsOfMediumShellfish [
	"From 15 to 24 mm"

	<probe>
	^ self sares sum: #millionsOfMediumShellfish
]

{ #category : 'probes' }
PannModel >> millionsOfSmallShellfish [
	"Under 15 mm"

	<probe>
	^ self sares sum: #millionsOfSmallShellfish
]

{ #category : 'charts' }
PannModel >> mudflat1Color [

	^ CMColor orange
]

{ #category : 'charts' }
PannModel >> mudflat2Color [

	^ CMColor purple
]

{ #category : 'charts' }
PannModel >> mudflat3Color [

	^ CMColor tiffanyBlue
]

{ #category : 'ecol - natural mortality' }
PannModel >> naturalDeathRate [
    <parameterFloatDefault: 0.00219>

	^ naturalDeathRate
]

{ #category : 'ecol - natural mortality' }
PannModel >> naturalDeathRate: aValue [

	naturalDeathRate := aValue
]

{ #category : 'probes ' }
PannModel >> numberOfExtractedShellfish [

<probe>
    
    | fishers result |
    fishers := self @@ PannFisher.

    result := fishers sum: [ :f | f numberOfExtractedShellfishToday ifNil: [ 0 ] ].

	^result rounded
]

{ #category : 'probes ' }
PannModel >> numberOfFishers [

    <probe>
    ^ (self @@ PannFisher) size
]

{ #category : 'social - add fishers' }
PannModel >> numberOfFishersToAdd [
    <parameterIntegerDefault: 0>
    ^ numberOfFishersToAdd
]

{ #category : 'social - add fishers' }
PannModel >> numberOfFishersToAdd: aValue [

	numberOfFishersToAdd := aValue
]

{ #category : 'probes ' }
PannModel >> numberOfShellfishInFirstCohort [

<probe>
    
    | cohorts result |
    cohorts := (self @@ PannShellfishCohort).
 
 	result := cohorts
        ifEmpty: [ 0 ]
        ifNotEmpty: [ cohorts first numberOfShellfishes ].

	^ result rounded
]

{ #category : 'probes ' }
PannModel >> numberOfShellfishInFirstPopulation [

<probe>
    
    | population result |
    population := (self @@ PannShellfishPopulation ).
 
 	result := population 
        ifEmpty: [ 0 ]
        ifNotEmpty: [ population first numberOfShellfishes ].

	^result rounded
]

{ #category : 'perspectives' }
PannModel >> perspectiveFishers [
	"Who is fishing today, and who works in the village?"

	<perspective>
	^ CMPerspective new
		  show: PannPlot as: #aspectDefault:;
		  show: PannFisher as: #aspectImageFisher:;
		  yourself
]

{ #category : 'perspectives' }
PannModel >> perspectiveProfiles [
	"Where do the fishers of each profile go?"

	<perspective>
	^ CMPerspective new
		  show: PannPlot as: #aspectDefault:;
		  show: PannFisher as: #aspectProfile:;
		  yourself
]

{ #category : 'perspectives' }
PannModel >> perspectiveStock [
	"Where are the shellfish?"

	<perspective>
	^ CMPerspective new
		  show: PannPlot as: #aspectDensityOfPopulationWithCohortDetail:;
		  hide: PannFisher;
		  yourself
]

{ #category : 'accessing' }
PannModel >> populations [

	^ self @@ PannShellfishPopulation
]

{ #category : 'ecol - recruitment rate' }
PannModel >> recruitmentRateMultiplier [
    <parameterFloatDefault: 1>

	^ recruitmentRateMultiplier
]

{ #category : 'ecol - recruitment rate' }
PannModel >> recruitmentRateMultiplier: aValue [

	recruitmentRateMultiplier := aValue.
	
	self updateSareBiologicalParameters.
]

{ #category : 'init  ' }
PannModel >> sareNamed: aString [
"to access a sare by his name"

	^ self sares detect: [ :each | each name = aString ]
]

{ #category : 'init  ' }
PannModel >> sares [

	^ self @@ PannSare
]

{ #category : 'management - seeding' }
PannModel >> seed [
	"All fishers transfer their catch of the day from the source to the destination mudflat. The request is then switched off, so that seeding happens only once"

	| source destination |
	source := self seedingSareForId: self seedingSourceSareId.
	destination := self seedingSareForId: self seedingDestinationSareId.

	self askAll: PannFisher toDo: [ :fisher |
		fisher seedFrom: source to: destination ].

	self seedingEnabled: false
]

{ #category : 'management - seeding' }
PannModel >> seedingDestinationSareId [
    <parameterIntegerDefault: 0>

	^ seedingDestinationSareId
]

{ #category : 'management - seeding' }
PannModel >> seedingDestinationSareId: anInteger [

	seedingDestinationSareId := anInteger
]

{ #category : 'management - seeding' }
PannModel >> seedingEnabled [
    <parameterBooleanDefault: false>

    ^ seedingEnabled
]

{ #category : 'management - seeding' }
PannModel >> seedingEnabled: aBoolean [

    seedingEnabled := aBoolean
]

{ #category : 'management - seeding' }
PannModel >> seedingSareForId: aSareId [
    
^ (self @@ PannSare)
        detect: [ :each | each id = aSareId ]
        ifNone: [ self error: ('There is no sare with id: ', aSareId asString) ]
]

{ #category : 'management - seeding' }
PannModel >> seedingSourceSareId [
    <parameterIntegerDefault: 0>

    ^ seedingSourceSareId
]

{ #category : 'management - seeding' }
PannModel >> seedingSourceSareId: anInteger [

    seedingSourceSareId := anInteger
]

{ #category : 'init  ' }
PannModel >> setCellAreaFromTotalFishableArea [

    | mudflatCells cellArea |

    mudflatCells := self cells select: [ :cell |
        cell isMudflat
    ].

    mudflatCells ifEmpty: [ ^ self ].

    cellArea := totalFisheableArea / mudflatCells size.

    mudflatCells do: [ :cell |
        cell area: cellArea
    ].
]

{ #category : 'management - closure' }
PannModel >> setCloseSareId: anId to: aBoolean [

    anId = 1 ifTrue: [
        self closeSare1: aBoolean.
        ^ self
    ].

    anId = 2 ifTrue: [
        self closeSare2: aBoolean.
        ^ self
    ].

    anId = 3 ifTrue: [
        self closeSare3: aBoolean.
        ^ self
    ].
]

{ #category : 'probes ' }
PannModel >> shellfishDensitySare1 [
    <probe>

    | sare totalIndividuals totalArea result |

    sare := (self @@ PannSare)
        detect: [ :each | each id = 1 ]
        ifNone: [ ^ 0 ].

    totalIndividuals := 0.
    totalArea := 0.

    sare plots do: [ :cell |
        | population |
        population := cell shellfishPopulation.

        totalArea := totalArea + cell area.

        population cohorts do: [ :cohort |
            totalIndividuals := totalIndividuals
                + (cohort shellfishDensity * cell area)
        ]
    ].

    totalArea = 0 ifTrue: [ ^ 0 ].
    
	result := totalIndividuals / totalArea.
	
	^result roundTo: 0.01

]

{ #category : 'probes ' }
PannModel >> shellfishDensitySare2 [
    <probe>

    | sare totalIndividuals totalArea result |

    sare := (self @@ PannSare)
        detect: [ :each | each id = 2 ]
        ifNone: [ ^ 0 ].

    totalIndividuals := 0.
    totalArea := 0.

    sare plots do: [ :cell |
        | population |
        population := cell shellfishPopulation.

        totalArea := totalArea + cell area.

        population cohorts do: [ :cohort |
            totalIndividuals := totalIndividuals
                + (cohort shellfishDensity * cell area)
        ]
    ].

    totalArea = 0 ifTrue: [ ^ 0 ].
    
	result := totalIndividuals / totalArea.
	
	^result roundTo: 0.01

]

{ #category : 'probes ' }
PannModel >> shellfishDensitySare3 [
    <probe>

    | sare totalIndividuals totalArea result |

    sare := (self @@ PannSare)
        detect: [ :each | each id = 3 ]
        ifNone: [ ^ 0 ].

    totalIndividuals := 0.
    totalArea := 0.

    sare plots do: [ :cell |
        | population |
        population := cell shellfishPopulation.

        totalArea := totalArea + cell area.

        population cohorts do: [ :cohort |
            totalIndividuals := totalIndividuals
                + (cohort shellfishDensity * cell area)
        ]
    ].

    totalArea = 0 ifTrue: [ ^ 0 ].
    
	result := totalIndividuals / totalArea.

	^result roundTo: 0.01

]

{ #category : 'ecol - shellfish growth' }
PannModel >> shellfishGrowthRate [
    <parameterFloatDefault: 0.00203>

    ^ shellfishGrowthRate
]

{ #category : 'ecol - shellfish growth' }
PannModel >> shellfishGrowthRate: aValue [

	shellfishGrowthRate := aValue.
	
	self updateSareBiologicalParameters.
	
]

{ #category : 'management - closure' }
PannModel >> shouldCloseSareId: anId [

    anId = 1 ifTrue: [ ^ self closeSare1 ].
    anId = 2 ifTrue: [ ^ self closeSare2 ].
    anId = 3 ifTrue: [ ^ self closeSare3 ].

    ^ false
]

{ #category : 'probes ' }
PannModel >> sizeOfShellfishInFirstCohort [

<probe>
    
    | cohorts result |
    cohorts := (self @@ PannShellfishCohort).
 
 	result := cohorts
        ifEmpty: [ 0 ]
        ifNotEmpty: [ cohorts first shellfishSize ].

	^result rounded
]

{ #category : 'init 30x30 cells grid' }
PannModel >> stateMatrixOf30x30CellsGrid [
    "Returns a sample map : 0 = sea, 1 = village, 2 = mudflat, 3 = mangrove."

    ^ #(
		(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3)
		(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3)
		(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3)
		(0 0 0 0 2 2 2 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3)
		(0 0 0 0 2 2 2 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 0)
		(0 0 0 0 2 2 2 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 0 0 0 3)
		(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 0 3 3 3)
		(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 0 3 0 0 3 3 3 3)
		(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 0 0 0 3 3 3 3 3)
		(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 3 3 3 3 3)
		(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 3 3 3 3 3)
		(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 0 0 0 3 3 3 3 3)
		(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 0 3 3 0 0 3 3 3)
		(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 0 3 3 3 0 3 3 3)
		(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 0 0 3 3 3 0 3 3 3)
		(0 0 0 0 0 0 0 0 0 0 0 0 0 2 2 0 0 0 3 3 0 3 3 3 3 3 3 3 3 3)
		(0 0 0 0 0 0 0 0 0 0 0 0 0 0 2 2 0 0 0 0 0 0 3 3 3 3 3 3 3 3)
		(0 0 0 0 0 0 0 0 0 0 0 0 0 1 2 2 0 0 0 0 0 0 0 3 3 3 0 3 3 3)
		(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 0 0 0 0 0 0 0 0 0)
		(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 0 0 0 0 0 0 0 0 3)
		(0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 0 0 3 3 3 3 3 3 3 0 3 3 3 3 3)
		(0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 0 0 0 3 3 3 3 3 3 0 0 3 3 3 3)
		(0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 0 0 3 3 3 3 3 3 3 0 3 3 3 3)
		(0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 0 0 0 0 3 3 3 3 3 3 3 3 3 3)
		(0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 0 0 0 0 0 0 3 3 3 3 3 3 3 3)
		(0 0 0 0 0 0 0 0 0 3 3 0 0 3 3 3 3 0 0 0 0 0 0 0 0 0 3 3 3 0)
		(0 0 0 0 0 0 0 3 3 0 0 0 3 0 3 3 3 3 3 3 0 0 0 0 0 2 0 0 0 0)
		(0 0 0 0 3 3 3 3 3 3 3 3 3 0 3 3 3 3 3 3 3 0 0 0 2 2 0 0 0 3)
		(0 0 3 3 3 3 3 3 3 3 3 3 3 3 0 3 0 3 3 3 3 3 3 3 0 0 0 3 3 3)
		(0 3 3 3 3 3 3 3 3 3 3 3 3 3 0 0 3 3 3 3 3 3 3 3 3 3 3 3 3 3)
    )
]

{ #category : 'init 70x70 cells grid' }
PannModel >> stateMatrixOf70x70CellsGrid [
    "Returns a sample map : 0 = sea, 1 = village, 2 = mudflat, 3 = mangrove."

    ^ #(
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 0 0 0 0 0)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 0 0 0 0)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 0 0 0 0 0 0)
	(0 0 0 0 0 0 0 0 0 2 2 2 2 2 2 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3)
	(0 0 0 0 0 0 0 0 0 2 2 2 2 2 2 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3)
	(0 0 0 0 0 0 0 0 0 2 2 2 2 2 2 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3)
	(0 0 0 0 0 0 0 0 0 2 2 2 2 2 2 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 3)
	(0 0 0 0 0 0 0 0 0 2 2 2 2 2 2 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 3 3 3)
	(0 0 0 0 0 0 0 0 0 2 2 2 2 2 2 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 3 3 3 3 3)
	(0 0 0 0 0 0 0 0 0 2 2 2 2 2 2 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 3 3 3 3 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 0 0 3 3 3 3 3 3 3 3 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 0 0 3 3 3 3 0 3 0 0 3 3 3 3 3 0 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 0 3 3 3 3 0 3 3 0 3 3 0 0 0 3 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 0 0 3 3 0 3 3 3 0 3 0 3 3 3 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 3 3 0 3 0 3 3 3 3 0 0 3 3 3 3 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 3 3 3 3 0 0 3 3 3 3 3 3 3 3 3 3 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 0 0 3 3 3 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 0 0 0 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 0 3 0 0 0 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 0 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 0 0 3 3 0 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 0 0 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 0 3 3 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 0 0 0 3 3 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 0 3 3 3 3 3 0 0 0)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 0 0 3 3 3 3 3 3 3 3 3 3 0 3 3 0 0 0 0 0 0)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 1 3 3 3 3 3 3 3 3 3 3 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 0 0 0 0 0 0 0 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 2 2 2 2 2 2 0 0 0 3 3 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 2 2 2 2 2 2 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 2 2 2 2 2 2 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 3 0 3 3 3 3 0 0 3 3 3 3 3 3 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 2 2 2 2 2 2 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 0 3 3 3 3 3 0 3 3 3 3 3 3 3 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 2 2 2 2 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 3 0 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 3 0 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 0 0 0 0 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 0 3 3 3 3 3 3 3 3 3 0 0 3 3 3 3 3 3 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 0 0 0 3 3 3 3 3 3 0 0 3 0 3 3 3 3 3 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 3 3 3 3 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 3 0 3 3 3 3 3 3 3 3 3 0 3 0 0 0 0 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 3 3 3 3 3 0 0 0 0 0 0 0 3 3 3 3 3 3 3 3 0 3 3 3 3 3 3 3 3 3 3 0 0 3 3 0 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 3 3 3 3 3 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 3 0 3 3 3 3 3 3 3 3 3 3 3 3 3 3 0 3 0 0)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 3 3 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 3 3 0 3 3 3 3 3 3 3 3 3 3 3 3 3 0 3 0 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 3 0 3 3 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 0 0 3 3 3 3 3 3 3 3 3 3 3 3 3 3 0 0 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 3 0 3 3 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 0 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 0 0 0 3 3 3 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 0 0 0 0 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 0 3 3 3 3 3 3 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 3 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 0 3 3 3 3 3 3 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 0 0 0 0 3 3 3 3 3 3 3 3 3 3 3 3 0 0 0 0 0 0 3 3 3 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 0 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 0 0 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 0 0 0 0 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 0 0 0 0 0 0 0 0 0 2 2 2 0 0 0 0 0 3 3 3 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 0 3 3 3 0 0 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 0 0 0 0 0 0 0 2 2 2 2 2 0 0 0 0 0 3 3 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 3 3 3 0 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 0 0 0 0 0 0 2 2 2 2 2 2 0 0 0 0 0 0 3 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 3 3 3 0 3 3 3 0 0 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0)
	(0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 0 3 3 0 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0)
	(0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 0 0 0 0 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 0 3 3 3 3 3 3 3 3 3 3)
	(0 0 0 0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 0 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 0 3 3 3 3 3 3 3 3 3 3)
	(0 0 0 0 0 0 0 0 0 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 0 0 0 0 0 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 0 0 3 3 3 3 3 3 3 3 3)
	(0 0 0 0 0 0 0 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 0 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 0 3 3 3 3 3 3 3 3)
	(0 0 3 3 3 3 0 0 0 0 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 0 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 0 0 3 3 3 3 3 3 3)
	(0 3 3 3 3 3 3 3 3 0 0 0 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 0 0 0 0 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 0 3 3 3 3 3 3)
	(0 3 3 3 3 3 3 3 3 3 3 0 0 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 0 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3)
	)
]

{ #category : 'init game grid' }
PannModel >> stateMatrixOfGameGrid [
    "Returns a sample map : 0 = sea, 1 = village, 2 = mudflat, 3 = mangrove."
	"9x9 grid"

    ^ #(
		(0 0 0 0 0 0 0 0 3)
		(0 2 2 0 0 0 0 3 3)
		(0 0 2 0 0 0 3 0 3)
		(0 0 0 0 0 3 3 3 3)
		(0 0 0 0 1 0 0 3 3)
		(0 0 0 2 2 0 0 3 3)
		(0 0 3 0 0 0 0 0 3)
		(0 3 0 3 3 0 2 0 3)
		(3 3 3 3 3 3 0 0 3)
    )
]

{ #category : 'init single cell grid' }
PannModel >> stateMatrixOfSingleCellGrid [
    "Returns a sample map : 0 = sea, 1 = village, 2 = mudflat, 3 = mangrove."

    ^ #(
		(2)
    )
]

{ #category : 'init single cell with village grid' }
PannModel >> stateMatrixOfSingleCellWithVillageGrid [
    "Returns a sample map : 0 = sea, 1 = village, 2 = mudflat, 3 = mangrove."

    ^ #(
		(2 1)
    )
]

{ #category : 'init single sare grid' }
PannModel >> stateMatrixOfSingleSareGrid [
    "Returns a sample map : 0 = sea, 1 = village, 2 = mudflat, 3 = mangrove."

    ^ #(
		(0 0 0 0 0)
		(0 1 2 0 0)
		(0 2 2 0 3)
		(0 0 0 0 3)
		(0 0 0 3 3)
    )
]

{ #category : 'step  ' }
PannModel >> step [

	<control>
	
	"time steps"
	calendar updateDate.
	
	"managment steps"
	self updateFishersPopulation.
	self applyRequestedClosures.
    self updateClosures.
	
	"agents steps"	
	self askInOrder: PannShellfishCohort toDo: #step.
	self askInOrder: PannShellfishPopulation toDo: #step.
	self isSeedingDay
		ifTrue: [ self seed ]
		ifFalse: [ self askAll: PannFisher toDo: #step ].
	
	"collect data"
	totalEarnings := totalEarnings + (self fishers sum: #dailyEarnings).
	todayTotalEarnings := self fishers sum: #dailyEarnings.
]

{ #category : 'probes ' }
PannModel >> totalAvailableFreshBiomass [
    <probe>

    | populations result |

    populations := self @@ PannShellfishPopulation.

    result := populations sum: [ :population |
        | cell |
        cell := population cell.

        population cohorts sum: [ :cohort |
            cohort oneIndividualTotalBiomass
                * cohort shellfishDensity
                * cell area
        ]
    ].

	^result rounded
]

{ #category : 'init  ' }
PannModel >> totalFisheableArea [
	    <parameterFloatDefault: 1572600>

	^ totalFisheableArea
]

{ #category : 'init  ' }
PannModel >> totalFisheableArea: aValue [

	totalFisheableArea := aValue
]

{ #category : 'management - closure' }
PannModel >> updateClosures [

    (self @@ PannSare) do: [ :sare |
        sare isClosed ifTrue: [
            self dayCounter >= (
                sare closureStartDay
                    + (self closureDurationForSareId: sare id)
            )
                ifTrue: [
                    sare open
                ]
        ]
    ]
]

{ #category : 'social - population growth' }
PannModel >> updateFishersPopulation [
    
	| numberToAdd |

   
    numberToAdd := self numberOfFishersToAdd.

    numberToAdd > 0 ifTrue: [
        self createNewFishers: numberToAdd.
        numberOfFishersToAdd := 0
    ].	

	calendar isFirstDayOfYear ifTrue: [
		self applyAnnualPopulationGrowth ]
]

{ #category : 'ecol - recruitment rate' }
PannModel >> updateSareBiologicalParameters [

    self sares do: [ :sare |
        sare growthRate: self shellfishGrowthRate.

		  sare naturalDeathRate: self naturalDeathRate.

        sare recruitCapacity:
            (sare id = 1
                ifTrue: [ 100 ]
                ifFalse: [
                    sare id = 2
                        ifTrue: [ 40 ]
                        ifFalse: [ 10 ]
                ]) * self recruitmentRateMultiplier
    ].
]
