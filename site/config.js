// Store links and settings. deploy.sh fills in "firebase" when the page goes live.
window.BOOK={
  shops:[
    {id:'amazon',name:'Amazon',url:'https://amzn.in/d/0iWsMRWN',note:'Paperback'},
    {id:'flipkart',name:'Flipkart',url:'https://dl.flipkart.com/s/mntd1ZNNNN',note:'Paperback'},
    {id:'notionpress',name:'Notion Press',url:'https://notionpress.com/in/read/what-real-travel-feels-like',note:'From ₹333'}
  ],
  icon:'heart', // 'heart' or 'star'
  logos:[],     // filled by deploy.sh from the logos folder
  firebase:null,
  owner:''
};
