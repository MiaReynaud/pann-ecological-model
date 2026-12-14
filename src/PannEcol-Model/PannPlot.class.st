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

    | imageName |

    imageName := state = #sea
        ifTrue: [ 'seaPlot' ]
        ifFalse: [
            state = #village
                ifTrue: [ 'villagePlot' ]
                ifFalse: [
                    state = #mudflat
                        ifTrue: [ 'mudflatPlot' ]
                        ifFalse: [ 'mangrovePlot' ] ] ].

    look
        image: (CMImage named: imageName);
        borderThickness: 0.
]

{ #category : 'pov' }
PannPlot >> aspectDensityOfPopulation: look [
    <aspect>
    | population density numberOfShells random image shell |

    self aspectDefault: look.

    self isMudflat ifTrue: [
        population := self shellfishPopulation.
        density := population densityOfShellfishes.
        numberOfShells := density rounded.

        random := Random seed: self id.
        image := CMImage named: 'mudflatPlot'.

        numberOfShells timesRepeat: [
            shell := (CMImage named: 'shellfish')
                size: 0.05;
                shift: (random next - 0.5) * 0.8
                    @ ((random next - 0.5) * 0.8);
                yourself.

            image := image + shell.
        ].

        look image: image.
    ].
]

{ #category : 'pov' }
PannPlot >> aspectDensityOfPopulationWithCohortDetail: look [
    <aspect>
    | population random image |

    self aspectDefault: look.

    self isMudflat ifTrue: [
        population := self shellfishPopulation.
        random := Random seed: self id.
        image := CMImage named: 'mudflatPlot'.

        population cohorts do: [ :cohort |
            cohort shellfishDensity rounded timesRepeat: [
                | shell |
                shell := (CMImage named: 'shellfish')
                    size: (self imageSizeForShellfishSize: cohort shellfishSize);
                    shift: (random next - 0.5) * 0.8
                        @ ((random next - 0.5) * 0.8);
                    yourself.

                image := image + shell.
            ].
        ].

        look image: image.
    ].
]

{ #category : 'pov' }
PannPlot >> aspectPopulationSize: look [ 

	<aspect>
	self aspectDefault: look.
	
	self isMudflat ifTrue: [ 
		look
			colorShadeOf: (CMColor fromHexString: 'FFFCB3')
			forValue: self numberOfShellfishes
			from: 0 to: 10000000 ]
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
