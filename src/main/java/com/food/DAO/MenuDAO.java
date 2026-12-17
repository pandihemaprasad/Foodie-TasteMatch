package com.food.DAO;

import java.util.List;
import com.food.Model.Menu;

public interface MenuDAO {

    List<Menu> getAllMenuByRestaurant(int restaurantId);

    Menu getMenu(int menuId);
}