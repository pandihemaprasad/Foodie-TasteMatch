package com.food.DAOImp;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import com.food.DAO.MenuDAO;
import com.food.Model.Menu;
import com.tap.utility.DBConnection;

public class MenuDAOImp implements MenuDAO {

    private Connection connection;

    public MenuDAOImp() {
        connection = DBConnection.getConnection();
    }

    @Override
    public List<Menu> getAllMenuByRestaurant(int restaurantId) {

        List<Menu> menuList = new ArrayList<>();

        String query =
                "SELECT * FROM menu WHERE restaurantId=?";

        try {

            PreparedStatement pstmt =
                    connection.prepareStatement(query);

            pstmt.setInt(1, restaurantId);

            ResultSet rs = pstmt.executeQuery();

            while (rs.next()) {

                Menu menu = new Menu();

                menu.setMenuId(rs.getInt("menuId"));
                menu.setRestaurantId(rs.getInt("restaurantId"));
                menu.setItemName(rs.getString("itemName"));
                menu.setDescription(rs.getString("description"));
                menu.setPrice(rs.getDouble("price"));
                menu.setRating(rs.getFloat("rating"));
                menu.setImagePath(rs.getString("imagePath"));

                menuList.add(menu);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return menuList;
    }

    @Override
    public Menu getMenu(int menuId) {

        Menu menu = null;

        String query =
                "SELECT * FROM menu WHERE menuId=?";

        try {

            PreparedStatement pstmt =
                    connection.prepareStatement(query);

            pstmt.setInt(1, menuId);

            ResultSet rs = pstmt.executeQuery();

            if (rs.next()) {

                menu = new Menu();

                menu.setMenuId(rs.getInt("menuId"));
                menu.setRestaurantId(rs.getInt("restaurantId"));
                menu.setItemName(rs.getString("itemName"));
                menu.setDescription(rs.getString("description"));
                menu.setPrice(rs.getDouble("price"));
                menu.setRating(rs.getFloat("rating"));
                menu.setImagePath(rs.getString("imagePath"));
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return menu;
    }
}