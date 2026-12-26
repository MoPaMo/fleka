"""Wrong meanings written by hand, where the course builder has nothing close enough. A line is
"chapter Croatian | wrong | wrong". Change different words in the two, and the builder adds a third with both changes,
so you need both words. They take the place of mean= in the chapter."""

TEXT = """
03 Ivan ima knjigu. | Ivan has a letter. | Ivan needs a book.
03 Goran jede pizzu. | Goran is cooking a pizza. | Goran is buying a pizza.
03 Što trebaš? | What do you have? | What do you see?
03 Imam sestru. | I have a brother. | I need a sister.
03 Ana gleda televiziju. | Ana is looking for a TV. | Ana is on TV.
03 Što Ana radi? | What is Ana drinking? | What is Ana watching?
04 Ana ne gleda televiziju. | Ana is watching TV. | Ana isn't looking for the TV.
04 Ana nema sestru. | Ana has a sister. | Ana doesn't have a brother.
04 Marko nikad ne pleše. | Marko always dances. | Marko never sings.
04 Ana kuha svaki dan. | Ana cooks every night. | Ana sings every day.
05 Što Ana gleda? | Who is Ana watching? | What is Ana looking for?
05 Ivana vozi auto. | Ivana is washing a car. | Ivana is looking for a car.
05 Vidim more. | I can see the mountain. | I love the sea.
05 Goran vidi galeba. | Goran sees a dog. | Goran is looking for a seagull.
05 Volim Gorana. | Goran loves me. | I'm waiting for Goran.
05 Josip poznaje Ivana. | Ivan knows Josip. | Josip doesn't know Ivan.
05 Poznajem Marka. | Marko knows me. | I don't know Marko.
05 Josip ne poznaje Hrvoja. | Josip knows Hrvoje. | Hrvoje doesn't know Josip.
05 Ne poznajem Darija. | I know Dario. | Dario doesn't know me.
05 Ne poznajem Krunu. | I know Kruno. | Kruno doesn't know me.
06 Ana ide u Zagreb. | Ana is coming from Zagreb. | Ana lives in Zagreb.
06 Goran odlazi u Split. | Goran is coming back from Split. | Goran lives in Split.
06 Ivan dolazi. | Ivan is leaving. | Ivan is waiting.
06 Ivan ide na plažu. | Ivan is going to the square. | Ivan is on the beach.
06 Ana ide na posao. | Ana is going to school. | Ana is at work.
06 Goran ide na nogomet. | Goran is going to a concert. | Goran is going to a basketball game.
06 Goran ide van. | Goran is going home. | Goran is going to school.
06 Ivan putuje u Hrvatsku. | Ivan is travelling to America. | Ivan lives in Croatia.
06 Ana putuje u Hrvatsku. | Ana is travelling to Germany. | Ana lives in Croatia.
06 Ana putuje na Krk. | Ana is travelling from the island of Krk. | Ana lives on the island of Krk.
06 Goran ide na koncert. | Goran is coming back from a concert. | Goran is waiting for a concert.
06 Ivana ide u restoran. | Ivana is at a restaurant. | Ivana is coming back from a restaurant.
06 Kamo Ana ide? | Where is Ana? | Where does Ana live?
06 Ana odlazi u Ameriku. | Ana is coming from America. | Ana lives in America.
06 Odlazim na Korčulu. | I'm on the island of Korčula. | I'm coming back from the island of Korčula.
06 Ivana putuje na Hvar. | Ivana is on the island of Hvar. | Ivana lives on the island of Hvar.
06 Sljedeći tjedan putujemo na Brač. | I'm travelling to the island of Brač next week. | We're travelling to the island of Brač next month.
07 Ana se pere. | Ana is washing a T-shirt. | Ana is waking up.
07 Ivan pere auto. | Ivan is washing himself. | Ivan is washing a T-shirt.
07 Ana se budi. | Ana is waking Goran up. | Ana is getting dressed.
07 Ana budi Gorana. | Goran is waking Ana up. | Ana is dressing Goran.
07 Ana se oblači. | Ana is dressing Goran. | Ana is waking up.
07 Ana se često pere. | Ana rarely washes. | Ana often gets dressed.
07 Goran se ne brije. | Goran is shaving. | Goran isn't washing.
07 Zovem se Goran. | I'm calling Goran. | My name isn't Goran.
07 Ona se zove Ivana. | She's calling Ivana. | His name is Ivana.
07 Zovem se Ana. | I'm calling Ana. | Her name is Ana.
07 Ana se vraća. | Ana is returning a book. | Ana is leaving.
07 Ana se zabavlja. | Ana is entertaining Goran. | Ana is getting dressed.
07 Prozor se otvara. | Goran is opening the window. | The window is closing.
07 Ana igra šah. | Ana plays football. | Ana is watching chess.
07 Ivan igra košarku. | Ivan plays football. | Ivan is watching basketball.
07 Ana zabavlja Gorana. | Goran is entertaining Ana. | Ana is dressing Goran.
07 Kada se vraćaš? | When are you leaving? | Why are you coming back?
07 Kako se zoveš? | How are you? | What's her name?
07 Ivan se vraća u Zagreb. | Ivan is coming back from Zagreb. | Ivan is leaving Zagreb.
07 Goran otvara prozor. | Goran is closing the window. | Goran is washing the window.
08 Lijepo je. | It's boring. | It's cold.
08 Sunčano je. | It's cloudy. | It's raining.
08 Mračno je. | It's light. | It's late.
08 Pada kiša. | It's snowing. | The wind is blowing.
08 Pada snijeg. | It's raining. | It's sunny.
08 Malo pada. | It's pouring. | It's raining a lot.
08 Tamo je dosadno. | It's boring here. | It's nice there.
08 Kako je? | Where is it? | What is it?
08 Često puše vjetar. | The wind rarely blows. | It often rains.
09 Vlak odlazi u šest i deset. | The train arrives at 6:10. | The train leaves at 10:06.
09 Koliko je sati? | What day is it? | What's the weather like?
09 Skoro je ponoć. | It's already midnight. | It's almost noon.
09 Vlak za Split dolazi. | The train to Split is leaving. | The train from Split is coming.
09 Kada Ana odlazi u Split? | When is Ana coming back from Split? | Why is Ana leaving for Split?
09 Idemo na Brač za vikend. | I'm going to Brač at the weekend. | We're going to Brač for a week.
09 Kada dolazi vlak za Osijek? | When does the train to Osijek leave? | Where does the train to Osijek arrive?
10 Ana je zdrava. | Ana is sick. | Ana is hungry.
10 Goran je visok. | Goran is short. | Goran is big.
10 Trebam novi stol. | I need an old table. | I have a new table.
10 Plaža je jako lijepa. | The beach is quite nice. | The square is very nice.
10 Imamo veliki stol. | We have a small table. | I have a big table.
10 Salata je svježa. | The salad is warm. | The salad is ready.
10 Riba je velika. | The fish is small. | The dog is big.
10 Nova kuća je velika. | The old house is big. | The new house is small.
11 Jabuka je crvena. | The apple is green. | The apple is sweet.
11 Kosa je plava. | The hair is black. | The hair is brown.
11 Ivan vozi sporo. | Ivan drives fast. | Ivan runs slowly.
11 Ana pjeva lijepo. | Ana sings badly. | Ana dances beautifully.
11 Ivan puno radi. | Ivan works a little. | Ivan sleeps a lot.
11 Goran jede kao svinja. | Goran eats like a horse. | Goran sleeps like a pig.
11 Goran je sretan. | Goran is sad. | Goran is hungry.
11 Ana je umorna. | Ana is hungry. | Ana is sad.
12 Vidimo se sutra! | See you today! | See you on Saturday!
12 Izgledate umorno. | You look tired. (to a friend) | You look great. (polite)
12 Kako ste? | How are you? (to a friend) | Where are you? (polite)
12 Kako se zoveš? | How are you? (to a friend) | What's your name? (polite)
12 Kako se zovete? | How are you? (polite) | What's your name? (to a friend)
12 Zovem se Ivana. | I'm calling Ivana. | Her name is Ivana.
12 Kartu za Split, molim Vas. | A ticket to Split, please. (to a friend) | A ticket from Split, please. (polite)
12 Dobro jutro, kako ste? | Good evening, how are you? (polite) | Good morning, how are you? (to a friend)
12 Kako se zove pas? | How is the dog? | Where is the dog?
12 Ana je dobro, a Ivan je umoran. | Ana is tired, but Ivan is fine. | Ana is fine, but Ivan is hungry.
12 Kamo ideš? | Where are you? (to a friend) | Where are you going? (polite)
12 Kamo ideš, u Zagreb ili u Split? | Where are you going, to Zagreb or to Split? (polite) | Where do you live, in Zagreb or in Split? (to a friend)
13 Volim ga. | I love her. | He loves me.
13 Volim ju. | I love him. | She loves me.
13 Goran je glumac. | Goran isn't an actor. | Goran is a student.
13 Vi ste profesorica. | You're a student. (polite, to a woman) | You're a teacher. (to a friend, a woman)
13 Nisam student. | I'm a student. (a man) | You're not a student. (a man)
13 Goran nije glumac. | Goran is an actor. | Goran isn't a student.
13 Vi niste profesor. | You're a teacher. (polite, to a man) | You're not a teacher. (to a friend, a man)
13 Ana nije profesorica. | Ana is a teacher. | Ana isn't a student.
13 Umorna si. | You're tired. (to a man) | You're hungry. (to a woman)
13 Umorne smo. | We're tired. (men, or a mixed group) | We're hungry. (only women)
13 Ivan ne radi jer je umoran. | Ivan is tired because he's working. | Ivan isn't working because he's hungry.
13 Vozim ga. | I'm washing it. (the car) | We're driving it. (the car)
13 Uopće nisam umorna. | I'm very tired. (a woman speaking) | I'm not hungry at all. (a woman speaking)
13 Vidim te svaki dan. | You see me every day. (to a friend) | I see you every night. (to a friend)
13 Ne poznajem ju dobro. | She doesn't know me well. | I don't know him well.
13 Gledam ga. | I'm looking for it. (the movie) | We're watching it. (the movie)
13 Ivan je student. | Ivan isn't a student. | Ivan knows a student.
13 Ivana je studentica. | Ivana isn't a student. | Ivana knows a student.
14 Damir ima malog brata. | Damir has a big brother. | Damir has a little sister.
14 Imamo smeđeg psa. | We have a black dog. | We have a brown cat.
14 Ana vozi moj auto. | Ana is washing my car. | Ana is driving your car.
14 Jabuka je moja. | The apple is red. | The apple is yours.
14 Ana je moja cura. | Ana is my sister. | Ana is his girlfriend.
14 Sutra idemo na veliku plažu. | Tomorrow we're going to a small beach. | Today we're going to a big beach.
14 Ivan ima bijelog zeca. | Ivan has a black rabbit. | Ivan has a white cat.
14 Vidim žuto sunce. | I can see the red sun. | I love the yellow sun.
14 Marko je moj dečko. | Marko is my brother. | Marko is her boyfriend.
14 Moj stari auto je spor. | My new car is slow. | My old car is fast.
14 Moja obitelj voli more. | My family lives at the seaside. | My friend loves the sea.
15 Riba je u jezeru. | The dog is in the lake. | The fish is in the sea.
15 Ivan je u hotelu. | Ivan is going to the hotel. | Ivan is coming from the hotel.
15 Goran radi u restoranu. | Goran is going to a restaurant. | Goran is eating in a restaurant.
15 Ključ je u džepu. | The phone is in my pocket. | The key is in my bag.
15 Knjiga je u torbi. | The key is in the bag. | The book is on the bag.
15 Ana je u Americi. | Ana is going to America. | Ana is from America.
15 Vlak je u Rijeci. | The train is going to Rijeka. | The train is from Rijeka.
15 Goran radi u Rijeci. | Goran is leaving for Rijeka. | Goran lives in Rijeka.
15 Goran je na putu. | Goran is on holiday. | Goran is at work.
15 Gdje je Ivan? | Where is Ivan going? | Where does Ivan work?
15 Gdje je moj telefon? | Where is my bag? | Where is your phone?
15 Gdje si? | Where are you going? (to a friend) | Where are you? (polite)
15 Gdje živiš? | Where do you work? (to a friend) | Where do you live? (polite)
15 Živim u Berlinu. | I'm going to Berlin. | We live in Berlin.
15 Živimo u Splitu. | I live in Split. | We're going to Split.
15 Moj ključ je u autu. | My key is in the bag. | My phone is in the car.
15 Goran nije sretan u ljubavi. | Goran is lucky in love. | Goran isn't lucky at work.
15 Moj pas nije u kući. | My dog is in the house. | My dog isn't in the car.
15 Gdje živi Ana? | Where does Ana work? | Where is Ana going?
15 Ana živi u Zagrebu, ali radi u Rijeci. | Ana works in Zagreb, but she lives in Rijeka. | Ana lives in Zagreb, but she's going to Rijeka.
15 Ana je na koncertu. | Ana is going to a concert. | Ana is coming back from a concert.
16 Ana pomaže bratu. | Ana is waiting for her brother. | Her brother is helping Ana.
16 Auto pripada Goranu. | Goran is driving the car. | Goran is looking for the car.
16 Goran se smije. | Goran is crying. | Goran is shaving.
16 Goran se smije Ivanu. | Ivan is laughing at Goran. | Goran is waiting for Ivan.
16 Ana se smije psu. | The dog is laughing at Ana. | Ana is helping the dog.
16 Ana ide sestri. | Ana's sister is going to school. | Ana is waiting for her sister.
16 Goran ide bratu. | Goran is looking for his brother. | Goran is writing to his brother.
16 Ivan reže bratu kosu. | Ivan is washing his brother's hair. | Ivan's brother is cutting his hair.
16 Idem kući jer sam jako umoran. | I'm at home because I'm very tired. (a man speaking) | I'm going home because I'm very hungry. (a man speaking)
16 Ana pere Goranu kosu. | Goran is washing Ana's hair. | Ana is cutting Goran's hair.
17 Ana živi u velikoj kući. | Ana lives in a small house. | Ana lives in a big apartment.
17 Novac je u crnoj torbi. | The money is in the white bag. | The key is in the black bag.
17 Ivan je u starom hotelu. | Ivan is at a new hotel. | Ivan works at an old hotel.
17 Živimo u malom stanu. | We live in a big apartment. | I live in a small apartment.
17 Ana je u lošem hotelu. | Ana is at a good hotel. | Ana works at a bad hotel.
17 Ključ je u mojoj torbi. | The key is in my pocket. | The key is in your bag.
17 Telefon je u mom autu. | The phone is in my room. | The phone is in your car.
17 Ivan pomaže mom prijatelju. | My friend is helping Ivan. | Ivan is helping your friend.
17 U mom stanu je toplo. | It's cold in my apartment. | It's warm in your apartment.
17 Živim u Njemačkoj. | I'm travelling to Germany. | We live in Germany.
17 Ana živi u Hrvatskoj. | Ana is travelling to Croatia. | Ana lives in Germany.
17 U Hrvatskoj je vruće. | It's cold in Croatia. | It's hot in Germany.
17 Vlak ide u Njemačku. | The train is in Germany. | The train is coming from Germany.
17 Govorim njemački. | I'm learning German. | I speak Croatian.
17 Ana govori engleski. | Ana is learning English. | Ana teaches English.
17 Kako se to kaže na hrvatskom? | How do you say that in English? | How do you write that in Croatian?
17 Pjesma je na hrvatskom. | The song is in German. | The movie is in Croatian.
17 Goran radi na autobusnom kolodvoru. | Goran is waiting at the bus station. | Goran works at the train station.
17 Ne govorim dobro hrvatski. | I speak Croatian well. | I don't understand Croatian well.
17 Govorim njemački, ali ne govorim dobro hrvatski. | I speak Croatian, but I don't speak German well. | I speak German, but I don't speak English well.
17 Film je na engleskom. | The song is in English. | The movie isn't in English.
18 Što je to? | Who's that? | Where is that?
18 Tko je to? | What's that? | Where is that?
18 To je jako skupo. | That's very cheap. | That's quite expensive.
18 Ovaj vlak ide u Split. | That train over there goes to Split. | This train comes from Split.
18 Onaj auto je moj. | This car here is mine. | That car over there is yours.
18 Poznajem ovog psa. | This dog knows me. | I see this dog.
18 Živim u ovoj kući. | I live in that city. | I work in this house.
18 Ivan radi u ovom gradu. | Ivan lives in this city. | Ivan works in this hotel.
18 Ključ je u ovoj torbi. | The key is in this pocket. | The money is in this bag.
18 Trebam drugi ključ. | I need one more key. | I have a different key.
18 Jutros pada kiša. | It's raining this evening. | It's snowing this morning.
18 Ova večer je lijepa. | This morning is nice. | This evening is cold.
18 Što želiš? | What do you need? (to a friend) | What would you like? (polite)
18 To nije moj ključ, to je drugi ključ. | That's my key, that's not a different key. | That's not my key, that's your key.
18 Ta mačka spava na ovom stolu. | This cat sleeps on that table. | That cat sleeps under this table.
18 Tko je na ovoj slici? | What's in this picture? | Who's in that picture?
18 Večeras želim pizzu. | I'd like a pizza tomorrow. | I'm cooking a pizza tonight.
19 Kako se zove tvoj pas? | What's your dog's name? (polite) | Where is your dog? (to a friend)
19 Gdje je vaš auto? | Where is your car? (to a friend) | Where is our car? (polite)
19 Vaša kuća je lijepa. | Your house is beautiful. (to a friend) | Your house is big. (polite)
19 Naša baka živi na otoku. | My grandma lives on an island. | Our grandma lives at the seaside.
19 Njegova sestra živi u Splitu. | Her sister lives in Split. | His brother lives in Split.
19 Njezin brat je glumac. | His brother is an actor. | Her friend is an actor.
19 Gdje je njegov telefon? | Where is her phone? | Where is his bag?
19 Njihova kuća je na moru. | Her house is at the seaside. | Their house is in the city.
19 Njihova mama radi u bolnici. | Our mom works in a hospital. | Their mom works in a school.
19 Ana voli svog psa. | Ana loves her dog. (another woman's) | Ana is looking for her dog. (her own)
19 Goran pere svoj auto. | Goran is washing his car. (another man's) | Goran is driving his car. (his own)
19 Volim svoj posao. | I love your job. (to a friend) | I'm looking for my job.
19 Volimo svoj grad. | We love your city. (polite) | I love my city.
19 Anina sestra živi u Berlinu. | Ana lives in Berlin. | Ana's brother lives in Berlin.
19 Bakin kolač je odličan. | Mom's cake is excellent. | Grandma's soup is excellent.
19 Mamina torba je u autu. | Grandma's bag is in the car. | Mom's key is in the car.
19 Čiji je to pas? | Who is that dog? | Whose cat is that?
19 Ivanov auto je crven. | Ivan's car is green. | Ivan's dog is red.
19 Goranova kuća je nova. | Goran's house is old. | Goran's car is new.
19 Markov pas je jako velik. | Marko's dog is very small. | Marko's cat is very big.
19 Poznajem vašeg susjeda. | Your neighbour knows me. (polite) | I know your neighbour. (to a friend)
19 Poznajem Aninog brata. | Ana knows my brother. | I know Ana's sister.
19 Goran ne voli svoj posao. | Goran doesn't like his job. (another man's) | Goran likes his job. (his own)
19 Mamin brat živi u Austriji. | Mom lives in Austria. | Mom's sister lives in Austria.
19 Pomažem tvom bratu. | Your brother is helping me. (to a friend) | I'm helping your brother. (polite)
19 Trebam vašu adresu. | I need your address. (to a friend) | I have your address. (polite)
19 Goranov brat je sličan Goranu. | Goran is waiting for his brother. | Goran's sister is like Goran.
19 To je Ivanova jakna. | That's Ivan's T-shirt. | That's Ivan's bag.
19 Novac je u Ivanovom autu. | The money is in Ivan's bag. | The key is in Ivan's car.
20 Kuća je na kraju ulice. | The house is in the street. | The house is at the end of town.
20 Trebam broj telefona. | I need the phone. | I have the phone number.
20 Ana je kod bake. | Ana is going to Grandma's. | Grandma is at Ana's.
20 Goran je kod sestre. | Goran is waiting for his sister. | Goran is at his brother's.
20 Ključ je kod Ane. | The key belongs to Ana. | Ana has the phone.
20 Torba je kod Gorana. | The bag belongs to Goran. | Goran has the key.
20 Goran ne spava zbog psa. | The dog can't sleep because of Goran. | Goran can't sleep because of the coffee.
20 To je torba moje mame. | That's my bag. | That's my mom's phone.
20 Telefon mog brata je ovdje. | My brother is here. | My sister's phone is here.
20 To je auto mog prijatelja. | That's my car. | That's my friend's phone.
20 Hotel je u centru velikog grada. | The hotel is in the centre of a small city. | The hotel is near the centre of a big city.
20 Ana je kod svoje bake. | Ana is at her grandma's. (another woman's) | Ana is going to her grandma's. (her own)
20 Goran živi na kraju grada. | Goran lives in the city centre. | Goran works at the edge of town.
20 Hotel je u centru grada. | The hotel is in the village centre. | The hotel isn't in the city centre.
21 Ivan se vraća iz Zagreba. | Ivan is going back to Zagreb. | Ivan is in Zagreb.
21 Vlak dolazi iz Rijeke. | The train is going to Rijeka. | The train is in Rijeka.
21 Odakle si? | Where are you? (to a friend) | Where are you from? (polite)
21 Odakle ste? | Where are you going? (polite) | Where are you from? (to a friend)
21 Ana je iz Splita. | Ana is in Split. | Ana is going to Split.
21 Moj prijatelj je iz Njemačke. | My friend is in Germany. | My brother is from Germany.
21 Goran se vraća s mora. | Goran is at the seaside. | Goran is going to the seaside.
21 Ana dolazi s koncerta. | Ana is going to the concert. | Ana is at the concert.
21 Marko je s Krka. | Marko is on Krk. | Marko is going to Krk.
21 Imam poruku od Ane. | I have a message for Ana. | I have a present from Ana.
21 Most je od kamena. | The bridge is made of wood. | The house is made of stone.
21 Vlak vozi od Zagreba do Splita. | The train goes from Split to Zagreb. | The bus goes from Zagreb to Split.
21 Ana spava do podneva. | Ana sleeps at noon. | Ana works until noon.
21 Dokad ste ovdje? | Since when are you here? (polite) | Until when are you here? (to a friend)
21 Što radimo poslije? | What are we doing today? | What are you doing later?
21 Odakle dolazi taj vlak? | Where is that train going? | Where is that bus coming from?
21 Zbog snijega vlak vozi do Rijeke. | Because of the snow, the train is coming from Rijeka. | Because of the rain, the train goes as far as Rijeka.
21 Luka je s Korčule. | Luka is on Korčula. | Luka is going to Korčula.
22 Ana ti daje ključ. | Ana is giving me the key. | Ana is giving you the money. (to a friend)
22 Pomažem vam. | You're helping me. (polite) | I'm helping you. (to a friend)
22 Hvala Vam na pomoći! | Thank you for your help! (to a friend) | Thank you for your present! (polite)
22 Ana mu pomaže. | Ana is helping her. | Ana is waiting for him.
22 Goran joj šalje poruku. | Goran is sending him a message. | Goran is sending her a present.
22 Vidim ih. | I can see him. | They can see me.
22 Ne poznajem ih. | I don't know her. | They don't know me.
22 Šaljem ti ga. | You're sending it to me. (the present, to a friend) | I'm giving it to you. (the present, to a friend)
22 Evo našeg autobusa! | Here's your bus! | Where's our bus?
22 Evo tvoje torbe! | Here's my bag! (to a friend) | Here's your key! (to a friend)
22 Evo me! | Here you are! (to a friend) | Here he is!
22 Evo ga! | Here she is! | Here I am!
22 Evo nas! | Here they are! | Here you are! (polite)
22 Evo je! | Here he is! | Here they are!
22 Nema problema! | There's a problem! | I have a problem!
22 U gradu nema snijega. | It's snowing in the city. | There's no rain in the city.
22 Nema Ivana. | Ivan is here. | Ivan isn't tired.
22 Nema ih. | She isn't here. | They are here.
22 Ne razumijem te. | You don't understand me. (to a friend) | I don't understand you. (polite)
22 Ne razumijem pitanje. | She doesn't understand the question. | I don't understand the movie.
22 Ana razumije njemački. | Ana speaks German. | Ana understands English.
22 Ana mi reže kosu. | I'm cutting Ana's hair. | Ana is washing my hair.
22 Nema ga doma. | She isn't at home. | He is at home.
22 Ne razumijemo ovaj film. | We don't like this movie. | I don't understand this movie.
22 Razumijem hrvatski, ali ga ne govorim dobro. | I speak Croatian, but I don't understand it well. | I understand German, but I don't speak it well.
23 Goranu je vruće. | Goran is cold. | Goran is hungry.
23 Ovaj film je dosadan. | I'm bored. | This movie is good.
23 Ivanu je žao. | Ivan is glad. | Ivan is bored.
23 Kako se osjećaš? | What's your name? (to a friend) | How do you feel? (polite)
23 Kako je na poslu? | How are things at home? | Where is your work?
23 Kako ti je u Zagrebu? | How do you get to Zagreb? (to a friend) | How are things for you in Zagreb? (polite)
23 Kako ide? | Where is it going? | Who's going?
23 Kako vam ide hrvatski? | Do you speak Croatian? (polite) | How is your Croatian going? (to a friend)
23 Ani treba odmor. | Ana is going on holiday. | Ana needs help.
23 Treba nam auto. | We have a car. | I need a car.
23 Što ti treba? | What are you doing? (to a friend) | What do you need? (polite)
23 Nedostaješ mi. | You miss me. (to a friend) | I miss you. (polite)
23 Nedostaje mi Ana. | Ana misses me. | I'm looking for Ana.
23 Nedostaje nam more. | We're at the seaside. | I miss the sea.
23 Dosta mi je snijega! | There's enough snow! | I've had enough of the rain!
23 Ani je dosta nogometa. | Ana often watches football. | Ana has had enough of basketball.
23 Imam previše posla. | I have enough work. | I have too much money.
23 Treba joj tvoja pomoć. | You need her help. (to a friend) | She needs your help. (polite)
23 Nedostaje mu njegov pas. | His dog misses him. | She misses his dog.
23 Dosta nam je kiše. | There's enough rain. | We've had enough of the snow.
24 Ivana je cijeli dan plesala. | Ivana dances every day. | Ivana sang all day.
24 Goran je jučer radio. | Goran is working tomorrow. | Goran slept yesterday.
24 Spavala sam cijeli dan. | I sleep all day. (a woman speaking) | I worked all day. (a woman speaking)
24 Što si jučer radila? | What are you doing tomorrow? (to a woman) | What did you do yesterday? (to a man)
24 Gdje si spavao? | Where do you sleep? (to a man) | Where did you sleep? (to a woman)
24 Što ste jučer radili? | What are you doing tomorrow? (polite) | What did you do yesterday? (to a friend)
24 Ana je bila u Splitu. | Ana is in Split. | Ana was going to Split.
24 Jučer sam vidio Anu. | Ana saw me yesterday. (a man speaking) | I called Ana yesterday. (a man speaking)
24 Goran je išao na posao. | Goran came back from work. | Goran is going to work.
24 Ana jučer nije radila. | Ana doesn't work. | Ana didn't sleep yesterday.
24 Ivan nije bio doma. | Ivan isn't at home. | Ivan was at home.
24 Nismo vas vidjeli. | You didn't see us. (polite) | We didn't call you. (polite)
24 Vidjela sam ih. | They saw me. | I saw her. (a woman speaking)
24 Jučer sam ti pisao. | You wrote to me yesterday. (a man, to a friend) | I called you yesterday. (a man, to a friend)
24 Ana se bojala psa. | The dog was afraid of Ana. | Ana is afraid of the dog.
24 Goran se brijao. | Goran is shaving. | Goran was washing.
24 Kiša je padala cijeli dan. | It's raining today. | It snowed all day.
24 Na poslu mi je bilo dosadno. | I'm bored at work. | I was bored at home.
24 Trebala mi je tvoja pomoć. | I need your help. (to a friend) | You needed my help. (to a friend)
24 Jučer sam bio kod zubara. | I'm going to the dentist tomorrow. (a man speaking) | I was at the doctor's yesterday. (a man speaking)
24 Nedostajala si mi. | You missed me. (to a woman) | I miss you. (to a woman)
24 Nisam radio jer mi je bilo loše. | I worked, but I felt sick. (a man speaking) | I didn't work because I was tired. (a man speaking)
24 Ivan je spavao jer je bio umoran. | Ivan wasn't asleep, but he was tired. | Ivan was asleep because he was hungry.
25 Goran i Luka igraju nogomet. | Goran and Luka are watching football. | Goran and Luka are playing basketball.
25 Ne poznaju Anu. | Ana doesn't know them. | They don't see Ana.
25 Žive u Njemačkoj. | She lives in Germany. | They work in Germany.
25 Volim jabuke. | I like this apple. | She likes apples.
25 Ana čita knjige. | Ana is reading a book. | Ana writes books.
25 Trebam karte za koncert. | I need a ticket for the concert. | I have tickets for the concert.
25 Ana piše pisma. | Ana is writing a letter. | Ana reads letters.
25 Vidim jezera. | I can see the lake. | I can see the islands.
25 Ne razumijem pitanja. | I don't understand the question. | I don't understand the words.
25 Ne znam te riječi. | I don't know that word. | I don't know those people.
25 Čije su ove cipele? | Where are my shoes? | Whose is this shoe?
25 Ova pitanja su teška. | This question is difficult. | These words are difficult.
25 Gdje su moje naočale? | Whose glasses are these? | Where is my glass?
25 Vrata su zatvorena. | The door is open. | The window is closed.
25 Ana i Ivan se vole. | Ana loves Ivan's sister. | Ana and Ivan love me.
25 Kada se vidimo? | When will they see us? | Where will we see each other?
25 Moje naočale su bile u torbi. | My glasses are in the bag. | My glasses were on the bag.
25 Nedostaju mi Ana i Ivan. | Ana and Ivan miss me. | I'm looking for Ana and Ivan.
25 Goran i Luka se vraćaju s posla. | Goran and Luka are going to work. | Goran and Luka are at work.
25 Sinoć su vrata bila zatvorena. | The door was open last night. | The window was closed last night.
25 Naša jezera su lijepa. | Our lake is beautiful. | Your lakes are beautiful. (polite)
26 Idete li na more? | Are you at the seaside? (polite) | Are you going to the seaside? (to a friend)
26 Govorite li engleski? | Are you learning English? (polite) | Do you speak English? (to a friend)
26 Da, volim. | No, I don't like it. | Yes, I need it.
26 Jeste li umorni? | Are you hungry? (polite) | Are you tired? (to a friend)
26 Jesmo li u Splitu? | Are we going to Split? | Are you in Split? (polite)
26 Je li Ana doma? | Ana isn't at home. | Is Ana at work?
26 Je li to tvoj pas? | Do you have a dog? (to a friend) | Is that your dog? (polite)
26 Ne, nisam. | Yes, I am. | No, I don't.
26 Jesi li spavao? | Are you sleeping? (to a man) | Did you work? (to a man)
26 Jesi li gledala taj film? | Do you want to watch that movie? (to a woman) | Did you watch that movie? (to a man)
26 Je li Ana jučer radila? | Is Ana working tomorrow? | Did Ana sleep yesterday?
26 Jesu li Ana i Ivan plesali? | Are Ana and Ivan dancing? | Did Ana and Ivan sing?
26 Je li te Ana vidjela? | Did you see Ana? (to a friend) | Did Ana call you? (to a friend)
26 Je li se Fleka bojao? | Is Fleka afraid? | Did Fleka sleep?
26 Umorna si? | Is she tired? | Are you tired? (to a man)
26 Znaš li njegovu adresu? | Do you know her address? (to a friend) | Do you know his name? (to a friend)
26 Je li ovaj vlak za Split? | Is this train coming from Split? | Is this the bus to Split?
26 Jeste li bili u Zagrebu? | Are you in Zagreb? (polite) | Have you been to Zagreb? (to a friend)
26 Je li Ana doma ili na poslu? | Is Ana going home or to work? | Is Ana at home or at school?
27 Boli ju noga. | His leg hurts. | Her arm hurts.
27 Boli li te glava? | Does his head hurt? | Does your tooth hurt? (to a friend)
27 Anu boli glava. | Ana has a small head. | Ana's leg hurts.
27 Gorana boli zub. | Goran has a new tooth. | Goran's leg hurts.
27 Psa boli uho. | The dog has big ears. | The dog's leg hurts.
27 Što te boli? | What do you need? (to a friend) | What hurts? (polite)
27 Bole ju ruke. | Her hand hurts. | His hands hurt.
27 Bole li te oči? | Do your ears hurt? (to a friend) | Do your eyes hurt? (polite)
27 Moje oči su umorne. | My eyes are blue. | His eyes are tired.
27 Jučer ga je boljela noga. | Her leg hurt yesterday. | His leg hurts today.
27 Anu je boljelo koljeno. | Ana's knee hurts. | Ana's head was hurting.
27 Boljele su me noge. | My leg was hurting. | My eyes were hurting.
27 Jučer su me boljele oči. | My ears hurt yesterday. | My eyes hurt today.
27 Sinoć su ju boljela leđa. | His back hurt last night. | Her leg hurt last night.
27 Kosa ti je mokra. | Your hair is dirty. (to a friend) | My hair is wet.
27 Cipele su mi mokre. | My shoes are red. | His shoes are wet.
27 Hlače su mu čiste. | Her trousers are clean. | His trousers are wet.
27 Jakna mi je mokra. | My jacket is new. | My T-shirt is wet.
27 Ana ima dugu kosu. | Ana has short hair. | Ana has long legs.
27 Fleka ima velike uši. | Fleka has small ears. | Fleka has big eyes.
27 Imaš lijepe oči. | I have beautiful eyes. | You have beautiful hair. (to a friend)
27 Tatu opet boli trbuh. | Dad is very hungry. | Dad's head hurts again.
27 Jesu li ti ruke čiste? | Are your hands cold? (to a friend) | Are your shoes clean? (to a friend)
27 Naočale su mi prljave. | Where are my glasses? | My shoes are dirty.
27 Luka ima velik nos. | Luka has a small nose. | Luka has a big mouth.
27 Je li te jučer boljela glava? | Does your head hurt today? (to a friend) | Did your tooth hurt yesterday? (to a friend)
27 Poslije posla me bole leđa. | After work I feel good. | After work my legs hurt.
27 Psu su noge mokre. | The dog's legs are long. | The dog's ears are wet.
27 Boljela me je glava, ali sam radio. | I had a headache, so I didn't work. (a man speaking) | I had a headache, but I slept. (a man speaking)
28 Što je bilo na stolu? | Who was on the table? | What was under the table?
28 Što te je boljelo? | What hurts? (to a friend) | What were you doing? (to a friend)
28 Koga je Ana vidjela? | Who saw Ana? | Who did Ana call?
28 Tko je vidio Anu? | Who did Ana see? | Who called Ana?
28 Kome si pisao? | Who wrote to you? (to a man) | Who did you call? (to a man)
28 Kome pomažeš? | Who is helping you? (to a friend) | Who are you waiting for? (to a friend)
28 Kod koga je moj ključ? | Who is my key for? | Who has my phone?
28 Što se događa? | What was happening? | Who is coming?
28 Što se jučer događalo? | What's happening tomorrow? | What was happening last night?
28 Kamo da idemo? | Where are we going? | When should we go?
28 Koga da pitam? | Who is asking me? | Who should I wait for?
28 Da čekamo? | Yes, we're waiting. | Should we go?
28 Tko ti je pomagao? | Who were you helping? (to a man) | Who is helping you? (to a friend)
28 Tko nije spavao? | Who isn't sleeping? | Who didn't work?
28 Kome šalješ to pismo? | Who is sending you that letter? (to a friend) | Who are you writing that letter to? (to a friend)
28 Čega se Fleka boji? | Who is afraid of Fleka? | What does Fleka like?
28 Koga da čekamo? | Who is waiting for us? | Who should we call?
28 Da ti pomažem? | Yes, I'm helping you. (to a friend) | Can you help me? (to a friend)
28 Da čekamo ili da idemo doma? | Are we waiting, or are we at home? | Should we eat or go home?
28 Čega se bojiš, psa ili mačke? | Who is afraid of you, the dog or the cat? (to a friend) | Who do you like, the dog or the cat? (to a friend)
29 Restorani su puni. | The restaurants are empty. | The restaurant is full.
29 Ana otvara prozore. | Ana is opening the window. | Ana is closing the windows.
29 Goran šalje poklone. | Goran is sending a present. | Goran is buying presents.
29 Stolovi su prljavi. | The table is dirty. | The tables are clean.
29 Brodovi su na moru. | The ship is at sea. | The ships are in the lake.
29 Gdje su ključevi? | Where is the key? | Where are the books?
29 Vidim brodove. | I can see a ship. | I can see islands.
29 Otoci su lijepi. | The island is beautiful. | The lakes are beautiful.
29 Ne volim sastanke. | I don't have a meeting. | I like meetings.
29 Ana voli pse. | Ana loves her dog. | Ana loves cats.
29 Bole me zubi. | My tooth hurts. | My legs hurt.
29 Moji prijatelji su iz Splita. | My friend is from Split. | My friends are in Split.
29 Čiji su ovi ključevi? | Where are my keys? | Whose is this key?
29 Vidiš li one brodove? | Can you see that ship over there? (to a friend) | Can you see those houses over there? (to a friend)
29 Taj čovjek je moj susjed. | Those people are my neighbors. | That man is my friend.
29 Ne poznajem te ljude. | Those people don't know me. | I don't like those people.
29 Ti ljudi su umorni. | That man is tired. | Those people are hungry.
29 Gosti dolaze iz Njemačke. | The guests are going to Germany. | The guests are in Germany.
29 Poznaješ li moje susjede? | Do my neighbors know you? (to a friend) | Do you know my friends? (to a friend)
29 Ljudi vole mog psa. | My dog loves people. | People love my cat.
29 Studenti su umorni. | The students are hungry. | The student is tired.
29 Volim koncerte. | I like this concert. | I'm going to a concert.
30 Tri karte za Split, molim. | One ticket to Split, please. | Three tickets from Split, please.
30 Tri vlaka idu u Zagreb. | The train is going to Zagreb at three. | Three trains are coming from Zagreb.
30 Još tri piva, molim! | Three beers, please! | Three more coffees, please!
31 Ovo je moj prvi auto. | This is your first car. | This is my third car.
31 Ovo je moj drugi kolač. | This is your second cake. | This is my second coffee.
31 U prvom mjesecu je hladno. | It's cold in July. | It's warm in January.
31 Rođena sam trećeg siječnja. | I was born on the first of January. (a woman speaking) | I was born on the third of July. (a woman speaking)
31 Ovo je moj zadnji kolač. | This is your last cake. | This is my first cake.
31 Na kraju je Ana plesala. | At first, Ana danced. | In the end, Ana sang.
31 Ivanov stan je na zadnjem katu. | Ivan's office is on the top floor. | Ivan's apartment is on the first floor.
32 Sviđa mi se tvoja slika. | You like my picture. (to a friend) | I like your song. (to a friend)
32 Film joj se sviđa. | I like the movie. | She likes the song.
32 Ne sviđa mi se ova soba. | I like this room. | I don't like this house.
32 Sviđa li ti se Zagreb? | Do you live in Zagreb? (to a friend) | Does he like Zagreb? (to a friend)
32 Sviđa li vam se soba? | Do you have a room? (polite) | Do you like the house? (polite)
32 Ani se sviđaju ove hlače. | Ana is buying these trousers. | Ana likes these shoes.
32 Sviđao mi se film. | I didn't like the movie. | I liked the song.
32 Nije joj se sviđao koncert. | She liked the concert. | He didn't like the concert.
32 Sviđa mi se ova kava. | I like this beer. (your first sip) | I don't like this coffee. (your first sip)
32 Ovdje mi se sviđa. | I don't like it here. | I like it there.
32 Sviđa mi se na moru. | I liked it at the seaside. | I like it in the mountains.
32 Lijepo mi je na moru. | She's having a nice time at the seaside. | I'm having a nice time at the pool.
32 Goran voli kuhati. | Goran hates cooking. | Goran loves eating.
32 Obožavam spavati. | I'm sleeping. | I adore swimming.
32 Ana obožava sladoled. | Ana hates ice cream. | Ana adores chocolate.
32 Zna li Luka čitati? | Can Luka write? | Can't Luka read?
32 Goran zna kuhati juhu. | Goran is making soup. | Goran can make coffee.
32 Zanima me ovaj film. | You're interested in this movie. | I'm interested in this book.
32 Anu zanima nogomet. | Ana is playing football. | Ana is interested in tennis.
32 Gorana ne zanima televizija. | Goran is interested in TV. | Goran isn't interested in football.
32 Kako ti se sviđa Split? | Do you like Split? (to a friend) | How do you get to Split? (to a friend)
32 Fleki se sviđa tvoj ručak. | Fleka likes your supper. (to a friend) | Fleka is eating your lunch. (to a friend)
33 Ana traži školsku torbu. | Ana is looking for her school book. | Ana is carrying her school bag.
33 Gradski park je velik. | The city park is small. | The old park is big.
33 Volim morsku ribu. | I like river fish. | I'm catching sea fish.
33 Luka je u školskom dvorištu. | Luka is in the city park. | Luka is going to the school yard.
33 Volim splitske plaže. | I love the streets in Split. | I'm on the beaches in Split.
33 Zagrebačke ulice su duge. | The streets of Zagreb are old. | The parks of Zagreb are long.
33 Goran radi u splitskom hotelu. | Goran sleeps in a hotel in Split. | Goran works near a hotel in Split.
33 Volim zagrebačke parkove. | I'm in the parks in Zagreb. | I love the parks near Zagreb.
33 Volim ljubavne filmove. | I like romantic songs. | I'm making romantic movies.
33 Zagreb je glavni grad Hrvatske. | Zagreb is the largest city in Croatia. | Zagreb is the capital of Slovenia.
33 Riblja juha je odlična. | The fish salad is excellent. | The fish soup is cold.
33 Dječja soba je mala. | The children's room is big. | The children's bed is small.
33 Luka spava u dječjoj sobi. | Luka is playing in the children's room. | Luka is sleeping in the children's bed.
33 Trebam dječje cipele. | I need children's trousers. | The child needs shoes.
33 Gdje je moja četka za kosu? | Where's my toothbrush? | Is this my hairbrush?
33 Trebamo pastu za zube. | We need a toothbrush. | We have toothpaste.
33 Goran vozi auto na struju. | Goran is buying an electric car. | Goran drives an old car.
33 Ova igračka radi na baterije. | This toy needs new batteries. | This phone runs on batteries.
33 Autobus ide na struju. | The train runs on electricity. | The bus has no electricity.
33 Sviđa mi se školsko dvorište. | I like the city park. | I'm cleaning the school yard.
33 Riblji restoran je na glavnom trgu. | The old restaurant is in the main square. | The fish restaurant is in the city park.
34 Vidim Anu i tebe. | I can hear Ana and you. (to a friend) | I can see Ana with you. (to a friend)
34 Ključ je kod mene. | He has the key. | The key is for me.
34 Moj brat radi za sebe. | My brother works for me. | My brother lives by himself.
34 Ovaj krevet je samo za mene. | This bed is only for you. | This room is only for me.
34 Je li Ana kod tebe? | Is Ana at my place? (to a friend) | Is Ana coming to your place? (to a friend)
35 Ana jede juhu žlicom. | Ana is making soup with a spoon. | Ana is eating soup from a bowl.
35 Peremo auto vodom. | We're washing the car with milk. | We're filling the car with water.
35 Idem na posao autom. | I go to work by bike. | I go to school by car.
35 Ana ide na posao biciklom. | Ana goes to school by bike. | Ana goes to work by bus.
35 Luka ide u školu autobusom. | Luka goes to work by bus. | Luka goes to school by car.
35 Razgovaram s mamom. | I'm talking to Dad. | I'm waiting for Mom.
35 Goran putuje s prijateljem. | Goran is travelling with a dog. | Goran is waiting for a friend.
35 S kim živiš? | Where do you live? (to a friend) | Who do you work with? (to a friend)
35 S kim ideš na koncert? | Who are you singing at the concert with? (to a friend) | When are you going to the concert? (to a friend)
35 Fleka se igra sa mnom. | Fleka is playing with us. | Fleka is sleeping with me.
35 Baka putuje s nama. | Grandma is travelling with them. | Grandma is talking with us.
35 Ana putuje bez Ivana. | Ana lives without Ivan. | Ana is travelling with Ivan.
35 Goran je vani bez jakne. | Goran is inside without a jacket. | Goran is outside in a jacket.
35 Ana živi sama. | Ana works alone. | Ana lives with him.
35 Ivan živi sam. | Ivan works alone. | Ivan lives near me.
35 Ana putuje s mojim bratom. | Ana is travelling with my aunt. | Ana is talking with my brother.
35 Perem ruke toplom vodom. | I'm washing my hands with cold water. | I'm washing my hair with warm water.
35 Goran jede sladoled velikom žlicom. | Goran is eating soup with a big spoon. | Goran is eating ice cream with a small spoon.
"""


def read(text):
    out = {}
    for line in text.strip().splitlines():
        head, first, second = line.split(" | ")
        chapter, hr = head.split(" ", 1)
        assert (int(chapter), hr) not in out, line
        out[int(chapter), hr] = [first, second]
    return out


MEANINGS = read(TEXT)
USED = set()
