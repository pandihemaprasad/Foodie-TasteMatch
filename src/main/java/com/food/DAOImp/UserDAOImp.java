package com.food.DAOImp;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import com.food.DAO.UserDAO;
import com.food.Model.User;
import com.tap.utility.DBConnection;

public class UserDAOImp implements UserDAO {

    private static final String INSERT_USER =
            "INSERT INTO user(UserName,Password,Email,Role,CreatedDate) VALUES(?,?,?,?,CURDATE())";

    private static final String LOGIN_QUERY =
            "SELECT * FROM user WHERE (UserName=? OR Email=?) AND Password=?";

    @Override
    public int addUser(User user) {

        int status = 0;

        try {

            Connection con = DBConnection.getConnection();

            PreparedStatement pstmt =
                    con.prepareStatement(INSERT_USER);

            pstmt.setString(1, user.getUsername());
            pstmt.setString(2, user.getPassword());
            pstmt.setString(3, user.getEmail());
            pstmt.setString(4, user.getRole());

            status = pstmt.executeUpdate();

        }
        catch(Exception e) {
            e.printStackTrace();
        }

        return status;
    }

    @Override
    public User validateUser(String username, String password) {

        User user = null;

        try {

            Connection con = DBConnection.getConnection();

            PreparedStatement pstmt =
                    con.prepareStatement(LOGIN_QUERY);

            pstmt.setString(1, username);
            pstmt.setString(2, username);
            pstmt.setString(3, password);

            ResultSet rs = pstmt.executeQuery();

            if(rs.next()) {

                user = new User();

                user.setUserId(rs.getInt("UserId"));
                user.setUsername(rs.getString("UserName"));
                user.setPassword(rs.getString("Password"));
                user.setEmail(rs.getString("Email"));
                user.setRole(rs.getString("Role"));
            }

        }
        catch(Exception e) {
            e.printStackTrace();
        }

        return user;
    }
}