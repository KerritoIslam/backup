import 'package:cashier/base/pages/models.dart';
import 'package:flutter/material.dart';

class Pricing extends StatefulWidget {
  const Pricing({super.key});

  @override
  State<Pricing> createState() => _PricingState();
}

List<Item> items = [];
List<Item> listofitems = [];
bool initialized = false;

class _PricingState extends State<Pricing> {
  @override
  Widget build(BuildContext context) {
    List<Item> listofediteditems = ((ModalRoute.of(context)?.settings.arguments)
            as Map<String, dynamic>)['editedItems'] ??
        [];
    // TODO: remove the edited items from the list of items

    if (!initialized) {
      items = listofediteditems;
      listofitems = ((ModalRoute.of(context)!.settings.arguments)
          as Map<String, dynamic>)['items'];
      initialized = true;
    }
    return Scaffold(
        backgroundColor: Colors.grey[900],
        appBar: AppBar(
          backgroundColor: Colors.blue[900],
          foregroundColor: Colors.white,
          actions: [
            IconButton(
                onPressed: () {
                  Navigator.of(context).pop({'editedItems': items});
                },
                icon: Icon(Icons.save))
          ],
          title: Text('Pricing'),
        ),
        body: ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              return Container(
                margin: EdgeInsets.fromLTRB(10, 10, 10, 0),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[500]!, width: 2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ListTile(
                  textColor: Colors.white,
                  tileColor: Colors.blue[900],
                  focusColor: Colors.red,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5),
                  ),
                  leading:
                      items[index].lable == '' || items[index].lable == null
                          ? Icon(Icons.storage, color: Colors.white)
                          : Image.network(items[index].lable!),
                  title: Text(items[index].title),
                  subtitle: Text('Sell Price: ${items[index].sellprice}da'),
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (BuildContext context) {
                        TextEditingController sellpricecontroller =
                            TextEditingController();
                        sellpricecontroller.text =
                            items[index].sellprice.toString();
                        return AlertDialog(
                          title: Text('Edit Price'),
                          content: TextField(
                            controller: sellpricecontroller,
                            keyboardType: TextInputType.number,
                          ),
                          actions: [
                            TextButton(
                              onPressed: () {
                                Navigator.of(context).pop();
                              },
                              child: Text('Cancel'),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  items[index].sellprice =
                                      double.parse(sellpricecontroller.text);
                                });
                                Navigator.of(context).pop();
                              },
                              child: Text('Save'),
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              );
            }),
        floatingActionButton: FloatingActionButton(
          onPressed: () async {
            Item? item = await Navigator.of(context).pushNamed('/picking',
                    arguments: {'items': listofitems, 'parent': 'pricing'})
                as Item?;
            if (item != null) {
              items.add(item);
            }
          },
          child: Icon(Icons.add, color: Colors.white),
          backgroundColor: Colors.blue[900],
        ));
  }
}
