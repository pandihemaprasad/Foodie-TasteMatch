<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="com.food.Model.User"%>
<%@ page import="com.food.Model.Cart"%>
<%@ page import="com.food.Model.CartItem"%>
<%@ page import="com.food.Model.TastePreference"%>
<%@ page import="com.food.DAOImp.TastePreferenceDAOImp"%>

<%
User loggedInUser = (User) session.getAttribute("user");
TastePreference pref = (TastePreference) session.getAttribute("tastePreference");

if (loggedInUser != null) {
	try {
		TastePreferenceDAOImp prefDao = new TastePreferenceDAOImp();
		TastePreference dbPref = prefDao.getPreferenceByUserId(loggedInUser.getUserId());
		if (dbPref != null) {
			pref = dbPref;
			session.setAttribute("tastePreference", pref);
		}
	} catch (Exception ignored) {}
}

if (pref == null) {
	pref = new TastePreference();
}

String foodPref = pref.getFoodPreference() != null ? pref.getFoodPreference() : "BOTH";
String spicePref = pref.getSpicePreference() != null ? pref.getSpicePreference() : "MEDIUM";
String budgetPref = pref.getBudgetRange() != null ? pref.getBudgetRange() : "200_300";
String catPref = pref.getFoodCategory() != null ? pref.getFoodCategory() : "ANY";
String texturePref = pref.getTexturePreference() != null ? pref.getTexturePreference() : "NONE";
String portionPref = pref.getPortionPreference() != null ? pref.getPortionPreference() : "MEDIUM";

Cart cart = (Cart) session.getAttribute("cart");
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
<title>TasteMatch — Personalized Food Recommendations | Foodie</title>
<link rel="stylesheet" href="css/TasteMatch.css">
</head>
<body>

	<!-- Sticky Navbar -->
	<nav class="tm-navbar">
		<div class="tm-nav-inner">
			<a href="RestaurantServlet" class="tm-logo">
				<span class="tm-logo-badge" aria-hidden="true">
					<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
						<path d="M3 2v7c0 1.1.9 2 2 2h4a2 2 0 0 0 2-2V2"/>
						<path d="M7 2v20"/>
						<path d="M21 15V2v0a5 5 0 0 0-5 5v6c0 1.1.9 2 2 2h3Zm0 0v7"/>
					</svg>
				</span>
				<span>Foodie</span>
			</a>

			<div class="tm-nav-links">
				<a href="RestaurantServlet" class="tm-nav-link">Home</a>
				<a href="TasteMatch.jsp" class="tm-nav-link active">TasteMatch &#10024;</a>
				<a href="Cart.jsp" class="tm-nav-link">
					<span>Cart</span>
					<span class="tm-cart-badge"><%= cartCount %></span>
				</a>
				<% if (loggedInUser != null) { %>
					<a href="Profile.jsp" class="tm-nav-link">Hi, <%= loggedInUser.getUsername() %></a>
				<% } else { %>
					<a href="login.html" class="tm-nav-link">Login</a>
				<% } %>
			</div>
		</div>
	</nav>

	<!-- Hero Banner -->
	<header class="tm-hero">
		<div class="tm-hero-inner">
			<div>
				<span class="tm-eyebrow">Personalized Taste Engine</span>
				<h1>Foodie TasteMatch &#10024;</h1>
				<p>
					Tell us your dietary preference, spice level, budget, and craving style — we'll score real dishes across our partner restaurants just for you.
				</p>
			</div>
		</div>
	</header>

	<main class="tm-main">
		<section class="tm-form-card">

			<% if (loggedInUser != null) { %>
			<div class="tm-learning-banner">
				<span>
					Taste Learning Active for <strong><%= loggedInUser.getUsername() %></strong>:
					<% if (pref.getSpiceBias() < 0) { %>
						Adapted toward milder spice based on your feedback.
					<% } else if (pref.getOilPenalty() > 0) { %>
						Reducing oily/fried dishes based on your feedback.
					<% } else { %>
						Your dish feedback automatically refines future match scores.
					<% } %>
				</span>
				<a href="TasteMatchServlet" style="color:#E84D36; font-weight:700;">View Last Matches &rarr;</a>
			</div>
			<% } else { %>
			<div class="tm-learning-banner">
				<span>
					Tip: <a href="login.html" style="color:#E84D36; text-decoration:underline;">Login</a> to save your TasteMatch profile and enable personal Taste Learning feedback.
				</span>
			</div>
			<% } %>

			<form action="TasteMatchServlet" method="post" id="tasteMatchForm">

				<!-- 1. Food Preference -->
				<div class="tm-pref-section">
					<h2 class="tm-pref-title">1. Food Preference</h2>
					<p class="tm-pref-desc">Choose your dietary preference</p>
					<div class="tm-option-grid">
						<label class="tm-option-pill <%= "VEG".equals(foodPref) ? "selected" : "" %>">
							<input type="radio" name="foodPreference" value="VEG" <%= "VEG".equals(foodPref) ? "checked" : "" %>>
							<span class="tm-option-label">Vegetarian</span>
							<span class="tm-option-sub">Pure veg dishes only</span>
						</label>
						<label class="tm-option-pill <%= "NON_VEG".equals(foodPref) ? "selected" : "" %>">
							<input type="radio" name="foodPreference" value="NON_VEG" <%= "NON_VEG".equals(foodPref) ? "checked" : "" %>>
							<span class="tm-option-label">Non-Vegetarian</span>
							<span class="tm-option-sub">Chicken, mutton &amp; fish</span>
						</label>
						<label class="tm-option-pill <%= "BOTH".equals(foodPref) ? "selected" : "" %>">
							<input type="radio" name="foodPreference" value="BOTH" <%= "BOTH".equals(foodPref) ? "checked" : "" %>>
							<span class="tm-option-label">Both</span>
							<span class="tm-option-sub">Open to all dishes</span>
						</label>
					</div>
				</div>

				<!-- 2. Spice Preference -->
				<div class="tm-pref-section">
					<h2 class="tm-pref-title">2. Spice Preference</h2>
					<p class="tm-pref-desc">How much heat do you enjoy?</p>
					<div class="tm-option-grid">
						<label class="tm-option-pill <%= "MILD".equals(spicePref) ? "selected" : "" %>">
							<input type="radio" name="spicePreference" value="MILD" <%= "MILD".equals(spicePref) ? "checked" : "" %>>
							<span class="tm-option-label">Mild</span>
							<span class="tm-option-sub">Light, creamy &amp; gentle</span>
						</label>
						<label class="tm-option-pill <%= "MEDIUM".equals(spicePref) ? "selected" : "" %>">
							<input type="radio" name="spicePreference" value="MEDIUM" <%= "MEDIUM".equals(spicePref) ? "checked" : "" %>>
							<span class="tm-option-label">Medium</span>
							<span class="tm-option-sub">Balanced everyday masala</span>
						</label>
						<label class="tm-option-pill <%= "SPICY".equals(spicePref) ? "selected" : "" %>">
							<input type="radio" name="spicePreference" value="SPICY" <%= "SPICY".equals(spicePref) ? "checked" : "" %>>
							<span class="tm-option-label">Spicy</span>
							<span class="tm-option-sub">Bold chilli &amp; fiery flavors</span>
						</label>
					</div>
				</div>

				<!-- 3. Budget -->
				<div class="tm-pref-section">
					<h2 class="tm-pref-title">3. Budget per Dish</h2>
					<p class="tm-pref-desc">Select your preferred price range</p>
					<div class="tm-option-grid">
						<label class="tm-option-pill <%= "UNDER_100".equals(budgetPref) ? "selected" : "" %>">
							<input type="radio" name="budgetRange" value="UNDER_100" <%= "UNDER_100".equals(budgetPref) ? "checked" : "" %>>
							<span class="tm-option-label">Under &#8377;100</span>
							<span class="tm-option-sub">Quick bites &amp; snacks</span>
						</label>
						<label class="tm-option-pill <%= "100_200".equals(budgetPref) ? "selected" : "" %>">
							<input type="radio" name="budgetRange" value="100_200" <%= "100_200".equals(budgetPref) ? "checked" : "" %>>
							<span class="tm-option-label">&#8377;100 &#8211; &#8377;200</span>
							<span class="tm-option-sub">Value meals &amp; burgers</span>
						</label>
						<label class="tm-option-pill <%= "200_300".equals(budgetPref) ? "selected" : "" %>">
							<input type="radio" name="budgetRange" value="200_300" <%= "200_300".equals(budgetPref) ? "checked" : "" %>>
							<span class="tm-option-label">&#8377;200 &#8211; &#8377;300</span>
							<span class="tm-option-sub">Biryani &amp; signature mains</span>
						</label>
						<label class="tm-option-pill <%= "ABOVE_300".equals(budgetPref) ? "selected" : "" %>">
							<input type="radio" name="budgetRange" value="ABOVE_300" <%= "ABOVE_300".equals(budgetPref) ? "checked" : "" %>>
							<span class="tm-option-label">Above &#8377;300</span>
							<span class="tm-option-sub">Pizzas, buckets &amp; feasts</span>
						</label>
					</div>
				</div>

				<!-- 4. Food Category -->
				<div class="tm-pref-section">
					<h2 class="tm-pref-title">4. Food Category</h2>
					<p class="tm-pref-desc">Pick a cuisine or explore everything</p>
					<div class="tm-option-grid">
						<label class="tm-option-pill <%= "BIRYANI".equals(catPref) ? "selected" : "" %>">
							<input type="radio" name="foodCategory" value="BIRYANI" <%= "BIRYANI".equals(catPref) ? "checked" : "" %>>
							<span class="tm-option-label">Biryani</span>
							<span class="tm-option-sub">Dum &amp; handi specials</span>
						</label>
						<label class="tm-option-pill <%= "PIZZA".equals(catPref) ? "selected" : "" %>">
							<input type="radio" name="foodCategory" value="PIZZA" <%= "PIZZA".equals(catPref) ? "checked" : "" %>>
							<span class="tm-option-label">Pizza</span>
							<span class="tm-option-sub">Crusts, cheese &amp; breads</span>
						</label>
						<label class="tm-option-pill <%= "BURGER".equals(catPref) ? "selected" : "" %>">
							<input type="radio" name="foodCategory" value="BURGER" <%= "BURGER".equals(catPref) ? "checked" : "" %>>
							<span class="tm-option-label">Burger</span>
							<span class="tm-option-sub">Burgers &amp; sandwiches</span>
						</label>
						<label class="tm-option-pill <%= "CHINESE".equals(catPref) ? "selected" : "" %>">
							<input type="radio" name="foodCategory" value="CHINESE" <%= "CHINESE".equals(catPref) ? "checked" : "" %>>
							<span class="tm-option-label">Chinese</span>
							<span class="tm-option-sub">Noodles &amp; Indo-Chinese</span>
						</label>
						<label class="tm-option-pill <%= "SOUTH_INDIAN".equals(catPref) ? "selected" : "" %>">
							<input type="radio" name="foodCategory" value="SOUTH_INDIAN" <%= "SOUTH_INDIAN".equals(catPref) ? "checked" : "" %>>
							<span class="tm-option-label">South Indian</span>
							<span class="tm-option-sub">Dosa, idli &amp; tiffins</span>
						</label>
						<label class="tm-option-pill <%= "DESSERTS".equals(catPref) ? "selected" : "" %>">
							<input type="radio" name="foodCategory" value="DESSERTS" <%= "DESSERTS".equals(catPref) ? "checked" : "" %>>
							<span class="tm-option-label">Desserts</span>
							<span class="tm-option-sub">Cakes, shakes &amp; sweets</span>
						</label>
						<label class="tm-option-pill <%= "ANY".equals(catPref) ? "selected" : "" %>">
							<input type="radio" name="foodCategory" value="ANY" <%= "ANY".equals(catPref) ? "checked" : "" %>>
							<span class="tm-option-label">Any Category</span>
							<span class="tm-option-sub">Show best overall matches</span>
						</label>
					</div>
				</div>

				<!-- 5. Preferred Food Type / Texture -->
				<div class="tm-pref-section">
					<h2 class="tm-pref-title">5. Preferred Food Type</h2>
					<p class="tm-pref-desc">What texture are you craving?</p>
					<div class="tm-option-grid">
						<label class="tm-option-pill <%= "CRISPY".equals(texturePref) ? "selected" : "" %>">
							<input type="radio" name="texturePreference" value="CRISPY" <%= "CRISPY".equals(texturePref) ? "checked" : "" %>>
							<span class="tm-option-label">Crispy</span>
							<span class="tm-option-sub">Crunchy, fried or golden</span>
						</label>
						<label class="tm-option-pill <%= "JUICY".equals(texturePref) ? "selected" : "" %>">
							<input type="radio" name="texturePreference" value="JUICY" <%= "JUICY".equals(texturePref) ? "checked" : "" %>>
							<span class="tm-option-label">Juicy</span>
							<span class="tm-option-sub">Tender &amp; succulent</span>
						</label>
						<label class="tm-option-pill <%= "GRAVY".equals(texturePref) ? "selected" : "" %>">
							<input type="radio" name="texturePreference" value="GRAVY" <%= "GRAVY".equals(texturePref) ? "checked" : "" %>>
							<span class="tm-option-label">Gravy-based</span>
							<span class="tm-option-sub">Rich stews, curries &amp; dips</span>
						</label>
						<label class="tm-option-pill <%= "DRY".equals(texturePref) ? "selected" : "" %>">
							<input type="radio" name="texturePreference" value="DRY" <%= "DRY".equals(texturePref) ? "checked" : "" %>>
							<span class="tm-option-label">Dry</span>
							<span class="tm-option-sub">Roasted, grilled or baked</span>
						</label>
						<label class="tm-option-pill <%= "NONE".equals(texturePref) ? "selected" : "" %>">
							<input type="radio" name="texturePreference" value="NONE" <%= "NONE".equals(texturePref) ? "checked" : "" %>>
							<span class="tm-option-label">No Preference</span>
							<span class="tm-option-sub">Any texture works</span>
						</label>
					</div>
				</div>

				<!-- 6. Portion Preference -->
				<div class="tm-pref-section">
					<h2 class="tm-pref-title">6. Portion Preference</h2>
					<p class="tm-pref-desc">Choose your meal size</p>
					<div class="tm-option-grid">
						<label class="tm-option-pill <%= "SMALL".equals(portionPref) ? "selected" : "" %>">
							<input type="radio" name="portionPreference" value="SMALL" <%= "SMALL".equals(portionPref) ? "checked" : "" %>>
							<span class="tm-option-label">Small</span>
							<span class="tm-option-sub">Light snack or single bite</span>
						</label>
						<label class="tm-option-pill <%= "MEDIUM".equals(portionPref) ? "selected" : "" %>">
							<input type="radio" name="portionPreference" value="MEDIUM" <%= "MEDIUM".equals(portionPref) ? "checked" : "" %>>
							<span class="tm-option-label">Medium</span>
							<span class="tm-option-sub">Standard full meal</span>
						</label>
						<label class="tm-option-pill <%= "LARGE".equals(portionPref) ? "selected" : "" %>">
							<input type="radio" name="portionPreference" value="LARGE" <%= "LARGE".equals(portionPref) ? "checked" : "" %>>
							<span class="tm-option-label">Large</span>
							<span class="tm-option-sub">Buckets, doubles &amp; combos</span>
						</label>
					</div>
				</div>

				<div class="tm-submit-row">
					<span style="font-size:13px; color:#666666;">
						Scores are computed live against real menu items in your Foodie database.
					</span>
					<button type="submit" class="tm-discover-btn">Discover My Taste</button>
				</div>

			</form>
		</section>
	</main>

	<!-- Loading Overlay -->
	<div class="tm-loading-overlay" id="loadingOverlay">
		<div class="tm-spinner"></div>
		<h3 style="font-size:20px; font-weight:800;">Matching Your Taste Profile...</h3>
		<p style="font-size:14px; color:#666666;">Scoring dishes across partner restaurants</p>
	</div>

	<script>
	(function() {
		const form = document.getElementById("tasteMatchForm");
		const overlay = document.getElementById("loadingOverlay");

		form.addEventListener("change", function(e) {
			if (e.target.type === "radio") {
				const name = e.target.name;
				form.querySelectorAll('input[name="' + name + '"]').forEach(function(r) {
					r.closest(".tm-option-pill").classList.remove("selected");
				});
				e.target.closest(".tm-option-pill").classList.add("selected");
			}
		});

		form.addEventListener("submit", function() {
			overlay.classList.add("active");
		});
	})();
	</script>

</body>
</html>