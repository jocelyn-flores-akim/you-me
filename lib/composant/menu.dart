import 'package:flutter/material.dart';
import 'package:you/service/auth/auth_service.dart';
import 'package:you/pages/settings_page.dart';

class Menu extends StatelessWidget {
  const Menu({super.key});

  void logout() {
    //get  auth service
    final auth = AuthService();
    auth.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Theme.of(context).colorScheme.secondary,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
        Column( mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            //logo
        Center(child: Icon(Icons.message, color: Theme.of(context).colorScheme.primary,
        size: 60,)),
        SizedBox(height: 120,),
        //home list title
        Container(
        padding: EdgeInsets.all(2) ,
        margin: EdgeInsets.fromLTRB(45,5,45,5),
          decoration: BoxDecoration(
            boxShadow: ([
               BoxShadow(
        color: Theme.of(context).colorScheme.inversePrimary, // couleur de l’ombre
        spreadRadius: 1,  // taille de propagation
        blurRadius: 20,    // flou
        offset: Offset(4, 2), // décalage: x(horizontal), y(vertical)
      ),
            ]),
            borderRadius: BorderRadius.circular(8),
          
          color: Theme.of(context).colorScheme.primary,
        ),
          child: Padding(
            padding: const EdgeInsets.only(left: 25.0),
            child: ListTile(
              title: Text("H O M E", style: TextStyle(color: Theme.of(context).colorScheme.secondary),),
              leading:  Icon(Icons.home, color: Theme.of(context).colorScheme.secondary,),
              onTap: () {
                //pop the drawer
                Navigator.pop(context);
              },
            ),
          ),
        ),
          SizedBox(height: 20,),
        //settings listview
                Container(
        padding: EdgeInsets.all(2) ,
        margin: EdgeInsets.fromLTRB(45,5,45,5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
          color: Theme.of(context).colorScheme.primary,
        ),
                  child: Padding(
                            padding: const EdgeInsets.only(left: 25.0),
                            child: ListTile(
                              title: Text("S E T T I N G S" ,style: TextStyle(color: Theme.of(context).colorScheme.secondary),),
                              leading: Icon(Icons.settings ,color: Theme.of(context).colorScheme.secondary),
                              onTap: () {
                                // pop the drawer
                                Navigator.pop(context);
                  
                                //navigate to settings page
                                Navigator.push(context,
                                 MaterialPageRoute(builder: (context) =>const SettingsPage(),));
                              },
                            ),
                          ),
                ),
                          SizedBox(height: 20,),
        //profile page et icon
        Container(    
              padding: EdgeInsets.all(2) ,
        margin: EdgeInsets.fromLTRB(45,5,45,5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
          color: Theme.of(context).colorScheme.primary,
        ),
          child: Padding(
            padding: const EdgeInsets.only(left: 25.0),
            child: ListTile(
              title: Text("P R O F I L E" , style: TextStyle( color: Theme.of(context).colorScheme.secondary)),
              leading:  Icon(Icons.person, color: Theme.of(context).colorScheme.secondary),
              onTap: () {
                //pop the drawer
                Navigator.pop(context);
              },
            ),
          ),
        ),
          ],
        ),
        // logout list title
                Padding(
          padding: const EdgeInsets.only(left: 25.0, bottom: 25),
          child: ListTile(
            title: const Text("L O G O U T " ),
            leading: Icon(Icons.logout),
            onTap: logout,
          ),
        ),
        ],
      ),
    );
  }
}