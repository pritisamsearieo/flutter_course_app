import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:my_udemy_app/Seervices/auth_services.dart';
import 'package:my_udemy_app/forgot_password_screen.dart';
import 'package:my_udemy_app/sign_up_screen.dart';
import 'package:page_transition/page_transition.dart';
import 'package:provider/provider.dart';

import 'Provider/auth_provider.dart';

class EmailPasswordFirebase extends StatefulWidget {
  const EmailPasswordFirebase({super.key});

  @override
  State<EmailPasswordFirebase> createState() => _EmailPasswordFirebaseState();
}

class _EmailPasswordFirebaseState extends State<EmailPasswordFirebase> {
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  //  bool showloader = false;  moved this in the auth provider

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(title: Center(child: Text("Email Password"))),
        body: Padding(
          padding: const EdgeInsets.all(24.0),
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  height: 200,
                  width: 200,
                  child: Image.asset(
                    "assets/images/login_form.png",
                    fit: BoxFit.cover,
                  ),
                ),
                Text(
                  "SignIn",
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w700,
                    fontSize: 30,
                  ),
                ),
                SizedBox(height: 20),
                TextFormField(
                  controller: emailController,
                  decoration: InputDecoration(
                    hintText: "Email",
                    filled: true,
                    fillColor: Colors.grey.withOpacity(0.25),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  keyboardType: TextInputType.emailAddress,
                ),
                SizedBox(height: 20),

                Consumer<AuthProviderNew>(
                  builder: (_, authProvider, child) {
                    return TextFormField(
                      controller: passwordController,
                      obscureText: authProvider.showPassword,
                      decoration: InputDecoration(
                        hintText: "Password",
                        filled: true,
                        fillColor: Colors.grey.withOpacity(0.25),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                        prefixIcon: Icon(Icons.lock),
                        suffixIcon: GestureDetector(
                          onTap: () {
                            authProvider.setShowPassword(!authProvider.showPassword);
                          },
                          child: Icon(
                            authProvider.showPassword ? Icons.remove_red_eye :
                            Icons.remove_red_eye_outlined,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      keyboardType: TextInputType.visiblePassword,
                    );
                  }
                ),
                SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    GestureDetector(
                      onTap: () {
                        // Navigator.push(
                        //   context,
                        //   MaterialPageRoute(
                        //     builder: (context) => ForgotPasswordScreen(),
                        //   ),
                        // );
                        Navigator.push(
                          context,
                          PageTransition(
                            type: PageTransitionType.fade,
                            child: ForgotPasswordScreen(),
                          ),
                        );
                      },
                      child: Text(
                        "Forgot Password?",
                        style: TextStyle(
                          color: Colors.blue,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      AuthServices.signInWithGoogle();
                    },
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                    ),
                    //Google sign in code
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          "assets/images/google_icon.png",
                          height: 24,
                          width: 24,
                        ),
                        SizedBox(width: 10),
                        Text("Google Sign In", style: TextStyle(fontSize: 15)),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 32),
               Consumer<AuthProviderNew>(
                  builder: (_,authPrqovider, child) {
                    return SizedBox(
                      width: double.infinity,
                      child: authPrqovider.isLoading
                          ? Center(
                              child: CircularProgressIndicator(
                                color: Colors.orange,
                              ),
                            )
                          : ElevatedButton(
                              onPressed: () async {
                                // setState(() {
                                //   showloader = true;
                                // }

                                authPrqovider.setIsLoading(!authPrqovider.isLoading

                                );
                                await AuthServices.handleSignIn(
                                  emailController.text.toString(),
                                  passwordController.text.toString(),
                                  context,
                                );
                                // setState(() {
                                //   showloader = false;
                                // }
                                //

                                authPrqovider.setIsLoading(!authPrqovider.isLoading

                                );
                              },
                              style: ElevatedButton.styleFrom(
                                padding: EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                backgroundColor: Colors.orange,
                                foregroundColor: Colors.white,
                              ),
                              //Google sign in code
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(width: 10),
                                  Text("Sign In", style: TextStyle(fontSize: 15)),
                                ],
                              ),
                            ),
                    );
                  }
                ),
                SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Don't have an account?",
                      style: TextStyle(fontSize: 14),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SignUpScreen(),
                          ),
                        );
                      },
                      child: Text(
                        "SignUp",
                        style: TextStyle(
                          color: Colors.orange,
                          fontSize: 14,
                          decoration: TextDecoration.underline,
                          decorationColor: Colors.orange,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
