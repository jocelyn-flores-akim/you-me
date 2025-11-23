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
        DrawerHeader(child: Center(child: Icon(Icons.message, color: Theme.of(context).colorScheme.primary,
        size: 40,))),
        //home list title
        Padding(
          padding: const EdgeInsets.only(left: 25.0),
          child: ListTile(
            title: const Text("H O M E"),
            leading: const Icon(Icons.home),
            onTap: () {
              //pop the drawer
              Navigator.pop(context);
            },
          ),
        ),
        //settings listview
                Padding(
          padding: const EdgeInsets.only(left: 25.0),
          child: ListTile(
            title:const Text("S E T T I N G S"),
            leading: Icon(Icons.settings),
            onTap: () {
              // pop the drawer
              Navigator.pop(context);

              //navigate to settings page
              Navigator.push(context,
               MaterialPageRoute(builder: (context) =>const SettingsPage(),));
            },
          ),
        ),
          ],
        ),
        // logout list title
                Padding(
          padding: const EdgeInsets.only(left: 25.0, bottom: 25),
          child: ListTile(
            title: const Text("L O G O U T "),
            leading: Icon(Icons.logout),
            onTap: logout,
          ),
        ),
        ],
      ),
    );
  }
}