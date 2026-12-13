import type { Book } from '../story/book.ts';

export const secondFare: Book = {
  id: 'second-fare-1',
  title: 'The Second Fare',
  start: 'ticket',
  notices: {
    service: 'Franz adds a five-second stop at the In-Between.',
    home: 'Rosa and Nell hang a little bell in the bakery.',
  },
  pages: {
    ticket: {
      shot: 'station',
      title: 'A very small crime',
      text: 'Hourvale has one station. This afternoon Franz sold Rosa a return ticket. When the train came back, someone had punched it at the other end.',
      choices: [
        ['Ask Rosa where she went', 'bell'],
        ['Examine the punch mark', 'map'],
      ],
    },
    bell: {
      shot: 'tower',
      title: 'The fourth note',
      text: '“I stayed here.” Rosa rings three great bells and a fourth the size of a thimble. “My sister Nell used to answer that one.” A tiny clink comes from the bakery.',
      choices: [['Follow the sound', 'bread']],
    },
    map: {
      shot: 'stars',
      title: 'A hole in the sky',
      text: 'Hold the ticket against the little brass sky. A pinprick of light falls on the only star with a name in pencil. Nell. Below it, in a child’s hand, someone has drawn a loaf.',
      choices: [['Take the ticket to the bakery', 'bread']],
    },
    bread: {
      shot: 'bakery',
      title: 'One minute less',
      text: 'Marta lifts the kitchen clock. Behind it are two heights scratched into the plaster. Rosa’s marks climb the wall. Nell’s stop at nine. “She was waiting for a loaf,” Marta says. “She said she couldn’t wait another minute.”',
      choices: [['Wind the clock back one minute', 'spring']],
    },
    spring: {
      shot: 'balance',
      title: 'Where the minute went',
      text: 'Here, between tick and tock, a blue spring has been winding up every minute anyone in Hourvale ever wished away. Nell took the first train in. You find the fare printed on the back. ONE MINUTE, GLADLY GIVEN.',
      choices: [['Give the watch a minute', 'arrival']],
    },
    arrival: {
      shot: 'halt',
      title: 'The In-Between',
      reveal: 'platform',
      text: 'The spring lets go. A platform unfolds among the trees. A woman with flour in her hair is waiting there. She has Rosa’s eyes. “Have you any idea how much bread you can bake in all the time people spend waiting for bread?”',
      choices: [
        ['Tell her about the little bell', 'answer'],
        ['Ask who eats the bread', 'queue'],
      ],
    },
    answer: {
      shot: 'halt',
      title: 'A kitchen spoon',
      text: 'Nell fishes a bent spoon out of her apron. She taps the rail four times. All the way across the watch, Rosa drops the bell rope.',
      choices: [['Show Nell the return ticket', 'choice']],
    },
    queue: {
      shot: 'halt',
      title: 'The night shift',
      text: '“People waiting for news, mostly. Babies. Ships. A letter that starts with Dear instead of Sir.” She cuts the heel off a loaf. “I save this bit for my sister.”',
      choices: [['Show Nell the return ticket', 'choice']],
    },
    choice: {
      shot: 'halt',
      title: 'One last punch',
      text: 'Nell lays the ticket on the rail. “Punch my name and I go home. Punch the station’s name and the train will stop here for everyone. Someone will have to stay and keep the oven lit.” She puts the punch in your hand.',
      choices: [
        ['Punch Nell’s name', 'home'],
        ['Punch the station’s name', 'open'],
      ],
    },
    home: {
      shot: 'reunion',
      title: 'Two marks, level',
      reveal: 'home',
      text: 'By supper the platform has folded itself away. Behind the kitchen clock, two women stand on tiptoe, each trying to cheat by half an inch. From now on, the other bell rings in the bakery.',
      choices: [],
    },
    open: {
      shot: 'halt',
      title: 'Both ends of the line',
      reveal: 'service',
      text: 'Rosa arrives on the first train with a suitcase full of spoons. On the timetable, in the space marked Journey time, Franz writes “As long as you need.”',
      choices: [],
    },
  },
};
