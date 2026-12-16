import 'package:cashier/base/pages/models.dart';
import 'package:cashier/services/clientdatabase.dart';
import 'package:cashier/services/itemsdatabase.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class Clients extends StatefulWidget {
  const Clients({super.key});

  @override
  State<Clients> createState() => _ClientsState();
}

class Client {
  String id;
  String title;
  String? phone;

  List<dynamic>? editedItems;
  Color? color;
  double? dept;

  Client(
      {required this.id,
      required this.title,
      this.phone,
      this.editedItems,
      this.color,
      this.dept});
}

List<Item> resultlist(List<Item> items, List<Item> editeditems) {
  List<Item> result = [];
  for (int i = 0; i < items.length; i++) {
    bool found = false;
    for (int j = 0; j < editeditems.length; j++) {
      if (items[i].id == editeditems[j].id) {
        found = true;
        result.add(editeditems[j]);
        break;
      }
    }
    if (!found) {
      result.add(items[i]);
    }
  }
  return result;
}

class _ClientsState extends State<Clients> {
  @override
  Widget build(BuildContext context) {
    QuerySnapshot? documents = ((ModalRoute.of(context)!.settings.arguments)
        as Map<String, dynamic>)['clients'];
    QuerySnapshot? itemsdocument = (ModalRoute.of(context)!.settings.arguments
        as Map<String, dynamic>)['items'];
    return StreamProvider<QuerySnapshot?>.value(
      value: ClientDataBaseService().clients,
      initialData: documents,
      child: ClientBody(itemsdocument: itemsdocument),
    );
  }
}

class ClientBody extends StatefulWidget {
  final QuerySnapshot? itemsdocument;
  const ClientBody({super.key, this.itemsdocument});

  @override
  State<ClientBody> createState() => _ClientBodyState();
}

class _ClientBodyState extends State<ClientBody> {
  @override
  Widget build(BuildContext context) {
    AppUser user = ((ModalRoute.of(context)!.settings.arguments)
        as Map<String, dynamic>)['user'];

    final clients = Provider.of<QuerySnapshot?>(context);
    List<Client> listofclients = clients == null
        ? []
        : clients.docs.map((doc) {
            return Client(
                title: doc['Title'],
                id: doc.id,
                phone: doc['Phone'],
                editedItems: doc['EditedItems'],
                dept: doc['Dept']);
          }).toList();

    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
        ),
        title: Text(
          'الزبائن',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurface,
          ),
        ),
        backgroundColor: colorScheme.surface,
        elevation: 0,
        centerTitle: true,
      ),
      backgroundColor: colorScheme.surface,
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
        child: ListView.builder(
          itemCount: listofclients.length,
          itemBuilder: (context, index) {
            Client client = listofclients[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: colorScheme.shadow.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    List<Item> listofediteditems = [];
                    void FromMapsToItems() {
                      if (client.editedItems != null) {
                        listofediteditems = client.editedItems!.map((item) {
                          return Item(
                            title: item['Title'],
                            sellprice: item['SellPrice'],
                            buyprice: item['BuyPrice'],
                            id: item['id'],
                          );
                        }).toList();
                      } else {
                        listofediteditems = [];
                      }
                    }

                    void CompleteMissedInfos() {
                      for (int i = 0; i < listofediteditems.length; i++) {
                        for (int j = 0;
                            j < widget.itemsdocument!.docs.length;
                            j++) {
                          if (listofediteditems[i].id ==
                              widget.itemsdocument!.docs[j].id) {
                            listofediteditems[i].title =
                                widget.itemsdocument!.docs[j]['Title'];
                            listofediteditems[i].buyprice =
                                widget.itemsdocument!.docs[j]['BuyPrice'];
                            listofediteditems[i].quantity =
                                widget.itemsdocument!.docs[j]['Quantity'];
                            listofediteditems[i].totalSoldQuantity = widget
                                .itemsdocument!.docs[j]['TotalSoldQuantity'];
                            listofediteditems[i].lable =
                                widget.itemsdocument!.docs[j]['lable'];
                            break;
                          }
                        }
                      }
                    }

                    List<Item> items = widget.itemsdocument!.docs.map((doc) {
                      return Item(
                        title: doc['Title'],
                        sellprice: doc['SellPrice'],
                        buyprice: doc['BuyPrice'],
                        quantity: doc['Quantity'],
                        totalSoldQuantity: doc['TotalSoldQuantity'],
                        lable: doc['lable'],
                        id: doc.id,
                      );
                    }).toList();
                    FromMapsToItems();
                    CompleteMissedInfos();
                    Navigator.pushNamed(context, '/clients/outcome',
                        arguments: {
                          'items': resultlist(items, listofediteditems),
                          'client': client,
                          'user': user,
                        });
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                client.title,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.onSurface,
                                ),
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: Icon(
                                    Icons.phone_rounded,
                                    color: colorScheme.primary,
                                  ),
                                  onPressed: () async {
                                    final phoneNumber = client.phone ?? '00';
                                    final phoneUri =
                                        Uri.parse('tel:$phoneNumber');
                                    if (await canLaunchUrl(phoneUri)) {
                                      await launchUrl(phoneUri);
                                    } else {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                              'Could not launch phone call to $phoneNumber'),
                                          behavior: SnackBarBehavior.floating,
                                        ),
                                      );
                                    }
                                  },
                                ),
                                IconButton(
                                  icon: Icon(
                                    Icons.edit_rounded,
                                    color: colorScheme.primary,
                                  ),
                                  onPressed: () async {
                                    List<Item> listofediteditems = [];
                                    void FromMapsToItems() {
                                      if (client.editedItems != null) {
                                        listofediteditems =
                                            client.editedItems!.map((item) {
                                          return Item(
                                            title: item['Title'],
                                            sellprice: item['SellPrice'],
                                            buyprice: item['BuyPrice'],
                                            id: item['id'],
                                          );
                                        }).toList();
                                      } else {
                                        listofediteditems = [];
                                      }
                                    }

                                    void FromItemsToMaps() {
                                      client.editedItems =
                                          listofediteditems.map((item) {
                                        return {
                                          'Title': item.title,
                                          'SellPrice': item.sellprice,
                                          'BuyPrice': item.buyprice,
                                          'id': item.id,
                                        };
                                      }).toList();
                                    }

                                    List<dynamic> editedItems =
                                        client.editedItems ?? [];

                                    for (int i = 0;
                                        i < editedItems.length;
                                        i++) {
                                      String title = await DatabaseService()
                                          .itemCollection
                                          .doc(editedItems[i]['id'])
                                          .get()
                                          .then((value) => value['Title']);
                                      editedItems[i]['Title'] = title;
                                    }

                                    FromMapsToItems();
                                    List<Item> items =
                                        widget.itemsdocument!.docs.map((doc) {
                                      return Item(
                                        title: doc['Title'],
                                        sellprice: doc['SellPrice'],
                                        buyprice: doc['BuyPrice'],
                                        id: doc.id,
                                      );
                                    }).toList();

                                    final result = await Navigator.pushNamed(
                                        context, '/clients/pricing',
                                        arguments: {
                                          'items': items,
                                          'editedItems': listofediteditems,
                                          'client': client,
                                          'user': user,
                                        }) as Map<String, dynamic>?;
                                    if (result != null) {
                                      listofediteditems = result['editedItems'];
                                      FromItemsToMaps();
                                      ClientDataBaseService().updateClient(
                                          id: client.id,
                                          title: client.title,
                                          phone: client.phone,
                                          editedItems: client.editedItems,
                                          dept: client.dept ?? 0);
                                    }
                                  },
                                ),
                                IconButton(
                                  icon: Icon(
                                    Icons.delete_outline_rounded,
                                    color: colorScheme.error,
                                  ),
                                  onPressed: () {
                                    showDialog(
                                      context: context,
                                      builder: (BuildContext context) {
                                        return AlertDialog(
                                          title: Text(
                                            'حذف الزبون',
                                            style: TextStyle(
                                              color: colorScheme.onSurface,
                                            ),
                                          ),
                                          content: Text(
                                            'هل تريد حذف الزبون؟',
                                            style: TextStyle(
                                              color:
                                                  colorScheme.onSurfaceVariant,
                                            ),
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () {
                                                Navigator.of(context).pop();
                                              },
                                              child: Text(
                                                'الغاء',
                                                style: TextStyle(
                                                  color: colorScheme.primary,
                                                ),
                                              ),
                                            ),
                                            TextButton(
                                              onPressed: () {
                                                ClientDataBaseService()
                                                    .clientCollection
                                                    .doc(client.id)
                                                    .delete();
                                                Navigator.of(context).pop();
                                              },
                                              child: Text(
                                                'تأكيد',
                                                style: TextStyle(
                                                  color: colorScheme.error,
                                                ),
                                              ),
                                            ),
                                          ],
                                        );
                                      },
                                    );
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (client.phone != null && client.phone!.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.phone_outlined,
                                  size: 16,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  client.phone!,
                                  style: TextStyle(
                                    color: colorScheme.onSurfaceVariant,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        Row(
                          children: [
                            Icon(
                              Icons.account_balance_wallet_outlined,
                              size: 16,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'الدين: ${client.dept ?? 0} دج',
                              style: TextStyle(
                                color: colorScheme.onSurfaceVariant,
                                fontSize: 14,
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
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showDialog(
            context: context,
            builder: (BuildContext context) {
              TextEditingController titleController = TextEditingController();
              TextEditingController phoneController = TextEditingController();
              TextEditingController deptController =
                  TextEditingController(text: '0');

              return AlertDialog(
                title: Text(
                  'اضافة زبون',
                  style: TextStyle(
                    color: colorScheme.onSurface,
                  ),
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: InputDecoration(
                        hintText: 'الاسم',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: phoneController,
                      decoration: InputDecoration(
                        hintText: 'رقم الهاتف',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: deptController,
                      decoration: InputDecoration(
                        hintText: 'الدين',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: Text(
                      'الغاء',
                      style: TextStyle(
                        color: colorScheme.primary,
                      ),
                    ),
                  ),
                  FilledButton(
                    onPressed: () {
                      ClientDataBaseService().addClient(
                        title: titleController.text,
                        phone: phoneController.text,
                        editedItems: [],
                        dept: double.parse(deptController.text),
                      );
                      Navigator.of(context).pop();
                    },
                    child: const Text('اضافة'),
                  ),
                ],
              );
            },
          );
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('إضافة زبون'),
      ),
    );
  }
}
