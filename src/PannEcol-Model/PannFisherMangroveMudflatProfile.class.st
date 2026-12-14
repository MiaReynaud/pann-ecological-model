Class {
	#name : 'PannFisherMangroveMudflatProfile',
	#superclass : 'PannFisherProfile',
	#category : 'PannEcol-Model',
	#package : 'PannEcol-Model'
}

{ #category : 'accessing' }
PannFisherMangroveMudflatProfile >> color [

	^ CMColor green
]

{ #category : 'accessing' }
PannFisherMangroveMudflatProfile >> name [

	^ 'Mangrove mudflat'
]

{ #category : 'as yet unclassified' }
PannFisherMangroveMudflatProfile >> probabilityOfChoosingMudflat1 [ 

	^ 0.06
]

{ #category : 'as yet unclassified' }
PannFisherMangroveMudflatProfile >> probabilityOfChoosingMudflat2 [ 

	^ 0.04
]

{ #category : 'as yet unclassified' }
PannFisherMangroveMudflatProfile >> probabilityOfChoosingMudflat3 [

	^ 0.90
]

{ #category : 'as yet unclassified' }
PannFisherMangroveMudflatProfile >> probabilityOfFishing [

	^ 0.958
]
