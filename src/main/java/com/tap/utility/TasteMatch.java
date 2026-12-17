package com.tap.utility;

import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import com.food.Model.Menu;
import com.food.Model.Restaurant;
import com.food.Model.TasteMatchResult;
import com.food.Model.TastePreference;

public class TasteMatch {

    // Total weights sum to 100
    private static final double W_FOOD_TYPE = 25.0;
    private static final double W_CATEGORY  = 25.0;
    private static final double W_BUDGET    = 20.0;
    private static final double W_SPICE     = 12.0;
    private static final double W_TEXTURE   = 10.0;
    private static final double W_PORTION   = 8.0;

    public List<TasteMatchResult> recommend(
            TastePreference pref,
            List<Menu> allMenus,
            List<Restaurant> allRestaurants,
            Map<Integer, String> userFeedbackByMenuId) {

        List<TasteMatchResult> results = new ArrayList<>();
        if (pref == null) {
            pref = new TastePreference();
        }
        if (allMenus == null || allMenus.isEmpty()) {
            return results;
        }

        Map<Integer, Restaurant> restaurantMap = new HashMap<>();
        if (allRestaurants != null) {
            for (Restaurant r : allRestaurants) {
                restaurantMap.put(r.getRestaurantId(), r);
            }
        }

        for (Menu menu : allMenus) {
            Restaurant restaurant = restaurantMap.get(menu.getRestaurantId());
            if (restaurant != null && !restaurant.isActive()) {
                continue;
            }

            String text = buildSearchText(menu, restaurant);
            String detectedDiet = detectDiet(menu);
            String detectedCategory = detectCategory(menu, restaurant);

            // Strict dietary compatibility guard
            String foodPref = safeUpper(pref.getFoodPreference(), "BOTH");
            if ("VEG".equals(foodPref) && "Non-Veg".equals(detectedDiet)) {
                continue;
            }
            if ("NON_VEG".equals(foodPref) && "Veg".equals(detectedDiet)) {
                continue;
            }

            List<String> reasons = new ArrayList<>();
            double score = 0.0;

            // 1. Food Type Compatibility (25)
            score += scoreFoodType(foodPref, detectedDiet, reasons);

            // 2. Category Compatibility (25)
            score += scoreCategory(safeUpper(pref.getFoodCategory(), "ANY"), detectedCategory, text, reasons);

            // 3. Budget Compatibility (20)
            score += scoreBudget(safeUpper(pref.getBudgetRange(), "200_300"), menu.getPrice(), reasons);

            // 4. Spice Compatibility with customer's learned spiceBias (12)
            String detectedSpice = detectSpice(text);
            score += scoreSpice(pref, detectedSpice, reasons);

            // 5. Texture Compatibility with customer's learned oilPenalty (10)
            String detectedTexture = detectTexture(text);
            score += scoreTexture(pref, detectedTexture, text, reasons);

            // 6. Portion Compatibility with customer's learned portionBias (8)
            String detectedPortion = detectPortion(text);
            score += scorePortion(pref, detectedPortion, reasons);

            // 7. Customer-isolated Taste Learning adjustments from past dish feedback
            String pastFb = (userFeedbackByMenuId != null)
                    ? userFeedbackByMenuId.get(menu.getMenuId()) : null;
            if (pastFb != null) {
                if ("LOVED_THIS_DISH".equals(pastFb) || "PERFECT_TASTE".equals(pastFb)) {
                    score += 8.0;
                    reasons.add("Boosted from your positive taste feedback");
                } else if ("TOO_SPICY".equals(pastFb) || "LESS_SPICY".equals(pastFb)) {
                    score -= 10.0;
                    reasons.add("Adjusted down because you found it too spicy");
                } else if ("TOO_OILY".equals(pastFb)) {
                    score -= 10.0;
                    reasons.add("Adjusted down from your 'Too oily' feedback");
                } else if ("PORTION_TOO_SMALL".equals(pastFb) || "PORTION_TOO_LARGE".equals(pastFb)) {
                    score -= 5.0;
                    reasons.add("Adjusted based on your portion feedback");
                }
            }

            // Quality tie-breaker from real menu rating (up to +2 pts within 0..100)
            if (menu.getRating() >= 4.6f) {
                score += 2.0;
                reasons.add("Highly rated (" + menu.getRating() + " stars)");
            }

            int normalizedPercent = (int) Math.round(Math.max(0.0, Math.min(100.0, score)));

            TasteMatchResult result = new TasteMatchResult(
                    menu, restaurant, normalizedPercent, detectedDiet, detectedCategory, reasons);
            result.setExistingFeedback(pastFb);
            results.add(result);
        }

        Collections.sort(results);
        return results;
    }

    private double scoreFoodType(String foodPref, String detectedDiet, List<String> reasons) {
        if ("BOTH".equals(foodPref)) {
            if (!"Unspecified".equals(detectedDiet)) {
                reasons.add("Fits your Veg & Non-Veg flexibility (" + detectedDiet + ")");
            }
            return W_FOOD_TYPE;
        }
        if ("VEG".equals(foodPref) && "Veg".equals(detectedDiet)) {
            reasons.add("Matches your Vegetarian preference");
            return W_FOOD_TYPE;
        }
        if ("NON_VEG".equals(foodPref) && "Non-Veg".equals(detectedDiet)) {
            reasons.add("Matches your Non-Vegetarian preference");
            return W_FOOD_TYPE;
        }
        // Unspecified in DB: neutral half-weight without inventing a label
        return W_FOOD_TYPE * 0.5;
    }

    private double scoreCategory(String desiredCat, String detectedCat, String text, List<String> reasons) {
        if ("ANY".equals(desiredCat)) {
            reasons.add("Category: " + detectedCat);
            return W_CATEGORY;
        }
        String desiredLabel = categoryLabel(desiredCat);
        if (desiredLabel.equalsIgnoreCase(detectedCat)) {
            reasons.add("Exact match for " + desiredLabel + " category");
            return W_CATEGORY;
        }
        if ("CHINESE".equals(desiredCat) && (text.contains("noodle") || text.contains("manchurian")
                || text.contains("fried rice") || text.contains("chinese"))) {
            reasons.add("Matches Chinese cuisine");
            return W_CATEGORY;
        }
        return 0.0;
    }

    private double scoreBudget(String budgetRange, double price, List<String> reasons) {
        double min = 0.0;
        double max = Double.MAX_VALUE;
        String label = "your budget";

        if ("UNDER_100".equals(budgetRange)) {
            max = 100.0;
            label = "Under Rs.100";
        } else if ("100_200".equals(budgetRange)) {
            min = 100.0;
            max = 200.0;
            label = "Rs.100 - Rs.200";
        } else if ("200_300".equals(budgetRange)) {
            min = 200.0;
            max = 300.0;
            label = "Rs.200 - Rs.300";
        } else if ("ABOVE_300".equals(budgetRange)) {
            min = 300.0;
            label = "Above Rs.300";
        }

        if (price >= min && price <= max) {
            reasons.add("Within your " + label + " budget");
            return W_BUDGET;
        }

        double distance = (price < min) ? (min - price) : (price - max);
        if (distance <= 50.0) {
            reasons.add("Close to your " + label + " budget");
            return W_BUDGET * 0.55;
        }
        if (distance <= 100.0) {
            return W_BUDGET * 0.25;
        }
        return 0.0;
    }

    private double scoreSpice(TastePreference pref, String detectedSpice, List<String> reasons) {
        String desired = safeUpper(pref.getSpicePreference(), "MEDIUM");
        int bias = pref.getSpiceBias();

        // Shift effective spice preference using customer's learned spiceBias
        if (bias <= -2 && "SPICY".equals(desired)) {
            desired = "MEDIUM";
        } else if (bias <= -2 && "MEDIUM".equals(desired)) {
            desired = "MILD";
        } else if (bias >= 2 && "MILD".equals(desired)) {
            desired = "MEDIUM";
        }

        if ("UNKNOWN".equals(detectedSpice)) {
            return W_SPICE * 0.5; // Missing in DB; neutral score without inventing spice data
        }
        if (desired.equals(detectedSpice)) {
            reasons.add("Matches your " + formatTitle(desired) + " spice preference"
                    + (bias < 0 ? " (adapted from your taste feedback)" : ""));
            return W_SPICE;
        }
        if ("MEDIUM".equals(desired) || "MEDIUM".equals(detectedSpice)) {
            return W_SPICE * 0.6;
        }
        return W_SPICE * 0.1;
    }

    private double scoreTexture(TastePreference pref, String detectedTexture, String text, List<String> reasons) {
        String desired = safeUpper(pref.getTexturePreference(), "NONE");
        int oilPenalty = pref.getOilPenalty();

        double resultScore;
        if ("NONE".equals(desired)) {
            resultScore = W_TEXTURE;
        } else if ("UNKNOWN".equals(detectedTexture)) {
            resultScore = W_TEXTURE * 0.5;
        } else if (desired.equals(detectedTexture)) {
            reasons.add("Matches your " + formatTitle(desired) + " texture preference");
            resultScore = W_TEXTURE;
        } else {
            resultScore = W_TEXTURE * 0.2;
        }

        // Apply customer-specific oiliness learning if they reported "Too oily"
        if (oilPenalty > 0 && (text.contains("fried") || text.contains("fries")
                || text.contains("broasted") || text.contains("crispy") || text.contains("bucket"))) {
            resultScore = Math.max(0.0, resultScore - Math.min(8.0, oilPenalty * 2.5));
        }
        return resultScore;
    }

    private double scorePortion(TastePreference pref, String detectedPortion, List<String> reasons) {
        String desired = safeUpper(pref.getPortionPreference(), "MEDIUM");
        int portionBias = pref.getPortionBias();

        if (portionBias >= 2 && "SMALL".equals(desired)) {
            desired = "MEDIUM";
        } else if (portionBias >= 2 && "MEDIUM".equals(desired)) {
            desired = "LARGE";
        } else if (portionBias <= -2 && "LARGE".equals(desired)) {
            desired = "MEDIUM";
        }

        if ("UNKNOWN".equals(detectedPortion)) {
            return W_PORTION * 0.5;
        }
        if (desired.equals(detectedPortion)) {
            reasons.add("Fits your " + formatTitle(desired) + " portion preference");
            return W_PORTION;
        }
        if ("MEDIUM".equals(desired) || "MEDIUM".equals(detectedPortion)) {
            return W_PORTION * 0.55;
        }
        return W_PORTION * 0.15;
    }

    private String detectDiet(Menu menu) {
        String text = ((menu.getItemName() != null ? menu.getItemName() : "") + " "
                + (menu.getDescription() != null ? menu.getDescription() : "")).toLowerCase();

        if (text.contains("chicken") || text.contains("mutton") || text.contains("fish")
                || text.contains("paya") || text.contains("haleem") || text.contains("shawarma")
                || text.contains("zinger") || text.contains("hot wings") || text.contains("popcorn")
                || text.contains("broasted") || text.contains("sausage") || text.contains("pepperoni")
                || text.contains("whopper")) {
            return "Non-Veg";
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
            return "Veg";
        }
        return "Unspecified";
    }

    private String detectCategory(Menu menu, Restaurant restaurant) {
        String itemText = ((menu.getItemName() != null ? menu.getItemName() : "") + " "
                + (menu.getDescription() != null ? menu.getDescription() : "")).toLowerCase();
        String cuisine = (restaurant != null && restaurant.getCuisineType() != null)
                ? restaurant.getCuisineType().toLowerCase() : "";

        if (itemText.contains("biryani") || itemText.contains("haleem")) {
            return "Biryani";
        }
        if (itemText.contains("pizza") || itemText.contains("garlic bread") || cuisine.contains("pizza")) {
            return "Pizza";
        }
        if (itemText.contains("burger") || itemText.contains("whopper") || itemText.contains("sandwich")
                || itemText.contains("mcchicken") || itemText.contains("mcaloo") || itemText.contains("mcveggie")) {
            return "Burger";
        }
        if (itemText.contains("dosa") || itemText.contains("idli") || itemText.contains("vada")
                || itemText.contains("pongal") || itemText.contains("bisibele") || itemText.contains("chow chow")
                || itemText.contains("bonda") || cuisine.contains("south indian")) {
            return "South Indian";
        }
        if (itemText.contains("cake") || itemText.contains("lava") || itemText.contains("meetha")
                || itemText.contains("apricot") || itemText.contains("frosty") || itemText.contains("mcflurry")
                || itemText.contains("shake") || itemText.contains("chai") || itemText.contains("coffee")) {
            return "Desserts";
        }
        if (itemText.contains("noodle") || itemText.contains("manchurian") || cuisine.contains("chinese")) {
            return "Chinese";
        }
        return (restaurant != null && restaurant.getCuisineType() != null)
                ? restaurant.getCuisineType() : "Specialties";
    }

    private String detectSpice(String text) {
        if (text.contains("spicy") || text.contains("peri peri") || text.contains("cajun")
                || text.contains("hot") || text.contains("fiery") || text.contains("65")
                || text.contains("zinger") || text.contains("chilli")) {
            return "SPICY";
        }
        if (text.contains("masala") || text.contains("tikka") || text.contains("tandoori")
                || text.contains("pepper") || text.contains("spiced") || text.contains("biryani")) {
            return "MEDIUM";
        }
        if (text.contains("mild") || text.contains("cheese") || text.contains("butter")
                || text.contains("milkshake") || text.contains("shake") || text.contains("frosty")
                || text.contains("cake") || text.contains("sweet") || text.contains("meetha")
                || text.contains("idli") || text.contains("pongal") || text.contains("margherita")
                || text.contains("cream")) {
            return "MILD";
        }
        return "UNKNOWN";
    }

    private String detectTexture(String text) {
        if (text.contains("crispy") || text.contains("crunchy") || text.contains("broasted")
                || text.contains("fries") || text.contains("popcorn") || text.contains("nuggets")
                || text.contains("tenders") || text.contains("bonda") || text.contains("dosa")) {
            return "CRISPY";
        }
        if (text.contains("juicy") || text.contains("tender") || text.contains("shawarma")
                || text.contains("whopper") || text.contains("dum") || text.contains("melt")) {
            return "JUICY";
        }
        if (text.contains("gravy") || text.contains("haleem") || text.contains("soup")
                || text.contains("paya") || text.contains("sambar") || text.contains("bisibele")
                || text.contains("stew") || text.contains("curry")) {
            return "GRAVY";
        }
        if (text.contains("dry") || text.contains("roast") || text.contains("grilled")
                || text.contains("garlic bread") || text.contains("biscuit") || text.contains("65")) {
            return "DRY";
        }
        return "UNKNOWN";
    }

    private String detectPortion(String text) {
        if (text.contains("bucket") || text.contains("8 pc") || text.contains("10 pcs")
                || text.contains("double") || text.contains("supreme") || text.contains("extravaganza")
                || text.contains("family") || text.contains("meal") || text.contains("platter")) {
            return "LARGE";
        }
        if (text.contains("cup") || text.contains("2 pcs") || text.contains("half")
                || text.contains("mini") || text.contains("biscuit") || text.contains("single")) {
            return "SMALL";
        }
        if (text.contains("4 pcs") || text.contains("5 pcs") || text.contains("medium")
                || text.contains("combo") || text.contains("regular")) {
            return "MEDIUM";
        }
        return "UNKNOWN";
    }

    private String buildSearchText(Menu menu, Restaurant restaurant) {
        StringBuilder sb = new StringBuilder();
        if (menu.getItemName() != null) sb.append(menu.getItemName()).append(" ");
        if (menu.getDescription() != null) sb.append(menu.getDescription()).append(" ");
        if (restaurant != null && restaurant.getCuisineType() != null) {
            sb.append(restaurant.getCuisineType());
        }
        return sb.toString().toLowerCase();
    }

    private String categoryLabel(String code) {
        if ("BIRYANI".equals(code)) return "Biryani";
        if ("PIZZA".equals(code)) return "Pizza";
        if ("BURGER".equals(code)) return "Burger";
        if ("CHINESE".equals(code)) return "Chinese";
        if ("SOUTH_INDIAN".equals(code)) return "South Indian";
        if ("DESSERTS".equals(code)) return "Desserts";
        return "Any";
    }

    private String safeUpper(String val, String fallback) {
        return (val != null && !val.trim().isEmpty()) ? val.trim().toUpperCase() : fallback;
    }

    private String formatTitle(String upper) {
        if (upper == null || upper.isEmpty()) return "";
        String lower = upper.toLowerCase();
        return Character.toUpperCase(lower.charAt(0)) + lower.substring(1);
    }
}