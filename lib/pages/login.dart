import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() =>
      _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {

  TextEditingController usernameController =
  TextEditingController();

  TextEditingController passwordController =
  TextEditingController();

  TextEditingController confirmPasswordController =
  TextEditingController();

  bool isLogin = true;

  bool hidePassword = true;
  bool hideConfirmPassword = true;

  String? usernameError;
  String? passwordError;
  String? confirmPasswordError;

  // SAVE DATA
  Future<void> saveData() async {

    SharedPreferences prefs =
    await SharedPreferences.getInstance();

    await prefs.setString(
      'username',
      usernameController.text.trim(),
    );

    await prefs.setString(
      'password',
      passwordController.text.trim(),
    );
  }

  // LOGIN FUNCTION
  Future<void> login() async {

    SharedPreferences prefs =
    await SharedPreferences.getInstance();

    String storedUsername =
        prefs.getString('username') ?? "";

    String storedPassword =
        prefs.getString('password') ?? "";

    if (usernameController.text.trim() ==
        storedUsername &&
        passwordController.text.trim() ==
            storedPassword) {

      ScaffoldMessenger.of(context)
          .showSnackBar(

        SnackBar(

          backgroundColor: Colors.green,

          content: Text(
            "Login Successful",
          ),

        ),

      );

      Future.delayed(
        Duration(seconds: 1),
            () {

          Navigator.pushReplacement(

            context,

            MaterialPageRoute(
              builder: (context) => HomePage(),
            ),

          );
        },
      );
    }

    else {

      setState(() {

        usernameError =
        "Invalid Username";

        passwordError =
        "Invalid Password";

      });
    }
  }

  // VALIDATION
  bool validateFields() {

    setState(() {

      usernameError = null;
      passwordError = null;
      confirmPasswordError = null;

    });

    RegExp passwordPattern =
    RegExp(

      r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&]).{8,}$',

    );

    bool isValid = true;

    // USERNAME CHECK
    if (usernameController.text.trim().isEmpty) {

      usernameError =
      "Username is required";

      isValid = false;
    }

    // PASSWORD CHECK
    if (passwordController.text.trim().isEmpty) {

      passwordError =
      "Password is required";

      isValid = false;
    }

    else if (!passwordPattern.hasMatch(
      passwordController.text.trim(),
    )) {

      passwordError =
      "Must contain uppercase, lowercase,\nnumber & special symbol";

      isValid = false;
    }

    // CONFIRM PASSWORD CHECK
    if (!isLogin) {

      if (confirmPasswordController
          .text
          .trim()
          .isEmpty) {

        confirmPasswordError =
        "Confirm your password";

        isValid = false;
      }

      else if (confirmPasswordController
          .text
          .trim() !=
          passwordController.text.trim()) {

        confirmPasswordError =
        "Passwords do not match";

        isValid = false;
      }
    }

    setState(() {});

    return isValid;
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: Colors.white,

      appBar: AppBar(

        centerTitle: true,

        backgroundColor: Colors.blueAccent,

        title: Text(

          isLogin
              ? "Tourist Login"
              : "Tourist Registration",

          style: TextStyle(

            color: Colors.white,
            fontWeight: FontWeight.bold,

          ),

        ),

      ),

      body: SingleChildScrollView(

        child: Padding(

          padding: EdgeInsets.all(20),

          child: Column(

            children: [

              SizedBox(height: 40),

              // LOGO
              Image.asset(

                'assets/images/logo1.png',

                width: 130,
                height: 130,

                fit: BoxFit.cover,

              ),

              SizedBox(height: 30),

              // USERNAME
              TextField(

                controller:
                usernameController,

                decoration: InputDecoration(

                  labelText: "Username",

                  errorText: usernameError,

                  prefixIcon:
                  Icon(Icons.person),

                  border: OutlineInputBorder(

                    borderRadius:
                    BorderRadius.circular(15),

                  ),

                ),

              ),

              SizedBox(height: 20),

              // PASSWORD
              TextField(

                controller:
                passwordController,

                obscureText: hidePassword,

                decoration: InputDecoration(

                  labelText: "Password",

                  errorText: passwordError,

                  prefixIcon:
                  Icon(Icons.lock),

                  suffixIcon: IconButton(

                    icon: Icon(

                      hidePassword
                          ? Icons.visibility_off
                          : Icons.visibility,

                    ),

                    onPressed: () {

                      setState(() {

                        hidePassword =
                        !hidePassword;

                      });

                    },

                  ),

                  border: OutlineInputBorder(

                    borderRadius:
                    BorderRadius.circular(15),

                  ),

                ),

              ),

              SizedBox(height: 20),

              // CONFIRM PASSWORD
              if (!isLogin)

                TextField(

                  controller:
                  confirmPasswordController,

                  obscureText:
                  hideConfirmPassword,

                  decoration: InputDecoration(

                    labelText:
                    "Confirm Password",

                    errorText:
                    confirmPasswordError,

                    prefixIcon:
                    Icon(Icons.lock_outline),

                    suffixIcon: IconButton(

                      icon: Icon(

                        hideConfirmPassword
                            ? Icons.visibility_off
                            : Icons.visibility,

                      ),

                      onPressed: () {

                        setState(() {

                          hideConfirmPassword =
                          !hideConfirmPassword;

                        });

                      },

                    ),

                    border: OutlineInputBorder(

                      borderRadius:
                      BorderRadius.circular(15),

                    ),

                  ),

                ),

              SizedBox(height: 30),

              // BUTTON
              SizedBox(

                width: double.infinity,
                height: 50,

                child: ElevatedButton(

                  style:
                  ElevatedButton.styleFrom(

                    backgroundColor:
                    Colors.blueAccent,

                    foregroundColor:
                    Colors.white,

                    shape:
                    RoundedRectangleBorder(

                      borderRadius:
                      BorderRadius.circular(15),

                    ),

                  ),

                  onPressed: () async {

                    bool isValid =
                    validateFields();

                    if (!isValid) return;

                    // REGISTER
                    if (!isLogin) {

                      await saveData();

                      ScaffoldMessenger.of(context)
                          .showSnackBar(

                        SnackBar(

                          backgroundColor:
                          Colors.green,

                          content: Text(
                            "Registration Successful",
                          ),

                        ),

                      );

                      setState(() {

                        isLogin = true;

                        usernameController.clear();
                        passwordController.clear();
                        confirmPasswordController.clear();

                      });
                    }

                    // LOGIN
                    else {

                      await login();

                    }
                  },

                  child: Text(

                    isLogin
                        ? "Login"
                        : "Register",

                    style: TextStyle(
                      fontSize: 18,
                    ),

                  ),

                ),

              ),

              SizedBox(height: 20),

              // SWITCH LOGIN / REGISTER
              TextButton(

                onPressed: () {

                  setState(() {

                    isLogin = !isLogin;

                    usernameError = null;
                    passwordError = null;
                    confirmPasswordError = null;

                    usernameController.clear();
                    passwordController.clear();
                    confirmPasswordController.clear();

                  });

                },

                child: Text(

                  isLogin
                      ? "Create Account"
                      : "Already have an account?",

                  style: TextStyle(
                    fontSize: 16,
                  ),

                ),

              ),

            ],

          ),

        ),

      ),

    );
  }
}