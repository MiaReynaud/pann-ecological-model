Class {
	#name : 'PannFisherVillageMudflatProfile',
	#superclass : 'PannFisherProfile',
	#category : 'PannEcol-Model',
	#package : 'PannEcol-Model'
}

{ #category : 'accessing' }
PannFisherVillageMudflatProfile >> color [

    ^ CMColor fromString: '#8F1437'
]

{ #category : 'accessing' }
PannFisherVillageMudflatProfile >> name [

	^ 'Village mudflat'
]

{ #category : 'as yet unclassified' }
PannFisherVillageMudflatProfile >> probabilityOfChoosingMudflat1 [ 

	^ 0.02
]

{ #category : 'as yet unclassified' }
PannFisherVillageMudflatProfile >> probabilityOfChoosingMudflat2 [ 

	^ 0.84
]

{ #category : 'as yet unclassified' }
PannFisherVillageMudflatProfile >> probabilityOfChoosingMudflat3 [

	^ 0.14
]

{ #category : 'as yet unclassified' }
PannFisherVillageMudflatProfile >> probabilityOfFishing [

	^ 0.99
]
