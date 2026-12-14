Class {
	#name : 'PannPlot',
	#superclass : 'CMCell',
	#instVars : [
		'state',
		'area'
	],
	#category : 'PannEcol-Model',
	#package : 'PannEcol-Model'
}

{ #category : 'accessing' }
PannPlot >> area [

	^ area
]

{ #category : 'accessing' }
PannPlot >> area: anObject [

	area := anObject
]

{ #category : 'pov' }
PannPlot >> aspectDefault: look [

	<aspect>
	look
		image: (CMImage named: self stateImageName);
		borderThickness: 0
]

{ #category : 'pov' }
PannPlot >> aspectDensityOfPopulation: look [

	<aspect>
	| random image |
	self aspectDefault: look.
	self isMudflat ifFalse: [ ^ self ].

	random := Random seed: self id.
	image := CMImage named: 'mudflatPlot'.
	self shellfishPopulation densityOfShellfishes rounded timesRepeat: [
		image := image + (self shellImageOfSize: 0.05 random: random) ].
	look image: image
]

{ #category : 'pov' }
PannPlot >> aspectDensityOfPopulationWithCohortDetail: look [

	<aspect>
	| random image shellSize |
	self aspectDefault: look.
	self isMudflat ifFalse: [ ^ self ].

	random := Random seed: self id.
	image := CMImage named: 'mudflatPlot'.
	self shellfishPopulation cohorts do: [ :cohort |
		shellSize := self imageSizeForShellfishSize: cohort shellfishSize.
		cohort shellfishDensity rounded timesRepeat: [
			image := image + (self shellImageOfSize: shellSize random: random) ] ].
	look image: image
]

{ #category : 'pov' }
PannPlot >> aspectPopulationSize: look [
	"Mudflats are white when empty and get darker with the number of shellfishes, up to black at 150 per m²"

	<aspect>
	self isMudflat ifFalse: [ ^ self aspectDefault: look ].

	look
		borderThickness: 0;
		colorShadeOf: (CMColor fromHexString: 'FFFCB3')
			forValue: self numberOfShellfishes
			from: 0 to: 150 * area
]

{ #category : 'state' }
PannPlot >> beMangrove [

	state := #mangrove
]

{ #category : 'state' }
PannPlot >> beMudflat [

	state := #mudflat
]

{ #category : 'state' }
PannPlot >> beSea [

	state := #sea
]

{ #category : 'state' }
PannPlot >> beVillage [

	state := #village
]

{ #category : 'pov' }
PannPlot >> imageSizeForShellfishSize: aSize [
    aSize < 10 ifTrue: [ ^ 0.01 ].
    aSize < 20 ifTrue: [ ^ 0.03 ].
    aSize < 30 ifTrue: [ ^ 0.06 ].
    ^ 0.09

]

{ #category : 'init' }
PannPlot >> initialize [ 

	super initialize.
	area := 5000. "m²" "just to avoid problems, but will be overwriten by the grid init method using the accessor area:"
]

{ #category : 'state' }
PannPlot >> isMangrove [

	^ state = #mangrove
]

{ #category : 'state' }
PannPlot >> isMudflat [

	^ state = #mudflat
]

{ #category : 'state' }
PannPlot >> isSea [

	^ state = #sea
]

{ #category : 'state' }
PannPlot >> isVillage [

	^ state = #village
]

{ #category : 'accessing' }
PannPlot >> numberOfShellfishes [ 

	^ self shellfishPopulation numberOfShellfishes.
]

{ #category : 'accessing' }
PannPlot >> sare [
    "Return a sare to which this plot belongs"
    ^ self getAggregateType: PannSare
]

{ #category : 'pov' }
PannPlot >> shellImageOfSize: aSize random: aRandom [
	"The image of one shellfish, at a random position in the cell"

	^ (CMImage named: 'shellfish')
		  size: aSize;
		  shift: (aRandom next - 0.5) * 0.8 @ ((aRandom next - 0.5) * 0.8);
		  yourself
]

{ #category : 'accessing' }
PannPlot >> shellfishPopulation [
	"this method returns you the shellfish population in the cell "

	^ (self occupantsOfClass: PannShellfishPopulation) first. "there can only be 1 population of shellfish on the cell, not more, not 0"
		
]

{ #category : 'accessing' }
PannPlot >> state [

	^ state
]

{ #category : 'accessing' }
PannPlot >> state: anObject [

	state := anObject
]

{ #category : 'pov' }
PannPlot >> stateImageName [

	self isSea ifTrue: [ ^ 'seaPlot' ].
	self isVillage ifTrue: [ ^ 'villagePlot' ].
	self isMudflat ifTrue: [ ^ 'mudflatPlot' ].
	^ 'mangrovePlot'
]
