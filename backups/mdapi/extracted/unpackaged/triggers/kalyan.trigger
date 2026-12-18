trigger kalyan on Account (before insert) {
    
    for(Account acc:Trigger.New){
      if(acc.Industry==NULL){
          acc.Industry='Banking';
          acc.Website='www.anits.com';
      }
    }
}