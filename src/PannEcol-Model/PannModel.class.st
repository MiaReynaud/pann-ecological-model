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

	self mudflatCells do: [ :cell |
		(self newEntity: PannShellfishPopulation locatedAt: cell) calendar: calendar ]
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

	| currentPopulation newPopulation |
	currentPopulation := self numberOfFishers.
	newPopulation := (currentPopulation * (1 + self annualPopulationGrowthRate)) rounded.

	self createNewFishers: newPopulation - currentPopulation
]

{ #category : 'management - closure' }
PannModel >> applyClosureForSareId: anId [

	| sare |
	sare := self sareForId: anId ifNone: [ ^ self ].
	sare isClosed ifFalse: [ sare closeAtDay: calendar dayCounter ]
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

{ #category : 'charts' }
PannModel >> areaOf: aProbe label: aString color: aColor [
	"The values of aProbe at each step, as an area"

	^ CMAreaSeries new
		  x: #currentTimeStep y: aProbe;
		  label: aString;
		  color: aColor;
		  yourself
]

{ #category : 'probes ' }
PannModel >> averageDailyEarnings [

	<probe>
	self currentTimeStep = 0 ifTrue: [ ^ 0 ].
	self numberOfFishers = 0 ifTrue: [ ^ 0 ].

	^ (totalEarnings / self numberOfFishers / self currentTimeStep) asFloat rounded
]

{ #category : 'probes ' }
PannModel >> averageDailyEarningsOfCurrentTimeStep [

	<probe>
	self currentTimeStep = 0 ifTrue: [ ^ 0 ].
	self numberOfFishers = 0 ifTrue: [ ^ 0 ].

	^ (todayTotalEarnings / self numberOfFishers) asFloat rounded
]

{ #category : 'probes ' }
PannModel >> averageNumberOfCohorts [

	<probe>
	^ (self populations collect: [ :pop | pop numberOfCohorts ]) average roundTo: 0.1
]

{ #category : 'init 30x30 cells grid' }
PannModel >> buildSareOf30x30CellsGrid [

	self buildSares.
	self initialiseSareAttributesOf30x30CellsGrid
]

{ #category : 'init 70x70 cells grid' }
PannModel >> buildSareOf70x70CellsGrid [

	self buildSares.
	self initialiseSareAttributesOf70x70CellsGrid
]

{ #category : 'init game grid' }
PannModel >> buildSareOfGameGrid [

	self buildSares.
	self initialiseSareAttributesOfGameGrid
]

{ #category : 'init single cell grid' }
PannModel >> buildSareOfSingleCellGrid [

	self buildSares.
	self initialiseSareAttributesOfSingleCellGrid
]

{ #category : 'init single cell with village grid' }
PannModel >> buildSareOfSingleCellWithVillageGrid [

	self buildSares.
	self initialiseSareAttributesOfSingleCellWithVillageGrid
]

{ #category : 'init single sare grid' }
PannModel >> buildSareOfSingleSareGrid [

	self buildSares.
	self initialiseSareAttributesOfSingleSareGrid
]

{ #category : 'init  ' }
PannModel >> buildSares [
	"Group the connected mudflat cells into sares. Each grid then gives its sares their attributes"

	self releaseAggregateType: PannSare.
	self
		createAggregates: PannSare
		from: PannPlot
		verifying: [ :aCell | aCell isMudflat ]
		minimumSize: 1.

	self sares do: [ :sare | sare initNeighbourhood ]
]

{ #category : 'probes' }
PannModel >> catchInKgFromSareId: anId [
	"0 when the grid has no such mudflat"

	| sare |
	sare := self sareForId: anId ifNone: [ ^ 0 ].
	^ sare catchInKg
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
	^ CMChart new
		  title: 'Daily catch from each mudflat';
		  add: (self areaOf: #catchInKgSare1 label: 'Mudflat 1' color: self mudflat1Color);
		  add: (self areaOf: #catchInKgSare2 label: 'Mudflat 2' color: self mudflat2Color);
		  add: (self areaOf: #catchInKgSare3 label: 'Mudflat 3' color: self mudflat3Color);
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
	^ CMChart new
		  title: 'Shellfish density';
		  add: (self lineOf: #shellfishDensitySare1 label: 'Mudflat 1' color: self mudflat1Color);
		  add: (self lineOf: #shellfishDensitySare2 label: 'Mudflat 2' color: self mudflat2Color);
		  add: (self lineOf: #shellfishDensitySare3 label: 'Mudflat 3' color: self mudflat3Color);
		  yTitle: 'Density (ind/m²)';
		  yourself
]

{ #category : 'charts' }
PannModel >> chartStockBySize [
	"How do the shellfish born in December grow up, and how many are left when they are large?"

	<chart>
	^ CMChart new
		  title: 'The stock by size';
		  add: (self areaOf: #millionsOfLargeShellfish label: '25 mm and more' color: PannSare largeShellfishColor);
		  add: (self areaOf: #millionsOfMediumShellfish label: '15 to 24 mm' color: PannSare mediumShellfishColor);
		  add: (self areaOf: #millionsOfSmallShellfish label: 'Under 15 mm' color: PannSare smallShellfishColor);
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
	"Create aNumber fishers on village cells and give them the calendar, and the mudflats and village cells they work on. A grid without village has no fishers"

	| villageCells fishers |
	aNumber > 0 ifFalse: [ ^ self ].
	villageCells := self villageCells.
	villageCells ifEmpty: [ ^ self ].

	fishers := self
		create: aNumber
		randomlyLocatedEntitiesOfClass: PannFisher
		constrainedBy: [ :aCell | aCell isVillage ].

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
	self cohorts ifEmpty: [ ^ 0 ].
	^ self cohorts first shellfishDensity roundTo: 0.01
]

{ #category : 'probes ' }
PannModel >> densityOfShellfishInFirstPopulation [

	<probe>
	self populations ifEmpty: [ ^ 0 ].
	^ self populations first densityOfShellfishes roundTo: 0.01
]

{ #category : 'accessing' }
PannModel >> fishers [

	^ self @@ PannFisher
]

{ #category : 'probes ' }
PannModel >> freshBiomassOfExtractedShellfish [

	<probe>
	^ (self fishers sum: #freshBiomassOfExtractedShellfishToday) roundTo: 0.01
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

	self initialiseThreeSares
]

{ #category : 'init 70x70 cells grid' }
PannModel >> initialiseSareAttributesOf70x70CellsGrid [

	self initialiseThreeSares
]

{ #category : 'init game grid' }
PannModel >> initialiseSareAttributesOfGameGrid [

	self initialiseThreeSares
]

{ #category : 'init single cell grid' }
PannModel >> initialiseSareAttributesOfSingleCellGrid [

	self initialiseSareId: 1 name: 'amacala 1'
]

{ #category : 'init single cell with village grid' }
PannModel >> initialiseSareAttributesOfSingleCellWithVillageGrid [

	self initialiseSareId: 1 name: 'amacala 1'
]

{ #category : 'init single sare grid' }
PannModel >> initialiseSareAttributesOfSingleSareGrid [

	self initialiseSareId: 1 name: 'amacala 1'
]

{ #category : 'init  ' }
PannModel >> initialiseSareId: anId name: aString [

	(self sareForId: anId)
		name: aString;
		recruitCapacity: (self recruitCapacityForSareId: anId) * recruitmentRateMultiplier;
		naturalDeathRate: naturalDeathRate;
		growthRate: shellfishGrowthRate;
		maxShellfishLength: 38
]

{ #category : 'init  ' }
PannModel >> initialiseThreeSares [
	"Give their attributes to the three sares of the large grids, named '1', '2' and '3'"

	1 to: 3 do: [ :id | self initialiseSareId: id name: id asString ]
]

{ #category : 'initialization' }
PannModel >> initialize [

	super initialize. 
	
	totalEarnings := 0.
	todayTotalEarnings := 0.
]

{ #category : 'management - closure' }
PannModel >> isClosureOver: aSare [
	"aSare is closed, and the duration of its closure has passed"

	aSare isClosed ifFalse: [ ^ false ].
	^ self dayCounter >= (aSare closureStartDay + (self closureDurationForSareId: aSare id))
]

{ #category : 'management - seeding' }
PannModel >> isSeedingDay [
	"Seeding was requested and today is the first day when it can be done: fishing is allowed and the source mudflat is open"

	| source |
	self seedingEnabled ifFalse: [ ^ false ].
	calendar isFishingPeriod ifFalse: [ ^ false ].

	source := self sareForId: self seedingSourceSareId.
	source = (self sareForId: self seedingDestinationSareId) ifTrue: [ ^ false ].

	^ source isClosed not
]

{ #category : 'charts' }
PannModel >> lineOf: aProbe label: aString color: aColor [
	"The values of aProbe at each step, as a line"

	^ CMLineSeries new
		  x: #currentTimeStep y: aProbe;
		  label: aString;
		  color: aColor;
		  yourself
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

{ #category : 'accessing' }
PannModel >> mudflatCells [

	^ self cells select: [ :cell | cell isMudflat ]
]

{ #category : 'ecol - natural mortality' }
PannModel >> naturalDeathRate [
    <parameterFloatDefault: 0.00219>

	^ naturalDeathRate
]

{ #category : 'ecol - natural mortality' }
PannModel >> naturalDeathRate: aValue [

	naturalDeathRate := aValue.
	
	self updateSareBiologicalParameters.
]

{ #category : 'probes ' }
PannModel >> numberOfExtractedShellfish [

	<probe>
	^ (self fishers sum: #numberOfExtractedShellfishToday) rounded
]

{ #category : 'probes ' }
PannModel >> numberOfFishers [

	<probe>
	^ self fishers size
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
	self cohorts ifEmpty: [ ^ 0 ].
	^ self cohorts first numberOfShellfishes rounded
]

{ #category : 'probes ' }
PannModel >> numberOfShellfishInFirstPopulation [

	<probe>
	self populations ifEmpty: [ ^ 0 ].
	^ self populations first numberOfShellfishes rounded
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
PannModel >> recruitCapacityForSareId: anId [
	"In individuals per m², before the multiplier is applied. The grids with only one sare have their own value"

	self sares size = 1 ifTrue: [ ^ 50 ].

	anId = 1 ifTrue: [ ^ 100 ].
	anId = 2 ifTrue: [ ^ 40 ].
	^ 10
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

{ #category : 'accessing' }
PannModel >> sareForId: anId [

	^ self
		  sareForId: anId
		  ifNone: [ self error: 'There is no sare with id: ' , anId asString ]
]

{ #category : 'accessing' }
PannModel >> sareForId: anId ifNone: aBlock [

	^ self sares detect: [ :each | each id = anId ] ifNone: aBlock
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
	source := self sareForId: self seedingSourceSareId.
	destination := self sareForId: self seedingDestinationSareId.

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
	mudflatCells := self mudflatCells.
	mudflatCells ifEmpty: [ ^ self ].

	cellArea := totalFisheableArea / mudflatCells size.
	mudflatCells do: [ :cell | cell area: cellArea ]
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
PannModel >> shellfishDensityOfSareId: anId [
	"In individuals per m². 0 when the grid has no such mudflat"

	| sare |
	sare := self sareForId: anId ifNone: [ ^ 0 ].
	^ sare densityOfShellfishes roundTo: 0.01
]

{ #category : 'probes ' }
PannModel >> shellfishDensitySare1 [

	<probe>
	^ self shellfishDensityOfSareId: 1
]

{ #category : 'probes ' }
PannModel >> shellfishDensitySare2 [

	<probe>
	^ self shellfishDensityOfSareId: 2
]

{ #category : 'probes ' }
PannModel >> shellfishDensitySare3 [

	<probe>
	^ self shellfishDensityOfSareId: 3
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
	self cohorts ifEmpty: [ ^ 0 ].
	^ self cohorts first shellfishSize rounded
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
	todayTotalEarnings := self fishers sum: #dailyEarnings.
	totalEarnings := totalEarnings + todayTotalEarnings
]

{ #category : 'probes ' }
PannModel >> totalAvailableFreshBiomass [

	<probe>
	^ (self populations sum: #freshBiomass) rounded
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

	self sares do: [ :sare |
		(self isClosureOver: sare) ifTrue: [ sare open ] ]
]

{ #category : 'social - population growth' }
PannModel >> updateFishersPopulation [

	self numberOfFishersToAdd > 0 ifTrue: [
		self createNewFishers: self numberOfFishersToAdd.
		numberOfFishersToAdd := 0 ].

	calendar isFirstDayOfYear ifTrue: [ self applyAnnualPopulationGrowth ]
]

{ #category : 'ecol - recruitment rate' }
PannModel >> updateSareBiologicalParameters [

	self sares do: [ :sare |
		sare
			growthRate: self shellfishGrowthRate;
			naturalDeathRate: self naturalDeathRate;
			recruitCapacity: (self recruitCapacityForSareId: sare id) * self recruitmentRateMultiplier ]
]

{ #category : 'accessing' }
PannModel >> villageCells [

	^ self cells select: [ :cell | cell isVillage ]
]
