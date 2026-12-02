Class {
	#name : 'PannFisherRandomProfile',
	#superclass : 'PannFisherProfile',
	#category : 'PannEcol-Model',
	#package : 'PannEcol-Model'
}

{ #category : 'accessing' }
PannFisherRandomProfile >> color [

	^ CMColor red
]

{ #category : 'accessing' }
PannFisherRandomProfile >> probabilityOfChoosingMudflat1 [ 

	^ 1/3
]

{ #category : 'accessing' }
PannFisherRandomProfile >> probabilityOfChoosingMudflat2 [

	^ 1/3
]

{ #category : 'accessing' }
PannFisherRandomProfile >> probabilityOfChoosingMudflat3 [

	^ 1/3
]

{ #category : 'accessing' }
PannFisherRandomProfile >> probabilityOfFishing [ 

	^ 1
]
