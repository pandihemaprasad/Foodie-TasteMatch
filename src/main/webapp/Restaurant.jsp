<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="java.util.List"%>
<%@ page import="java.util.ArrayList"%>
<%@ page import="com.food.Model.Restaurant"%>
<%@ page import="com.food.Model.User"%>
<%@ page import="com.food.Model.Cart"%>
<%@ page import="com.food.Model.CartItem"%>

<%
List<Restaurant> allRestaurants = (List<Restaurant>) request.getAttribute("allRestaurants");
if (allRestaurants == null) {
	allRestaurants = new ArrayList<>();
}

List<Restaurant> trendingRestaurants = new ArrayList<>();
for (Restaurant res : allRestaurants) {
	if (res.getRating() >= 4.5f) {
		trendingRestaurants.add(res);
	}
}

User loggedInUser = (User) session.getAttribute("user");
Cart cart = (Cart) session.getAttribute("cart");
int cartCount = 0;
if (cart != null && cart.getItems() != null) {
	for (CartItem item : cart.getItems().values()) {
		cartCount += item.getQuantity();
	}
}
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Foodie — Order Food Online</title>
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
	--shadow-sm: 0 4px 14px rgba(37, 37, 37, 0.06);
	--shadow-md: 0 12px 28px rgba(37, 37, 37, 0.12);
	--radius-md: 14px;
	--radius-lg: 20px;
}

* {
	margin: 0;
	padding: 0;
	box-sizing: border-box;
	font-family: 'Segoe UI', -apple-system, BlinkMacSystemFont, Roboto, sans-serif;
}

html {
	scroll-behavior: smooth;
}

body {
	background-color: var(--bg);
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
	gap: 20px;
}

.brand-wrap {
	display: flex;
	align-items: center;
	gap: 18px;
}

.logo {
	display: flex;
	align-items: center;
	gap: 10px;
	font-size: 26px;
	font-weight: 800;
	color: var(--primary);
	letter-spacing: -0.5px;
}

.logo-badge {
	width: 38px;
	height: 38px;
	border-radius: 11px;
	background: var(--primary);
	color: #FFFFFF;
	display: inline-flex;
	align-items: center;
	justify-content: center;
	box-shadow: 0 4px 12px rgba(232, 77, 54, 0.3);
}

.location-pill {
	display: inline-flex;
	align-items: center;
	gap: 6px;
	background: var(--bg-secondary);
	color: var(--text);
	padding: 7px 14px;
	border-radius: 999px;
	font-size: 13px;
	font-weight: 600;
	border: 1px solid rgba(232, 77, 54, 0.16);
}

.location-pill svg {
	color: var(--primary);
}

.nav-links {
	list-style: none;
	display: flex;
	align-items: center;
	gap: 10px;
}

.nav-link {
	display: inline-flex;
	align-items: center;
	gap: 7px;
	padding: 9px 15px;
	border-radius: 10px;
	font-size: 14px;
	font-weight: 600;
	color: var(--text);
	transition: background-color 0.2s ease, color 0.2s ease;
}

.nav-link:hover,
.nav-link.active {
	background-color: var(--bg-secondary);
	color: var(--primary);
}

.tastematch-nav {
	background-color: var(--bg-secondary);
	color: var(--primary);
	border: 1px solid rgba(232, 77, 54, 0.22);
}

.nav-btn-primary {
	background-color: var(--primary);
	color: #FFFFFF;
	padding: 9px 18px;
	border-radius: 10px;
	font-size: 14px;
	font-weight: 600;
	transition: background-color 0.2s ease, transform 0.2s ease;
}

.nav-btn-primary:hover {
	background-color: var(--primary-dark);
	transform: translateY(-1px);
	color: #FFFFFF;
}

.cart-link {
	position: relative;
	background: var(--bg-light);
}

.cart-badge {
	background: var(--primary);
	color: #FFFFFF;
	font-size: 11px;
	font-weight: 700;
	min-width: 20px;
	height: 20px;
	padding: 0 6px;
	border-radius: 999px;
	display: inline-flex;
	align-items: center;
	justify-content: center;
}

.menu-toggle {
	display: none;
	background: var(--bg-light);
	border: 1px solid var(--border);
	border-radius: 10px;
	padding: 8px 10px;
	cursor: pointer;
	color: var(--text);
}

/* Hero Section */
.hero {
	position: relative;
	background:
		linear-gradient(105deg, rgba(20, 20, 20, 0.84) 0%, rgba(37, 37, 37, 0.62) 55%, rgba(232, 77, 54, 0.35) 100%),
		url("https://images.unsplash.com/photo-1504674900247-0877df9cc836?auto=format&fit=crop&w=1600&q=80");
	background-size: cover;
	background-position: center;
	padding: 72px 24px 82px;
	color: #FFFFFF;
}

.hero-content {
	max-width: 920px;
	margin: 0 auto;
	text-align: center;
}

.hero-tag {
	display: inline-flex;
	align-items: center;
	gap: 8px;
	background: rgba(255, 244, 237, 0.16);
	border: 1px solid rgba(255, 255, 255, 0.28);
	backdrop-filter: blur(6px);
	color: #FFFFFF;
	padding: 6px 16px;
	border-radius: 999px;
	font-size: 13px;
	font-weight: 600;
	margin-bottom: 18px;
}

.hero h1 {
	font-size: clamp(32px, 5vw, 52px);
	font-weight: 800;
	line-height: 1.15;
	letter-spacing: -0.8px;
	margin-bottom: 14px;
}

.hero h1 span {
	color: #FFB4A8;
}

.hero-subtitle {
	font-size: 16px;
	color: rgba(255, 255, 255, 0.9);
	max-width: 600px;
	margin: 0 auto 28px;
}

/* Modern Search Bar */
.search-wrapper {
	max-width: 680px;
	margin: 0 auto;
	background: #FFFFFF;
	border-radius: 16px;
	padding: 7px 8px 7px 18px;
	display: flex;
	align-items: center;
	gap: 12px;
	box-shadow: 0 18px 40px rgba(0, 0, 0, 0.22);
}

.search-icon {
	color: var(--primary);
	flex-shrink: 0;
}

.search-wrapper input {
	flex: 1;
	border: none;
	outline: none;
	font-size: 15px;
	color: var(--text);
	background: transparent;
	padding: 10px 0;
}

.search-wrapper input::placeholder {
	color: #888888;
}

.search-clear {
	display: none;
	background: var(--bg-light);
	border: none;
	color: var(--text-muted);
	width: 28px;
	height: 28px;
	border-radius: 50%;
	cursor: pointer;
	font-size: 14px;
	font-weight: 700;
}

.search-btn {
	background: var(--primary);
	color: #FFFFFF;
	border: none;
	border-radius: 12px;
	padding: 12px 24px;
	font-size: 14px;
	font-weight: 700;
	cursor: pointer;
	transition: background-color 0.2s ease, transform 0.2s ease;
}

.search-btn:hover {
	background: var(--primary-dark);
	transform: translateY(-1px);
}

/* Main Layout Sections */
.main-container {
	max-width: 1280px;
	margin: 0 auto;
	padding: 36px 24px 64px;
}

.section-block {
	margin-bottom: 44px;
}

.section-header {
	display: flex;
	align-items: flex-end;
	justify-content: space-between;
	gap: 16px;
	margin-bottom: 20px;
	flex-wrap: wrap;
}

.section-title {
	font-size: 24px;
	font-weight: 800;
	color: var(--text);
	letter-spacing: -0.3px;
}

.section-subtitle {
	font-size: 14px;
	color: var(--text-muted);
	margin-top: 2px;
}

.result-count {
	font-size: 13px;
	font-weight: 600;
	color: var(--primary);
	background: var(--bg-secondary);
	padding: 6px 14px;
	border-radius: 999px;
}

/* Food Categories */
.categories-row {
	display: flex;
	gap: 14px;
	overflow-x: auto;
	padding: 4px 2px 10px;
	scrollbar-width: thin;
}

.category-pill {
	flex: 0 0 auto;
	display: inline-flex;
	align-items: center;
	gap: 10px;
	padding: 10px 18px;
	border-radius: 999px;
	border: 1.5px solid var(--border);
	background: var(--bg);
	color: var(--text);
	font-size: 14px;
	font-weight: 600;
	cursor: pointer;
	transition: all 0.22s ease;
}

.category-pill:hover {
	border-color: var(--primary);
	background: var(--bg-secondary);
	transform: translateY(-2px);
}

.category-pill.active {
	background: var(--primary);
	border-color: var(--primary);
	color: #FFFFFF;
	box-shadow: 0 6px 16px rgba(232, 77, 54, 0.25);
}

.category-icon {
	width: 28px;
	height: 28px;
	border-radius: 50%;
	background: var(--bg-secondary);
	color: var(--primary);
	display: inline-flex;
	align-items: center;
	justify-content: center;
	font-size: 13px;
	font-weight: 800;
}

.category-pill.active .category-icon {
	background: rgba(255, 255, 255, 0.22);
	color: #FFFFFF;
}

/* Special Offers & Discount Banners */
.offers-grid {
	display: grid;
	grid-template-columns: repeat(3, 1fr);
	gap: 18px;
}

.offer-banner {
	position: relative;
	overflow: hidden;
	border-radius: var(--radius-lg);
	padding: 22px 24px;
	background: var(--bg-secondary);
	border: 1px solid rgba(232, 77, 54, 0.16);
	display: flex;
	flex-direction: column;
	justify-content: space-between;
	gap: 12px;
	transition: transform 0.25s ease, box-shadow 0.25s ease;
}

.offer-banner.highlight {
	background: linear-gradient(135deg, #E84D36 0%, #c93b25 100%);
	color: #FFFFFF;
	border: none;
}

.offer-banner:hover {
	transform: translateY(-4px);
	box-shadow: var(--shadow-sm);
}

.offer-badge {
	display: inline-block;
	width: fit-content;
	font-size: 11px;
	font-weight: 800;
	text-transform: uppercase;
	letter-spacing: 0.7px;
	padding: 4px 10px;
	border-radius: 999px;
	background: rgba(232, 77, 54, 0.12);
	color: var(--primary);
}

.offer-banner.highlight .offer-badge {
	background: rgba(255, 255, 255, 0.22);
	color: #FFFFFF;
}

.offer-banner h3 {
	font-size: 20px;
	font-weight: 800;
}

.offer-banner p {
	font-size: 13px;
	color: var(--text-muted);
}

.offer-banner.highlight p {
	color: rgba(255, 255, 255, 0.9);
}

.offer-code {
	display: inline-flex;
	align-items: center;
	width: fit-content;
	font-size: 12px;
	font-weight: 700;
	padding: 5px 12px;
	border-radius: 8px;
	background: #FFFFFF;
	color: var(--primary);
	border: 1px dashed var(--primary);
}

/* Trending Horizontal Strip */
.trending-section {
	background: var(--bg-light);
	border-radius: var(--radius-lg);
	padding: 26px 24px;
}

.trending-grid {
	display: grid;
	grid-template-columns: repeat(auto-fill, minmax(260px, 1fr));
	gap: 20px;
}

/* Restaurant Grid & Professional Cards */
.restaurant-grid {
	display: grid;
	grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
	gap: 24px;
}

.restaurant-card-link {
	display: block;
	text-decoration: none;
	color: inherit;
}

.restaurant-card-link.hidden-card {
	display: none;
}

.card {
	height: 100%;
	background: var(--bg);
	border-radius: var(--radius-lg);
	overflow: hidden;
	border: 1px solid var(--border);
	box-shadow: var(--shadow-sm);
	transition: transform 0.28s ease, box-shadow 0.28s ease, border-color 0.28s ease;
	display: flex;
	flex-direction: column;
}

.restaurant-card-link:hover .card {
	transform: translateY(-6px);
	box-shadow: var(--shadow-md);
	border-color: rgba(232, 77, 54, 0.28);
}

.card-img-wrap {
	position: relative;
	height: 190px;
	overflow: hidden;
	background: var(--bg-light);
}

.card-img-wrap img {
	width: 100%;
	height: 100%;
	object-fit: cover;
	transition: transform 0.4s ease;
}

.restaurant-card-link:hover .card-img-wrap img {
	transform: scale(1.06);
}

.card-overlay-top {
	position: absolute;
	top: 12px;
	left: 12px;
	right: 12px;
	display: flex;
	justify-content: space-between;
	align-items: center;
	pointer-events: none;
}

.trending-tag {
	background: var(--primary);
	color: #FFFFFF;
	font-size: 11px;
	font-weight: 700;
	padding: 4px 10px;
	border-radius: 999px;
	box-shadow: 0 3px 10px rgba(0, 0, 0, 0.18);
}

.eta-pill {
	margin-left: auto;
	background: rgba(255, 255, 255, 0.95);
	color: var(--text);
	font-size: 12px;
	font-weight: 700;
	padding: 4px 10px;
	border-radius: 999px;
	box-shadow: 0 3px 10px rgba(0, 0, 0, 0.14);
}

.card-body {
	padding: 16px 18px 18px;
	display: flex;
	flex-direction: column;
	flex: 1;
}

.card-title-row {
	display: flex;
	align-items: flex-start;
	justify-content: space-between;
	gap: 10px;
	margin-bottom: 6px;
}

.restaurant-name {
	font-size: 18px;
	font-weight: 700;
	color: var(--text);
	line-height: 1.3;
	transition: color 0.2s ease;
}

.restaurant-card-link:hover .restaurant-name {
	color: var(--primary);
}

.rating-badge {
	flex-shrink: 0;
	display: inline-flex;
	align-items: center;
	gap: 4px;
	background: #1B8E3E;
	color: #FFFFFF;
	font-size: 12px;
	font-weight: 700;
	padding: 4px 8px;
	border-radius: 8px;
}

.cuisine-text {
	font-size: 14px;
	color: var(--text-muted);
	margin-bottom: 14px;
}

.card-footer {
	margin-top: auto;
	padding-top: 12px;
	border-top: 1px solid var(--bg-light);
	display: flex;
	align-items: center;
	justify-content: space-between;
	font-size: 13px;
	color: var(--text-muted);
	font-weight: 600;
}

.address-wrap {
	display: inline-flex;
	align-items: center;
	gap: 5px;
}

.address-wrap svg {
	color: var(--primary);
}

.view-menu-cta {
	color: var(--primary);
	font-weight: 700;
}

/* Empty Filter State */
.empty-state {
	display: none;
	text-align: center;
	background: var(--bg-secondary);
	border-radius: var(--radius-lg);
	padding: 48px 24px;
	border: 1px dashed rgba(232, 77, 54, 0.35);
}

.empty-state h3 {
	font-size: 20px;
	margin-bottom: 8px;
}

.empty-state p {
	font-size: 14px;
	color: var(--text-muted);
	margin-bottom: 18px;
}

.reset-filter-btn {
	background: var(--primary);
	color: #FFFFFF;
	border: none;
	padding: 10px 22px;
	border-radius: 10px;
	font-weight: 700;
	cursor: pointer;
}

/* Responsive Footer */
.footer {
	background: #252525;
	color: #F7F7F7;
	padding: 52px 24px 24px;
}

.footer-inner {
	max-width: 1280px;
	margin: 0 auto;
	display: grid;
	grid-template-columns: 2fr 1fr 1fr 1fr;
	gap: 32px;
	padding-bottom: 36px;
	border-bottom: 1px solid rgba(255, 255, 255, 0.12);
}

.footer-brand {
	font-size: 26px;
	font-weight: 800;
	color: var(--primary);
	margin-bottom: 10px;
}

.footer-desc {
	font-size: 14px;
	color: #CCCCCC;
	max-width: 320px;
}

.footer-col h4 {
	font-size: 15px;
	font-weight: 700;
	color: #FFFFFF;
	margin-bottom: 14px;
}

.footer-col ul {
	list-style: none;
	display: flex;
	flex-direction: column;
	gap: 9px;
}

.footer-col a {
	font-size: 14px;
	color: #CCCCCC;
	transition: color 0.2s ease;
}

.footer-col a:hover {
	color: var(--primary);
}

.footer-bottom {
	max-width: 1280px;
	margin: 20px auto 0;
	display: flex;
	justify-content: space-between;
	align-items: center;
	flex-wrap: wrap;
	gap: 12px;
	font-size: 13px;
	color: #AAAAAA;
}

/* Responsive Breakpoints */
@media (max-width: 960px) {
	.offers-grid {
		grid-template-columns: 1fr;
	}

	.footer-inner {
		grid-template-columns: 1fr 1fr;
	}
}

@media (max-width: 768px) {
	.location-pill {
		display: none;
	}

	.menu-toggle {
		display: inline-flex;
		align-items: center;
		justify-content: center;
	}

	.nav-links {
		display: none;
		position: absolute;
		top: 100%;
		left: 0;
		right: 0;
		background: #FFFFFF;
		flex-direction: column;
		align-items: stretch;
		padding: 14px 20px 20px;
		border-bottom: 1px solid var(--border);
		box-shadow: var(--shadow-md);
	}

	.nav-links.open {
		display: flex;
	}

	.hero {
		padding: 54px 18px 62px;
	}

	.search-wrapper {
		flex-wrap: wrap;
		padding: 10px 14px;
	}

	.search-btn {
		width: 100%;
	}

	.footer-inner {
		grid-template-columns: 1fr;
	}
}
</style>
</head>
<body>

	<!-- Sticky Navbar -->
	<nav class="navbar">
		<div class="nav-inner">
			<div class="brand-wrap">
				<a href="RestaurantServlet" class="logo">
					<span class="logo-badge" aria-hidden="true">
						<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
							<path d="M3 2v7c0 1.1.9 2 2 2h4a2 2 0 0 0 2-2V2"/>
							<path d="M7 2v20"/>
							<path d="M21 15V2v0a5 5 0 0 0-5 5v6c0 1.1.9 2 2 2h3Zm0 0v7"/>
						</svg>
					</span>
					<span>Foodie</span>
				</a>

				<span class="location-pill">
					<svg width="14" height="14" viewBox="0 0 24 24" fill="currentColor">
						<path d="M12 2C8.13 2 5 5.13 5 9c0 5.25 7 13 7 13s7-7.75 7-13c0-3.87-3.13-7-7-7zm0 9.5a2.5 2.5 0 1 1 0-5 2.5 2.5 0 0 1 0 5z"/>
					</svg>
					Bangalore
				</span>
			</div>

			<button type="button" class="menu-toggle" id="mobileMenuBtn" aria-label="Toggle navigation">
				<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round">
					<line x1="3" y1="6" x2="21" y2="6"/>
					<line x1="3" y1="12" x2="21" y2="12"/>
					<line x1="3" y1="18" x2="21" y2="18"/>
				</svg>
			</button>

			<ul class="nav-links" id="navLinks">
				<li><a href="RestaurantServlet" class="nav-link active">Home</a></li>
				<li><a href="TasteMatch.jsp" class="nav-link tastematch-nav">TasteMatch</a></li>
				<% if (loggedInUser == null) { %>
					<li><a href="login.html" class="nav-link">Login</a></li>
					<li><a href="Register.html" class="nav-btn-primary">Sign Up</a></li>
				<% } else { %>
					<li><a href="Profile.jsp" class="nav-link">Hi, <%= loggedInUser.getUsername() %></a></li>
				<% } %>
				<li>
					<a href="Cart.jsp" class="nav-link cart-link">
						<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
							<circle cx="9" cy="21" r="1"/>
							<circle cx="20" cy="21" r="1"/>
							<path d="M1 1h4l2.68 13.39a2 2 0 0 0 2 1.61h9.72a2 2 0 0 0 2-1.61L23 6H6"/>
						</svg>
						<span>Cart</span>
						<span class="cart-badge"><%= cartCount %></span>
					</a>
				</li>
				<li><a href="Profile.jsp" class="nav-link">Profile</a></li>
			</ul>
		</div>
	</nav>

	<!-- Hero Section -->
	<section class="hero">
		<div class="hero-content">
			<span class="hero-tag">Fastest Delivery Across Your City</span>
			<h1>Craving Something <span>Delicious?</span></h1>
			<p class="hero-subtitle">
				Explore top-rated local restaurants, try <a href="TasteMatch.jsp" style="color:#FFB4A8; text-decoration:underline;">TasteMatch &#10024;</a> for personalized picks, and enjoy hot doorstep delivery.
			</p>

			<div class="search-wrapper">
				<svg class="search-icon" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round">
					<circle cx="11" cy="11" r="8"/>
					<line x1="21" y1="21" x2="16.65" y2="16.65"/>
				</svg>
				<input type="text" id="restaurantSearch" placeholder="Search for restaurants, cuisines, or locations...">
				<button type="button" class="search-clear" id="clearSearchBtn" aria-label="Clear search">&times;</button>
				<button type="button" class="search-btn" id="searchSubmitBtn">Search</button>
			</div>
		</div>
	</section>

	<main class="main-container">

		<!-- Food Categories -->
		<section class="section-block">
			<div class="section-header">
				<div>
					<h2 class="section-title">What's on your mind?</h2>
					<p class="section-subtitle">Filter restaurants instantly by your favorite cuisine</p>
				</div>
			</div>

			<div class="categories-row" id="categoryRow">
				<button type="button" class="category-pill active" data-category="all">
					<span class="category-icon">All</span>
					<span>All Cuisines</span>
				</button>
				<button type="button" class="category-pill" data-category="biryani">
					<span class="category-icon">B</span>
					<span>Biryani</span>
				</button>
				<button type="button" class="category-pill" data-category="pizza">
					<span class="category-icon">P</span>
					<span>Pizza &amp; Italian</span>
				</button>
				<button type="button" class="category-pill" data-category="burger">
					<span class="category-icon">Bg</span>
					<span>Burgers</span>
				</button>
				<button type="button" class="category-pill" data-category="south indian">
					<span class="category-icon">S</span>
					<span>South Indian</span>
				</button>
				<button type="button" class="category-pill" data-category="chicken">
					<span class="category-icon">C</span>
					<span>Chicken &amp; Fast Food</span>
				</button>
				<button type="button" class="category-pill" data-category="mughlai">
					<span class="category-icon">M</span>
					<span>Mughlai</span>
				</button>
			</div>
		</section>

		<!-- Special Offers & Discount Banners -->
		<section class="section-block">
			<div class="section-header">
				<div>
					<h2 class="section-title">Deals &amp; TasteMatch Discovery</h2>
					<p class="section-subtitle">Find dishes tailored to your taste or explore local specials</p>
				</div>
			</div>

			<div class="offers-grid">
				<a href="TasteMatch.jsp" class="offer-banner highlight">
					<div>
						<span class="offer-badge">New Feature</span>
						<h3>Foodie TasteMatch &#10024;</h3>
						<p>Get personalized dish recommendations scored by your spice, budget, texture &amp; portion preferences.</p>
					</div>
					<span class="offer-code">Discover My Taste &rarr;</span>
				</a>

				<div class="offer-banner">
					<div>
						<span class="offer-badge">Quality Kitchens</span>
						<h3>Curated Local Favorites</h3>
						<p>Browse verified restaurants across Bangalore with real menu pricing and ratings.</p>
					</div>
					<span class="offer-code">Freshly Prepared</span>
				</div>

				<div class="offer-banner">
					<div>
						<span class="offer-badge">Express Delivery</span>
						<h3>Fresh in 15&#8211;35 Mins</h3>
						<p>Hot, hygienic, contactless doorstep delivery from local kitchens.</p>
					</div>
					<span class="offer-code">Fast Dispatch</span>
				</div>
			</div>
		</section>

		<!-- Trending Restaurants -->
		<% if (!trendingRestaurants.isEmpty()) { %>
		<section class="section-block trending-section" id="trendingSection">
			<div class="section-header">
				<div>
					<h2 class="section-title">Trending Restaurants</h2>
					<p class="section-subtitle">Highest-rated spots loved by Foodie customers</p>
				</div>
				<span class="result-count"><%= trendingRestaurants.size() %> Top Picks</span>
			</div>

			<div class="trending-grid">
				<% for (Restaurant tr : trendingRestaurants) { %>
				<a class="restaurant-card-link"
				   href="menu?restaurantID=<%= tr.getRestaurantId() %>&RESTAURANTnAME=<%= tr.getRestaurantName() %>">
					<div class="card">
						<div class="card-img-wrap">
							<img src="<%= request.getContextPath() %>/<%= tr.getImagePath() %>"
							     alt="<%= tr.getRestaurantName() %>">
							<div class="card-overlay-top">
								<span class="trending-tag">Trending</span>
								<span class="eta-pill"><%= tr.getDeliveryTime() %> mins</span>
							</div>
						</div>
						<div class="card-body">
							<div class="card-title-row">
								<h3 class="restaurant-name"><%= tr.getRestaurantName() %></h3>
								<span class="rating-badge">&#9733; <%= tr.getRating() %></span>
							</div>
							<p class="cuisine-text"><%= tr.getCuisineType() %></p>
							<div class="card-footer">
								<span class="address-wrap">
									<svg width="14" height="14" viewBox="0 0 24 24" fill="currentColor">
										<path d="M12 2C8.13 2 5 5.13 5 9c0 5.25 7 13 7 13s7-7.75 7-13c0-3.87-3.13-7-7-7zm0 9.5a2.5 2.5 0 1 1 0-5 2.5 2.5 0 0 1 0 5z"/>
									</svg>
									<%= tr.getAddress() %>
								</span>
								<span class="view-menu-cta">View Menu &rarr;</span>
							</div>
						</div>
					</div>
				</a>
				<% } %>
			</div>
		</section>
		<% } %>

		<!-- All Popular Restaurants -->
		<section class="section-block" id="allRestaurantsSection">
			<div class="section-header">
				<div>
					<h2 class="section-title">Popular Restaurants Near You</h2>
					<p class="section-subtitle">Click any restaurant card to browse its full menu</p>
				</div>
				<span class="result-count" id="restaurantCountBadge"><%= allRestaurants.size() %> Restaurants</span>
			</div>

			<div class="restaurant-grid" id="restaurantGrid">
				<% for (Restaurant r : allRestaurants) { %>
				<a class="restaurant-card-link filterable-card"
				   data-name="<%= r.getRestaurantName().toLowerCase() %>"
				   data-cuisine="<%= r.getCuisineType().toLowerCase() %>"
				   data-address="<%= r.getAddress().toLowerCase() %>"
				   href="menu?restaurantID=<%= r.getRestaurantId() %>&RESTAURANTnAME=<%= r.getRestaurantName() %>">
					<div class="card">
						<div class="card-img-wrap">
							<img src="<%= request.getContextPath() %>/<%= r.getImagePath() %>"
							     alt="<%= r.getRestaurantName() %>">
							<div class="card-overlay-top">
								<% if (r.getRating() >= 4.5f) { %>
									<span class="trending-tag">Top Rated</span>
								<% } %>
								<span class="eta-pill"><%= r.getDeliveryTime() %> mins</span>
							</div>
						</div>
						<div class="card-body">
							<div class="card-title-row">
								<h3 class="restaurant-name"><%= r.getRestaurantName() %></h3>
								<span class="rating-badge">&#9733; <%= r.getRating() %></span>
							</div>
							<p class="cuisine-text"><%= r.getCuisineType() %></p>
							<div class="card-footer">
								<span class="address-wrap">
									<svg width="14" height="14" viewBox="0 0 24 24" fill="currentColor">
										<path d="M12 2C8.13 2 5 5.13 5 9c0 5.25 7 13 7 13s7-7.75 7-13c0-3.87-3.13-7-7-7zm0 9.5a2.5 2.5 0 1 1 0-5 2.5 2.5 0 0 1 0 5z"/>
									</svg>
									<%= r.getAddress() %>
								</span>
								<span class="view-menu-cta">Order Now &rarr;</span>
							</div>
						</div>
					</div>
				</a>
				<% } %>
			</div>

			<div class="empty-state" id="emptyFilterState">
				<h3>No matching restaurants found</h3>
				<p>Try searching a different restaurant name, dish category, or reset your filters.</p>
				<button type="button" class="reset-filter-btn" id="resetFiltersBtn">Show All Restaurants</button>
			</div>
		</section>

	</main>

	<!-- Responsive Footer -->
	<footer class="footer">
		<div class="footer-inner">
			<div>
				<div class="footer-brand">Foodie</div>
				<p class="footer-desc">
					Discover great local restaurants, explore personalized TasteMatch dishes, and get freshly cooked food delivered fast.
				</p>
			</div>

			<div class="footer-col">
				<h4>Explore</h4>
				<ul>
					<li><a href="RestaurantServlet">All Restaurants</a></li>
					<li><a href="TasteMatch.jsp">TasteMatch &#10024;</a></li>
					<li><a href="#trendingSection">Trending Picks</a></li>
					<li><a href="Cart.jsp">Your Cart</a></li>
				</ul>
			</div>

			<div class="footer-col">
				<h4>Account</h4>
				<ul>
					<li><a href="login.html">Login</a></li>
					<li><a href="Register.html">Create Account</a></li>
					<li><a href="Profile.jsp">Profile</a></li>
				</ul>
			</div>

			<div class="footer-col">
				<h4>Service Promise</h4>
				<ul>
					<li><a href="#allRestaurantsSection">Freshly Prepared</a></li>
					<li><a href="#allRestaurantsSection">Contactless Delivery</a></li>
					<li><a href="#allRestaurantsSection">Secure Checkout</a></li>
				</ul>
			</div>
		</div>

		<div class="footer-bottom">
			<span>&copy; 2026 Foodie Delivery App. All rights reserved.</span>
			<span>Fast Delivery &bull; Fresh Food &bull; Happy Customers</span>
		</div>
	</footer>

	<script>
	(function() {
		const searchInput = document.getElementById("restaurantSearch");
		const clearBtn = document.getElementById("clearSearchBtn");
		const searchBtn = document.getElementById("searchSubmitBtn");
		const categoryButtons = document.querySelectorAll(".category-pill");
		const cards = document.querySelectorAll(".filterable-card");
		const countBadge = document.getElementById("restaurantCountBadge");
		const emptyState = document.getElementById("emptyFilterState");
		const resetFiltersBtn = document.getElementById("resetFiltersBtn");
		const allSection = document.getElementById("allRestaurantsSection");
		const mobileMenuBtn = document.getElementById("mobileMenuBtn");
		const navLinks = document.getElementById("navLinks");

		let activeCategory = "all";

		function matchesCategory(cuisine, name, category) {
			if (category === "all") return true;
			if (category === "pizza") {
				return cuisine.includes("pizza") || cuisine.includes("italian") || name.includes("pizza");
			}
			if (category === "burger") {
				return cuisine.includes("burger") || name.includes("burger") || name.includes("mcdonald") || name.includes("wendy");
			}
			if (category === "chicken") {
				return cuisine.includes("chicken") || cuisine.includes("fast food") || name.includes("kfc") || name.includes("popeyes") || name.includes("al baik");
			}
			return cuisine.includes(category) || name.includes(category);
		}

		function applyFilters() {
			const query = searchInput.value.trim().toLowerCase();
			clearBtn.style.display = query.length > 0 ? "inline-block" : "none";

			let visibleCount = 0;
			cards.forEach(function(card) {
				const name = card.getAttribute("data-name") || "";
				const cuisine = card.getAttribute("data-cuisine") || "";
				const address = card.getAttribute("data-address") || "";

				const matchesText = !query || name.includes(query) || cuisine.includes(query) || address.includes(query);
				const matchesCat = matchesCategory(cuisine, name, activeCategory);

				if (matchesText && matchesCat) {
					card.classList.remove("hidden-card");
					visibleCount++;
				} else {
					card.classList.add("hidden-card");
				}
			});

			countBadge.textContent = visibleCount + (visibleCount === 1 ? " Restaurant" : " Restaurants");
			emptyState.style.display = visibleCount === 0 ? "block" : "none";
		}

		searchInput.addEventListener("input", applyFilters);

		searchBtn.addEventListener("click", function() {
			applyFilters();
			allSection.scrollIntoView({ behavior: "smooth" });
		});

		clearBtn.addEventListener("click", function() {
			searchInput.value = "";
			applyFilters();
			searchInput.focus();
		});

		categoryButtons.forEach(function(btn) {
			btn.addEventListener("click", function() {
				categoryButtons.forEach(function(b) { b.classList.remove("active"); });
				btn.classList.add("active");
				activeCategory = btn.getAttribute("data-category");
				applyFilters();
			});
		});

		resetFiltersBtn.addEventListener("click", function() {
			searchInput.value = "";
			activeCategory = "all";
			categoryButtons.forEach(function(b) {
				b.classList.toggle("active", b.getAttribute("data-category") === "all");
			});
			applyFilters();
		});

		mobileMenuBtn.addEventListener("click", function() {
			navLinks.classList.toggle("open");
		});
	})();
	</script>

</body>
</html>