"
I test the behaviour of a Pann simulation through the public API of `PannModel` and its entities.

## Responsibility:

- Check that the entities a modeler relies on behave correctly in a simulation built with the game grid.
- Protect behaviour that could break unnoticed, such as fishers created during a run.

## Collaborators: 

- `CMSimulation` builds and initialises the model I test.
- `PannModel` and `PannFisher` are the classes under test.

## Public API and Key Messages

- `setUp` initialises a simulation of the game grid with a fixed random seed.

```
PannModelTest run: #testFisherAddedDuringARunCanWorkAndFish
```

## Internal Representation

- `model`: the `PannModel` of a freshly initialised simulation.
"
Class {
	#name : 'PannModelTest',
	#superclass : 'TestCase',
	#instVars : [
		'model'
	],
	#category : 'PannEcol-Model-Tests',
	#package : 'PannEcol-Model-Tests'
}

{ #category : 'running' }
PannModelTest >> setUp [

	super setUp.
	model := (CMSimulation for: PannModel new)
		         activeInitSelector: #initGameGrid;
		         activeControlSelector: #step;
		         randomSeed: 42;
		         initializeSimulation;
		         cormasModel
]

{ #category : 'tests' }
PannModelTest >> testAddingFishersOnAGridWithoutVillageAddsNobody [

	| simulation |
	simulation := (CMSimulation for: PannModel new)
		              activeInitSelector: #initSingleCellGrid;
		              activeControlSelector: #step;
		              initializeSimulation;
		              yourself.
	simulation cormasModel numberOfFishersToAdd: 3.
	simulation runStep.
	self assert: simulation cormasModel fishers isEmpty
]

{ #category : 'tests' }
PannModelTest >> testBiologicalParametersChangedDuringARunReachTheSares [
	"On every grid, because the grids with one mudflat have another recruitment"

	PannModel availableInitSelectors do: [ :init |
		| changed sare recruitment |
		changed := (CMSimulation for: PannModel new)
			           activeInitSelector: init;
			           activeControlSelector: #step;
			           initializeSimulation;
			           cormasModel.
		sare := changed sares first.
		recruitment := sare recruitCapacity.

		changed naturalDeathRate: 0.01.
		self assert: sare naturalDeathRate equals: 0.01.
		changed shellfishGrowthRate: 0.02.
		self assert: sare growthRate equals: 0.02.
		self assert: sare recruitCapacity equals: recruitment.
		changed recruitmentRateMultiplier: 2.
		self assert: sare recruitCapacity equals: recruitment * 2 ]
]

{ #category : 'tests' }
PannModelTest >> testChartsAndPerspectivesCanBeShown [
	"A misspelt probe or aspect raises an error only when its chart or perspective is shown"

	| simulation |
	simulation := (CMSimulation for: PannModel new)
		              activeInitSelector: #initGameGrid;
		              activeControlSelector: #step;
		              randomSeed: 42;
		              initializeSimulation;
		              yourself.
	simulation runStep.
	{
		simulation cormasModel.
		simulation cormasModel fishers first.
		simulation cormasModel sares first.
		simulation cormasModel populations first } do: [ :each |
			self deny: each class chartSelectors isEmpty.
			each class chartSelectors do: [ :selector |
					self deny:
						((each perform: selector) seriesDataOf: each in: simulation)
							isEmpty ] ].
	self deny: simulation cormasModel perspectiveSelectors isEmpty.
	simulation cormasModel perspectiveSelectors do: [ :selector |
		simulation cormasModel perspectiveNamed: selector ]
]

{ #category : 'tests' }
PannModelTest >> testEveryInitRunsForAYearAndRecordsTheProbes [
	"A year goes through recruitment, the arrival of new fishers, the mbissas and the biological rest"

	PannModel availableInitSelectors do: [ :init |
		| simulation |
		simulation := (CMSimulation for: PannModel new)
			              activeInitSelector: init;
			              activeControlSelector: #step;
			              randomSeed: 42;
			              initializeSimulation;
			              yourself.
		365 timesRepeat: [ simulation runStep ].
		self
			assert: (simulation modelData columnNames includes: #numberOfFishers)
			description: init ]
]

{ #category : 'tests' }
PannModelTest >> testFisherAddedDuringARunCanWorkAndFish [

	| before newFisher |
	before := model fishers copy.
	model createNewFishers: 1.
	newFisher := (model fishers reject: [ :each | before includes: each ])
		             first.

	newFisher workInVillage.
	self assert: newFisher cell isVillage.
	self assert: (model sares includes: newFisher chooseSareToFishOn)
]

{ #category : 'tests' }
PannModelTest >> testNewFishersArriveOnTheFirstOfJanuaryAndWork [
	"The simulation starts on 1 November, so the 61st step is 1 January"

	| before newFishers |
	60 timesRepeat: [ model step ].
	before := model fishers copy.
	self assert: before size equals: model initialNumberOfFishers.

	model step.
	newFishers := model fishers reject: [ :each | before includes: each ].
	self deny: newFishers isEmpty.
	self assert:
		(newFishers allSatisfy: [ :each | each dailyEarnings > 0 ])
]

{ #category : 'tests' }
PannModelTest >> testSameSeedGivesTheSameRun [

	| run |
	run := [
		       | simulation |
		       simulation := (CMSimulation for: PannModel new)
			                     activeInitSelector: #initGameGrid;
			                     activeControlSelector: #step;
			                     randomSeed: 42;
			                     initializeSimulation;
			                     yourself.
		       20 timesRepeat: [ simulation runStep ].
		       simulation cormasModel sares collect: [ :each |
			       each numberOfShellfishes ] ].
	self assert: run value equals: run value
]

{ #category : 'tests' }
PannModelTest >> testSeedingMovesTheCatchToTheDestinationWithoutPay [

	| source destination total sourceBefore destinationBefore |
	source := model sareForId: 1.
	destination := model sareForId: 3.
	model
		seedingSourceSareId: 1;
		seedingDestinationSareId: 3.
	sourceBefore := source numberOfShellfishes.
	destinationBefore := destination numberOfShellfishes.
	total := model sares sum: #numberOfShellfishes.

	model seed.

	self assert: source numberOfShellfishes < sourceBefore.
	self assert: destination numberOfShellfishes > destinationBefore.
	self
		assert: (model sares sum: #numberOfShellfishes)
		closeTo: total
		precision: total * 1e-9.
	self assert:
		(model fishers allSatisfy: [ :each |
			 source plots includes: each cell ]).
	self assert:
		(model fishers allSatisfy: [ :each | each dailyEarnings = 0 ])
]

{ #category : 'tests' }
PannModelTest >> testSeedingRequestWaitsForTheSourceToOpenAndRunsOnce [

	| source |
	source := model sareForId: 1.
	model
		seedingSourceSareId: 1;
		seedingDestinationSareId: 3;
		seedingEnabled: true.
	source closeAtDay: model dayCounter.

	model step.
	self assert: model seedingEnabled.
	self assert:
		(model fishers anySatisfy: [ :each | each dailyEarnings > 0 ]).

	source open.
	model step.
	self deny: model seedingEnabled.
	self assert:
		(model fishers allSatisfy: [ :each | each dailyEarnings = 0 ]).

	model step.
	self assert:
		(model fishers anySatisfy: [ :each | each dailyEarnings > 0 ])
]

{ #category : 'tests' }
PannModelTest >> testShellfishWeighSomethingBeforeTheFirstStep [

	self assert: (model cohorts allSatisfy: [ :each |
			 each oneIndividualTotalBiomass > 0 ])
]
