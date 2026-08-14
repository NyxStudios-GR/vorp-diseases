Config.Diseases = Config.Diseases or {}
local function stages(a,b,c,d, symptoms)
  return {
    [1]={durationHours=a,symptoms=symptoms[1]}, [2]={durationHours=b,symptoms=symptoms[2]},
    [3]={durationHours=c,symptoms=symptoms[3]}, [4]={durationHours=d or 0,terminal=d==nil,symptoms=symptoms[4]}
  }
end
local mild={{coughing=.03,fatigue=.05},{coughing=.08,fatigue=.12,staminaPenalty=.05},{coughing=.12,fever=.1,staminaPenalty=.1},{coughing=.08,fatigue=.05}}
local severe={{coughing=.04,fatigue=.08},{coughing=.12,fever=.12,staminaPenalty=.1},{coughing=.25,fever=.2,staminaPenalty=.25,healthPenalty=.1},{coughing=.4,fainting=.02,staminaPenalty=.4,healthPenalty=.2}}
local function disease(label, rarity, infectious, fatal, inc, transmission, st, treatment)
  return {label=label,rarity=rarity,infectious=infectious,fatal=fatal,incubation=inc,transmission=transmission,stages=st,treatment=treatment}
end
Config.Diseases.common_cold=disease('Common Cold','common',true,false,{minHours=12,maxHours=48},{proximity={enabled=true,radius=3.0,requiredExposureSeconds=600,infectionChance=.015}},stages(24,48,48,24,mild),{classification='curable',cureThreshold=.7})
Config.Diseases.influenza=disease('Influenza','common',true,false,{minHours=24,maxHours=72},{proximity={enabled=true,radius=3.0,requiredExposureSeconds=900,infectionChance=.006}},stages(36,60,72,36,severe),{classification='curable',cureThreshold=.8,immunityHours=720})
Config.Diseases.food_poisoning=disease('Food Poisoning','common',false,false,{minHours=1,maxHours=8},{food={enabled=true,infectionChance=.08}},stages(8,12,18,8,{{vomiting=.12},{vomiting=.25,fatigue=.15},{vomiting=.35,fainting=.01},{fatigue=.05}}),{classification='curable',cureThreshold=.5})
Config.Diseases.dysentery=disease('Dysentery','uncommon',true,false,{minHours=12,maxHours=72},{water={enabled=true,infectionChance=.002},food={enabled=true,infectionChance=.001}},stages(24,48,72,48,severe),{classification='curable',cureThreshold=.9})
Config.Diseases.pneumonia=disease('Pneumonia','uncommon',false,true,{minHours=24,maxHours=72},{environment={enabled=true,infectionChance=.0005}},stages(48,72,96,72,severe),{classification='treatable',cureThreshold=1.2})
Config.Diseases.bronchitis=disease('Bronchitis','uncommon',false,false,{minHours=24,maxHours=72},{environment={enabled=true,infectionChance=.001}},stages(48,72,72,48,mild),{classification='curable',cureThreshold=.9})
Config.Diseases.infected_wound=disease('Infected Wound','uncommon',false,false,{minHours=8,maxHours=36},{wound={enabled=true,infectionChance=.012}},stages(24,48,72,48,severe),{classification='curable',cureThreshold=.8})
Config.Diseases.fever=disease('Fever','common',false,false,{minHours=4,maxHours=12},{environment={enabled=true,infectionChance=.002}},stages(12,24,36,12,mild),{classification='curable',cureThreshold=.5})
Config.Diseases.parasites=disease('Parasites','uncommon',false,false,{minHours=24,maxHours=168},{food={enabled=true,infectionChance=.002}},stages(72,120,168,72,mild),{classification='curable',cureThreshold=1.0})
Config.Diseases.cholera=disease('Cholera','rare',true,true,{minHours=12,maxHours=120},{water={enabled=true,infectionChance=.00015},food={enabled=true,infectionChance=.00003}},stages(24,36,48,nil,severe),{classification='treatable',cureThreshold=1.5})
Config.Diseases.typhoid=disease('Typhoid Fever','rare',true,true,{minHours=144,maxHours=720},{water={enabled=true,infectionChance=.00008},food={enabled=true,infectionChance=.00002}},stages(72,120,168,nil,severe),{classification='treatable',cureThreshold=1.8})
Config.Diseases.tetanus=disease('Tetanus','rare',false,true,{minHours=72,maxHours=504},{wound={enabled=true,infectionChance=.00003}},stages(72,120,168,nil,severe),{classification='terminal',curable=false,progressionReduction=.15,symptomReduction=.2})
Config.Diseases.rabies=disease('Rabies','extremely_rare',false,true,{minHours=720,maxHours=2160},{animalBite={enabled=true,infectionChance=.00002}},stages(48,72,96,nil,severe),{classification='terminal',curable=false,progressionReduction=0,symptomReduction=.1})
Config.Diseases.sepsis=disease('Sepsis','extremely_rare',false,true,{minHours=8,maxHours=48},{wound={enabled=true,infectionChance=.00002}},stages(18,24,36,nil,severe),{classification='terminal',curable=false,progressionReduction=.2,symptomReduction=.3})
Config.Diseases.tuberculosis={label='Tuberculosis',rarity='extremely_rare',infectious=true,fatal=true,terminal=true,terminalDays=15,incubation={minHours=48,maxHours=120},transmission={proximity={enabled=true,radius=3.0,requiredExposureSeconds=1800,infectionChance=.00005,contagiousFromStage=2}},stages=stages(48,72,96,nil,{{coughing=.03,fatigue=.08,fever=.03},{coughing=.12,fatigue=.2,staminaPenalty=.1},{coughing=.28,coughingBlood=.02,staminaPenalty=.25,healthPenalty=.1,fainting=.01},{coughing=.42,coughingBlood=.08,fainting=.025,staminaPenalty=.45,healthPenalty=.25}}),treatment={classification='terminal',curable=false,progressionReduction=.30,symptomReduction=.50}}
Config.Diseases.severe_pneumonia=VDUtils.DeepCopy(Config.Diseases.pneumonia)
Config.Diseases.severe_pneumonia.label='Severe Pneumonia'; Config.Diseases.severe_pneumonia.rarity='rare'; Config.Diseases.severe_pneumonia.terminal=true; Config.Diseases.severe_pneumonia.terminalDays=15
