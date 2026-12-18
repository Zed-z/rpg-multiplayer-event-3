class_name BlackjackTable
extends Area3D

enum State { IDLE, PLAYING, BUSY }

const CARDS: Texture2D = preload("res://Assets/CasinoAssets/Blackjack/cardsLarge_tilemap_packed.png")
const COLUMNS := 14
const ROWS := 4
const BACK_FRAME := 27 # rząd 2, ostatnia kolumna
const CARD_PIXELS := 42.0 # szerokość samej karty w kratce 64x64

@export_range(0, 1000000, 1) var tokenCost: int = 2
@export var cardWidth := 0.12
@export var cardSpacing := 0.14
@export var dealDelay := 0.4

@onready var playerCards: Marker3D = $PlayerCards
@onready var dealerCards: Marker3D = $DealerCards

var state := State.IDLE
var deck: Array[int] = []
var playerHand: Array[int] = []
var dealerHand: Array[int] = []
var hiddenCard: Sprite3D = null
var resultText := ""


func handleInteraction() -> void:
	if Input.is_action_just_pressed("interact"):
		if state == State.IDLE:
			startRound()
		elif state == State.PLAYING:
			hit()
	elif Input.is_action_just_pressed("reset") and state == State.PLAYING:
		stand()


func getInteractionText() -> String:
	if state == State.BUSY:
		return "..."
	if state == State.PLAYING:
		return "You: %d   Dealer: %d\n[E] Hit   [R] Stand" % [
			handValue(playerHand), handValue([dealerHand[0]])]
	var text := "[E] Blackjack (%d tokens)" % tokenCost
	if not TokenManager.can_afford(tokenCost):
		text = "Not enough tokens (%d required)" % tokenCost
	if resultText.is_empty():
		return text
	return resultText + "\n" + text


func startRound() -> void:
	if not TokenManager.try_spend_tokens(tokenCost):
		return
	state = State.BUSY
	clearTable()
	createDeck()
	await dealCard(playerHand, playerCards)
	await dealCard(dealerHand, dealerCards)
	await dealCard(playerHand, playerCards)
	await dealCard(dealerHand, dealerCards, true)
	if isBlackjack(playerHand) or isBlackjack(dealerHand):
		finishRound()
	else:
		state = State.PLAYING


func hit() -> void:
	state = State.BUSY
	await dealCard(playerHand, playerCards)
	var value := handValue(playerHand)
	if value > 21:
		finishRound()
	elif value == 21:
		stand()
	else:
		state = State.PLAYING


func stand() -> void:
	state = State.BUSY
	revealHiddenCard()
	await get_tree().create_timer(dealDelay).timeout
	while handValue(dealerHand) < 17:
		await dealCard(dealerHand, dealerCards)
	finishRound()


func finishRound() -> void:
	revealHiddenCard()
	var you := handValue(playerHand)
	var dealer := handValue(dealerHand)
	var reward := 0
	if you > 21:
		resultText = "Bust!"
	elif isBlackjack(playerHand) and not isBlackjack(dealerHand):
		resultText = "Blackjack!"
		reward = floori(tokenCost * 2.5)
	elif isBlackjack(dealerHand) and not isBlackjack(playerHand):
		resultText = "Dealer has blackjack"
	elif dealer > 21 or you > dealer:
		resultText = "You win!"
		reward = tokenCost * 2
	elif you == dealer:
		resultText = "Push"
		reward = tokenCost
	else:
		resultText = "Dealer wins"
	resultText += " (%d : %d)" % [you, dealer]
	TokenManager.add_tokens(reward)
	state = State.IDLE


func createDeck() -> void:
	deck.clear()
	for suit in ROWS:
		for rank in 13:
			deck.append(suit * COLUMNS + rank)
	deck.shuffle()


func clearTable() -> void:
	for card in playerCards.get_children() + dealerCards.get_children():
		card.queue_free()
	playerHand.clear()
	dealerHand.clear()
	hiddenCard = null
	resultText = ""


func dealCard(hand: Array[int], spot: Marker3D, faceDown := false) -> void:
	var cardFrame: int = deck.pop_back()
	var target := Vector3(hand.size() * cardSpacing, hand.size() * 0.002, 0)
	hand.append(cardFrame)

	var card := Sprite3D.new()
	card.texture = CARDS
	card.hframes = COLUMNS
	card.vframes = ROWS
	card.frame = BACK_FRAME if faceDown else cardFrame
	card.pixel_size = cardWidth / CARD_PIXELS
	card.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	card.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	card.rotation_degrees.x = -90
	card.position = target + Vector3(0, 0.3, 0)
	spot.add_child(card)
	if faceDown:
		hiddenCard = card

	create_tween().tween_property(card, "position", target, dealDelay * 0.7)
	await get_tree().create_timer(dealDelay).timeout


func revealHiddenCard() -> void:
	if hiddenCard == null:
		return
	hiddenCard.frame = dealerHand[1]
	hiddenCard = null


func isBlackjack(hand: Array[int]) -> bool:
	return hand.size() == 2 and handValue(hand) == 21


func handValue(hand: Array[int]) -> int:
	var total := 0
	var hasAce := false
	for card in hand:
		var rank := card % COLUMNS + 1
		total += mini(rank, 10)
		if rank == 1:
			hasAce = true
	if hasAce and total <= 11:
		total += 10
	return total
