import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;



void main() {
  runApp(const MyApp());
}

//Sends a GET request to backend in which fetches a unique number for the user which defines what # they have in the queue.
Future<String> drawUniqueNumber() async {
  try {
    var response = await http.get(
      Uri.parse('http://localhost:5082/drawnumber'),
    );

    if (response.statusCode != 200) {
      throw Exception('Could not get unique number');
    }
  
    return response.body;
  }
  catch (e) {
    rethrow;
  }
}

//Sends a GET request to backend in which fetches the current number in the queue which defines what # in queue is getting serviced. 
Future<String> continuouslyGetQueueNumber() async {
  print('continuouslyGetQueueNumber called');
  String test = "";
    try{
      var response = await http.get(
        Uri.parse('http://localhost:5082/currentnumber/user'),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to get connection to API');
      }
      test = response.body;

      return test;

    } catch (e) {
      rethrow; 
    }
  }
  

class MyApp extends StatefulWidget {
  const MyApp({super.key});


  @override
  State<MyApp> createState() => _MyAppState();
}


class _MyAppState extends State<MyApp> {

  String displayNumberServicedInQueue = "0";
  String recievedUniqueNumberFromAPI = "";
  bool isOn = false;
  
  
  //Method is simply a while-loop that invokes a method. Acts as our polling to API to be able to continously send requests.
  //A homemade 'listener' and on change notifies and widget needs rebuilding with new data.
  Future autoFetch() async {
    while(true)
    {
      String result = await continuouslyGetQueueNumber();
      
      if(result != displayNumberServicedInQueue)
      {
        setState(() {
          displayNumberServicedInQueue = result;
        });
      }
    }
  }

  
  //Main widget that builds the entire view. It's being rebuilt if something changes internally.
  //Widget tree is built using a basic 'Scaffold' with an AppBar.
  //
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        
        appBar: AppBar(
          backgroundColor: Colors.blue,
          title: Row(
            children: [
              Icon(Icons.person_3_rounded),
              Text('QuickLine'),
            ],
          ),
        ),
        
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Current nummer: ', style: TextStyle(fontSize: 20)),
            Text(displayNumberServicedInQueue, style: TextStyle(fontSize: 80, fontWeight: FontWeight.bold)),
            SizedBox(height: 70),
            Text('Your queue number is: $recievedUniqueNumberFromAPI', style: TextStyle(fontSize: 60, fontWeight: FontWeight.bold)),

            SizedBox(height: 30),
            

            ElevatedButton(
              onPressed: () async {
                //Fetches a queue number from API and stores in displayNumber
                var result = await drawUniqueNumber();

                //Updates the state of the widget to display the new number. Widget 'build' is rebuilt with the changed state.
                setState(() => recievedUniqueNumberFromAPI = result);
              },
            child: Text('Draw number', style: TextStyle(fontSize: 24, color: Colors.black)),
            ),

            
            SizedBox(height: 50),
            
            
            ElevatedButton(
              onPressed: () async {
                isOn = !isOn;
                if(isOn)
                {
                  await autoFetch();
                }
              },
              child: Text('Auto fetch', style: TextStyle(color: Colors.black)),
            ),
          
          ],
        ),
      ),
      ),
    );
  }
}