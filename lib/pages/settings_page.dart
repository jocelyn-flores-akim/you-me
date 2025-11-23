import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:you/themes/theme_provider.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(title: Text("Settings"),
      backgroundColor: Colors.transparent,
      foregroundColor: Colors.grey,
      elevation: 0,
      ),
      body: Container( 
        child: Column(
          // mainAxisAlignment:MainAxisAlignment.spaceBetween ,
          children: [
            //dark mode
          Row(mainAxisAlignment: MainAxisAlignment.center,
            children: [
             const Text("Dark Mode"),
        
            //switch toggle
            CupertinoSwitch(value: Provider.of<ThemeProvider>(context, listen: false).isDarkMode ,
            onChanged: (value) => Provider.of<ThemeProvider>(context, listen: false).toggleTheme(), ),
                      const SizedBox(width: 8),
          ],),
          SizedBox(height: 15,),
            // profile button
                        Card(
              color: Theme.of(context).colorScheme.primary,
              child:             ElevatedButton(onPressed: () => Navigator.of(context).pushNamed('/profile'), child: const Text('Profil')),
            ),
          ],
          
        ),
      ),
    );
  }
}