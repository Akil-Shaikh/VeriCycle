import 'package:flutter/material.dart';

class Login extends StatelessWidget {
  const Login({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        color: Colors.red,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              Container(
                color: Colors.yellow,
                height: 60,
                width: 500,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Text(
                      "Sign In",
                      style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      "Please enter below details to access the dashboard",
                      textAlign: TextAlign.justify,
                      style: TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  Text("Email Address"),
                  TextField(
                    decoration: InputDecoration(
                      hint: Text("Enter Email Address"),
                      prefixIcon: Icon(Icons.email),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Colors.cyan),
                      ),
                    ),
                  ),
                ],
              ),
              Column(
                children: [
                  Text("Password"),
                  TextField(
                    decoration: InputDecoration(
                      hint: Text("****************"),
                      prefixIcon: Icon(Icons.lock),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Colors.cyan),
                      ),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Checkbox(value: false, onChanged: (value) => true),
                  Text("Remember Me"),
                  Expanded(
                    child: Text("Forgot Password?", textAlign: TextAlign.end),
                  ),
                ],
              ),
              ElevatedButton(onPressed: (){}, child: Text("Login")),
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: Text("OR"),
              ),
              Row(
                children: [
                 IconButton(onPressed: (){}, icon: Icon(Icons.facebook)),
                 IconButton(onPressed: (){}, icon: Icon(Icons.apple)),
                 IconButton(onPressed: (){}, icon: Icon(Icons.apple)),
                ],
              ),
              Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
              Text("Don't Have an account yet?"),
              TextButton(onPressed: (){}, child: Text("Register"))
              ],)
            ],
          ),
        ),
      ),
    );
  }
}
