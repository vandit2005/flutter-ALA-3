import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

void main() {
  runApp(SplitApp());
}

class SplitApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Split Expense",
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.deepPurple,
      ),
      home: SplitPage(),
    );
  }
}

class SplitPage extends StatefulWidget {
  @override
  State<SplitPage> createState() => _SplitPageState();
}

class _SplitPageState extends State<SplitPage> {

  List<Map<String,String>> expenses = [];

  TextEditingController title = TextEditingController();
  TextEditingController amount = TextEditingController();
  TextEditingController friends = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString("expenses", jsonEncode(expenses));
  }

  Future<void> loadData() async {

    final prefs = await SharedPreferences.getInstance();

    String? data = prefs.getString("expenses");

    if(data != null){

      List decoded = jsonDecode(data);

      expenses = decoded.map((e)=>Map<String,String>.from(e)).toList();

      setState(() {});
    }
  }

  void addExpense(){

    if(title.text.isEmpty || amount.text.isEmpty || friends.text.isEmpty){
      return;
    }

    double total = double.parse(amount.text);
    List<String> f = friends.text.split(",");

    double split = total / f.length;

    setState(() {

      expenses.add({
        "title":title.text,
        "amount":amount.text,
        "friends":friends.text,
        "split":split.toStringAsFixed(2)
      });

    });

    saveData();

    title.clear();
    amount.clear();
    friends.clear();
  }

  void deleteExpense(int index){

    setState(() {
      expenses.removeAt(index);
    });

    saveData();
  }

  void editExpense(int index){

    title.text = expenses[index]["title"]!;
    amount.text = expenses[index]["amount"]!;
    friends.text = expenses[index]["friends"]!;

    showDialog(

      context: context,

      builder: (_){

        return AlertDialog(

          title: Text("Edit Expense"),

          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              TextField(
                controller: title,
                decoration: InputDecoration(labelText: "Title"),
              ),

              SizedBox(height:10),

              TextField(
                controller: amount,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: "Amount"),
              ),

              SizedBox(height:10),

              TextField(
                controller: friends,
                decoration: InputDecoration(
                  labelText: "Friends (comma separated)",
                ),
              ),

            ],
          ),

          actions: [

            TextButton(
              onPressed: (){
                Navigator.pop(context);
              },
              child: Text("Cancel"),
            ),

            ElevatedButton(

              onPressed: (){

                double total = double.parse(amount.text);
                List<String> f = friends.text.split(",");
                double split = total / f.length;

                setState(() {

                  expenses[index] = {
                    "title":title.text,
                    "amount":amount.text,
                    "friends":friends.text,
                    "split":split.toStringAsFixed(2)
                  };

                });

                saveData();

                title.clear();
                amount.clear();
                friends.clear();

                Navigator.pop(context);
              },

              child: Text("Update"),
            )

          ],

        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: Text("Split Expenses"),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),

      body: Container(

        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.purple.shade200,
              Colors.blue.shade200
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),

        child: Padding(

          padding: EdgeInsets.all(16),

          child: Column(

            children: [

              Card(

                elevation: 8,

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),

                child: Padding(

                  padding: EdgeInsets.all(16),

                  child: Column(

                    children: [

                      TextField(
                        controller: title,
                        decoration: InputDecoration(
                          labelText: "Expense Title",
                          prefixIcon: Icon(Icons.receipt),
                          border: OutlineInputBorder(),
                        ),
                      ),

                      SizedBox(height:10),

                      TextField(
                        controller: amount,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: "Total Amount",
                          prefixIcon: Icon(Icons.currency_rupee),
                          border: OutlineInputBorder(),
                        ),
                      ),

                      SizedBox(height:10),

                      TextField(
                        controller: friends,
                        decoration: InputDecoration(
                          labelText: "Friends (comma separated)",
                          prefixIcon: Icon(Icons.group),
                          border: OutlineInputBorder(),
                        ),
                      ),

                      SizedBox(height:15),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          icon: Icon(Icons.add),
                          label: Text("Add Expense"),
                          onPressed: addExpense,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepPurple,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      )

                    ],
                  ),
                ),
              ),

              SizedBox(height:20),

              Expanded(

                child: expenses.isEmpty

                    ? Center(
                        child: Text(
                          "No Expenses Added",
                          style: TextStyle(
                            fontSize:18,
                            color: Colors.white,
                          ),
                        ),
                      )

                    : ListView.builder(

                        itemCount: expenses.length,

                        itemBuilder: (context,index){

                          var e = expenses[index];

                          return Card(

                            elevation:4,

                            margin: EdgeInsets.symmetric(vertical:8),

                            child: ListTile(

                              leading: CircleAvatar(
                                backgroundColor: Colors.deepPurple,
                                child: Icon(Icons.money,color: Colors.white),
                              ),

                              title: Text(
                                e["title"]!,
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),

                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [

                                  Text("Amount: ₹${e["amount"]}"),
                                  Text("Friends: ${e["friends"]}"),
                                  Text("Each Pays: ₹${e["split"]}")

                                ],
                              ),

                              onTap: (){
                                editExpense(index);
                              },

                              trailing: IconButton(
                                icon: Icon(Icons.delete,color: Colors.red),
                                onPressed: (){
                                  deleteExpense(index);
                                },
                              ),

                            ),
                          );
                        }
                    ),
              )

            ],
          ),
        ),
      ),
    );
  }
}