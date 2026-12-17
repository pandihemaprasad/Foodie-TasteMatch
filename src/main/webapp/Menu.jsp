<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="java.util.List"%>
<%@ page import="java.util.ArrayList"%>
<%@ page import="java.util.Map"%>
<%@ page import="java.util.LinkedHashMap"%>
<%@ page import="com.food.Model.Menu"%>
<%@ page import="com.food.Model.Restaurant"%>
<%@ page import="com.food.Model.User"%>
<%@ page import="com.food.Model.Cart"%>
<%@ page import="com.food.Model.CartItem"%>
<%@ page import="com.food.DAOImp.RestaurantDAOImp"%>

<%!
private String classifyDiet(String itemName, String description) {
	String text = ((itemName != null ? itemName : "") + " " + (description != null ? description : "")).toLowerCase();
	if (text.contains("chicken") || text.contains("mutton") || text.contains("fish")
			|| text.contains("paya") || text.contains("haleem") || text.contains("shawarma")
			|| text.contains("zinger") || text.contains("hot wings") || text.contains("popcorn")
			|| text.contains("broasted") || text.contains("sausage") || text.contains("pepperoni")
			|| text.contains("whopper") || text.contains("tandoori chicken")) {
		return "nonveg";
	}
	if (text.contains("veg") || text.contains("paneer") || text.contains("dosa")
			|| text.contains("idli") || text.contains("vada") || text.contains("bonda")
			|| text.contains("pongal") || text.contains("bisibele") || text.contains("chow chow")
			|| text.contains("margherita") || text.contains("farmhouse") || text.contains("cheese")
			|| text.contains("garlic bread") || text.contains("fries") || text.contains("cake")
			|| text.contains("choco") || text.contains("frosty") || text.contains("mcflurry")
			|| text.contains("shake") || text.contains("chai") || text.contains("coffee")
			|| text.contains("meetha") || text.contains("apricot") || text.contains("mcaloo")
			|| text.contains("biscuit") || text.contains("krushers")) {
		return "veg";
	}
	return "unknown";
}

private String classifyCategory(String itemName, String description) {
	String text = ((itemName != null ? itemName : "") + " " + (description != null ? description : "")).toLowerCase();
	if (text.contains("chai") || text.contains("coffee") || text.contains("shake")
			|| text.contains("frosty") || text.contains("mcflurry") || text.contains("krushers")
			|| text.contains("cake") || text.contains("lava") || text.contains("meetha")
			|| text.contains("apricot") || text.contains("biscuit")) {
		return "desserts";
	}
	if (text.contains("fries") || text.contains("garlic bread") || text.contains("sauce")
			|| text.contains("popcorn") || text.contains("nuggets") || text.contains("wings")
			|| text.contains("tenders") || text.contains("bonda") || text.contains("chicken 65")
			|| text.contains("paneer tikka") || text.contains("soup")) {
		return "starters";
	}
	return "mains";
}

/* Configurable restaurant-specific highlights (no invented DB discounts) */
private List<String[]> getRestaurantHighlights(Restaurant restaurant, String fallbackName) {
	String name = (restaurant != null && restaurant.getRestaurantName() != null)
			? restaurant.getRestaurantName().toLowerCase()
			: (fallbackName != null ? fallbackName.toLowerCase() : "");

	Map<String, List<String[]>> config = new LinkedHashMap<>();

	List<String[]> paradise = new ArrayList<>();
	paradise.add(new String[]{"Signature", "Authentic Dum Biryani", "Slow-cooked basmati rice layered with aromatic spices"});
	paradise.add(new String[]{"Kitchen Pick", "Royal Biryani & Desserts", "Pair any dum biryani with Double Ka Meetha"});
	paradise.add(new String[]{"Freshness", "Cooked to Order", "Sealed hygienic packaging for maximum aroma"});
	config.put("paradise", paradise);

	List<String[]> dominos = new ArrayList<>();
	dominos.add(new String[]{"Signature", "Hand-Tossed Crusts", "Freshly baked pizzas with melted mozzarella"});
	dominos.add(new String[]{"Kitchen Pick", "Pizza & Sides Pairing", "Pair Farmhouse or Margherita with Garlic Bread"});
	dominos.add(new String[]{"Dessert", "Warm Choco Lava", "Fresh from the oven right to your doorstep"});
	config.put("dominos", dominos);

	List<String[]> kfc = new ArrayList<>();
	kfc.add(new String[]{"Signature", "Crispy Fried Classics", "Signature Chicken Buckets, Hot Wings & Popcorn"});
	kfc.add(new String[]{"Kitchen Pick", "Zinger & Beverage", "Pair crispy Zinger Burgers with chilled Krushers"});
	kfc.add(new String[]{"Group Meal", "Shareable Buckets", "Ideal portions for friends and family meals"});
	config.put("kfc", kfc);

	List<String[]> burgerKing = new ArrayList<>();
	burgerKing.add(new String[]{"Signature", "Flame-Grilled Whoppers", "Freshly assembled burgers with crisp toppings"});
	burgerKing.add(new String[]{"Kitchen Pick", "Burger & Fries Pairing", "Add crispy French Fries and Chocolate Shake"});
	burgerKing.add(new String[]{"Veggie", "Crispy Veg Options", "Freshly prepared vegetarian burgers available"});
	config.put("burger king", burgerKing);

	List<String[]> mehfil = new ArrayList<>();
	mehfil.add(new String[]{"Signature", "Hyderabadi Specialties", "Classic Chicken Dum & Mutton Fry Piece Biryani"});
	mehfil.add(new String[]{"Starters", "Tandoor & Starters", "Try Chicken 65 or smoky Paneer Tikka"});
	mehfil.add(new String[]{"Sweet Finish", "Apricot Delight", "Traditional Hyderabadi dessert favorite"});
	config.put("mehfil", mehfil);

	List<String[]> pizzaHut = new ArrayList<>();
	pizzaHut.add(new String[]{"Signature", "Iconic Pan Pizzas", "Golden crispy pan crust loaded with toppings"});
	pizzaHut.add(new String[]{"Kitchen Pick", "Cheesy Garlic Bread", "Great starter alongside Pan Pizzas"});
	pizzaHut.add(new String[]{"Dessert", "Choco Volcano Cake", "Warm chocolate indulgence to finish your meal"});
	config.put("pizza hut", pizzaHut);

	List<String[]> dosa = new ArrayList<>();
	dosa.add(new String[]{"Signature", "Crisp South Indian Tiffins", "Freshly fermented batter dosas & soft idlis"});
	dosa.add(new String[]{"Beverage", "Filter Coffee Pairing", "Traditional hot filter coffee brewed fresh"});
	dosa.add(new String[]{"100% Veg", "Pure Vegetarian Kitchen", "Prepared with authentic South Indian spices"});
	config.put("dosa", dosa);

	List<String[]> mtr = new ArrayList<>();
	mtr.add(new String[]{"Heritage", "Iconic Karnataka Recipes", "Famous MTR Bisibele Bath & Rava Idli"});
	mtr.add(new String[]{"Combo", "Chow Chow Bath", "Classic sweet & savory tiffin platter"});
	mtr.add(new String[]{"100% Veg", "Pure Vegetarian Kitchen", "Prepared with pure ghee and traditional spices"});
	config.put("mtr", mtr);

	for (Map.Entry<String, List<String[]>> entry : config.entrySet()) {
		if (name.contains(entry.getKey())) {
			return entry.getValue();
		}
	}

	List<String[]> fallback = new ArrayList<>();
	String cuisine = (restaurant != null && restaurant.getCuisineType() != null)
			? restaurant.getCuisineType() : "Chef Curated";
	fallback.add(new String[]{"Specialty", cuisine + " Kitchen", "Explore freshly prepared dishes from " + (restaurant != null ? restaurant.getRestaurantName() : "this kitchen")});
	fallback.add(new String[]{"Quality", "Freshly Prepared", "Hygienically packed and dispatched hot"});
	fallback.add(new String[]{"Delivery", (restaurant != null ? restaurant.getDeliveryTime() + " Mins ETA" : "Fast Dispatch"), "Delivered quickly to your doorstep"});
	return fallback;
}
%>

<%
List<Menu> allMenus = (List<Menu>) request.getAttribute("allMenus");
if (allMenus == null) {
	allMenus = new ArrayList<>();
}

int restaurantId = 0;
String idParam = request.getParameter("restaurantID");
if (idParam != null && !idParam.trim().isEmpty()) {
	try {
		restaurantId = Integer.parseInt(idParam.trim());
	} catch (NumberFormatException ignored) {}
} else if (!allMenus.isEmpty()) {
	restaurantId = allMenus.get(0).getRestaurantId();
}

String paramRestaurantName = request.getParameter("RESTAURANTnAME");
Restaurant currentRestaurant = null;

if (restaurantId > 0) {
	String cacheKey = "cachedRestaurant_" + restaurantId;
	currentRestaurant = (Restaurant) session.getAttribute(cacheKey);
	if (currentRestaurant == null) {
		try {
			RestaurantDAOImp rDao = new RestaurantDAOImp();
			currentRestaurant = rDao.getRestaurant(restaurantId);
			if (currentRestaurant != null) {
				session.setAttribute(cacheKey, currentRestaurant);
			}
		} catch (Exception ignored) {}
	}
}

String displayRestaurantName = (currentRestaurant != null && currentRestaurant.getRestaurantName() != null)
		? currentRestaurant.getRestaurantName()
		: (paramRestaurantName != null && !paramRestaurantName.trim().isEmpty() ? paramRestaurantName : "Restaurant Menu");

String displayCuisine = (currentRestaurant != null && currentRestaurant.getCuisineType() != null)
		? currentRestaurant.getCuisineType() : "Fresh Food";
String displayAddress = (currentRestaurant != null && currentRestaurant.getAddress() != null)
		? currentRestaurant.getAddress() : "Bangalore";
String displayRating = (currentRestaurant != null)
		? String.valueOf(currentRestaurant.getRating()) : "4.5";
int displayEta = (currentRestaurant != null)
		? currentRestaurant.getDeliveryTime() : 30;
String displayHeroImg = (currentRestaurant != null && currentRestaurant.getImagePath() != null)
		? currentRestaurant.getImagePath() : "Images/paradise.jpg";

List<Menu> popularDishes = new ArrayList<>();
for (Menu m : allMenus) {
	if (m.getRating() >= 4.5f) {
		popularDishes.add(m);
	}
}
if (popularDishes.isEmpty() && !allMenus.isEmpty()) {
	for (int i = 0; i < Math.min(3, allMenus.size()); i++) {
		popularDishes.add(allMenus.get(i));
	}
}

List<String[]> restaurantHighlights = getRestaurantHighlights(currentRestaurant, displayRestaurantName);

User loggedInUser = (User) session.getAttribute("user");
Cart cart = (Cart) session.getAttribute("cart");
Integer sessionRestaurantId = (Integer) session.getAttribute("restaurantId");
int cartCount = 0;
if (cart != null && cart.getItems() != null) {
	for (CartItem ci : cart.getItems().values()) {
		cartCount += ci.getQuantity();
	}
}
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title><%= displayRestaurantName %> — Foodie Menu</title>
<style>
:root {
	--primary: #E84D36;
	--primary-dark: #cf3d27;
	--bg: #FFFFFF;
	--bg-secondary: #FFF4ED;
	--bg-light: #F7F7F7;
	--text: #252525;
	--text-muted: #666666;
	--border: #EAEAEA;
	--veg: #15803D;
	--nonveg: #B91C1C;
	--shadow-sm: 0 4px 14px rgba(37, 37, 37, 0.06);
	--shadow-md: 0 12px 26px rgba(37, 37, 37, 0.11);
	--radius-lg: 20px;
}

* {
	margin: 0;
	padding: 0;
	box-sizing: border-box;
	font-family: 'Segoe UI', -apple-system, BlinkMacSystemFont, Roboto, sans-serif;
}

body {
	background: var(--bg);
	color: var(--text);
	line-height: 1.5;
}

a {
	text-decoration: none;
	color: inherit;
}

/* Sticky Navbar */
.navbar {
	position: sticky;
	top: 0;
	z-index: 1000;
	background: rgba(255, 255, 255, 0.96);
	backdrop-filter: blur(10px);
	border-bottom: 1px solid var(--border);
}

.nav-inner {
	max-width: 1280px;
	margin: 0 auto;
	padding: 14px 24px;
	display: flex;
	align-items: center;
	justify-content: space-between;
	gap: 16px;
}

.nav-left {
	display: flex;
	align-items: center;
	gap: 16px;
}

.logo {
	display: inline-flex;
	align-items: center;
	gap: 9px;
	font-size: 24px;
	font-weight: 800;
	color: var(--primary);
}

.logo-badge {
	width: 36px;
	height: 36px;
	border-radius: 10px;
	background: var(--primary);
	color: #FFFFFF;
	display: inline-flex;
	align-items: center;
	justify-content: center;
}

.back-link {
	display: inline-flex;
	align-items: center;
	gap: 6px;
	font-size: 13px;
	font-weight: 600;
	padding: 7px 14px;
	border-radius: 999px;
	background: var(--bg-light);
	color: var(--text);
	transition: background-color 0.2s ease, color 0.2s ease;
}

.back-link:hover {
	background: var(--bg-secondary);
	color: var(--primary);
}

.nav-actions {
	display: flex;
	align-items: center;
	gap: 10px;
}

.nav-pill {
	padding: 8px 14px;
	border-radius: 10px;
	font-size: 14px;
	font-weight: 600;
	color: var(--text);
}

.nav-pill:hover {
	background: var(--bg-secondary);
	color: var(--primary);
}

.cart-btn {
	display: inline-flex;
	align-items: center;
	gap: 8px;
	background: var(--primary);
	color: #FFFFFF;
	padding: 9px 18px;
	border-radius: 12px;
	font-size: 14px;
	font-weight: 700;
	box-shadow: 0 4px 12px rgba(232, 77, 54, 0.25);
	transition: background-color 0.2s ease, transform 0.2s ease;
}

.cart-btn:hover {
	background: var(--primary-dark);
	transform: translateY(-1px);
}

.cart-count {
	background: #FFFFFF;
	color: var(--primary);
	font-size: 12px;
	font-weight: 800;
	min-width: 22px;
	height: 22px;
	border-radius: 999px;
	display: inline-flex;
	align-items: center;
	justify-content: center;
	padding: 0 6px;
}

/* Main Wrapper */
.page-wrap {
	max-width: 1280px;
	margin: 0 auto;
	padding: 28px 24px 64px;
}

/* Restaurant Header */
.restaurant-hero {
	background: var(--bg-secondary);
	border: 1px solid rgba(232, 77, 54, 0.16);
	border-radius: var(--radius-lg);
	padding: 24px;
	display: grid;
	grid-template-columns: 220px 1fr;
	gap: 24px;
	align-items: center;
	margin-bottom: 24px;
}

.hero-thumb {
	width: 100%;
	height: 165px;
	border-radius: 16px;
	overflow: hidden;
	background: #FFFFFF;
	box-shadow: var(--shadow-sm);
}

.hero-thumb img {
	width: 100%;
	height: 100%;
	object-fit: cover;
}

.hero-meta-top {
	display: flex;
	align-items: center;
	justify-content: space-between;
	flex-wrap: wrap;
	gap: 12px;
	margin-bottom: 8px;
}

.hero-title {
	font-size: clamp(24px, 3vw, 34px);
	font-weight: 800;
	color: var(--text);
	letter-spacing: -0.4px;
}

.hero-rating-box {
	display: inline-flex;
	align-items: center;
	gap: 6px;
	background: #1B8E3E;
	color: #FFFFFF;
	font-size: 15px;
	font-weight: 800;
	padding: 7px 14px;
	border-radius: 10px;
}

.hero-cuisine {
	font-size: 15px;
	color: var(--text-muted);
	font-weight: 600;
	margin-bottom: 16px;
}

.hero-badges {
	display: flex;
	flex-wrap: wrap;
	gap: 10px;
}

.meta-chip {
	display: inline-flex;
	align-items: center;
	gap: 6px;
	background: #FFFFFF;
	border: 1px solid var(--border);
	padding: 7px 14px;
	border-radius: 999px;
	font-size: 13px;
	font-weight: 600;
	color: var(--text);
}

.meta-chip svg {
	color: var(--primary);
}

/* Restaurant-Specific Configurable Highlights */
.highlights-grid {
	display: grid;
	grid-template-columns: repeat(3, 1fr);
	gap: 16px;
	margin-bottom: 34px;
}

.highlight-card {
	background: #FFFFFF;
	border: 1px solid var(--border);
	border-left: 4px solid var(--primary);
	border-radius: 14px;
	padding: 16px 18px;
	box-shadow: var(--shadow-sm);
}

.highlight-tag {
	display: inline-block;
	font-size: 11px;
	font-weight: 800;
	text-transform: uppercase;
	letter-spacing: 0.6px;
	color: var(--primary);
	background: var(--bg-secondary);
	padding: 3px 9px;
	border-radius: 999px;
	margin-bottom: 8px;
}

.highlight-card h3 {
	font-size: 16px;
	font-weight: 700;
	margin-bottom: 4px;
}

.highlight-card p {
	font-size: 13px;
	color: var(--text-muted);
}

/* Popular Dishes Strip */
.section-head {
	display: flex;
	align-items: flex-end;
	justify-content: space-between;
	flex-wrap: wrap;
	gap: 14px;
	margin-bottom: 18px;
}

.section-title {
	font-size: 22px;
	font-weight: 800;
	color: var(--text);
}

.section-sub {
	font-size: 13px;
	color: var(--text-muted);
}

.popular-strip {
	background: var(--bg-light);
	border-radius: var(--radius-lg);
	padding: 22px;
	margin-bottom: 34px;
}

.popular-grid {
	display: grid;
	grid-template-columns: repeat(auto-fill, minmax(260px, 1fr));
	gap: 16px;
}

.popular-mini {
	background: #FFFFFF;
	border: 1px solid var(--border);
	border-radius: 14px;
	padding: 12px;
	display: flex;
	align-items: center;
	gap: 12px;
	box-shadow: var(--shadow-sm);
	transition: transform 0.2s ease;
}

.popular-mini:hover {
	transform: translateY(-3px);
}

.popular-mini img {
	width: 72px;
	height: 72px;
	border-radius: 10px;
	object-fit: cover;
	flex-shrink: 0;
}

.popular-mini-info h4 {
	font-size: 15px;
	font-weight: 700;
	margin-bottom: 3px;
}

.popular-mini-meta {
	display: flex;
	align-items: center;
	gap: 10px;
	font-size: 13px;
	font-weight: 700;
	color: var(--primary);
}

/* Search & Filter Toolbar */
.menu-toolbar {
	background: var(--bg-light);
	border-radius: 16px;
	padding: 14px 16px;
	display: flex;
	align-items: center;
	justify-content: space-between;
	flex-wrap: wrap;
	gap: 14px;
	margin-bottom: 24px;
}

.search-box {
	flex: 1 1 280px;
	background: #FFFFFF;
	border: 1px solid var(--border);
	border-radius: 12px;
	padding: 9px 14px;
	display: flex;
	align-items: center;
	gap: 10px;
}

.search-box svg {
	color: var(--primary);
	flex-shrink: 0;
}

.search-box input {
	flex: 1;
	border: none;
	outline: none;
	font-size: 14px;
	color: var(--text);
}

.filter-pills {
	display: flex;
	flex-wrap: wrap;
	gap: 8px;
}

.filter-btn {
	border: 1px solid var(--border);
	background: #FFFFFF;
	color: var(--text);
	padding: 8px 14px;
	border-radius: 999px;
	font-size: 13px;
	font-weight: 600;
	cursor: pointer;
	transition: all 0.2s ease;
}

.filter-btn:hover {
	border-color: var(--primary);
	background: var(--bg-secondary);
}

.filter-btn.active {
	background: var(--primary);
	border-color: var(--primary);
	color: #FFFFFF;
}

/* Menu Grid & Cards */
.menu-grid {
	display: grid;
	grid-template-columns: repeat(auto-fill, minmax(290px, 1fr));
	gap: 22px;
}

.menu-card {
	background: #FFFFFF;
	border: 1px solid var(--border);
	border-radius: var(--radius-lg);
	overflow: hidden;
	box-shadow: var(--shadow-sm);
	display: flex;
	flex-direction: column;
	height: 100%;
	transition: transform 0.25s ease, box-shadow 0.25s ease, border-color 0.25s ease;
}

.menu-card:hover {
	transform: translateY(-5px);
	box-shadow: var(--shadow-md);
	border-color: rgba(232, 77, 54, 0.28);
}

.menu-card.is-hidden {
	display: none;
}

.dish-img-wrap {
	position: relative;
	height: 195px;
	background: var(--bg-light);
	overflow: hidden;
}

.dish-img-wrap img {
	width: 100%;
	height: 100%;
	object-fit: cover;
	transition: transform 0.35s ease;
}

.menu-card:hover .dish-img-wrap img {
	transform: scale(1.05);
}

.diet-badge {
	position: absolute;
	top: 12px;
	left: 12px;
	background: rgba(255, 255, 255, 0.95);
	padding: 4px 9px;
	border-radius: 8px;
	display: inline-flex;
	align-items: center;
	gap: 5px;
	font-size: 11px;
	font-weight: 700;
	box-shadow: 0 2px 8px rgba(0, 0, 0, 0.12);
}

.diet-square {
	width: 12px;
	height: 12px;
	border-radius: 2px;
	display: inline-flex;
	align-items: center;
	justify-content: center;
}

.diet-square::after {
	content: "";
	width: 6px;
	height: 6px;
	border-radius: 50%;
}

.diet-veg .diet-square {
	border: 1.5px solid var(--veg);
}

.diet-veg .diet-square::after {
	background: var(--veg);
}

.diet-veg {
	color: var(--veg);
}

.diet-nonveg .diet-square {
	border: 1.5px solid var(--nonveg);
}

.diet-nonveg .diet-square::after {
	background: var(--nonveg);
}

.diet-nonveg {
	color: var(--nonveg);
}

.dish-rating-pill {
	position: absolute;
	top: 12px;
	right: 12px;
	background: #1B8E3E;
	color: #FFFFFF;
	font-size: 12px;
	font-weight: 700;
	padding: 4px 9px;
	border-radius: 8px;
}

.in-cart-chip {
	position: absolute;
	bottom: 10px;
	left: 12px;
	background: var(--primary);
	color: #FFFFFF;
	font-size: 11px;
	font-weight: 700;
	padding: 4px 10px;
	border-radius: 999px;
	box-shadow: 0 3px 10px rgba(0, 0, 0, 0.2);
}

.dish-body {
	padding: 16px 18px 18px;
	display: flex;
	flex-direction: column;
	flex: 1;
}

.dish-title {
	font-size: 18px;
	font-weight: 700;
	color: var(--text);
	margin-bottom: 6px;
}

.dish-desc {
	font-size: 13px;
	color: var(--text-muted);
	margin-bottom: 16px;
	display: -webkit-box;
	-webkit-line-clamp: 2;
	-webkit-box-orient: vertical;
	overflow: hidden;
	min-height: 38px;
}

.dish-footer {
	margin-top: auto;
	padding-top: 12px;
	border-top: 1px solid var(--bg-light);
	display: flex;
	flex-direction: column;
	gap: 10px;
}

.price-row {
	display: flex;
	align-items: center;
	justify-content: space-between;
}

.dish-price {
	font-size: 20px;
	font-weight: 800;
	color: var(--text);
}

.qty-hint {
	display: none;
	font-size: 12px;
	font-weight: 600;
	color: var(--primary);
}

.cart-form {
	display: flex;
	align-items: center;
	gap: 10px;
}

.qty-control {
	display: inline-flex;
	align-items: center;
	border: 1.5px solid var(--border);
	border-radius: 10px;
	overflow: hidden;
	background: var(--bg-light);
	transition: border-color 0.2s ease;
}

.qty-control.needs-qty {
	border-color: var(--primary);
	box-shadow: 0 0 0 3px rgba(232, 77, 54, 0.16);
}

.qty-step {
	width: 32px;
	height: 36px;
	border: none;
	background: transparent;
	color: var(--text);
	font-size: 17px;
	font-weight: 700;
	cursor: pointer;
	transition: background-color 0.15s ease;
}

.qty-step:hover {
	background: var(--bg-secondary);
	color: var(--primary);
}

.qty-input {
	width: 34px;
	height: 36px;
	border: none;
	background: #FFFFFF;
	text-align: center;
	font-size: 14px;
	font-weight: 700;
	color: var(--text);
	outline: none;
}

.add-btn {
	flex: 1;
	height: 38px;
	border: none;
	border-radius: 10px;
	background: var(--primary);
	color: #FFFFFF;
	font-size: 14px;
	font-weight: 700;
	cursor: pointer;
	transition: background-color 0.2s ease, transform 0.15s ease;
}

.add-btn.in-cart-btn {
	background: var(--text);
}

.add-btn:hover:not(:disabled) {
	background: var(--primary-dark);
	transform: translateY(-1px);
}

.add-btn:disabled {
	opacity: 0.7;
	cursor: wait;
}

/* Pagination & Empty State */
.pagination-bar {
	margin-top: 28px;
	display: flex;
	justify-content: center;
	align-items: center;
	gap: 8px;
	flex-wrap: wrap;
}

.page-btn {
	min-width: 38px;
	height: 38px;
	padding: 0 12px;
	border-radius: 10px;
	border: 1px solid var(--border);
	background: #FFFFFF;
	color: var(--text);
	font-weight: 700;
	cursor: pointer;
}

.page-btn.active {
	background: var(--primary);
	border-color: var(--primary);
	color: #FFFFFF;
}

.empty-box {
	display: none;
	text-align: center;
	background: var(--bg-secondary);
	border: 1px dashed rgba(232, 77, 54, 0.35);
	border-radius: var(--radius-lg);
	padding: 44px 20px;
}

.empty-box h3 {
	margin-bottom: 8px;
}

.empty-box p {
	font-size: 14px;
	color: var(--text-muted);
}

/* Responsive */
@media (max-width: 900px) {
	.restaurant-hero {
		grid-template-columns: 1fr;
	}

	.hero-thumb {
		height: 200px;
	}

	.highlights-grid {
		grid-template-columns: 1fr;
	}
}

@media (max-width: 640px) {
	.back-link {
		display: none;
	}

	.nav-pill {
		display: none;
	}

	.page-wrap {
		padding: 18px 16px 48px;
	}
}
</style>
</head>
<body>

	<!-- Sticky Navbar -->
	<nav class="navbar">
		<div class="nav-inner">
			<div class="nav-left">
				<a href="RestaurantServlet" class="logo">
					<span class="logo-badge" aria-hidden="true">
						<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
							<path d="M3 2v7c0 1.1.9 2 2 2h4a2 2 0 0 0 2-2V2"/>
							<path d="M7 2v20"/>
							<path d="M21 15V2v0a5 5 0 0 0-5 5v6c0 1.1.9 2 2 2h3Zm0 0v7"/>
						</svg>
					</span>
					<span>Foodie</span>
				</a>
				<a href="RestaurantServlet" class="back-link">&larr; All Restaurants</a>
			</div>

			<div class="nav-actions">
				<% if (loggedInUser != null) { %>
					<a href="Profile.jsp" class="nav-pill">Hi, <%= loggedInUser.getUsername() %></a>
				<% } else { %>
					<a href="login.html" class="nav-pill">Login</a>
				<% } %>
				<a href="Cart.jsp" class="cart-btn">
					<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
						<circle cx="9" cy="21" r="1"/>
						<circle cx="20" cy="21" r="1"/>
						<path d="M1 1h4l2.68 13.39a2 2 0 0 0 2 1.61h9.72a2 2 0 0 0 2-1.61L23 6H6"/>
					</svg>
					<span>View Cart</span>
					<span class="cart-count"><%= cartCount %></span>
				</a>
			</div>
		</div>
	</nav>

	<main class="page-wrap">

		<!-- Restaurant Header -->
		<section class="restaurant-hero">
			<div class="hero-thumb">
				<img src="<%= request.getContextPath() %>/<%= displayHeroImg %>"
				     alt="<%= displayRestaurantName %>">
			</div>

			<div>
				<div class="hero-meta-top">
					<h1 class="hero-title"><%= displayRestaurantName %></h1>
					<span class="hero-rating-box">&#9733; <%= displayRating %></span>
				</div>
				<p class="hero-cuisine"><%= displayCuisine %> &bull; <%= displayAddress %></p>

				<div class="hero-badges">
					<span class="meta-chip">
						<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2">
							<circle cx="12" cy="12" r="10"/>
							<polyline points="12 6 12 12 16 14"/>
						</svg>
						<%= displayEta %> mins delivery
					</span>
					<span class="meta-chip">
						<svg width="14" height="14" viewBox="0 0 24 24" fill="currentColor">
							<path d="M12 2C8.13 2 5 5.13 5 9c0 5.25 7 13 7 13s7-7.75 7-13c0-3.87-3.13-7-7-7zm0 9.5a2.5 2.5 0 1 1 0-5 2.5 2.5 0 0 1 0 5z"/>
						</svg>
						<%= displayAddress %>
					</span>
					<span class="meta-chip"><%= allMenus.size() %> Dishes Available</span>
				</div>
			</div>
		</section>

		<!-- Restaurant-Specific Configurable Highlights -->
		<section class="highlights-grid">
			<% for (String[] hl : restaurantHighlights) { %>
			<div class="highlight-card">
				<span class="highlight-tag"><%= hl[0] %></span>
				<h3><%= hl[1] %></h3>
				<p><%= hl[2] %></p>
			</div>
			<% } %>
		</section>

		<!-- Popular Dishes Section -->
		<% if (!popularDishes.isEmpty()) { %>
		<section class="popular-strip">
			<div class="section-head">
				<div>
					<h2 class="section-title">Popular Dishes</h2>
					<p class="section-sub">Top-rated items from <%= displayRestaurantName %></p>
				</div>
			</div>

			<div class="popular-grid">
				<%
				int maxPop = Math.min(4, popularDishes.size());
				for (int i = 0; i < maxPop; i++) {
					Menu pm = popularDishes.get(i);
				%>
				<div class="popular-mini">
					<img src="<%= request.getContextPath() %>/<%= pm.getImagePath() %>"
					     alt="<%= pm.getItemName() %>"
					     loading="lazy"
					     decoding="async">
					<div class="popular-mini-info">
						<h4><%= pm.getItemName() %></h4>
						<div class="popular-mini-meta">
							<span>&#8377;<%= String.format("%.2f", pm.getPrice()) %></span>
							<span style="color:#1B8E3E;">&#9733; <%= pm.getRating() %></span>
						</div>
					</div>
				</div>
				<% } %>
			</div>
		</section>
		<% } %>

		<!-- Complete Menu Section -->
		<section>
			<div class="section-head">
				<div>
					<h2 class="section-title">Complete Menu</h2>
					<p class="section-sub" id="menuCountLabel">Showing <%= allMenus.size() %> items</p>
				</div>
			</div>

			<div class="menu-toolbar">
				<div class="search-box">
					<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round">
						<circle cx="11" cy="11" r="8"/>
						<line x1="21" y1="21" x2="16.65" y2="16.65"/>
					</svg>
					<input type="text" id="menuSearchInput" placeholder="Search dishes in <%= displayRestaurantName %>...">
				</div>

				<div class="filter-pills" id="menuFilterPills">
					<button type="button" class="filter-btn active" data-filter="all">All</button>
					<button type="button" class="filter-btn" data-filter="veg">Veg</button>
					<button type="button" class="filter-btn" data-filter="nonveg">Non-Veg</button>
					<button type="button" class="filter-btn" data-filter="mains">Main Course</button>
					<button type="button" class="filter-btn" data-filter="starters">Starters &amp; Sides</button>
					<button type="button" class="filter-btn" data-filter="desserts">Desserts &amp; Drinks</button>
				</div>
			</div>

			<% if (!allMenus.isEmpty()) { %>
			<div class="menu-grid" id="menuGrid">
				<%
				for (Menu menu : allMenus) {
					String diet = classifyDiet(menu.getItemName(), menu.getDescription());
					String cat = classifyCategory(menu.getItemName(), menu.getDescription());

					int existingQty = 0;
					boolean inCart = false;
					if (cart != null && cart.getItems() != null && sessionRestaurantId != null
							&& sessionRestaurantId == menu.getRestaurantId()) {
						CartItem existingItem = cart.getItems().get(menu.getMenuId());
						if (existingItem != null && existingItem.getQuantity() > 0) {
							existingQty = existingItem.getQuantity();
							inCart = true;
						}
					}
				%>
				<article class="menu-card"
				         data-name="<%= menu.getItemName().toLowerCase() %>"
				         data-desc="<%= (menu.getDescription() != null ? menu.getDescription().toLowerCase() : "") %>"
				         data-diet="<%= diet %>"
				         data-category="<%= cat %>">
					<div class="dish-img-wrap">
						<img src="<%= request.getContextPath() %>/<%= menu.getImagePath() %>"
						     alt="<%= menu.getItemName() %>"
						     loading="lazy"
						     decoding="async">

						<% if ("veg".equals(diet)) { %>
							<span class="diet-badge diet-veg">
								<span class="diet-square"></span> Veg
							</span>
						<% } else if ("nonveg".equals(diet)) { %>
							<span class="diet-badge diet-nonveg">
								<span class="diet-square"></span> Non-Veg
							</span>
						<% } %>

						<span class="dish-rating-pill">&#9733; <%= menu.getRating() %></span>

						<% if (inCart) { %>
							<span class="in-cart-chip">In Cart: <%= existingQty %></span>
						<% } %>
					</div>

					<div class="dish-body">
						<h3 class="dish-title"><%= menu.getItemName() %></h3>
						<p class="dish-desc"><%= menu.getDescription() %></p>

						<div class="dish-footer">
							<div class="price-row">
								<span class="dish-price">&#8377;<%= String.format("%.2f", menu.getPrice()) %></span>
								<span class="qty-hint">Tap + to select quantity</span>
							</div>

							<form action="CartServlet" method="post" class="cart-form" data-incart="<%= inCart %>">
								<input type="hidden" name="menuId" value="<%= menu.getMenuId() %>">
								<input type="hidden" name="restaurantId" value="<%= menu.getRestaurantId() %>">
								<input type="hidden" name="action" value="<%= inCart ? "update" : "add" %>">

								<div class="qty-control">
									<button type="button" class="qty-step qty-dec" aria-label="Decrease quantity">&minus;</button>
									<input type="number" name="quantity" class="qty-input" value="<%= existingQty %>" min="0" max="20" readonly>
									<button type="button" class="qty-step qty-inc" aria-label="Increase quantity">+</button>
								</div>

								<button type="submit" class="add-btn <%= inCart ? "in-cart-btn" : "" %>">
									<%= inCart ? "Update Cart" : "Add to Cart" %>
								</button>
							</form>
						</div>
					</div>
				</article>
				<% } %>
			</div>

			<div class="empty-box" id="emptyMenuBox">
				<h3>No dishes match your filter</h3>
				<p>Try clearing the search box or choosing another food category.</p>
			</div>

			<div class="pagination-bar" id="paginationBar"></div>

			<% } else { %>
			<div class="empty-box" style="display:block;">
				<h3>No Menu Items Found</h3>
				<p>This restaurant does not have any active dishes listed right now.</p>
			</div>
			<% } %>
		</section>

	</main>

	<script>
	(function() {
		const searchInput = document.getElementById("menuSearchInput");
		const filterButtons = document.querySelectorAll("#menuFilterPills .filter-btn");
		const cards = Array.from(document.querySelectorAll("#menuGrid .menu-card"));
		const countLabel = document.getElementById("menuCountLabel");
		const emptyBox = document.getElementById("emptyMenuBox");
		const paginationBar = document.getElementById("paginationBar");
		const menuGrid = document.getElementById("menuGrid");

		const PAGE_SIZE = 12;
		let activeFilter = "all";
		let currentPage = 1;

		function renderMenu() {
			if (!cards.length) return;
			const query = searchInput ? searchInput.value.trim().toLowerCase() : "";

			const matched = cards.filter(function(card) {
				const name = card.getAttribute("data-name") || "";
				const desc = card.getAttribute("data-desc") || "";
				const diet = card.getAttribute("data-diet") || "";
				const cat = card.getAttribute("data-category") || "";

				const matchesQuery = !query || name.includes(query) || desc.includes(query);
				let matchesFilter = true;
				if (activeFilter === "veg" || activeFilter === "nonveg") {
					matchesFilter = (diet === activeFilter);
				} else if (activeFilter !== "all") {
					matchesFilter = (cat === activeFilter);
				}
				return matchesQuery && matchesFilter;
			});

			const totalPages = Math.max(1, Math.ceil(matched.length / PAGE_SIZE));
			if (currentPage > totalPages) currentPage = totalPages;

			const startIdx = (currentPage - 1) * PAGE_SIZE;
			const endIdx = startIdx + PAGE_SIZE;

			cards.forEach(function(card) {
				card.classList.add("is-hidden");
			});

			matched.slice(startIdx, endIdx).forEach(function(card) {
				card.classList.remove("is-hidden");
			});

			if (countLabel) {
				countLabel.textContent = "Showing " + matched.length + (matched.length === 1 ? " item" : " items");
			}
			if (emptyBox) {
				emptyBox.style.display = matched.length === 0 ? "block" : "none";
			}

			if (paginationBar) {
				paginationBar.innerHTML = "";
				if (matched.length > PAGE_SIZE) {
					for (let p = 1; p <= totalPages; p++) {
						const btn = document.createElement("button");
						btn.type = "button";
						btn.className = "page-btn" + (p === currentPage ? " active" : "");
						btn.textContent = p;
						btn.addEventListener("click", function() {
							currentPage = p;
							renderMenu();
							menuGrid.scrollIntoView({ behavior: "smooth", block: "start" });
						});
						paginationBar.appendChild(btn);
					}
				}
			}
		}

		if (searchInput) {
			searchInput.addEventListener("input", function() {
				currentPage = 1;
				renderMenu();
			});
		}

		filterButtons.forEach(function(btn) {
			btn.addEventListener("click", function() {
				filterButtons.forEach(function(b) { b.classList.remove("active"); });
				btn.classList.add("active");
				activeFilter = btn.getAttribute("data-filter");
				currentPage = 1;
				renderMenu();
			});
		});

		if (menuGrid) {
			menuGrid.addEventListener("click", function(e) {
				const dec = e.target.closest(".qty-dec");
				const inc = e.target.closest(".qty-inc");
				if (!dec && !inc) return;

				const control = e.target.closest(".qty-control");
				const input = control.querySelector(".qty-input");
				const footer = e.target.closest(".dish-footer");
				const hint = footer ? footer.querySelector(".qty-hint") : null;

				let val = parseInt(input.value, 10);
				if (isNaN(val)) val = 0;
				if (dec && val > 0) val--;
				if (inc && val < 20) val++;
				input.value = val;

				if (val > 0) {
					control.classList.remove("needs-qty");
					if (hint) hint.style.display = "none";
				}
			});

			menuGrid.addEventListener("submit", function(e) {
				const form = e.target.closest(".cart-form");
				if (!form) return;

				const inCart = form.getAttribute("data-incart") === "true";
				const qtyInput = form.querySelector(".qty-input");
				const control = form.querySelector(".qty-control");
				const footer = form.closest(".dish-footer");
				const hint = footer ? footer.querySelector(".qty-hint") : null;
				const qty = parseInt(qtyInput.value, 10);

				if (isNaN(qty) || qty < 0 || qty > 20) {
					e.preventDefault();
					qtyInput.value = 0;
					return;
				}

				/* Block adding 0 quantity for items not in cart */
				if (!inCart && qty === 0) {
					e.preventDefault();
					if (control) control.classList.add("needs-qty");
					if (hint) hint.style.display = "inline";
					return;
				}

				const submitBtn = form.querySelector(".add-btn");
				if (submitBtn.disabled) {
					e.preventDefault();
					return;
				}
				submitBtn.disabled = true;
				submitBtn.textContent = inCart ? "Updating..." : "Adding...";
			});
		}

		renderMenu();
	})();
	</script>

</body>
</html>